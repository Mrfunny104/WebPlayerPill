# WebPlayerPill (older version)

This folder is the older liquid-glass Rainmeter player. The current player is [NowPlayingSquare](../NowPlayingSquare/).

See the [repository README](../README.md) for install notes for both skins.

A liquid-glass Rainmeter media player widget powered by [WebNowPlaying](https://github.com/keifufu/WebNowPlaying). Control browser-based music players (Spotify Web, YouTube Music, and more) from your desktop.

## Features

- Centred layout with album art, title, artist, album, progress bar, and transport controls
- Frosted glass look with wallpaper blur and cyan (`0, 255, 255`) accent
- Mouse-wheel scaling: scroll over the widget to resize (45% to 250%)
- Click the progress bar to seek

## Requirements

1. [Rainmeter](https://www.rainmeter.net/) 4.5+
2. [WebNowPlaying](https://github.com/keifufu/WebNowPlaying/releases) Rainmeter plugin
3. [WebNowPlaying Companion](https://chrome.google.com/webstore/detail/webnowplaying-companion/jfakgfcdgpghbbefmdfjkbdlibjgnbli) browser extension
4. Windows transparency effects enabled (Settings, Personalisation, Transparency effects)

## Installation

1. Copy the `WebPlayerPill` folder into your Rainmeter skins directory:
   ```
   Documents\Rainmeter\Skins\
   ```
2. Right-click the Rainmeter tray icon, then **Refresh all**
3. Load **WebPlayerPill, then WebPlayerPill.ini**
4. Drag the widget to your preferred position on the desktop

## Controls

| Action | Input |
|--------|-------|
| Play / Pause | Centre button |
| Previous / Next | Side buttons |
| Seek | Click progress bar |
| Resize | Scroll mouse wheel over widget |

## Customisation

Edit `@Resources\Variables.inc` to tweak colours, base sizes, and scale limits. Your scroll scale is saved automatically in that file.

## Licence

MIT
