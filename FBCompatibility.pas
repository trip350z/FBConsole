unit FBCompatibility;
{$mode objfpc}{$H+}{$codepage utf8}
interface
uses Classes,SysUtils,SQLDB,IBConnection;
type
  TFirebirdCapabilities=class(TComponent)
  private
    FFields,FRelations:TStringList;
  public
    Version:string;
    Major,Minor:Integer;
    Ready:Boolean;
    constructor Create(AOwner:TComponent);override;
    destructor Destroy;override;
    procedure Load(Connection:TIBConnection;Transaction:TSQLTransaction);
    function HasField(const Relation,Field:string):Boolean;
    function HasRelation(const Relation:string):Boolean;
    function FieldSQL(const Relation,Qualifier,Field,OutputName,Fallback:string):string;
  end;
function FirebirdCapabilities(Connection:TIBConnection):TFirebirdCapabilities;
procedure RefreshFirebirdCapabilities(Connection:TIBConnection;Transaction:TSQLTransaction);
function FirebirdObjectSQL(Connection:TIBConnection;Kind:Integer):string;
function ExternalFunctionsSQL(Connection:TIBConnection;Details:Boolean;const ObjectName:string=''):string;
implementation
constructor TFirebirdCapabilities.Create(AOwner:TComponent);
begin
 inherited Create(AOwner);Name:='FBConsoleCapabilities';
 FFields:=TStringList.Create;FFields.Sorted:=True;FFields.Duplicates:=dupIgnore;
 FRelations:=TStringList.Create;FRelations.Sorted:=True;FRelations.Duplicates:=dupIgnore;
end;
destructor TFirebirdCapabilities.Destroy;
begin FFields.Free;FRelations.Free;inherited Destroy;end;
procedure TFirebirdCapabilities.Load(Connection:TIBConnection;Transaction:TSQLTransaction);
var Q:TSQLQuery;Parts:TStringList;Relation,Field:string;
begin
 Ready:=False;FFields.Clear;FRelations.Clear;
 Q:=TSQLQuery.Create(nil);Parts:=TStringList.Create;
 try
  Q.Database:=Connection;Q.Transaction:=Transaction;
  Q.SQL.Text:='SELECT RDB$GET_CONTEXT(''SYSTEM'',''ENGINE_VERSION'') FROM RDB$DATABASE';Q.Open;
  Version:=Trim(Q.Fields[0].AsString);Q.Close;
  Parts.StrictDelimiter:=True;Parts.Delimiter:='.';Parts.DelimitedText:=Version;
  Major:=0;Minor:=0;if Parts.Count>0 then Major:=StrToIntDef(Parts[0],0);if Parts.Count>1 then Minor:=StrToIntDef(Parts[1],0);
  if not (((Major=2)and(Minor in [1,5]))or(Major in [3,4,5])) then
   raise Exception.Create('対応するFirebirdは2.1、2.5、3、4、5です。接続先: '+Version);
  Q.SQL.Text:='SELECT TRIM(RDB$RELATION_NAME),TRIM(RDB$FIELD_NAME) FROM RDB$RELATION_FIELDS '+
   'WHERE RDB$RELATION_NAME STARTING WITH ''RDB$'' OR RDB$RELATION_NAME STARTING WITH ''MON$'' OR RDB$RELATION_NAME STARTING WITH ''SEC$''';
  Q.Open;
  while not Q.EOF do begin
   Relation:=Q.Fields[0].AsString;Field:=Q.Fields[1].AsString;
   FRelations.Add(Relation);FFields.Add(Relation+'.'+Field);Q.Next;
  end;
  Ready:=True;
 finally Parts.Free;Q.Free;end;
end;
function TFirebirdCapabilities.HasField(const Relation,Field:string):Boolean;
begin Result:=FFields.IndexOf(UpperCase(Relation)+'.'+UpperCase(Field))>=0;end;
function TFirebirdCapabilities.HasRelation(const Relation:string):Boolean;
begin Result:=FRelations.IndexOf(UpperCase(Relation))>=0;end;
function TFirebirdCapabilities.FieldSQL(const Relation,Qualifier,Field,OutputName,Fallback:string):string;
begin
 if HasField(Relation,Field) then begin Result:=Field;if Qualifier<>'' then Result:=Qualifier+'.'+Result;end
 else Result:=Fallback;
 if OutputName<>'' then Result:=Result+' AS '+OutputName;
end;
function Cache(Connection:TIBConnection):TFirebirdCapabilities;
begin
 Result:=TFirebirdCapabilities(Connection.FindComponent('FBConsoleCapabilities'));
 if Result=nil then Result:=TFirebirdCapabilities.Create(Connection);
