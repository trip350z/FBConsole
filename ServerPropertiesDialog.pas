unit ServerPropertiesDialog;

{$mode objfpc}{$H+}{$codepage utf8}

interface

uses ComCtrls, Classes, Forms, Controls, StdCtrls, ConnectionSettings, ServerSession;

type TApplyServerProperties=function(const Original,Candidate:TConnectionSettings):Boolean of object;

function EditServerProperties(AOwner:TComponent;var Settings:TConnectionSettings;Session:TServerSession=nil;ApplyHandler:TApplyServerProperties=nil):Boolean;

type
  TServerPropertiesForm = class(TForm)
  published
    PageControl1: TPageControl;
    TabSheet1: TTabSheet;
    Label1: TLabel;
    FAlias: TEdit;
    Label2: TLabel;
    FHost: TEdit;
    Label3: TLabel;
    FProtocol: TComboBox;
    Label4: TLabel;
    FPort: TEdit;
    Label5: TLabel;
    FDescription: TEdit;
    TabSheet2: TTabSheet;
    FVersion: TLabel;
    Label6: TLabel;
    Label7: TLabel;
    FDatabases: TListBox;
    FCounts: TLabel;
    Button1: TButton;
    Button2: TButton;
    Button3: TButton;
    FApply: TButton;
    procedure Accept(Sender:TObject);
    procedure ApplyClick(Sender:TObject);
    procedure Changed(Sender:TObject);
    procedure RefreshInfo(Sender:TObject);
  private
    FUIReady:Boolean;
    FOriginal:TConnectionSettings;
    FSession:TServerSession;
    FApplyHandler:TApplyServerProperties;

    function SaveChanges:Boolean;

  public
    constructor CreateDialog(AOwner:TComponent;const Settings:TConnectionSettings);
  end;

implementation

{$R *.lfm}

uses SysUtils, Dialogs, LoginDialog, AppTheme;



constructor TServerPropertiesForm.CreateDialog(AOwner:TComponent;const Settings:TConnectionSettings);
begin
  inherited Create(AOwner);
  FOriginal:=Settings;FAlias.Text:=Settings.ServerAlias;FHost.Text:=Settings.Host;
  FPort.Text:=IntToStr(Settings.Port);FDescription.Text:=Settings.Description;
  PageControl1.ActivePageIndex:=0;
  FUIReady:=True;
  ApplyModernTheme(Self);
end;

function TServerPropertiesForm.SaveChanges:Boolean;
var P:Integer;S:string;Candidate:TConnectionSettings;
begin
  Result:=False;S:=Trim(FAlias.Text);
  if (S='') or (Pos('[',S)>0) or (Pos(']',S)>0) or (Pos('=',S)>0) or
     (Pos(#13,S)>0) or (Pos(#10,S)>0) then begin
    MessageDlg('サーバーのプロパティ','エイリアス名を入力してください。角括弧・=・改行は使えません。',mtWarning,[mbOK],0);Exit;
  end;
  if Trim(FHost.Text)='' then begin MessageDlg('サーバーのプロパティ','ホスト名を入力してください。',mtWarning,[mbOK],0);Exit;end;
  if not TryStrToInt(Trim(FPort.Text),P) or (P<1) or (P>65535) then begin
    MessageDlg('サーバーのプロパティ','ポートは1～65535で指定してください。',mtWarning,[mbOK],0);Exit;
  end;
  Candidate:=FOriginal;Candidate.ServerAlias:=S;Candidate.Host:=Trim(FHost.Text);Candidate.Port:=P;Candidate.Description:=FDescription.Text;
  if (Candidate.Mode=cmLocalTCP) and not SameText(Candidate.Host,'localhost') then Candidate.Mode:=cmRemoteTCP;
  if Assigned(FApplyHandler) and not FApplyHandler(FOriginal,Candidate) then Exit;
  FOriginal:=Candidate;FApply.Enabled:=False;Result:=True;
end;

procedure TServerPropertiesForm.Changed(Sender:TObject);
begin
  if not FUIReady then Exit; FApply.Enabled:=Assigned(FApplyHandler);end;
procedure TServerPropertiesForm.ApplyClick(Sender:TObject);
begin
  if not FUIReady then Exit; SaveChanges;end;
procedure TServerPropertiesForm.Accept(Sender:TObject);
begin
  if not FUIReady then Exit; if SaveChanges then ModalResult:=mrOK;end;
procedure TServerPropertiesForm.RefreshInfo(Sender:TObject);
var Temp,ServiceSession:TServerSession;U,R,P,V:string;DBs:TStringList;DC,AC:LongWord;
begin
  if not FUIReady then Exit;
  FVersion.Caption:='バージョン: 未取得';FCounts.Caption:='データベース数: 未取得'+LineEnding+'接続中のセッション数: 未取得';FDatabases.Clear;
  Temp:=nil;DBs:=TStringList.Create;P:='';
  try
    try
      ServiceSession:=FSession;
      if (ServiceSession=nil) or not ServiceSession.Matches(FOriginal) then begin
        U:=FOriginal.UserName;R:=FOriginal.Role;
        if not AskLogin(Self,ServerLabel(FOriginal),U,R,P) then Exit;
        Temp:=TServerSession.Create;Temp.Login(FOriginal,U,P,R);ServiceSession:=Temp;
      end;
      ServiceSession.ReadInformation(V,DBs,DC,AC);
      FVersion.Caption:='バージョン: '+V;FDatabases.Items.Assign(DBs);
      FCounts.Caption:='データベース数: '+IntToStr(DC)+LineEnding+'接続中のセッション数: '+IntToStr(AC);
    except on E:Exception do MessageDlg('サーバー情報',E.Message,mtError,[mbOK],0);end;
  finally P:='';Temp.Free;DBs.Free;end;
end;

function EditServerProperties(AOwner:TComponent;var Settings:TConnectionSettings;Session:TServerSession;ApplyHandler:TApplyServerProperties):Boolean;
var D:TServerPropertiesForm;
begin
  D:=TServerPropertiesForm.CreateDialog(AOwner,Settings);
  try
    D.FSession:=Session;D.FApplyHandler:=ApplyHandler;
    D.RefreshInfo(nil);
    Result:=D.ShowModal=mrOK;
    if Result then Settings:=D.FOriginal;
  finally D.Free;end;
end;

end.
