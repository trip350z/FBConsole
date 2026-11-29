unit ConsoleHostForm;
{$mode objfpc}{$H+}{$codepage utf8}
interface
uses Classes,SysUtils,Forms,Controls,StdCtrls,ExtCtrls,ComCtrls,Buttons,Graphics,Dialogs,Menus,MainForm,ConnectionSettings,AppTheme;
type
TConsoleHost = class(TForm)
  published
    ToolbarSurface: TPanel;
    LeftSurface: TPanel;
    Explorer: TTreeView;
    Divider: TSplitter;
    WorkSurface: TPanel;
    Pages: TPageControl;
    procedure CheckSessions(Sender:TObject; var CanClose:Boolean);
    procedure ExplorerChanged(Sender:TObject);
    procedure ExplorerMouse(Sender:TObject; Button:TMouseButton; Shift:TShiftState; X,Y:Integer);
    procedure ExplorerOpen(Sender:TObject);
    procedure PageChanged(Sender:TObject);
  private
    FUIReady:Boolean;

  public

    ActiveBar:TToolBar;

    RefreshQueued, FExplorerBusy:Boolean;
    procedure RefreshExplorer(Data:PtrInt);
    procedure QueueRefresh;

    procedure RemoveTab(Data:PtrInt);
  public
    constructor Create(AOwner:TComponent); override;
    destructor Destroy; override;
    function AddSession:TConsoleForm;
    function SessionForConnection:TConsoleForm;
    procedure CheckLibrary(const LibraryPath:string);
    {$IFDEF MULTIDB_TEST}procedure CheckTwoDatabases;{$ENDIF}
  end;
var ConsoleHost:TConsoleHost;
implementation

{$R *.lfm}
uses {$if defined(MULTIDB_TEST) and defined(LCLQt6)}qt6,qtwidgets,{$endif}
  LCLType, TableWindow, ConsoleImages;
function TreeServerLabel(const S:TConnectionSettings):string;
begin
 if Trim(S.ServerAlias)<>''then Result:=S.ServerAlias else Result:=ServerLabel(S);
end;
function MatchingNode(Tree:TTreeView; Source:TTreeNode; CreateMissing:Boolean):TTreeNode;
var ParentNode:TTreeNode;
begin
  Result:=nil;
  if Source=nil then Exit;
  ParentNode:=nil;
  if Source.Parent<>nil then begin
    ParentNode:=MatchingNode(Tree,Source.Parent,CreateMissing);
    if ParentNode=nil then Exit;
    Result:=ParentNode.GetFirstChild;
  end else Result:=Tree.Items.GetFirstNode;
  while Result<>nil do begin
    if (Result.Data=Source.Data) and (Result.Text=Source.Text) then Exit;
    Result:=Result.GetNextSibling;
  end;
  if CreateMissing then begin
    Result:=Tree.Items.AddChild(ParentNode,Source.Text);
    Result.Data:=Source.Data;
  end;
end;

constructor TConsoleHost.Create(AOwner:TComponent);
begin
  inherited Create(AOwner);
  FUIReady:=True;
  ApplyModernTheme(Self);
end;

procedure TConsoleHost.QueueRefresh;
begin
  if RefreshQueued or (csDestroying in ComponentState) then Exit;
  RefreshQueued:=True;
  Application.QueueAsyncCall(@RefreshExplorer,0);
end;

