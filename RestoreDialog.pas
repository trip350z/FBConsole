unit RestoreDialog;
{$mode objfpc}{$H+}{$codepage utf8}
interface
uses Classes,Forms,Controls,StdCtrls,ExtCtrls,Grids,Graphics,Types,FirebirdServices;
type
TRestoreForm = class(TForm)
  published
    GroupBox1: TGroupBox;
    FOptions: TStringGrid;
    Label1: TLabel;
    GroupBox2: TGroupBox;
    GroupBox3: TGroupBox;
    Label2: TLabel;
    Label3: TLabel;
    FFileName: TEdit;
    Button1: TButton;
    FFiles: TStringGrid;
    FRemoveFile: TButton;
    Label4: TLabel;
    GroupBox4: TGroupBox;
    Label5: TLabel;
    Label6: TLabel;
    Label7: TLabel;
    FDatabase: TEdit;
    Panel1: TPanel;
    Button2: TButton;
    Button3: TButton;
    procedure Accept(Sender:TObject);
    procedure AddFile(Sender:TObject);
    procedure CycleOption(Sender:TObject);
    procedure DrawOptionCell(Sender:TObject;ACol,ARow:Integer;Rect:TRect;State:TGridDrawState);
    procedure LayoutFileList(Sender:TObject);
    procedure RemoveFile(Sender:TObject);
  private
    FUIReady:Boolean;

  public
    FOperation:TServiceOperation;

    procedure FillOptions;
    procedure ReadOptions(var AOptions:TServiceOptions);
  public
    constructor CreateDialog(AOwner:TComponent; Operation:TServiceOperation;
      const ServerName,DatabasePath:string; BackupFiles:TStrings);
  end;
implementation

{$R *.lfm}
uses SysUtils, StrUtils, Dialogs, AppTheme;
constructor TRestoreForm.CreateDialog(AOwner:TComponent;Operation:TServiceOperation;const ServerName,DatabasePath:string;BackupFiles:TStrings);
var I:Integer;
begin
  inherited Create(AOwner);FOperation:=soRestore;FDatabase.Text:=DatabasePath;
  FFiles.Cells[0,0]:='ファイル名';FFiles.Cells[1,0]:=IfThen(FOperation=soBackup,'サイズ (Bytes)','ページ');
  if(BackupFiles<>nil)and(BackupFiles.Count>0)then begin
    FFiles.RowCount:=BackupFiles.Count+1;
    for I:=0 to BackupFiles.Count-1 do FFiles.Cells[0,I+1]:=BackupFiles[I];
  end else FFiles.Cells[0,1]:=DatabasePath+'.fbk';
  Label3.Caption:=ServerName;Label6.Caption:=ServerName;
  if Operation=soBackup then begin
    FOptions.RowCount:=7;
    FOptions.Cells[0,0]:='フォーマット';FOptions.Cells[1,0]:='移行可能形式';
    FOptions.Cells[0,1]:='メタデータのみ';FOptions.Cells[1,1]:='不可';
    FOptions.Cells[0,2]:='ガベージコレクション';FOptions.Cells[1,2]:='プロセス';
    FOptions.Cells[0,3]:='Limboトランザクション';FOptions.Cells[1,3]:='プロセス';
    FOptions.Cells[0,4]:='チェックサム';FOptions.Cells[1,4]:='プロセス';
    FOptions.Cells[0,5]:='外部テーブル変換';FOptions.Cells[1,5]:='不可';
    FOptions.Cells[0,6]:='出力先';FOptions.Cells[1,6]:='画面へ';
  end else begin
    FOptions.RowCount:=8;
    FOptions.Cells[0,0]:='ページサイズ (Bytes)';FOptions.Cells[1,0]:='4096';
    FOptions.Cells[0,1]:='上書き';FOptions.Cells[1,1]:='不可';
    FOptions.Cells[0,2]:='テーブル毎のコミット';FOptions.Cells[1,2]:='不可';
    FOptions.Cells[0,3]:='シャドウファイル作成';FOptions.Cells[1,3]:='可';
    FOptions.Cells[0,4]:='インデックス停止';FOptions.Cells[1,4]:='不可';
    FOptions.Cells[0,5]:='制約に適合しないデータ';FOptions.Cells[1,5]:='リストア';
    FOptions.Cells[0,6]:='ページに100%書き込む';FOptions.Cells[1,6]:='不可';
    FOptions.Cells[0,7]:='出力先';FOptions.Cells[1,7]:='画面へ';
  end;
  FOptions.ColWidths[0]:=165;FOptions.ColWidths[1]:=100;
  FUIReady:=True;LayoutFileList(FFiles.Parent);ApplyModernTheme(Self);
end;
procedure TRestoreForm.FillOptions;
begin
  FOptions.Cells[0,0]:='';FOptions.Cells[1,0]:='';
end;

procedure TRestoreForm.AddFile(Sender:TObject);
var R:Integer;
begin
  if not FUIReady then Exit;
  if Trim(FFileName.Text)='' then Exit;
  if FFiles.RowCount<2 then FFiles.RowCount:=2;
  if FFiles.Cells[0,1]<>'' then begin R:=FFiles.RowCount;FFiles.RowCount:=R+1;end else R:=1;
  FFiles.Cells[0,R]:=Trim(FFileName.Text);FFiles.Cells[1,R]:='';FFileName.Clear;
end;

