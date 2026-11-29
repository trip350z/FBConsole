unit DatabaseCreateDialog;

{$mode objfpc}{$H+}{$codepage utf8}

interface

uses Forms, Controls, StdCtrls, Grids, Classes;

function ExecuteDatabaseCreateDialog(AOwner:TComponent;const ServerName,InitialPath,InitialAlias:string;
  Files,PageLengths:TStrings;var PageSize:Integer;var CharacterSet:string;
  var Dialect:Integer;var RegisterDatabase:Boolean;var AliasName:string):Boolean;

type
  TDatabaseCreateForm = class(TForm)
  published
    Label1: TLabel;
    Label2: TLabel;
    FFiles: TStringGrid;
    Label3: TLabel;
    FOptions: TStringGrid;
    FRegister: TCheckBox;
    Label4: TLabel;
    FAlias: TEdit;
    Button1: TButton;
    Button2: TButton;
    procedure Accept(Sender:TObject);
    procedure RegisterChanged(Sender:TObject);
  private
    FUIReady:Boolean;
  public
    constructor CreateDialog(AOwner:TComponent;const ServerName,InitialPath,InitialAlias:string);
  end;

implementation

{$R *.lfm}

uses SysUtils, Dialogs, AppTheme;



constructor TDatabaseCreateForm.CreateDialog(AOwner:TComponent;const ServerName,InitialPath,InitialAlias:string);
begin
  inherited Create(AOwner);
  Label1.Caption:='サーバー:  '+ServerName;
  FFiles.Cells[0,0]:='ファイル名';FFiles.Cells[1,0]:='サイズ (ページ)';
  FFiles.ColWidths[0]:=330;FFiles.ColWidths[1]:=145;FFiles.Cells[0,1]:=InitialPath;
  FOptions.ColWidths[0]:=300;FOptions.ColWidths[1]:=180;
  FOptions.Cells[0,0]:='ページサイズ';FOptions.Cells[1,0]:='4096';
  FOptions.Cells[0,1]:='デフォルト文字コード';FOptions.Cells[1,1]:='UTF8';
  FOptions.Cells[0,2]:='SQL ダイアレクト';FOptions.Cells[1,2]:='3';
  FAlias.Text:=InitialAlias;
  FUIReady:=True;
  ApplyModernTheme(Self);
end;

procedure TDatabaseCreateForm.RegisterChanged(Sender:TObject);
begin
  if not FUIReady then Exit; FAlias.Enabled:=FRegister.Checked;end;

procedure TDatabaseCreateForm.Accept(Sender:TObject);
var I,N,P:Integer;S,CS:string;Seen:TStringList;
begin
  if not FUIReady then Exit;
  try
    FFiles.EditorMode:=False;FOptions.EditorMode:=False;
    Seen:=TStringList.Create;
    try
      Seen.CaseSensitive:=False;N:=0;
      for I:=1 to FFiles.RowCount-1 do begin
        S:=Trim(FFiles.Cells[0,I]);
        if S='' then begin if Trim(FFiles.Cells[1,I])<>'' then raise Exception.Create('ファイルサイズを指定した行にはファイル名も入力してください。');Continue;end;
        if (Pos(#13,S)>0) or (Pos(#10,S)>0) or (Pos(#0,S)>0) then raise Exception.Create('ファイル名に改行や制御文字は使用できません。');
        if Seen.IndexOf(S)>=0 then raise Exception.Create('ファイル名が重複しています: '+S);
        Seen.Add(S);Inc(N);
        if Trim(FFiles.Cells[1,I])<>'' then begin
          if not TryStrToInt(Trim(FFiles.Cells[1,I]),P) or (P<1) then raise Exception.Create('ファイルサイズは1以上のページ数で指定してください。');
        end;
      end;
      if N=0 then raise Exception.Create('データベースのファイル名を入力してください。');
    finally Seen.Free;end;
    if not TryStrToInt(Trim(FOptions.Cells[1,0]),P) or
       not ((P=1024) or (P=2048) or (P=4096) or (P=8192) or (P=16384)) then
      raise Exception.Create('ページサイズは1024、2048、4096、8192、16384のいずれかを指定してください。');
    CS:=UpperCase(Trim(FOptions.Cells[1,1]));
    if Pos('|'+CS+'|','|UTF8|NONE|ASCII|WIN1252|SJIS_0208|ISO8859_1|')=0 then
      raise Exception.Create('文字コードはUTF8、NONE、ASCII、WIN1252、SJIS_0208、ISO8859_1から選択してください。');
    if not TryStrToInt(Trim(FOptions.Cells[1,2]),N) or not (N in [1,3]) then
      raise Exception.Create('SQLダイアレクトは1または3を指定してください。');
    if FRegister.Checked then begin
      CS:=Trim(FAlias.Text);
      if CS='' then raise Exception.Create('登録するエイリアス名を入力してください。');
      if (Pos('[',CS)>0) or (Pos(']',CS)>0) or (Pos('=',CS)>0) or
         (Pos(#13,CS)>0) or (Pos(#10,CS)>0) or (Pos(#0,CS)>0) then
        raise Exception.Create('エイリアス名に [, ], = や制御文字は使用できません。');
    end;
    ModalResult:=mrOK;
  except on E:Exception do begin ModalResult:=mrNone;MessageDlg('データベースの作成',E.Message,mtWarning,[mbOK],0);end;end;
end;

function ExecuteDatabaseCreateDialog(AOwner:TComponent;const ServerName,InitialPath,InitialAlias:string;
  Files,PageLengths:TStrings;var PageSize:Integer;var CharacterSet:string;
  var Dialect:Integer;var RegisterDatabase:Boolean;var AliasName:string):Boolean;
var D:TDatabaseCreateForm;I:Integer;S:string;
begin
  D:=TDatabaseCreateForm.CreateDialog(AOwner,ServerName,InitialPath,InitialAlias);
  try
    Result:=D.ShowModal=mrOK;if not Result then Exit;
    Files.Clear;PageLengths.Clear;
    for I:=1 to D.FFiles.RowCount-1 do begin
      S:=Trim(D.FFiles.Cells[0,I]);
      if S<>'' then begin Files.Add(S);PageLengths.Add(Trim(D.FFiles.Cells[1,I]));end;
    end;
    PageSize:=StrToInt(D.FOptions.Cells[1,0]);CharacterSet:=UpperCase(Trim(D.FOptions.Cells[1,1]));
    Dialect:=StrToInt(D.FOptions.Cells[1,2]);RegisterDatabase:=D.FRegister.Checked;AliasName:=Trim(D.FAlias.Text);
  finally D.Free;end;
end;

end.
