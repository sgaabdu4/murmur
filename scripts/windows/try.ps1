# Installs Murmur and uses it like a person would: presses the key, speaks, reads what was typed, fixes a word, then removes it.
param([string]$Setup, [string]$Out = "build\windows\tried")
$ErrorActionPreference = "Stop"
New-Item -ItemType Directory -Force $Out | Out-Null
$Out = (Resolve-Path $Out).Path
$exe = "$env:LOCALAPPDATA\Programs\Murmur\Murmur.exe"
$data = "$env:LOCALAPPDATA\Murmur"
$script:failed = 0

Add-Type -AssemblyName System.Windows.Forms, System.Drawing, System.Speech
Add-Type @"
using System;
using System.Runtime.InteropServices;
public static class Hands {
    [DllImport("user32.dll")] public static extern void keybd_event(byte key, byte scan, uint flags, UIntPtr extra);
    [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
    [DllImport("user32.dll")] public static extern void mouse_event(uint flags, int x, int y, uint data, UIntPtr extra);
    [DllImport("user32.dll")] public static extern bool OpenClipboard(IntPtr window);
    [DllImport("user32.dll")] public static extern bool CloseClipboard();
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] public static extern IntPtr FindWindow(string kind, string title);
    [DllImport("user32.dll")] public static extern bool PostMessage(IntPtr window, uint message, IntPtr a, IntPtr b);
    [StructLayout(LayoutKind.Sequential)] public struct Box { public int Left, Top, Right, Bottom; }
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern IntPtr FindWindowEx(IntPtr parent, IntPtr after, string kind, string title);
    [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr window);
    [DllImport("user32.dll")] static extern IntPtr SendMessage(IntPtr window, uint message, IntPtr a, IntPtr b);
    [DllImport("user32.dll")] public static extern int GetMenuItemCount(IntPtr menu);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int GetMenuString(IntPtr menu, uint line, System.Text.StringBuilder text, int most, uint flags);
    [DllImport("user32.dll")] static extern bool GetMenuItemRect(IntPtr window, IntPtr menu, uint line, out Box box);
    public static IntPtr OpenMenu() {
        for (var one = FindWindowEx(IntPtr.Zero, IntPtr.Zero, "#32768", null); one != IntPtr.Zero; one = FindWindowEx(IntPtr.Zero, one, "#32768", null))
            if (IsWindowVisible(one)) return SendMessage(one, 0x1E1, IntPtr.Zero, IntPtr.Zero);
        return IntPtr.Zero;
    }
    public static string MenuLine(IntPtr menu, int line) { var text = new System.Text.StringBuilder(200); GetMenuString(menu, (uint)line, text, 200, 0x400); return text.ToString(); }
    public static Box MenuPlace(IntPtr menu, int line) { Box box; GetMenuItemRect(IntPtr.Zero, menu, (uint)line, out box); return box; }
    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)] struct Secret {
        public uint Flags, Type; public string Target, Comment; public long Written;
        public uint Size; public IntPtr Blob; public uint Persist, Count; public IntPtr Attributes; public string Alias, User;
    }
    [DllImport("advapi32.dll", CharSet = CharSet.Unicode)] static extern bool CredWriteW(ref Secret secret, uint flags);
    public static bool Keep(string target, string text) {
        var one = new Secret { Type = 1, Target = target, Size = (uint)text.Length, Blob = Marshal.StringToHGlobalAnsi(text), Persist = 2, User = "Murmur" };
        return CredWriteW(ref one, 0);
    }
}
"@
function Check($name, $ok, $detail = "") {
    if ($ok) { "PASS  $name  $detail" } else { "FAIL  $name  $detail"; $script:failed++ }
}
function Press-Talk { [Hands]::keybd_event(0xA3, 0x1D, 1, [UIntPtr]::Zero); Start-Sleep -Milliseconds 80; [Hands]::keybd_event(0xA3, 0x1D, 3, [UIntPtr]::Zero) }
function Click($x, $y) { [Hands]::SetCursorPos($x, $y) | Out-Null; Start-Sleep -Milliseconds 100; [Hands]::mouse_event(2, 0, 0, 0, [UIntPtr]::Zero); [Hands]::mouse_event(4, 0, 0, 0, [UIntPtr]::Zero) }
function Wait-For($seconds, [scriptblock]$until) {
    $end = (Get-Date).AddSeconds($seconds)
    while ((Get-Date) -lt $end) { if (& $until) { return $true }; Start-Sleep -Milliseconds 100 }
    $false
}
function Box { try { [IO.File]::ReadAllText("$Out\box.txt") } catch { "" } }
function Notes { (Get-ChildItem "$data\last-day\*.json" -ErrorAction Ignore | ForEach-Object { try { [IO.File]::ReadAllText($_.FullName) } catch { "" } }) -join "`n" }
function Picture($name) {
    $screen = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
    $image = New-Object System.Drawing.Bitmap $screen.Width, $screen.Height
    $pen = [System.Drawing.Graphics]::FromImage($image)
    $pen.CopyFromScreen(0, 0, 0, 0, $image.Size)
    $image.Save("$Out\$name.png")
    $pen.Dispose(); $image.Dispose()
}
function Say($text, $file) {
    $voice = New-Object System.Speech.Synthesis.SpeechSynthesizer
    $voice.SetOutputToWaveFile($file, (New-Object System.Speech.AudioFormat.SpeechAudioFormatInfo 16000, Sixteen, Mono))
    $voice.Speak($text)
    $voice.Dispose()
}

