unit MainForm;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  BlobViewer, SQLWindow,
  Classes, SysUtils, Math, Forms, SynEdit, ConsolePreferences, PreferencesDialog, Controls, Graphics, StdCtrls, ExtCtrls, ComCtrls, Buttons,
  Grids, Dialogs, Menus, IniFiles, Clipbrd, LMessages, DB, SQLDB, SQLDBLib, IBConnection, FBSession,
  ConnectionSettings, ConnectionDialog, LoginDialog, TableWindow, InspectorWindow,
  FirebirdServices, ServiceWindow, BackupRestoreDialog, DatabaseCreateDialog,
  DatabaseAdmin, ConsoleImages, DatabaseMetadata, MetadataWindow,
  ServerPropertiesDialog, ServerSession, ServerRegisterDialog, UserInfoDialog,
  DatabasePropertiesDialog, AppTheme, AboutDialog, FirebirdScriptParser, FBCompatibility, FBConnectionCompat, GuideCapture;

type
  TTemporaryServer=class
    Settings:TConnectionSettings;
  end;
  TDBCommand=(dcRegister,dcUnregister,dcConnect,dcConnectAs,dcDisconnect,dcCreate,dcDrop,
    dcMaintenance,dcBackupRestore,dcMetadata,dcUsers,dcProperties);
  TConsoleForm = class(TForm)
  published
    ToolBar1: TToolBar;
    ToolButton1: TToolButton;
    FServerLoginTool: TToolButton;
    FServerLogoutTool: TToolButton;
    ToolButton2: TToolButton;
    FCreateTool: TToolButton;
    ToolButton3: TToolButton;
    FConnectTool: TToolButton;
    FDisconnectTool: TToolButton;
    ToolButton4: TToolButton;
    ToolButton5: TToolButton;
    ToolButton6: TToolButton;
    FWindowButton: TToolButton;
    FStatus: TStatusBar;
    FLog: TMemo;
    FObjects: TTreeView;
    Splitter1: TSplitter;
    Panel1: TPanel;
    Panel2: TPanel;
    FHeading: TLabel;
    FList: TListView;
    MainMenu1: TMainMenu;
    MenuItem1: TMenuItem;
    MenuItem2: TMenuItem;
    MenuItem3: TMenuItem;
    MenuItem4: TMenuItem;
    MenuItem5: TMenuItem;
    MenuItem6: TMenuItem;
    MenuItem7: TMenuItem;
    MenuItem8: TMenuItem;
    MenuItem9: TMenuItem;
    MenuItem10: TMenuItem;
    MenuItem11: TMenuItem;
    MenuItem12: TMenuItem;
    MenuItem13: TMenuItem;
    MenuItem14: TMenuItem;
    MenuItem15: TMenuItem;
    MenuItem16: TMenuItem;
    MenuItem17: TMenuItem;
    MenuItem18: TMenuItem;
    MenuItem19: TMenuItem;
    MenuItem20: TMenuItem;
    MenuItem21: TMenuItem;
    MenuItem22: TMenuItem;
    MenuItem23: TMenuItem;
    MenuItem24: TMenuItem;
    MenuItem25: TMenuItem;
    MenuItem26: TMenuItem;
    MenuItem27: TMenuItem;
    MenuItem28: TMenuItem;
    MenuItem29: TMenuItem;
    MenuItem30: TMenuItem;
    MenuItem31: TMenuItem;
    MenuItem32: TMenuItem;
    MenuItem33: TMenuItem;
    MenuItem34: TMenuItem;
    MenuItem35: TMenuItem;
    MenuItem36: TMenuItem;
    MenuItem37: TMenuItem;
    MenuItem38: TMenuItem;
    MenuItem39: TMenuItem;
    MenuItem40: TMenuItem;
    MenuItem41: TMenuItem;
    MenuItem42: TMenuItem;
    MenuItem43: TMenuItem;
    MenuItem44: TMenuItem;
    MenuItem45: TMenuItem;
    MenuItem46: TMenuItem;
    MenuItem47: TMenuItem;
    MenuItem48: TMenuItem;
    MenuItem49: TMenuItem;
    MenuItem50: TMenuItem;
    MenuItem51: TMenuItem;
    MenuItem52: TMenuItem;
    MenuItem53: TMenuItem;
    MenuItem54: TMenuItem;
    MenuItem55: TMenuItem;
    MenuItem56: TMenuItem;
    MenuItem57: TMenuItem;
    MenuItem58: TMenuItem;
    PopupMenu1: TPopupMenu;
    MenuItem59: TMenuItem;
    MenuItem60: TMenuItem;
    MenuItem61: TMenuItem;
    PopupMenu2: TPopupMenu;
    procedure AboutClick(Sender: TObject);
    procedure AddSQLField(Sender: TObject);
    procedure AddSQLTable(Sender: TObject);
    procedure BackupClick(Sender:TObject);
    procedure BrowseObject(Sender: TObject);
    procedure BuilderGridChanged(Sender: TObject; ACol, ARow: Integer;
      const Value: string);
    procedure ClientInformation(Sender:TObject);
    procedure CloseCheck(Sender: TObject; var CanClose: Boolean);
    procedure CloseSQLClick(Sender:TObject);
    procedure CommitClick(Sender: TObject);
    procedure ConnectClick(Sender: TObject);
    procedure ConnectedUsers(Sender: TObject);
    procedure CreateDatabaseClick(Sender:TObject);
    procedure DatabaseMetadata(Sender: TObject);
    procedure DatabaseProperties(Sender: TObject);
    procedure DatabaseStatistics(Sender: TObject);
    procedure DeleteDatabaseClick(Sender:TObject);
    procedure DisconnectClick(Sender: TObject);
    procedure ExecuteClick(Sender: TObject);
    procedure ExportClick(Sender: TObject);
    procedure FetchAllClick(Sender:TObject);
    procedure FindSQLText(Sender:TObject);
    procedure HighlightOptionsClick(Sender:TObject);
    procedure ListOpen(Sender: TObject);
    procedure LoadSQL(Sender: TObject);
    procedure NewConnection(Sender: TObject);
    procedure NextQuery(Sender:TObject);
    procedure OpenSQL(Sender: TObject);
    procedure OptionsClick(Sender:TObject);
    procedure PopupOpening(Sender: TObject);
    procedure PrepareSQL(Sender:TObject);
    procedure PreviousQuery(Sender:TObject);
    procedure PrintSQL(Sender:TObject);
    procedure RefreshView(Sender:TObject);
    procedure RegisterServerClick(Sender:TObject);
    procedure RestoreClick(Sender:TObject);
    procedure RollbackClick(Sender: TObject);
    procedure SQLCatalogClick(Sender: TObject);
    procedure SQLChanged(Sender:TObject);
    procedure SQLWindowClosing(Sender:TObject; var ACloseAction:TCloseAction);
    procedure SaveProfile(Sender: TObject);
    procedure SaveSQL(Sender: TObject);
    procedure ServerLogClick(Sender:TObject);
    procedure ServerLoginClick(Sender:TObject);
    procedure ServerLogoutClick(Sender:TObject);
    procedure ServerPropertiesClick(Sender:TObject);
    procedure ShowDefinition(Sender: TObject);
    procedure SweepClick(Sender:TObject);
    procedure SwitchSQLWindow(Sender:TObject);
    procedure ToggleSystemData(Sender:TObject);
    procedure TreeMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X,Y: Integer);
    procedure UnregisterConnection(Sender:TObject);
    procedure UpdateBuilderSQL(Sender: TObject);
    procedure UpdateDBMenus(Sender:TObject);
    procedure UserListPopup(Sender:TObject);
    procedure UsersClick(Sender:TObject);
    procedure ValidateClick(Sender:TObject);
  private
    FUIReady:Boolean;

  public
    FSessionMenu:TMainMenu;
    FDBMenus:array[TDBCommand] of TMenuItem;
    FConnection: TIBConnection;
    FTransaction: TSQLTransaction;
    FLoader: TSQLDBLibraryLoader;
    FSettings: TConnectionSettings;
    FServerSession:TServerSession;
    FProfiles: TStringList;

    FSQLWindow: TSQLForm;

  public
    FSQL:TSynEdit;
        FSQLLog: TMemo;
    FSQLNormalizing:Boolean;

    function ValidateOptions(const Value:TConsolePreferences):Boolean;
  public
    FQueryHistory:TStringList;
    FQueryHistoryIndex:Integer;
    FQueryDraft:string;
    FQueryNavigating:Boolean;
    FPreviousQueryTool,FNextQueryTool:TToolButton;
    FGrid: TStringGrid;
    FReturnsRows, FUseParams: TCheckBox;
    FRemainingRows: TSQLQuery;
    FSQLCatalog, FSQLFields: TListBox;
    FUseTableAlias: TCheckBox;
    FBuilderTables: TStringList;
    FBuilderGrid: TStringGrid;
    FSQLTabs, FResultTabs: TPageControl;
    FBuilderSheet, FSQLSheet, FDataSheet, FPlanSheet, FStatsSheet,
      FErrorsSheet: TTabSheet;
    FSQLPlan, FSQLStats: TMemo;
    FSQLStatus: TStatusBar;

    FConfig: string;
    FSystemDataMenu:TMenuItem;

    FTables: TList;
    FImages:TImageList;
    FToolbarImages:TImageList;
    FFetchAllTool:TToolButton;
    FFetchAllMenu:TMenuItem;

    FWindowMenu:TPopupMenu;

    FListActions: Boolean;
    FContext: TPopupMenu;
    FPending: Boolean;
    FResultRows: Integer;
    function NewQuery: TSQLQuery;
    procedure Log(const S: string);
    procedure UpdateStatus;
    procedure RequireConnection;
    procedure RefreshObjects(Sender: TObject);

    procedure ConnectAdditional(const Candidate:TConnectionSettings;const Password:string);
    procedure NewSessionWindow(Sender:TObject);
    procedure CloseSessionTab(Sender:TObject);
    procedure ConnectDatabaseClick(Sender:TObject);
    procedure ConnectDatabaseAsClick(Sender:TObject);

    procedure AddQueryToHistory(const SQL:string);
    procedure UpdateQueryHistoryButtons;

    procedure HistoryPopup(Sender:TObject);
    procedure ChooseHistory(Sender:TObject);

    procedure AppendResultRow(Q:TSQLQuery; Row:Integer);

    procedure WindowMenuPopup(Sender:TObject);
    procedure WindowMenuClick(Sender:TObject);

    procedure RegisterDatabaseClick(Sender:TObject);

    procedure UpdateToolbarState;
    procedure RefreshTreeImages;
    procedure RebuildTree;
    procedure ReadProfile(const AName: string; out Settings: TConnectionSettings);
    procedure TreeChanged(Sender: TObject; Node: TTreeNode);

    procedure PopulateSQLCatalog;

    procedure OpenTable;
    procedure TableClosed(Sender:TObject; var CloseAction:TCloseAction);
    procedure OpenTableData(Sender:TObject);
    procedure OpenTableStatement(Sender:TObject);
    procedure CreateSelectSQL(Sender:TObject);
    procedure CopyObjectName(Sender:TObject);

    function SelectedConnectionSettings(out Settings:TConnectionSettings):Boolean;

    procedure UserActionClick(Sender:TObject);

    procedure LoginToServer(const Settings:TConnectionSettings);

    function ApplyServerProperties(const Original,Settings:TConnectionSettings):Boolean;
    procedure Maintenance(Operation:TServiceOperation);
    function ActiveSelection:Boolean;
    procedure ActionOpen(Sender: TObject);

    procedure ConnectTo(const Settings: TConnectionSettings; const Password: string);
    procedure EditConnection(const InitialSettings: TConnectionSettings);

    function EndSession: Boolean;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure RunGuideCapture(const ClientLibrary,DatabasePath,Directory:string);
    procedure RunSmokeTest(const ClientLibrary, DatabasePath, ReportPath: string);
    procedure OpenRegisteredSession(const ProfileName:string);
  end;

var

  ConsoleForm: TConsoleForm;

implementation

{$R *.lfm}

uses {$if defined(MULTIDB_TEST) and defined(LCLQt6)}qt6, qtwidgets,{$endif}
  ConsoleHostForm, FileInfo, LCLType, LazUTF8, Printers, PrintersDlgs, OSPrinters, ibase60dyn;

type
  TPlanQuery = class(TSQLQuery);
  TPlanCursor = class(TIBCursor);


function QuoteIdentifier(const S: string): string;
begin
  Result := '"' + StringReplace(S, '"', '""', [rfReplaceAll]) + '"';
end;

function CSVCell(const S: string): string;
begin
  Result := '"' + StringReplace(S, '"', '""', [rfReplaceAll]) + '"';
end;

function TreeServerLabel(const S:TConnectionSettings):string;
begin
  if Trim(S.ServerAlias)<>'' then Result:=S.ServerAlias else Result:=ServerLabel(S);
end;

constructor TConsoleForm.Create(AOwner:TComponent);
var I:TIniFile;K:Integer;C:TComponent;
begin
  inherited Create(AOwner);
  FConfig := ExpandFileName(ExtractFilePath(ParamStr(0)) + 'config/connections.ini');
  if not ForceDirectories(ExtractFileDir(FConfig)) then
    raise Exception.Create(UTF8Encode('設定フォルダーを作成できません: ')+ExtractFileDir(FConfig));
  FProfiles := TStringList.Create;FProfiles.OwnsObjects:=True;
  FQueryHistory:=TStringList.Create;
  FQueryHistoryIndex:=-1;
  FTables := TList.Create;
  FBuilderTables := TStringList.Create;
  FSettings := DefaultSettings;
  FServerSession:=TServerSession.Create;
  FResultRows := -1;
  FConnection := TFBCompatibleConnection.Create(Self);
  FConnection.LoginPrompt := False;
  FTransaction := TSQLTransaction.Create(Self);
  FTransaction.Database := FConnection;
  FConnection.Transaction := FTransaction;
  FLoader := TSQLDBLibraryLoader.Create(Self);
  FLoader.ConnectionType := 'Firebird';
  FImages:=CreateConsoleImages(Self);
  FToolbarImages:=CreateConsoleImages(Self,24);


  FSessionMenu:=MainMenu1;FContext:=PopupMenu1;FSystemDataMenu:=MenuItem11;
  FDBMenus[dcRegister]:=MenuItem26;FDBMenus[dcUnregister]:=MenuItem27;
  FDBMenus[dcConnect]:=MenuItem29;FDBMenus[dcConnectAs]:=MenuItem30;
  FDBMenus[dcDisconnect]:=MenuItem31;FDBMenus[dcCreate]:=MenuItem33;
  FDBMenus[dcDrop]:=MenuItem34;FDBMenus[dcMaintenance]:=MenuItem36;
  FDBMenus[dcBackupRestore]:=MenuItem40;FDBMenus[dcMetadata]:=MenuItem43;
  FDBMenus[dcUsers]:=MenuItem44;FDBMenus[dcProperties]:=MenuItem45;
  FStatus.Panels.Add.Width:=240;FStatus.Panels.Add.Width:=360;
  FStatus.Panels.Add.Width:=160;FStatus.Panels.Add.Width:=300;
  FSQLWindow:=TSQLForm.Create(Self);
  FSQLStatus:=FSQLWindow.FSQLStatus;
  FPreviousQueryTool:=FSQLWindow.FPreviousQueryTool;
  FNextQueryTool:=FSQLWindow.FNextQueryTool;
  FFetchAllTool:=FSQLWindow.FFetchAllTool;
  FUseParams:=FSQLWindow.FUseParams;
  FReturnsRows:=FSQLWindow.FReturnsRows;
  FSQLCatalog:=FSQLWindow.FSQLCatalog;
  FSQLFields:=FSQLWindow.FSQLFields;
  FUseTableAlias:=FSQLWindow.FUseTableAlias;
  FSQLTabs:=FSQLWindow.FSQLTabs;
  FBuilderSheet:=FSQLWindow.FBuilderSheet;
  FBuilderGrid:=FSQLWindow.FBuilderGrid;
  FSQLSheet:=FSQLWindow.FSQLSheet;
  FSQL:=FSQLWindow.FSQL;
  FResultTabs:=FSQLWindow.FResultTabs;
  FDataSheet:=FSQLWindow.FDataSheet;
  FGrid:=FSQLWindow.FGrid;
  FPlanSheet:=FSQLWindow.FPlanSheet;
  FSQLPlan:=FSQLWindow.FSQLPlan;
  FStatsSheet:=FSQLWindow.FStatsSheet;
  FSQLStats:=FSQLWindow.FSQLStats;
  FErrorsSheet:=FSQLWindow.FErrorsSheet;
  FSQLLog:=FSQLWindow.FSQLLog;
  if Assigned(ConsoleHost)then begin
    {$IFDEF LCLQt6}FSQLWindow.PopupMode:=pmNone;{$ELSE}
    FSQLWindow.PopupMode:=pmExplicit;FSQLWindow.PopupParent:=ConsoleHost;{$ENDIF}
  end;
  FFetchAllMenu:=FSQLWindow.MenuItem11;
  FWindowMenu:=TPopupMenu.Create(Self);FWindowMenu.Images:=FImages;FWindowMenu.OnPopup:=@WindowMenuPopup;
  FWindowButton.DropDownMenu:=FWindowMenu;FSQLWindow.ToolButton13.DropDownMenu:=FWindowMenu;
  FPreviousQueryTool.DropDownMenu:=TPopupMenu.Create(Self);FPreviousQueryTool.DropDownMenu.OnPopup:=@HistoryPopup;
  FNextQueryTool.DropDownMenu:=TPopupMenu.Create(Self);FNextQueryTool.DropDownMenu.OnPopup:=@HistoryPopup;
  FSQLWindow.ToolBar1.Images:=FToolbarImages;
  ToolBar1.Images:=FToolbarImages;FObjects.Images:=FImages;FList.SmallImages:=FImages;
  for K:=0 to ComponentCount-1 do begin C:=Components[K];if C is TMenu then TMenu(C).Images:=FImages;end;
  for K:=0 to FSQLWindow.ComponentCount-1 do begin C:=FSQLWindow.Components[K];if C is TMenu then TMenu(C).Images:=FImages;end;
  FSQLStatus.SimplePanel:=True;FSQLStatus.SimpleText:='未接続';
  FBuilderGrid.Cells[0,0]:='カラム';FBuilderGrid.Cells[1,0]:='別名';FBuilderGrid.Cells[2,0]:='テーブル';
  FBuilderGrid.Cells[3,0]:='表示';FBuilderGrid.Cells[4,0]:='ソート';FBuilderGrid.Cells[5,0]:='関数';FBuilderGrid.Cells[6,0]:='グループ';
  FBuilderGrid.ColWidths[0]:=190;FBuilderGrid.ColWidths[1]:=130;FBuilderGrid.ColWidths[2]:=150;
  FBuilderGrid.ColWidths[3]:=55;FBuilderGrid.ColWidths[4]:=85;FBuilderGrid.ColWidths[5]:=110;FBuilderGrid.ColWidths[6]:=85;
  FGrid.Cells[0,0]:='実行結果（最大1000行）';FSQLPlan.Lines.Text:='「前処理」で現在のSQLの実行計画を表示します。';
  FSQLTabs.ActivePage:=FSQLSheet;FSQLWindow.ActiveControl:=FSQL;
  FUIReady:=True;UpdateQueryHistoryButtons;
  ApplyModernTheme(Self);ApplyModernTheme(FSQLWindow);
  I:=TIniFile.Create(ExtractFileDir(FConfig)+PathDelim+'view.ini');
  try FSystemDataMenu.Checked:=I.ReadBool('View','SystemData',False);finally I.Free;end;
  I := TIniFile.Create(FConfig);
  try
    I.ReadSections(FProfiles);
  finally
    I.Free;
  end;
  if FProfiles.Count > 0 then ReadProfile(FProfiles[0], FSettings);
  FObjects.OnChange := @TreeChanged;
  RebuildTree;
  Log('接続先を選んで「接続」。SQLは「対話型SQL」で別ウィンドウに開きます。');
  UpdateStatus;
