#define AppName "Libraries and Requirements"
#define AppVersion "1.5"
#define AppPublisher "QOQ"

#define SfmlDest  "{commonpf64}\Cpp Libraries\SFML-3.0.2"
#define Mingw420  "{commonpf64}\Cpp Compilers\Mingw64-4.2.0"
#define Mingw1310 "{commonpf64}\Cpp Compilers\Mingw64-13.1.0"
#define QtDest    "{sd}\Qt"
#define CMakeDest "{commonpf64}\Cpp Tools\Meta Build\CMake"
#define NinjaDest "{commonpf64}\Cpp Tools\Build\ninja-win"

[Setup]
AppId={{AA0AEA6C-D2BA-4642-9F4F-21B7D60F9D2A}}
AppName={#AppName}
AppVersion={#AppVersion}
AppPublisher={#AppPublisher}
CreateAppDir=no
DefaultDirName={autopf}\{#AppName}
UninstallFilesDir={commonpf64}\{#AppPublisher}\{#AppName}
PrivilegesRequired=admin
ArchitecturesInstallIn64BitMode=x64compatible
OutputBaseFilename={#AppName}
SolidCompression=yes
WizardStyle=modern dynamic windows11
ChangesEnvironment=yes

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Messages]
WizardSelectComponents=Choose what to install
SelectComponentsDesc=Nothing is installed unless you tick it.
SelectComponentsLabel2=Click an item to see what it installs and where.

[Types]
Name: "custom"; Description: "Custom installation"; Flags: iscustom

[Components]
Name: "sfml"; Description: "SFML"
Name: "sfml\sdk"; Description: "SFML 3.0.2"
Name: "sfml\mingw"; Description: "MinGW 4.2.0 (Required for SFML)"
Name: "qt"; Description: "Qt"
Name: "qt\sdk"; Description: "Qt 6.12.0"
Name: "qt\mingw"; Description: "MinGW 13.1.0 (Required for Qt)"
Name: "tools"; Description: "Build Tools"
Name: "tools\cmake"; Description: "CMake"
Name: "tools\ninja"; Description: "Ninja"

[Files]
Source: "C:\Program Files\Cpp Libraries\SFML-3.0.2\*"; DestDir: "{#SfmlDest}"; Components: sfml\sdk; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "C:\Program Files\Cpp Compilers\Mingw64-4.2.0\*"; DestDir: "{#Mingw420}"; Components: sfml\mingw; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "C:\Qt\*"; DestDir: "{#QtDest}"; Components: qt\sdk; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "C:\Program Files\Cpp Compilers\Mingw64-13.1.0\*"; DestDir: "{#Mingw1310}"; Components: qt\mingw; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "C:\Program Files\Cpp Tools\Meta Build\CMake\*"; DestDir: "{#CMakeDest}"; Components: tools\cmake; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "C:\Program Files\Cpp Tools\Build\ninja-win\*"; DestDir: "{#NinjaDest}"; Components: tools\ninja; Flags: ignoreversion recursesubdirs createallsubdirs

[Code]
const
  EnvKey = 'SYSTEM\CurrentControlSet\Control\Session Manager\Environment';
  AppKey = 'Software\QOQ\Libraries and Requirements';

var
  InfoTitle: TNewStaticText;
  InfoBody: TNewStaticText;

function PathHas(Path, Dir: String): Boolean;
var
  Item: String;
  P: Integer;
begin
  Result := False;
  while Path <> '' do
  begin
    P := Pos(';', Path);
    if P = 0 then
      P := Length(Path) + 1;
    Item := Copy(Path, 1, P - 1);
    Delete(Path, 1, P);
    if LowerCase(RemoveBackslash(Item)) = LowerCase(RemoveBackslash(Dir)) then
    begin
      Result := True;
      Exit;
    end;
  end;
end;

procedure AddPathEntry(Dir: String);
var
  Path: String;
begin
  if not RegQueryStringValue(HKEY_LOCAL_MACHINE, EnvKey, 'Path', Path) then
    Path := '';
  if PathHas(Path, Dir) then
    Exit;
  if (Path <> '') and (Path[Length(Path)] <> ';') then
    Path := Path + ';';
  RegWriteExpandStringValue(HKEY_LOCAL_MACHINE, EnvKey, 'Path', Path + Dir);
end;

procedure RemovePathEntry(Dir: String);
var
  Path, Rest, Item: String;
  P: Integer;
begin
  if not RegQueryStringValue(HKEY_LOCAL_MACHINE, EnvKey, 'Path', Rest) then
    Exit;
  Path := '';
  while Rest <> '' do
  begin
    P := Pos(';', Rest);
    if P = 0 then
      P := Length(Rest) + 1;
    Item := Copy(Rest, 1, P - 1);
    Delete(Rest, 1, P);
    if (Item <> '') and (LowerCase(RemoveBackslash(Item)) <> LowerCase(RemoveBackslash(Dir))) then
    begin
      if Path <> '' then
        Path := Path + ';';
      Path := Path + Item;
    end;
  end;
  RegWriteExpandStringValue(HKEY_LOCAL_MACHINE, EnvKey, 'Path', Path);
end;

function HasToken(List, Id: String): Boolean;
begin
  Result := Pos('|' + Id + '|', '|' + List) > 0;
end;

procedure TrackComponent(Id: String);
var
  List: String;
begin
  if not WizardIsComponentSelected(Id) then
    Exit;
  if not RegQueryStringValue(HKEY_LOCAL_MACHINE, AppKey, 'Components', List) then
    List := '';
  if not HasToken(List, Id) then
    RegWriteStringValue(HKEY_LOCAL_MACHINE, AppKey, 'Components', List + Id + '|');
end;

procedure UpdateInfo;
var
  Nl: String;
begin
  Nl := #13#10;
  case WizardForm.ComponentsList.ItemIndex of
    0: begin
         InfoTitle.Caption := 'SFML';
         InfoBody.Caption := 'SFML 3.0.2 plus the MinGW compiler it builds with.';
       end;
    1: begin
         InfoTitle.Caption := 'SFML 3.0.2';
         InfoBody.Caption := 'Installs to: ' + ExpandConstant('{#SfmlDest}') + Nl + 'PATH: not changed';
       end;
    2: begin
         InfoTitle.Caption := 'MinGW 4.2.0';
         InfoBody.Caption := 'Installs to: ' + ExpandConstant('{#Mingw420}') + Nl + 'PATH: adds ' + ExpandConstant('{#Mingw420}\bin');
       end;
    3: begin
         InfoTitle.Caption := 'Qt';
         InfoBody.Caption := 'Qt 6.12.0 plus the MinGW compiler it builds with.';
       end;
    4: begin
         InfoTitle.Caption := 'Qt 6.12.0';
         InfoBody.Caption := 'Installs to: ' + ExpandConstant('{#QtDest}') + Nl + 'PATH: not changed';
       end;
    5: begin
         InfoTitle.Caption := 'MinGW 13.1.0';
         InfoBody.Caption := 'Installs to: ' + ExpandConstant('{#Mingw1310}') + Nl + 'PATH: adds ' + ExpandConstant('{#Mingw1310}\bin');
       end;
    6: begin
         InfoTitle.Caption := 'Build Tools';
         InfoBody.Caption := 'CMake and Ninja. Independent from SFML and Qt.';
       end;
    7: begin
         InfoTitle.Caption := 'CMake';
         InfoBody.Caption := 'Installs to: ' + ExpandConstant('{#CMakeDest}') + Nl + 'PATH: adds ' + ExpandConstant('{#CMakeDest}\bin');
       end;
    8: begin
         InfoTitle.Caption := 'Ninja';
         InfoBody.Caption := 'Installs to: ' + ExpandConstant('{#NinjaDest}') + Nl + 'PATH: adds ' + ExpandConstant('{#NinjaDest}');
       end;
  else
    InfoTitle.Caption := '';
    InfoBody.Caption := 'Click an item to see what it installs and where.';
  end;
end;

procedure ComponentsListClick(Sender: TObject);
begin
  UpdateInfo;
end;

procedure InitializeWizard;
begin
  WizardForm.Height := WizardForm.Height + ScaleY(60);

  InfoBody := TNewStaticText.Create(WizardForm);
  InfoBody.Parent := WizardForm.SelectComponentsPage;
  InfoBody.AutoSize := False;
  InfoBody.WordWrap := True;
  InfoBody.Anchors := [akLeft, akRight, akBottom];
  InfoBody.Left := WizardForm.ComponentsList.Left;
  InfoBody.Width := WizardForm.ComponentsList.Width;
  InfoBody.Height := ScaleY(34);
  InfoBody.Top := WizardForm.ComponentsDiskSpaceLabel.Top - InfoBody.Height - ScaleY(6);

  InfoTitle := TNewStaticText.Create(WizardForm);
  InfoTitle.Parent := WizardForm.SelectComponentsPage;
  InfoTitle.AutoSize := False;
  InfoTitle.Anchors := [akLeft, akRight, akBottom];
  InfoTitle.Font.Style := [fsBold];
  InfoTitle.Left := WizardForm.ComponentsList.Left;
  InfoTitle.Width := WizardForm.ComponentsList.Width;
  InfoTitle.Height := ScaleY(16);
  InfoTitle.Top := InfoBody.Top - InfoTitle.Height;

  WizardForm.ComponentsList.Height := InfoTitle.Top - WizardForm.ComponentsList.Top - ScaleY(6);
  WizardForm.ComponentsList.OnClick := @ComponentsListClick;
  WizardForm.ComponentsList.OnClickCheck := @ComponentsListClick;
  UpdateInfo;
end;

function NextButtonClick(CurPageID: Integer): Boolean;
begin
  Result := True;
  if CurPageID = wpSelectComponents then
    if WizardSelectedComponents(False) = '' then
    begin
      MsgBox('Pick at least one item to install.', mbInformation, MB_OK);
      Result := False;
    end;
end;

function ReadyLine(Space, NewLine, Id, Name, Dir: String): String;
begin
  Result := '';
  if WizardIsComponentSelected(Id) then
    Result := Space + Name + NewLine + Space + Space + Dir + NewLine;
end;

function UpdateReadyMemo(Space, NewLine, MemoUserInfoInfo, MemoDirInfo, MemoTypeInfo, MemoComponentsInfo, MemoGroupInfo, MemoTasksInfo: String): String;
var
  Paths: String;
begin
  Result := 'Will install:' + NewLine +
    ReadyLine(Space, NewLine, 'sfml\sdk', 'SFML 3.0.2', ExpandConstant('{#SfmlDest}')) +
    ReadyLine(Space, NewLine, 'sfml\mingw', 'MinGW 4.2.0', ExpandConstant('{#Mingw420}')) +
    ReadyLine(Space, NewLine, 'qt\sdk', 'Qt 6.12.0', ExpandConstant('{#QtDest}')) +
    ReadyLine(Space, NewLine, 'qt\mingw', 'MinGW 13.1.0', ExpandConstant('{#Mingw1310}')) +
    ReadyLine(Space, NewLine, 'tools\cmake', 'CMake', ExpandConstant('{#CMakeDest}')) +
    ReadyLine(Space, NewLine, 'tools\ninja', 'Ninja', ExpandConstant('{#NinjaDest}'));

  Paths := '';
  if WizardIsComponentSelected('sfml\mingw') then Paths := Paths + Space + ExpandConstant('{#Mingw420}\bin') + NewLine;
  if WizardIsComponentSelected('qt\mingw') then Paths := Paths + Space + ExpandConstant('{#Mingw1310}\bin') + NewLine;
  if WizardIsComponentSelected('tools\cmake') then Paths := Paths + Space + ExpandConstant('{#CMakeDest}\bin') + NewLine;
  if WizardIsComponentSelected('tools\ninja') then Paths := Paths + Space + ExpandConstant('{#NinjaDest}') + NewLine;
  if Paths <> '' then
    Result := Result + NewLine + 'Will be added to the system PATH:' + NewLine + Paths;
end;

procedure CurStepChanged(CurStep: TSetupStep);
begin
  if CurStep <> ssPostInstall then
    Exit;

  TrackComponent('sfml\sdk');
  TrackComponent('sfml\mingw');
  TrackComponent('qt\sdk');
  TrackComponent('qt\mingw');
  TrackComponent('tools\cmake');
  TrackComponent('tools\ninja');

  if WizardIsComponentSelected('sfml\mingw') then AddPathEntry(ExpandConstant('{#Mingw420}\bin'));
  if WizardIsComponentSelected('qt\mingw') then AddPathEntry(ExpandConstant('{#Mingw1310}\bin'));
  if WizardIsComponentSelected('tools\cmake') then AddPathEntry(ExpandConstant('{#CMakeDest}\bin'));
  if WizardIsComponentSelected('tools\ninja') then AddPathEntry(ExpandConstant('{#NinjaDest}'));
end;

function InitializeUninstall: Boolean;
var
  List, Msg: String;
begin
  Result := True;
  if not RegQueryStringValue(HKEY_LOCAL_MACHINE, AppKey, 'Components', List) then
    Exit;

  Msg := 'Found installed:' + #13#10;
  if HasToken(List, 'sfml\sdk') then Msg := Msg + #13#10 + '- SFML 3.0.2';
  if HasToken(List, 'sfml\mingw') then Msg := Msg + #13#10 + '- MinGW 4.2.0';
  if HasToken(List, 'qt\sdk') then Msg := Msg + #13#10 + '- Qt 6.12.0';
  if HasToken(List, 'qt\mingw') then Msg := Msg + #13#10 + '- MinGW 13.1.0';
  if HasToken(List, 'tools\cmake') then Msg := Msg + #13#10 + '- CMake';
  if HasToken(List, 'tools\ninja') then Msg := Msg + #13#10 + '- Ninja';
  Msg := Msg + #13#10#13#10 + 'These will be deleted and the PATH entries setup added will be removed. Continue?';

  Result := SuppressibleMsgBox(Msg, mbConfirmation, MB_YESNO, IDYES) = IDYES;
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
var
  List: String;
begin
  if CurUninstallStep <> usPostUninstall then
    Exit;

  if RegQueryStringValue(HKEY_LOCAL_MACHINE, AppKey, 'Components', List) then
  begin
    if HasToken(List, 'sfml\mingw') then RemovePathEntry(ExpandConstant('{#Mingw420}\bin'));
    if HasToken(List, 'qt\mingw') then RemovePathEntry(ExpandConstant('{#Mingw1310}\bin'));
    if HasToken(List, 'tools\cmake') then RemovePathEntry(ExpandConstant('{#CMakeDest}\bin'));
    if HasToken(List, 'tools\ninja') then RemovePathEntry(ExpandConstant('{#NinjaDest}'));
  end;

  RegDeleteKeyIncludingSubkeys(HKEY_LOCAL_MACHINE, AppKey);
  RegDeleteKeyIfEmpty(HKEY_LOCAL_MACHINE, 'Software\QOQ');
end;
