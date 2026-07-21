# WebPlayerPill

A liquid-glass Rainmeter media player widget powered by [WebNowPlaying](https://github.com/keifufu/WebNowPlaying). Control browser-based music players (Spotify Web, YouTube Music, and more) from your desktop.

![Rainmeter](https://img.shields.io/badge/Rainmeter-4.5+-blue)
![WebNowPlaying](https://img.shields.io/badge/WebNowPlaying-Required-cyan)

## Features

- Centered layout with album art, title, artist, album, progress bar, and transport controls
- Frosted glass look with wallpaper blur and cyan (`0, 255, 255`) accent
- Mouse-wheel scaling — scroll over the widget to resize (45%–250%)
- Click the progress bar to seek

## Requirements

1. [Rainmeter](https://www.rainmeter.net/) 4.5+
2. [WebNowPlaying](https://github.com/keifufu/WebNowPlaying/releases) Rainmeter plugin
3. [WebNowPlaying Companion](https://chrome.google.com/webstore/detail/webnowplaying-companion/jfakgfcdgpghbbefmdfjkbdlibjgnbli) browser extension
4. Windows transparency effects enabled (Settings → Personalization → Transparency effects)

## Installation

1. Download or clone this repository
2. Copy the `WebPlayerPill` folder into your Rainmeter skins directory:
   ```
   Documents\Rainmeter\Skins\
   ```
3. Right-click the Rainmeter tray icon → **Refresh all**
4. Load **WebPlayerPill → WebPlayerPill.ini**
5. Drag the widget to your preferred position on the desktop

## Controls

| Action | Input |
|--------|-------|
| Play / Pause | Center button |
| Previous / Next | Side buttons |
| Seek | Click progress bar |
| Resize | Scroll mouse wheel over widget |

## Customization

Edit `@Resources\Variables.inc` to tweak colors, base sizes, and scale limits. Your scroll scale is saved automatically in that file.

## License

MIT
