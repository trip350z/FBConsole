unit SQLWindow;
{$mode objfpc}{$H+}{$codepage utf8}
interface
uses Classes,SysUtils,Forms,Controls,StdCtrls,ExtCtrls,ComCtrls,Buttons,Graphics,Grids,Menus,SynEdit,LMessages;
type TSQLForm=class(TForm)
  published
    CloseSQLButton: TButton;
    FSQLStatus: TStatusBar;
    Panel1: TPanel;
    SQLToolSlot: TPanel;
    ToolBar1: TToolBar;
    FPreviousQueryTool: TToolButton;
    FNextQueryTool: TToolButton;
    ToolButton1: TToolButton;
    ToolButton2: TToolButton;
    ToolButton3: TToolButton;
    FFetchAllTool: TToolButton;
    ToolButton4: TToolButton;
    ToolButton5: TToolButton;
    ToolButton6: TToolButton;
    ToolButton7: TToolButton;
    ToolButton8: TToolButton;
    ToolButton9: TToolButton;
    ToolButton10: TToolButton;
    ToolButton11: TToolButton;
    ToolButton12: TToolButton;
    ToolButton13: TToolButton;
    ToolButton14: TToolButton;
    FUseParams: TCheckBox;
    FReturnsRows: TCheckBox;
    Panel2: TPanel;
    Panel3: TPanel;
    Panel4: TPanel;
    FSQLCatalog: TListBox;
    Button1: TButton;
    Panel5: TPanel;
    FSQLFields: TListBox;
    Button2: TButton;
    Label1: TLabel;
    FUseTableAlias: TCheckBox;
    Splitter1: TSplitter;
    Panel6: TPanel;
    FSQLTabs: TPageControl;
    FBuilderSheet: TTabSheet;
    FBuilderGrid: TStringGrid;
    FSQLSheet: TTabSheet;
    FSQL: TSynEdit;
    Splitter2: TSplitter;
    FResultTabs: TPageControl;
    FDataSheet: TTabSheet;
    FGrid: TStringGrid;
    FPlanSheet: TTabSheet;
    FSQLPlan: TMemo;
    FStatsSheet: TTabSheet;
    FSQLStats: TMemo;
    FErrorsSheet: TTabSheet;
    FSQLLog: TMemo;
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
    procedure AboutClick(Sender: TObject);
    procedure AddSQLField(Sender: TObject);
    procedure AddSQLTable(Sender: TObject);
    procedure BuilderGridChanged(Sender: TObject; ACol, ARow: Integer;
      const Value: string);
    procedure CloseSQLClick(Sender:TObject);
    procedure CommitClick(Sender: TObject);
    procedure ExecuteClick(Sender: TObject);
    procedure ExportClick(Sender: TObject);
    procedure FetchAllClick(Sender:TObject);
    procedure FindSQLText(Sender:TObject);
    procedure LoadSQL(Sender: TObject);
    procedure NextQuery(Sender:TObject);
    procedure PrepareSQL(Sender:TObject);
    procedure PreviousQuery(Sender:TObject);
    procedure PrintSQL(Sender:TObject);
    procedure RollbackClick(Sender: TObject);
    procedure SQLCatalogClick(Sender: TObject);
    procedure SQLChanged(Sender:TObject);
    procedure SQLWindowClosing(Sender:TObject; var ACloseAction:TCloseAction);
    procedure SaveSQL(Sender: TObject);
    procedure SwitchSQLWindow(Sender:TObject);
    procedure UpdateBuilderSQL(Sender: TObject);

  private
    FCloseQueued:Boolean;
    procedure NativeClose(var Msg:TLMessage); message LM_CLOSEQUERY;
    procedure FinishClose(Data:PtrInt);
  public
    procedure RequestHide;
    destructor Destroy;override;
end;
implementation
uses MainForm;
{$R *.lfm}
procedure TSQLForm.NativeClose(var Msg:TLMessage);
begin Msg.Result:=0;RequestHide;end;
procedure TSQLForm.RequestHide;
begin
 if FCloseQueued then Exit;FCloseQueued:=True;Application.QueueAsyncCall(@FinishClose,0);
