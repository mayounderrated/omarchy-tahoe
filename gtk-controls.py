import configparser, os, sys
from pathlib import Path
layout=sys.argv[1]
if layout not in ('close,minimize,maximize:', ':minimize,maximize,close'): raise SystemExit(2)
for version in ('3.0','4.0'):
 p=Path(os.environ.get('XDG_CONFIG_HOME',Path.home()/'.config'))/f'gtk-{version}'/'settings.ini'
 c=configparser.ConfigParser(interpolation=None)
 c.read(p)
 if not c.has_section('Settings'): c.add_section('Settings')
 c['Settings']['gtk-decoration-layout']=layout
 p.parent.mkdir(parents=True,exist_ok=True)
 with p.open('w') as f: c.write(f,space_around_delimiters=False)
