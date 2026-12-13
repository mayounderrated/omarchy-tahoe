#!/bin/bash
set -euo pipefail
case "${1:-}" in
 floating) bash "$(dirname "$0")/workspace-layout.sh" floating ;;
 tiling) bash "$(dirname "$0")/workspace-layout.sh" dwindle ;;
 scrolling) bash "$(dirname "$0")/workspace-layout.sh" scrolling ;;
 default-floating) bash "$(dirname "$0")/workspace-layout.sh" floating ;;
 default-tiling) bash "$(dirname "$0")/workspace-layout.sh" dwindle ;;
 close) hyprctl dispatch 'hl.dsp.window.close()'  ;;
 minimize) omarchy hyprland window minimize ;;
 maximize) hyprctl dispatch 'hl.dsp.window.fullscreen({ mode = "maximized" })'  ;;
 float-window) hyprctl dispatch 'hl.dsp.window.float({ action = "toggle" })'  ;;
 dock-auto) omarchy dock visibility hidden ;;
 dock-always) omarchy dock visibility always ;;
 apps) omarchy menu toggle apps ;;
 files) omarchy launch files ;;
 network) omarchy-shell shell toggle omarchy.network ;;
 bluetooth) omarchy-shell shell toggle omarchy.bluetooth ;;
 sound) omarchy-shell shell toggle omarchy.audio ;;
 display) omarchy-shell shell toggle omarchy.monitor ;;
 power) omarchy-shell shell toggle omarchy.power ;;
 notifications) omarchy-shell notifications showHistory ;;
 dnd) omarchy-shell notifications toggleDnd ;;
 glass) omarchy-shell shell toggle io.github.eddie175.true-glass ;;
 wallpaper) omarchy theme bg-switcher ;;
 theme) omarchy theme switcher ;;
 settings) omarchy menu toggle setup ;;
 lock-customize) python3 "$(dirname "$0")/lock-settings.py" customize ;;
 lock-avatar) python3 "$(dirname "$0")/lock-settings.py" avatar ;;
 lock-preview) python3 "$(dirname "$0")/lock-settings.py" preview ;;
 lock-advanced) omarchy-shell lock explore ;;
 lock) omarchy system lock ;;
 controls)
   current=$(gsettings get org.gnome.desktop.wm.preferences button-layout)
   if [[ $current == "'close,minimize,maximize:'" ]]; then layout=':minimize,maximize,close'; else layout='close,minimize,maximize:'; fi
   gsettings set org.gnome.desktop.wm.preferences button-layout "$layout"
   python3 "$(dirname "$0")/gtk-controls.py" "$layout"
   ;;
 *) echo 'Unknown Tahoe action' >&2; exit 2 ;;
esac
