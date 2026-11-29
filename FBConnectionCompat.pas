unit FBConnectionCompat;
{$mode objfpc}{$H+}
// FPC 3.2.2 IBConnection field-definition mapping, with a bounded scratch area
// for isc_blob_lookup_desc's global-field output. Firebird 4 writes the expanded
// metadata field name there; the standard 32-byte local buffer corrupts the stack.
// Based on Free Pascal's fcl-db IBConnection (LGPL with the FPC linking exception).
interface
uses Classes,SysUtils,DB,SQLDB,IBConnection;
type
 TFBCompatibleConnection=class(TIBConnection)
 protected
  procedure AddFieldDefs(Cursor:TSQLCursor;FieldDefs:TFieldDefs);override;
 end;
implementation
uses Math, FmtBCD, ibase60dyn;
const SQL_BOOLEAN_INTERBASE=590;SQL_BOOLEAN_FIREBIRD=32764;
type TIBCursorAccess=class(TIBCursor);
procedure TranslateFieldType(SQLType, SQLSubType, SQLLen, SQLScale : integer;
           out TrType : TFieldType; out TrLen, TrPrec : word);
begin
  TrLen := 0;
  TrPrec := 0;
  if SQLScale < 0 then
  begin
    TrLen := abs(SQLScale);
    if (TrLen <= MaxBCDScale) then //Note: NUMERIC(18,3) or (17,2) must be mapped to ftFmtBCD, but we do not know Precision
      TrType := ftBCD
    else
      TrType := ftFMTBcd;
    case (SQLType and not 1) of
      SQL_SHORT : TrPrec := 4;
      SQL_LONG  : TrPrec := 9;
      SQL_DOUBLE,
      SQL_INT64 : TrPrec := 18;
      else        TrPrec := SQLLen;
    end;
  end
  else case (SQLType and not 1) of
    SQL_VARYING :
      begin
        TrType := ftString;
        TrLen := SQLLen;
      end;
    SQL_TEXT :
      begin
        TrType := ftFixedChar;
        TrLen := SQLLen;
      end;
    SQL_TYPE_DATE :
        TrType := ftDate;
    SQL_TYPE_TIME :
        TrType := ftTime;
    SQL_TIMESTAMP :
        TrType := ftDateTime;
    SQL_ARRAY :
      begin
        TrType := ftArray;
        TrLen := SQLLen;
      end;
    SQL_BLOB :
      begin
        if SQLSubType = isc_blob_text then
          TrType := ftMemo
        else
          TrType := ftBlob;
        TrLen := SQLLen;
      end;
    SQL_SHORT :
        TrType := ftSmallint;
    SQL_LONG :
        TrType := ftInteger;
    SQL_INT64 :
        TrType := ftLargeInt;
    SQL_DOUBLE :
        TrType := ftFloat;
    SQL_FLOAT :
        TrType := ftFloat;
    SQL_BOOLEAN_INTERBASE, SQL_BOOLEAN_FIREBIRD :
        TrType := ftBoolean;
    else
        TrType := ftUnknown;
  end;
end;

procedure TFBCompatibleConnection.AddFieldDefs(cursor: TSQLCursor;FieldDefs : TFieldDefs);
const
  CS_NONE=0;
  CS_BINARY=1;
var
  i         : integer;
  PSQLVar   : PXSQLVAR;
  TransLen,
  TransPrec : word;
  TransType : TFieldType;

  function GetBlobCharset(TableName,ColumnName: Pointer): smallint;
  var TransactionHandle: pointer;
      BlobDesc: TISC_BLOB_DESC;
      Global: array[0..255] of AnsiChar;
      LocalStatus:TStatusVector;DatabaseHandle:Pointer;P:PISC_STATUS;MessageBuffer:array[0..1023]of AnsiChar;ErrorText:string;
  begin
    TransactionHandle := TIBCursorAccess(cursor).TransactionHandle;
    DatabaseHandle:=Handle;FillChar(BlobDesc,SizeOf(BlobDesc),0);FillChar(Global,SizeOf(Global),0);FillChar(LocalStatus,SizeOf(LocalStatus),0);
    if isc_blob_lookup_desc(@LocalStatus[0], @DatabaseHandle, @TransactionHandle,
         TableName, ColumnName, @BlobDesc, @Global) <> 0 then
    begin
      P:=@LocalStatus[0];ErrorText:='';
      while isc_interprete(@MessageBuffer[0],@P)>0 do ErrorText:=ErrorText+StrPas(@MessageBuffer[0])+LineEnding;
      DatabaseError(ErrorText);
    end;
    Result := BlobDesc.blob_desc_charset;
  end;

begin
  {$push}
  {$R-}
  with TIBCursorAccess(cursor) do
    begin
    setlength(FieldBinding,SQLDA^.SQLD);
    for i := 0 to SQLDA^.SQLD - 1 do
      begin
      PSQLVar := @SQLDA^.SQLVar[i];
      TranslateFieldType(PSQLVar^.SQLType, PSQLVar^.sqlsubtype, PSQLVar^.SQLLen, PSQLVar^.SQLScale,
        TransType, TransLen, TransPrec);

      // [var]char or blob column character set NONE or OCTETS overrides connection charset
      if (((TransType in [ftString, ftFixedChar]) and (PSQLVar^.sqlsubtype and $FF in [CS_NONE,CS_BINARY])) and not UseConnectionCharSetIfNone)
         or
         ((TransType = ftMemo) and (PSQLVar^.relname_length>0) and (PSQLVar^.sqlname_length>0) and (GetBlobCharset(@PSQLVar^.relname,@PSQLVar^.sqlname) in [CS_NONE,CS_BINARY])) then
        FieldDefs.Add(PSQLVar^.AliasName, TransType, TransLen, TransPrec, (PSQLVar^.sqltype and 1)=0, False, i+1, CP_NONE)
      else
        AddFieldDef(FieldDefs, i+1, PSQLVar^.AliasName, TransType, TransLen, TransPrec, True, (PSQLVar^.sqltype and 1)=0, False);

      FieldBinding[i] := i;
      end;
    end;
  {$pop}
end;

end.
