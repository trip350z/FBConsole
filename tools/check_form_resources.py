"""Check conventional Lazarus form pairs and their published components/events."""
from pathlib import Path
import re,xml.etree.ElementTree as ET
root=Path(__file__).resolve().parents[1]
units=ET.parse(root/'FBConsole.lpi').getroot().find('ProjectOptions/Units')
count=0
for unit in units:
 if unit.find('HasResources')is None:continue
 path=root/unit.find('Filename').get('Value');lfm=path.with_suffix('.lfm')
 source=path.read_text(encoding='utf-8-sig');text=lfm.read_text(encoding='utf-8-sig')
 name,kind=re.search(r'^object (\w+): (\w+)',text).groups()
 assert re.search(r'\b'+kind+r'\s*=\s*class\(TForm\)',source),path
 assert '{$R *.lfm}'in source,path
 assert unit.find('ComponentName').get('Value')==name,path
 interface=source.split('implementation',1)[0]
 for component,typ in re.findall(r'^\s+object (\w+): (\w+)',text,re.M):
  assert re.search(r'\b'+component+r'\s*:\s*'+typ+r'\s*;',interface),(path,component)
 for event in re.findall(r'^\s+On\w+ = (\w+)',text,re.M):
  assert re.search(r'\bprocedure '+event+r'\b',interface),(path,event)
 assert 'CreateNew('not in source,path
 count+=1;print(lfm.name,kind)
assert count==21,count
print('PASS: 21 standard Lazarus form resources, component fields and event declarations')
