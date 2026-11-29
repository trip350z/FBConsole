program ServicesCompatibilityTest;
{$mode objfpc}{$H+}{$codepage utf8}
uses SysUtils,Classes,SQLDB,SQLDBLib,IBConnection,FBConnectionCompat,FBSession,FBCompatibility,
 ServerSession,ConnectionSettings,FirebirdServices;
type TCollector=class procedure Line(const Text:string);end;
procedure TCollector.Line(const Text:string);begin WriteLn(Text);Flush(Output);end;
var L:TSQLDBLibraryLoader;C:TIBConnection;T:TSQLTransaction;Q:TSQLQuery;S:TServerSession;
 Settings:TConnectionSettings;Users:TServerUsers;Collector:TCollector;Options:TServiceOptions;
 DBPath,BackupPath,RestorePath:string;Files:TStringList;I:Integer;Found:Boolean;
procedure Check(Value:Boolean;const Msg:string);
begin if not Value then raise Exception.Create('FAIL: '+Msg);WriteLn('PASS: ',Msg);Flush(Output);end;
begin
 try
 if ParamCount<>3 then Halt(2);
 DBPath:=ParamStr(3);BackupPath:=DBPath+'.fbk';RestorePath:=DBPath+'.restored.fdb';
 if FileExists(DBPath)or FileExists(BackupPath)or FileExists(RestorePath)then raise Exception.Create('Use new scratch paths');
 L:=TSQLDBLibraryLoader.Create(nil);C:=TFBCompatibleConnection.Create(nil);T:=TSQLTransaction.Create(nil);Q:=TSQLQuery.Create(nil);
 S:=TServerSession.Create;Collector:=TCollector.Create;Files:=TStringList.Create;
 try
  L.ConnectionType:='Firebird';L.LibraryName:=ParamStr(1);L.Enabled:=True;
  Settings:=DefaultSettings;Settings.Mode:=cmRemoteTCP;Settings.Host:='127.0.0.1';Settings.Port:=StrToInt(ParamStr(2));Settings.Database:=DBPath;Settings.ClientLibrary:=ParamStr(1);
  C.Transaction:=T;T.Database:=C;C.DatabaseName:=ConnectionString(Settings);C.UserName:='SYSDBA';C.Password:='masterkey';C.CharSet:='UTF8';C.LoginPrompt:=False;C.CreateDB;C.Open;ConfigureFirebird(C,T);
  WriteLn('Engine ',FirebirdCapabilities(C).Version);Flush(Output);
  Q.Database:=C;Q.Transaction:=T;Q.SQL.Text:='CREATE TABLE TX_TEST (ID INTEGER NOT NULL PRIMARY KEY)';Q.ExecSQL;T.Commit;
  Q.SQL.Text:='INSERT INTO TX_TEST VALUES (2)';Q.ExecSQL;T.Commit;
  S.Login(Settings,'SYSDBA','masterkey','');Check(S.IsLoggedIn,'service login');
  if FirebirdCapabilities(C).Major<3 then begin
   S.ReadUsers(Users);Check(Length(Users)>0,'legacy user list');
   S.ChangeUser(1,'FBCTEST','test1234','First','Middle','Last');S.ReadUsers(Users);
   Found:=False;for I:=0 to High(Users)do if Users[I].UserName='FBCTEST'then Found:=Users[I].FirstName='First';Check(Found,'legacy add user');
   S.ChangeUser(2,'FBCTEST','','Changed','Middle','Last');S.ReadUsers(Users);
   Found:=False;for I:=0 to High(Users)do if Users[I].UserName='FBCTEST'then Found:=Users[I].FirstName='Changed';Check(Found,'legacy edit user with unchanged password');
   S.ChangeUser(3,'FBCTEST','','','','');S.ReadUsers(Users);
   Found:=False;for I:=0 to High(Users)do if Users[I].UserName='FBCTEST'then Found:=True;Check(not Found,'legacy delete user');
  end;
  S.Logout;C.Close;
  Files.Add(BackupPath);Options:=Default(TServiceOptions);Options.Verbose:=True;
  RunService('127.0.0.1/'+ParamStr(2)+':service_mgr','SYSDBA','masterkey','',DBPath,Files,Options,soBackup,@Collector.Line);Check(FileExists(BackupPath),'backup file');
  RunService('127.0.0.1/'+ParamStr(2)+':service_mgr','SYSDBA','masterkey','',RestorePath,Files,Options,soRestore,@Collector.Line);Check(FileExists(RestorePath),'restore file');
  Settings.Database:=RestorePath;C.DatabaseName:=ConnectionString(Settings);C.Open;ConfigureFirebird(C,T);
  Q.SQL.Text:='SELECT ID FROM TX_TEST';Q.Open;Check(Q.Fields[0].AsInteger=2,'restored row');Q.Close;T.Rollback;C.Close;
 finally Files.Free;Collector.Free;S.Free;Q.Free;T.Free;C.Free;L.Free;end;
 except on E:Exception do begin WriteLn(E.ClassName,': ',E.Message);Halt(1);end;end;
end.
