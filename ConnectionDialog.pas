unit ConnectionDialog;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses Classes, SysUtils, Forms, Controls, StdCtrls, Dialogs, ConnectionSettings;

type
  TConnectionDialog = class(TForm)
  published
    Label1: TLabel;
    FName: TEdit;
    Label2: TLabel;
    FMode: TComboBox;
    Label3: TLabel;
    FHost: TEdit;
    Label4: TLabel;
    FPort: TEdit;
    Label5: TLabel;
    FDatabase: TEdit;
    Label6: TLabel;
    Label7: TLabel;
    FUser: TEdit;
    Label8: TLabel;
    FPassword: TEdit;
    Label9: TLabel;
    FRole: TEdit;
    Label10: TLabel;
    FLibrary: TEdit;
    Button1: TButton;
    Label11: TLabel;
    FPreview: TEdit;
    FSave: TCheckBox;
    FSubmit: TButton;
    Button2: TButton;
    procedure Accept(Sender: TObject);
    procedure BrowseClient(Sender: TObject);
    procedure Changed(Sender: TObject);
  private
    FUIReady:Boolean;
    FServerAliasValue,FDescriptionValue:string;

    function Settings: TConnectionSettings;
  public
    constructor Create(AOwner: TComponent); override;
    procedure RegistrationMode;
    function Execute(var S: TConnectionSettings; out Password: string;
      out SaveProfile: Boolean): Boolean;
  end;

implementation

{$R *.lfm}

uses AppTheme;


constructor TConnectionDialog.Create(AOwner:TComponent);
begin
  inherited Create(AOwner);
  FUIReady:=True;
  ApplyModernTheme(Self);
end;

procedure TConnectionDialog.RegistrationMode;
begin
  Caption:='データベースの登録';FSubmit.Caption:='登録';FPassword.Enabled:=False;
  FSave.Checked:=True;FSave.Enabled:=False;
end;

function TConnectionDialog.Settings: TConnectionSettings;
begin
  Result.Name := Trim(FName.Text);
  Result.Mode := TConnectionMode(FMode.ItemIndex);
  Result.Host := Trim(FHost.Text);
  Result.Port := StrToIntDef(FPort.Text, 0);
  Result.Database := Trim(FDatabase.Text);
  Result.UserName := FUser.Text;
  Result.Role := FRole.Text;
  Result.ClientLibrary := FLibrary.Text;
end;

procedure TConnectionDialog.Changed(Sender: TObject);
begin
  if not FUIReady then Exit;
  FHost.Enabled := FMode.ItemIndex = Ord(cmRemoteTCP);
  FPort.Enabled := FMode.ItemIndex <> Ord(cmConnectionString);
  try
    FPreview.Text := ConnectionString(Settings);
  except
    on E: Exception do FPreview.Text := E.Message;
  end;
end;

procedure TConnectionDialog.Accept(Sender: TObject);
var S: TConnectionSettings;
begin
  if not FUIReady then Exit;
  try
    S := Settings;
    ConnectionString(S);
    if (S.Name = '') or (Pos('[', S.Name) > 0) or (Pos(']', S.Name) > 0) then
      raise Exception.Create('登録名を入力してください。角括弧は使用できません。');
    if not FileExists(S.ClientLibrary) then
      raise Exception.Create('Firebirdのクライアントライブラリを指定してください。');
    ModalResult := mrOK;
  except
    on E: Exception do MessageDlg('接続設定', E.Message, mtError, [mbOK], 0);
  end;
end;

procedure TConnectionDialog.BrowseClient(Sender: TObject);
var D: TOpenDialog;
begin
  if not FUIReady then Exit;
  D := TOpenDialog.Create(Self);
  try
    D.Filter := 'Firebird client|fbclient.dll;libfbclient.so*;libfbclient.dylib|All files|*';
    if D.Execute then FLibrary.Text := D.FileName;
  finally
    D.Free;
  end;
end;

function TConnectionDialog.Execute(var S: TConnectionSettings; out Password: string;
  out SaveProfile: Boolean): Boolean;
begin
  FName.Text := S.Name;
  FServerAliasValue:=S.ServerAlias;FDescriptionValue:=S.Description;
  FMode.ItemIndex := Ord(S.Mode);
  FHost.Text := S.Host;
  FPort.Text := IntToStr(S.Port);
  FDatabase.Text := S.Database;
  FUser.Text := S.UserName;
  FPassword.Clear;
  FRole.Text := S.Role;
  FLibrary.Text := S.ClientLibrary;
  Changed(nil);
  Result := ShowModal = mrOK;
  Password := '';
  SaveProfile := False;
  if Result then
  begin
    S := Settings;
    S.ServerAlias:=FServerAliasValue;S.Description:=FDescriptionValue;
    Password := FPassword.Text;
    SaveProfile := FSave.Checked;
  end;
  FPassword.Clear;
end;

end.