end;
procedure TSQLForm.FinishClose(Data:PtrInt);
begin FCloseQueued:=False;if Visible then Hide;end;
destructor TSQLForm.Destroy;
begin Application.RemoveAsyncCalls(Self);inherited Destroy;end;
procedure TSQLForm.AboutClick(Sender: TObject);
begin
  if Owner is TConsoleForm then TConsoleForm(Owner).AboutClick(Sender);
end;
procedure TSQLForm.AddSQLField(Sender: TObject);
begin
  if Owner is TConsoleForm then TConsoleForm(Owner).AddSQLField(Sender);
end;
procedure TSQLForm.AddSQLTable(Sender: TObject);
begin
  if Owner is TConsoleForm then TConsoleForm(Owner).AddSQLTable(Sender);
end;
procedure TSQLForm.BuilderGridChanged(Sender: TObject; ACol, ARow: Integer;
      const Value: string);
begin
  if Owner is TConsoleForm then TConsoleForm(Owner).BuilderGridChanged(Sender,ACol,ARow,Value);
end;
procedure TSQLForm.CloseSQLClick(Sender:TObject);
begin
  if Owner is TConsoleForm then TConsoleForm(Owner).CloseSQLClick(Sender);
end;
procedure TSQLForm.CommitClick(Sender: TObject);
begin
  if Owner is TConsoleForm then TConsoleForm(Owner).CommitClick(Sender);
end;
procedure TSQLForm.ExecuteClick(Sender: TObject);
begin
  if Owner is TConsoleForm then TConsoleForm(Owner).ExecuteClick(Sender);
end;
procedure TSQLForm.ExportClick(Sender: TObject);
begin
  if Owner is TConsoleForm then TConsoleForm(Owner).ExportClick(Sender);
end;
procedure TSQLForm.FetchAllClick(Sender:TObject);
begin
  if Owner is TConsoleForm then TConsoleForm(Owner).FetchAllClick(Sender);
end;
procedure TSQLForm.FindSQLText(Sender:TObject);
begin
  if Owner is TConsoleForm then TConsoleForm(Owner).FindSQLText(Sender);
end;
procedure TSQLForm.LoadSQL(Sender: TObject);
begin
  if Owner is TConsoleForm then TConsoleForm(Owner).LoadSQL(Sender);
end;
procedure TSQLForm.NextQuery(Sender:TObject);
begin
  if Owner is TConsoleForm then TConsoleForm(Owner).NextQuery(Sender);
end;
procedure TSQLForm.PrepareSQL(Sender:TObject);
begin
  if Owner is TConsoleForm then TConsoleForm(Owner).PrepareSQL(Sender);
end;
procedure TSQLForm.PreviousQuery(Sender:TObject);
begin
  if Owner is TConsoleForm then TConsoleForm(Owner).PreviousQuery(Sender);
end;
procedure TSQLForm.PrintSQL(Sender:TObject);
begin
  if Owner is TConsoleForm then TConsoleForm(Owner).PrintSQL(Sender);
end;
procedure TSQLForm.RollbackClick(Sender: TObject);
begin
  if Owner is TConsoleForm then TConsoleForm(Owner).RollbackClick(Sender);
end;
procedure TSQLForm.SQLCatalogClick(Sender: TObject);
begin
  if Owner is TConsoleForm then TConsoleForm(Owner).SQLCatalogClick(Sender);
end;
procedure TSQLForm.SQLChanged(Sender:TObject);
begin
  if Owner is TConsoleForm then TConsoleForm(Owner).SQLChanged(Sender);
end;
procedure TSQLForm.SQLWindowClosing(Sender:TObject; var ACloseAction:TCloseAction);
begin
  if Owner is TConsoleForm then TConsoleForm(Owner).SQLWindowClosing(Sender,ACloseAction);
end;
procedure TSQLForm.SaveSQL(Sender: TObject);
begin
  if Owner is TConsoleForm then TConsoleForm(Owner).SaveSQL(Sender);
end;
procedure TSQLForm.SwitchSQLWindow(Sender:TObject);
begin
  if Owner is TConsoleForm then TConsoleForm(Owner).SwitchSQLWindow(Sender);
end;
procedure TSQLForm.UpdateBuilderSQL(Sender: TObject);
begin
  if Owner is TConsoleForm then TConsoleForm(Owner).UpdateBuilderSQL(Sender);
end;
end.
