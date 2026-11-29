unit MetadataWindow;

{$mode objfpc}{$H+}{$codepage utf8}

interface

uses Classes, SysUtils, Forms, Controls, StdCtrls, ExtCtrls, Dialogs, Clipbrd;

procedure ShowMetadataWindow(AOwner: TComponent; const ATitle: string;
  AText: TStrings);

type
  TMetadataForm = class(TForm)
  published
    Panel1: TPanel;
    Button1: TButton;
    Button2: TButton;
    Button3: TButton;
    FMemo: TMemo;
    procedure CloseClick(Sender: TObject);
    procedure CopyClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure SaveClick(Sender: TObject);
  private
    FUIReady:Boolean;
  public
    constructor CreateViewer(AOwner: TComponent; const ATitle: string;
      AText: TStrings);
  end;

implementation

{$R *.lfm}

uses AppTheme;



constructor TMetadataForm.CreateViewer(AOwner:TComponent;const ATitle:string;AText:TStrings);
begin
  inherited Create(AOwner);
  Caption:=ATitle;FMemo.Lines.Assign(AText);
  FUIReady:=True;
  ApplyModernTheme(Self);
end;

procedure TMetadataForm.SaveClick(Sender: TObject);
var D: TSaveDialog;
begin
  if not FUIReady then Exit;
  D := TSaveDialog.Create(Self);
  try
    D.Title := 'メタデータを保存';
    D.Filter := 'SQLスクリプト (*.sql)|*.sql|テキスト (*.txt)|*.txt';
    D.DefaultExt := 'sql';
    D.Options := D.Options + [ofOverwritePrompt];
    if D.Execute then FMemo.Lines.SaveToFile(D.FileName);
  finally
    D.Free;
  end;
end;

procedure TMetadataForm.CopyClick(Sender: TObject);
begin
  if not FUIReady then Exit;
  Clipboard.AsText := FMemo.Text;
end;

procedure TMetadataForm.CloseClick(Sender: TObject);
begin
  if not FUIReady then Exit;
  Close;
end;

procedure TMetadataForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  if not FUIReady then Exit;
  CloseAction := caFree;
end;

procedure ShowMetadataWindow(AOwner: TComponent; const ATitle: string;
  AText: TStrings);
begin
  with TMetadataForm.CreateViewer(AOwner, ATitle, AText) do begin
    Show;
    BringToFront;
  end;
end;

end.