end;

destructor TConsoleForm.Destroy;
begin
  FUIReady:=False;
  FreeAndNil(FRemainingRows);
  if Assigned(FServerSession) then FreeAndNil(FServerSession);
  if Assigned(FObjects) then FObjects.OnChange := nil;
  if Assigned(FTables) then
  begin
    while FTables.Count>0 do begin TObject(FTables[0]).Free; FTables.Delete(0); end;
    FTables.Free;
  end;
  FProfiles.Free;
  FQueryHistory.Free;
  FBuilderTables.Free;
  inherited Destroy;
end;

procedure TConsoleForm.Log(const S: string);
var Line: string;
begin
  Line := FormatDateTime('hh:nn:ss', Now) + '  ' + S;
  FLog.Lines.Add(Line);
  FSQLLog.Lines.Add(Line);
end;

procedure TConsoleForm.UpdateStatus;
begin
  Caption:='FBConsole — Firebird 2.1 - 5 / 0.3.80';
  if FConnection.Connected then Caption:=FSettings.Name+' — '+Caption;
  if Parent is TTabSheet then begin
    if FConnection.Connected then TTabSheet(Parent).Caption:=FSettings.Name
    else TTabSheet(Parent).Caption:='未接続';
    ConsoleHost.PageChanged(nil);
  end;
  if not FConnection.Connected then FStatus.SimpleText := '未接続'
  else if FPending then FStatus.SimpleText := '接続中 / 未確定のSQLあり — コミットまたはロールバックしてください'
  else FStatus.SimpleText := UTF8Encode('接続中 / ') + FConnection.DatabaseName;
  if FConnection.Connected then
    FSQLWindow.Caption := UTF8Encode('対話型SQL — ') + FSettings.Name + ' / ' + ServerLabel(FSettings)
  else FSQLWindow.Caption := UTF8Encode('対話型SQL — 未接続');
  if not FConnection.Connected then FSQLStatus.SimpleText:='未接続'
  else FSQLStatus.SimpleText:=FConnection.DatabaseName;
  FStatus.Panels[0].Text:=UTF8Encode('サーバー: ')+ServerLabel(FSettings);
  FStatus.Panels[1].Text:=UTF8Encode('データベース: ')+FSettings.Name;
  FStatus.Panels[2].Text:=UTF8Encode('ユーザー: ')+FSettings.UserName;
  if (FProfiles.Count=0) and not FConnection.Connected then begin
    FStatus.Panels[0].Text:='サーバー: ';FStatus.Panels[1].Text:='データベース: ';FStatus.Panels[2].Text:='ユーザー: ';
  end;
  if FPending then FStatus.Panels[3].Text:='未確定のSQLあり'
  else if FConnection.Connected then FStatus.Panels[3].Text:='接続中' else FStatus.Panels[3].Text:='未接続';
  UpdateToolbarState;
end;

procedure TConsoleForm.UpdateDBMenus(Sender:TObject);
var N:TTreeNode;S:TConnectionSettings;HasServer,HasDB,Online,Services:Boolean;
begin
  if not FUIReady then Exit;
  N:=FObjects.Selected;
  while (N<>nil) and (PtrUInt(N.Data)<>200) and (PtrUInt(N.Data)<>300) do N:=N.Parent;
  HasServer:=(N<>nil) and SelectedConnectionSettings(S);
  HasDB:=False;Online:=False;
  if HasServer then begin
    HasDB:=(PtrUInt(N.Data) in [200,300]) and (S.Database<>'');
    Online:=HasDB and (PtrUInt(N.Data)=200) and FConnection.Connected and SameText(FSettings.Name,S.Name);
  end;
  Services:=HasServer and (S.Mode<>cmConnectionString);
  FDBMenus[dcUnregister].Enabled:=False;
  if HasDB then
    FDBMenus[dcUnregister].Enabled:=(PtrUInt(N.Data)=200) and (N=FObjects.Selected) and (FProfiles.IndexOf(S.Name)>=0);
  FDBMenus[dcConnect].Enabled:=HasDB and not Online;
  FDBMenus[dcConnectAs].Enabled:=HasDB;
  FDBMenus[dcDisconnect].Enabled:=Online;
  FDBMenus[dcCreate].Enabled:=Services;
  FDBMenus[dcDrop].Enabled:=HasDB and Services;
  FDBMenus[dcMaintenance].Enabled:=Online;
  FDBMenus[dcMaintenance].Items[1].Enabled:=Services;
  FDBMenus[dcMaintenance].Items[2].Enabled:=Services;
  FDBMenus[dcBackupRestore].Enabled:=Online and Services;
  FDBMenus[dcMetadata].Enabled:=Online;FDBMenus[dcUsers].Enabled:=Online;FDBMenus[dcProperties].Enabled:=Online;
end;

procedure TConsoleForm.UpdateToolbarState;
begin
  UpdateDBMenus(nil);
  FConnectTool.Enabled:=FDBMenus[dcConnect].Enabled;
  FDisconnectTool.Enabled:=FDBMenus[dcDisconnect].Enabled;
  FCreateTool.Enabled:=FDBMenus[dcCreate].Enabled;
  FServerLoginTool.Enabled:=FCreateTool.Enabled and not FServerSession.IsLoggedIn;
  FServerLogoutTool.Enabled:=FServerSession.IsLoggedIn;
end;

procedure TConsoleForm.RequireConnection;
begin
  if not FConnection.Connected then
    raise Exception.Create('先にデータベースへ接続してください。');
end;

function TConsoleForm.NewQuery: TSQLQuery;
begin
  Result := TSQLQuery.Create(nil);
  Result.Database := FConnection;
  Result.Transaction := FTransaction;
  Result.ReadOnly := True;
  Result.ParamCheck := False;
end;


procedure TConsoleForm.NewSessionWindow(Sender:TObject);
begin
  ConsoleHost.AddSession;
end;

procedure TConsoleForm.CloseSessionTab(Sender:TObject);
begin
  if Parent is TTabSheet then
    Application.QueueAsyncCall(@ConsoleHost.RemoveTab,PtrInt(Parent));
end;

procedure TConsoleForm.OpenRegisteredSession(const ProfileName:string);
var S:TConnectionSettings; UserName,Role,Password:string;
begin
  if FProfiles.IndexOf(ProfileName)<0 then begin
    MessageDlg('接続設定が見つかりません: '+ProfileName,mtError,[mbOK],0);
    Exit;
  end;
  ReadProfile(ProfileName,S);
  if S.Database='' then begin EditConnection(S);Exit;end;
  UserName:=S.UserName;Role:=S.Role;Password:='';
  try
    if not AskLogin(Self,ServerLabel(S),UserName,Role,Password,True) then Exit;
    S.UserName:=UserName;S.Role:=Role;
    ConnectTo(S,Password);
  finally Password:='';end;
end;

procedure TConsoleForm.ConnectClick(Sender: TObject);
var Candidate: TConnectionSettings; N: TTreeNode; Password,UserName,Role:string; I:Integer; Login:TServerSession;
begin
  if not FUIReady then Exit;
  Candidate := FSettings;
  N := FObjects.Selected;
  while (N <> nil) and (PtrUInt(N.Data) <> 200) and (PtrUInt(N.Data) <> 300) do N := N.Parent;
  if (N<>nil) and (PtrUInt(N.Data)=300) then begin
    if not SelectedConnectionSettings(Candidate) then Candidate:=FSettings;
    if Candidate.Database='' then begin EditConnection(Candidate);Exit;end;
    N:=nil;
  end;
  if (N <> nil) and (N.Text <> FSettings.Name) and (FProfiles.IndexOf(N.Text) >= 0) then
    ReadProfile(N.Text, Candidate);
  if ((Sender=FDBMenus[dcConnect]) or (Sender=FConnectTool)) and (N<>nil) and (FProfiles.IndexOf(N.Text)>=0) then ReadProfile(N.Text,Candidate);
  if FConnection.Connected and SameText(Candidate.Name,FSettings.Name) and
     (Sender<>FDBMenus[dcConnectAs]) then begin OpenSQL(nil);Exit;end;
  if Candidate.Database='' then begin
    if FConnection.Connected then ConsoleHost.SessionForConnection.EditConnection(Candidate)
    else EditConnection(Candidate);
    Exit;
  end;
  Password:='';UserName:=Candidate.UserName;Role:=Candidate.Role;
  try
    Login:=FServerSession;
    if Assigned(ConsoleHost) then
      for I:=0 to ConsoleHost.Pages.PageCount-1 do begin
        Login:=TConsoleForm(ConsoleHost.Pages.Pages[I].Controls[0]).FServerSession;
        if Login.Matches(Candidate) then Break;
      end;
    if (Sender<>FDBMenus[dcConnectAs]) and Login.GetLoginCredentials(Candidate,UserName,Password,Role) then begin
      Candidate.UserName:=UserName;Candidate.Role:=Role;
    end else begin
      if not AskLogin(Self,ServerLabel(Candidate),UserName,Role,Password,Sender<>FDBMenus[dcConnect]) then Exit;
      Candidate.UserName:=UserName;Candidate.Role:=Role;
    end;
    ConnectAdditional(Candidate,Password);
  finally Password:='';UserName:='';Role:='';end;
end;

procedure TConsoleForm.ConnectAdditional(const Candidate:TConnectionSettings;const Password:string);
begin
  if FConnection.Connected then ConsoleHost.SessionForConnection.ConnectTo(Candidate,Password)
  else ConnectTo(Candidate,Password);
end;

procedure TConsoleForm.ConnectDatabaseClick(Sender:TObject);
begin ConnectClick(FDBMenus[dcConnect]);end;

procedure TConsoleForm.ConnectDatabaseAsClick(Sender:TObject);
begin ConnectClick(FDBMenus[dcConnectAs]);end;

procedure TConsoleForm.EditConnection(const InitialSettings: TConnectionSettings);
var D: TConnectionDialog; Candidate: TConnectionSettings; Password: string;
    Save: Boolean;
begin
  Candidate := InitialSettings;
  D := TConnectionDialog.Create(Self);
  try
    if not D.Execute(Candidate, Password, Save) then Exit;
    if FConnection.Connected and (not EndSession) then Exit;
    if Save then
    begin
      WriteSettings(FConfig, Candidate);
      if FProfiles.IndexOf(Candidate.Name) < 0 then FProfiles.Add(Candidate.Name);
    end;
    ConnectTo(Candidate, Password);
  finally
    Password := '';
    D.Free;
  end;
end;

procedure TConsoleForm.ConnectTo(const Settings: TConnectionSettings; const Password: string);
var K:Integer;
begin
  if FServerSession.IsLoggedIn and not SameText(ExpandFileName(FLoader.LibraryName),ExpandFileName(Settings.ClientLibrary)) then
    raise Exception.Create('サーバーへログイン中です。クライアントライブラリを変更する前にログアウトしてください。');
  FSettings := Settings;
  try
    if not FileExists(FSettings.ClientLibrary) then
      raise Exception.Create('Firebirdのクライアントライブラリをフルパスで指定してください。');
    FLoader.Enabled := False;
    if Assigned(ConsoleHost) then ConsoleHost.CheckLibrary(FSettings.ClientLibrary);
    FLoader.LibraryName := FSettings.ClientLibrary;
    FLoader.Enabled := True;
    FConnection.HostName := '';
    FConnection.DatabaseName := ConnectionString(FSettings);
    FConnection.UserName := FSettings.UserName;
    FConnection.Password := Password;
    FConnection.Role := FSettings.Role;
    FConnection.CharSet := 'UTF8';
    FConnection.Dialect := 3;
    FConnection.Open;
    FConnection.Password := '';
    ConfigureFirebird(FConnection, FTransaction);
    FBuilderTables.Clear;
    FBuilderGrid.RowCount:=2;
    for K:=0 to FBuilderGrid.ColCount-1 do
      FBuilderGrid.Cells[K,1]:='';
    Log('Firebird '+FirebirdCapabilities(FConnection).Version+'へ接続しました。');
    if FirebirdCapabilities(FConnection).Major>=4 then Log('SQLDBで扱えない拡張型は、精度を保った文字列として取得します。');
    RefreshObjects(nil);
    PopulateSQLCatalog;
  except
    on E: Exception do
    begin
      if FTransaction.Active then FTransaction.Rollback;
      FConnection.Close;
      FConnection.Password := '';
      Log(UTF8Encode('接続失敗: ') + E.Message);
      RebuildTree;
    end;
  end;
  UpdateStatus;
end;

function TConsoleForm.EndSession: Boolean;
var K:Integer;
begin
  Result := False;
  for K:=0 to FTables.Count-1 do
    if not TTableWindow(FTables[K]).PrepareClose then Exit;
  if FPending and not ((ParamCount=4) and (ParamStr(1)='--smoke-test')) and (MessageDlg('未確定のSQL',
    '未確定の変更をロールバックして切断しますか？', mtConfirmation,
    [mbYes, mbNo], 0) <> mrYes) then Exit;
  FreeAndNil(FRemainingRows);
  while FTables.Count>0 do begin TObject(FTables[0]).Free;FTables.Delete(0);end;
  if FTransaction.Active then FTransaction.Rollback;
  FConnection.Close;
  FConnection.Password := '';
  FPending := False;
  FBuilderTables.Clear;
  FBuilderGrid.RowCount:=2;
  PopulateSQLCatalog;
  RebuildTree;
  FResultRows := -1;
  FSQLWindow.Hide;
  UpdateStatus;
  Result := True;
end;

procedure TConsoleForm.DisconnectClick(Sender: TObject);
begin
  if not FUIReady then Exit;
  if EndSession then Log('切断しました。');
end;

procedure TConsoleForm.CloseCheck(Sender: TObject; var CanClose: Boolean);
begin
  if not FUIReady then Exit;
  CanClose := EndSession;
end;

procedure TConsoleForm.RegisterServerClick(Sender:TObject);
var Settings,Existing:TConnectionSettings;I:Integer;Picker:TOpenDialog;
    Form:TServerRegisterDialog;SaveAlias,LoggedIn:Boolean;Password:string;Temporary:TTemporaryServer;
begin
  if not FUIReady then Exit;
  Settings:=DefaultSettings;Settings.ClientLibrary:=FSettings.ClientLibrary;
  Password:='';LoggedIn:=False;Form:=TServerRegisterDialog.Create(Self);
  try
    try
      if not Form.Execute(Settings,SaveAlias,Password) then Exit;
      if FProfiles.IndexOf(Settings.Name)>=0 then raise Exception.Create('この登録名は既に使用されています。');
      for I:=0 to FProfiles.Count-1 do begin
        ReadProfile(FProfiles[I],Existing);
        if (Existing.Mode=Settings.Mode) and SameText(Existing.Host,Settings.Host) and
          (Existing.Port=Settings.Port) then raise Exception.Create('同じサーバーが既に登録されています。');
        if SameText(Existing.ServerAlias,Settings.ServerAlias) then raise Exception.Create('このエイリアスは既に使用されています。');
        if (not FileExists(Settings.ClientLibrary)) and FileExists(Existing.ClientLibrary) then Settings.ClientLibrary:=Existing.ClientLibrary;
      end;
      if not FileExists(Settings.ClientLibrary) then begin
        Picker:=TOpenDialog.Create(Self);
        try
          Picker.Title:='Firebirdクライアントライブラリ';Picker.Filter:='Firebird client|fbclient.dll;libfbclient.so*|All files|*';
          if not Picker.Execute then Exit;
          Settings.ClientLibrary:=Picker.FileName;
        finally Picker.Free;end;
      end;
      if Password<>'' then begin
        if FServerSession.IsLoggedIn then raise Exception.Create('先に現在のサーバーからログアウトしてください。');
        if not FConnection.Connected then begin
          if Assigned(ConsoleHost) then ConsoleHost.CheckLibrary(Settings.ClientLibrary);
      FLoader.Enabled:=False;FLoader.LibraryName:=Settings.ClientLibrary;FLoader.Enabled:=True;
        end;
        FServerSession.Login(Settings,Settings.UserName,Password,'');LoggedIn:=True;
      end;
      try
        if SaveAlias then begin
          WriteSettings(FConfig,Settings);FProfiles.Add(Settings.Name);
        end else begin
          Temporary:=TTemporaryServer.Create;Temporary.Settings:=Settings;
          FProfiles.AddObject(Settings.Name,Temporary);
        end;
      except
        if LoggedIn then FServerSession.Logout;
        raise;
      end;
      RebuildTree;
      if LoggedIn then Log('サーバーに登録・接続しました: '+Settings.Name)
      else Log('サーバーを登録しました: '+Settings.Name);
    except on E:Exception do MessageDlg('サーバーの登録と接続',E.Message,mtError,[mbOK],0);end;
  finally Password:='';Form.Free;end;
end;

procedure TConsoleForm.NewConnection(Sender: TObject);
var Candidate: TConnectionSettings; D:TConnectionDialog; Password:string;
    Save:Boolean; I:TIniFile;
begin
  if not FUIReady then Exit;
  Candidate := DefaultSettings;
  Candidate.ClientLibrary := FSettings.ClientLibrary;
  if (Sender=FDBMenus[dcRegister]) and (FObjects.Selected<>nil) and
     (PtrUInt(FObjects.Selected.Data)<>400) and SelectedConnectionSettings(Candidate) then begin
    Candidate.Name:='';Candidate.Database:='';
  end;
  D:=TConnectionDialog.Create(Self);D.RegistrationMode;Password:='';
  try
    if not D.Execute(Candidate,Password,Save) then Exit;
    if not Save then begin
      MessageDlg('接続先の登録','登録するには「接続設定を保存」を選択してください。',mtInformation,[mbOK],0);
      Exit;
    end;
    I:=TIniFile.Create(FConfig);
    try
      if I.SectionExists(Candidate.Name) and
        (MessageDlg('接続先の上書き','同じ登録名の設定を置き換えますか？',mtConfirmation,[mbYes,mbNo],0)<>mrYes) then Exit;
    finally I.Free;end;
    WriteSettings(FConfig,Candidate);
    if FProfiles.IndexOf(Candidate.Name)<0 then FProfiles.Add(Candidate.Name);
    RebuildTree;
    Log('接続先を登録しました: '+Candidate.Name);
  finally
    Password:='';D.Free;
  end;
