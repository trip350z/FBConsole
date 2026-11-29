unit ServerSession;

{$mode objfpc}{$H+}{$codepage utf8}

interface

uses Classes, ConnectionSettings, ibase60dyn;

type
  TServerUser=record UserName,FirstName,MiddleName,LastName:string;end;
  TServerUsers=array of TServerUser;
  TServerSession=class
  private
    FHandle:isc_svc_handle;
    FLoaded:Boolean;
    FSettings:TConnectionSettings;
    FUserName,FPassword,FRole:string;
    procedure Check(Code:ISC_STATUS;var Status:array of ISC_STATUS);
  public
    constructor Create;
    destructor Destroy;override;
    procedure Login(const Settings:TConnectionSettings;const UserName,Password,Role:string);
    procedure Logout;
    procedure ReadUsers(out Users:TServerUsers);
    procedure ChangeUser(Action:Integer;const UserName,Password,FirstName,MiddleName,LastName:string);
    function IsLoggedIn:Boolean;
    function Matches(const Settings:TConnectionSettings):Boolean;
    function GetLoginCredentials(const Settings:TConnectionSettings;out UserName,Password,Role:string):Boolean;
    procedure ReadInformation(out Version:string;Databases:TStrings;out DatabaseCount,AttachmentCount:LongWord);
  end;

implementation

uses SysUtils;

procedure TServerSession.ReadInformation(out Version:string;Databases:TStrings;out DatabaseCount,AttachmentCount:LongWord);
var Status:array[0..19] of ISC_STATUS;Buffer:array[0..65534] of Byte;
    Tag:AnsiChar;P,L:Integer;Item:Byte;S:string;
  procedure Query(Value:Byte);
  begin
    FillChar(Buffer,SizeOf(Buffer),0);FillChar(Status,SizeOf(Status),0);Tag:=AnsiChar(Value);
    Check(isc_service_query(@Status[0],@FHandle,nil,0,nil,1,@Tag,SizeOf(Buffer),PChar(@Buffer[0])),Status);
    if Buffer[0]<>Value then raise Exception.Create('サーバー情報を取得できませんでした。');
    P:=1;
  end;
  function Number(Bytes:Integer):LongWord;
  var I:Integer;
  begin
    if P+Bytes>SizeOf(Buffer) then raise Exception.Create('サーバー情報の応答が不正です。');
    Result:=0;for I:=0 to Bytes-1 do Result:=Result or (LongWord(Buffer[P+I]) shl (8*I));Inc(P,Bytes);
  end;
begin
  if not IsLoggedIn then raise Exception.Create('サーバーへログインしてください。');
  Databases.Clear;DatabaseCount:=0;AttachmentCount:=0;
  Query(isc_info_svc_server_version);L:=Number(2);
  if P+L>SizeOf(Buffer) then raise Exception.Create('バージョン情報の応答が不正です。');
  SetString(Version,PChar(@Buffer[P]),L);
  Query(isc_info_svc_svr_db_info);
  while P<SizeOf(Buffer) do begin
    Item:=Buffer[P];Inc(P);
    case Item of
      isc_info_end,isc_info_flag_end:Exit;
      isc_spb_num_att:AttachmentCount:=Number(4);
      isc_spb_num_db:DatabaseCount:=Number(4);
      isc_spb_dbname:begin
        L:=Number(2);if P+L>SizeOf(Buffer) then raise Exception.Create('DB一覧の応答が不正です。');
        SetString(S,PChar(@Buffer[P]),L);Databases.Add(S);Inc(P,L);
      end;
      else raise Exception.Create('サーバー情報が未対応の形式、または応答サイズの上限を超えています。');
    end;
  end;
  raise Exception.Create('サーバー情報の終端を取得できませんでした。');
end;

constructor TServerSession.Create;
begin inherited Create;FHandle:=0;FLoaded:=False;end;

destructor TServerSession.Destroy;
begin try Logout except end;inherited Destroy;end;

