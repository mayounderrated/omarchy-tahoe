#!/usr/bin/env python3
import json, subprocess, sys, os
from pathlib import Path
p=Path.home()/'.config/omarchy/tahoe-lock.json'
def read():
 try:
  if p.stat().st_size>16384: return {}
  c=json.loads(p.read_text()); return c if isinstance(c,dict) else {}
 except (OSError,ValueError): return {}
c=read()
if sys.argv[1:] == ['avatar']:
 subprocess.run(['omarchy-shell','lock','pickAvatar'],check=True)
 raise SystemExit
if sys.argv[1:] == ['preview']:
 subprocess.run(['omarchy-shell','lock','previewDesign','my-tahoe'],check=True)
 raise SystemExit
wallpapers=['Desktop wallpaper']
wallpaper_dir=Path.home()/'.config/omarchy/backgrounds/tahoe'
for label,name in [('Tahoe Light','tahoe-light.jpg'),('Tahoe Dark','tahoe-dark.jpg')]:
 if (wallpaper_dir/name).is_file():wallpapers.append(label)
args=['zenity' ,'--forms','--title=Tahoe Lock Screen','--text=Customize your lock screen. Blank name keeps the current name.','--separator=\x1f','--add-entry=Profile name','--add-combo=Clock format','--combo-values=12-hour|24-hour','--add-combo=Clock size','--combo-values=Medium|Small|Large','--add-combo=Clock weight','--combo-values=Bold|Light','--add-combo=Profile picture size','--combo-values=Medium|Small|Large','--add-combo=Wallpaper','--combo-values='+'|'.join(wallpapers),'--add-combo=Wallpaper dimming','--combo-values=Subtle|None|Dim','--add-combo=Clock material','--combo-values=Liquid Glass|Solid']
# Put current selections first so reopening settings preserves their values.
selected = [
 ('clockFormat', {'h:mm':'12-hour','HH:mm':'24-hour'}),
 ('clockScale', {1:'Medium',0.8:'Small',1.2:'Large'}),
 ('clockWeight', {'bold':'Bold','light':'Light'}),
 ('avatarSize', {72:'Medium',56:'Small',96:'Large'}),
 ('wallpaper', {'light':'Tahoe Light','dark':'Tahoe Dark','desktop':'Desktop wallpaper'}),
 ('dim', {0.08:'Subtle',0:'None',0.25:'Dim'}),
 ('clockMaterial', {'glass':'Liquid Glass','solid':'Solid'})]
combo=0
for i,arg in enumerate(args):
 if arg.startswith('--combo-values='):
  key,labels=selected[combo]; combo+=1
  choices=arg.split('=',1)[1].split('|'); current=labels.get(c.get(key))
  if current in choices: choices.remove(current); choices.insert(0,current)
  args[i]='--combo-values='+'|'.join(choices)
r=subprocess.run(args,text=True,capture_output=True)
if r.returncode: raise SystemExit(0)
parts=r.stdout.rstrip('\n').split('\x1f')
if len(parts)!=8: raise SystemExit('Invalid settings response')
name,clock,size,weight,avatar,wall,dim,material=parts
if name.strip(): c['displayName']=name.strip()[:60]
for key,value,choices in [('clockFormat',clock,{'12-hour':'h:mm','24-hour':'HH:mm'}),('clockScale',size,{'Medium':1,'Small':0.8,'Large':1.2}),('clockWeight',weight,{'Bold':'bold','Light':'light'}),('avatarSize',avatar,{'Medium':72,'Small':56,'Large':96}),('wallpaper',wall,{'Tahoe Light':'light','Tahoe Dark':'dark','Desktop wallpaper':'desktop'}),('dim',dim,{'Subtle':0.08,'None':0,'Dim':0.25}),('clockMaterial',material,{'Liquid Glass':'glass','Solid':'solid'})]:
 if value in choices: c[key]=choices[value]
p.parent.mkdir(parents=True,exist_ok=True)
temporary=p.with_suffix('.json.tmp'); temporary.write_text(json.dumps(c,indent=2)+'\n'); os.replace(temporary,p)
subprocess.run(['omarchy-shell','lock','previewDesign','my-tahoe'],check=True)
