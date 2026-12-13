#!/usr/bin/env python3
"""Install optional Tahoe components with a local configuration backup."""
import argparse,datetime,json,shutil,subprocess
from pathlib import Path

ROOT=Path(__file__).resolve().parent
CORE='mayounderrated.tahoe'
DOCK='mayounderrated.tahoe-dock'
LOCK='io.github.sirjul1337.lock-explorer'
GLASS='io.github.eddie175.true-glass'

def main():
 parser=argparse.ArgumentParser(description=__doc__)
 for flag in ['dock','lock','glass','titlebars']:parser.add_argument('--'+flag,action='store_true')
 args=parser.parse_args()
 home=Path.home();config=home/'.config';plugins=config/'omarchy/plugins'
 if not shutil.which('omarchy') or not shutil.which('hyprctl'):parser.error('An installed Omarchy desktop is required.')
 if args.lock and not (plugins/LOCK/'manifest.json').is_file():parser.error('Install Lock Screen Explorer before using --lock.')
 if args.glass and not (plugins/GLASS/'glass.lua').is_file():parser.error('Install True Glass before using --glass.')
 backup=home/'.local/state/omarchy-tahoe/backups'/datetime.datetime.now().strftime('%Y%m%d-%H%M%S-%f');backup.mkdir(parents=True)
 saved=[]
 def preserve(path):
  relative=path.relative_to(home);entry={'path':str(relative),'existed':path.exists()};saved.append(entry)
  if path.exists():
   dest=backup/relative;dest.parent.mkdir(parents=True,exist_ok=True)
   if path.is_dir():shutil.copytree(path,dest)
   else:shutil.copy2(path,dest)
  (backup/'manifest.json').write_text(json.dumps(saved,indent=2)+'\n')
 def run(*cmd):subprocess.run(cmd,check=True)
 def copy(source,target):
  preserve(target);target.parent.mkdir(parents=True,exist_ok=True)
  if source.is_dir():
   if target.exists():shutil.rmtree(target)
   shutil.copytree(source,target)
  else:shutil.copy2(source,target)
 preserve(config/'omarchy/shell.json')
 target=plugins/CORE
 if target.resolve()!=ROOT:
  if target.exists():parser.error('The core plugin is already installed elsewhere. Run setup.py from its installed directory.')
  target.mkdir(parents=True)
  for name in ['manifest.json','BarWidget.qml','Menu.js','actions.sh','gtk-controls.py','lock-settings.py','workspace-layout.sh','i18n']:
   copy(ROOT/name,target/name)
 if args.dock:copy(ROOT/'dock',plugins/DOCK)
 if args.lock:
  copy(ROOT/'lockscreen/Tahoe.qml',config/'omarchy/lock-designs/Tahoe.qml')
  settings=config/'omarchy/tahoe-lock.json'
  preserve(settings)
  if not settings.exists():settings.write_text(json.dumps({'wallpaper':'desktop','clockMaterial':'glass'},indent=2)+'\n')
 if args.glass:copy(ROOT/'integrations/true-glass.lua',plugins/GLASS/'glass.lua')
 if args.titlebars:
  copy(ROOT/'integrations/tahoe-titlebars.lua',config/'hypr/tahoe-titlebars.lua')
  main_config=config/'hypr/hyprland.lua';preserve(main_config);text=main_config.read_text()
  marker='require("default.hypr.toggles")'
  if marker not in text:parser.error('Cannot find Omarchy toggles in hyprland.lua; titlebars need manual setup.')
  if 'require("hypr.tahoe-titlebars")' not in text:text=text.replace(marker,'require("hypr.tahoe-titlebars")\n'+marker,1)
  text+='\n-- Tahoe titlebar alignment\nif hl.plugin and hl.plugin.hyprbars then\n hl.config({ plugin = { hyprbars = { bar_buttons_alignment = "left", button_rounding = -1, icon_on_hover = true, bar_button_padding = 8 } } })\nend\n';main_config.write_text(text)
 run('omarchy-shell','shell','rescanPlugins')
 run('omarchy','plugin','enable',CORE,'--section','left')
 if args.dock:run('omarchy','plugin','enable',DOCK)
 if args.lock:
  preserve(config/'omarchy/lock-explorer.json')
  run('omarchy','plugin','enable',LOCK)
  run('omarchy-shell','lock','rescanDesigns')
  run('omarchy-shell','lock','setDesign','my-tahoe')
 if args.glass:run('bash',str(plugins/GLASS/'bin/glass'),'apply')
 if args.titlebars:run('hyprctl','reload')
 print('Backup:',backup)
 print('Installed requested components. Keystroke, desktop theme, app pins, and keyboard shortcuts were preserved.')
 print('If cached QML is still visible, run `omarchy restart shell` while unlocked.')

if __name__=='__main__':main()