end;

procedure TConsoleForm.RegisterDatabaseClick(Sender:TObject);
begin NewConnection(FDBMenus[dcRegister]);end;

procedure TConsoleForm.UnregisterConnection(Sender:TObject);
var N:TTreeNode; ProfileName:string; I:TIniFile; WasCurrent,WholeServer:Boolean;
    Target,Profile:TConnectionSettings;Targets:TStringList;K:Integer;ConfirmText:string;
begin
  if not FUIReady then Exit;
  N:=FObjects.Selected;
  WholeServer:=(N<>nil) and (PtrUInt(N.Data)=300);
  if WholeServer then begin
    if not SelectedConnectionSettings(Target) then Exit;
    ProfileName:=Target.Name;
  end else begin
    if (N=nil) or (PtrUInt(N.Data)<>200) then begin
      MessageDlg('登録解除','ツリーで登録済みサーバーまたはデータベースを選択してください。',mtInformation,[mbOK],0);
      Exit;
    end;
    ProfileName:=N.Text;
    ReadProfile(ProfileName,Target);
  end;
  Targets:=TStringList.Create;
  I:=TIniFile.Create(FConfig);
  try
    if WholeServer then begin
      for K:=0 to FProfiles.Count-1 do begin
        ReadProfile(FProfiles[K],Profile);
        if (Profile.Mode=Target.Mode) and SameText(Profile.Host,Target.Host) and
           (Profile.Port=Target.Port) and (I.SectionExists(FProfiles[K]) or (FProfiles.Objects[K] is TTemporaryServer)) then Targets.Add(FProfiles[K]);
      end;
    end else if I.SectionExists(ProfileName) then Targets.Add(ProfileName);
    if Targets.Count=0 then begin
      MessageDlg('登録解除','サンプル接続設定、または登録済みの接続設定がありません。',mtInformation,[mbOK],0);
      Targets.Free;Exit;
    end;
  finally I.Free;end;
  ConfirmText:=Targets.Text;
  if WholeServer then ConfirmText:='このサーバーに登録された次の接続設定を解除します:'+LineEnding+ConfirmText
  else ConfirmText:=ProfileName+' の登録を削除しますか？';
  if MessageDlg('サーバーの登録解除',ConfirmText,mtConfirmation,[mbYes,mbNo],0)<>mrYes then begin Targets.Free;Exit;end;
  WasCurrent:=Targets.IndexOf(FSettings.Name)>=0;
  if WasCurrent and FConnection.Connected and not EndSession then begin Targets.Free;Exit;end;
  if FServerSession.IsLoggedIn and FServerSession.Matches(Target) then FServerSession.Logout;
  I:=TIniFile.Create(FConfig);
  try
    for K:=0 to Targets.Count-1 do begin
      I.EraseSection(Targets[K]);FProfiles.Delete(FProfiles.IndexOf(Targets[K]));
    end;
    I.UpdateFile;
  finally I.Free;Targets.Free;end;
  if WasCurrent then begin
    FSettings:=DefaultSettings;
  end;
  RebuildTree;
  Log('サーバー／接続設定の登録を解除しました: '+ProfileName);
end;

procedure TConsoleForm.RefreshTreeImages;
var
  OnlineServers: TStringList;
  Profile: TConnectionSettings;
  Index: Integer;
begin
  OnlineServers := TStringList.Create;
  try
    OnlineServers.CaseSensitive := True;
    if FConnection.Connected then
      OnlineServers.Add(TreeServerLabel(FSettings));
    if FServerSession.IsLoggedIn then
      for Index := 0 to FProfiles.Count - 1 do
      begin
        ReadProfile(FProfiles[Index], Profile);
        if FServerSession.Matches(Profile) then
          OnlineServers.Add(TreeServerLabel(Profile));
      end;
    AssignTreeImages(FObjects, OnlineServers, FConnection.Connected, FSettings.Name);
    if Assigned(ConsoleHost) then ConsoleHost.QueueRefresh;
  finally
    OnlineServers.Free;
  end;
end;

procedure TConsoleForm.RebuildTree;
var Names: TStringList; Root, Server, N, DBNode, Folder, SelectedServer, FirstServer: TTreeNode;
    S: TConnectionSettings; I: Integer; LabelText: string;ServerOnline:Boolean;
begin
  FObjects.OnChange := nil;
  FList.Items.Clear;
  FObjects.Items.BeginUpdate;
  Names := TStringList.Create;
  try
    FObjects.Items.Clear;
    Root := FObjects.Items.Add(nil, 'InterBase/Firebird サーバ');
    Root.Data := Pointer(PtrUInt(400));
    SelectedServer:=nil;FirstServer:=nil;
    Names.Assign(FProfiles);
    if FConnection.Connected and (Names.IndexOf(FSettings.Name)<0) then Names.Add(FSettings.Name);
    for I := 0 to Names.Count - 1 do
    begin
      if Names[I] = FSettings.Name then S := FSettings
      else ReadProfile(Names[I], S);
      LabelText := TreeServerLabel(S);
      Server := nil;
      N := Root.GetFirstChild;
      while N <> nil do
      begin
        if N.Text = LabelText then begin Server := N; Break; end;
        N := N.GetNextSibling;
      end;
      if Server = nil then
      begin
        Server := FObjects.Items.AddChild(Root, LabelText);
        Server.Data := Pointer(PtrUInt(300));
      end;
      if FirstServer=nil then FirstServer:=Server;
      if SameText(S.Name,FSettings.Name) or
        (FServerSession.IsLoggedIn and FServerSession.Matches(S)) then SelectedServer:=Server;
      ServerOnline:=(FConnection.Connected and (S.Mode=FSettings.Mode) and SameText(S.Host,FSettings.Host) and (S.Port=FSettings.Port)) or
        (FServerSession.IsLoggedIn and FServerSession.Matches(S));
      if ServerOnline then begin
        Folder:=Server.GetFirstChild;
        if (Folder=nil) or (PtrUInt(Folder.Data)<>350) then begin
          Folder:=FObjects.Items.AddChild(Server,'データベース');Folder.Data:=Pointer(PtrUInt(350));
          N:=FObjects.Items.AddChild(Server,'バックアップ');N.Data:=Pointer(PtrUInt(501));
          N:=FObjects.Items.AddChild(Server,'サーバーログ');N.Data:=Pointer(PtrUInt(502));
          N:=FObjects.Items.AddChild(Server,'ユーザー');N.Data:=Pointer(PtrUInt(503));
        end;
        if Trim(S.Database)<>'' then begin
          DBNode:=Folder.GetFirstChild;
          while DBNode<>nil do begin
            if (PtrUInt(DBNode.Data)=200) and SameText(DBNode.Text,S.Name) then Break;
            DBNode:=DBNode.GetNextSibling;
          end;
          if DBNode=nil then begin
            DBNode:=FObjects.Items.AddChild(Folder,S.Name);
            DBNode.Data:=Pointer(PtrUInt(200));
          end;
        end;
        Server.Expand(False);
        Folder.Expand(False);
      end;
    end;
    Root.Expand(False);
    if SelectedServer=nil then SelectedServer:=FirstServer;
    if SelectedServer<>nil then FObjects.Selected:=SelectedServer
    else FObjects.Selected:=Root;
  finally
    Names.Free;
    FObjects.Items.EndUpdate;
    FObjects.OnChange := @TreeChanged;
  end;
  RefreshTreeImages;
  TreeChanged(nil, FObjects.Selected);
end;

procedure TConsoleForm.ReadProfile(const AName: string; out Settings: TConnectionSettings);
var Index:Integer;
begin
  Index:=FProfiles.IndexOf(AName);
  if (Index>=0) and (FProfiles.Objects[Index] is TTemporaryServer) then
    Settings:=TTemporaryServer(FProfiles.Objects[Index]).Settings
  else ReadSettings(FConfig,AName,Settings);
end;

procedure TConsoleForm.TreeChanged(Sender: TObject; Node: TTreeNode);
var Child: TTreeNode; Item: TListItem; Kind: PtrUInt;I:Integer;Q:TSQLQuery;LegacyUsers:TServerUsers;
  procedure SetColumns(const Captions: array of string);
  var J: Integer;
  begin
    FList.Columns.BeginUpdate;
    try
      FList.Columns.Clear;
      for J:=Low(Captions) to High(Captions) do begin
        with FList.Columns.Add do begin
          Caption:=Captions[J];
          case J of
            0: Width:=200;
            1: Width:=180;
            else Width:=160;
          end;
        end;
      end;
    finally FList.Columns.EndUpdate;end;
  end;
  procedure AddAction(const Caption,Description:string;Image,ActionID:Integer);
  begin
    Item:=FList.Items.Add;
    Item.Caption:=Caption;
    Item.ImageIndex:=Image;
    Item.Data:=Pointer(PtrUInt(ActionID));
    Item.SubItems.Add(Description);
  end;
  procedure AddNode(N: TTreeNode);
  begin
    Item := FList.Items.Add;
    Item.Caption := N.Text;
    Item.ImageIndex:=N.ImageIndex;
    Item.Data := N;
  end;
begin
  FList.Items.BeginUpdate;
  try
    FList.Items.Clear;
    FListActions:=False;
    if Node = nil then Exit;
    FHeading.Caption := Node.Text;
    Kind:=PtrUInt(Node.Data);
    if Kind=300 then begin
      SetColumns(['アクション','説明']);
      FListActions:=True;
      AddAction('サーバーへログイン','選択したサーバーへログインします',icConnect,14);
      if FServerSession.IsLoggedIn then
        AddAction('サーバーからログアウト','ログイン中のサーバーからログアウトします',icDisconnect,15);
      AddAction('サーバーのプロパティ','サーバーの接続情報と状態を表示します',icProperties,16);
      AddAction('サーバーログ','サーバーのログを表示します',icLog,17);
      AddAction('データベースへ接続','登録済みデータベースへ接続します',icDatabaseConnect,18);
    end else if Kind=200 then begin
      SetColumns(['アクション','説明']);
      FListActions:=True;
      if FConnection.Connected and ActiveSelection then begin
        AddAction('データベースから切断','現在のデータベースから切断します',icDisconnect,1);
        AddAction('データベースの統計','データベースの統計情報を表示します',icProperties,3);
        AddAction('データベースのスイープ','データベースのスイープを実行します',icRefresh,8);
        AddAction('バックアップ','データベースをバックアップします',icBackup,6);
        AddAction('リストア','バックアップからデータベースを復元します',icRestore,7);
        AddAction('メタデータの表示','データベースのメタデータを表示します',icLog,10);
        AddAction('接続中のユーザー','現在のデータベースに接続しているユーザーを表示します',icUsers,4);
        AddAction('対話型SQL','SQLを入力して実行します',icSQL,5);
        AddAction('データベースのプロパティ','データベースのプロパティを表示します',icProperties,2);
      end else begin
        AddAction('データベースへ接続','選択したデータベースへ接続します',icDatabaseConnect,11);
        AddAction('データベースの登録解除','登録済みデータベースの接続設定を削除します',icDatabaseOffline,12);
        AddAction('データベースの削除','サーバー上のデータベースを削除します',icDatabaseOffline,13);
        AddAction('データベースのプロパティ','データベースの接続設定を表示します',icProperties,2);
      end;
    end else if (Kind=503) and FConnection.Connected and ActiveSelection then begin
      SetColumns(['ユーザー名','名','ミドルネーム','姓']);
      if not FirebirdCapabilities(FConnection).HasRelation('SEC$USERS')then begin
        if not FServerSession.IsLoggedIn then LoginToServer(FSettings);
        FServerSession.ReadUsers(LegacyUsers);
        for I:=0 to High(LegacyUsers)do begin
          Item:=FList.Items.Add;Item.Caption:=LegacyUsers[I].UserName;Item.ImageIndex:=icUsers;
          Item.SubItems.Add(LegacyUsers[I].FirstName);Item.SubItems.Add(LegacyUsers[I].MiddleName);Item.SubItems.Add(LegacyUsers[I].LastName);
        end;
      end else begin
      Q:=NewQuery;
      try
        Q.SQL.Text:='SELECT SEC$USER_NAME, SEC$FIRST_NAME, SEC$MIDDLE_NAME, SEC$LAST_NAME FROM SEC$USERS ORDER BY SEC$USER_NAME';
        Q.Open;
        while not Q.EOF do begin
          Item:=FList.Items.Add;Item.Caption:=Trim(Q.Fields[0].AsString);
          Item.ImageIndex:=icUsers;
          for I:=1 to 3 do Item.SubItems.Add(Trim(Q.Fields[I].AsString));
          Q.Next;
        end;
      finally Q.Free;end;
      end;
    end else if (Kind=11) and (FObjects.Selected<>nil) then begin
      SetColumns(['ルーチン名','種類']);
      Child:=Node.GetFirstChild;
      while Child<>nil do begin
        Item:=FList.Items.Add;
        Item.Caption:=Child.Text;
        Item.ImageIndex:=icFunction;
        if PtrUInt(Child.Data)=13 then Item.SubItems.Add('関数')
        else Item.SubItems.Add('プロシージャ');
        Item.Data:=Child;
        Child:=Child.GetNextSibling;
      end;
    end else if (Kind=108) and FConnection.Connected and ActiveSelection then begin
      SetColumns(['関数名','モジュール','エンジン','エントリーポイント','説明']);
      FList.Columns[0].Width:=150;
      FList.Columns[1].Width:=180;
      FList.Columns[2].Width:=100;
      FList.Columns[3].Width:=180;
      FList.Columns[4].Width:=300;
      Q:=NewQuery;
      try
        try
          Q.SQL.Text:=ExternalFunctionsSQL(FConnection,False);
          Q.Open;
          while not Q.EOF do begin
            Item:=FList.Items.Add;
            Item.Caption:=TrimRight(Q.Fields[0].AsString);
            Item.ImageIndex:=icFunction;
            for I:=1 to 4 do Item.SubItems.Add(TrimRight(Q.Fields[I].AsString));
            Q.Next;
          end;
        except
          { Preserve navigation even when metadata details cannot be read. }
          FList.Items.Clear;
        end;
        if FList.Items.Count=0 then begin
          SetColumns(['名前']);
          Child:=Node.GetFirstChild;
          while Child<>nil do begin AddNode(Child);Child:=Child.GetNextSibling;end;
        end;
      finally Q.Free;end;
    end else if (Kind>0) and (Kind<100) and (FObjects.Selected.Parent<>nil) then begin
      SetColumns(['アクション','説明']);
      FListActions:=True;
      AddAction('開く','選択したデータベースオブジェクトを開きます',FObjects.Selected.ImageIndex,21);
      AddAction('定義／メタデータを表示','選択したオブジェクトの定義と属性を表示します',icProperties,22);
      AddAction('対話型SQL','SQLを入力して実行します',icSQL,23);
    end else begin
      FListActions:=False;
      SetColumns(['名前']);
      Child := Node.GetFirstChild;
      if Child = nil then begin
        if Kind < 100 then AddNode(Node);
      end else
        while Child <> nil do begin AddNode(Child);Child := Child.GetNextSibling;end;
    end;
  finally
    FList.Items.EndUpdate;
    UpdateToolbarState;
    if Assigned(ConsoleHost) and not ConsoleHost.FExplorerBusy then ConsoleHost.QueueRefresh;
  end;
end;

procedure TConsoleForm.ListOpen(Sender: TObject);
var Node: TTreeNode;
begin
  if not FUIReady then Exit;
  if FList.Selected = nil then Exit;
  if FListActions then begin ActionOpen(nil);Exit;end;
  Node := TTreeNode(FList.Selected.Data);
  FObjects.Selected := Node;
  BrowseObject(nil);
end;

procedure TConsoleForm.CloseSQLClick(Sender:TObject);
begin
  if not FUIReady then Exit;
  {$IFDEF LCLQt6}
  TSQLForm(FSQLWindow).RequestHide;
  {$ELSE}
  FSQLWindow.Close;
  {$ENDIF}
end;

procedure TConsoleForm.SQLWindowClosing(Sender:TObject; var ACloseAction:TCloseAction);
begin
  if not FUIReady then Exit;
  ACloseAction:=caHide;
end;

procedure TConsoleForm.OpenSQL(Sender: TObject);
begin
  if not FUIReady then Exit;
  FSQLTabs.ActivePage:=FSQLSheet;
  if FSQLWindow.WindowState=wsMinimized then FSQLWindow.WindowState:=wsNormal;
  FSQLWindow.Show;
  FSQLWindow.BringToFront;
  if FSQL.CanFocus then FSQL.SetFocus;
end;

procedure TConsoleForm.PopulateSQLCatalog;
var Q:TSQLQuery;
begin
  FSQLCatalog.Items.BeginUpdate;
  try
    FSQLCatalog.Items.Clear;
    FSQLFields.Items.Clear;
    if not FConnection.Connected then Exit;
    Q:=NewQuery;
    try
      Q.SQL.Text:='SELECT TRIM(RDB$RELATION_NAME) AS RELATION_NAME FROM RDB$RELATIONS';
      if not FSystemDataMenu.Checked then Q.SQL.Add('WHERE COALESCE(RDB$SYSTEM_FLAG,0)=0');
      Q.SQL.Add('ORDER BY RDB$RELATION_NAME');
      Q.Open;
      while not Q.EOF do begin
        FSQLCatalog.Items.Add(TrimRight(Q.Fields[0].AsString));
        Q.Next;
      end;
    finally
      Q.Free;
      if (not FPending) and FTransaction.Active then FTransaction.Rollback;
    end;
    if FSQLCatalog.Count>0 then begin
      FSQLCatalog.ItemIndex:=0;
      SQLCatalogClick(nil);
    end;
  finally
    FSQLCatalog.Items.EndUpdate;
  end;
end;

procedure TConsoleForm.SQLCatalogClick(Sender:TObject);
var Q:TSQLQuery; TableName:string;
begin
  if not FUIReady then Exit;
  FSQLFields.Items.BeginUpdate;
  try
    try
      FSQLFields.Items.Clear;
      FSQLFields.Items.Add('*');
      if not FConnection.Connected or (FSQLCatalog.ItemIndex<0) then Exit;
      TableName:=FSQLCatalog.Items[FSQLCatalog.ItemIndex];
      Q:=NewQuery;
      try
      Q.SQL.Text:='SELECT TRIM(RDB$FIELD_NAME) AS FIELD_NAME FROM RDB$RELATION_FIELDS '+
        'WHERE RDB$RELATION_NAME='+QuotedStr(TableName)+
        ' ORDER BY RDB$FIELD_POSITION';
      Q.Open;
      while not Q.EOF do begin
        FSQLFields.Items.Add(TrimRight(Q.Fields[0].AsString));
        Q.Next;
      end;
      finally
        Q.Free;
        if (not FPending) and FTransaction.Active then FTransaction.Rollback;
      end;
    except
      on E:Exception do Log('SQLフィールド一覧: '+E.Message);
    end;
  finally
    FSQLFields.Items.EndUpdate;
  end;
