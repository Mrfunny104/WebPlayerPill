# NowPlayingSquare

NowPlayingSquare is the current Rainmeter media player in this repository. It is a phone-style now playing card powered by [WebNowPlaying](https://github.com/keifufu/WebNowPlaying). The older liquid-glass widget, WebPlayerPill, is still included.

![Rainmeter](https://img.shields.io/badge/Rainmeter-4.5+-blue)
![WebNowPlaying](https://img.shields.io/badge/WebNowPlaying-Required-cyan)

## Repository layout

| Folder | Status |
|--------|--------|
| `NowPlayingSquare/` | Current version (5.0) |
| `WebPlayerPill/` | Older version |

Copy the skin folder you want into `Documents\Rainmeter\Skins\`. Each folder is a complete Rainmeter skin.

## NowPlayingSquare

A square now playing card with a sharp album cover on a mirrored, blurred copy of itself, an album-coloured progress border, and large transport buttons. When nothing is playing, the card fades down and the artwork fades out.

### Features

- Sharp cover over a mirrored, blurred background taken from the same artwork
- Progress shown as a border that fills around the card, coloured from the album art
- Previous, play/pause, and next controls
- Idle fade when no track is playing
- Scale option in the skin variables (1 = 236 x 344 px)

### Requirements

1. [Rainmeter](https://www.rainmeter.net/) 4.5+
2. [WebNowPlaying](https://github.com/keifufu/WebNowPlaying/releases) Rainmeter plugin
3. [WebNowPlaying Companion](https://chrome.google.com/webstore/detail/webnowplaying-companion/jfakgfcdgpghbbefmdfjkbdlibjgnbli) browser extension
4. [FFmpeg](https://ffmpeg.org/download.html), used to blur the cover and pick the accent colour

### Installation

1. Download or clone this repository
2. Copy the `NowPlayingSquare` folder into your Rainmeter skins directory:
   ```
   Documents\Rainmeter\Skins\
   ```
3. Install FFmpeg. If `ffmpeg` is not on your PATH, open `NowPlayingSquare.ini` and set `FFmpeg` to the full path of `ffmpeg.exe`
4. Right-click the Rainmeter tray icon, then **Refresh all**
5. Load **NowPlayingSquare, then NowPlayingSquare.ini**
6. Drag the widget to your preferred position on the desktop

### Controls

| Action | Input |
|--------|-------|
| Play / Pause | Centre button |
| Previous / Next | Side buttons |

### Customisation

Edit the variables at the top of `NowPlayingSquare.ini` to change scale, FFmpeg path, blur, accent fallback, border thickness, button size, and idle opacity. Leave `Debug=0` unless you want `@Resources\debug.txt` written while troubleshooting.

## Older version: WebPlayerPill

WebPlayerPill is the earlier liquid-glass player. It is kept here for anyone who still wants that layout.

### Features

- Centred layout with album art, title, artist, album, progress bar, and transport controls
- Frosted glass look with wallpaper blur and cyan (`0, 255, 255`) accent
- Mouse-wheel scaling: scroll over the widget to resize (45% to 250%)
- Click the progress bar to seek

### Requirements

1. [Rainmeter](https://www.rainmeter.net/) 4.5+
2. [WebNowPlaying](https://github.com/keifufu/WebNowPlaying/releases) Rainmeter plugin
3. [WebNowPlaying Companion](https://chrome.google.com/webstore/detail/webnowplaying-companion/jfakgfcdgpghbbefmdfjkbdlibjgnbli) browser extension
4. Windows transparency effects enabled (Settings, Personalisation, Transparency effects)

### Installation

1. Copy the `WebPlayerPill` folder into `Documents\Rainmeter\Skins\`
2. Right-click the Rainmeter tray icon, then **Refresh all**
3. Load **WebPlayerPill, then WebPlayerPill.ini**

### Controls

| Action | Input |
|--------|-------|
| Play / Pause | Centre button |
| Previous / Next | Side buttons |
| Seek | Click progress bar |
| Resize | Scroll mouse wheel over widget |

### Customisation

Edit `WebPlayerPill\@Resources\Variables.inc` to tweak colours, base sizes, and scale limits. Your scroll scale is saved automatically in that file.

## Licence

MIT
