#!/usr/bin/env python3
"""Restore the local backup created by setup.py."""
import argparse,json,shutil,subprocess
from pathlib import Path
p=argparse.ArgumentParser(description=__doc__);p.add_argument('backup',type=Path);a=p.parse_args()
home=Path.home();entries=json.loads((a.backup/'manifest.json').read_text())
for e in reversed(entries):
 relative=Path(e['path'])
 if relative.is_absolute() or '..' in relative.parts:raise SystemExit('Invalid path in backup')
 target=home/relative;source=a.backup/relative
 if target.is_dir():shutil.rmtree(target)
 else:target.unlink(missing_ok=True)
 if e['existed']:
  target.parent.mkdir(parents=True,exist_ok=True)
  if source.is_dir():shutil.copytree(source,target)
  else:shutil.copy2(source,target)
subprocess.run(['hyprctl','reload'],check=True)
subprocess.run(['omarchy-shell','shell','reloadPlugins'],check=True)
original=a.backup/'.config/omarchy/shell.json'
if original.exists():
 config=json.loads(original.read_text())
 if 'omarchy.lock' not in config.get('disabledPlugins',[]):
  subprocess.run(['omarchy','plugin','enable','omarchy.lock'],check=True)
print('Configuration restored. Check your enabled lock service if you changed lock providers.')
