program GuideCaptureTest;
{$mode objfpc}{$H+}
uses Interfaces,Forms,Classes,SysUtils,MainForm,ConsoleHostForm;
var Arguments:TStringList;
begin
 RequireDerivedFormResource:=True;Application.Initialize;
 Arguments:=TStringList.Create;
 try
  Arguments.LoadFromFile(ExtractFilePath(ParamStr(0))+'capture-arguments.txt');
  Application.CreateForm(TConsoleHost,ConsoleHost);ConsoleForm:=ConsoleHost.AddSession;ConsoleHost.Show;
  ConsoleForm.RunGuideCapture(Arguments[0],Arguments[1],Arguments[2]);
 finally Arguments.Free;end;
end.
