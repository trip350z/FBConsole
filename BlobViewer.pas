unit BlobViewer;

{$mode objfpc}{$H+}{$codepage utf8}

interface

uses Controls, StdCtrls, Classes, DB, Forms;

procedure OpenBlobViewer(AOwner: TComponent; AField: TField);

type
  TBlobViewerForm = class(TForm)
  published
    Label1: TLabel;
    FMemo: TMemo;
    Button1: TButton;
    procedure SaveClick(Sender: TObject);
  private
    FUIReady:Boolean;
    FField: TField;

  public
    constructor CreateViewer(AOwner: TComponent; AField: TField);
  end;

implementation

{$R *.lfm}

uses SysUtils, Dialogs, AppTheme;



constructor TBlobViewerForm.CreateViewer(AOwner:TComponent;AField:TField);
begin
  inherited Create(AOwner);
  FField:=AField;Caption:='BLOBビューア - '+AField.FieldName;
  Label1.Caption:=Format('列: %s    サイズ: %d バイト',[AField.FieldName,AField.DataSize]);
  try FMemo.Lines.Text:=AField.AsString
  except on E:Exception do FMemo.Lines.Text:='テキストとして表示できません: '+E.Message;end;
  FUIReady:=True;
end;

procedure TBlobViewerForm.SaveClick(Sender:TObject);
var D:TSaveDialog; S:TMemoryStream;
begin
  if not FUIReady then Exit;
  D:=TSaveDialog.Create(Self);S:=TMemoryStream.Create;
  try
    D.Title:='BLOBをファイルへ保存';
    D.FileName:=FField.FieldName+'.bin';
    if not D.Execute then Exit;
    TBlobField(FField).SaveToStream(S);
    S.SaveToFile(D.FileName);
  finally S.Free;D.Free;end;
end;

procedure OpenBlobViewer(AOwner:TComponent;AField:TField);
var D:TBlobViewerForm;
begin
  if not Assigned(AField) or AField.IsNull then Exit;
  if not (AField is TBlobField) then Exit;
  D:=TBlobViewerForm.CreateViewer(AOwner,AField);
  try ApplyModernTheme(D);D.ShowModal;finally D.Free;end;
end;

end.