Start-Process $Setup -ArgumentList "/VERYSILENT", "/SkipOpening=yes" -Wait
Check "It installs without an administrator" (Test-Path $exe)

Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes
$kinds = [System.Windows.Automation.AutomationElement]
function Settings-Parts {
    $is = New-Object System.Windows.Automation.PropertyCondition $kinds::ClassNameProperty, "MurmurSettings"
    $window = $kinds::RootElement.FindFirst("Children", $is)
    if ($window) { $window.FindAll("Children", [System.Windows.Automation.Condition]::TrueCondition) }
}
function Notice { (Settings-Parts | ForEach-Object { $_.Current.Name } | Where-Object { $_ -match "speech model" }) -join "" }
$hosts = "$env:SystemRoot\System32\drivers\etc\hosts"
$open = [IO.File]::ReadAllText($hosts)
[IO.File]::WriteAllText($hosts, $open + "`r`n10.255.255.1 huggingface.co`r`n")
ipconfig /flushdns | Out-Null
$blocked = Start-Process $exe -PassThru
$from = Get-Date
Check "It says it is connecting" (Wait-For 10 { (Notice) -match "Connecting" }) (Notice)
Check "It explains when the site is blocked" (Wait-For 120 { (Notice) -match "Could not reach" }) ("'{0}' after {1:n0} seconds" -f (Notice), ((Get-Date) - $from).TotalSeconds)
Picture "0-blocked"
[IO.File]::WriteAllText($hosts, $open)
ipconfig /flushdns | Out-Null
$button = Settings-Parts | Where-Object { $_.Current.Name -eq "Try again" } | Select-Object -First 1
$place = $button.Current.BoundingRectangle
Click ($place.X + $place.Width / 2) ($place.Y + $place.Height / 2)
$seen = @{}
Wait-For 60 { (Notice) -match "of 421" } | Out-Null
Picture "0-downloading"
# A slow connection is fine, but one that stops for a minute is not.
$last = @{ change = Get-Date }
Wait-For 600 {
    $now = Notice
    if ($now -match "(\d+) of 421" -and -not $seen[$Matches[1]]) { $seen[$Matches[1]] = 1; $last.change = Get-Date }
    $script:arrived = [bool](Get-ChildItem "$data" -Recurse -Filter *.gguf) -and -not $now
    $script:arrived -or ((Get-Date) - $last.change).TotalSeconds -gt 60
} | Out-Null
Check "Try again downloads the model" $arrived (Notice)
Check "The amount goes up on screen" ($seen.Count -gt 1) ("{0} different amounts seen" -f $seen.Count)
Stop-Process $blocked.Id
$blocked.WaitForExit()

