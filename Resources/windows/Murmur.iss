; Installs for one person, so Windows never asks for an administrator.
#ifndef Version
  #define Version "0.0.0"
#endif

[Setup]
AppId={{6D7E0F5B-52E0-4C0E-9A6B-7C1A9F3D2B84}
AppName=Murmur
AppVersion={#Version}
AppPublisher=Afenso Ltd
AppPublisherURL=https://github.com/sgaabdu4/murmur
DefaultDirName={localappdata}\Programs\Murmur
DisableDirPage=yes
DisableProgramGroupPage=yes
DisableReadyPage=yes
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0.17763
SetupIconFile=Murmur.ico
UninstallDisplayIcon={app}\Murmur.exe
WizardStyle=modern
Compression=lzma2/max
SolidCompression=yes
CloseApplications=force
RestartApplications=no
OutputDir=..\..\build\windows
OutputBaseFilename=Murmur-Setup

[Files]
Source: "..\..\build\windows\Murmur\*"; DestDir: "{app}"; Flags: recursesubdirs ignoreversion

[Icons]
Name: "{userprograms}\Murmur"; Filename: "{app}\Murmur.exe"

[Registry]
Root: HKCU; Subkey: "Software\Microsoft\Windows\CurrentVersion\Run"; ValueName: "Murmur"; Flags: uninsdeletevalue dontcreatekey

[Run]
Filename: "{app}\Murmur.exe"; Description: "Open Murmur"; Flags: nowait postinstall skipifsilent
Filename: "{app}\Murmur.exe"; Parameters: "--at-start"; Flags: nowait skipifnotsilent; Check: not SkipOpening

[UninstallRun]
Filename: "{sys}\taskkill.exe"; Parameters: "/im Murmur.exe /f"; Flags: runhidden; RunOnceId: "Close"
Filename: "{app}\Murmur.exe"; Parameters: "--forget-keys"; RunOnceId: "Forget"

[UninstallDelete]
Type: filesandordirs; Name: "{localappdata}\Murmur"

[Code]
function SkipOpening: Boolean;
begin
  Result := ExpandConstant('{param:SkipOpening|no}') = 'yes';
end;
