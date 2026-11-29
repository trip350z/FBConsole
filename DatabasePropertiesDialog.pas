unit DatabasePropertiesDialog;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses Classes, Forms, Controls, StdCtrls, ComCtrls, ExtCtrls, Grids, ConnectionSettings, IBConnection;

type TDatabasePropertiesForm=class(TForm)
  published
    Label1: TLabel;
    Pages: TPageControl;
    AliasTab: TTabSheet;
    Label2: TLabel;
    Edit1: TEdit;
    Label3: TLabel;
    Edit2: TEdit;
    GeneralTab: TTabSheet;
    Label4: TLabel;
    Label5: TLabel;
    Files: TListView;
    Label6: TLabel;
    Label7: TLabel;
    Label8: TLabel;
    Options: TStringGrid;
    DetailsTab: TTabSheet;
    Info: TMemo;
    Buttons: TPanel;
    Button1: TButton;
    Button2: TButton;
    Button3: TButton;
  end;

procedure ShowDatabasePropertiesDialog(AOwner:TComponent;Connection:TIBConnection;
  const Settings:TConnectionSettings);

implementation
{$R *.lfm}

uses SysUtils, DB, SQLDB, Dialogs, AppTheme, FBCompatibility;

procedure ShowDatabasePropertiesDialog(AOwner:TComponent;Connection:TIBConnection;
  const Settings:TConnectionSettings);
var D:TDatabasePropertiesForm;Pages:TPageControl;AliasTab,GeneralTab,DetailsTab:TTabSheet;
    L:TLabel;E:TEdit;Files:TListView;Options:TStringGrid;Info:TMemo;
    Buttons:TPanel;B:TButton;Q:TSQLQuery;T:TSQLTransaction;
    DBPath,OwnerName,ServerName,EngineVersion:string;
    Cap:TFirebirdCapabilities;
    PageSize,Dialect,ReadOnly,ForcedWrites,SweepInterval,PageBuffers,ODS,ODSM,
      PageCount,MaxMemory,UsedMemory,StartPage,FilePages:Int64;

  function ReadStringField(const FieldName:string):string;
  begin
    if Q.FieldByName(FieldName).IsNull then Result:=''
    else Result:=Trim(Q.FieldByName(FieldName).AsString);
  end;
  function ReadIntField(const FieldName:string):Int64;
  begin
    if Q.FieldByName(FieldName).IsNull then Result:=0
    else Result:=Q.FieldByName(FieldName).AsLargeInt;
  end;
  procedure AddOption(Row:Integer;const Name,Value:string);
  begin Options.Cells[0,Row]:=Name;Options.Cells[1,Row]:=Value;end;
  function BoolText(Value:Int64;const OnText,OffText:string):string;
  begin if Value<>0 then Result:=OnText else Result:=OffText;end;
  function FormatNumber(Value:Int64):string;
  begin Result:=FormatFloat('#,##0',Value);end;
  procedure AddFile(const Name:string;AStart,Pages:Int64);
  var Item:TListItem;
  begin
    Item:=Files.Items.Add;Item.Caption:=Name;
    Item.SubItems.Add(IntToStr(AStart));
    Item.SubItems.Add(FormatNumber(Pages));
  end;

