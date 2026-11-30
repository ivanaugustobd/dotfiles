# Instructions for AI Agents

## Overview
This repository is a collection of dotfiles for customizing a Linux desktop environment. Configurations are version-controlled via git and deployed to the system using GNU stow for symlink management. The main Stow packages are **general** (shared utilities), **hyprland** (Wayland desktop), and **i3** (legacy X11 desktop).

### Migration to Hyprland
The desktop environment is currently being migrated from **i3 to Hyprland**. Treat Hyprland as the target for new desktop configuration work. The i3 configuration and X11-specific components documented below remain relevant during the transition; do not assume the migration is complete.

### Hyprland Configuration Layout

- `Super+V` detaches the active tab from its group before floating it.
- `Super+-` stashes the active window as a floating window when the scratchpad is empty, then shows or hides the scratchpad on subsequent presses.
- `Alt+Tab` cycles windows on the current workspace in group tab order, moving to the next group or standalone window at the end of a group. Shift reverses the cycle.
- `Super+A` opens Quickshell's `modules/AppLauncher.qml` through the launcher IPC target configured in `hyprland.d/variables.lua`.
- `hyprland/.config/hypr/hyprland.lua` sets the Lua module search path and explicitly loads modules from the adjacent `hyprland.d/` directory.
- General modules own monitors, autostart, environment variables, shared variables, core settings, animations, gestures, keybindings, layouts, and application window rules.
- The two bottom bars use battle party–inspired frames with layered blue borders, angled emblems, and segmented meters. The workspace meter samples RAM use from `/proc/meminfo` and the system meter reads battery charge from UPower. Each samples once per second while its bar is visible and holds its last reading while hidden. The right bar shows the current input and output volume percentages. While an input, output, or power popup is open, hovering another of those applets switches to its popup.
- `hyprland.d/features/` groups related keybindings, window rules, workspace rules, and layer rules by feature: screenshots and smart gaps. Workspace layout and grouping rules belong in `hyprland.d/layout.lua`.
- Keep feature-specific settings together. Animation settings, including the global enable flag, belong in `animations.lua`.
- The power menu uses one `modules/PowerConfirmation.qml` widget for Log Out, Reboot, and Shutdown. The Type C confirmation opens at the center of the triggering screen, uses the selected entry’s label as the question, and focuses No by default.
- Quickshell's `bars/` contains `Left.qml`, `Right.qml`, and their shared `Common.qml`. Set `screenEdge` and `alignment` on `Common` to place a bar on any screen edge. The workspace bar is bottom-left and the tray is bottom-right. Each bar reveals on hover at its section of the configured edge. The bars, launcher, and clock peek for 15 seconds when the focused workspace is empty at shell startup, after a workspace switch, or after its last window closes. The peek uses the same timeout as normal-urgency notifications. The launcher focuses its search field during the peek. The tray bar also peeks when an icon is added or removed. The weather and date panel shows local time, weekday, month, day, and a randomized sun or moon icon that switches at 06:00 and 18:00 local time. `modules/WeatherDate.qml` sits above the app list and shares the launcher’s pop transition. The right bar has separate PipeWire volume applets for output and input audio. Scroll over either applet to adjust its volume, middle-click to toggle mute, or open its popup for volume, mute, and device selection through `modules/AudioControls.qml`.

### Hyprland Notifications

- Quickshell serves desktop notifications through `modules/Notifications.qml` and stacks them in the top-right corner. Run one notification server per session so Quickshell can own `org.freedesktop.Notifications`. Notifications with a zero timeout stay until dismissed or recalled at every urgency. Other notifications auto-dismiss after 5 seconds for low urgency, 15 seconds for normal urgency, and 60 seconds for critical urgency.
- `modules/VolumeOsd.qml` shows output and input volume or mute changes from PipeWire. The audio output and microphone mute keys also call its IPC targets so the gauge appears after each key press. The gauge and volume slider share `modules/shared/CommandMeter.qml`.

### Desktop Themes

- `themes/` is a standalone theme library. Each custom theme has its own directory named for its stable lowercase hyphenated ID, with `palette.json`, an `apps/` directory for application packs, and any shared assets. Keep `palette.json` limited to theme metadata and shared color roles, including a stable lowercase hyphenated ID for tooling. Store application-specific settings in the corresponding `apps/<app>/` pack. The `general` and `hyprland` Stow packages link to the assets they use.
- Keep visual references in the theme’s `reference/` directory, such as `themes/soul-hackers/reference/`. Review the relevant images before making theme changes.
- Soul Hackers command menus and conversation panels use translucent backgrounds. Apply alpha to the background colors so text, borders, and focus indicators stay opaque.
- Hyprland applies backdrop blur to the visible Quickshell panel layers through `hyprland.d/features/quickshell.lua`. Keep fully transparent pixels outside the panels and the bars' hover triggers outside the blur.
- Hyprland loads `hyprland.d/soul-hackers.lua` through the link in the `hyprland` package for window borders and group tabs. Quickshell loads `Theme.qml` alongside `shell.qml` for Soul Hackers colors. The launcher, power menu, and volume applet use the command-menu frame, heading, typography, and selection rows in `modules/shared/`, imported as `qs.modules.shared`. Keep menu colors, font, and row height in `Theme.qml`.
- Hyprlock, Foot, GTK, Qt, and the chat presets use Soul Hackers colors over black backgrounds where the application supports them. See the inventory and palette links in `README.md`.