end;

procedure TConsoleForm.AddSQLTable(Sender:TObject);
var TableName:string; I:Integer;
begin
  if not FUIReady then Exit;
  if FSQLCatalog.ItemIndex<0 then Exit;
  TableName:=FSQLCatalog.Items[FSQLCatalog.ItemIndex];
  I:=FBuilderTables.IndexOf(TableName);
  if I<0 then FBuilderTables.Add(TableName);
  SQLCatalogClick(nil);
  UpdateBuilderSQL(nil);
end;

procedure TConsoleForm.AddSQLField(Sender:TObject);
var R:Integer;FieldName,TableName:string;
begin
  if not FUIReady then Exit;
  if (FSQLCatalog.ItemIndex<0) or (FSQLFields.ItemIndex<0) then Exit;
  TableName:=FSQLCatalog.Items[FSQLCatalog.ItemIndex];
  if FBuilderTables.IndexOf(TableName)<0 then FBuilderTables.Add(TableName);
  FieldName:=FSQLFields.Items[FSQLFields.ItemIndex];
  if (FBuilderGrid.RowCount=2) and (FBuilderGrid.Cells[0,1]='') then R:=1
  else begin R:=FBuilderGrid.RowCount;FBuilderGrid.RowCount:=R+1;end;
  FBuilderGrid.Cells[0,R]:=FieldName;
  FBuilderGrid.Cells[1,R]:='';
  FBuilderGrid.Cells[2,R]:=TableName;
  FBuilderGrid.Cells[3,R]:='Yes';
  FBuilderGrid.Cells[4,R]:='';
  FBuilderGrid.Cells[5,R]:='';
  FBuilderGrid.Cells[6,R]:='';
  UpdateBuilderSQL(nil);
end;

procedure TConsoleForm.BuilderGridChanged(Sender:TObject;ACol,ARow:Integer;
  const Value:string);
begin
  if not FUIReady then Exit;
  UpdateBuilderSQL(nil);
end;

procedure TConsoleForm.UpdateBuilderSQL(Sender:TObject);
var R,I:Integer;Fields,FromList,SortList,GroupList,FieldName,AliasName,
  TableName,Qualifier,Func,SortDir,S,ColText:string;
  function Included(const V:string):Boolean;
  begin
  if not FUIReady then Exit; Result:=(Trim(V)<>'') and not SameText(Trim(V),'No') and (Trim(V)<>'0');end;
begin
  if (FSQLTabs.ActivePage<>FBuilderSheet) and (Sender<>nil) then Exit;
  Fields:='';SortList:='';GroupList:='';FromList:='';
  for I:=0 to FBuilderTables.Count-1 do begin
    TableName:=FBuilderTables[I];
    if FromList<>'' then FromList:=FromList+', ';
    if FUseTableAlias.Checked then
      FromList:=FromList+QuoteIdentifier(TableName)+' AS T'+IntToStr(I+1)
    else FromList:=FromList+QuoteIdentifier(TableName);
  end;
  for R:=1 to FBuilderGrid.RowCount-1 do begin
    FieldName:=Trim(FBuilderGrid.Cells[0,R]);
    if (FieldName='') or not Included(FBuilderGrid.Cells[3,R]) then Continue;
    TableName:=Trim(FBuilderGrid.Cells[2,R]);
    I:=FBuilderTables.IndexOf(TableName);
    Qualifier:=QuoteIdentifier(TableName);
    if (I>=0) and FUseTableAlias.Checked then Qualifier:='T'+IntToStr(I+1);
    if FieldName='*' then ColText:='*'
    else if TableName<>'' then ColText:=Qualifier+'.'+QuoteIdentifier(FieldName)
    else ColText:=QuoteIdentifier(FieldName);
    Func:=Trim(FBuilderGrid.Cells[5,R]);
    if Func<>'' then ColText:=Func+'('+ColText+')';
    AliasName:=Trim(FBuilderGrid.Cells[1,R]);
    if AliasName<>'' then ColText:=ColText+' AS '+QuoteIdentifier(AliasName);
    if Fields<>'' then Fields:=Fields+','+LineEnding+'       ';
    Fields:=Fields+ColText;
    SortDir:=UpperCase(Trim(FBuilderGrid.Cells[4,R]));
    if SortDir<>'' then begin
      if SortDir='DESC' then SortDir:=' DESC'
      else if SortDir='ASC' then SortDir:=' ASC'
      else SortDir:='';
      if SortDir<>'' then begin
        if SortList<>'' then SortList:=SortList+', ';
        SortList:=SortList+ColText+SortDir;
      end;
    end;
    if (Func='') and Included(FBuilderGrid.Cells[6,R]) then begin
      if GroupList<>'' then GroupList:=GroupList+', ';
      GroupList:=GroupList+ColText;
    end;
  end;
  if Fields='' then Fields:='*';
  S:='SELECT '+Fields;
  if FromList<>'' then S:=S+LineEnding+'FROM '+FromList;
  if GroupList<>'' then S:=S+LineEnding+'GROUP BY '+GroupList;
  if SortList<>'' then S:=S+LineEnding+'ORDER BY '+SortList;
  if (FBuilderTables.Count>0) or (FBuilderGrid.RowCount>2) then FSQL.Text:=S;
end;

procedure TConsoleForm.OpenTable;
var T:TTableWindow;K:Integer;Title:string;
begin
  RequireConnection;
  Title:=UTF8Encode('テーブル - ')+FObjects.Selected.Text;
  if PtrUInt(FObjects.Selected.Data)=2 then Title:=UTF8Encode('ビュー - ')+FObjects.Selected.Text;
  for K:=0 to FTables.Count-1 do
    if TTableWindow(FTables[K]).Caption=Title then begin
      T:=TTableWindow(FTables[K]);T.Show;T.BringToFront;Exit;
    end;
  T:=TTableWindow.CreateTable(Self,FConnection,FObjects.Selected.Text,PtrUInt(FObjects.Selected.Data)=2);
  FTables.Add(T);
  T.OnClose:=@TableClosed;
  T.Show;
end;

procedure TConsoleForm.TableClosed(Sender:TObject; var CloseAction:TCloseAction);
begin
  FTables.Remove(Sender);
  CloseAction:=caFree;
end;

procedure TConsoleForm.OpenTableData(Sender:TObject);
var K:Integer;T:TTableWindow;Title:string;
begin
  if (FObjects.Selected=nil) or not (PtrUInt(FObjects.Selected.Data) in [1,2]) then Exit;
  OpenTable;
  Title:=UTF8Encode('テーブル - ')+FObjects.Selected.Text;
  if PtrUInt(FObjects.Selected.Data)=2 then Title:=UTF8Encode('ビュー - ')+FObjects.Selected.Text;
  for K:=0 to FTables.Count-1 do begin
    T:=TTableWindow(FTables[K]);
    if T.Caption=Title then begin T.SelectData;T.BringToFront;Exit;end;
  end;
end;

procedure TConsoleForm.OpenTableStatement(Sender:TObject);
var K,StatementIndex:Integer;T:TTableWindow;Title:string;
begin
  if (FObjects.Selected=nil) or not (PtrUInt(FObjects.Selected.Data) in [1,2]) then Exit;
  StatementIndex:=TMenuItem(Sender).Tag;
  OpenTable;
  Title:=UTF8Encode('テーブル - ')+FObjects.Selected.Text;
  if PtrUInt(FObjects.Selected.Data)=2 then Title:=UTF8Encode('ビュー - ')+FObjects.Selected.Text;
  for K:=0 to FTables.Count-1 do begin
    T:=TTableWindow(FTables[K]);
    if T.Caption=Title then begin T.SelectStatement(StatementIndex);T.BringToFront;Exit;end;
  end;
end;

procedure TConsoleForm.CreateSelectSQL(Sender:TObject);
begin
  if (FObjects.Selected=nil) or not (PtrUInt(FObjects.Selected.Data) in [1,2]) then Exit;
  FSQL.Text:='SELECT *'+LineEnding+'FROM '+QuoteIdentifier(FObjects.Selected.Text)+';';
  FSQL.SelStart:=1;
  FSQLTabs.ActivePage:=FSQLSheet;
  OpenSQL(nil);
end;

procedure TConsoleForm.CopyObjectName(Sender:TObject);
begin
  if FObjects.Selected=nil then Exit;
  Clipboard.AsText:=QuoteIdentifier(FObjects.Selected.Text);
end;

function TConsoleForm.SelectedConnectionSettings(out Settings:TConnectionSettings):Boolean;
var N,Folder,DBNode:TTreeNode;Kind:PtrUInt;I:Integer;
  function LoadProfile(const Name:string):Boolean;
  begin
    Result:=Name<>'';
    if not Result then Exit;
    if SameText(Name,FSettings.Name) then Settings:=FSettings
    else ReadProfile(Name,Settings);
  end;
begin
  Result:=False;Settings:=FSettings;N:=FObjects.Selected;
  while N<>nil do begin
    Kind:=PtrUInt(N.Data);
    if Kind=200 then begin Result:=LoadProfile(N.Text);if Result then Exit;end;
    if Kind=300 then begin
      Folder:=N.GetFirstChild;DBNode:=nil;
      if Folder<>nil then DBNode:=Folder.GetFirstChild;
      if DBNode<>nil then Exit(LoadProfile(DBNode.Text));
      for I:=0 to FProfiles.Count-1 do begin
        ReadProfile(FProfiles[I],Settings);
        if TreeServerLabel(Settings)=N.Text then Exit(True);
      end;
      Exit(False);
    end;
    N:=N.Parent;
  end;
  if Settings.Database<>'' then Exit(True);
  if FProfiles.Count>0 then begin ReadProfile(FProfiles[0],Settings);Exit(Settings.Database<>'');end;
end;

procedure TConsoleForm.CreateDatabaseClick(Sender:TObject);
var Settings,NewSettings,Existing:TConnectionSettings;Files,Lengths:TStringList;
    AliasName,UserName,Role,Password,ClientPath:string;
    PageSize,Dialect,I:Integer;Charset:string;RegisterDB:Boolean;Ini:TIniFile;
begin
  if not FUIReady then Exit;
  Password:='';Files:=TStringList.Create;Lengths:=TStringList.Create;
  try
    if not SelectedConnectionSettings(Settings) then raise Exception.Create('先にサーバー接続設定を登録してください。');
    if Settings.Mode=cmConnectionString then raise Exception.Create('直接指定接続ではデータベースを作成できません。サーバー接続設定を選択してください。');
    PageSize:=4096;Charset:='UTF8';Dialect:=3;RegisterDB:=True;
    if not ExecuteDatabaseCreateDialog(Self,ServerLabel(Settings),'','',
      Files,Lengths,PageSize,Charset,Dialect,RegisterDB,AliasName) then Exit;
    if RegisterDB and (FProfiles.IndexOf(AliasName)>=0) then begin
      ReadProfile(AliasName,Existing);
      if not SameText(Existing.Database,Files[0]) then
        raise Exception.Create('このエイリアス名は別のデータベースに使用されています。別名を指定してください。');
    end;
    if not FileExists(Settings.ClientLibrary) then raise Exception.Create('Firebirdのクライアントライブラリが見つかりません。');
    if FConnection.Connected and not SameText(ExpandFileName(FLoader.LibraryName),ExpandFileName(Settings.ClientLibrary)) then
      raise Exception.Create('別のFirebirdクライアントで接続中です。先に切断してください。');
    if not FConnection.Connected then begin
      if Assigned(ConsoleHost) then ConsoleHost.CheckLibrary(Settings.ClientLibrary);
      FLoader.Enabled:=False;FLoader.LibraryName:=Settings.ClientLibrary;FLoader.Enabled:=True;
    end;
    UserName:=Settings.UserName;Role:=Settings.Role;
    if not AskLogin(Self,ServerLabel(Settings),UserName,Role,Password) then Exit;
    try
      CreateRemoteDatabase(Settings,UserName,Password,Role,Files,Lengths,PageSize,Charset,Dialect);
      if RegisterDB then begin
        NewSettings:=Settings;NewSettings.Name:=AliasName;NewSettings.Database:=Files[0];
        WriteSettings(FConfig,NewSettings);
        if FProfiles.IndexOf(NewSettings.Name)<0 then FProfiles.Add(NewSettings.Name);
      end;
      Log('データベースを作成しました: '+Files[0]);
      RebuildTree;
      if RegisterDB then MessageDlg('データベースの作成','作成したデータベースを接続一覧に登録しました。',mtInformation,[mbOK],0)
      else MessageDlg('データベースの作成','データベースを作成しました。',mtInformation,[mbOK],0);
    except on E:Exception do MessageDlg('データベースの作成',E.Message,mtError,[mbOK],0);end;
  finally
    Password:='';Files.Free;Lengths.Free;
  end;
end;

procedure TConsoleForm.DeleteDatabaseClick(Sender:TObject);
var Settings,Profile:TConnectionSettings;UserName,Role,Password,HostPath,TargetPath:string;
    Ini:TIniFile;I:Integer;WasActive,LibraryMatches:Boolean;
begin
  if not FUIReady then Exit;
  Password:='';
  try
    try
      if not SelectedConnectionSettings(Settings) then begin
        MessageDlg('データベースの削除','削除対象のサーバーまたはデータベースを選択してください。',mtWarning,[mbOK],0);Exit;
      end;
      if Settings.Mode=cmConnectionString then begin
        MessageDlg('データベースの削除','直接指定接続ではデータベースを削除できません。',mtWarning,[mbOK],0);Exit;
      end;
      TargetPath:=Settings.Database;
      if TargetPath='' then begin
        MessageDlg('データベースの削除','削除するデータベースのパスがありません。',mtWarning,[mbOK],0);Exit;
      end;
      UserName:=Settings.UserName;Role:=Settings.Role;
      if not AskLogin(Self,ServerLabel(Settings),UserName,Role,Password) then Exit;
      if MessageDlg('データベースの削除',UTF8Encode('次のデータベースとその全ファイルを完全に削除します。')+
        LineEnding+TargetPath+LineEnding+LineEnding+UTF8Encode('この操作は元に戻せません。続行しますか？'),
        mtWarning,[mbYes,mbNo],0)<>mrYes then Exit;

      WasActive:=False;LibraryMatches:=SameText(ExpandFileName(FLoader.LibraryName),ExpandFileName(Settings.ClientLibrary));
      if FConnection.Connected then begin
        try HostPath:=ConnectionString(FSettings);TargetPath:=ConnectionString(Settings);WasActive:=SameText(HostPath,TargetPath);except WasActive:=False;end;
        if WasActive or not LibraryMatches then if not EndSession then Exit;
      end;
      if not FileExists(Settings.ClientLibrary) then raise Exception.Create('Firebirdのクライアントライブラリが見つかりません。');
      if not FConnection.Connected then begin
        if Assigned(ConsoleHost) then ConsoleHost.CheckLibrary(Settings.ClientLibrary);
      FLoader.Enabled:=False;FLoader.LibraryName:=Settings.ClientLibrary;FLoader.Enabled:=True;
      end;
      DropRemoteDatabase(Settings,UserName,Password,Role);

      Ini:=TIniFile.Create(FConfig);
      try
        for I:=FProfiles.Count-1 downto 0 do begin
          ReadProfile(FProfiles[I],Profile);
          if (Profile.Mode=Settings.Mode) and SameText(Profile.Host,Settings.Host) and
             (Profile.Port=Settings.Port) and SameText(Profile.Database,Settings.Database) then begin
            Ini.EraseSection(FProfiles[I]);FProfiles.Delete(I);
          end;
        end;
        Ini.UpdateFile;
      finally Ini.Free;end;
      if SameText(FSettings.Database,Settings.Database) and SameText(FSettings.Host,Settings.Host) and
        (FSettings.Port=Settings.Port) then begin
        if FProfiles.Count>0 then ReadProfile(FProfiles[0],FSettings) else FSettings:=DefaultSettings;
      end;
      Log('データベースを削除しました: '+Settings.Database);
      RebuildTree;
      MessageDlg('データベースの削除','データベースを削除しました。',mtInformation,[mbOK],0);
    except on E:Exception do MessageDlg('データベースの削除',E.Message,mtError,[mbOK],0);end;
  finally Password:='';end;
end;

procedure TConsoleForm.DatabaseProperties(Sender:TObject);
begin
  if not FUIReady then Exit;
  RequireConnection;
  if not ActiveSelection then raise Exception.Create('接続中のサーバーまたはデータベースを選択してください。');
  ShowDatabasePropertiesDialog(Self,FConnection,FSettings);
end;

procedure TConsoleForm.ConnectedUsers(Sender:TObject);
begin
  if not FUIReady then Exit;
  RequireConnection;
  if not ActiveSelection then raise Exception.Create('接続中のサーバーまたはデータベースを選択してください。');
  ShowQuerySnapshot(Self,FConnection,'接続中ユーザー',
    'SELECT MON$ATTACHMENT_ID AS ATTACHMENT_ID, MON$USER AS USER_NAME, MON$ROLE AS ROLE_NAME, '+
    'MON$REMOTE_ADDRESS AS REMOTE_ADDRESS, MON$REMOTE_PROTOCOL AS PROTOCOL, MON$TIMESTAMP AS CONNECTED_AT, '+
    FirebirdCapabilities(FConnection).FieldSQL('MON$ATTACHMENTS','','MON$REMOTE_PROCESS','REMOTE_PROCESS','CAST(NULL AS VARCHAR(255))')+' FROM MON$ATTACHMENTS ORDER BY MON$ATTACHMENT_ID');
end;

procedure TConsoleForm.DatabaseStatistics(Sender:TObject);
begin
  if not FUIReady then Exit;
  RequireConnection;
  if not ActiveSelection then raise Exception.Create('接続中のサーバーまたはデータベースを選択してください。');
  ShowQuerySnapshot(Self,FConnection,'データベースの統計情報',
    'SELECT D.MON$OLDEST_TRANSACTION AS OLDEST_TRANSACTION, D.MON$OLDEST_ACTIVE AS OLDEST_ACTIVE, '+
    'D.MON$OLDEST_SNAPSHOT AS OLDEST_SNAPSHOT, D.MON$NEXT_TRANSACTION AS NEXT_TRANSACTION, '+
    'I.MON$PAGE_READS AS PAGE_READS, I.MON$PAGE_WRITES AS PAGE_WRITES, I.MON$PAGE_FETCHES AS PAGE_FETCHES, '+
    'I.MON$PAGE_MARKS AS PAGE_MARKS FROM MON$DATABASE D LEFT JOIN MON$IO_STATS I '+
    'ON I.MON$STAT_ID=D.MON$STAT_ID AND I.MON$STAT_GROUP=0');
end;

