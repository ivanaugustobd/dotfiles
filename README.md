# How to use
![image](USAGE.png)

## OLED Blue

OLED Blue pairs true black with a vivid blue accent. On an OLED panel, pure black lets pixels turn off across large surfaces such as terminal backgrounds and chat wallpaper. The launcher and bars use near-black, while Catppuccin Mocha’s charcoal tones separate controls, hover states, and borders from the surrounding surface.

Use `#3566f0` for active borders, selected items, and filled controls, with white text on blue fills. Use the lighter `#89b4fa` for links and focus rings, muted lavender-gray for secondary text, and pink for urgent states. Hyprland uses teal to distinguish locked window groups from regular groups.

The [OLED Blue palette](themes/.local/share/oled-blue/oled-blue-palette.json) records the shared colors by role, the Foot terminal colors in ANSI index order, and the chat app presets below.

From the repository root, run `stow general hyprland themes` to deploy the desktop configuration with OLED Blue.

- GTK uses stock Adwaita Dark with color overrides in `~/.config/gtk-3.0/gtk.css` and `~/.config/gtk-4.0/gtk.css`. Set the desktop color scheme to `prefer-dark` for libadwaita apps.
- Qt uses the built-in Fusion style and `~/.config/qt6ct/colors/oled-blue.conf`. Check `color_scheme_path` in `~/.config/qt6ct/qt6ct.conf` if your home directory differs.
- GTK, Qt, and Quickshell use the `Adwaita` icon theme.
- Hyprland, Hyprlock, Quickshell, and Foot load their OLED Blue settings from `themes/.config/`.
- `Super+A` opens Quickshell's application launcher.

### Chat apps

#### Telegram Desktop

Open the [Telegram Desktop theme pack](themes/.local/share/telegram-themes/OLED%20Blue.tdesktop-theme) in Telegram to preview and apply it. It includes a pure-black chat wallpaper and deep-blue outgoing bubbles.

#### Slack

Enable Dark mode, then go to **Preferences → Appearance → Custom theme → Import theme → Paste your legacy theme colors**. Paste the line below and apply it. Turn off **Window gradient** for a solid background. The preset uses a black sidebar, blue selection, teal presence, and pink mention badges. [Slack theme instructions](https://slack.com/help/articles/205166337-Change-your-Slack-theme)

```text
#000000,#181825,#3566f0,#ffffff,#313244,#cdd6f4,#94e2d5,#f38ba8
```

#### Signal

Go to **Preferences → Appearance**, select **Dark**, then open **Chat Color** and add a custom **Solid** color. Set hue roughly 62% along the full slider (224°) and saturation roughly 86% along its slider. This gets close to the OLED Blue accent within Signal’s picker, which sets lightness automatically. Signal Desktop uses its built-in dark background. On Android or iOS, import the [pure-black wallpaper](themes/.local/share/oled-blue/oled-blue-wallpaper.png) through **Chat Color & Wallpaper → Set Wallpaper**. [Signal appearance instructions](https://support.signal.org/hc/en-us/articles/360007320951-Chat-Colors-Wallpaper-and-Themes) · [Signal Desktop color picker source](https://github.com/signalapp/Signal-Desktop/blob/main/ts/components/CustomColorEditor.dom.tsx)

#### Discord

With Nitro, go to **User Settings → Appearance → Color Themes → Custom Theme** and select the **Dark** palette. Enter `#000000` and `#142453` in that order for a black-to-deep-blue gradient, then adjust intensity in the preview and apply it. **Midnight** is the built-in dark option available without Nitro. [Discord appearance instructions](https://support.discord.com/hc/en-us/articles/207260127-How-to-Change-Discord-Color-Themes-and-Customize-Appearance-Settings)
