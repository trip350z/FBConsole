program DesignerLayoutsTest;
{$mode objfpc}{$H+}
uses Interfaces,Forms,Classes,SysUtils,MainForm,ConnectionDialog,LoginDialog,TableWindow,InspectorWindow,ServiceWindow,MetadataWindow,DatabaseCreateDialog,ServerPropertiesDialog,ServerRegisterDialog,UserInfoDialog,DatabasePropertiesDialog,AboutDialog,BlobViewer,ConsoleHostForm,SQLWindow,RecordWindow,BackupDialog,RestoreDialog,ConsoleOptionsForm,HighlightOptionsForm;
var F:TForm;I,Total:Integer;Field:Pointer;
procedure CheckForm(C:TFormClass);
begin F:=C.Create(nil);try if F.ComponentCount=0 then raise Exception.Create(C.ClassName+' empty');Total:=0;for I:=0 to F.ComponentCount-1 do begin Field:=F.FieldAddress(F.Components[I].Name);if Field<>nil then begin if TObject(PPointer(Field)^)<>F.Components[I] then raise Exception.Create('Field binding mismatch');Inc(Total);end;end;if Total=0 then raise Exception.Create('No published components');WriteLn(C.ClassName,': ',Total,' LFM component fields');finally F.Free;end;end;
begin RequireDerivedFormResource:=True;Application.Initialize;
CheckForm(TConsoleForm);
CheckForm(TConnectionDialog);
CheckForm(TLoginForm);
CheckForm(TTableWindow);
CheckForm(TSnapshotForm);
CheckForm(TProgressForm);
CheckForm(TMetadataForm);
CheckForm(TDatabaseCreateForm);
CheckForm(TServerPropertiesForm);
CheckForm(TServerRegisterDialog);
CheckForm(TUserInfoForm);
CheckForm(TDatabasePropertiesForm);
CheckForm(TAboutForm);
CheckForm(TBlobViewerForm);
CheckForm(TConsoleHost);
CheckForm(TSQLForm);
CheckForm(TRecordEditorForm);
CheckForm(TBackupForm);
CheckForm(TRestoreForm);
CheckForm(TConsoleOptionsForm);
CheckForm(THighlightOptionsForm);
end.
