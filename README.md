# Now Playing for Omarchy

<p align="center">
  <img src="preview.png" alt="Now Playing panel showing After the Rain by Violet Atlas, with cover art, a timeline, and playback controls" width="480">
</p>

A minimal, music-only control for the Omarchy bar. While music plays, a dot travels along a line and sends out a small ripple at each end. With animations off, the dot rests at the center. The paused indicator remains a dim, flat line. The icon aligns to the display’s device-pixel grid and appears only while a music player has a track loaded.

Click it to see track details, audio-reactive wave rings, a seekable timeline, and playback controls. The panel uses your Omarchy theme and system font. It shows a glowing cover when artwork is available and a wave placeholder when it isn't.

## Preview

<p align="center">
  <img src="docs/end-ripple.gif" alt="The bar indicator sends out a ripple at each end while the panel's wave rings animate. A wave placeholder replaces missing cover art." width="480">
</p>

[Still preview without album art](docs/panel-without-art.png) · [Playing indicator](docs/bar-playing.png) · [Paused indicator](docs/bar-paused.png)

## Install

```bash
omarchy plugin add https://github.com/Profit94/omarchy-nowplaying.git --enable
omarchy bar move softwave.nowplaying --before omarchy.bluetooth
```

Plugins run unsandboxed inside the Omarchy shell, so review the code before installing it.

## Remove

```bash
omarchy plugin remove softwave.nowplaying
```

This removes the plugin and its bar placement. Your other Omarchy settings are left untouched.

## Update

```bash
omarchy plugin update softwave.nowplaying
```

If the bar icon doesn't change after updating, run `omarchy restart shell`. The current version is [v1.1.3 — End Ripple](https://github.com/Profit94/omarchy-nowplaying/releases/tag/v1.1.3).

## Controls

| Input | Action |
|---|---|
| Left-click | Open or close the panel |
| Right-click | Play or pause |
| Middle-click | Next track |
| `←` / `→` in the panel | Previous or next track |
| `Space` or `Enter` in the panel | Play or pause |
| Drag the progress bar | Seek |
| Click a player in the panel's switcher | Show that player until the panel closes |

## What counts as music

Known music apps such as Spotify and Cider always count. Anything else, including browsers and video players, needs evidence: an audio file, a known music site, or an album and artist on the track. A regular YouTube video stays out.

Chromium-based browsers may not report the page address, so a music site that reports no album stays hidden. Apple Music has no native Linux app, so use Cider or the website.

## Settings

Set these with `omarchy bar set softwave.nowplaying <key> <value>`.

| Key | Default | Meaning |
|---|---|---|
| `showWhenPaused` | `true` | Keep the icon while music is paused (add `--json` when setting it) |
| `extraPlayers` | empty | Comma-separated player names to treat as music. This also lets that player's videos through |

## Privacy and performance

- The plugin reads player information over MPRIS. It starts remote cover downloads with `curl` only while the panel is open, using the URL supplied by the player. Downloaded covers are kept temporarily in `$XDG_RUNTIME_DIR/omarchy-nowplaying`.
- The wave rings read your audio output's level only while the panel is open, music is playing, and Omarchy animations are enabled. No audio is recorded or sent anywhere.
- The bar icon's ripple follows a preset rhythm. It moves only while the icon is visible, music is playing, and Omarchy animations are enabled.

## Known issues

- On one tested setup, Spotify's GPU helper crashed under XWayland. Adding `--ozone-platform=wayland` to `~/.config/spotify-flags.conf` stopped it there.

## Changelog

### [v1.1.3 — End Ripple](https://github.com/Profit94/omarchy-nowplaying/releases/tag/v1.1.3)

- The playing indicator is now a pixel-aligned track with a moving dot and a ripple at each end. With animations disabled, the dot stays centered. The paused line and panel wave rings are unchanged.
- Refreshed the screenshots and added a loop showing the bar and the panel without artwork.

### [v1.1.2](https://github.com/Profit94/omarchy-nowplaying/releases/tag/v1.1.2)

- The bar wave no longer blobs at its peaks. It is now a single plain wave with a lower swing, so the two sides of each peak stay apart and the slopes look cleaner while it plays.

### [v1.1.1](https://github.com/Profit94/omarchy-nowplaying/releases/tag/v1.1.1)

- The bar wave stays on whole screen pixels when the bar shifts it, such as when a neighbouring widget changes width. Before, it could sit a fraction of a pixel off until it next moved.

### [v1.1.0](https://github.com/Profit94/omarchy-nowplaying/releases/tag/v1.1.0)

- The bar's sound wave is drawn on whole screen pixels, so it is as sharp as the icons beside it. Paused, it rests as a clean two-pixel line instead of a blur across three rows.
- Two wave rings replace the five level bars in the panel. They ripple with the real output level and settle into a still circle when paused.
- The glow behind the cover is a little stronger and more colourful.
- The play, previous and next buttons now sit evenly between the timeline and the divider below.

### [v1.0.2](https://github.com/Profit94/omarchy-nowplaying/releases/tag/v1.0.2)

- Tighter bottom spacing in the panel: the play, previous and next hover boxes now reach into the card's bottom padding, so the panel no longer ends on a band of empty space.

### [v1.0.1](https://github.com/Profit94/omarchy-nowplaying/releases/tag/v1.0.1)

- The bar's sound wave now draws at the same size as the icons beside it. It was about 15% too small.
- Bar screenshots retaken to show the corrected size.

### v1.0.0

- First release.

## Tests

```bash
node tests/model.test.js
```

## License

Copyright (c) 2026 Profit94. All rights reserved. You may install and use this plugin, and send fixes back through pull requests. Copying, redistributing, reusing its code or assets, or imitating its visual style is not permitted without written permission. See [LICENSE](LICENSE).
