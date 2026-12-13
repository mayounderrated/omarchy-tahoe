#!/bin/bash
set -euo pipefail
mode=${1:-next}
current=$(omarchy hyprland workspace layout default)
case "$mode" in
 next) case "$current" in dwindle) mode=floating;; floating) mode=scrolling;; *) mode=dwindle;; esac ;;
 back) case "$current" in dwindle) mode=scrolling;; floating) mode=dwindle;; *) mode=floating;; esac ;;
 floating|dwindle|scrolling) ;;
 *) echo 'Expected floating, dwindle, scrolling, next, or back' >&2; exit 2 ;;
esac
python3 - "$mode" <<'PY'
from pathlib import Path
import sys,os,shutil,datetime
mode=sys.argv[1]
state=Path(os.environ.get('XDG_STATE_HOME',str(Path.home()/'.local/state')))
directory=state/'omarchy/workspace-layouts'
directory.mkdir(parents=True,exist_ok=True)
backup=state/'tahoe-desktop/layout-history'/datetime.datetime.now().strftime('%Y%m%d-%H%M%S-%f')
shutil.copytree(directory,backup)
temporary=directory/'default.lua.tmp'
temporary.write_text('o.workspace_mode({ default = "'+mode+'" })\n')
os.replace(temporary,directory/'default.lua')
for p in directory.glob('*.lua'):
 if p.stem.isdecimal(): p.unlink()
PY
hyprctl reload >/dev/null
errors=$(hyprctl configerrors)
if [[ -n $errors ]]; then printf '%s\n' "$errors" >&2; exit 1; fi
omarchy-shell -q omarchy.workspaces refresh
omarchy-shell -q omarchy.dock refresh
