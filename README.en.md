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

## Known issues

- **Occasional background-playback stutter on Android.** v1.1.1 reworked the playback path (skipping `createMediaElementSource`, pausing `requestAnimationFrame` when hidden, self-healing on `error`), which removes most of it, but it is not guaranteed on every device. The Android-side page is published as [`android/assets/index.html`](android/assets/index.html) so you can patch and rebuild; the shell project is not open-sourced yet.
- **The Windows exe releases the embedded page to a temp folder**, so it can't be re-themed without repacking. It embeds the v1.1 page; the Android-side optimisation is not baked into it.
- **The web version does not persist imported music** — browser file access is per-session by design: no index, no database, nothing written to disk.
- **Codec support is the browser's.** mp3 / m4a / flac / wav are generally fine; anything else depends on the engine.

## Repository layout

```
index.html                    the whole player (web version, also served by GitHub Pages)
windows/AlbumWall-1.1.exe     Windows launcher (100 KB, embeds the page)
android/AlbumWall-1.1.1.apk   Android build (local playback optimised)
android/assets/index.html     page extracted from the APK (native bridge reference)
docs/demo.gif                 10-second demo
docs/                         screenshots
```

## Build / modify

Edit `index.html` and reload — nothing to install. For the Android side, wire `android/assets/index.html` up to the shell's `LocalMusic` bridge; the surface is just `scan()`, `openAllFiles()`, `colorOf()`, `state()` and a few `window.__*` callbacks.

## Credits

Interface and implementation built together with Claude.

## License

MIT
