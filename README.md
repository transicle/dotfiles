# dotfiles

> [!NOTE]
> You are **required** to have Hyprland version `0.55.x` *or above* to use this config, as it's a Lua-based config. 

**Install**
```sh
bash <(curl -fsSL https://raw.githubusercontent.com/transicle/dotfiles/refs/heads/main/download.sh)
```

**Restore Your Old Config**
```sh
bash -c 'set -o pipefail; curl -fsSL https://raw.githubusercontent.com/transicle/dotfiles/refs/heads/main/remove.sh | bash'
```

## Todo

- Automatically setup Zen browser

## Keybinds :3c

### Apps

| Keybind | Action |
|---|---|
| `Super + Q` | Open Terminal (kitty) |
| `Super + E` | Open File Manager (dolphin) |
| `Super + B` | Open browser (Zen) |
| `Super + D` | Open Discord (Discord Canary) |
| `Super + I` | Open VS Code (AUR binary) |
| `Super + L` | Toggle App Launcher (ulauncher) |
| `Super + Shift + S` | Screenshot (saves locally and to clipboard) |
| `Super + Shift + D` | Screenshot Screen (saves locally and to clipboard) |

### Window

| Keybind | Action |
|---|---|
| `Super + C` | Close Window |
| `Super + F` | Toggle Floating Window |
| `Super + V` | Toggle Fullscreen |

### Focus

| Keybind | Action |
|---|---|
| `Super + ←` | Focus Left |
| `Super + →` | Focus Right |
| `Super + ↑` | Focus Up |
| `Super + ↓` | Focus Down |

### Workspaces

| Keybind | Action |
|---|---|
| `Super + 1-10` | Switch to Workspace 1-10 |
| `Super + Shift + 1-10` | Move Window to Workspace 1-10 |
| `Super + Period` | Switch to Special Workspace |
| `Super + Scroll Up` | Next Workspace |
| `Super + Scroll Down` | Previous Workspace |

### Mouse

| Keybind | Action |
|---|---|
| `Super + LMB` | Drag Window |
| `Super + RMB` | Resize Window |

### Laptop

| Keybind | Action |
|---|---|
| `XF86AudioLowerVolume` | Lower your PC audio |
| `XF86AudioRaiseVolume` | Raise your PC audio |
| `XF86AudioMute` | Mute your PC audio |
| `XF86MonBrightnessDown` | Lower your screen brightness |
| `XF86MonBrightnessUp` | Raise your screen brightness |
| `XF86KbdBrightnessDown` | Dim your keyboard backlight |
| `XF86KbdBrightnessUp` | Brighten your keyboard backlight |
| `XF86AudioPrev` | Goes to the previous media |
| `XF86AudioPlay` | Pauses or plays the current media |
| `XF86AudioNext` | Skips the current media |

### Utility

| Keybind | Action |
|---|---|
| `Super + Shift + K` | Reboot |
| `Super + Shift + L` | Reboot into BIOS |
