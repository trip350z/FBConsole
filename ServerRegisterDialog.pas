unit ServerRegisterDialog;
{$mode objfpc}{$H+}{$codepage utf8}
interface
uses Classes, Forms, StdCtrls, Controls, ConnectionSettings;
type
  TServerRegisterDialog = class(TForm)
  published
    GroupBox1: TGroupBox;
    LocalChoice: TRadioButton;
    RemoteChoice: TRadioButton;
    GroupBox2: TGroupBox;
    Label1: TLabel;
    Label2: TLabel;
    HostEdit: TEdit;
    Protocol: TComboBox;
    Label3: TLabel;
    AliasEdit: TEdit;
    Label4: TLabel;
    DescriptionEdit: TEdit;
    Remember: TCheckBox;
    GroupBox3: TGroupBox;
    Label5: TLabel;
    UserEdit: TEdit;
    Label6: TLabel;
    PasswordEdit: TEdit;
    Button1: TButton;
    Button2: TButton;
    procedure Accept(Sender:TObject);
    procedure ModeChanged(Sender:TObject);
  private
    FUIReady:Boolean;
  public
    constructor Create(AOwner:TComponent);override;
    function Execute(var Settings:TConnectionSettings;out SaveAlias:Boolean;out Password:string):Boolean;
  end;
implementation

{$R *.lfm}
uses SysUtils, Dialogs, AppTheme;

constructor TServerRegisterDialog.Create(AOwner:TComponent);
begin
  inherited Create(AOwner);
  FUIReady:=True;
  ModeChanged(nil);
  ApplyModernTheme(Self);
end;

procedure TServerRegisterDialog.ModeChanged(Sender:TObject);
begin
  if not FUIReady then Exit;
  HostEdit.Enabled:=RemoteChoice.Checked;Protocol.Enabled:=RemoteChoice.Checked;
  AliasEdit.Enabled:=RemoteChoice.Checked;
end;

procedure TServerRegisterDialog.Accept(Sender:TObject);
var AliasName:string;
begin
  if not FUIReady then Exit;
  AliasName:=Trim(AliasEdit.Text);
  if RemoteChoice.Checked then begin
    if Trim(HostEdit.Text)='' then begin ShowMessage('サーバー名を入力してください。');HostEdit.SetFocus;Exit;end;
    if (AliasName='') or (Pos('[',AliasName)>0) or (Pos(']',AliasName)>0) or (Pos('=',AliasName)>0) then begin
      ShowMessage('エイリアス名を入力してください。角括弧と = は使用できません。');AliasEdit.SetFocus;Exit;
    end;
  end;
  if (Trim(UserEdit.Text)='')<>(PasswordEdit.Text='') then begin
    ShowMessage('接続する場合はユーザー名とパスワードの両方を入力してください。');Exit;
  end;
  ModalResult:=mrOK;
end;

function TServerRegisterDialog.Execute(var Settings:TConnectionSettings;out SaveAlias:Boolean;out Password:string):Boolean;
begin
  Password:='';SaveAlias:=False;Result:=ShowModal=mrOK;
  if Result then begin
    if LocalChoice.Checked then begin
      Settings.Mode:=cmLocalTCP;Settings.Host:='localhost';Settings.ServerAlias:='Local Server';
    end else begin
      Settings.Mode:=cmRemoteTCP;Settings.Host:=Trim(HostEdit.Text);Settings.ServerAlias:=Trim(AliasEdit.Text);
    end;
    Settings.Name:=Settings.ServerAlias;Settings.Description:=DescriptionEdit.Text;
    if Trim(UserEdit.Text)<>'' then Settings.UserName:=Trim(UserEdit.Text);
    Password:=PasswordEdit.Text;SaveAlias:=Remember.Checked;
  end;
  PasswordEdit.Clear;
end;
end.