procedure TServerSession.Check(Code:ISC_STATUS;var Status:array of ISC_STATUS);
var P:PISC_STATUS;Buf:array[0..2047] of AnsiChar;S:string;
begin
  if Code=0 then Exit;
  P:=@Status[0];S:='';
  while isc_interprete(@Buf[0],@P)>0 do begin
    if S<>'' then S:=S+LineEnding;S:=S+StrPas(@Buf[0]);
  end;
  if S='' then S:='Firebird service error '+IntToStr(Code);
  raise Exception.Create(S);
end;

procedure TServerSession.Login(const Settings:TConnectionSettings;const UserName,Password,Role:string);
var Status:array[0..19] of ISC_STATUS;Host,ServiceName,SPB:string;Code:ISC_STATUS;
begin
  if IsLoggedIn then begin
    if Matches(Settings) then Exit;
    raise Exception.Create('別のサーバーにログイン中です。先にログアウトしてください。');
  end;
  if Settings.Mode=cmConnectionString then raise Exception.Create('サーバーログインには登録済みTCP/IPサーバーを指定してください。');
  if not FileExists(Settings.ClientLibrary) then raise Exception.Create('Firebirdクライアントライブラリが見つかりません。');
  if (Length(UserName)>255) or (Length(Password)>255) or (Length(Role)>255) then
    raise Exception.Create('ユーザー名、パスワード、ロールは255バイト以内で指定してください。');
  if Settings.Mode=cmLocalTCP then Host:='localhost' else Host:=Trim(Settings.Host);
  if Pos(':',Host)>0 then Host:='['+Host+']';
  ServiceName:=Host+'/'+IntToStr(Settings.Port)+':service_mgr';
  SPB:=Chr(isc_spb_version)+Chr(isc_spb_current_version)+
    Chr(isc_spb_user_name)+Chr(Length(UserName))+UserName+
    Chr(isc_spb_password)+Chr(Length(Password))+Password;
  if Role<>'' then SPB:=SPB+Chr(isc_spb_sql_role_name)+Chr(Length(Role))+Role;
  // Login carries no filenames; omit the UTF8 filename flag for 2.1 servers.
  FillChar(Status,SizeOf(Status),0);FHandle:=0;
  InitialiseIBase60(AnsiString(Settings.ClientLibrary));FLoaded:=True;
  try
    Code:=isc_service_attach(@Status[0],Length(ServiceName),PChar(ServiceName),@FHandle,Length(SPB),PChar(SPB));
    Check(Code,Status);FSettings:=Settings;
    FUserName:=UserName;FPassword:=Password;FRole:=Role;
  except
    if FLoaded then begin ReleaseIBase60;FLoaded:=False;end;
    FHandle:=0;FUserName:='';FPassword:='';FRole:='';raise;
  end;
  SPB:='';
end;

procedure TServerSession.ReadUsers(out Users:TServerUsers);
var Status:array[0..19]of ISC_STATUS;Buffer:array[0..65534]of Byte;
    Request:string;P,Limit,L,Current:Integer;Tag:Byte;Value:string;
 function ReadString:string;
 begin
  if P+2>Limit then raise Exception.Create('ユーザー情報の長さが不正です。');
  L:=Buffer[P]+(Integer(Buffer[P+1])shl 8);Inc(P,2);
  if P+L>Limit then raise Exception.Create('ユーザー情報の範囲が不正です。');
  SetString(Result,PChar(@Buffer[P]),L);Inc(P,L);
 end;
