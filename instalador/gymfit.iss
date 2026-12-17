; Script de Inno Setup para GymFit Manager
; Requiere Inno Setup 6.3 o superior.

#define MyAppName "GymFit Manager"
#define MyAppVersion "1.0"
#define MyAppPublisher "GymFit"
#define MyAppURL "https://github.com/MauroRodriguezPonce/Tarea-11-Distribuci-n-de-la-aplicaci-n-GymFit-Manager-empaquetado-firma-e-instalador-.gitO"
#define MyAppExeName "GymFitManager.exe"

[Setup]
AppId={{B7A3C1E2-5D4F-4A8B-9C3E-1F2A6D7E8B90}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
AppPublisherURL={#MyAppURL}
; Instala en Program Files y permite cambiar la ruta
DefaultDirName={autopf}\{#MyAppName}
DisableDirPage=no
DefaultGroupName={#MyAppName}
; Licencia mostrada en el asistente
LicenseFile=C:\gymfit-entrega\instalador\LICENSE.txt
OutputDir=C:\gymfit-entrega\instalador\output
OutputBaseFilename=GymFitManager_Setup
SetupIconFile=C:\gymfit-entrega\dist\gymfit.ico
Compression=lzma
SolidCompression=yes
WizardStyle=modern
PrivilegesRequired=admin
ArchitecturesInstallIn64BitMode=x64compatible

[Languages]
Name: "spanish"; MessagesFile: "compiler:Languages\Spanish.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
; El EXE y el JAR (el JAR incluye las librerias de JavaFX) van juntos
Source: "C:\gymfit-entrega\dist\GymFitManager.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "C:\gymfit-entrega\dist\GymFitManager.jar"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{group}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{group}\Desinstalar {#MyAppName}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Run]
; Opcion de ejecutar la aplicacion al terminar la instalacion
Filename: "{app}\{#MyAppExeName}"; Description: "{cm:LaunchProgram,{#StringChange(MyAppName, '&', '&&')}}"; Flags: nowait postinstall skipifsilent