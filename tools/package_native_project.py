"""Package the standard Lazarus project without changing its version or legacy files."""
from pathlib import Path
import shutil,zipfile,tarfile,hashlib
root=Path(__file__).resolve().parents[1];out=root/'output'
win=out/'FBConsole-native-forms-win64';linux=out/'FBConsole-native-forms-linux-x86_64-qt6'
for directory in (win,linux):
 directory.mkdir(exist_ok=True)
 shutil.copy2(root/'docs/FBConsole_UsersGuide_ja_0.3.80.pdf',directory/'FBConsole_UsersGuide_ja_0.3.80.pdf')
 shutil.copy2(root/'docs/compatibility-0.3.80.md',directory/'VALIDATION.md')
 shutil.copytree(root/'third_party',directory/'third_party',dirs_exist_ok=True)
 (directory/'README.txt').write_text('FBConsole 0.3.80 - Lazarus標準フォーム版\n'
  '作成: 164SYSTEMS / 開発支援: OpenAI Codex\n\n'
  'Windows: FBConsole.exeを起動し、64ビットfbclient.dllを指定します。\n'
  'Linux: chmod +x FBConsole-0.3.80; ./FBConsole-0.3.80\n'
  'Qt6、libQt6Pas.so.6とFirebirdクライアントが必要です。\n'
  '設定は実行フォルダーのconfigへ保存します。書き込み権限が必要です。\n'
  '個人の接続設定やパスワードは含みません。\n',encoding='utf-8')
shutil.copy2(root/'bin/FBConsole-0.3.80.exe',win/'FBConsole.exe')
shutil.copy2(root/'assets/FBConsole-linux.ico',linux/'FBConsole.ico')
winzip=out/(win.name+'.zip')
with zipfile.ZipFile(winzip,'w',zipfile.ZIP_DEFLATED)as z:
 for p in sorted(win.rglob('*')):
  if p.is_file():z.write(p,p.relative_to(out))
linarchive=out/(linux.name+'.tar.gz')
with tarfile.open(linarchive,'w:gz')as z:
 for p in sorted(linux.rglob('*')):
  if p.is_file():
   info=z.gettarinfo(str(p),str(p.relative_to(out)));info.mode=0o755 if p.name=='FBConsole-0.3.80'else 0o644
   with p.open('rb')as stream:z.addfile(info,stream)
sourcezip=out/'FBConsole-native-forms-source.zip'
with zipfile.ZipFile(sourcezip,'w',zipfile.ZIP_DEFLATED)as z:
 prefix='FBConsole/'
 # The active project's source files and ordinary resource pairs, without caches,
 # credentials, Rust experiments, or the former parallel layout implementation.
 for pattern in ('*.pas','*.lfm','*.lpr','*.lpi','*.rc','*.res','*.sh','*.ps1'):
  for p in sorted(root.glob(pattern)):
   if p.name not in ('FormLayouts.pas','DesignExport.pas'):z.write(p,prefix+p.name)
 for name in ('README.md','connections.example.ini','FBConsole.setupbuilder.ini'):
  z.write(root/name,prefix+name)
 for folder in ('assets','third_party','docs','tests','tools'):
  for p in sorted((root/folder).rglob('*')):
   if not p.is_file():continue
   relative=p.relative_to(root)
   if any(x in ('__pycache__','lib')for x in relative.parts):continue
   if p.suffix in ('.exe','.o','.ppu','.pyc','.fdb','.fbk','.lps'):continue
   if p.name in ('update_form_resources.py','package_local.py'):continue
   if folder=='tests'and p.suffix not in('.lpr','.lpi','.inc'):continue
   z.write(p,prefix+str(relative))
 z.write(root/'forms/README.md',prefix+'forms/README.md')
files=[sourcezip,winzip,linarchive]
(out/'SHA256SUMS-native-forms.txt').write_text(''.join(hashlib.sha256(p.read_bytes()).hexdigest()+'  '+p.name+'\n'for p in files))
for p in files:print(p.name,p.stat().st_size)
