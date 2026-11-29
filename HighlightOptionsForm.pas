unit HighlightOptionsForm;
{$mode objfpc}{$H+}{$codepage utf8}
interface
uses Classes,Forms,Controls,StdCtrls,ExtCtrls,ComCtrls,Buttons,Graphics,ColorBox,SynEdit,ConsolePreferences,PreferencesDialog;
type
THighlightOptionsForm = class(TForm)
  published
    Label1: TLabel;
    Elements: TListBox;
    Label2: TLabel;
    BitBtn1: TBitBtn;
    BitBtn2: TBitBtn;
    BitBtn3: TBitBtn;
    BitBtn4: TBitBtn;
    BitBtn5: TBitBtn;
    BitBtn6: TBitBtn;
    BitBtn7: TBitBtn;
    BitBtn8: TBitBtn;
    BitBtn9: TBitBtn;
    BitBtn10: TBitBtn;
    BitBtn11: TBitBtn;
    BitBtn12: TBitBtn;
    BitBtn13: TBitBtn;
    BitBtn14: TBitBtn;
    BitBtn15: TBitBtn;
    BitBtn16: TBitBtn;
    GroupBox1: TGroupBox;
    BoldBox: TCheckBox;
    ItalicBox: TCheckBox;
    UnderlineBox: TCheckBox;
    DefaultFG: TCheckBox;
    DefaultBG: TCheckBox;
    ForegroundBox: TColorBox;
    Label3: TLabel;
    BackgroundBox: TColorBox;
    Button1: TButton;
    FontLabel: TLabel;
    Preview: TSynEdit;
    Button2: TButton;
    Button3: TButton;
    Button4: TButton;
    procedure AcceptClick(Sender:TObject);
    procedure ApplyClick(Sender:TObject);
    procedure Changed(Sender:TObject);
    procedure ChooseFont(Sender:TObject);
    procedure PaletteClick(Sender:TObject);
    procedure SelectElement(Sender:TObject);
  private
    FUIReady:Boolean;
  Candidate:TConsolePreferences;Validator:TOptionsValidator;IsHighlight,FLoading:Boolean;
  Automatic,Manual:TRadioButton;Upper:TCheckBox;    Sample: TLabel;

  function Commit:Boolean;
  procedure PreviewSettings;
 public
  property OnValidate:TOptionsValidator read Validator write Validator;
  constructor Create(AOwner:TComponent);override;
 end;
implementation

{$R *.lfm}
uses SysUtils, Dialogs, AppTheme;
constructor THighlightOptionsForm.Create(AOwner:TComponent);
var I:Integer;Swatch:TBitBtn;
begin
  inherited Create(AOwner);LoadPreferences;Candidate:=Preferences;IsHighlight:=True;
  Elements.Items.Clear;for I:=0 to SyntaxCount-1 do Elements.Items.Add(SyntaxNames[I]);Elements.ItemIndex:=0;
  Preview.Lines.Text:='-- SQL preview'+LineEnding+'Select * from employee'+LineEnding+'where'+LineEnding+'  emp_no > 50 and name = ''Firebird'';';
  for I:=0 to ComponentCount-1 do if Components[I]is TBitBtn then begin
    Swatch:=TBitBtn(Components[I]);if Swatch.Glyph.Empty then begin
      Swatch.Glyph.SetSize(22,22);Swatch.Glyph.Canvas.Brush.Color:=Swatch.Tag;
      Swatch.Glyph.Canvas.FillRect(Rect(0,0,22,22));end;
  end;
  FUIReady:=True;ApplyModernTheme(Self);
  if IsHighlight then SelectElement(nil)else PreviewSettings;
end;
procedure THighlightOptionsForm.PreviewSettings;
begin
 if IsHighlight then begin ApplyEditor(Preview,Candidate);FontLabel.Caption:=Candidate.SQLFontName+' / '+IntToStr(Candidate.SQLFontSize);end
 else begin FontLabel.Caption:=Candidate.FontName+' / '+IntToStr(Candidate.FontSize);Sample.Font.Name:=Candidate.FontName;Sample.Font.Size:=Candidate.FontSize;end;
end;
procedure THighlightOptionsForm.SelectElement(Sender:TObject);
var I:Integer;
begin
  if not FUIReady then Exit;
 I:=Elements.ItemIndex;if I<0 then Exit;FLoading:=True;
 try with Candidate.Syntax[I] do begin ForegroundBox.Selected:=Foreground;BackgroundBox.Selected:=Background;DefaultFG.Checked:=DefaultForeground;DefaultBG.Checked:=DefaultBackground;BoldBox.Checked:=fsBold in Style;ItalicBox.Checked:=fsItalic in Style;UnderlineBox.Checked:=fsUnderline in Style;end;finally FLoading:=False;end;PreviewSettings;
end;
procedure THighlightOptionsForm.Changed(Sender:TObject);
var I:Integer;
begin
  if not FUIReady then Exit;
 if FLoading then Exit;I:=Elements.ItemIndex;if I<0 then Exit;
 with Candidate.Syntax[I] do begin Foreground:=ForegroundBox.Selected;Background:=BackgroundBox.Selected;DefaultForeground:=DefaultFG.Checked;DefaultBackground:=DefaultBG.Checked;Style:=[];if BoldBox.Checked then Include(Style,fsBold);if ItalicBox.Checked then Include(Style,fsItalic);if UnderlineBox.Checked then Include(Style,fsUnderline);end;PreviewSettings;
end;
procedure THighlightOptionsForm.PaletteClick(Sender:TObject);
begin
  if not FUIReady then Exit; DefaultFG.Checked:=False;ForegroundBox.Selected:=TComponent(Sender).Tag;Changed(nil);end;
procedure THighlightOptionsForm.ChooseFont(Sender:TObject);
var D:TFontDialog;
begin
  if not FUIReady then Exit; D:=TFontDialog.Create(Self);try if IsHighlight then begin D.Font.Name:=Candidate.SQLFontName;D.Font.Size:=Candidate.SQLFontSize;end else begin D.Font.Name:=Candidate.FontName;D.Font.Size:=Candidate.FontSize;end;
 if D.Execute then begin if IsHighlight then begin Candidate.SQLFontName:=D.Font.Name;Candidate.SQLFontSize:=D.Font.Size;end else begin Candidate.FontName:=D.Font.Name;Candidate.FontSize:=D.Font.Size;end;PreviewSettings;end;finally D.Free;end;
end;
function THighlightOptionsForm.Commit:Boolean;
begin Result:=False;if not IsHighlight then begin Candidate.AutoCommit:=Automatic.Checked;Candidate.UpperIdentifiers:=Upper.Checked;end;
 if Assigned(Validator)and not Validator(Candidate)then Exit;
 try StorePreferences(Candidate);RefreshPreferences;PreviewSettings;Result:=True;except on E:Exception do MessageDlg('オプション',E.Message,mtError,[mbOK],0);end;
end;
procedure THighlightOptionsForm.ApplyClick(Sender:TObject);begin
  if not FUIReady then Exit; Commit;end;
procedure THighlightOptionsForm.AcceptClick(Sender:TObject);begin
  if not FUIReady then Exit; if Commit then ModalResult:=mrOK;end;

end.