procedure TConsoleForm.DatabaseMetadata(Sender:TObject);
var Lines: TStringList;
begin
  if not FUIReady then Exit;
  RequireConnection;
  if not ActiveSelection then
    raise Exception.Create('接続中のデータベースを選択してください。');
  Lines := ExtractDatabaseMetadata(FConnection, FTransaction);
  try
    ShowMetadataWindow(Self, 'メタデータ — ' + FSettings.Name, Lines);
  finally
    Lines.Free;
    if (not FPending) and FTransaction.Active then FTransaction.Rollback;
  end;
end;

procedure TConsoleForm.ActionOpen(Sender:TObject);
begin
  if FList.Selected=nil then Exit;
  case PtrUInt(FList.Selected.Data) of
    1:DisconnectClick(nil);2:DatabaseProperties(nil);3:DatabaseStatistics(nil);
    4:ConnectedUsers(nil);5:OpenSQL(nil);
    6:BackupClick(nil);7:RestoreClick(nil);8:SweepClick(nil);9:ValidateClick(nil);
    10:DatabaseMetadata(nil);
    11:ConnectClick(nil);12:UnregisterConnection(nil);13:DeleteDatabaseClick(nil);
    14:ServerLoginClick(nil);15:ServerLogoutClick(nil);16:ServerPropertiesClick(nil);
    17:ServerLogClick(nil);18:ConnectClick(nil);
    21:BrowseObject(nil);22:ShowDefinition(nil);23:OpenSQL(nil);
  end;
end;

procedure TConsoleForm.TreeMouseDown(Sender:TObject;Button:TMouseButton;Shift:TShiftState;X,Y:Integer);
var N:TTreeNode;
begin
  if not FUIReady then Exit;
  if Button=mbRight then begin N:=FObjects.GetNodeAt(X,Y);if N<>nil then FObjects.Selected:=N;end;
end;

procedure TConsoleForm.PopupOpening(Sender:TObject);
var Item,SubMenu:TMenuItem;Kind:PtrUInt;ContextActive:Boolean;
  procedure Add(const Title:string;Handler:TNotifyEvent;Enabled:Boolean);
  begin
  if not FUIReady then Exit; Item:=TMenuItem.Create(FContext);Item.Caption:=Title;Item.ImageIndex:=IconForCaption(Title);Item.OnClick:=Handler;Item.Enabled:=Enabled;FContext.Items.Add(Item);end;
  procedure AddSub(ParentItem:TMenuItem;const Title:string;Handler:TNotifyEvent;Enabled:Boolean;TagValue:Integer=-1);
  begin
    Item:=TMenuItem.Create(FContext);Item.Caption:=Title;Item.ImageIndex:=IconForCaption(Title);
    Item.OnClick:=Handler;Item.Enabled:=Enabled;Item.Tag:=TagValue;ParentItem.Add(Item);
  end;
  procedure Separator;
  begin Item:=TMenuItem.Create(FContext);Item.Caption:='-';FContext.Items.Add(Item);end;
begin
  FContext.Items.Clear;
  if FObjects.Selected=nil then Exit;
  Kind:=PtrUInt(FObjects.Selected.Data);
  ContextActive:=ActiveSelection;
  if Kind=300 then begin
    Add('サーバーへログイン…',@ServerLoginClick,True);
    Add('サーバーからログアウト',@ServerLogoutClick,FServerSession.IsLoggedIn);
    Add('サーバーのプロパティ…',@ServerPropertiesClick,True);
    Add('サーバーの登録解除…',@UnregisterConnection,True);
    Add('ログファイルを表示…',@ServerLogClick,True);
    Add('ユーザー情報…',@UsersClick,True);
    Exit;
  end;
  if Kind=350 then begin
    Add('サーバーへログイン…',@ServerLoginClick,True);
    Separator;
    Add('データベースを登録…',@RegisterDatabaseClick,True);
    Add('データベースの作成…',@CreateDatabaseClick,True);
    Separator;
    Add('一覧を更新',@RefreshObjects,ContextActive);
  end else if Kind>=200 then begin
    Add('サーバーへログイン…',@ServerLoginClick,True);
    Separator;
    Add('データベースを登録…',@RegisterDatabaseClick,True);
    Add('データベースの登録解除…',@UnregisterConnection,Kind=200);
    Separator;
    Add('データベースへ接続',@ConnectDatabaseClick,not ContextActive);
    Add('ユーザーを指定して接続…',@ConnectDatabaseAsClick,True);
    Add('データベースから切断',@DisconnectClick,ContextActive);
    Separator;
    Add('データベースの作成…',@CreateDatabaseClick,True);
    if Kind=200 then Add('データベースの削除…',@DeleteDatabaseClick,True);
    Separator;
    Item:=TMenuItem.Create(FContext);Item.Caption:='メンテナンス';Item.Enabled:=ContextActive;FContext.Items.Add(Item);
    SubMenu:=Item;
    AddSub(SubMenu,'統計情報…',@DatabaseStatistics,ContextActive);
    AddSub(SubMenu,'スイープ…',@SweepClick,ContextActive);
    AddSub(SubMenu,'検証…',@ValidateClick,ContextActive);
    Item:=TMenuItem.Create(FContext);Item.Caption:='バックアップ／リストア';Item.Enabled:=ContextActive;FContext.Items.Add(Item);
    SubMenu:=Item;
    AddSub(SubMenu,'バックアップ…',@BackupClick,ContextActive);
    AddSub(SubMenu,'リストア…',@RestoreClick,ContextActive);
    Separator;
    Add('対話型SQL…',@OpenSQL,ContextActive);
    if Kind=200 then Add('メタデータの表示…',@DatabaseMetadata,ContextActive);
    Add('接続中ユーザー…',@ConnectedUsers,ContextActive);
    Add('データベースのプロパティ…',@DatabaseProperties,ContextActive);
  end else if Kind in [1,2] then begin
    Add('データを表示',@OpenTableData,ContextActive);
    FContext.Items[FContext.Items.Count-1].ImageIndex:=icTable;
    Add('構造・プロパティ',@BrowseObject,ContextActive);
    FContext.Items[FContext.Items.Count-1].ImageIndex:=icProperties;
    Separator;
    Item:=TMenuItem.Create(FContext);Item.Caption:='SQLステートメント';Item.ImageIndex:=icSQL;FContext.Items.Add(Item);
    SubMenu:=Item;
    AddSub(SubMenu,'SELECT',@OpenTableStatement,ContextActive,0);
    AddSub(SubMenu,'INSERT',@OpenTableStatement,ContextActive,1);
    AddSub(SubMenu,'UPDATE',@OpenTableStatement,ContextActive,2);
    AddSub(SubMenu,'DELETE',@OpenTableStatement,ContextActive,3);
    Add('定義を表示',@ShowDefinition,ContextActive);
    FContext.Items[FContext.Items.Count-1].ImageIndex:=icLog;
    Separator;
    Add('データベースから切断',@DisconnectClick,ContextActive);
    Item:=TMenuItem.Create(FContext);Item.Caption:='メンテナンス';Item.Enabled:=ContextActive;FContext.Items.Add(Item);
    SubMenu:=Item;
    AddSub(SubMenu,'統計情報…',@DatabaseStatistics,ContextActive);
    AddSub(SubMenu,'スイープ…',@SweepClick,ContextActive);
    AddSub(SubMenu,'検証…',@ValidateClick,ContextActive);
    Item:=TMenuItem.Create(FContext);Item.Caption:='バックアップ／リストア';Item.Enabled:=ContextActive;FContext.Items.Add(Item);
    SubMenu:=Item;
    AddSub(SubMenu,'バックアップ…',@BackupClick,ContextActive);
    AddSub(SubMenu,'リストア…',@RestoreClick,ContextActive);
    Add('メタデータの表示…',@DatabaseMetadata,ContextActive);
    Add('接続中のユーザー…',@ConnectedUsers,ContextActive);
    Add('データベースのプロパティ…',@DatabaseProperties,ContextActive);
    Separator;
    Add('名前をコピー',@CopyObjectName,True);
    Add('一覧を更新',@RefreshObjects,ContextActive);
  end else begin
    Add('開く',@BrowseObject,Kind<100);
    Add('メタデータの表示',@ShowDefinition,Kind<100);
    Add('一覧を更新',@RefreshObjects,ContextActive);
  end;
end;

procedure TConsoleForm.RefreshView(Sender:TObject);
var OldPath,OldTable:string;Node:TTreeNode;Index:Integer;
begin
  if not FUIReady then Exit;
  OldPath:='';
  if FObjects.Selected<>nil then OldPath:=FObjects.Selected.GetTextPath;
  OldTable:='';
  if FSQLCatalog.ItemIndex>=0 then OldTable:=FSQLCatalog.Items[FSQLCatalog.ItemIndex];
  RefreshObjects(nil);
  Node:=FObjects.Items.GetFirstNode;
  while Node<>nil do begin
    if Node.GetTextPath=OldPath then begin FObjects.Selected:=Node;Break;end;
    Node:=Node.GetNext;
  end;
  PopulateSQLCatalog;
  Index:=FSQLCatalog.Items.IndexOf(OldTable);
  if Index>=0 then begin FSQLCatalog.ItemIndex:=Index;SQLCatalogClick(nil);end;
end;

procedure TConsoleForm.ToggleSystemData(Sender:TObject);
var Ini:TIniFile;ShowSystem:Boolean;
begin
  if not FUIReady then Exit;
  ShowSystem:=not FSystemDataMenu.Checked;
  Ini:=TIniFile.Create(ExtractFileDir(FConfig)+PathDelim+'view.ini');
  try Ini.WriteBool('View','SystemData',ShowSystem);Ini.UpdateFile;finally Ini.Free;end;
  FSystemDataMenu.Checked:=ShowSystem;
  RefreshView(nil);
end;

procedure TConsoleForm.ClientInformation(Sender:TObject);
var LibraryPath,VersionText:string;Info:TFileVersionInfo;Settings:TConnectionSettings;
begin
  if not FUIReady then Exit;
  if FLoader.Enabled then LibraryPath:=FLoader.LibraryName
  else if SelectedConnectionSettings(Settings) then LibraryPath:=Settings.ClientLibrary
  else LibraryPath:='';
  VersionText:='未取得';
  if FileExists(LibraryPath) then begin
    Info:=TFileVersionInfo.Create(nil);
    try
      try
        Info.FileName:=LibraryPath;Info.ReadFileInfo;
        if Info.VersionStrings.Values['FileVersion']<>'' then VersionText:=Info.VersionStrings.Values['FileVersion'];
      except on E:Exception do VersionText:=UTF8Encode('取得できません: ')+E.Message;end;
    finally Info.Free;end;
  end;
  if LibraryPath='' then LibraryPath:='未設定';
  MessageDlg('クライアント情報',UTF8Encode('クライアントライブラリ: ')+LibraryPath+LineEnding+
    UTF8Encode('ファイルバージョン: ')+VersionText+LineEnding+
    UTF8Encode('FBConsole: ')+IntToStr(SizeOf(Pointer)*8)+' bit',mtInformation,[mbOK],0);
end;

procedure TConsoleForm.RefreshObjects(Sender: TObject);
const Kinds: array[1..12] of string = ('テーブル', 'ビュー', 'ストアドプロシージャ',
  'トリガー', 'シーケンス', 'ドメイン', 'インデックス', '外部関数', '例外', 'ロール', 'パッケージ', 'Blobフィルタ');
  DisplayOrder: array[1..12] of Integer=(6,1,2,3,8,5,9,12,10,4,7,11);
var Q, Q2: TSQLQuery; DatabaseNode, Category, Item, PackageNode, RoutineNode: TTreeNode;
    K,OrderIndex: Integer; PackageName:string;
begin
  if not FConnection.Connected then begin RebuildTree; Exit; end;
  RebuildTree;
  Q := NewQuery;
  Q2 := NewQuery;
  FObjects.OnChange := nil;
  FObjects.Items.BeginUpdate;
  try
    DatabaseNode := FObjects.Items.GetFirstNode;
    while DatabaseNode <> nil do
    begin
      if (PtrUInt(DatabaseNode.Data) = 200) and
        (DatabaseNode.Text = FSettings.Name) then Break;
      DatabaseNode := DatabaseNode.GetNext;
    end;
    if DatabaseNode = nil then raise Exception.Create('Active database node missing');
    for OrderIndex:=Low(DisplayOrder) to High(DisplayOrder) do
    begin
      K:=DisplayOrder[OrderIndex];
      Q.Close;
      Category := FObjects.Items.AddChild(DatabaseNode, Kinds[K]);
      if(K=8)and(FirebirdCapabilities(FConnection).Major>=3)then Category.Text:='関数／外部関数';
      Category.Data := Pointer(PtrUInt(100 + K));
      Q.SQL.Text:=FirebirdObjectSQL(FConnection,K);
      if Q.SQL.Text='' then Continue;
      if (not FSystemDataMenu.Checked) and (K<>8) then begin
        Q.SQL.Add('AND COALESCE(RDB$SYSTEM_FLAG,0)=0');
        if K=6 then Q.SQL.Add('AND RDB$FIELD_NAME NOT STARTING WITH ''RDB$''');
      end;
      Q.SQL.Add('ORDER BY N');
      Q.Open;
      while not Q.EOF do
      begin
        Item := FObjects.Items.AddChild(Category, TrimRight(Q.Fields[0].AsString));
        Item.Data := Pointer(PtrUInt(K));
        if K=11 then
        begin
          PackageNode:=Item;
          PackageName:=PackageNode.Text;
          Q2.Close;
          Q2.SQL.Text:='SELECT RDB$FUNCTION_NAME AS ROUTINE_NAME, 13 AS ROUTINE_KIND '+
            'FROM RDB$FUNCTIONS WHERE RDB$PACKAGE_NAME='+QuotedStr(PackageName)+
            ' UNION ALL SELECT RDB$PROCEDURE_NAME AS ROUTINE_NAME, 14 AS ROUTINE_KIND '+
            'FROM RDB$PROCEDURES WHERE RDB$PACKAGE_NAME='+QuotedStr(PackageName)+
            ' ORDER BY 2, 1';
          Q2.Open;
          while not Q2.EOF do
          begin
            RoutineNode:=FObjects.Items.AddChild(PackageNode,TrimRight(Q2.FieldByName('ROUTINE_NAME').AsString));
            RoutineNode.Data:=Pointer(PtrUInt(Q2.FieldByName('ROUTINE_KIND').AsInteger));
            Q2.Next;
          end;
          Q2.Close;
        end;
        Q.Next;
      end;
    end;
    DatabaseNode.Expand(False);
    FObjects.Selected := DatabaseNode;
  finally
    Q2.Free;
    Q.Free;
    FObjects.Items.EndUpdate;
    FObjects.OnChange := @TreeChanged;
    if (not FPending) and FTransaction.Active then FTransaction.Rollback;
  end;
  RefreshTreeImages;
  TreeChanged(nil, FObjects.Selected);
end;

procedure TConsoleForm.BrowseObject(Sender: TObject);
var Settings:TConnectionSettings;
begin
  if not FUIReady then Exit;
  if (FObjects.Selected = nil) or (FObjects.Selected.Data = nil) then Exit;
  case PtrUInt(FObjects.Selected.Data) of
    300:begin
      if FServerSession.IsLoggedIn and SelectedConnectionSettings(Settings) and
        FServerSession.Matches(Settings) then ConnectClick(nil)
      else ServerLoginClick(nil);
      Exit;
    end;
    501:begin BackupClick(nil);Exit;end;
    502:begin ServerLogClick(nil);Exit;end;
    503:begin UsersClick(nil);Exit;end;
  end;
  if PtrUInt(FObjects.Selected.Data) = 200 then begin ConnectClick(nil); Exit; end;
  if PtrUInt(FObjects.Selected.Data) >= 100 then
  begin
    FObjects.Selected.Expand(False);
    TreeChanged(nil, FObjects.Selected);
    Exit;
  end;
  if (PtrUInt(FObjects.Selected.Data) <> 1) and
    (PtrUInt(FObjects.Selected.Data) <> 2) then
  begin
    ShowDefinition(nil);
    Exit;
  end;
  OpenTable;
end;

procedure TConsoleForm.BackupClick(Sender:TObject);
begin
  if not FUIReady then Exit; Maintenance(soBackup);end;
procedure TConsoleForm.RestoreClick(Sender:TObject);
begin
  if not FUIReady then Exit; Maintenance(soRestore);end;
procedure TConsoleForm.SweepClick(Sender:TObject);
begin
  if not FUIReady then Exit; Maintenance(soSweep);end;
procedure TConsoleForm.ValidateClick(Sender:TObject);
begin
  if not FUIReady then Exit; Maintenance(soValidate);end;

procedure TConsoleForm.ServerLoginClick(Sender:TObject);
var Settings:TConnectionSettings; Target:TConsoleForm;
begin
  if not FUIReady then Exit;
  if not SelectedConnectionSettings(Settings) then Exit;
  Target:=Self;
  if FServerSession.IsLoggedIn and not FServerSession.Matches(Settings) then
    Target:=ConsoleHost.SessionForConnection;
  Target.LoginToServer(Settings);
end;

procedure TConsoleForm.LoginToServer(const Settings:TConnectionSettings);
var UserName,Role,Password:string;
begin
  Password:='';
  try
    try
      if FServerSession.IsLoggedIn then begin
        if FServerSession.Matches(Settings) then begin
          MessageDlg('サーバーログイン','このサーバーにはログイン済みです。',mtInformation,[mbOK],0);Exit;
        end;
        Exit;
      end;
      if FConnection.Connected and not SameText(ExpandFileName(FLoader.LibraryName),ExpandFileName(Settings.ClientLibrary)) then
        raise Exception.Create('別のFirebirdクライアントでデータベース接続中です。先に切断してください。');
      if not FConnection.Connected then begin
        if Assigned(ConsoleHost) then ConsoleHost.CheckLibrary(Settings.ClientLibrary);
      FLoader.Enabled:=False;FLoader.LibraryName:=Settings.ClientLibrary;FLoader.Enabled:=True;
      end;
      UserName:=Settings.UserName;Role:=Settings.Role;
      if not AskLogin(Self,ServerLabel(Settings),UserName,Role,Password) then Exit;
      FServerSession.Login(Settings,UserName,Password,Role);
      RebuildTree;
      Log('サーバーにログインしました: '+ServerLabel(Settings));
      MessageDlg('サーバーログイン','サーバーへログインしました。',mtInformation,[mbOK],0);
    except on E:Exception do MessageDlg('サーバーログイン',E.Message,mtError,[mbOK],0);end;
  finally Password:='';end;
end;

procedure TConsoleForm.ServerLogoutClick(Sender:TObject);
begin
  if not FUIReady then Exit;
  if not FServerSession.IsLoggedIn then begin
    MessageDlg('サーバーログアウト','ログイン中のサーバーはありません。',mtInformation,[mbOK],0);Exit;
  end;
  try
    try
      FServerSession.Logout;
    finally
      RebuildTree;
    end;
    Log('サーバーからログアウトしました。');
    MessageDlg('サーバーログアウト','サーバーからログアウトしました。',mtInformation,[mbOK],0);
  except on E:Exception do MessageDlg('サーバーログアウト',E.Message,mtError,[mbOK],0);end;
