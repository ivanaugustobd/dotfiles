# How to use
![image](USAGE.png)

## Soul Hackers

From the repository root, run `stow general hyprland` to deploy the desktop configuration. These packages link to the assets they use in the standalone theme library under `themes/`.

When upgrading from a checkout that installed `themes` as a package, run `stow -D themes` from the old checkout before updating. Then run `stow general hyprland` from the updated checkout.

- Hyprland uses Soul Hackers colors for window borders and group tabs.
- Quickshell uses Soul Hackers colors for the launcher, power menu, volume controls, notifications, and focused workspace indicators. `Super+A` opens the application launcher.

The [Soul Hackers palette](themes/soul-hackers/palette.json) records shared color roles. The [app packs](themes/soul-hackers/apps/) contain the files each app uses.

- Hyprland and Hyprlock use solid black backgrounds. Hyprpaper uses the bundled [black wallpaper](themes/soul-hackers/wallpaper.png) when run.
- Foot uses a black background with Soul Hackers ANSI, cursor, and selection colors.
- GTK uses stock Adwaita Dark with color overrides in `~/.config/gtk-3.0/gtk.css` and `~/.config/gtk-4.0/gtk.css`. Set the desktop color scheme to `prefer-dark` for libadwaita apps.
- Qt uses Fusion, `~/.config/qt6ct/colors/soul-hackers.conf`, and `~/.config/qt6ct/qss/soul-hackers.qss` for black tab widgets, blue context-menu borders, and blue focused menu items. Check `color_scheme_path` and `stylesheets` in `~/.config/qt6ct/qt6ct.conf` if your home directory differs.
- GTK and Qt use the `Adwaita` icon theme. Quickshell follows the Qt icon theme.

### Chat apps

- Open the [Telegram Desktop theme pack](themes/soul-hackers/apps/telegram-desktop/Soul%20Hackers.tdesktop-theme) in Telegram to preview and apply it. It includes a pure-black chat wallpaper and navy outgoing bubbles.
- [Slack theme setup](themes/soul-hackers/apps/slack/README.md)
- [Signal theme setup](themes/soul-hackers/apps/signal/README.md)
- [Discord theme setup](themes/soul-hackers/apps/discord/README.md)
