unit BackupRestoreDialog;

{$mode objfpc}{$H+}{$codepage utf8}

interface

uses Classes, FirebirdServices;

function ExecuteBackupRestoreDialog(AOwner:TComponent; Operation:TServiceOperation;
  const ServerName:string; var DatabasePath:string; BackupFiles:TStrings;
  var Options:TServiceOptions):Boolean;

implementation
uses SysUtils, Forms, Controls, StdCtrls, Grids, BackupDialog, RestoreDialog;
function ExecuteBackupRestoreDialog(AOwner:TComponent;Operation:TServiceOperation;const ServerName:string;
  var DatabasePath:string;BackupFiles:TStrings;var Options:TServiceOptions):Boolean;
var D:TForm;Files:TStrings;Grid:TStringGrid;PathEdit:TEdit;I:Integer;S:string;
begin
 if Operation=soBackup then D:=TBackupForm.CreateDialog(AOwner,Operation,ServerName,DatabasePath,BackupFiles)
 else D:=TRestoreForm.CreateDialog(AOwner,Operation,ServerName,DatabasePath,BackupFiles);
 try
  Result:=D.ShowModal=mrOK;if not Result then Exit;
  if D is TBackupForm then begin Grid:=TBackupForm(D).FFiles;PathEdit:=TBackupForm(D).FDatabase;TBackupForm(D).ReadOptions(Options);end
  else begin Grid:=TRestoreForm(D).FFiles;PathEdit:=TRestoreForm(D).FDatabase;TRestoreForm(D).ReadOptions(Options);end;
  DatabasePath:=Trim(PathEdit.Text);BackupFiles.Clear;
  for I:=1 to Grid.RowCount-1 do begin S:=Trim(Grid.Cells[0,I]);if S<>''then BackupFiles.Add(S);end;
 finally D.Free;end;
end;
end.
