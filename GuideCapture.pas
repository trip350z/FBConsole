unit GuideCapture;
{$mode objfpc}{$H+}{$codepage utf8}
interface
uses Classes,Forms,ComCtrls;
procedure BeginGuideCapture(const Directory:string);
procedure EndGuideCapture;
procedure ExpectGuideDialog(const FileName:string;AllTabs:Boolean=False);
procedure CaptureGuideForm(Form:TCustomForm;const FileName:string);
function GuidePageControl(Form:TCustomForm;PageCount:Integer):TPageControl;
implementation
uses SysUtils,Controls,ExtCtrls,StdCtrls,Graphics{$IFDEF WINDOWS},Windows{$ENDIF};
{$IFDEF WINDOWS}
function PrintWindow(Window:HWND;DC:HDC;Flags:UINT):BOOL;stdcall;external 'user32.dll';
{$ENDIF}
type
 TGuideCamera=class
  Directory,NextName:string;
  AllTabs:Boolean;
  Timer:TTimer;
  PreviousModal:TNotifyEvent;
  procedure ModalBegin(Sender:TObject);
  procedure Photograph(Sender:TObject);
 end;
var Camera:TGuideCamera;
function GuidePageControl(Form:TCustomForm;PageCount:Integer):TPageControl;
var I:Integer;
begin
 Result:=nil;for I:=0 to Form.ComponentCount-1 do if Form.Components[I]is TPageControl then
  if TPageControl(Form.Components[I]).PageCount=PageCount then Exit(TPageControl(Form.Components[I]));
end;
procedure CaptureGuideForm(Form:TCustomForm;const FileName:string);
var Bitmap:Graphics.TBitmap;PNG:TPortableNetworkGraphic;{$IFDEF WINDOWS}DC:HDC;{$ENDIF}
begin
 if Camera=nil then raise Exception.Create('Guide camera is not active');
 Form.Show;Form.BringToFront;Form.Repaint;Application.ProcessMessages;Sleep(100);Application.ProcessMessages;
 {$IFDEF WINDOWS}
 Bitmap:=Graphics.TBitmap.Create;Bitmap.SetSize(Form.ClientWidth,Form.ClientHeight);
 Bitmap.Canvas.Brush.Color:=clWhite;Bitmap.Canvas.FillRect(0,0,Bitmap.Width,Bitmap.Height);DC:=GetDC(Form.Handle);
 try PrintWindow(Form.Handle,Bitmap.Canvas.Handle,1);finally ReleaseDC(Form.Handle,DC);end;
 {$ELSE}Bitmap:=Form.GetFormImage;{$ENDIF}
 PNG:=TPortableNetworkGraphic.Create;
 try PNG.Assign(Bitmap);PNG.SaveToFile(IncludeTrailingPathDelimiter(Camera.Directory)+FileName+'.png');
 finally PNG.Free;Bitmap.Free;end;
end;
procedure TGuideCamera.ModalBegin(Sender:TObject);
begin
 if Assigned(PreviousModal)then PreviousModal(Sender);
 Timer.Enabled:=True;
end;
procedure TGuideCamera.Photograph(Sender:TObject);
var Form:TCustomForm;I:Integer;Pages:TPageControl;Waiting:Boolean;
begin
 Timer.Enabled:=False;Form:=Screen.ActiveCustomForm;
 if(Form=nil)or not Form.Visible or not(fsModal in Form.FormState)then begin Timer.Enabled:=True;Exit;end;
 if Form.ClassName='TProgressForm'then begin
  Waiting:=False;
  for I:=0 to Form.ComponentCount-1 do if Form.Components[I]is TButton then
   if TButton(Form.Components[I]).Caption='閉じる'then Waiting:=not TButton(Form.Components[I]).Enabled;
  if Waiting then begin Timer.Enabled:=True;Exit;end;
 end;
 if NextName=''then NextName:=Form.ClassName;
 if AllTabs then begin
  Pages:=GuidePageControl(Form,3);
  if Pages<>nil then for I:=0 to Pages.PageCount-1 do begin Pages.ActivePageIndex:=I;CaptureGuideForm(Form,NextName+'-'+IntToStr(I));end
  else CaptureGuideForm(Form,NextName);
 end else CaptureGuideForm(Form,NextName);
 NextName:='';AllTabs:=False;Form.ModalResult:=mrCancel;
end;
procedure BeginGuideCapture(const Directory:string);
begin
 ForceDirectories(Directory);Camera:=TGuideCamera.Create;Camera.Directory:=Directory;
 Camera.PreviousModal:=Application.OnModalBegin;Application.OnModalBegin:=@Camera.ModalBegin;
 Camera.Timer:=TTimer.Create(nil);Camera.Timer.Enabled:=False;Camera.Timer.Interval:=100;Camera.Timer.OnTimer:=@Camera.Photograph;
end;
procedure EndGuideCapture;
begin
 if Camera=nil then Exit;Application.OnModalBegin:=Camera.PreviousModal;Camera.Timer.Free;Camera.Free;Camera:=nil;
end;
procedure ExpectGuideDialog(const FileName:string;AllTabs:Boolean);
begin Camera.NextName:=FileName;Camera.AllTabs:=AllTabs;end;
end.
