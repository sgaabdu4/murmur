# Installs Swift on GitHub's Windows machine.
$ErrorActionPreference = "Stop"
$version = "6.4.4"
$installer = "$env:RUNNER_TEMP\swift.exe"
curl.exe -sSfL -o $installer "https://download.swift.org/swift-$version-release/windows10/swift-$version-RELEASE/swift-$version-RELEASE-windows10.exe"
if ($LASTEXITCODE) { throw "The download failed" }
$signature = Get-AuthenticodeSignature $installer
if ($signature.Status -ne "Valid") { throw "The installer is not signed properly: $($signature.Status)" }
$done = Start-Process $installer -ArgumentList "/quiet", "/norestart" -Wait -PassThru
if ($done.ExitCode -notin 0, 3010) { throw "The installer stopped with $($done.ExitCode)" }
foreach ($place in "Machine", "User") {
    [Environment]::GetEnvironmentVariable("Path", $place) -split ";" | Where-Object { $_ -like "*Swift*" } | ForEach-Object { $_; $_ >> $env:GITHUB_PATH }
    $sdk = [Environment]::GetEnvironmentVariable("SDKROOT", $place)
    if ($sdk) { "SDKROOT=$sdk"; "SDKROOT=$sdk" >> $env:GITHUB_ENV }
}
