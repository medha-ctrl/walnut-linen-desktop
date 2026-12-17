# Walnut & Linen: a pixel-art KDE Plasma desktop

A cosy walnut-and-linen pixel desk for KDE Plasma 6: a matching wallpaper, lock screen
and a set of desktop widgets drawn in the same palette.

![screenshot](docs/screenshot.png)

Made and used on Debian with KDE Plasma 6. It has not been tested on other distros or on Plasma 5.

## Widgets

| Widget | What it does | Needs |
|---|---|---|
| **Pixel Table Clock** (`pixel-clock`) | Laptop-style clock on a gingham mat, with date and blinking colon. 12/24 h switch at the top of `main.qml`. | none |
| **Pixel Calendar** (`pixel-calendar`) | Tear-off wall calendar with today highlighted. | none |
| **Pixel Weather** (`pixel-weather`) | Temperature and conditions card. | internet ([Open-Meteo](https://open-meteo.com), no API key) |
| **Pixel Pomodoro** (`pixel-pomodoro`) | Pomodoro timer card with notifications. | none |
| **Pixel Record Player** (`pixel-record-player`) | Spotify now-playing record player; click to play/pause/skip. | `playerctl` |
| **Pixel Succulent** (`pixel-succulent`) | Top-down succulent that wilts as CPU/RAM pressure rises. | KDE system sensors |
| **Pixel Cat** (`pixel-cat`) | A sleepy cat that lives in the corner of the panel. | none |

## Install

```bash
git clone https://github.com/medha-ctrl/walnut-linen-desktop.git
cd walnut-linen-desktop
./install.sh
```

Then right-click the desktop, choose **Add or Manage Widgets** and search for "pixel".
If a widget doesn't appear, restart the shell: `kquitapp6 plasmashell; kstart plasmashell`.

Remove everything with `./uninstall.sh`. `./make-packages.sh` builds one `.plasmoid` per widget into `dist/`.

### Dependencies (Debian)

```bash
sudo apt install playerctl                        # record player
sudo apt install qml6-module-org-kde-ksysguard    # succulent, if its sensors are missing
```

Most of the QML modules ship with Plasma itself. If a widget shows an error, run it in a
window to see the message: `plasmawindowed <widget-id>`.

## Wallpapers

SVG, 1920×1200, drawn with crisp pixels, in [`wallpapers/`](wallpapers):

- `walnut-linen-desk.svg`: the desk wallpaper
- `walnut-linen-lockscreen.svg`: plain walnut with a small pixel heart, leaving room for the lock-screen controls
- `walnut-linen-pixel-cat.svg`: 32×32 cat, handy as an avatar or icon

Set them under **System Settings > Wallpaper** (desktop) and **Colors & Themes > Login Screen / Screen Locking**.

## Customising

- **Weather city:** edit `city`, `lat` and `lon` at the top of `plasmoids/pixel-weather/contents/ui/Card.qml`, then run `./install.sh` again.
- **Palette:** the widgets share the same few colours (walnut `#76523F`, linen `#E8D1AE`, plus a coral heart); search for the hex values to retheme.

## Layout

```
plasmoids/   one folder per widget (a Plasma/Applet package)
wallpapers/  desktop, lock screen, cat
docs/        screenshot
```

## License

MIT, see [LICENSE](LICENSE).