### Hyprland Screenshots
- `Print` captures a frozen rectangular area with Grimblast, copies the PNG to the clipboard, then feeds the same image into Satty. Satty opens with the arrow tool. Escape copies the annotated image and exits.
- Requires upstream grimblast (Arch AUR: grimblast-git), hyprpicker, slurp, grim, jq, satty, and wl-clipboard. Empty `SLURP_RECTS` forces rectangular selection instead of live window capture. Screenshot overlay layers have animations disabled.

## Key Components

### `i3/` Group - Desktop Environment & Appearance
This group manages the visual and functional aspects of the desktop:
- **xorg**: HiDPI configuration for 4K monitors (2x scale)
- **i3**: Tiling window manager configuration with workspaces and keybindings
- **picom**: Compositor for visual effects and rendering
- **polybar**: Status bar and workspace switcher
- **rofi**: Application launcher
- **pywal**: Dynamic color scheme generator (pywal16 fork) based on wallpaper; used with `wal -i` for wallpaper management

### `common/` Group - General Utilities
This group contains configurations for cross-desktop utilities:
- **kitty**: Terminal emulator (default terminal for the system)
- **oh-my-zsh**: Shell customizations, functions, and aliases
- **nvim**: Neovim editor configuration with lazy.nvim and catppuccin theme
- **btop**: TUI process manager configuration
- **flameshot**: Screenshot tool configuration
- **shellcheck**: Global linting rules for shell scripts

### URL router prototype
- `general/.local/bin/url-router` routes configured URLs through ordered named handlers.
- Configuration lives in `general/.config/url-router/config.toml`. It discovers Slack workspaces from local Slack state, opens YouTube links in the FreeTube Flatpak, and falls back to Brave.
- This prototype is not registered with system URL associations. Keep tests/manual validation separate from activating it.

## i3 Window Manager & Desktop Environment

### Main Configuration
- `i3/.config/i3/config`: Main i3 configuration with workspace definitions, keybindings, and modular includes
  - Uses variables for workspace names and key bindings
  - Includes additional configs from `i3/.config/i3/config.d/*.conf`
- `i3/.config/i3/scripts/`: Custom scripts for extended functionality
  - `volume.sh`: Handles volume changes and sends desktop notifications via `dunstify`
  - `i3lock-pywal.sh`: Locks screen with colors derived from pywal color scheme

### Desktop Appearance & Integration
- **xorg**: HiDPI settings for 4K display at 2x scaling
- **picom**: Compositor configuration
- **polybar**: Status bar and workspace indicator
- **rofi**: Application launcher (triggered with `$mod+a`)
- **pywal**: Dynamic color scheme based on wallpaper; ensures consistent colors across all components (i3, picom, polybar, rofi, and other pywal-aware applications)

## Workflow & Development

### Making Changes
1. Edit configuration files in the repository
2. Use `stow <component>` to deploy changes to your system
3. Commit changes to git with clear commit messages
4. Configuration is automatically available on the system via symlinks

### Shell Conventions
- Treat `.zsh` files in this repo as zsh code, not bash. Use zsh-compatible syntax, semantics, and builtins when editing them.
- For shell scripts and zsh functions in this repo, use lowercase variable names for function-local variables.
- Use uppercase variable names for global variables, exported environment variables, and readonly global constants.
- After moving or deleting files, remove empty directories created by the change. Do not remove pre-existing empty directories unless explicitly asked.

### Pywal Integration
Certain configuration files are pywal templates that receive dynamic colors based on your wallpaper. These templates are stored in `i3/.config/wal/templates/` and are prefixed with `colors-` (e.g., `colors-dunst.conf`, `colors-rofi.conf`, `colors-flameshot.conf`). Use `wal -i <wallpaper>` to set a wallpaper and regenerate color schemes across all components.

### Color Scheme
The system color scheme is powered by **pywal16** (a fork of pywal that generates a full **16-color palette**, i.e., `color0`–`color15`). Colors are derived from the current wallpaper and written to cache files at `~/.cache/wal/`.

#### Retrieving the Current Color Palette
When you need to know the active colors (e.g., to style a new component or template), read the generated files directly:

- **JSON (all formats)**: `~/.cache/wal/colors.json` — contains `colors`, `special` (background, foreground, cursor), and `wallpaper` keys.
- **Shell variables**: `~/.cache/wal/colors.sh` — sourceable file exporting `$color0`–`$color15`, `$background`, `$foreground`, `$cursor`, and `$wallpaper`.
- **CSS variables**: `~/.cache/wal/colors.css`
- **Hex list**: `~/.cache/wal/colors` — one hex color per line (`color0`–`color15`).

To quickly print the current palette in a terminal:
```sh
# via xrdb (reads from the X resource database, which pywal populates):
xrdb -query | grep -iE '^\*\.color([0-9]|1[0-5]):'
# or from the cache files directly:
cat ~/.cache/wal/colors.json
# or, for just the 16 hex values:
cat ~/.cache/wal/colors
```

#### Creating New Pywal Templates
To make a new config file receive pywal colors automatically, create a template in `i3/.config/wal/templates/` named `colors-<component>.conf` (or the appropriate extension). Use the `{color0}`–`{color15}`, `{background}`, `{foreground}`, and `{cursor}` placeholders. After running `wal -i <wallpaper>`, the rendered output is written to `~/.cache/wal/colors-<component>.conf` and can be sourced or included by the target application.

## References
- See `README.md` for a visual overview.
- Key configs: `i3/.config/i3/config`, `common/.config/nvim/init.lua`, `common/.shellcheckrc`
- Scripts: `i3/.config/i3/scripts/`

---

> Update this file if you add new major components, scripts, or change keybindings.
