unit InspectorWindow;
{$mode objfpc}{$H+}{$codepage utf8}
interface
uses Classes,SysUtils,Forms,Controls,Grids,ComCtrls,DB,SQLDB,IBConnection;
procedure ShowQuerySnapshot(AOwner:TComponent;Connection:TIBConnection;const Title,SQL:string);
type
  TSnapshotForm = class(TForm)
  published
    Status: TStatusBar;
    G: TStringGrid;
    procedure Closed(Sender:TObject;var CloseAction:TCloseAction);
  private
    FUIReady:Boolean;


end;

implementation

{$R *.lfm}
uses AppTheme;

procedure TSnapshotForm.Closed(Sender:TObject;var CloseAction:TCloseAction);
begin
  if not FUIReady then Exit; CloseAction:=caFree;end;
procedure ShowQuerySnapshot(AOwner:TComponent;Connection:TIBConnection;const Title,SQL:string);
var D:TSnapshotForm;G:TStringGrid;Status:TStatusBar;Q:TSQLQuery;T:TSQLTransaction;R,C:Integer;
begin
  D:=TSnapshotForm.Create(AOwner);Q:=TSQLQuery.Create(nil);T:=TSQLTransaction.Create(nil);
  try
   try
    D.OnClose:=@D.Closed;
    D.Caption:=Title;D.FUIReady:=True;
    Status:=D.Status;Status.SimpleText:=Connection.DatabaseName;G:=D.G;
    T.Database:=Connection;Q.Database:=Connection;Q.Transaction:=T;Q.SQL.Text:=SQL;Q.Open;
    G.ColCount:=Q.FieldCount;
    for C:=0 to Q.FieldCount-1 do G.Cells[C,0]:=Q.Fields[C].FieldName;
    R:=1;
    while not Q.EOF do begin
      G.RowCount:=R+1;
      for C:=0 to Q.FieldCount-1 do if Q.Fields[C].IsNull then G.Cells[C,R]:='<NULL>' else G.Cells[C,R]:=Q.Fields[C].AsString;
      Q.Next;Inc(R);
    end;
    Q.Close;T.Rollback;
    ApplyModernTheme(D);
    D.Show;
   except D.Free;raise;end;
  finally Q.Free;if T.Active then T.Rollback;T.Free;end;
end;
end.
