# A window with a text box, for trying Murmur out. It writes what the box holds to a file, and copies a changed "edit" file back into the box.
param([string]$Folder)
Add-Type -AssemblyName System.Windows.Forms
$form = New-Object System.Windows.Forms.Form -Property @{ Text = "Try Murmur"; Width = 700; Height = 260; TopMost = $true; StartPosition = "CenterScreen" }
$box = New-Object System.Windows.Forms.TextBox -Property @{ Multiline = $true; Dock = "Fill"; Font = New-Object System.Drawing.Font("Segoe UI", 14) }
$form.Controls.Add($box)
$box.add_TextChanged({ [IO.File]::WriteAllText("$Folder\box.txt", $box.Text) })
$timer = New-Object System.Windows.Forms.Timer -Property @{ Interval = 200 }
$timer.add_Tick({
    if (Test-Path "$Folder\edit.txt") {
        $new = [IO.File]::ReadAllText("$Folder\edit.txt")
        Remove-Item "$Folder\edit.txt"
        $box.Text = $new
        $box.SelectionStart = $new.Length
    }
})
$timer.Start()
$form.add_Shown({ $form.Activate(); $box.Focus(); [IO.File]::WriteAllText("$Folder\box.txt", "") })
[System.Windows.Forms.Application]::Run($form)
