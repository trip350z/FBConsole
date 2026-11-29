unit RecordWindow;
{$mode objfpc}{$H+}{$codepage utf8}
interface
uses Classes,Forms,Controls,StdCtrls,ExtCtrls,DBCtrls,DB;
type TRecordEditorForm=class(TForm)
  published
    RecordFields:TScrollBox;
    RecordClose:TButton;
end;
procedure ShowRecordWindow(Owner:TComponent;Source:TDataSource;CanEdit:Boolean;const TableName:string);
implementation
uses AppTheme;
{$R *.lfm}
procedure ShowRecordWindow(Owner:TComponent;Source:TDataSource;CanEdit:Boolean;const TableName:string);
var D:TRecordEditorForm;L:TLabel;E:TDBEdit;K,Y:Integer;
begin
  if(Source=nil)or(Source.DataSet=nil)or not Source.DataSet.Active or Source.DataSet.IsEmpty then Exit;
  D:=TRecordEditorForm.Create(Owner);
  try
    D.Caption:='フォーム表示 - '+TableName;Y:=12;
    // Record fields are data-dependent, like DBGrid columns; the surrounding form is designed in LFM.
    for K:=0 to Source.DataSet.FieldCount-1 do begin
      L:=TLabel.Create(D);L.Parent:=D.RecordFields;L.SetBounds(12,Y,480,20);L.Caption:=Source.DataSet.Fields[K].FieldName;
      E:=TDBEdit.Create(D);E.Parent:=D.RecordFields;E.SetBounds(12,Y+22,480,26);E.DataSource:=Source;E.DataField:=Source.DataSet.Fields[K].FieldName;
      E.ReadOnly:=not CanEdit or Source.DataSet.Fields[K].ReadOnly;Inc(Y,64);
    end;
    ApplyModernTheme(D);D.ShowModal;
  finally D.Free;end;
end;
end.
