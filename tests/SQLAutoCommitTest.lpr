program SQLAutoCommitTest;
{$mode objfpc}{$H+}{$codepage utf8}
uses Interfaces,Forms,Classes,SysUtils,SQLDB,IBConnection,MainForm,
  ConsolePreferences,ConnectionSettings;
type
  TFailingTransaction=class(TSQLTransaction)
  public
    FailRollback,FailCommit:Boolean;
    procedure Rollback;override;
    procedure Commit;override;
  end;
procedure TFailingTransaction.Rollback;
begin
  if FailRollback then raise Exception.Create('Injected rollback failure');
  inherited Rollback;
end;
procedure TFailingTransaction.Commit;
begin
  if FailCommit then raise Exception.Create('Injected commit failure');
  inherited Commit;
end;
var F:TConsoleForm;Observer:TIBConnection;ObserverTx:TSQLTransaction;
  S:TConnectionSettings;Q:TSQLQuery;Failing:TFailingTransaction;
  SavedAutoCommit:Boolean;
procedure Check(Condition:Boolean;const Description:string);
begin if not Condition then raise Exception.Create(Description);end;
procedure RunSQL(const SQL:string);
begin F.FSQL.Text:=SQL;F.ExecuteClick(nil);end;
function CommittedValue:Integer;
var ReadQuery:TSQLQuery;
begin
  ReadQuery:=TSQLQuery.Create(nil);
  try
    ReadQuery.Database:=Observer;ReadQuery.Transaction:=ObserverTx;
    ReadQuery.SQL.Text:='SELECT V FROM TX_AUTO WHERE ID=1';ReadQuery.Open;
    Result:=ReadQuery.Fields[0].AsInteger;
  finally ReadQuery.Free;if ObserverTx.Active then ObserverTx.Rollback;end;
