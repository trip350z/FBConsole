unit UserInfoDialog;

{$mode objfpc}{$H+}{$codepage utf8}

interface

uses Classes, SysUtils, Forms, Controls, StdCtrls, ExtCtrls;

type
  TUserInfo = record
    UserName, Password, PasswordConfirm, FirstName, MiddleName, LastName: string;
  end;

function EditUserInfo(AOwner: TComponent; const Editing: Boolean;
  var Info: TUserInfo; out DeleteRequested: Boolean): Boolean;

type
  TUserInfoForm = class(TForm)
  published
    GroupBox1: TGroupBox;
    Label1: TLabel;
    UserName: TEdit;
    Label2: TLabel;
    Password: TEdit;
    Label3: TLabel;
    Confirm: TEdit;
    GroupBox2: TGroupBox;
    Label4: TLabel;
    FirstName: TEdit;
    Label5: TLabel;
    MiddleName: TEdit;
    Label6: TLabel;
    LastName: TEdit;
    Button1: TButton;
    Button2: TButton;
    Button3: TButton;
    Button4: TButton;
    procedure Accept(Sender: TObject);
    procedure ClearFields(Sender: TObject);
    procedure DeleteCurrent(Sender: TObject);
  private
    FUIReady:Boolean;

  public

    Editing: Boolean;

  end;

implementation

{$R *.lfm}

uses Dialogs, AppTheme;



procedure TUserInfoForm.ClearFields(Sender: TObject);
begin
  if not FUIReady then Exit;
  UserName.Clear; Password.Clear; Confirm.Clear;
  FirstName.Clear; MiddleName.Clear; LastName.Clear;
  UserName.SetFocus;
end;

procedure TUserInfoForm.DeleteCurrent(Sender:TObject);
begin
  if not FUIReady then Exit;
  if MessageDlg('ユーザーの削除',UserName.Text+' を削除しますか？',
    mtConfirmation,[mbYes,mbNo],0)=mrYes then ModalResult:=mrYes;
end;

procedure TUserInfoForm.Accept(Sender: TObject);
begin
  if not FUIReady then Exit;
  if Trim(UserName.Text)='' then begin
    MessageDlg('ユーザー情報','ユーザー名を入力してください。',mtWarning,[mbOK],0);
    UserName.SetFocus; Exit;
  end;
  if not Editing and (Password.Text='') then begin
    MessageDlg('ユーザー情報','パスワードを入力してください。',mtWarning,[mbOK],0);
    Password.SetFocus; Exit;
  end;
  if Password.Text<>Confirm.Text then begin
    MessageDlg('ユーザー情報','パスワードと確認入力が一致しません。',mtWarning,[mbOK],0);
    Confirm.SetFocus; Exit;
  end;
  ModalResult:=mrOK;
end;

function EditUserInfo(AOwner:TComponent;const Editing:Boolean;var Info:TUserInfo;out DeleteRequested:Boolean):Boolean;
var D:TUserInfoForm;
begin
  D:=TUserInfoForm.Create(AOwner);
  try
    D.Editing:=Editing;D.UserName.Text:=Info.UserName;D.FirstName.Text:=Info.FirstName;
    D.MiddleName.Text:=Info.MiddleName;D.LastName.Text:=Info.LastName;D.UserName.ReadOnly:=Editing;
    if Editing then D.Password.TextHint:='変更しない場合は空欄';
    D.Button3.Enabled:=Editing;D.FUIReady:=True;ApplyModernTheme(D);
    DeleteRequested:=False;Result:=D.ShowModal=mrOK;DeleteRequested:=D.ModalResult=mrYes;
    if Result then begin Info.UserName:=Trim(D.UserName.Text);Info.Password:=D.Password.Text;
      Info.PasswordConfirm:=D.Confirm.Text;Info.FirstName:=D.FirstName.Text;
      Info.MiddleName:=D.MiddleName.Text;Info.LastName:=D.LastName.Text;end;
  finally D.Free;end;
end;

end.
