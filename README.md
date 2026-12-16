# Arch Linux · Hyprland

> **Major update** — The desktop now uses Noctalia with the Graphite palette, a redesigned Rofi app launcher, and Thunar. The installer now backs up and replaces individual files, including your Bash and Zsh startup files.

This setup uses Hyprland 0.57.2 with a Lua configuration and Noctalia 5.8 as the default panel. You can switch to Waybar at any time.

- **Terminal** — Kitty runs Zsh and displays the Arch logo with Fastfetch. Alacritty with Bash is the fallback.
- **Media** — QuickShell provides playback controls and a live Cava visualizer.
- **Lock screen** — Press **Super + L** to open Hyprlock. A Conor McGregor portrait sits beside the clock, date, password field, and keyboard layout indicator over a blurred desktop. The artist and track title appear below while music plays.
- **Desktop tools** — SwayNC handles notifications and Satty lets you annotate screenshots.

## Install on Arch Linux

Install the packages, clone the repository, and preview the files the installer will create or replace.

```sh
sudo pacman -Syu --needed \
  hyprland hyprlock hyprpicker xdg-desktop-portal-hyprland noctalia waybar \
  rofi swaync quickshell cava awww thunar kitty alacritty fastfetch zsh fzf \
  zsh-autosuggestions zsh-syntax-highlighting ttf-iosevka-nerd ttf-opensans \
  papirus-icon-theme wl-clipboard cliphist grim slurp satty libnotify \
  pipewire pipewire-pulse wireplumber playerctl pavucontrol brightnessctl \
  imagemagick ffmpeg curl python git
git clone https://github.com/332mindset/mainArchLinuxDotfiles.git
cd mainArchLinuxDotfiles
python3 install.py
```

Review the preview, then run the installer as your desktop user without `sudo`.

```sh
python3 install.py --apply
```

The installer uses the standard `~/.config` directory, copies wallpapers to `~/Pictures/Wallpapers`, and installs `~/.bash_profile`, `~/.bashrc`, and `~/.zshrc`.

Backups go to `~/.local/state/dotfiles/backups/<timestamp>-<suffix>/`. Each backup preserves the directory structure of your home folder. To restore a file, copy it back to the same relative path under `~`.

## First login

Start a new Hyprland session. If you log in locally through an interactive Bash shell on tty1, the installed Bash profile runs `start-hyprland` automatically.

Hyprland detects your displays automatically. See [the dual-monitor example](examples/monitors.lua) to set positions and assign workspaces manually.

The [Fastfetch configuration](config/fastfetch/config.jsonc) includes a second disk mounted at `/mnt/DATA`. Adjust that path or remove the extra disk module to match your system.

## Panel and wallpaper

The first session starts with Noctalia and `nun.jpeg`. Run either command to switch panels. Your choice carries over to the next session.

```sh
~/.config/hypr/scripts/panel.sh waybar
~/.config/hypr/scripts/panel.sh noctalia
```

Add images to `~/Pictures/Wallpapers` and press **Super + F** to choose a wallpaper.

## Keyboard shortcuts

| Shortcut | Action |
| --- | --- |
| Super + Q | Open a terminal |
| Super + E | Open Thunar |
| Super + D | Open the app launcher |
| Super + Shift + R | Run a command |
| Super + R | Reload the panel |
| Super + M | Toggle media controls |
| Super + N | Toggle notifications |
| Ctrl + Super + V | Browse clipboard history |
| Super + F | Choose a wallpaper |
| Super + Shift + C | Pick a color |
| Super + L | Lock the screen |
| Super + Shift + E | Open the power menu |
| Ctrl + End | Capture a region |
| Ctrl + Shift + End | Capture the focused monitor |
| Ctrl + Alt + End | Open a region capture in Satty |

Screenshots go to `~/Pictures/Screenshots`. See [hyprland.lua](config/hypr/hyprland.lua) for all keybindings and window rules.