New-Item -ItemType Directory -Force "$Out\clips" | Out-Null
Say "Please book the meeting for Thursday afternoon." "$Out\clips\one.wav"
Say "Um, I need twenty five copies of the report, and then we can go home." "$Out\clips\two.wav"
$took = Measure-Command { $reading = Start-Process $exe -ArgumentList "--read", "`"$Out\clips`"", "--write", "`"$Out\heard.json`"", "--small", "`"$Out\clips`"" -Wait -PassThru }
Check "It reads sound files" ($reading.ExitCode -eq 0) ("{0:n0} seconds" -f $took.TotalSeconds)
Get-Content "$Out\heard.json" -Encoding utf8
$loud = Get-ChildItem "$Out\clips\*.wav" | Sort-Object Name
$small = Get-ChildItem "$Out\clips\*.mp3" | Sort-Object Name
Check "It makes recordings small enough to send" ($small.Count -eq $loud.Count -and ($small | Measure-Object Length -Sum).Sum -gt 1000) ("{0:n0} KB became {1:n0} KB" -f (($loud | Measure-Object Length -Sum).Sum / 1KB), (($small | Measure-Object Length -Sum).Sum / 1KB))

New-Item -ItemType Directory -Force "$Out\names" | Out-Null
Say "Please send the invoice to Mirrowen today." "$Out\names\name.wav"
function Heard($listed) {
    $file = "$Out\name-heard.json"
    Start-Process $exe -ArgumentList (@("--read", "`"$Out\names`"", "--write", "`"$file`"") + $listed) -Wait
    @(([IO.File]::ReadAllText($file) | ConvertFrom-Json)."name.wav")[0]
}
# The Windows voice says this name with a clear "Mur".
$plain = Heard @()
$leant = Heard @("--words", "Murrowen")
Check "It leans towards a listed name" ($plain -cnotmatch "Murrowen" -and $leant -cmatch "Murrowen") "'$plain' became '$leant'"

$front = Start-Process powershell -ArgumentList "-STA", "-ExecutionPolicy", "Bypass", "-File", "`"$PSScriptRoot\textbox.ps1`"", "-Folder", "`"$Out`"" -PassThru
Check "The text box opened" (Wait-For 30 { Test-Path "$Out\box.txt" })

function Check-Waiting($why) {
    $waiting = Wait-For 30 { [System.Windows.Forms.Clipboard]::GetText() -match "Thursday" }
    Check "It stops $why and keeps the text" $waiting ([System.Windows.Forms.Clipboard]::GetText())
    Check "Clipboard history can keep that text" (-not [System.Windows.Forms.Clipboard]::GetDataObject().GetDataPresent("CanIncludeInClipboardHistory"))
    Start-Sleep 1
    Check "It types nothing by itself" ((Box) -notmatch "Thursday") (Box)
}
$short = Start-Process $exe -ArgumentList "--at-start", "--longest-recording", "3", "--pretend-microphone", "`"$Out\clips\one.wav`"" -PassThru
Start-Sleep 5
[System.Windows.Forms.Clipboard]::SetText("my own copied text")
Press-Talk
Check-Waiting "at the time limit"
Stop-Process $short.Id
$short.WaitForExit()

$short = Start-Process $exe -ArgumentList "--at-start", "--pretend-microphone", "`"$Out\clips\one.wav`"" -PassThru
Start-Sleep 5
[System.Windows.Forms.Clipboard]::SetText("my own copied text")
Press-Talk; Start-Sleep 5
Check "It keeps listening until then" ([System.Windows.Forms.Clipboard]::GetText() -eq "my own copied text")
[Hands]::PostMessage([Hands]::FindWindow("MurmurMain", "Murmur"), 0x2B1, [IntPtr]7, [IntPtr]::Zero) | Out-Null
Check-Waiting "when the screen locks"
Stop-Process $short.Id
$short.WaitForExit()

$murmur = Start-Process $exe -ArgumentList "--at-start", "--pretend-microphone", "`"$Out\clips\one.wav`"" -PassThru
Start-Sleep 5
$murmur.Refresh()
Check "It keeps running" (-not $murmur.HasExited) ("{0:n0} MB in use, {1:n0} MB of its own" -f ($murmur.WorkingSet64 / 1MB), ($murmur.PrivateMemorySize64 / 1MB))
$middle = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
Click ($middle.Width / 2) ($middle.Height / 2)
[System.Windows.Forms.Clipboard]::SetText("my own copied text")

Press-Talk
Start-Sleep -Milliseconds 700
Picture "1-listening"
$murmur.Refresh()
Check "It survives the key press" (-not $murmur.HasExited) ("stopped with {0}" -f $murmur.ExitCode)
Press-Talk
$from = Get-Date
Start-Sleep -Milliseconds 250
Picture "1-writing"
Check "It types what was said" (Wait-For 30 { (Box) -match "Thursday" }) ("'{0}' after {1:n1} seconds" -f (Box), ((Get-Date) - $from).TotalSeconds)
Start-Sleep -Milliseconds 450
Picture "2-done"
Start-Sleep 1
Picture "2-typed"
$murmur.Refresh(); $full = $murmur.WorkingSet64
"      Memory with the model loaded: {0:n0} MB, {1:n0} MB of its own" -f ($full / 1MB), ($murmur.PrivateMemorySize64 / 1MB)
$focus = [System.Windows.Automation.AutomationElement]::FocusedElement
"      Text box: {0}, answers to {1}" -f $focus.Current.ClassName, (($focus.GetSupportedPatterns() | ForEach-Object ProgrammaticName) -join ", ")
Check "The copied text is put back" ([System.Windows.Forms.Clipboard]::GetText() -eq "my own copied text") ([System.Windows.Forms.Clipboard]::GetText())

Start-Sleep 3
$first = Box
[IO.File]::WriteAllText("$Out\edit.txt", $first.Replace("Thursday", "Thirzday"))
$learned = Wait-For 15 { (Notes) -match "Thirzday" }
Check "It notices a word being fixed" $learned
Picture "3-after-a-fix"

$long = Box
Press-Talk; Start-Sleep -Milliseconds 400; Press-Talk
Check "A second dictation adds a space first" (Wait-For 30 { (Box).Length -gt $long.Length + 10 }) ("'{0}'" -f (Box))
Check "The spacing is right" ((Box) -cmatch "\. Please")

Start-Sleep 2
$before = Box
[Hands]::keybd_event(0xA3, 0x1D, 1, [UIntPtr]::Zero); Start-Sleep -Milliseconds 100
[Hands]::keybd_event(0x41, 0x1E, 0, [UIntPtr]::Zero); [Hands]::keybd_event(0x41, 0x1E, 2, [UIntPtr]::Zero); Start-Sleep -Milliseconds 100
[Hands]::keybd_event(0xA3, 0x1D, 3, [UIntPtr]::Zero)
Start-Sleep 5
Check "Right Ctrl with another key does not dictate" ((Box) -eq $before)

Stop-Process $front.Id -ErrorAction Ignore

$page = "<title>empty</title><textarea id=t autofocus style='width:95%;height:200px;font:18px sans-serif' oninput='document.title=t.value'></textarea><script>onkeydown=e=>{if(e.key=='F2'){t.value=t.value.replace('meeting','meetyng');document.title=t.value}}</script>"
[IO.File]::WriteAllText("$Out\page.html", $page)
Start-Process msedge -ArgumentList "--no-first-run", "--disable-sync", "--start-maximized", "--user-data-dir=`"$env:TEMP\edge`"", "`"file:///$($Out.Replace('\', '/'))/page.html`""
function Tab { (Get-Process msedge -ErrorAction Ignore | Where-Object MainWindowTitle | Select-Object -First 1).MainWindowTitle }
$opened = Wait-For 40 { (Tab) -match "empty" }
Check "A web page opened in Edge" $opened (Tab)
Start-Sleep 3
Click 200 250
Press-Talk; Start-Sleep -Milliseconds 400; Press-Talk
Check "It types into a web page" (Wait-For 30 { (Tab) -match "Please book" }) (Tab)
Start-Sleep 4
[System.Windows.Forms.SendKeys]::SendWait("{F2}")
Check "It notices a fix in a web page" (Wait-For 15 { (Notes) -match "meetyng" })
[System.Windows.Forms.SendKeys]::SendWait("{END}")
$long = (Tab).Length
Press-Talk; Start-Sleep -Milliseconds 400; Press-Talk
Wait-For 30 { (Tab).Length -gt $long + 10 } | Out-Null
Check "The spacing is right in a web page" ((Tab) -cmatch "\. Please") (Tab)
Picture "5-web-page"

Start-Sleep 3
$notes = @(Get-ChildItem "$data\last-day\*.json").Count
[Hands]::OpenClipboard([IntPtr]::Zero) | Out-Null
Press-Talk; Start-Sleep -Milliseconds 400; Press-Talk
Wait-For 30 { @(Get-ChildItem "$data\last-day\*.json").Count -gt $notes } | Out-Null
Start-Sleep -Milliseconds 1500
Picture "6-not-pasted"
[Hands]::CloseClipboard() | Out-Null
Get-Process msedge -ErrorAction Ignore | Stop-Process -Force -ErrorAction Ignore

Start-Process $exe
Start-Sleep 3
Picture "4-settings"
Check "Opening it twice keeps one copy" (@(Get-Process Murmur).Count -eq 1)

function Try-Key($text) {
    $add = Settings-Parts | Where-Object { $_.Current.Name -eq "Add" } | Sort-Object { $_.Current.BoundingRectangle.X } | Select-Object -First 1
    $place = $add.Current.BoundingRectangle
    Click ($place.X - $place.Width) ($place.Y + $place.Height / 2)
    Start-Sleep -Milliseconds 300
    [System.Windows.Forms.SendKeys]::SendWait($text + "{ENTER}")
}
function Says($words) { [bool](Settings-Parts | Where-Object { $_.Current.Name -match $words }) }
Try-Key "hello"
Check "It turns away something that is not a key" (Wait-For 5 { Says "does not look like" })
Try-Key "sk-ant-api03-thisisnotarealkey000000"
Check "Anthropic is reached and a wrong key is explained" (Wait-For 25 { Says "Anthropic did not accept" })
Try-Key "sk-proj-thisisnotarealkey000000"
Check "OpenAI is reached and a wrong key is explained" (Wait-For 25 { Says "OpenAI did not accept" })
Try-Key ("AIza" + "Sythisisnotarealkey0000000000000000")
Check "Google is reached and a wrong key is explained" (Wait-For 25 { Says "Google did not accept" })
Check "A wrong key is not kept" (-not ((cmdkey /list) -match "Murmur/"))
Picture "7-wrong-key"

$murmur.Refresh(); $busy = $murmur.TotalProcessorTime.TotalMilliseconds
Start-Sleep 20
$murmur.Refresh()
Check "It rests when not used" (($murmur.TotalProcessorTime.TotalMilliseconds - $busy) -lt 100) ("{0:n0} ms of work in 20 seconds" -f ($murmur.TotalProcessorTime.TotalMilliseconds - $busy))
$rested = Wait-For 130 { $murmur.Refresh(); $murmur.WorkingSet64 -lt 150MB }
Check "It frees the model after two minutes" ($rested -and $full -gt 200MB) ("from {0:n0} to {1:n0} MB" -f ($full / 1MB), ($murmur.WorkingSet64 / 1MB))

$again = Start-Process $Setup -ArgumentList "/VERYSILENT" -PassThru
Check "Installing again finishes" ($again.WaitForExit(60000))
Check "Installing again closes the old copy and opens the new one" (Wait-For 20 { $now = @(Get-Process Murmur -ErrorAction Ignore); $now.Count -eq 1 -and $now[0].Id -ne $murmur.Id })

Get-Process Murmur | Stop-Process -Force
Wait-For 10 { -not (Get-Process Murmur -ErrorAction Ignore) } | Out-Null
Say "Can we meet on Thursday, no sorry, on Friday afternoon?" "$Out\clips\three.wav"
$kept = [Hands]::Keep("Murmur/Anthropic", "sk-ant-api03-thisisnotarealkey000000")
Check "A made-up key is saved for the next part" ($kept -and [bool]((cmdkey /list) -match "Murmur/Anthropic"))
[IO.File]::WriteAllText("$data\settings.json", '{"key":163,"microphone":"","tail":1,"keepsDay":true,"tidying":{"isOn":true,"maker":"anthropic","endings":{"anthropic":"0000"},"models":{"anthropic":"claude-haiku-0"},"lookedAt":{},"costs":{"anthropic":1.35}}}')
Start-Process $exe -ArgumentList "--pretend-microphone", "`"$Out\clips\three.wav`""
Start-Sleep 5
Check "A saved key shows only its ending" (Says "0000")
function Switch-Tidying {
    [Hands]::PostMessage([Hands]::FindWindow("MurmurMain", "Murmur"), 0x8002, [IntPtr]::Zero, [IntPtr]0x7B) | Out-Null
    $script:line = -1
    $script:label = "no menu"
    Wait-For 10 {
        $script:menu = [Hands]::OpenMenu()
        if ($script:menu -ne [IntPtr]::Zero) {
            $lines = @(for ($i = 0; $i -lt [Hands]::GetMenuItemCount($script:menu); $i++) { [Hands]::MenuLine($script:menu, $i) })
            $script:label = $lines -join ", "
            for ($i = 0; $i -lt $lines.Count; $i++) { if ($lines[$i] -match "^Tidy with AI") { $script:line = $i } }
        }
        $script:line -ge 0
    } | Out-Null
    Picture "8-menu"
    if ($script:line -lt 0) { return }
    $place = [Hands]::MenuPlace($script:menu, $script:line)
    Click (($place.Left + $place.Right) / 2) (($place.Top + $place.Bottom) / 2)
}
function Tidies($on) { try { [IO.File]::ReadAllText("$data\settings.json") -match "`"isOn`"\s*:\s*$on" } catch { $false } }
Switch-Tidying
$off = Wait-For 10 { Tidies "false" }
Check "The icon menu turns tidying off" $off $script:label
Check "The icon menu shows what it has cost" ($script:label -match "\$1\.35") $script:label
Switch-Tidying
Check "The icon menu turns tidying on again" ($off -and (Wait-For 10 { Tidies "true" }))
Press-Talk; Start-Sleep 6; Press-Talk
Check "It sends what was said, and says when the key is refused" (Wait-For 40 { Says "Anthropic did not accept" })
Picture "8-refused"

Start-Process "$env:LOCALAPPDATA\Programs\Murmur\unins000.exe" -ArgumentList "/VERYSILENT"
Check "Removing it leaves nothing behind" (Wait-For 20 { -not (Test-Path $exe) -and -not (Test-Path $data) })
Check "Removing it removes the saved key" (-not ((cmdkey /list) -match "Murmur/"))
"$script:failed failed"
exit $script:failed