begin
  if (Connection=nil) or not Connection.Connected then
    raise Exception.Create('データベースへ接続してください。');
  Q:=TSQLQuery.Create(nil);T:=TSQLTransaction.Create(nil);
  try
    T.Database:=Connection;Q.Database:=Connection;Q.Transaction:=T;Q.ReadOnly:=True;
    Cap:=FirebirdCapabilities(Connection);
    Q.SQL.Text:='SELECT MON$DATABASE_NAME, '+Cap.FieldSQL('MON$DATABASE','','MON$OWNER','MON$OWNER','CAST(NULL AS VARCHAR(63))')+', MON$PAGE_SIZE, MON$SQL_DIALECT, '+
      'MON$READ_ONLY, MON$FORCED_WRITES, MON$SWEEP_INTERVAL, MON$PAGE_BUFFERS, '+
      'MON$PAGES, MON$ODS_MAJOR, MON$ODS_MINOR, MON$STAT_ID FROM MON$DATABASE';
    Q.Open;
    DBPath:=ReadStringField('MON$DATABASE_NAME');
    OwnerName:=ReadStringField('MON$OWNER');
    PageSize:=ReadIntField('MON$PAGE_SIZE');
    Dialect:=ReadIntField('MON$SQL_DIALECT');
    ReadOnly:=ReadIntField('MON$READ_ONLY');
    ForcedWrites:=ReadIntField('MON$FORCED_WRITES');
    SweepInterval:=ReadIntField('MON$SWEEP_INTERVAL');
    PageBuffers:=ReadIntField('MON$PAGE_BUFFERS');
    PageCount:=ReadIntField('MON$PAGES');
    ODS:=ReadIntField('MON$ODS_MAJOR');
    ODSM:=ReadIntField('MON$ODS_MINOR');
    Q.Close;
    MaxMemory:=0;UsedMemory:=0;
    if Cap.HasRelation('MON$MEMORY_USAGE') then begin
    Q.SQL.Text:='SELECT COALESCE(M.MON$MAX_MEMORY_USED,0) AS MAX_USED, '+
      'COALESCE(M.MON$MEMORY_USED,0) AS USED FROM MON$DATABASE D '+
      'LEFT JOIN MON$MEMORY_USAGE M ON M.MON$STAT_ID=D.MON$STAT_ID AND M.MON$STAT_GROUP=0';
    Q.Open;
    MaxMemory:=ReadIntField('MAX_USED');UsedMemory:=ReadIntField('USED');Q.Close;
    end;

    ServerName:=Trim(Settings.ServerAlias);
    if ServerName='' then ServerName:=ServerLabel(Settings);
    try EngineVersion:=Trim(Connection.GetConnectionInfo(citServerVersionString));
    except EngineVersion:='';end;
    if EngineVersion='' then EngineVersion:='取得できません';

    if T.Active then T.Rollback;
    D:=TDatabasePropertiesForm.Create(AOwner);
    try
      Pages:=D.Pages;Files:=D.Files;Options:=D.Options;Info:=D.Info;
      D.Label1.Caption:='サーバー:  '+ServerName;
      D.Edit1.Text:=Settings.Name;D.Edit2.Text:=DBPath;
      D.Label5.Caption:='所有者:  '+OwnerName;
      Files.Columns.Add.Caption:='データベースファイル';Files.Columns[0].Width:=230;
      Files.Columns.Add.Caption:='開始ページ';Files.Columns[1].Width:=72;
      Files.Columns.Add.Caption:='ページ数';Files.Columns[2].Width:=68;
      if DBPath='' then DBPath:=Settings.Database;
      AddFile(DBPath,0,PageCount);
      Q.SQL.Text:='SELECT RDB$FILE_NAME, RDB$FILE_START, RDB$FILE_LENGTH FROM RDB$FILES '+
        'WHERE COALESCE(RDB$SHADOW_NUMBER,0)=0 ORDER BY RDB$FILE_SEQUENCE';
      Q.Open;
      while not Q.EOF do begin
        StartPage:=ReadIntField('RDB$FILE_START');
        FilePages:=ReadIntField('RDB$FILE_LENGTH');
        AddFile(ReadStringField('RDB$FILE_NAME'),StartPage,FilePages);
        Q.Next;
      end;
      Q.Close;
      D.Label6.Caption:='割り当て済みページ:  '+FormatNumber(PageCount);
      D.Label7.Caption:='ページサイズ:  '+FormatNumber(PageSize);
      Options.ColWidths[0]:=220;Options.ColWidths[1]:=140;
      AddOption(0,'強制書き込み',BoolText(ForcedWrites,'有効','無効'));
      AddOption(1,'スイープ間隔',FormatNumber(SweepInterval));
      AddOption(2,'データベースダイアレクト',IntToStr(Dialect));
      AddOption(3,'読み取り専用',BoolText(ReadOnly,'はい','いいえ'));
      AddOption(4,'ページバッファ',FormatNumber(PageBuffers));

      Info.Lines.Add('DB実装バージョン:  '+EngineVersion);
      Info.Lines.Add('DBバージョン:  '+Connection.GetConnectionInfo(citServerVersion));
      Info.Lines.Add('SQLダイアレクト:  '+IntToStr(Dialect));
      Info.Lines.Add('ODSバージョン:  '+IntToStr(ODS)+'.'+IntToStr(ODSM));
      Info.Lines.Add('');
      Info.Lines.Add('最大メモリ使用量:  '+FormatNumber(MaxMemory)+' bytes');
      Info.Lines.Add('メモリ使用量:  '+FormatNumber(UsedMemory)+' bytes');

      ApplyModernTheme(D);
      // Automated smoke tests still construct and populate every property tab.
      if not ((ParamCount=4) and (ParamStr(1)='--smoke-test')) then D.ShowModal;
    finally D.Free;end;
  finally
    Q.Free;
    if T.Active then T.Rollback;
    T.Free;
  end;
end;

end.
