#ifndef AppVersion
#error AppVersion is required
#endif

[Setup]
AppId=Helpmate.TheGreatKashif
AppName=Helpmate
AppVersion={#AppVersion}
AppPublisher=Helpmate contributors
AppPublisherURL=https://github.com/thegreatkashif/helpmate
DefaultDirName={localappdata}\Programs\Helpmate
DefaultGroupName=Helpmate
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0
WizardStyle=modern
OutputDir=..\build\installer
OutputBaseFilename=Helpmate-Setup-{#AppVersion}-x64
Compression=lzma2
SolidCompression=yes
UninstallDisplayIcon={app}\helpmate.exe
SetupIconFile=runner\resources\app_icon.ico
CloseApplications=yes

[Files]
Source: "..\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\Helpmate"; Filename: "{app}\helpmate.exe"

[Run]
Filename: "{app}\helpmate.exe"; Description: "Open Helpmate"; Flags: nowait postinstall skipifsilent
