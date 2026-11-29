unit PreferencesDialog;
{$mode objfpc}{$H+}{$codepage utf8}
interface
uses Classes,Forms,ConsolePreferences;
type TOptionsValidator=function(const Value:TConsolePreferences):Boolean of object;
procedure ShowConsoleOptions(Owner:TComponent;Validate:TOptionsValidator);
procedure ShowHighlightOptions(Owner:TComponent);
procedure CapturePreferenceDialog(Highlight:Boolean;const Path:string);
implementation
uses Controls, Graphics, ConsoleOptionsForm, HighlightOptionsForm;
procedure ShowConsoleOptions(Owner:TComponent;Validate:TOptionsValidator);
var D:TConsoleOptionsForm;
begin D:=TConsoleOptionsForm.Create(Owner);try D.OnValidate:=Validate;D.ShowModal;finally D.Free;end;end;
procedure ShowHighlightOptions(Owner:TComponent);
var D:THighlightOptionsForm;
begin D:=THighlightOptionsForm.Create(Owner);try D.ShowModal;finally D.Free;end;end;
procedure CapturePreferenceDialog(Highlight:Boolean;const Path:string);
var D:TForm;Bitmap:TBitmap;PNG:TPortableNetworkGraphic;
begin
 if Highlight then D:=THighlightOptionsForm.Create(nil)else D:=TConsoleOptionsForm.Create(nil);
 try D.Show;Application.ProcessMessages;D.Update;Bitmap:=D.GetFormImage;PNG:=TPortableNetworkGraphic.Create;
   try PNG.Assign(Bitmap);PNG.SaveToFile(Path);finally PNG.Free;Bitmap.Free;end;
 finally D.Free;end;
end;
end.
