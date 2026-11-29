program CreateCompatibilityDB;
{$mode objfpc}{$H+}{$codepage utf8}
uses FBConnectionCompat,SysUtils,SQLDB,SQLDBLib,IBConnection,FBSession,FBCompatibility;
var Loader:TSQLDBLibraryLoader;Connection:TIBConnection;Transaction:TSQLTransaction;Query:TSQLQuery;
begin
 if ParamCount<>2 then Halt(2);
 if FileExists(ParamStr(2)) then raise Exception.Create('Refusing to reuse an existing database');
 Loader:=TSQLDBLibraryLoader.Create(nil);Connection:=TFBCompatibleConnection.Create(nil);Transaction:=TSQLTransaction.Create(nil);Query:=TSQLQuery.Create(nil);
 try
  Loader.ConnectionType:='Firebird';Loader.LibraryName:=ParamStr(1);Loader.Enabled:=True;
  Connection.Transaction:=Transaction;Transaction.Database:=Connection;
  Connection.DatabaseName:=ParamStr(2);Connection.UserName:='SYSDBA';Connection.Password:='masterkey';Connection.CharSet:='UTF8';Connection.Dialect:=3;Connection.LoginPrompt:=False;
  Connection.CreateDB;Connection.Open;ConfigureFirebird(Connection,Transaction);
  Query.Database:=Connection;Query.Transaction:=Transaction;
  Query.SQL.Text:='CREATE TABLE TX_TEST (ID INTEGER NOT NULL PRIMARY KEY)';Query.ExecSQL;Transaction.Commit;
  Query.SQL.Text:='INSERT INTO TX_TEST VALUES (2)';Query.ExecSQL;Transaction.Commit;
  WriteLn('Created scratch fixture for Firebird ',FirebirdCapabilities(Connection).Version);
  Connection.Close;
 finally Query.Free;Transaction.Free;Connection.Free;Loader.Free;end;
end.
