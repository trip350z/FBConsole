unit AboutDialog;
{$mode objfpc}{$H+}{$codepage utf8}
interface
uses Classes, Forms, Controls, Graphics, ExtCtrls, StdCtrls;
type
  TAboutForm=class(TForm)
  published
    Banner: TPanel;
    Logo: TImage;
    TitleLabel: TLabel;
    SubtitleLabel: TLabel;
    VersionLabel: TLabel;
    ProductLabel: TLabel;
    AuthorLabel: TLabel;
    CodexLabel: TLabel;
    RuntimeLabel: TLabel;
    NoteLabel: TLabel;
    Footer: TPanel;
    Button: TButton;

  end;

procedure ShowAboutDialog(AOwner:TComponent);

implementation
uses AppTheme;
{$R *.lfm}

{$R assets/AboutLogo.res}
procedure ShowAboutDialog(AOwner:TComponent);
var D:TAboutForm;LogoStream:TResourceStream;
begin
  D:=TAboutForm.Create(AOwner);
  try
    D.Icon.Assign(Application.Icon);
    if D.Logo.Picture.Graphic=nil then begin
      LogoStream:=TResourceStream.Create(HInstance,'ABOUT_LOGO',PChar(10));
      try D.Logo.Picture.PNG.LoadFromStream(LogoStream);finally LogoStream.Free;end;
    end;
    ApplyModernTheme(D);D.TitleLabel.Font.Size:=25;D.TitleLabel.Font.Style:=[fsBold];
    D.TitleLabel.Font.Color:=RGBToColor(29,91,164);D.VersionLabel.Font.Style:=[fsBold];D.ShowModal;
  finally D.Free;end;
end;

end.
