"""Build the Japanese guide from its page-oriented Markdown source."""
from pathlib import Path
import re, sys
from xml.sax.saxutils import escape
from reportlab.lib import colors
from reportlab.lib.pagesizes import A4
from reportlab.lib.styles import ParagraphStyle
from reportlab.lib.units import mm
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.platypus import SimpleDocTemplate, Paragraph, Spacer, PageBreak, Image, Table, TableStyle, HRFlowable
root=Path(__file__).resolve().parents[1]
out=root/'output/pdf/FBConsole_UsersGuide_ja_0.3.80.pdf'
out.parent.mkdir(parents=True,exist_ok=True)
for name,file in [('JP','YuGothR.ttc'),('JPB','YuGothB.ttc')]:
 pdfmetrics.registerFont(TTFont(name,'C:/Windows/Fonts/'+file,subfontIndex=0))
ink=colors.HexColor('#202833');blue=colors.HexColor('#1769AA');muted=colors.HexColor('#627286');line=colors.HexColor('#D5DEE8')
styles={
 'body':ParagraphStyle('body',fontName='JP',fontSize=9.5,leading=16.4,spaceAfter=8,textColor=ink,wordWrap='CJK'),
 'small':ParagraphStyle('small',fontName='JP',fontSize=8,leading=12,spaceAfter=8,textColor=muted,wordWrap='CJK'),
 'h1':ParagraphStyle('h1',fontName='JPB',fontSize=19,leading=26,spaceAfter=14,textColor=ink,wordWrap='CJK'),
 'h2':ParagraphStyle('h2',fontName='JPB',fontSize=11.5,leading=18,spaceBefore=8,spaceAfter=6,textColor=ink),
 'title':ParagraphStyle('title',fontName='JPB',fontSize=30,leading=39,spaceAfter=4,textColor=colors.HexColor('#13233F')),
 'table':ParagraphStyle('table',fontName='JP',fontSize=8.3,leading=13,wordWrap='CJK'),
 'toc':ParagraphStyle('toc',fontName='JP',fontSize=9.2,leading=15,spaceAfter=4.5,textColor=ink),
}
def p(s,kind='body'):
 s=escape(s)
 s=re.sub(r'@(\d+) ',lambda m:'<img src="'+str(root/'docs/screenshots/0.3.80/icons'/f'{int(m[1]):02d}.png')+'" width="14" height="14" valign="middle"/> ',s)
 return Paragraph(s,styles[kind])
width=166*mm
def picture(name,caption,max_height=106):
 path=root/'docs/screenshots/0.3.80'/name
 img=Image(str(path));scale=min(width/img.imageWidth,max_height*mm/img.imageHeight,1)
 img.drawWidth=img.imageWidth*scale;img.drawHeight=img.imageHeight*scale
 return [Spacer(1,5),img,Spacer(1,7),p(caption,'small')]
def table(rows):
 t=Table([[p(x,'table') for x in row] for row in rows],colWidths=[48*mm,118*mm],hAlign='LEFT')
 t.setStyle(TableStyle([('GRID',(0,0),(-1,-1),.4,line),('BACKGROUND',(0,0),(0,-1),colors.HexColor('#EEF3F8')),('VALIGN',(0,0),(-1,-1),'TOP'),('LEFTPADDING',(0,0),(-1,-1),7),('RIGHTPADDING',(0,0),(-1,-1),7),('TOPPADDING',(0,0),(-1,-1),5),('BOTTOMPADDING',(0,0),(-1,-1),5)]))
 return t
sections=re.split(r'^# ',(root/'docs/guide-ja.md').read_text(encoding='utf-8'),flags=re.M)[1:]
titles=[s.splitlines()[0] for s in sections]
story=[Spacer(1,21*mm),p('FIREBIRD DATABASE TOOLS','small'),Spacer(1,8*mm),p('FBConsole','title'),p('ユーザーズガイド','title'),Spacer(1,6*mm),p('Firebird 2.1 / 2.5 / 3 / 4 / 5 データベース管理ツール'),Spacer(1,48*mm),HRFlowable(width='100%',thickness=1.4,color=colors.HexColor('#13A6B5')),Spacer(1,8*mm),p('接続・オブジェクト管理・対話型SQL・バックアップ／リストア'),Spacer(1,18*mm),p('バージョン 0.3.80','h2'),p('作成: 164SYSTEMS　/　開発支援: OpenAI Codex','small'),p('2026年11月29日','small'),PageBreak()]
for offset in (0,28):
 story.append(p('目次' if offset==0 else '目次（続き）','h1'))
 for i,title in enumerate(titles[offset:offset+28],offset):
  story.append(p(f'{i+1:02d}　{title}　……　{i+4}','toc'))
 story.append(PageBreak())
for index,section in enumerate(sections):
 lines=section.splitlines();story.append(p(f'{index+1:02d}　'+lines[0],'h1'));rows=[]
 def flush():
  if rows:story.append(table(rows));story.append(Spacer(1,8));rows.clear()
 for text in lines[1:]:
  text=text.strip()
  if not text:continue
  if text.startswith('|'):
   cells=[x.strip() for x in text.strip('|').split('|')];rows.append(cells);continue
  flush()
  match=re.fullmatch(r'!\[([^]]*)\]\(([^)]+)\)',text)
  if match:story.extend(picture(match[2],match[1],70 if section.count('![')>1 else 106));continue
  if text.startswith('## '):story.append(p(text[3:],'h2'))
  elif text.startswith('> '):story.append(p(text[2:],'small'))
  else:story.append(p(text))
 flush()
 if index<len(sections)-1:story.append(PageBreak())
def footer(c,doc):
 if doc.page==1:return
 c.saveState();c.setStrokeColor(line);c.line(22*mm,283*mm,188*mm,283*mm);c.line(22*mm,13*mm,188*mm,13*mm)
 c.setFillColor(muted);c.setFont('JP',7.2);c.drawString(22*mm,286*mm,'FBCONSOLE  /  ユーザーズガイド 0.3.80');c.drawString(22*mm,8*mm,'Firebird 2.1 - 5  /  164SYSTEMS');c.drawRightString(188*mm,8*mm,str(doc.page));c.restoreState()
doc=SimpleDocTemplate(str(out),pagesize=A4,leftMargin=22*mm,rightMargin=22*mm,topMargin=22*mm,bottomMargin=20*mm,title='FBConsole 0.3.80 日本語ユーザーズガイド',author='164SYSTEMS')
doc.build(story,onFirstPage=footer,onLaterPages=footer)
print(out)
