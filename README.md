# How to use
![image](USAGE.png)

## Soul Hackers

From the repository root, run `stow general hyprland themes` to deploy the desktop configuration.
If the theme package is already installed, run `stow -R themes` to refresh renamed links.

- Hyprland uses Soul Hackers colors for window borders and group tabs.
- Quickshell uses Soul Hackers colors for the launcher, power menu, volume controls, notifications, and focused workspace indicators. `Super+A` opens the application launcher.

The [Soul Hackers palette](themes/.local/share/soul-hackers/soul-hackers-palette.json) records the shared colors, Foot ANSI palette, and chat presets.

- Hyprland and Hyprlock use solid black backgrounds. Hyprpaper uses the bundled [black wallpaper](themes/.local/share/soul-hackers/soul-hackers-wallpaper.png) when run.
- Foot uses a black background with Soul Hackers ANSI, cursor, and selection colors.
- GTK uses stock Adwaita Dark with color overrides in `~/.config/gtk-3.0/gtk.css` and `~/.config/gtk-4.0/gtk.css`. Set the desktop color scheme to `prefer-dark` for libadwaita apps.
- Qt uses Fusion, `~/.config/qt6ct/colors/soul-hackers.conf`, and `~/.config/qt6ct/qss/soul-hackers.qss` for black tab widgets, blue context-menu borders, and blue focused menu items. Check `color_scheme_path` and `stylesheets` in `~/.config/qt6ct/qt6ct.conf` if your home directory differs.
- GTK and Qt use the `Adwaita` icon theme. Quickshell uses the `Soul-Hackers` icon theme, which inherits Adwaita and provides light variants of the symbolic menu icons from Adwaita and Blueman.

### Chat apps

#### Telegram Desktop

Open the [Telegram Desktop theme pack](themes/.local/share/telegram-themes/Soul%20Hackers.tdesktop-theme) in Telegram to preview and apply it. It includes a pure-black chat wallpaper and navy outgoing bubbles.

#### Slack

Enable Dark mode, then go to **Preferences → Appearance → Custom theme → Import theme → Paste your legacy theme colors**. Paste the line below and apply it. Turn off **Window gradient** for a solid background. The preset uses a black sidebar, blue selection, cyan presence, and amber mention badges. [Slack theme instructions](https://slack.com/help/articles/205166337-Change-your-Slack-theme)

```text
#000000,#000000,#006baa,#ffffff,#18345d,#f2f5ff,#44cdee,#ffcf7a
```

#### Signal

Go to **Preferences → Appearance**, select **Dark**, then open **Chat Color** and add a custom **Solid** color. Set hue roughly 56% along the full slider (203°) and saturation to its maximum. This gets close to the Soul Hackers accent within Signal’s picker, which sets lightness automatically. Signal Desktop uses its built-in dark background. On Android or iOS, import the [pure-black wallpaper](themes/.local/share/soul-hackers/soul-hackers-wallpaper.png) through **Chat Color & Wallpaper → Set Wallpaper**. [Signal appearance instructions](https://support.signal.org/hc/en-us/articles/360007320951-Chat-Colors-Wallpaper-and-Themes) · [Signal Desktop color picker source](https://github.com/signalapp/Signal-Desktop/blob/main/ts/components/CustomColorEditor.dom.tsx)

#### Discord

Select **Midnight** in **User Settings → Appearance** for the built-in black theme. [Discord appearance instructions](https://support.discord.com/hc/en-us/articles/207260127-How-to-Change-Discord-Color-Themes-and-Customize-Appearance-Settings)