procedure TConsoleHost.RefreshExplorer(Data:PtrInt);
var I:Integer; Session,ActiveSession:TConsoleForm; Source,Dest:TTreeNode;
begin
  RefreshQueued:=False;
  if Pages.ActivePage=nil then Exit;
  ActiveSession:=TConsoleForm(Pages.ActivePage.Controls[0]);
  FExplorerBusy:=True;
  Explorer.Items.BeginUpdate;
  try
    Explorer.Items.Clear;
    for I:=0 to Pages.PageCount-1 do begin
      Session:=TConsoleForm(Pages.Pages[I].Controls[0]);
      Source:=Session.FObjects.Items.GetFirstNode;
      while Source<>nil do begin
        Dest:=MatchingNode(Explorer,Source,True);
        if (Dest.ImageIndex<0) or (Source.ImageIndex in [icServer,icDatabase]) then begin
          Dest.ImageIndex:=Source.ImageIndex;
          Dest.SelectedIndex:=Source.SelectedIndex;
        end;
        Source:=Source.GetNext;
      end;
    end;
    for I:=0 to Pages.PageCount-1 do begin
      Session:=TConsoleForm(Pages.Pages[I].Controls[0]);
      Source:=Session.FObjects.Items.GetFirstNode;
      while Source<>nil do begin
        if Source.Expanded then MatchingNode(Explorer,Source,False).Expand(False);
        Source:=Source.GetNext;
      end;
    end;
    Explorer.Selected:=MatchingNode(Explorer,ActiveSession.FObjects.Selected,False);
  finally
    Explorer.Items.EndUpdate;
    FExplorerBusy:=False;
  end;
end;

procedure TConsoleHost.ExplorerChanged(Sender:TObject);
var I,Score,BestScore:Integer; Page,Best:TTabSheet; Session:TConsoleForm;
    Local,Chosen,DBNode,Node:TTreeNode;
begin
  if not FUIReady then Exit;
  Node:=Explorer.Selected;
  if FExplorerBusy or (Node=nil) then Exit;
  Best:=nil; Chosen:=nil; BestScore:=-1;
  DBNode:=Node;
  while (DBNode<>nil) and (PtrUInt(DBNode.Data)<>200) do DBNode:=DBNode.Parent;
  for I:=0 to Pages.PageCount-1 do begin
    Page:=Pages.Pages[I];
    Session:=TConsoleForm(Page.Controls[0]);
    Local:=MatchingNode(Session.FObjects,Node,False);
    if Local=nil then Continue;
    Score:=Ord(Page=Pages.ActivePage);
    if (DBNode<>nil) and Session.FConnection.Connected and
      SameText(Session.FSettings.Name,DBNode.Text) then Inc(Score,8);
    if (DBNode=nil) and Session.FServerSession.IsLoggedIn and
      (Session.FServerSession.Matches(Session.FSettings)) and
      (Node.Text=TreeServerLabel(Session.FSettings)) then Inc(Score,4);
    if Score>BestScore then begin Best:=Page;Chosen:=Local;BestScore:=Score;end;
  end;
  if Best=nil then Exit;
  FExplorerBusy:=True;
  try
    Pages.ActivePage:=Best;
    Session:=TConsoleForm(Best.Controls[0]);
    Session.FObjects.Selected:=Chosen;
    Session.TreeChanged(nil,Chosen);
    PageChanged(nil);
  finally FExplorerBusy:=False;end;
end;

procedure TConsoleHost.ExplorerOpen(Sender:TObject);
begin
  if not FUIReady then Exit;
  if Pages.ActivePage<>nil then TConsoleForm(Pages.ActivePage.Controls[0]).BrowseObject(nil);
end;

procedure TConsoleHost.ExplorerMouse(Sender:TObject;Button:TMouseButton;Shift:TShiftState;X,Y:Integer);
var Node:TTreeNode;
begin
  if not FUIReady then Exit;
  if Button=mbRight then begin
    Node:=Explorer.GetNodeAt(X,Y);
    if Node<>nil then Explorer.Selected:=Node;
  end;
end;

destructor TConsoleHost.Destroy;
begin
  FUIReady:=False;
  Application.RemoveAsyncCalls(Self);
  if Assigned(Explorer) then begin Explorer.OnSelectionChanged:=nil;Explorer.Images:=nil;Explorer.PopupMenu:=nil;end;
  if Assigned(Pages) then Pages.OnChange:=nil;
  Menu:=nil;
  inherited Destroy;
end;

