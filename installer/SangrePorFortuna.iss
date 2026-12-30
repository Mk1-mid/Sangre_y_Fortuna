[Setup]
AppId={{0A613AF2-1794-4343-AE4C-589ABC061451}
AppName=Sangre por Fortuna
AppVersion=0.2.9
DefaultDirName={localappdata}\Programs\SangrePorFortuna
DefaultGroupName=Sangre por Fortuna
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir=..\godot\build
OutputBaseFilename=SangrePorFortuna_Setup
Compression=lzma2/fast
SolidCompression=yes
WizardStyle=modern
UninstallDisplayIcon={app}\SangrePorFortuna.exe

[Languages]
Name: "spanish"; MessagesFile: "compiler:Languages\Spanish.isl"

[Files]
Source: "..\godot\build\windows\SangrePorFortuna.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\godot\build\windows\SangrePorFortuna.pck"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\godot\assets\fuentes\*-OFL.txt"; DestDir: "{app}\Licencias"
Source: "..\godot\build\windows\Godot.txt"; DestDir: "{app}\Licencias"

[Icons]
Name: "{group}\Sangre por Fortuna"; Filename: "{app}\SangrePorFortuna.exe"
Name: "{autodesktop}\Sangre por Fortuna"; Filename: "{app}\SangrePorFortuna.exe"

[Run]
Filename: "{app}\SangrePorFortuna.exe"; Description: "Jugar a Sangre por Fortuna"; Flags: nowait postinstall skipifsilent unchecked