end;
begin
  if ParamCount<>2 then begin WriteLn('Usage: SQLAutoCommitTest client-library NEW-scratch-database');Halt(2);end;
  if FileExists(ParamStr(2))then raise Exception.Create('Refusing to reuse an existing database');
  RequireDerivedFormResource:=True;Application.Initialize;
  F:=nil;Observer:=nil;ObserverTx:=nil;Failing:=nil;
  SavedAutoCommit:=Preferences.AutoCommit;
  try
   try
    F:=TConsoleForm.Create(nil);SavedAutoCommit:=Preferences.AutoCommit;
    F.FLoader.LibraryName:=ParamStr(1);F.FLoader.Enabled:=True;
    F.FConnection.DatabaseName:=ExpandFileName(ParamStr(2));
    F.FConnection.UserName:='SYSDBA';F.FConnection.Password:='masterkey';
    F.FConnection.CharSet:='UTF8';F.FConnection.Dialect:=3;F.FConnection.CreateDB;
    F.FConnection.Close;
    S:=DefaultSettings;S.Mode:=cmConnectionString;S.Database:=ExpandFileName(ParamStr(2));
    S.ClientLibrary:=ParamStr(1);F.ConnectTo(S,'masterkey');
    Check(F.FConnection.Connected,'Could not connect to scratch database: '+F.FLog.Text);
    Q:=F.NewQuery;
    try
      Q.SQL.Text:='CREATE TABLE TX_AUTO (ID INTEGER NOT NULL PRIMARY KEY,V INTEGER NOT NULL)';Q.ExecSQL;F.FTransaction.Commit;
      Q.SQL.Text:='INSERT INTO TX_AUTO VALUES(1,0)';Q.ExecSQL;F.FTransaction.Commit;
    finally Q.Free;end;
    Observer:=TIBConnection.Create(nil);ObserverTx:=TSQLTransaction.Create(nil);
    Observer.Transaction:=ObserverTx;ObserverTx.Database:=Observer;
    Observer.DatabaseName:=S.Database;Observer.UserName:='SYSDBA';Observer.Password:='masterkey';Observer.CharSet:='UTF8';Observer.Open;
    Preferences.AutoCommit:=True;
    RunSQL('UPDATE TX_AUTO SET V=10 WHERE ID=1; SELECT * FROM FB_AUTOCOMMIT_MISSING');
    Check(F.FResultTabs.ActivePage=F.FErrorsSheet,'Failed script must show errors');
    Check(not F.FPending,'Auto-commit failure left pending updates');
    Check(not F.FTransaction.Active,'Auto-commit failure left an active transaction');
    Check(CommittedValue=0,'Failed script committed an update');
    RunSQL('SELECT V FROM TX_AUTO WHERE ID=1');
    Check((F.FGrid.Cells[0,1]='0')and(CommittedValue=0),'Follow-up SELECT committed the failed script');
    Check(F.FResultTabs.ActivePage=F.FDataSheet,'Successful SQL must show data');
    WriteLn('PASS: update + invalid SELECT rolls back; follow-up SELECT cannot commit it');

    RunSQL('UPDATE TX_AUTO SET V=11 WHERE ID=1; INSERT INTO TX_AUTO VALUES(1,99)');
    Check(not F.FPending and (CommittedValue=0),'Constraint failure retained earlier updates');
    RunSQL('UPDATE TX_AUTO SET V=11 WHERE ID=1; UPDATE TX_AUTO SET V=V+1 WHERE ID=1');
    Check(not F.FPending and (CommittedValue=12),'Successful script did not commit');
    WriteLn('PASS: constraint failure rolls back the batch; successful batch commits');

    Preferences.AutoCommit:=False;
    RunSQL('UPDATE TX_AUTO SET V=20 WHERE ID=1; SELECT * FROM FB_AUTOCOMMIT_MISSING');
    Check(F.FPending and F.FTransaction.Active and(CommittedValue=12),'Manual failure lost its pending transaction');
    RunSQL('SELECT V FROM TX_AUTO WHERE ID=1');
    Check((F.FGrid.Cells[0,1]='20')and(CommittedValue=12),'Manual SELECT unexpectedly committed');
    F.RollbackClick(nil);Check(CommittedValue=12,'Manual rollback failed');
    RunSQL('UPDATE TX_AUTO SET V=21 WHERE ID=1; SELECT * FROM FB_AUTOCOMMIT_MISSING');
    F.CommitClick(nil);Check(CommittedValue=21,'Explicit manual commit no longer works');
    WriteLn('PASS: manual mode preserves pending updates until explicit commit or rollback');

    Preferences.AutoCommit:=True;
    RunSQL('SELECT FIRST 1010 A.RDB$FIELD_NAME FROM RDB$RELATION_FIELDS A CROSS JOIN RDB$RELATION_FIELDS B');
    Check(Assigned(F.FRemainingRows)and not F.FPending,'Automatic commit lost the remaining result cursor');
    F.FetchAllClick(F.FFetchAllMenu);Check(F.FResultRows=1010,'Remaining rows cannot be fetched');
    RunSQL('UPDATE TX_AUTO SET V=30 WHERE ID=1; SELECT * FROM FB_AUTOCOMMIT_MISSING');
    Check(not F.FPending and not Assigned(F.FRemainingRows)and(CommittedValue=21),'Failure after retained cursor left changes');
    WriteLn('PASS: retained SELECT cursor and fetch-all still work; later failure rolls back');

    // Inject a rollback failure into the real SQL execution path.
    F.FTransaction.Database:=nil;F.FTransaction.Free;
    Failing:=TFailingTransaction.Create(F);Failing.Database:=F.FConnection;
    F.FTransaction:=Failing;F.FConnection.Transaction:=Failing;
    Failing.FailRollback:=True;
    RunSQL('UPDATE TX_AUTO SET V=40 WHERE ID=1; SELECT * FROM FB_AUTOCOMMIT_MISSING');
    Check(F.FPending and Failing.Active,'Rollback failure was not left pending');
    RunSQL('SELECT V FROM TX_AUTO WHERE ID=1');
    Check((Trim(F.FSQL.Text)='SELECT V FROM TX_AUTO WHERE ID=1')and F.FPending and(CommittedValue=21),'Follow-up SELECT executed after rollback failure');
    Failing.FailRollback:=False;F.RollbackClick(nil);
    RunSQL('SELECT V FROM TX_AUTO WHERE ID=1');
    Check((F.FGrid.Cells[0,1]='21')and not F.FPending,'Explicit rollback did not unblock SQL');
    WriteLn('PASS: rollback failure blocks subsequent SQL until explicit recovery');

    Failing.FailCommit:=True;
    RunSQL('UPDATE TX_AUTO SET V=50 WHERE ID=1');
    Check(not F.FPending and not Failing.Active and(CommittedValue=21),'Commit failure did not roll back the batch');
    Failing.FailCommit:=False;
    WriteLn('PASS: commit failure rolls back uncommitted changes');
  finally
    if Assigned(Failing)then begin Failing.FailRollback:=False;Failing.FailCommit:=False;end;
    Observer.Free;ObserverTx.Free;
    if Assigned(F)and F.FTransaction.Active then F.FTransaction.Rollback;
    F.Free;Preferences.AutoCommit:=SavedAutoCommit;
   end;
  except on E:Exception do begin WriteLn('FAIL: '+E.Message);Halt(1);end;end;
end.
