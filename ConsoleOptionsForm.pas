unit ConsoleOptionsForm;
{$mode objfpc}{$H+}{$codepage utf8}
interface
uses Classes,Forms,Controls,StdCtrls,ExtCtrls,ComCtrls,Buttons,Graphics,ColorBox,SynEdit,ConsolePreferences,PreferencesDialog;
type
TConsoleOptionsForm = class(TForm)
  published
    PageControl1: TPageControl;
    TabSheet1: TTabSheet;
    Panel1: TPanel;
    Label1: TLabel;
    ComboBox1: TComboBox;
    GroupBox1: TGroupBox;
    Automatic: TRadioButton;
    Manual: TRadioButton;
    Upper: TCheckBox;
    Button1: TButton;
    FontLabel: TLabel;
    Sample: TLabel;
    Label2: TLabel;
    Button2: TButton;
    Button3: TButton;
    Button4: TButton;
    procedure AcceptClick(Sender:TObject);
    procedure ApplyClick(Sender:TObject);
    procedure ChooseFont(Sender:TObject);
  private
    FUIReady:Boolean;
  Candidate:TConsolePreferences;Validator:TOptionsValidator;IsHighlight,FLoading:Boolean;

  Elements:TListBox;ForegroundBox,BackgroundBox:TColorBox;
  BoldBox,ItalicBox,UnderlineBox,DefaultFG,DefaultBG:TCheckBox;Preview:TSynEdit;
  procedure Changed(Sender:TObject);
  procedure SelectElement(Sender:TObject);

  procedure PaletteClick(Sender:TObject);

  function Commit:Boolean;
  procedure PreviewSettings;
 public
  property OnValidate:TOptionsValidator read Validator write Validator;
  constructor Create(AOwner:TComponent);override;
 end;
implementation

{$R *.lfm}
uses SysUtils, Dialogs, AppTheme;
constructor TConsoleOptionsForm.Create(AOwner:TComponent);
var I:Integer;Swatch:TBitBtn;
begin
  inherited Create(AOwner);LoadPreferences;Candidate:=Preferences;IsHighlight:=False;
  Automatic.Checked:=Candidate.AutoCommit;Manual.Checked:=not Candidate.AutoCommit;Upper.Checked:=Candidate.UpperIdentifiers;
  FUIReady:=True;ApplyModernTheme(Self);
  if IsHighlight then SelectElement(nil)else PreviewSettings;
end;
procedure TConsoleOptionsForm.PreviewSettings;
begin
 if IsHighlight then begin ApplyEditor(Preview,Candidate);FontLabel.Caption:=Candidate.SQLFontName+' / '+IntToStr(Candidate.SQLFontSize);end
 else begin FontLabel.Caption:=Candidate.FontName+' / '+IntToStr(Candidate.FontSize);Sample.Font.Name:=Candidate.FontName;Sample.Font.Size:=Candidate.FontSize;end;
end;
procedure TConsoleOptionsForm.SelectElement(Sender:TObject);
var I:Integer;
begin
 I:=Elements.ItemIndex;if I<0 then Exit;FLoading:=True;
 try with Candidate.Syntax[I] do begin ForegroundBox.Selected:=Foreground;BackgroundBox.Selected:=Background;DefaultFG.Checked:=DefaultForeground;DefaultBG.Checked:=DefaultBackground;BoldBox.Checked:=fsBold in Style;ItalicBox.Checked:=fsItalic in Style;UnderlineBox.Checked:=fsUnderline in Style;end;finally FLoading:=False;end;PreviewSettings;
end;
procedure TConsoleOptionsForm.Changed(Sender:TObject);
var I:Integer;
begin
 if FLoading then Exit;I:=Elements.ItemIndex;if I<0 then Exit;
 with Candidate.Syntax[I] do begin Foreground:=ForegroundBox.Selected;Background:=BackgroundBox.Selected;DefaultForeground:=DefaultFG.Checked;DefaultBackground:=DefaultBG.Checked;Style:=[];if BoldBox.Checked then Include(Style,fsBold);if ItalicBox.Checked then Include(Style,fsItalic);if UnderlineBox.Checked then Include(Style,fsUnderline);end;PreviewSettings;
end;
procedure TConsoleOptionsForm.PaletteClick(Sender:TObject);
begin DefaultFG.Checked:=False;ForegroundBox.Selected:=TComponent(Sender).Tag;Changed(nil);end;
procedure TConsoleOptionsForm.ChooseFont(Sender:TObject);
var D:TFontDialog;
begin
  if not FUIReady then Exit; D:=TFontDialog.Create(Self);try if IsHighlight then begin D.Font.Name:=Candidate.SQLFontName;D.Font.Size:=Candidate.SQLFontSize;end else begin D.Font.Name:=Candidate.FontName;D.Font.Size:=Candidate.FontSize;end;
 if D.Execute then begin if IsHighlight then begin Candidate.SQLFontName:=D.Font.Name;Candidate.SQLFontSize:=D.Font.Size;end else begin Candidate.FontName:=D.Font.Name;Candidate.FontSize:=D.Font.Size;end;PreviewSettings;end;finally D.Free;end;
end;
function TConsoleOptionsForm.Commit:Boolean;
begin Result:=False;if not IsHighlight then begin Candidate.AutoCommit:=Automatic.Checked;Candidate.UpperIdentifiers:=Upper.Checked;end;
 if Assigned(Validator)and not Validator(Candidate)then Exit;
 try StorePreferences(Candidate);RefreshPreferences;PreviewSettings;Result:=True;except on E:Exception do MessageDlg('オプション',E.Message,mtError,[mbOK],0);end;
end;
procedure TConsoleOptionsForm.ApplyClick(Sender:TObject);begin
  if not FUIReady then Exit; Commit;end;
procedure TConsoleOptionsForm.AcceptClick(Sender:TObject);begin
  if not FUIReady then Exit; if Commit then ModalResult:=mrOK;end;

end.