begin
 if not IsLoggedIn then raise Exception.Create('サーバーへログインしてください。');
 SetLength(Users,0);FillChar(Status,SizeOf(Status),0);
 Request:=Chr(isc_action_svc_display_user);
 Check(isc_service_start(@Status[0],@FHandle,nil,Length(Request),PChar(Request)),Status);
 Request:=Chr(isc_info_svc_get_users);FillChar(Buffer,SizeOf(Buffer),0);
 Check(isc_service_query(@Status[0],@FHandle,nil,0,nil,1,PChar(Request),SizeOf(Buffer),PChar(@Buffer[0])),Status);
 if Buffer[0]<>isc_info_svc_get_users then raise Exception.Create('ユーザー情報を取得できませんでした。');
 Limit:=3+Buffer[1]+(Integer(Buffer[2])shl 8);
 if Limit>=SizeOf(Buffer) then raise Exception.Create('ユーザー情報の応答が大きすぎます。');
 if Buffer[Limit]=isc_info_truncated then raise Exception.Create('ユーザー一覧が応答上限を超えました。');
 P:=3;Current:=-1;
 while P<Limit do begin
  Tag:=Buffer[P];Inc(P);if Tag=isc_info_end then Break;
  if Tag in [isc_spb_sec_userid,isc_spb_sec_groupid,13]then begin Inc(P,4);Continue;end;
  Value:=ReadString;
  if Tag=isc_spb_sec_username then begin Current:=Length(Users);SetLength(Users,Current+1);Users[Current].UserName:=Value;end
  else if Current>=0 then case Tag of
   isc_spb_sec_firstname:Users[Current].FirstName:=Value;
   isc_spb_sec_middlename:Users[Current].MiddleName:=Value;
   isc_spb_sec_lastname:Users[Current].LastName:=Value;
  end;
 end;
end;
procedure TServerSession.ChangeUser(Action:Integer;const UserName,Password,FirstName,MiddleName,LastName:string);
var Status:array[0..19]of ISC_STATUS;Request:string;
 function Item(Tag:Byte;const Value:string):string;
 begin
  if Length(Value)>255 then raise Exception.Create('ユーザー情報は255バイト以内で指定してください。');
  Result:=Chr(Tag)+Chr(Length(Value)and 255)+Chr(Length(Value)shr 8)+Value;
 end;
begin
 if not IsLoggedIn then raise Exception.Create('サーバーへログインしてください。');
 if(Length(UserName)>31)or(Trim(UserName)='')then raise Exception.Create('2.xのユーザー名は1〜31バイトで指定してください。');
 if Length(Password)>8 then raise Exception.Create('2.xのLegacy認証パスワードは8バイト以内で指定してください。');
 case Action of 1:Request:=Chr(isc_action_svc_add_user);2:Request:=Chr(isc_action_svc_modify_user);3:Request:=Chr(isc_action_svc_delete_user);
  else raise Exception.Create('ユーザー操作が不正です。');end;
 Request:=Request+Item(isc_spb_sec_username,UserName);
 if Action<>3 then begin
  if Password<>'' then Request:=Request+Item(isc_spb_sec_password,Password);
  Request:=Request+Item(isc_spb_sec_firstname,FirstName)+Item(isc_spb_sec_middlename,MiddleName)+Item(isc_spb_sec_lastname,LastName);
 end;
 FillChar(Status,SizeOf(Status),0);
 Check(isc_service_start(@Status[0],@FHandle,nil,Length(Request),PChar(Request)),Status);
end;

procedure TServerSession.Logout;
var Status:array[0..19] of ISC_STATUS;Code:ISC_STATUS;
begin
  if not FLoaded then Exit;
  try
    if FHandle<>0 then begin FillChar(Status,SizeOf(Status),0);Code:=isc_service_detach(@Status[0],@FHandle);Check(Code,Status);end;
  finally
    FHandle:=0;FLoaded:=False;FUserName:='';FPassword:='';FRole:='';ReleaseIBase60;
  end;
end;

function TServerSession.IsLoggedIn:Boolean;
begin Result:=FLoaded and (FHandle<>0);end;

function TServerSession.Matches(const Settings:TConnectionSettings):Boolean;
begin
  Result:=IsLoggedIn and (FSettings.Mode=Settings.Mode) and
    SameText(FSettings.Host,Settings.Host) and (FSettings.Port=Settings.Port);
end;

function TServerSession.GetLoginCredentials(const Settings:TConnectionSettings;
  out UserName,Password,Role:string):Boolean;
begin
  Result:=Matches(Settings);
  if Result then begin UserName:=FUserName;Password:=FPassword;Role:=FRole;end
  else begin UserName:='';Password:='';Role:='';end;
end;

end.
