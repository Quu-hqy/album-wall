# Album Wall · 我的专辑墙

**A local music player that fills the whole screen with album artwork.** No playlists, no shuffle — one album after another, the way a cassette plays.

**[▶ Try it in your browser](https://quu-hqy.github.io/album-wall/)** · **[⬇ Download (Windows exe / Android APK)](https://github.com/Quu-hqy/album-wall/releases/latest)** · [中文说明](README.md)

![Scrolling the cover wall, opening an album, lyrics and tracks](docs/demo.gif)

Every album in that GIF is generated in code — 8 demo albums with canvas-drawn covers and synthesized melodies, so the page is playable before you import anything.

## What it is

- **Zero-dependency single HTML file.** No build step, no bundler, no framework, no network calls. `index.html` (~74 KB) *is* the whole app: MP3/M4A/FLAC tag parsing, cover extraction, LRC lyrics, layout and playback.
- **100 KB Windows launcher.** A tiny PE executable that ships the same page as an embedded resource, drops it into the temp folder and hands it to the system browser. No Chromium inside — that's why it's 100 KB instead of 100 MB.
- **Android shell.** A WebView app plus a foreground playback service (package `com.album.wall`), so playback survives screen-off.

## Why it exists

With PotPlayer, artwork and lyrics are always a side dish: a corner thumbnail, one line of small text. But when you listen to an *album*, the cover and the lyrics deserve the whole screen.

So: a wall of covers you scroll horizontally, a giant album title, a full-screen lyric view, and nothing else. The ambient glow behind the wall is the average colour of the current cover, so the whole screen shifts hue as you move between albums.

## Features

- Cover wall with scroll-snap, driven by mouse wheel (desktop) or swipe (mobile)
- Album page with a single play button, a hairline seek bar, and an oversized title
- Full-screen lyrics (`L`) and track list (`T`); `.lrc` sidecar files, embedded lyrics, multiple timestamps, `[offset:]` and inline `<mm:ss>` all supported
- Reads tags directly: ID3 (TALB/TRCK/TPOS/USLT/APIC), `moov → ilst` for M4A, Vorbis Comment + PICTURE for FLAC
- Folder import via `webkitdirectory`, drag & drop, or (on Android) the system media library
- Ambient glow from the cover's average colour; covers fall back to embedded art → `cover/folder/front/album/artwork*` in the same folder → first image in the folder → a procedurally drawn cover
- Everything is local: nothing is uploaded, nothing is scraped, tags are never written

## Controls

| Action | Desktop | Mobile |
| --- | --- | --- |
| Next / previous album | one wheel notch, or ← → | swipe covers |
| Next / previous track (in album page) | one wheel notch, or ← → | swipe |
| Play / pause | `Space` or the button | the button |
| Lyrics / tracks | `L` / `T` or the two buttons top-right | the two buttons |
| Back | `Esc` | the × or the system back gesture |

The wheel is context-aware: on the wall one notch changes albums, inside an album it changes tracks, and over a scrollable list it just scrolls the list.

## Deliberate omissions

1. **No repeat-one, no shuffle.** Playback is a cassette's A/B side: tracks run in order, and when a side ends it stops at the beginning instead of jumping into another album.
2. **No playlists.** The album is the only unit of organisation.
3. **No streaming, no scraping, no tag writing.** Read-only.

## What's new in v1.2.1 (Android)

Shell (`classes.dex`, manifest) is unchanged from v1.2; only `assets/index.html` changed (84,338 → 87,284 bytes):

- **Cover fallback with multiple candidates.** When a cover fails to load, the page tries the other cover URLs found in the same album before falling back to the procedurally drawn cover, and then refreshes the same album everywhere (wall, album list, player).
- **Redrawn generated cover.** 480 px canvas, no per-pixel noise, three concentric "record grooves"; long titles wrap to two lines with shrinking font size and an ellipsis, artist names are clipped to width.
- **Notification / lock-screen subtitle.** `LocalMusic.state()` now sends `artist` as `"Artist - Album"` (e.g. `陶喆 - 陶喆同名专辑`) together with the cover path, so the media notification shows album art + track title + artist·album.
- **Five-button notification (词 / prev / play / next / ✕) is not in this build.** The actions live in the native `PlaybackService.java` (compiled into `classes.dex`), which was not rebuilt. The repo copy of `android/assets/index.html` already handles `__playerCmd('lyr')` and `__playerCmd('close')` for that future build — see Known issues for the exact steps.
- The APK still reports `versionName 1.1`; the file name `AlbumWall-1.2.1.apk` and tag `v1.2.1` identify this build.

## What's new in v1.2

- **Redesigned player controls.** Previous / next are now round icon buttons either side of the play button; the "album list" / "import folder" links and the bottom file picker are pill buttons; scrollbars are hidden.
- **120 Hz rendering work (Android).** The ambient glow no longer animates CSS custom properties on the root element (which repainted the whole page); two stacked glow layers cross-fade on `opacity` instead. `filter: blur()` and `backdrop-filter` are gone, the cover wall only touches cards near the viewport, progress and lyric DOM writes are throttled (lyrics at ~30 fps), and long lists use `content-visibility: auto`.
- **Bundled Inter webfont on Android.** Four weights (400 / 500 / 600 / 700) ship inside the APK, so there is no Google Fonts request and nothing to fall back on offline.
- **Album normalisation and track de-duplication.** Album tags that differ only by a trailing bracket suffix (deluxe / remastered / bonus notes) merge into one album, titled with the shortest raw tag; duplicate copies of the same track in another folder are dropped.
- The APK shell (`classes.dex` and manifest) is unchanged from 1.1.1 and still reports `versionName 1.1`; only `assets/` changed, so try installing it over the old build (if a ROM refuses a same-version update, uninstall the old one first). The file name `AlbumWall-1.2.apk` and tag `v1.2` identify this build.

## Known issues

- **The notification currently has three native actions (previous / play-pause / next) — no 词 (lyrics) or ✕ (close) yet.** Action count and icons live in the Java shell (`PlaybackService.java` in `classes.dex`), so they cannot be added from web assets alone. The page side is ready: the repo copy of [`android/assets/index.html`](android/assets/index.html) additionally handles `window.__playerCmd('lyr')` (open the player in lyrics view without interrupting playback) and `window.__playerCmd('close')` (close the player and pause); the page inside the APK is the original one without those two commands. On the next local shell build: add action #0 词 (PendingIntent → send `lyr` to the page) and action #4 ✕ (PendingIntent → `stopForeground(true); stopSelf()` and send `close` or `pause` to the page) in `PlaybackService.buildNotification()`, keep `setShowActionsInCompactView(1, 2, 3)` for the collapsed layout, and bundle the repo page into the APK.
- **Occasional background-playback stutter on Android.** v1.1.1 reworked the playback path (skipping `createMediaElementSource`, pausing `requestAnimationFrame` when hidden, self-healing on `error`) and v1.2 trims rendering work further, which removes most of it, but it is not guaranteed on every device. The Android-side page is published as [`android/assets/index.html`](android/assets/index.html) so you can patch and rebuild; the shell project is not open-sourced yet.
- **The Windows exe releases the embedded page to a temp folder**, so it can't be re-themed without repacking. It embeds the v1.2 page (identical to `index.html`); the Android-only 120 Hz rendering work lives only in `android/assets/index.html`.
- **The web version does not persist imported music** — browser file access is per-session by design: no index, no database, nothing written to disk.
- **Codec support is the browser's.** mp3 / m4a / flac / wav are generally fine; anything else depends on the engine.

## Repository layout

```
index.html                    the whole player (web version, also served by GitHub Pages)
windows/AlbumWall-1.2.exe     Windows launcher (100 KB, embeds the v1.2 page)
android/AlbumWall-1.2.1.apk   Android build (120 Hz rendering + cover / notification info work)
android/assets/index.html     Android page source (APK page + reserved notification commands lyr / close)
docs/demo.gif                 10-second demo
docs/                         screenshots
```

## Build / modify

Edit `index.html` and reload — nothing to install. For the Android side, wire `android/assets/index.html` up to the shell's `LocalMusic` bridge; native → page goes through `window.__playerCmd(c)` with `play`, `pause`, `next`, `prev`, `seek:<ms>`, plus `lyr` (open player in lyrics view) and `close` (close player and pause) in the repo copy; page → native is `LocalMusic.scan()`, `openAllFiles()`, `colorOf()`, `state()` and a few `window.__*` callbacks.

## Credits

Interface and implementation built together with Claude.

## License

MIT
