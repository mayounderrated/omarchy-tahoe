# Tahoe Desktop for Omarchy

A macOS-inspired desktop menu for Omarchy, with optional glass Dock, floating-window traffic lights, and a customizable lock-screen design.

## Features

- Apple-style menu button and readable application names.
- Global floating, tiling, and scrolling choices for existing and future workspaces.
- Window actions, system panel shortcuts, appearance controls, and lock-screen settings.
- Optional Dock with continuous corners, a frosted shelf, neighboring-icon magnification, and no launcher slot. Existing pins are preserved.
- Optional lock-screen clock with glass or solid material, profile name and avatar size, wallpaper choice, dimming, and 12/24-hour time.
- Optional red/yellow/green buttons on Omarchy's native floating-only titlebars.

This is a Linux shell customization. Application menus, file-manager features, and Apple services remain those of the installed Linux applications. It does not modify Keystroke.

## Install the menu

Requires Omarchy's Quickshell shell, its `qs.Commons`/`qs.Ui` APIs, Bash, Python 3, and the Font Awesome 7 Brands font for the Apple mark. Zenity is required for the lock settings dialog. Developed with Omarchy 4.6.1 and Hyprland 0.57.2.

```sh
omarchy plugin add https://github.com/mayounderrated/omarchy-tahoe.git --enable
```

The plugin ID is **`mayounderrated.tahoe`**. Enable it on the left if needed:

```sh
omarchy plugin enable mayounderrated.tahoe --section left
```

Click the Apple mark to open the menu. No existing bar layout, app pins, or keyboard bindings are replaced. The layout commands intentionally apply to **all** workspaces and save the previous layout state under `~/.local/state/tahoe-desktop/layout-history/`.

To bind the menu yourself in `~/.config/hypr/bindings.lua`:

```lua
o.bind("SUPER + comma", "Tahoe settings", { panel = "mayounderrated.tahoe" })
```

## Optional components

Run setup from this repository or its installed plugin directory. Choose only the options you want:

```sh
python3 setup.py --dock
python3 setup.py --lock
python3 setup.py --titlebars
python3 setup.py --glass
```

Options may be combined. Setup makes a dated local backup and prints its path. Review the scripts before running them. `--glass` replaces the installed True Glass configuration with the included integration; upstream plugin updates can replace it.

- **Dock:** installs `mayounderrated.tahoe-dock`, a user-owned fork of Omarchy's Dock. It replaces the built-in Dock service and keeps your current `dock` settings, including app pins. App installation and pin selection are left to you. Control visibility with `omarchy dock visibility hidden` or `always`.
- **Lock:** install [Lock Screen Explorer](https://github.com/SirJul1337/omarchy-lock-explorer) first. Setup adds the `my-tahoe` custom design and uses your current wallpaper and avatar. Password and biometric handling remain in the existing lock service. Preview with `omarchy-shell lock previewDesign my-tahoe`; close with `omarchy-shell lock hidePreview`.
- **Titlebars:** requires Omarchy's `omarchy-hyprland-titlebars` renderer. The adapter changes the native button registration; titlebars still appear only on floating windows. Existing rules that explicitly suppress titlebars can prevent them from appearing.
- **Glass:** install [True Glass](https://github.com/Eddie175/omarchy-true-glass) first. The integration supplies glass presets for the bar, menus, and separate Dock shelf. The shelf and icons share reveal motion but use separate rendering surfaces, so magnification cannot resize the glass contour.

If the shell continues to display cached QML, run `omarchy restart shell` **while unlocked**. Never restart the shell to test a real locked session.

## Lock-screen customization

Open **Apple menu → Lock Screen**. Change clock format, size, weight, material, profile name and size, wallpaper mode, and dimming. The avatar picker and advanced settings belong to Lock Screen Explorer. Preferences live in `~/.config/omarchy/tahoe-lock.json`.

The release includes no profile photos or Apple wallpapers. Desktop wallpaper is the default. To add the optional Tahoe wallpaper choices, place your own images at:

```text
~/.config/omarchy/backgrounds/tahoe/tahoe-light.jpg
~/.config/omarchy/backgrounds/tahoe/tahoe-dark.jpg
```

The `themes/` folders contain light and dark palettes. To use one as a complete Omarchy theme, copy its folder into `~/.config/omarchy/themes/`, add two wallpapers under `backgrounds/`, preview with `omarchy agent look theme <directory>`, then apply with `omarchy theme set <name>`.

## Remove or restore

Restore the backup printed by setup:

```sh
python3 restore.py ~/.local/state/omarchy-tahoe/backups/<timestamp>
```

To remove only the menu:

```sh
omarchy plugin disable mayounderrated.tahoe
```

To return from the custom Dock to the built-in one:

```sh
omarchy plugin disable mayounderrated.tahoe-dock
omarchy plugin enable omarchy.dock
```

When changing lock providers, ensure one lock service remains enabled and verify `omarchy-shell lock status`. To return to the stock locker, enable `omarchy.lock` after disabling Lock Screen Explorer.

## Validation

```sh
omarchy plugin validate .
omarchy plugin validate dock
python3 -m py_compile setup.py restore.py lock-settings.py gtk-controls.py
bash -n actions.sh
bash -n workspace-layout.sh
```

The menu, Dock, titlebar adapter, and custom lock design were exercised on the development desktop. The setup script has not been tested on a separate clean installation.

## Credits and license

MIT. The Dock is adapted from [Omarchy](https://github.com/omacom/omarchy), copyright David Heinemeier Hansson; see `dock/OMARCHY-LICENSE`. The glass integration is adapted from True Glass, copyright Glass contributors; see `integrations/TRUE-GLASS-LICENSE`. Glass rendering is provided by [Hyprglass](https://github.com/hyprnux/hyprglass). Lock design components and authentication are provided by Lock Screen Explorer.

No Apple software, fonts, wallpapers, personal app-usage history, profile photos, or desktop screenshots are included. This project is not affiliated with Apple.
