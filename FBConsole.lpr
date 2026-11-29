program FBConsole;

{$mode objfpc}{$H+}
{$IFDEF WINDOWS}{$APPTYPE GUI}{$ENDIF}
{$IFDEF WINDOWS}{$R FBConsole.res}{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  LinuxDisplay,
  Interfaces, Forms, SysUtils, MainForm, ConsoleHostForm, Graphics, PreferencesDialog;

var SmokeDiagnostic:TextFile;

procedure SaveMainWindow(const FileName: string);
var

  Bitmap: TBitmap;
  Picture: TPortableNetworkGraphic;

begin
  if FileExists(FileName) then raise Exception.Create('Output file already exists');
  Application.ProcessMessages;
  ConsoleHost.Update;

  Bitmap := ConsoleHost.GetFormImage;
  Picture := TPortableNetworkGraphic.Create;
  try
    Picture.Assign(Bitmap);
    Picture.SaveToFile(FileName);
  finally
    Picture.Free;
    Bitmap.Free;
  end;
end;

function StableApplicationName:string;
begin
  Result:='FBConsole';
end;

begin
  OnGetApplicationName:=@StableApplicationName;
  RequireDerivedFormResource := True;
  Application.Initialize;
  Application.Title := 'FBConsole';
  {$IFDEF WINDOWS}
  Application.Icon.LoadFromResourceName(HInstance, 'MAINICON');
  {$ELSE}
  if FileExists(ExtractFilePath(ParamStr(0))+'FBConsole.ico') then
    Application.Icon.LoadFromFile(ExtractFilePath(ParamStr(0))+'FBConsole.ico');
  {$ENDIF}

  if (ParamCount=2) and ((ParamStr(1)='--capture-options') or (ParamStr(1)='--capture-highlights')) then begin CapturePreferenceDialog(ParamStr(1)='--capture-highlights',ExpandFileName(ParamStr(2)));Exit;end;
  if (ParamCount = 4) and (ParamStr(1) = '--smoke-test') then
  begin
    try
      Application.CreateForm(TConsoleForm,ConsoleForm);
      ConsoleForm.RunSmokeTest(ParamStr(2), ParamStr(3), ParamStr(4));
    except
      on E: Exception do
      begin
        AssignFile(SmokeDiagnostic,ParamStr(4)+'.error');Rewrite(SmokeDiagnostic);
        WriteLn(SmokeDiagnostic,E.ClassName,': ',E.Message);CloseFile(SmokeDiagnostic);
        {$I-}WriteLn(StdErr, E.Message);{$I+}
        if IOResult<>0 then begin end;
        Halt(1);
      end;
    end;
    ConsoleForm.Free;
    Exit;
  end;
  try
  Application.CreateForm(TConsoleHost,ConsoleHost);
  ConsoleForm:=ConsoleHost.AddSession;
  ConsoleHost.Show;
  except on E:Exception do begin
    if (ParamCount=4)and(ParamStr(1)='--guide-capture')then begin
      AssignFile(SmokeDiagnostic,IncludeTrailingPathDelimiter(ParamStr(4))+'capture.error');Rewrite(SmokeDiagnostic);
      WriteLn(SmokeDiagnostic,E.ClassName,': ',E.Message);CloseFile(SmokeDiagnostic);Halt(1);
    end;
    raise;
  end;end;
  {$IFDEF MULTIDB_TEST}
  try ConsoleHost.CheckTwoDatabases; except on E:Exception do begin AssignFile(Output,ParamStr(4)); Rewrite(Output); WriteLn(E.ClassName,' ',E.Message); CloseFile(Output); Halt(1);end;end;
  AssignFile(SmokeDiagnostic,ParamStr(4));Rewrite(SmokeDiagnostic);
  WriteLn(SmokeDiagnostic,'PASS: two connections, tree switching, SQL input, close/reopen and independent transactions');CloseFile(SmokeDiagnostic);
  Exit;
  {$ENDIF}
  if (ParamCount=4) and (ParamStr(1)='--guide-capture')then begin
    try ConsoleForm.RunGuideCapture(ParamStr(2),ParamStr(3),ParamStr(4));
    except on E:Exception do begin AssignFile(SmokeDiagnostic,IncludeTrailingPathDelimiter(ParamStr(4))+'capture.error');Rewrite(SmokeDiagnostic);WriteLn(SmokeDiagnostic,E.ClassName,': ',E.Message);CloseFile(SmokeDiagnostic);Halt(1);end;end;
    Exit;
  end;
  if (ParamCount=2) and (ParamStr(1)='--connect-profile') then
    ConsoleForm.OpenRegisteredSession(ParamStr(2));
  if (ParamCount=2) and (ParamStr(1)='--capture-main') then
  begin
    SaveMainWindow(ExpandFileName(ParamStr(2)));
    Exit;
  end;
  Application.Run;
end.