end;
procedure RefreshFirebirdCapabilities(Connection:TIBConnection;Transaction:TSQLTransaction);
begin Cache(Connection).Load(Connection,Transaction);end;
function FirebirdCapabilities(Connection:TIBConnection):TFirebirdCapabilities;
var Transaction:TSQLTransaction;
begin
 Result:=Cache(Connection);
 if Result.Ready then Exit;
 if not Connection.Connected then raise Exception.Create('先にデータベースへ接続してください。');
 Transaction:=TSQLTransaction.Create(nil);
 try Transaction.Database:=Connection;Result.Load(Connection,Transaction);
 finally if Transaction.Active then Transaction.Rollback;Transaction.Free;end;
end;
function ExternalFunctionsSQL(Connection:TIBConnection;Details:Boolean;const ObjectName:string):string;
var Cap:TFirebirdCapabilities;
begin
 Cap:=FirebirdCapabilities(Connection);
 if Details then Result:='SELECT RDB$FUNCTION_NAME AS FUNCTION_NAME,RDB$MODULE_NAME AS MODULE_NAME,'+
  Cap.FieldSQL('RDB$FUNCTIONS','','RDB$ENGINE_NAME','ENGINE_NAME','CAST(NULL AS VARCHAR(63))')+','+
  'RDB$ENTRYPOINT AS ENTRYPOINT,'+
  Cap.FieldSQL('RDB$FUNCTIONS','','RDB$FUNCTION_SOURCE','SOURCE_SQL','CAST(NULL AS VARCHAR(1))')+',RDB$DESCRIPTION AS DESCRIPTION '
 else Result:='SELECT RDB$FUNCTION_NAME,RDB$MODULE_NAME,'+
  Cap.FieldSQL('RDB$FUNCTIONS','','RDB$ENGINE_NAME','ENGINE_NAME','CAST(NULL AS VARCHAR(63))')+',RDB$ENTRYPOINT,RDB$DESCRIPTION ';
 Result:=Result+'FROM RDB$FUNCTIONS WHERE ';
 if Cap.HasField('RDB$FUNCTIONS','RDB$PACKAGE_NAME') then Result:=Result+'RDB$PACKAGE_NAME IS NULL AND ';
 if Cap.HasField('RDB$FUNCTIONS','RDB$ENGINE_NAME') then Result:=Result+'1=1'
 else Result:=Result+'RDB$MODULE_NAME IS NOT NULL';
 if ObjectName<>'' then Result:=Result+' AND RDB$FUNCTION_NAME='+QuotedStr(ObjectName);
 Result:=Result+' ORDER BY RDB$FUNCTION_NAME';
end;
function FirebirdObjectSQL(Connection:TIBConnection;Kind:Integer):string;
const Queries:array[1..12]of string=(
 'SELECT RDB$RELATION_NAME AS N FROM RDB$RELATIONS WHERE RDB$VIEW_BLR IS NULL',
 'SELECT RDB$RELATION_NAME AS N FROM RDB$RELATIONS WHERE RDB$VIEW_BLR IS NOT NULL',
 'SELECT RDB$PROCEDURE_NAME AS N FROM RDB$PROCEDURES WHERE 1=1',
 'SELECT RDB$TRIGGER_NAME AS N FROM RDB$TRIGGERS WHERE 1=1',
 'SELECT RDB$GENERATOR_NAME AS N FROM RDB$GENERATORS WHERE 1=1',
 'SELECT RDB$FIELD_NAME AS N FROM RDB$FIELDS WHERE 1=1',
 'SELECT RDB$INDEX_NAME AS N FROM RDB$INDICES WHERE 1=1',
 'SELECT RDB$FUNCTION_NAME AS N FROM RDB$FUNCTIONS WHERE RDB$MODULE_NAME IS NOT NULL',
 'SELECT RDB$EXCEPTION_NAME AS N FROM RDB$EXCEPTIONS WHERE 1=1',
 'SELECT RDB$ROLE_NAME AS N FROM RDB$ROLES WHERE 1=1',
 'SELECT RDB$PACKAGE_NAME AS N FROM RDB$PACKAGES WHERE 1=1',
 'SELECT RDB$FUNCTION_NAME AS N FROM RDB$FILTERS WHERE 1=1');
var Cap:TFirebirdCapabilities;
begin
 Cap:=FirebirdCapabilities(Connection);Result:='';if not(Kind in [1..12])then Exit;
 if (Kind=11)and not Cap.HasRelation('RDB$PACKAGES')then Exit;
 Result:=Queries[Kind];
 if (Kind=3)and Cap.HasField('RDB$PROCEDURES','RDB$PACKAGE_NAME')then Result:=Result+' AND RDB$PACKAGE_NAME IS NULL';
 if (Kind=8)and Cap.HasField('RDB$FUNCTIONS','RDB$ENGINE_NAME')then
  Result:='SELECT RDB$FUNCTION_NAME AS N FROM RDB$FUNCTIONS WHERE RDB$PACKAGE_NAME IS NULL';
end;
end.