end;

procedure TConsoleForm.ServerPropertiesClick(Sender:TObject);
var Settings:TConnectionSettings;
begin
  if not FUIReady then Exit;
  try
    if not SelectedConnectionSettings(Settings) then raise Exception.Create('登録済みサーバーを選択してください。');
    if Settings.Mode=cmConnectionString then raise Exception.Create('直接指定接続ではサーバーのプロパティを編集できません。');
    if Trim(Settings.ServerAlias)='' then Settings.ServerAlias:=TreeServerLabel(Settings);
    EditServerProperties(Self,Settings,FServerSession,@ApplyServerProperties);
  except on E:Exception do MessageDlg('サーバーのプロパティ',E.Message,mtError,[mbOK],0);end;
end;

function TConsoleForm.ApplyServerProperties(const Original,Settings:TConnectionSettings):Boolean;
var Profile:TConnectionSettings;I:Integer;ChangedServer,WasActive:Boolean;
  function IsSameServer(const A,B:TConnectionSettings):Boolean;
  begin Result:=(A.Mode=B.Mode) and SameText(A.Host,B.Host) and (A.Port=B.Port);end;
begin
  Result:=False;
  try
    for I:=0 to FProfiles.Count-1 do begin
      ReadProfile(FProfiles[I],Profile);
      if (Trim(Profile.ServerAlias)<>'') and SameText(Profile.ServerAlias,Settings.ServerAlias) and
         not IsSameServer(Profile,Original) then
        raise Exception.Create('このサーバーエイリアスは別のサーバーで使用されています。');
    end;
    ChangedServer:=not IsSameServer(Original,Settings);
    if FServerSession.IsLoggedIn and FServerSession.Matches(Original) and ChangedServer then begin
      FServerSession.Logout;
      RefreshTreeImages;
      UpdateToolbarState;
    end;
    WasActive:=IsSameServer(FSettings,Original);
    if WasActive and FConnection.Connected and ChangedServer then
      if not EndSession then Exit;
    for I:=0 to FProfiles.Count-1 do begin
      ReadProfile(FProfiles[I],Profile);
      if IsSameServer(Profile,Original) then begin
        Profile.Mode:=Settings.Mode;Profile.Host:=Settings.Host;Profile.Port:=Settings.Port;
        Profile.ServerAlias:=Settings.ServerAlias;Profile.Description:=Settings.Description;
        if FProfiles.Objects[I] is TTemporaryServer then TTemporaryServer(FProfiles.Objects[I]).Settings:=Profile
        else WriteSettings(FConfig,Profile);
      end;
    end;
    if IsSameServer(FSettings,Original) then begin
      FSettings.Mode:=Settings.Mode;FSettings.Host:=Settings.Host;FSettings.Port:=Settings.Port;
      FSettings.ServerAlias:=Settings.ServerAlias;FSettings.Description:=Settings.Description;
      I:=FProfiles.IndexOf(FSettings.Name);
      if (I>=0) and (FProfiles.Objects[I]=nil) then WriteSettings(FConfig,FSettings);
    end;
    RebuildTree;Log('サーバーのプロパティを更新しました: '+Settings.ServerAlias);Result:=True;
  except on E:Exception do MessageDlg('サーバーのプロパティ',E.Message,mtError,[mbOK],0);end;
end;

procedure TConsoleForm.ServerLogClick(Sender:TObject);
begin
  if not FUIReady then Exit; Maintenance(soServerLog);end;
procedure TConsoleForm.UsersClick(Sender:TObject);
begin
  if not FUIReady then Exit;
  if (not FConnection.Connected) or (not ActiveSelection) then begin ConnectClick(nil);if not FConnection.Connected then Exit;end;
  RequireConnection;
  if not ActiveSelection then raise Exception.Create('接続中のサーバーまたはデータベースを選択してください。');
  TreeChanged(nil,FObjects.Selected);
end;

procedure TConsoleForm.UserListPopup(Sender:TObject);
var I:Integer; M:TMenuItem; PopupRef:TPopupMenu;
begin
  if not FUIReady then Exit;
  PopupRef:=TPopupMenu(Sender);
  PopupRef.Items.Clear;
  if (FObjects.Selected=nil) or (PtrUInt(FObjects.Selected.Data)<>503) then Exit;
  for I:=1 to 3 do begin
    M:=TMenuItem.Create(PopupRef);
    case I of
      1:M.Caption:='ユーザーの追加(A)…';
      2:M.Caption:='ユーザーの編集(M)…';
      3:M.Caption:='ユーザーの削除(D)';
    end;
    M.Tag:=I;M.OnClick:=@UserActionClick;
    M.Enabled:=(I=1) or (FList.Selected<>nil);
    PopupRef.Items.Add(M);
  end;
end;

procedure TConsoleForm.UserActionClick(Sender:TObject);
var Q:TSQLQuery;TargetUser,SQLText:string;ActionKind:Integer;Info:TUserInfo;DeleteRequested:Boolean;
begin
  ActionKind:=TMenuItem(Sender).Tag;DeleteRequested:=False;
  Info:=Default(TUserInfo);TargetUser:='';
  if ActionKind=1 then begin
    if not EditUserInfo(Self,False,Info,DeleteRequested) then Exit;
    TargetUser:=Info.UserName;
  end else begin
    if FList.Selected=nil then Exit;
    TargetUser:=FList.Selected.Caption;
  end;
  if ActionKind=3 then begin
    if MessageDlg('ユーザーの削除',TargetUser+' を削除しますか？',mtConfirmation,[mbYes,mbNo],0)<>mrYes then Exit;
    SQLText:='DROP USER '+QuoteIdentifier(TargetUser);
  end else if ActionKind=1 then begin
    SQLText:='CREATE USER '+QuoteIdentifier(TargetUser)+' PASSWORD '+QuotedStr(Info.Password)+
      ' FIRSTNAME '+QuotedStr(Info.FirstName)+' MIDDLENAME '+QuotedStr(Info.MiddleName)+
      ' LASTNAME '+QuotedStr(Info.LastName);
  end else begin
    Info.UserName:=TargetUser;Info.FirstName:=FList.Selected.SubItems[0];
    Info.MiddleName:=FList.Selected.SubItems[1];Info.LastName:=FList.Selected.SubItems[2];
    if not EditUserInfo(Self,True,Info,DeleteRequested) then begin
      if not DeleteRequested then Exit;
      SQLText:='DROP USER '+QuoteIdentifier(TargetUser);
    end else begin
      SQLText:='ALTER USER '+QuoteIdentifier(TargetUser)+' FIRSTNAME '+QuotedStr(Info.FirstName)+
        ' MIDDLENAME '+QuotedStr(Info.MiddleName)+' LASTNAME '+QuotedStr(Info.LastName);
      if Info.Password<>'' then
        SQLText:=SQLText+' PASSWORD '+QuotedStr(Info.Password);
    end;
  end;
  RequireConnection;
  if FirebirdCapabilities(FConnection).Major<3 then begin
    if not FServerSession.IsLoggedIn then LoginToServer(FSettings);
    if DeleteRequested then ActionKind:=3;
    Info.UserName:=TargetUser;
    FServerSession.ChangeUser(ActionKind,Info.UserName,Info.Password,Info.FirstName,Info.MiddleName,Info.LastName);
    TreeChanged(nil,FObjects.Selected);Exit;
  end;
  Q:=NewQuery;
  try
    Q.ReadOnly:=False;Q.SQL.Text:=SQLText;Q.ExecSQL;
    if FTransaction.Active then FTransaction.Commit;
    TreeChanged(nil,FObjects.Selected);
  finally Q.Free;end;
end;
procedure TConsoleForm.Maintenance(Operation:TServiceOperation);
const Titles:array[TServiceOperation] of string=('データベースのバックアップ','データベースのリストア','スイープ','データベースの検証','サーバーログ');
var UserName,Role,Password,DatabasePath,Host,ServiceName:string;
    BackupFiles:TStringList;ServiceOptions:TServiceOptions;ServerSettings:TConnectionSettings;
begin
  if Operation=soServerLog then begin
    if not SelectedConnectionSettings(ServerSettings) then raise Exception.Create('サーバーを選択してください。');
    if ServerSettings.Mode=cmConnectionString then raise Exception.Create('サーバーログは登録済みTCP/IPサーバーで表示してください。');
    UserName:=ServerSettings.UserName;Role:=ServerSettings.Role;Password:='';
    if ServerSettings.Mode=cmLocalTCP then Host:='localhost' else Host:=ServerSettings.Host;
    if (Pos(':',Host)>0) and (Host[1]<>'[') then Host:='['+Host+']';
    ServiceName:=Host+'/'+IntToStr(ServerSettings.Port)+':service_mgr';
    BackupFiles:=TStringList.Create;ServiceOptions:=Default(TServiceOptions);ServiceOptions.Verbose:=True;
    try
      if not AskLogin(Self,ServerLabel(ServerSettings),UserName,Role,Password) then Exit;
      ShowService(Self,Titles[Operation],ServiceName,UserName,Password,Role,'',BackupFiles,ServiceOptions,Operation);
    finally Password:='';BackupFiles.Free;end;
    Exit;
  end;
  RequireConnection;
  if not ActiveSelection then raise Exception.Create('接続中のサーバーまたはデータベースを選択してください。');
  if FSettings.Mode=cmConnectionString then
    raise Exception.Create('管理操作には接続文字列の直接指定ではなく、ローカル／リモートサーバーの登録を使用してください。');
  DatabasePath:=FSettings.Database;BackupFiles:=TStringList.Create;
  ServiceOptions:=Default(TServiceOptions);ServiceOptions.Verbose:=True;
  if Operation in [soBackup,soRestore] then begin
    BackupFiles.Add(FSettings.Database+'.fbk');
    if Operation=soRestore then DatabasePath:=FSettings.Database+'.restored.fdb';
    if not ExecuteBackupRestoreDialog(Self,Operation,ServerLabel(FSettings),DatabasePath,BackupFiles,ServiceOptions) then begin BackupFiles.Free;Exit;end;
  end;
  if Operation=soBackup then
    if MessageDlg(Titles[Operation],UTF8Encode('出力先: ')+BackupFiles.Text+LineEnding+
      UTF8Encode('同名のバックアップファイルは上書きされます。実行しますか？'),mtConfirmation,[mbYes,mbNo],0)<>mrYes then begin BackupFiles.Free;Exit;end;
  if (Operation=soRestore) and ServiceOptions.RestoreReplace then
    if MessageDlg(Titles[Operation],UTF8Encode(DatabasePath)+LineEnding+
      UTF8Encode('既存データベースを置き換えます。実行しますか？'),mtWarning,[mbYes,mbNo],0)<>mrYes then begin BackupFiles.Free;Exit;end;
  if Operation=soSweep then
    if MessageDlg(Titles[Operation],'このデータベースでスイープを実行しますか？',mtConfirmation,[mbYes,mbNo],0)<>mrYes then begin BackupFiles.Free;Exit;end;
  UserName:=FSettings.UserName;Role:=FSettings.Role;Password:='';
  if FSettings.Mode=cmLocalTCP then Host:='localhost' else Host:=FSettings.Host;
  if (Pos(':',Host)>0) and (Host[1]<>'[') then Host:='['+Host+']';
  ServiceName:=Host+'/'+IntToStr(FSettings.Port)+':service_mgr';
  try
    if not AskLogin(Self,ServerLabel(FSettings),UserName,Role,Password) then Exit;
    ShowService(Self,Titles[Operation],ServiceName,UserName,Password,Role,DatabasePath,BackupFiles,ServiceOptions,Operation);
  finally Password:='';BackupFiles.Free;end;
end;

function TConsoleForm.ActiveSelection:Boolean;
var N:TTreeNode;Kind:PtrUInt;
begin
  Result:=False;
  if not FConnection.Connected then Exit;
  N:=FObjects.Selected;
  while N<>nil do begin
    Kind:=PtrUInt(N.Data);
    if Kind=200 then Exit(N.Text=FSettings.Name);
    if Kind=300 then Exit(N.Text=TreeServerLabel(FSettings));
    N:=N.Parent;
  end;
end;

procedure TConsoleForm.UpdateQueryHistoryButtons;
begin
  if Assigned(FPreviousQueryTool) then
    FPreviousQueryTool.Enabled:=(FQueryHistory.Count>0) and (FQueryHistoryIndex<>0);
  if Assigned(FNextQueryTool) then
    FNextQueryTool.Enabled:=FQueryHistoryIndex>=0;
end;

procedure TConsoleForm.SQLChanged(Sender:TObject);
var Normalized:string;Caret:TPoint;
begin
  if not FUIReady then Exit;
  if FSQLNormalizing then Exit;
  if Preferences.UpperIdentifiers then begin
    Normalized:=UppercaseIdentifiers(FSQL.Text);
    if Normalized<>FSQL.Text then begin Caret:=FSQL.CaretXY;FSQLNormalizing:=True;
      try FSQL.Text:=Normalized;FSQL.CaretXY:=Caret;finally FSQLNormalizing:=False;end;
    end;
  end;
  if (FQueryHistoryIndex>=0) and not FQueryNavigating then begin
    FQueryHistoryIndex:=-1;FQueryDraft:='';
    UpdateQueryHistoryButtons;
  end;
end;

procedure TConsoleForm.AddQueryToHistory(const SQL:string);
begin
  if (FQueryHistory.Count=0) or (FQueryHistory[FQueryHistory.Count-1]<>SQL) then
    FQueryHistory.Add(SQL);
  while FQueryHistory.Count>100 do FQueryHistory.Delete(0);
  FQueryHistoryIndex:=-1;FQueryDraft:='';
  UpdateQueryHistoryButtons;
end;

procedure TConsoleForm.PreviousQuery(Sender:TObject);
begin
  if not FUIReady then Exit;
  if FQueryHistory.Count=0 then Exit;
  if FQueryHistoryIndex<0 then begin
    FQueryDraft:=FSQL.Text;
    FQueryHistoryIndex:=FQueryHistory.Count-1;
  end else if FQueryHistoryIndex>0 then Dec(FQueryHistoryIndex)
  else Exit;
  FQueryNavigating:=True;
  try FSQL.Text:=FQueryHistory[FQueryHistoryIndex];finally FQueryNavigating:=False;end;
  FSQL.SelStart:=Length(FSQL.Text)+1;
  UpdateQueryHistoryButtons;
end;

procedure TConsoleForm.NextQuery(Sender:TObject);
begin
  if not FUIReady then Exit;
  if FQueryHistoryIndex<0 then Exit;
  if FQueryHistoryIndex<FQueryHistory.Count-1 then begin
    Inc(FQueryHistoryIndex);
    FQueryNavigating:=True;
    try FSQL.Text:=FQueryHistory[FQueryHistoryIndex];finally FQueryNavigating:=False;end;
  end else begin
    FQueryHistoryIndex:=-1;
    FQueryNavigating:=True;
    try FSQL.Text:=FQueryDraft;finally FQueryNavigating:=False;end;
    FQueryDraft:='';
  end;
  FSQL.SelStart:=Length(FSQL.Text)+1;
  UpdateQueryHistoryButtons;
end;

procedure TConsoleForm.AppendResultRow(Q:TSQLQuery; Row:Integer);
var Col:Integer;
begin
  FGrid.RowCount:=Row+1;
  for Col:=0 to Q.FieldCount-1 do
    if Q.Fields[Col].IsNull then FGrid.Cells[Col,Row]:='<NULL>'
    else if Q.Fields[Col].DataType=ftBlob then FGrid.Cells[Col,Row]:='<BLOB>'
    else FGrid.Cells[Col,Row]:=Q.Fields[Col].AsString;
end;

procedure TConsoleForm.HistoryPopup(Sender:TObject);
var HistoryMenu:TPopupMenu; Item:TMenuItem; Index,Step:Integer;
begin
  HistoryMenu:=TPopupMenu(Sender);
  HistoryMenu.Items.Clear;
  if HistoryMenu=FPreviousQueryTool.DropDownMenu then Step:=-1 else Step:=1;
  Index:=FQueryHistoryIndex;
  if Index<0 then Index:=FQueryHistory.Count;
  Inc(Index,Step);
  while (Index>=0) and (Index<FQueryHistory.Count) do begin
    Item:=TMenuItem.Create(HistoryMenu);
    Item.Caption:=StringReplace(UTF8Copy(Trim(StringReplace(FQueryHistory[Index],LineEnding,' ',[rfReplaceAll])),1,80),'&','&&',[rfReplaceAll]);
    Item.Tag:=Index;
    Item.OnClick:=@ChooseHistory;
    HistoryMenu.Items.Add(Item);
    Inc(Index,Step);
  end;
  if (Step=1) and (FQueryHistoryIndex>=0) then begin
    Item:=TMenuItem.Create(HistoryMenu);
    Item.Caption:='編集中のSQLに戻る';
    Item.Tag:=-1;
    Item.OnClick:=@ChooseHistory;
    HistoryMenu.Items.Add(Item);
  end;
end;

procedure TConsoleForm.ChooseHistory(Sender:TObject);
begin
  if FQueryHistoryIndex<0 then FQueryDraft:=FSQL.Text;
  FQueryHistoryIndex:=TMenuItem(Sender).Tag;
  FQueryNavigating:=True;
  try
    if FQueryHistoryIndex<0 then FSQL.Text:=FQueryDraft
    else FSQL.Text:=FQueryHistory[FQueryHistoryIndex];
  finally
    FQueryNavigating:=False;
  end;
  FSQLTabs.ActivePage:=FSQLSheet;
  UpdateQueryHistoryButtons;
end;

procedure TConsoleForm.PrepareSQL(Sender:TObject);
var Q:TSQLQuery; Status:array[0..19] of ISC_STATUS; Buf:array[0..32766] of AnsiChar;
    StmtHandle:isc_stmt_handle; Request:AnsiChar; Plan:string; Size:Integer; Started:Boolean;
begin
  if not FUIReady then Exit;
  RequireConnection;
  if Trim(FSQL.Text)='' then Exit;
  Started:=not FTransaction.Active;
  Q:=NewQuery;
  try
    try
      Q.ParamCheck:=FUseParams.Checked;
      Q.SQL.Text:=FSQL.Text;
      Q.Prepare;
      StmtHandle:=isc_stmt_handle(TPlanCursor(TPlanQuery(Q).Cursor).StatementHandle);
      Request:=Chr(isc_info_sql_get_plan);
      FillChar(Buf,SizeOf(Buf),0);
      if isc_dsql_sql_info(@Status[0],@StmtHandle,1,@Request,SizeOf(Buf),@Buf[0])<>0 then
        raise Exception.Create('Firebirdから実行計画を取得できませんでした。');
      if Buf[0]=Chr(isc_info_sql_get_plan) then begin
        Size:=Ord(Buf[1])+256*Ord(Buf[2]);
        if Size>SizeOf(Buf)-3 then raise Exception.Create('実行計画が応答サイズを超えました。');
        SetString(Plan,PAnsiChar(@Buf[3]),Size);
      end else if Buf[0]=Chr(isc_info_truncated) then
        raise Exception.Create('実行計画が応答サイズを超えました。');
      if Trim(Plan)='' then Plan:='このSQLに表示する実行計画はありません。';
      FSQLPlan.Text:=Trim(Plan);
      FResultTabs.ActivePage:=FPlanSheet;
    except on E:Exception do begin
      FSQLPlan.Clear;
      FResultTabs.ActivePage:=FErrorsSheet;
      Log('前処理エラー: '+E.Message);
    end;end;
  finally
    Q.Free;
    if Started and FTransaction.Active then FTransaction.Rollback;
  end;
