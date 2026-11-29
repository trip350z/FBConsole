unit LoginDialog;
{$mode objfpc}{$H+}{$codepage utf8}
interface
uses Classes, SysUtils, Forms, Controls, StdCtrls, ExtCtrls;
type
  TLoginForm=class(TForm)
  published
    Label1: TLabel;
    Line: TBevel;
    Label2: TLabel;
    EUser: TEdit;
    Label3: TLabel;
    EPassword: TEdit;
    Label4: TLabel;
    ERole: TEdit;
    Sensitive: TCheckBox;
    Button1: TButton;
    Button2: TButton;

  end;

function AskLogin(AOwner:TComponent;const Server:string;var UserName,Role:string;out Password:string;EditIdentity:Boolean=True):Boolean;

implementation
uses AppTheme;
{$R *.lfm}

function AskLogin(AOwner:TComponent;const Server:string;var UserName,Role:string;out Password:string;EditIdentity:Boolean):Boolean;
var D:TLoginForm;
begin
  Password:='';D:=TLoginForm.Create(AOwner);
  try
    D.Label1.Caption:='サーバー名:  '+Server;
    D.EUser.Text:=UserName;D.ERole.Text:=Role;
    D.EUser.ReadOnly:=not EditIdentity;D.ERole.ReadOnly:=not EditIdentity;D.Sensitive.Enabled:=EditIdentity;
    D.Sensitive.Checked:=(Role<>'')and(Role<>UpperCase(Role));
    ApplyModernTheme(D);D.ActiveControl:=D.EPassword;
    Result:=D.ShowModal=mrOK;
    if Result then begin UserName:=D.EUser.Text;Password:=D.EPassword.Text;
      if D.Sensitive.Checked then Role:=D.ERole.Text else Role:=UpperCase(D.ERole.Text);end;
    D.EPassword.Clear;
  finally D.Free;end;
end;

end.
