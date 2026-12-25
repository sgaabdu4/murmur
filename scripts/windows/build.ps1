# Makes build\windows\Murmur-Setup.exe. Give it a version to make a release with updates turned on.
param([string]$Version = "")
$ErrorActionPreference = "Stop"
$PSNativeCommandUseErrorActionPreference = $true
Set-Location "$PSScriptRoot\..\.."

$out = "build\windows"
$app = "$out\Murmur"
$parts = "$out\parts"
Remove-Item -Recurse -Force $app -ErrorAction Ignore
New-Item -ItemType Directory -Force $app, $parts | Out-Null

function Get-Part($name, $url, $sha256) {
    $file = "$parts\$name"
    if (-not (Test-Path $file)) { curl.exe -sSfL -o $file $url }
    if ((Get-FileHash $file -Algorithm SHA256).Hash -ne $sha256) { throw "$name is not the file we expected" }
    $file
}
$engine = Get-Part "engine.tar.gz" "https://github.com/handy-computer/transcribe.cpp/releases/download/v0.6.0/transcribe-native-0.6.0-windows-x86_64-cpu-vulkan.tar.gz" "d30604227513b5b6545544940806379b5d4e2349efd47265d4db6611cdab453f"
$sparkle = Get-Part "winsparkle.zip" "https://github.com/vslavik/winsparkle/releases/download/v0.9.4/WinSparkle-0.9.4.zip" "6037df37fc263bd1650a1c4949681a9d40ffe991d01f35892a406cb5d103c976"
& "$env:SystemRoot\System32\tar.exe" -xf $engine -C $parts
Expand-Archive -Force $sparkle $parts

$rc = Get-ChildItem "${env:ProgramFiles(x86)}\Windows Kits\10\bin\*\x64\rc.exe" | Sort-Object FullName | Select-Object -Last 1
$sdk = "${env:ProgramFiles(x86)}\Windows Kits\10\Include\$($rc.Directory.Parent.Name)"
& $rc.FullName /nologo /I "$sdk\um" /I "$sdk\shared" /I "$sdk\ucrt" /fo "$out\Murmur.res" "Resources\windows\Murmur.rc"
swift build -c release --product MurmurWindows -Xlinker (Resolve-Path "$out\Murmur.res").Path
$built = swift build -c release --show-bin-path
Copy-Item "$built\MurmurWindows.exe" "$app\Murmur.exe"

Get-ChildItem "$parts\transcribe-native-windows-x86_64-cpu-vulkan\*.dll" -Exclude "ggml-vulkan.dll" | Copy-Item -Destination $app
Copy-Item "$parts\WinSparkle-0.9.4\x64\Release\WinSparkle.dll" $app
New-Item -ItemType Directory -Force "$app\licences" | Out-Null
Copy-Item -Recurse "$parts\transcribe-native-windows-x86_64-cpu-vulkan\licenses\*" "$app\licences"
Copy-Item "$parts\WinSparkle-0.9.4\COPYING" "$app\licences\WinSparkle.txt"

# Finds every library the app needs that Windows does not have, wherever Swift and Visual Studio keep it.
$redist = Get-ChildItem "$env:ProgramFiles\Microsoft Visual Studio\*\*\VC\Redist\MSVC\*\x64\Microsoft.VC*.CRT" -Directory | Sort-Object FullName | Select-Object -Last 1
$places = @($redist.FullName) + ($env:Path -split ";" | Where-Object { $_ -like "*Swift*" })
$dump = "$env:ProgramFiles\LLVM\bin\llvm-objdump.exe"
$waiting = [System.Collections.Generic.Queue[string]]::new()
Get-ChildItem "$app\*.exe", "$app\*.dll" | ForEach-Object { $waiting.Enqueue($_.FullName) }
while ($waiting.Count) {
    foreach ($line in & $dump -p $waiting.Dequeue()) {
        if ($line -cnotmatch "DLL Name: (.+)") { continue }
        $name = $Matches[1].Trim()
        if (Test-Path "$app\$name") { continue }
        $found = $places | ForEach-Object { Join-Path $_ $name } | Where-Object { Test-Path $_ } | Select-Object -First 1
        if ($found) {
            Copy-Item $found $app
            $waiting.Enqueue("$app\$name")
        } elseif (-not (Test-Path "$env:SystemRoot\System32\$name") -and $name -notlike "api-ms-*" -and $name -notlike "ext-ms-*") {
            throw "$name is missing"
        }
    }
}

if ($Version) {
    if ($Version -notmatch "^\d+\.\d+\.\d+$") { throw "The version must look like 1.0.0" }
    $key = ([xml](Get-Content "Resources\Info.plist")).SelectSingleNode("//key[text()='SUPublicEDKey']/following-sibling::string[1]").InnerText
    Set-Content -Path "$app\version.txt" -Value $Version -NoNewline
    Set-Content -Path "$app\update-key.txt" -Value $key -NoNewline
}
$shown = if ($Version) { $Version } else { "0.0.0" }
& "${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe" /Q "/DVersion=$shown" "Resources\windows\Murmur.iss"
Get-ChildItem $app -File | Sort-Object Length -Descending | Format-Table Name, @{ n = "MB"; e = { [math]::Round($_.Length / 1MB, 1) } }
"Installed: {0:n0} MB" -f ((Get-ChildItem $app -Recurse -File | Measure-Object Length -Sum).Sum / 1MB)
"Installer: {0:n0} MB" -f ((Get-Item "$out\Murmur-Setup.exe").Length / 1MB)