end;

procedure TConsoleForm.PrintSQL(Sender:TObject);
var Dialog:TPrintDialog; I,Y,Margin,LineHeight,PrintWidth,Count:Integer; S,Part:string;
begin
  if not FUIReady then Exit;
  if Trim(FSQL.Text)='' then Exit;
  Dialog:=TPrintDialog.Create(FSQLWindow);
  try
    if not Dialog.Execute then Exit;
    Printer.Title:='FBConsole SQL';
    Printer.BeginDoc;
    try
      Printer.Canvas.Font.Name:='Consolas';
      Printer.Canvas.Font.Size:=10;
      LineHeight:=Max(1,Printer.Canvas.TextHeight('Agあ')*5 div 4);
      Margin:=LineHeight*2;
      PrintWidth:=Max(1,Printer.PageWidth-2*Margin);
      Y:=Margin;
      for I:=0 to FSQL.Lines.Count-1 do begin
        S:=StringReplace(FSQL.Lines[I],#9,'    ',[rfReplaceAll]);
        repeat
          Count:=Min(256,UTF8Length(S));
          Part:=UTF8Copy(S,1,Count);
          while (Count>1) and (Printer.Canvas.TextWidth(Part)>PrintWidth) do begin
            Dec(Count);
            Part:=UTF8Copy(S,1,Count);
          end;
          if Y+LineHeight>Printer.PageHeight-Margin then begin Printer.NewPage;Y:=Margin;end;
          Printer.Canvas.TextOut(Margin,Y,Part);
          Inc(Y,LineHeight);
          Delete(S,1,Length(Part));
        until S='';
      end;
      Printer.EndDoc;
    except
      if Printer.Printing then Printer.Abort;
      raise;
    end;
  finally Dialog.Free;end;
end;
procedure TConsoleForm.FetchAllClick(Sender:TObject);
begin
  if not FUIReady then Exit;
  if Sender=FFetchAllMenu then FFetchAllTool.Down:=not FFetchAllTool.Down;
  if Assigned(FFetchAllMenu) then FFetchAllMenu.Checked:=FFetchAllTool.Down;
  if FFetchAllTool.Down and Assigned(FRemainingRows) and FRemainingRows.Active then
  begin
    try
      while not FRemainingRows.EOF do begin
        AppendResultRow(FRemainingRows,FResultRows+1);
        Inc(FResultRows);
        FRemainingRows.Next;
      end;
      FResultTabs.ActivePage:=FDataSheet;
      Log(IntToStr(FResultRows)+' 行を取得しました。');
    finally
      FreeAndNil(FRemainingRows);
    end;
  end;
  if FFetchAllTool.Down then
    Log('全件取得を有効にしました。次回のSELECT実行で全行を読み込みます。')
  else
    Log('全件取得を解除しました。次回のSELECTは1000行まで読み込みます。');
end;

procedure TConsoleForm.FindSQLText(Sender:TObject);
var FindText,SQLText:string; I,StartAt,FoundAt:Integer;
begin
  if not FUIReady then Exit;
  FindText:='';
  if not InputQuery('SQL内を検索','検索する文字列:',FindText) or (FindText='') then Exit;
  SQLText:=FSQL.Text;
  StartAt:=Max(FSQL.SelStart,FSQL.SelEnd);
  FoundAt:=0;
  for I:=StartAt to Length(SQLText)-Length(FindText)+1 do
    if SameText(Copy(SQLText,I,Length(FindText)),FindText) then begin FoundAt:=I;Break;end;
  if FoundAt=0 then
    for I:=1 to Min(StartAt-1,Length(SQLText)-Length(FindText)+1) do
      if SameText(Copy(SQLText,I,Length(FindText)),FindText) then begin FoundAt:=I;Break;end;
  if FoundAt=0 then begin
    MessageDlg('SQL内を検索','文字列が見つかりません。',mtInformation,[mbOK],0);
    Exit;
  end;
  FSQL.SetFocus;FSQL.SelStart:=FoundAt;FSQL.SelEnd:=FoundAt+Length(FindText);
end;

procedure TConsoleForm.WindowMenuPopup(Sender:TObject);
var Item:TMenuItem; K:Integer;
  procedure AddWindow(const ACaption:string;ImageIndex,TagValue:Integer);
  begin
    Item:=TMenuItem.Create(FWindowMenu);Item.Caption:=ACaption;
    Item.ImageIndex:=ImageIndex;Item.Tag:=TagValue;Item.OnClick:=@WindowMenuClick;
    FWindowMenu.Items.Add(Item);
  end;
begin
  FWindowMenu.Items.Clear;
  AddWindow('FBConsole',icServers,0);
  AddWindow('対話型SQL',icSQL,1);
  if FTables.Count>0 then FWindowMenu.Items.Add(TMenuItem.Create(FWindowMenu));
  for K:=0 to FTables.Count-1 do
    AddWindow(TTableWindow(FTables[K]).Caption,icTable,K+2);
end;

procedure TConsoleForm.SwitchSQLWindow(Sender:TObject);
var Target:TForm;
begin
  if not FUIReady then Exit;
  if FTables.Count>0 then Target:=TForm(FTables[0]) else Target:=Self;
  if Target.WindowState=wsMinimized then Target.WindowState:=wsNormal;
  Target.Show;
  Target.BringToFront;
end;

procedure TConsoleForm.WindowMenuClick(Sender:TObject);
var Index:Integer; W:TForm;
begin
  Index:=TMenuItem(Sender).Tag;
  if Index=0 then W:=Self
  else if Index=1 then W:=FSQLWindow
  else if (Index>=2) and (Index-2<FTables.Count) then W:=TForm(FTables[Index-2])
  else Exit;
  if W.WindowState=wsMinimized then W.WindowState:=wsNormal;
  W.Show;W.BringToFront;
end;

procedure TConsoleForm.ExecuteClick(Sender: TObject);
var Q: TSQLQuery; Statements:TStringList; R, C, K, TotalAffected: Integer;
    HasMore, IsResultStatement, ShowResult, AutoCommitExecution: Boolean; StartTick,ElapsedMS:QWord;
    RowsText,RowLimitText,Value,StatementText,UpperStatement:string;
  function UsesPSQLSyntax(const S:string):Boolean;
  var T:string;
  begin
  if not FUIReady then Exit;
    T:=UpperCase(TrimLeft(S));
    Result:=(Pos('EXECUTE BLOCK',T)=1) or (Pos('CREATE PROCEDURE',T)=1) or
      (Pos('ALTER PROCEDURE',T)=1) or (Pos('RECREATE PROCEDURE',T)=1) or
      (Pos('CREATE FUNCTION',T)=1) or (Pos('ALTER FUNCTION',T)=1) or
      (Pos('RECREATE FUNCTION',T)=1) or (Pos('CREATE TRIGGER',T)=1) or
      (Pos('ALTER TRIGGER',T)=1) or (Pos('RECREATE TRIGGER',T)=1) or
      (Pos('CREATE PACKAGE',T)=1) or (Pos('ALTER PACKAGE',T)=1) or
      (Pos('RECREATE PACKAGE',T)=1);
  end;
begin
  RequireConnection;
  if Trim(FSQL.Text) = '' then Exit;
  AutoCommitExecution:=Preferences.AutoCommit;
  // A previous failed rollback must never be committed by a later SELECT.
  if AutoCommitExecution and FPending then begin
    FResultTabs.ActivePage:=FErrorsSheet;
    Log('未確定のSQLがあります。先にロールバックまたは切断してください。次のSQLは実行しませんでした。');
    UpdateStatus;
    Exit;
  end;
  Statements:=SplitFirebirdScript(FSQL.Text);
  try
    if Statements.Count=0 then Exit;
    AddQueryToHistory(FSQL.Text);
    FreeAndNil(FRemainingRows);
    StartTick:=GetTickCount64;
    TotalAffected:=0;
    K:=0;
    RowsText:='0';
    Q:=nil;
    Screen.Cursor:=crHourGlass;
    try
      try
        FPending:=True;
        FResultRows:=-1;
        FGrid.ColCount:=1;
        FGrid.RowCount:=2;
        FGrid.Cells[0,0]:='実行結果';
        FGrid.Cells[0,1]:='';
        for K:=0 to Statements.Count-1 do
        begin
          StatementText:=Trim(Statements[K]);
          UpperStatement:=UpperCase(StatementText);
          Q:=NewQuery;
          try
            Q.ParamCheck:=FUseParams.Checked and not UsesPSQLSyntax(StatementText);
            Q.SQL.Text:=StatementText;
            for C:=0 to Q.Params.Count-1 do
            begin
              Value:='';
              if not InputQuery('SQLパラメータ','値を入力してください  :'+Q.Params[C].Name,Value) then
                raise Exception.Create('SQLパラメータ入力がキャンセルされました。');
              Q.Params[C].AsString:=Value;
            end;
            Q.Prepare;
            if Q.StatementType in [stStartTrans,stCommit,stRollback] then
              raise Exception.Create('トランザクションは画面のコミット／ロールバックボタンで操作してください。');

            IsResultStatement:=Q.StatementType in [stSelect,stExecProcedure];
            if (not IsResultStatement) and FReturnsRows.Checked then
              IsResultStatement:=Pos(' RETURNING ', ' '+UpperStatement+' ')>0;
            ShowResult:=IsResultStatement and FReturnsRows.Checked;
            if IsResultStatement then
            begin
              Q.Open;
              if ShowResult then
              begin
                FGrid.RowCount:=2;
                FGrid.ColCount:=Max(1,Q.FieldCount);
                for C:=0 to Q.FieldCount-1 do
                  FGrid.Cells[C,0]:=Q.Fields[C].FieldName;
                R:=1;
                while (not Q.EOF) and (FFetchAllTool.Down or (R<=1000)) do
                begin
                  AppendResultRow(Q,R);
                  Inc(R);
                  Q.Next;
                end;
                HasMore:=not Q.EOF;
                FResultRows:=R-1;
                RowsText:=IntToStr(R-1);
                if R=1 then
                begin
                  FGrid.RowCount:=2;
                  for C:=0 to FGrid.ColCount-1 do FGrid.Cells[C,1]:='';
                end;
                Log(Format('SQL %d/%d: %d 行を表示しました。',[K+1,Statements.Count,R-1]));
                FResultTabs.ActivePage:=FDataSheet;
              end
              else
              begin
                while not Q.EOF do Q.Next;
                HasMore:=False;
              end;
              if HasMore and (K=Statements.Count-1) then
              begin
                FRemainingRows:=Q;
                Q:=nil;
                Log('残りの行は「全件取得」で読み込めます。');
              end;
              if HasMore then Log('後続SQLがあるため、この結果は先頭1000行まで表示します。');
            end
            else
            begin
              Q.ExecSQL;
              if Q.RowsAffected>0 then Inc(TotalAffected,Q.RowsAffected);
              Log(Format('SQL %d/%dを実行しました。影響行数: %d',[K+1,Statements.Count,Q.RowsAffected]));
            end;
          finally
            Q.Free;
            Q:=nil;
          end;
        end;
        ElapsedMS:=GetTickCount64-StartTick;
        if not FReturnsRows.Checked then RowLimitText:='結果表示なし'
        else if FFetchAllTool.Down then RowLimitText:='全件取得'
        else RowLimitText:='1000行';
        FSQLStats.Lines.Text:='実行時間: '+IntToStr(ElapsedMS)+' ms'+LineEnding+
          '文数: '+IntToStr(Statements.Count)+LineEnding+
          '影響行数: '+IntToStr(TotalAffected)+LineEnding+
          '最終結果行数: '+RowsText+LineEnding+
          '結果表示上限: '+RowLimitText;
        if AutoCommitExecution then begin
          if FTransaction.Active then begin if Assigned(FRemainingRows) then FTransaction.CommitRetaining else FTransaction.Commit;end;
          FPending:=False;FSQLStats.Lines.Add('トランザクション: 自動コミット（確定済み）');Log('自動コミットしました。');
        end else FSQLStats.Lines.Add('トランザクション: 手動コミット（未確定）');
        FResultTabs.ActivePage:=FDataSheet;
        FSQL.Clear;
      except
        on E:Exception do
        begin
          ElapsedMS:=GetTickCount64-StartTick;
          FSQLStats.Lines.Text:='失敗までの時間: '+IntToStr(ElapsedMS)+' ms'+LineEnding+
            '実行済み文数: '+IntToStr(K);
          FResultTabs.ActivePage:=FErrorsSheet;
          Log('SQLスクリプト '+IntToStr(K+1)+'/'+IntToStr(Statements.Count)+' でエラー: '+E.Message);
          if AutoCommitExecution then begin
            try
              // Close retained results before ending the transaction. Even if
              // cursor cleanup fails, still attempt to roll back the updates.
              try
                FreeAndNil(FRemainingRows);
              finally
                if FTransaction.Active then FTransaction.Rollback;
              end;
              FPending:=False;
              FSQLStats.Lines.Add('トランザクション: 自動ロールバック');
              Log('SQL実行が失敗したため、この実行の未確定の変更をロールバックしました。');
            except
              on RollbackError:Exception do begin
                FPending:=True;
                FSQLStats.Lines.Add('トランザクション: 自動ロールバック失敗（SQL実行を停止）');
                Log('自動ロールバックに失敗しました: '+RollbackError.Message+
                  '。先にロールバックまたは切断してください。');
              end;
            end;
          end;
        end;
      end;
    finally
      Q.Free;
      Screen.Cursor:=crDefault;
      UpdateStatus;
    end;
  finally
    Statements.Free;
  end;
end;

procedure TConsoleForm.CommitClick(Sender: TObject);
begin
  if not FUIReady then Exit;
  RequireConnection;
  FreeAndNil(FRemainingRows);
  if FTransaction.Active then FTransaction.Commit;
  FPending := False;
  Log('コミットしました。');
  UpdateStatus;
end;

procedure TConsoleForm.RollbackClick(Sender: TObject);
begin
  if not FUIReady then Exit;
  RequireConnection;
  FreeAndNil(FRemainingRows);
  if FTransaction.Active then FTransaction.Rollback;
  FPending := False;
  Log('ロールバックしました。表示結果は実行時点のものです。');
  UpdateStatus;
end;

procedure TConsoleForm.ExportClick(Sender: TObject);
var D: TSaveDialog; Lines: TStringList; R, C: Integer; S: string;
begin
  if not FUIReady then Exit;
  if FResultRows < 0 then
    raise Exception.Create('先に結果を返すSQLを実行してください。');
  D := TSaveDialog.Create(nil);
  Lines := TStringList.Create;
  try
    D.Filter := 'CSV UTF-8|*.csv';
    D.DefaultExt := 'csv';
    D.Options := D.Options + [ofOverwritePrompt];
    if not D.Execute then Exit;
    for R := 0 to FResultRows do
    begin
      S := '';
      for C := 0 to FGrid.ColCount - 1 do
      begin
        if C > 0 then S := S + ',';
        S := S + CSVCell(FGrid.Cells[C, R]);
      end;
      Lines.Add(S);
    end;
    Lines.SaveToFile(D.FileName);
    Log(IntToStr(FResultRows)+'行をCSVに保存しました。NULLは<NULL>、バイナリBLOBは<BLOB>です。');
  finally
    Lines.Free;
    D.Free;
  end;
end;

procedure TConsoleForm.SaveProfile(Sender: TObject);
begin
  if not FUIReady then Exit;
  WriteSettings(FConfig, FSettings);
  if FProfiles.IndexOf(FSettings.Name) < 0 then FProfiles.Add(FSettings.Name);
  if FConnection.Connected then RefreshObjects(nil) else RebuildTree;
  Log('接続設定を保存しました（パスワードを除く）。');
end;

procedure TConsoleForm.LoadSQL(Sender: TObject);
var D: TOpenDialog;
begin
  if not FUIReady then Exit;
  D := TOpenDialog.Create(nil);
  try
    D.Filter := 'SQL UTF-8|*.sql|All files|*';
    if D.Execute then
    begin
      FSQL.Lines.LoadFromFile(D.FileName);
      OpenSQL(nil);
    end;
  finally
    D.Free;
  end;
end;

procedure TConsoleForm.SaveSQL(Sender: TObject);
var D: TSaveDialog;
begin
  if not FUIReady then Exit;
  D := TSaveDialog.Create(nil);
  try
    D.Filter := 'SQL UTF-8|*.sql';
    D.DefaultExt := 'sql';
    D.Options := D.Options + [ofOverwritePrompt];
    if D.Execute then FSQL.Lines.SaveToFile(D.FileName);
  finally
    D.Free;
  end;
end;

procedure TConsoleForm.ShowDefinition(Sender: TObject);
var N, S: string; K: PtrUInt;
begin
  if not FUIReady then Exit;
  if (FObjects.Selected = nil) or (FObjects.Selected.Data = nil) then Exit;
  if PtrUInt(FObjects.Selected.Data) >= 100 then Exit;
  N := QuotedStr(FObjects.Selected.Text);
  K := PtrUInt(FObjects.Selected.Data);
  case K of
    1, 2: S := 'SELECT TRIM(RF.RDB$FIELD_NAME) AS COLUMN_NAME, ' +
      'RF.RDB$FIELD_POSITION AS COLUMN_POSITION, F.RDB$FIELD_TYPE AS TYPE_CODE, ' +
      'F.RDB$FIELD_SUB_TYPE AS "SUB_TYPE", F.RDB$FIELD_LENGTH AS BYTE_LENGTH, ' +
      'F.RDB$FIELD_PRECISION AS NUMERIC_PRECISION, F.RDB$FIELD_SCALE AS SCALE, ' +
      'RF.RDB$NULL_FLAG AS NOT_NULL_FLAG, RF.RDB$DEFAULT_SOURCE AS DEFAULT_SQL, ' +
      'F.RDB$COMPUTED_SOURCE AS COMPUTED_SQL ' +
      'FROM RDB$RELATION_FIELDS RF JOIN RDB$FIELDS F ON F.RDB$FIELD_NAME=RF.RDB$FIELD_SOURCE ' +
      'WHERE RF.RDB$RELATION_NAME=' + N + ' ORDER BY RF.RDB$FIELD_POSITION';
    3: S := 'SELECT RDB$PROCEDURE_SOURCE AS SOURCE_SQL FROM RDB$PROCEDURES WHERE RDB$PROCEDURE_NAME=' + N;
    4: S := 'SELECT RDB$TRIGGER_SOURCE AS SOURCE_SQL, RDB$TRIGGER_TYPE AS TRIGGER_TYPE, RDB$TRIGGER_INACTIVE AS "INACTIVE" FROM RDB$TRIGGERS WHERE RDB$TRIGGER_NAME=' + N;
    5: S := 'SELECT RDB$GENERATOR_NAME AS SEQUENCE_NAME, '+
      FirebirdCapabilities(FConnection).FieldSQL('RDB$GENERATORS','','RDB$INITIAL_VALUE','INITIAL_VALUE','CAST(NULL AS BIGINT)')+', '+
      FirebirdCapabilities(FConnection).FieldSQL('RDB$GENERATORS','','RDB$GENERATOR_INCREMENT','INCREMENT_BY','CAST(1 AS BIGINT)')+', RDB$SYSTEM_FLAG AS SYSTEM_FLAG, '+
      'RDB$DESCRIPTION AS DESCRIPTION, GEN_ID('+QuoteIdentifier(FObjects.Selected.Text)+
      ', 0) AS CURRENT_VALUE FROM RDB$GENERATORS WHERE RDB$GENERATOR_NAME='+N;
    6: S := 'SELECT RDB$FIELD_TYPE AS TYPE_CODE, RDB$FIELD_PRECISION AS NUMERIC_PRECISION, RDB$FIELD_SCALE AS SCALE, RDB$DEFAULT_SOURCE AS DEFAULT_SQL, RDB$VALIDATION_SOURCE AS CHECK_SQL FROM RDB$FIELDS WHERE RDB$FIELD_NAME=' + N;
    7: S := 'SELECT TRIM(I.RDB$RELATION_NAME) AS TABLE_NAME, I.RDB$UNIQUE_FLAG AS UNIQUE_FLAG, I.RDB$INDEX_INACTIVE AS "INACTIVE", TRIM(S.RDB$FIELD_NAME) AS COLUMN_NAME, S.RDB$FIELD_POSITION AS COLUMN_POSITION FROM RDB$INDICES I LEFT JOIN RDB$INDEX_SEGMENTS S ON S.RDB$INDEX_NAME=I.RDB$INDEX_NAME WHERE I.RDB$INDEX_NAME=' + N + ' ORDER BY S.RDB$FIELD_POSITION';
    8: S := ExternalFunctionsSQL(FConnection,True,FObjects.Selected.Text);
    12: S := 'SELECT RDB$FUNCTION_NAME AS FILTER_NAME, RDB$MODULE_NAME AS MODULE_NAME, '+
      'RDB$ENTRYPOINT AS ENTRYPOINT, RDB$INPUT_SUB_TYPE AS INPUT_SUB_TYPE, '+
      'RDB$OUTPUT_SUB_TYPE AS OUTPUT_SUB_TYPE, RDB$DESCRIPTION AS DESCRIPTION '+
      'FROM RDB$FILTERS WHERE RDB$FUNCTION_NAME='+N;
    9: S := 'SELECT RDB$MESSAGE AS MESSAGE FROM RDB$EXCEPTIONS WHERE RDB$EXCEPTION_NAME=' + N;
    10: S := 'SELECT RDB$ROLE_NAME AS ROLE_NAME, RDB$OWNER_NAME AS OWNER_NAME FROM RDB$ROLES WHERE RDB$ROLE_NAME=' + N;
    11: S := 'SELECT RDB$PACKAGE_HEADER_SOURCE AS HEADER_SQL, RDB$PACKAGE_BODY_SOURCE AS BODY_SQL FROM RDB$PACKAGES WHERE RDB$PACKAGE_NAME=' + N;
    13: S := 'SELECT RDB$PACKAGE_NAME AS PACKAGE_NAME, RDB$FUNCTION_NAME AS ROUTINE_NAME, '+
      'RDB$FUNCTION_SOURCE AS SOURCE_SQL, RDB$DESCRIPTION AS DESCRIPTION '+
      'FROM RDB$FUNCTIONS WHERE RDB$PACKAGE_NAME='+QuotedStr(FObjects.Selected.Parent.Text)+
      ' AND RDB$FUNCTION_NAME='+N;
    14: S := 'SELECT RDB$PACKAGE_NAME AS PACKAGE_NAME, RDB$PROCEDURE_NAME AS ROUTINE_NAME, '+
      'RDB$PROCEDURE_SOURCE AS SOURCE_SQL, RDB$DESCRIPTION AS DESCRIPTION '+
      'FROM RDB$PROCEDURES WHERE RDB$PACKAGE_NAME='+QuotedStr(FObjects.Selected.Parent.Text)+
      ' AND RDB$PROCEDURE_NAME='+N;
    else Exit;
  end;
  FSQL.Text := S;
  FReturnsRows.Checked := True;
  OpenSQL(nil);
  ExecuteClick(nil);
end;

function TConsoleForm.ValidateOptions(const Value:TConsolePreferences):Boolean;
var I:Integer;
begin
  Result:=True;
  if Value.AutoCommit=Preferences.AutoCommit then Exit;
  for I:=0 to Screen.FormCount-1 do if Screen.Forms[I] is TConsoleForm then
    if TConsoleForm(Screen.Forms[I]).FPending then begin
      MessageDlg('コミット方法','未確定のSQLがあります。先にコミットまたはロールバックしてください。',mtWarning,[mbOK],0);Exit(False);
    end;
end;
procedure TConsoleForm.OptionsClick(Sender:TObject);
begin
  if not FUIReady then Exit; ShowConsoleOptions(Self,@ValidateOptions);end;
procedure TConsoleForm.HighlightOptionsClick(Sender:TObject);
begin
  if not FUIReady then Exit; ShowHighlightOptions(Self);end;

procedure TConsoleForm.AboutClick(Sender: TObject);
begin
  if not FUIReady then Exit;
  ShowAboutDialog(Self);
end;

procedure TConsoleForm.RunSmokeTest(const ClientLibrary, DatabasePath, ReportPath: string);
var N: TTreeNode;Q:TSQLQuery;TestWindow:TTableWindow;MetadataLines:TStringList;
    BuilderIndex,ButtonIndex,RightEdge:Integer;
    Bar:TToolBar;
    Button:TToolButton;
    GeneratedDefinition,WideDefinition:string;
  procedure Checkpoint(const Stage:string);
  var Lines:TStringList;
  begin Lines:=TStringList.Create;try Lines.Add(Stage);Lines.SaveToFile(ReportPath+'.stage');finally Lines.Free;end;end;
begin
  // Invoked only with --smoke-test against the scratch integration database.
  // No profile or password is saved, and all query transactions are rolled back.
  FSettings := DefaultSettings;
  FSettings.Name := 'Smoke test';
  FSettings.ClientLibrary := ClientLibrary;
  FSettings.Database := DatabasePath;
  FSettings.Mode := cmConnectionString;
  Checkpoint('connect');
  ConnectTo(FSettings, '');
  if not FConnection.Connected then
    raise Exception.Create('Smoke test: connection failed: ' + FLog.Text);
  if FObjects.Items.Count < 14 then
    raise Exception.Create('Smoke test: catalog tree not populated');
  OpenSQL(nil);
  if (FSQLTabs.ActivePage<>FSQLSheet) or (FSQL.Text<>'') then
    raise Exception.Create('Smoke test: initial SQL editor must be visible and empty');
  BuilderIndex:=FSQLCatalog.Items.IndexOf('TX_TEST');
  if BuilderIndex<0 then raise Exception.Create('Smoke test: SQL catalog missing test table');
  FSQLCatalog.ItemIndex:=BuilderIndex;
  SQLCatalogClick(nil);
  AddSQLTable(nil);
  FSQLFields.ItemIndex:=FSQLFields.Items.IndexOf('ID');
  AddSQLField(nil);
  FUseTableAlias.Checked:=True;
  FBuilderGrid.Cells[4,1]:='DESC';
  UpdateBuilderSQL(nil);
  if (Pos('SELECT T1."ID"',FSQL.Text)=0) or
     (Pos('FROM "TX_TEST" AS T1',FSQL.Text)=0) or
     (Pos('ORDER BY T1."ID" DESC',FSQL.Text)=0) then
    raise Exception.Create('Smoke test: query builder SQL generation mismatch: '+FSQL.Text);
  Log('PASS: SQL catalog, field list, table alias, sort and SELECT generation.');
  N := FObjects.Items.GetFirstNode;
  while (N <> nil) and (N.Text <> 'TX_TEST') do N := N.GetNext;
  if N = nil then raise Exception.Create('Smoke test: table missing');
  FObjects.Selected := N;
  TreeChanged(nil, N.Parent);
  if (FList.Items.Count < 1) or (FList.Items[0].Caption <> 'TX_TEST') then
    raise Exception.Create('Smoke test: right pane object list mismatch');
  Checkpoint('table properties');
  BrowseObject(nil);
  if FTables.Count<>1 then raise Exception.Create('Table properties window missing');
  Checkpoint('table CRUD');
  TTableWindow(FTables[0]).RunSelfTest;
  Q:=NewQuery;
  try
    if FirebirdCapabilities(FConnection).Major>=3 then GeneratedDefinition:='INTEGER GENERATED BY DEFAULT AS IDENTITY' else GeneratedDefinition:='INTEGER';
    if FirebirdCapabilities(FConnection).Major>=4 then WideDefinition:='INT128' else WideDefinition:='BIGINT';
  Checkpoint('composite schema');
    Q.SQL.Text:='CREATE TABLE FBCONSOLE_EDIT_TEST (WORK_DATE DATE NOT NULL, UID VARCHAR(32) NOT NULL, '+
      'IN_TIME TIME, OUT_TIME TIME, WORK_HOURS NUMERIC(5,2), NOTE VARCHAR(80) CHARACTER SET UTF8, '+
      'GENERATED_VALUE '+GeneratedDefinition+', WIDE_VALUE '+WideDefinition+', REF_ID INTEGER, '+
      'TOTAL COMPUTED BY (WORK_HOURS*2), PRIMARY KEY(WORK_DATE,UID), CHECK(WORK_HOURS>=0), '+
      'CONSTRAINT FK_FBCONSOLE_REF FOREIGN KEY(REF_ID) REFERENCES TX_TEST(ID))';
    Q.ExecSQL;FTransaction.Commit;
    try
      TestWindow:=TTableWindow.CreateTable(Self,FConnection,'FBCONSOLE_EDIT_TEST',False);
  Checkpoint('composite CRUD');
      try TestWindow.RunCompositeSelfTest;finally TestWindow.Free;end;
  Checkpoint('metadata extraction');
      MetadataLines:=ExtractDatabaseMetadata(FConnection,FTransaction);
      try
        if MetadataLines.IndexOf('CREATE TABLE "FBCONSOLE_EDIT_TEST" (')<0 then
          raise Exception.Create('Smoke test: database metadata missing table DDL');
        if MetadataLines.IndexOf('  CONSTRAINT "INTEG_5" PRIMARY KEY ("WORK_DATE", "UID")')<0 then
          if Pos('PRIMARY KEY ("WORK_DATE", "UID")',MetadataLines.Text)=0 then
            raise Exception.Create('Smoke test: database metadata missing composite primary key');
        if Pos('FOREIGN KEY ("REF_ID") REFERENCES "TX_TEST" ("ID")',MetadataLines.Text)=0 then
          raise Exception.Create('Smoke test: database metadata missing foreign key');
        if (Pos('CHECK',MetadataLines.Text)=0) or (Pos('WORK_HOURS',MetadataLines.Text)=0) then
          raise Exception.Create('Smoke test: database metadata missing check constraint');
      finally MetadataLines.Free;end;
    finally
      Q.SQL.Text:='DROP TABLE FBCONSOLE_EDIT_TEST';Q.ExecSQL;FTransaction.Commit;
    end;
  finally Q.Free;end;
  Checkpoint('database and monitoring properties');
  DatabaseProperties(nil);ConnectedUsers(nil);DatabaseStatistics(nil);
  ShowDefinition(nil);
  if (FResultRows <> 1) or (FGrid.Cells[0, 1] <> 'ID') then
    raise Exception.Create('Smoke test: column metadata mismatch: ' + FLog.Text);
  RollbackClick(nil);
  Checkpoint('wide numeric SQL');
  if FirebirdCapabilities(FConnection).Major>=4 then
    FSQL.Text := 'SELECT CAST(12345678901234567890123456789012345678 AS INT128) AS I FROM RDB$DATABASE'
  else FSQL.Text := 'SELECT CAST(123456789012345678 AS NUMERIC(18,0)) AS I FROM RDB$DATABASE';
  FReturnsRows.Checked := True;
  ExecuteClick(nil);
  if (FirebirdCapabilities(FConnection).Major>=4)and(FGrid.Cells[0,1]<>'12345678901234567890123456789012345678') then
    raise Exception.Create('Smoke test: INT128 mismatch');
  if (FirebirdCapabilities(FConnection).Major<4)and(FGrid.Cells[0,1]<>'123456789012345678') then
    raise Exception.Create('Smoke test: exact NUMERIC mismatch');
  RollbackClick(nil);
  Checkpoint('SQL toolbar and plan');
  FSQLWindow.Width:=FSQLWindow.Constraints.MinWidth;
  FSQLWindow.Show;
  Application.ProcessMessages;
  Bar:=TToolBar(FFetchAllTool.Parent);
  RightEdge:=0;
  for ButtonIndex:=0 to Bar.ButtonCount-1 do begin
    Button:=Bar.Buttons[ButtonIndex];
    if (Button.Top<>Bar.Buttons[0].Top) or (Button.Left<RightEdge) or
       (Button.Left+Button.Width>Bar.ClientWidth) or
       (Button.Top+Button.Height>Bar.ClientHeight) then
      raise Exception.CreateFmt('Smoke test: clipped SQL toolbar button %d (%d,%d %dx%d in %dx%d)',
        [ButtonIndex,Button.Left,Button.Top,Button.Width,Button.Height,Bar.ClientWidth,Bar.ClientHeight]);
    RightEdge:=Button.Left+Button.Width;
  end;
  if (FUseParams.Left<FFetchAllTool.Parent.Left+FFetchAllTool.Parent.Width) or
     (FReturnsRows.Left<FUseParams.Left+FUseParams.Width) or
     (FReturnsRows.Left+FReturnsRows.Width>FReturnsRows.Parent.ClientWidth) then
    raise Exception.CreateFmt('Smoke test: SQL toolbar layout (%d %d %d %d %d %d)',
      [FFetchAllTool.Parent.Width,FUseParams.Left,FUseParams.Width,FReturnsRows.Left,FReturnsRows.Width,FReturnsRows.Parent.ClientWidth]);
  FSQL.Text:='SELECT ID FROM TX_TEST WHERE ID=:id';
  PrepareSQL(nil);
  if (FResultTabs.ActivePage<>FPlanSheet) or (Pos('TX_TEST',UpperCase(FSQLPlan.Text))=0) then
    raise Exception.Create('Smoke test: missing Firebird plan: '+FSQLPlan.Text);
  FSQL.Text:='SELECT FIRST 1010 A.RDB$FIELD_NAME FROM RDB$RELATION_FIELDS A CROSS JOIN RDB$RELATION_FIELDS B';
  ExecuteClick(nil);
  if FSQL.Text<>'' then raise Exception.Create('Smoke test: executed SQL still in editor');
  PreviousQuery(nil);
  if Pos('SELECT FIRST 1010',FSQL.Text)<>1 then raise Exception.Create('Smoke test: executed SQL not recalled');
  NextQuery(nil);
  if FSQL.Text<>'' then raise Exception.Create('Smoke test: draft should be empty');
  if FResultRows<>1000 then raise Exception.Create('Smoke test: initial fetch limit');
  FetchAllClick(FFetchAllMenu);
  if FResultRows<>1010 then raise Exception.Create('Smoke test: fetch remaining rows');
  RollbackClick(nil);
  Checkpoint('expected SQL failure');
  FSQL.Text:='SELECT FROM';
  ExecuteClick(nil);
  if (FResultTabs.ActivePage<>FErrorsSheet) or (Trim(FSQL.Text)<>'SELECT FROM') then
    raise Exception.Create('Smoke test: failed SQL should remain editable');
  FSQL.Text:='draft';
  HistoryPopup(FPreviousQueryTool.DropDownMenu);
  ChooseHistory(FPreviousQueryTool.DropDownMenu.Items[0]);
  NextQuery(nil);
  if Trim(FSQL.Text)<>'draft' then raise Exception.Create('Smoke test: history draft');
  RollbackClick(nil);
  Checkpoint('automatic commit');
  Preferences.AutoCommit:=True;
  FSQL.Text:='INSERT INTO TX_TEST VALUES (777)';ExecuteClick(nil);
  if FPending then raise Exception.Create('Smoke test: auto commit still pending');
  RollbackClick(nil);Q:=NewQuery;
  try Q.SQL.Text:='SELECT COUNT(*) FROM TX_TEST WHERE ID=777';Q.Open;if Q.Fields[0].AsInteger<>1 then raise Exception.Create('Smoke test: auto commit was rolled back');Q.Close;finally Q.Free;end;
  FSQL.Text:='DELETE FROM TX_TEST WHERE ID=777';ExecuteClick(nil);
  FFetchAllTool.Down:=False;
  FSQL.Text:='SELECT FIRST 1010 A.RDB$FIELD_NAME FROM RDB$RELATION_FIELDS A CROSS JOIN RDB$RELATION_FIELDS B';ExecuteClick(nil);
  if FPending or not Assigned(FRemainingRows) then raise Exception.Create('Smoke test: automatic commit lost the result cursor');
  FFetchAllTool.Down:=True;FetchAllClick(nil);
  if FResultRows<>1010 then raise Exception.Create('Smoke test: automatic commit fetch-all failed');
  Preferences.AutoCommit:=False;
  FSQL.Text:='INSERT INTO TX_TEST VALUES (778)';ExecuteClick(nil);RollbackClick(nil);Q:=NewQuery;
  try Q.SQL.Text:='SELECT COUNT(*) FROM TX_TEST WHERE ID=778';Q.Open;if Q.Fields[0].AsInteger<>0 then raise Exception.Create('Smoke test: manual rollback failed');Q.Close;finally Q.Free;end;
  if not EndSession then raise Exception.Create('Smoke test: disconnect failed');
  if FSQLWindow.Visible then raise Exception.Create('Smoke test: SQL window not hidden on disconnect');
  if FObjects.Items.Count < 3 then raise Exception.Create('Smoke test: registrations lost on disconnect');
  Log('PASS: connection, tree/actions, table property tabs, scalar/composite-key CRUD, date/time/decimal/UTF8/NULL, identity/computed columns, failed apply rollback, monitoring queries, database metadata extraction, exact numeric types, disconnect.');
  FLog.Lines.SaveToFile(ReportPath);
end;

{$I tools/guide-capture.inc}

end.