procedure TConsoleHost.CheckLibrary(const LibraryPath:string);
var I:Integer; Session:TConsoleForm;
begin
  for I:=0 to Pages.PageCount-1 do begin
    Session:=TConsoleForm(Pages.Pages[I].Controls[0]);
    if Session.FLoader.Enabled and
       (not SameFileName(ExpandFileName(Session.FLoader.LibraryName),ExpandFileName(LibraryPath))) and
       (Session.FConnection.Connected or Session.FServerSession.IsLoggedIn) then
      raise Exception.Create('同時接続では同じFirebirdクライアントライブラリを指定してください。');
  end;
end;

function TConsoleHost.AddSession:TConsoleForm;
var Page:TTabSheet; I:Integer;
begin
  Page:=TTabSheet.Create(Pages);
  try
    Page.Caption:='未接続';
    Result:=TConsoleForm.Create(Page);
    Result.Menu:=nil;
    Result.BorderStyle:=bsNone;
    Result.Parent:=Page;
    Result.FObjects.Visible:=False;
    for I:=0 to Result.ControlCount-1 do
      if Result.Controls[I] is TSplitter then Result.Controls[I].Visible:=False;
    Result.Align:=alClient;
    Page.PageControl:=Pages;
    Pages.ActivePage:=Page;
    Result.Show;
    PageChanged(nil);
    QueueRefresh;
  except
    Page.Free;
    raise;
  end;
end;

function TConsoleHost.SessionForConnection:TConsoleForm;
var I:Integer;
begin
  for I:=0 to Pages.PageCount-1 do begin
    Result:=TConsoleForm(Pages.Pages[I].Controls[0]);
    if not Result.FConnection.Connected and not Result.FServerSession.IsLoggedIn then begin
      Pages.ActivePageIndex:=I;
      PageChanged(nil);
      Exit;
    end;
  end;
  Result:=AddSession;
end;

procedure TConsoleHost.PageChanged(Sender:TObject);
var Session:TConsoleForm;
begin
  if not FUIReady then Exit;
  if (Pages.ActivePage=nil) or (Pages.ActivePage.ControlCount=0) then Exit;
  Session:=TConsoleForm(Pages.ActivePage.Controls[0]);
  if ActiveBar<>Session.FConnectTool.Parent then begin
    if Assigned(ActiveBar) then begin
      ActiveBar.Parent:=TConsoleForm(ActiveBar.Owner);
      ActiveBar.Align:=alTop;
      ActiveBar.BorderSpacing.Around:=5;
    end;
    ActiveBar:=TToolBar(Session.FConnectTool.Parent);
    ActiveBar.Parent:=ToolbarSurface;
    ActiveBar.BorderSpacing.Around:=0;
    ActiveBar.Align:=alClient;
  end;
  Explorer.Images:=Session.FImages;
  Explorer.PopupMenu:=Session.FObjects.PopupMenu;
  Menu:=Session.FSessionMenu;
  Caption:=Session.Caption;
end;

procedure TConsoleHost.CheckSessions(Sender:TObject;var CanClose:Boolean);
var I:Integer; Session:TConsoleForm;
begin
  if not FUIReady then Exit;
  for I:=0 to Pages.PageCount-1 do begin
    Session:=TConsoleForm(Pages.Pages[I].Controls[0]);
    if Session.FPending or (Session.FTables.Count>0) then begin
      Pages.ActivePageIndex:=I;
      PageChanged(nil);
      if not Session.EndSession then begin CanClose:=False; Exit;end;
    end;
  end;
  CanClose:=True;
end;

procedure TConsoleHost.RemoveTab(Data:PtrInt);
var Page:TTabSheet; I:Integer;
begin
  for I:=0 to Pages.PageCount-1 do begin
    Page:=Pages.Pages[I];
    if PtrInt(Page)<>Data then Continue;
    if not TConsoleForm(Page.Controls[0]).EndSession then Exit;
    if Pages.PageCount=1 then AddSession;
    Menu:=nil;
    Page.Free;
    PageChanged(nil);
    Exit;
  end;
end;


{$IFDEF MULTIDB_TEST}{$I tests/multidb.inc}{$ENDIF}
end.