procedure TRestoreForm.LayoutFileList(Sender:TObject);
var P:TWinControl;TopY,GridH:Integer;
begin
  if not FUIReady then Exit;
  if not Assigned(FFiles) or not Assigned(FRemoveFile) then Exit;
  P:=FFiles.Parent;TopY:=FFiles.Top;GridH:=P.ClientHeight-TopY-FRemoveFile.Height-18;
  if GridH<55 then GridH:=55;
  FFiles.SetBounds(10,TopY,P.ClientWidth-24,GridH);
  FRemoveFile.SetBounds(10,P.ClientHeight-FRemoveFile.Height-7,120,FRemoveFile.Height);
  if FFiles.ColCount>1 then begin
    FFiles.ColWidths[1]:=90;
    FFiles.ColWidths[0]:=FFiles.ClientWidth-FFiles.ColWidths[1]-8;
  end;
end;

procedure TRestoreForm.RemoveFile(Sender:TObject);
var R,I:Integer;
begin
  if not FUIReady then Exit;
  R:=FFiles.Row;if R<1 then Exit;
  for I:=R to FFiles.RowCount-2 do FFiles.Rows[I].Assign(FFiles.Rows[I+1]);
  if FFiles.RowCount>2 then FFiles.RowCount:=FFiles.RowCount-1
  else begin FFiles.Cells[0,1]:='';FFiles.Cells[1,1]:='';end;
end;

procedure TRestoreForm.CycleOption(Sender:TObject);
var R:Integer;S:string;
begin
  if not FUIReady then Exit;
  R:=FOptions.Row;if (R<0) then Exit;
  S:=FOptions.Cells[1,R];
  if FOperation=soBackup then case R of
    0:if S='移行可能形式' then S:='非移行可能形式' else S:='移行可能形式';
    1,5:if S='不可' then S:='可' else S:='不可';
    2,3,4:if S='プロセス' then S:='無視' else S:='プロセス';
    6:if S='画面へ' then S:='無効' else S:='画面へ';
  end else case R of
    0:if S='4096' then S:='8192' else if S='8192' then S:='1024' else if S='1024' then S:='2048' else S:='4096';
    1,2,4,6:if S='不可' then S:='可' else S:='不可';
    3:if S='可' then S:='不可' else S:='可';
    5:if S='リストア' then S:='無視' else S:='リストア';
    7:if S='画面へ' then S:='無効' else S:='画面へ';
  end;
  FOptions.Cells[1,R]:=S;
end;

procedure TRestoreForm.DrawOptionCell(Sender:TObject;ACol,ARow:Integer;Rect:TRect;State:TGridDrawState);
begin
  if not FUIReady then Exit;
  if gdSelected in State then begin FOptions.Canvas.Brush.Color:=clHighlight;FOptions.Canvas.Font.Color:=clHighlightText;end
  else begin FOptions.Canvas.Brush.Color:=$00C8C8C8;if ACol=1 then FOptions.Canvas.Font.Color:=clBlue else FOptions.Canvas.Font.Color:=clWindowText;end;
  FOptions.Canvas.FillRect(Rect);
  FOptions.Canvas.TextRect(Rect,Rect.Left+5,Rect.Top+4,FOptions.Cells[ACol,ARow]);
end;

procedure TRestoreForm.ReadOptions(var AOptions:TServiceOptions);
begin
  AOptions:=Default(TServiceOptions);AOptions.Verbose:=True;
  if FOperation=soBackup then begin
    AOptions.BackupNonTransportable:=FOptions.Cells[1,0]='非移行可能形式';
    AOptions.BackupMetadataOnly:=FOptions.Cells[1,1]='可';
    AOptions.BackupNoGarbageCollection:=FOptions.Cells[1,2]='無視';
    AOptions.BackupIgnoreLimbo:=FOptions.Cells[1,3]='無視';
    AOptions.BackupIgnoreChecksums:=FOptions.Cells[1,4]='無視';
    AOptions.BackupConvertExternalTables:=FOptions.Cells[1,5]='可';
    AOptions.Verbose:=FOptions.Cells[1,6]='画面へ';
  end else begin
    AOptions.RestorePageSize:=StrToIntDef(FOptions.Cells[1,0],4096);
    AOptions.RestoreReplace:=FOptions.Cells[1,1]='可';
    AOptions.RestoreCommitEachTable:=FOptions.Cells[1,2]='可';
    AOptions.RestoreNoShadow:=FOptions.Cells[1,3]='不可';
    AOptions.RestoreDeactivateIndices:=FOptions.Cells[1,4]='可';
    AOptions.RestoreNoValidity:=FOptions.Cells[1,5]='無視';
    AOptions.RestoreUseAllSpace:=FOptions.Cells[1,6]='可';
    AOptions.Verbose:=FOptions.Cells[1,7]='画面へ';
  end;
end;

procedure TRestoreForm.Accept(Sender:TObject);
var I:Integer;S:string;
begin
  if not FUIReady then Exit;
  if Trim(FDatabase.Text)='' then begin ModalResult:=mrNone;MessageDlg('DBパスを入力してください。',mtWarning,[mbOK],0);Exit;end;
  S:='';for I:=1 to FFiles.RowCount-1 do begin S:=Trim(FFiles.Cells[0,I]);if S<>'' then Break;end;
  if S='' then begin ModalResult:=mrNone;MessageDlg('ファイルパスを1つ以上追加してください。',mtWarning,[mbOK],0);Exit;end;
  ModalResult:=mrOK;
end;


end.
