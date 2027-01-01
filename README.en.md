# Album Wall · 我的专辑墙

**A local music player that fills the whole screen with album artwork.** No playlists, no shuffle — one album after another, the way a cassette plays.

**[▶ Try it in your browser](https://quu-hqy.github.io/album-wall/)** · **[⬇ Download (Windows exe / Android APK)](https://github.com/Quu-hqy/album-wall/releases/latest)** · [中文说明](README.md)

![Scrolling the cover wall, opening an album, lyrics and tracks](docs/demo.gif)

Every album in that GIF is generated in code — 8 demo albums with canvas-drawn covers and synthesized melodies, so the page is playable before you import anything.

## What it is

- **Zero-dependency single HTML file.** No build step, no bundler, no framework, no network calls. `index.html` (~95 KB including an inline 64 px favicon) *is* the whole app: MP3/M4A/FLAC tag parsing, cover extraction, LRC lyrics, layout and playback.
- **165 KB Windows launcher.** A tiny PE executable that ships the same page as an embedded resource, drops it into the temp folder and hands it to the system browser. No Chromium inside — that's why it's 165 KB instead of 100 MB.
- **Android shell.** A WebView app plus a foreground playback service (package `com.album.wall`), so playback survives screen-off. The media notification has five actions — 词 (lyrics) / previous / play-pause / next / ✕ (close) — with the middle three shown when collapsed.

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
| Fullscreen / exit fullscreen | `F` toggles; `Esc` leaves fullscreen (returns to the maximized window; a second `Esc` closes the player) | system gesture |

The wheel is context-aware: on the wall one notch changes albums, inside an album it changes tracks, and over a scrollable list it just scrolls the list.

## Deliberate omissions

1. **No repeat-one, no shuffle.** Playback is a cassette's A/B side: tracks run in order, and when a side ends it stops at the beginning instead of jumping into another album.
2. **No playlists.** The album is the only unit of organisation.
3. **No streaming, no scraping, no tag writing.** Read-only.

## What's new in v1.7.7 (Windows + web + Android)

`windows/AlbumWall-1.7.7.exe` (173,568 bytes), the web `index.html` (99,509 bytes) and `android/AlbumWall-1.7.7.apk` (`versionCode 10707` / `versionName 1.7.7`, 450,854 bytes) ship together.

- **Taskbar icon.** The page's `<link rel="icon">` and `<title>` were sitting inside `<body>`, so Chromium's `--app` window could not pick up the favicon and fell back to the default white wireframe globe on the taskbar. Both are now back inside `<head>`, with `sizes="64x64"` on the icon, so the Edge app window uses the cream turntable artwork.
- **Open with.** On launch the exe registers its current `Applications\AlbumWall-*.exe` entry, the `AlbumWall.MusicFile` ProgID, and `OpenWithProgids` / Capabilities for `.mp3/.m4a/.flac/.wav/.ogg/.aac/.opus` under `HKCU`, cleaning up old version keys; right-clicking a music file → Open with now lists 我的专辑墙. When started with a music file or folder path, the launcher passes it to the page through `?open=` with `--allow-file-access-from-files` and `--autoplay-policy=no-user-gesture-required`; the page imports the selected files, jumps to the matching track and starts playback.
- **Verification.** The new 8-check favicon/open-with suite, the 38 desktop checks, the 42 Android checks and the 18 cover checks all pass. The exe's extracted page md5 is `7301AC0EB03DAAE6D42FC349264A0FEE`; the APK page md5 is `F98159744556B4A56389D1A62E204AC2` and matches `android/assets/index.html`; `aapt2 dump badging` reports `versionCode 10707` / `versionName 1.7.7`.
## What's new in v1.7.6 (Windows + web + Android)

`windows/AlbumWall-1.7.6.exe` (168,960 bytes), the web `index.html` (97,091 bytes) and `android/AlbumWall-1.7.6.apk` (`versionCode 10706` / `versionName 1.7.6`, 450,854 bytes) are rebuilt together under the one-version rule. The web UI is unchanged and the exe was rebuilt only for the version bump; the fix is on Android.

- **Cause.** The home wall, album list and player all request covers for the same album at once, and the old page shared one album-level candidate index between every `<img>`. When one request failed, the images raced over that index; a later one saw the candidates "exhausted", generated the blue placeholder cover and wrote it back to the album, while list thumbnails that had already loaded kept the real artwork. On the native side the whole album shared one cover token pointing at its first track, so a first track without embedded art could not fall back to later tracks with art; transient read errors were also cached as "no cover" permanently.
- **Fix.** Each Android-page image now keeps its own candidate list, request id and retry counter: a failed candidate is retried once with the same URL, then the next track's cover is tried, and only when every candidate fails is the placeholder generated and synced across all views of that album; a late real cover cancels the placeholder fallback. Native scanning and cache restore now register one cover token per track, serialize cover reads per token, and cache only a confirmed "no embedded picture" result while leaving transient errors uncached for retry.
- **Verification.** The new 18-check cover suite passes (concurrent home/player loads, slow-failure retry, flaky 404 retry, no-art fallback, list → player → next track → close flow); the existing 42 Android checks and 38 desktop checks also pass. The page inside the APK (md5 `F98159744556B4A56389D1A62E204AC2`) matches `android/assets/index.html`, and `aapt2 dump badging` reports `versionCode 10706` / `versionName 1.7.6`.

## What's new in v1.7.5 (Windows + web + Android)

`windows/AlbumWall-1.7.5.exe` (168,960 bytes), the web `index.html` (97,091 bytes) and `android/AlbumWall-1.7.5.apk` (`versionCode 10705` / `versionName 1.7.5`, 446,758 bytes) ship together. UI and playback logic are unchanged — this round only replaces the app icon across the three builds and keeps one version number.

- **Windows.** `windows/app.ico` is now a multi-size icon (16 / 24 / 32 / 48 / 64 / 128 / 256 px): the cream top-down turntable centred with tighter margins and rounded transparent outer corners; the exe grows from 37 KB to about 170 KB because of the icon bitmaps.
- **Android.** Every density of `ic_launcher.png` and the adaptive foreground `ic_launcher_foreground.png` uses the same artwork; adaptive background `icon_bg` changes from `#0B0B0F` to the icon's slate `#414247`, and the foreground is scaled into the 66dp safe circle so launcher masks never clip the turntable corners.
- **Web.** A 64 px base64 favicon is embedded in `index.html`'s `<head>`, so tabs and bookmarks show the new icon.
- **Verification.** The rebuilt APK's xxxhdpi launcher and foreground were extracted and checked for clipping; `aapt2 dump badging` reports `versionCode 10705` / `versionName 1.7.5`; the exe icon was extracted and confirmed, and page extraction matches the repository page (md5 `3BA57F45152B531CC45D97D46C2A491D`).

## What's new in v1.7.4 (Windows + web + Android)

`windows/AlbumWall-1.7.4.exe` (37,888 bytes), the web `index.html` (87,350 bytes) and `android/AlbumWall-1.7.4.apk` (`versionCode 10704` / `versionName 1.7.4`, 323,878 bytes) ship together. The Android page itself is unchanged this round and was rebuilt only to keep one version number across all three builds; that number is now defined once in the repository-root `VERSION` file and read by both build scripts, the APK manifest, the release workflow and the docs.

- **Cause.** The exe used to open the Edge/Chrome app window with `--start-fullscreen` — browser-level fullscreen that page JavaScript cannot leave, so F and Esc did nothing and Esc just kept showing the browser's built-in “Press and hold Esc to exit full screen” bubble. On top of that, as long as an old app window stayed open, launching a newer exe handed the URL to the old browser process, so the old `--start-fullscreen` state survived and the new flags were ignored.
- **Fix.** The launcher now kills only the old browser main process that uses the app's dedicated profile (`%LOCALAPPDATA%\AlbumWall\browser`; everyday browser windows are untouched), then starts a fresh instance with `--start-maximized --app=...?aw=1`. The page enters real fullscreen through the Fullscreen API on the first click or key press; `F` toggles between fullscreen and window; `Esc` leaves fullscreen first (the first `Esc` in fullscreen no longer closes the player — exit fullscreen, then a second `Esc` closes it). Leaving fullscreen returns to the maximized window and does not auto-re-enter.
- **Verification.** Real non-headless Edge window: click enters page fullscreen, F exits and re-enters, Esc exits. 15 fullscreen-event checks (including `?aw=1` auto-fullscreen on first click, first key being F not cancelling itself, no auto re-entry after leaving) plus the 38 desktop regression checks all pass; the pages embedded in the exe and APK match the repository sources.

## What's new in v1.7.2 (Windows + web + Android)

`windows/AlbumWall-1.7.2.exe` (36,352 bytes), the web `index.html` (86,405 bytes) and `android/AlbumWall-1.7.2.apk` (`versionCode 8` / `versionName 1.7.2`) ship together, all three with the same three fixes in the page:

- **Player page cut off cover/title/artist.** Cover, title and artist each sized themselves from viewport height alone, so on short windows (e.g. 1536×864) the stack overflowed the centred stage and got clipped top and bottom. The page now records base title/artist sizes and, every time the hero view shows or the window resizes, scales cover and type down together until the whole block fits inside the stage; returning from lyrics/tracks or changing track re-runs it.
- **Background colour changed between fullscreen and windowed.** A resize changes cover width without re-aligning the cover wall's scroll position, so the album nearest the screen centre switched from the current one to its neighbour and the ambient colour jumped to the neighbour's cover colour. `resize` now re-centres the current album first, the open player only refits the hero without re-picking an album, and home `layout()` never switches albums while the player is open.
- **Bilingual lyrics: translation lit up without the original.** Lines sharing the same timestamp used to be two independent lyric rows and lookup only hit the last one. The parser now merges lines within 0.02 s into one group, so original and translation share the same highlight state (`.on` / `.d1` / `.d2` change together) and scroll anchoring uses the group's first line; the translation row uses its own smaller `.tl` class, avoiding the track-row `.tr` styles.

**Verification:** Node + headless Edge driven over CDP against the real page. Desktop: 38 checks (bilingual group highlight/dim, hero fits at 1536×864 / 1280×720 / 1024×600 / 1920×1080, still fits after lyrics round-trip and track change, background colour stays on the current album's colour across resizes). Android: 42 checks with a mocked `LocalMusic` bridge at 393×851 portrait, 360×640 and 851×393 landscape, same three areas all passing. Both packages were checked to embed the same page as the repository source.

## What's new in v1.7.1 (Windows + web)

`windows/AlbumWall-1.7.1.exe` (35,328 bytes) plus the web `index.html`. Android is untouched this round; the APK stays at 1.6.0.

Eight paper cuts found by actually using it on a 53-album, 476-file library, then fixed:

- **Re-import landed on the wrong album.** The saved UI only stored an index (`ai`); once the album count or order shifted (54 → 53 here) index 48 pointed at a different record. `aw_ui_v1` now also stores an album identity `ak` (title + artist) and restores by identity first, index second.
- **The time readout sat at `-0:00`.** Track durations arrive only while playing or probing metadata and used to live in memory only, so a restart lost them. They are now persisted in a small `aw_dur_v1` map ("album|track → seconds", ~10 KB, no rewrite of the multi-MB cover cache); when a duration is genuinely unknown the label shows `--:--` instead of `-0:00`.
- **Toasts covered the controls.** They were bottom-centred, which on the player page means the seek bar plus prev/play/next, and on the wall the `48 / 53` caption. Toasts are now top-centred, clear of everything.
- **The first row of the album sheet was chopped in half** when the list auto-scrolled to the current album. The scroll container now has a gradient mask that only fades in from the top once the list is actually scrolled.
- Faster sheet entrance (0.5s → 0.32s, row cascade 35ms → 18ms).
- The title now shrinks itself until the footer fits, so narrow windows no longer push the play button off-screen.
- Edge's "translate this page?" bubble is suppressed by `--disable-features=Translate,TranslateUI --lang=zh-CN` plus `lang="zh-CN" translate="no"` on the page.
- `Esc` reliably leaves fullscreen: the key handler now exits explicitly instead of letting the page swallow it.

## What's new in v1.7.0 (Windows + web)

`windows/AlbumWall-1.7.0.exe` (34,304 bytes) plus the web `index.html`. Android is unaffected; the APK stays at 1.6.0.

**Lost fullscreen.** The launcher rewritten in v1.6.0 dropped `--start-fullscreen`, so double-clicking the exe opened an ordinary window. It is back, so a cold start is fullscreen again, and the page now toggles fullscreen with `F` (exit with `Esc`) so the web build can do it too.

Two related traps fixed along the way: the launcher never set an assembly version (always `0.0.0.0`), and it uses that version as the "page extracted" stamp — so an upgrade could keep running the previous build's `index.html`. The build script now writes `AssemblyVersion` from the release version (1.7.0.0). Also, if an old app window is still open, launching the exe just hands the URL to the existing browser process and `--start-fullscreen` does nothing — close the old window first.

**Import dropped you back on the wall.** `importEntries()` only called `build()`, never restored the saved UI, so re-importing threw you out of the player. It now calls `applyUI(readUI())`: same album, same track, player open if it was open, `词` / `曲目` view preserved (still paused).

## What's new in v1.6.1 (Windows + web)

`windows/AlbumWall-1.6.1.exe` (33,792 bytes) plus the web `index.html`. The Android page and features are unchanged, so the APK stays at 1.6.0.

**Symptom.** After installing 1.6.0 and using it once, re-importing the same folder turned every album cover into the gradient placeholder drawn by `drawCover()`; not a single real cover survived.

**Cause.** The track-table cache added in v1.6.0 stored text fields only (title, artist, album, duration, lyrics) — **no artwork**. `metaFromCache()` returns `cover: null`, and because a cache hit skips parsing the file entirely, no embedded artwork was ever collected, so every album group had an empty cover list and fell through to the generated placeholder. `saveLib()` then wrote that placeholder back as the album cover, making the damage permanent. First import after a cache wipe looked fine; every import afterwards had no artwork.

**Fix (artwork path only).**

- The cache now also keeps each album group's first file (`firstFile`) and the `data:`-URL album thumbnails saved last time (`blob:` URLs die on reload and are ignored, and placeholders drawn by the previous build carry a `gen` flag so they are never reused as real artwork).
- Covers resolve in four steps: folder artwork → embedded artwork collected during parsing → **read the artwork of that album's first track once** → the previously saved thumbnail → `drawCover()` as the last resort. Real artwork always outranks the cached thumbnail, so a placeholder the old build wrote into the cache can no longer hide it; artwork is per-album, so an import reads at most one extra file per album instead of re-parsing the whole library.
- On restore, if a cached cover is not a `data:` URL (a stale address left by older versions), the toast says how many covers will come back after one re-import, instead of leaving the generated placeholders looking intentional.

## What's new in v1.6.0 (Android + web + Windows)

Android APK (323,878 bytes, `versionCode 7` / `versionName 1.6.0`), the web `index.html` and `windows/AlbumWall-1.6.exe` all ship together.

**Why the notification was still out of sync.** Once v1.5.0 moved audio into the app process, the WebView no longer plays anything — in the background Chromium treats it as a silent page and throttles its timers, so the page's position sampler and its "push state every 5 s" heartbeat stall. The notification and lock screen kept whatever they were told seconds ago, and a track change could leave the previous state behind. System music and QQ Music do not work that way: the **foreground service owns the PlaybackState and the player feeds it the position**, so a busy or throttled UI process cannot drag it behind. v1.6.0 copies that:

- `NativePlayer`'s 250 ms position ticker hands the real position and `isPlaying()` to a new `Clock` callback every fourth tick (1 s), which reaches `PlaybackService.syncPos()`.
- New `PlaybackService.applyState()` only calls `setPlaybackState()` (with speed 1.0 while playing, so the system interpolates), and **never rebuilds the notification** — no once-a-second flicker. The notification is rebuilt only when play/pause flips or metadata changes.
- Play, pause, completion and seeks are synced immediately from `nativeEvent()` instead of waiting for a page heartbeat.
- The page keeps its old push path, but `update()` now compares title / artist / album / cover token / playing state and only re-renders when one of them actually changed.

**Library caching, on all three builds.** The Android shell writes the scanned track list (absolute path, duration, title, artist, album, embedded lyrics per track) to `library.json` in app-private storage. On `onPageFinished` it loads that first, re-registers the tokens against the real files, and calls `window.__restoreLib()` — the wall is drawn instantly, with no MediaStore pass. Missing files are dropped and the cache is rewritten; only a fully empty library falls back to a full scan. The web build and the exe store the track list plus 320 px cover thumbnails in `localStorage`; reopening restores the wall immediately, and pressing play explains that the folder has to be re-attached once (the file handles are session-scoped). Re-attaching matches files by name against the cache and skips tag parsing. All three also remember the last view — album index, track index, whether the player was open, lyrics vs. track list — and restore it paused.

**Windows launcher rewritten.** The page is no longer extracted into `%TEMP%`; it goes to `%LOCALAPPDATA%\AlbumWall\app\index.html` and is opened in Edge/Chrome with a dedicated profile directory, because `file://` localStorage is scoped to the file path — a stable path is what makes the cache survive. `windows/build_exe.ps1` re-runs the exe with `/x` after compiling and compares md5 of the extracted page against the repo copy.

## What's new in v1.5.0 (Android)

Shell rebuilt and signed (APK 319,782 bytes, `versionCode 6` / `versionName 1.5.0`), bundling a 95,747-byte `android/assets/index.html`; same `keystore.jks` as v1.4.0, so it installs straight over it.

**Why v1.4.0 was not enough.** v1.4.0 fixed the hard stop (screen off, ~2 min in, `PLAYING → PAUSED` at a track change). After that the page's clock probe held within 0.2–0.3 s of wall time across minutes with no `pause` / `error` events — yet small dropouts were still audible. The media clock was fine; the **audio output stage** was not. Chromium's media pipeline lives in the WebView renderer, which the system demotes in the background, and the 44.1 kHz → 48 kHz mix into the FastMixer occasionally runs dry.

**What other players do.** System music, QQ Music and friends never output audio from a renderer process: decode and output live in the app process, backed by a foreground service (`mediaPlayback`) plus `AudioManager` audio focus plus a `PARTIAL_WAKE_LOCK`. A stalled UI process cannot touch the sound.

v1.5.0 copies that arrangement:

- New `NativePlayer.java`: `MediaPlayer` with `AudioAttributes(USAGE_MEDIA / CONTENT_TYPE_MUSIC)`, an `AudioFocusRequest` (auto-pause on focus loss, auto-resume on gain) and `setWakeMode(PARTIAL_WAKE_LOCK)`; it reports prepared / playing / pause / seeked / ended / error back to the page.
- The page's queue logic is untouched: `<audio>` is replaced by an `<audio>`-shaped shim (`paused`, `currentTime`, `duration`, `volume`, `play`, `pause`, `load`, `addEventListener`) whose `currentTime` is native position plus a monotonic-clock extrapolation, so the seek bar and lyrics stay smooth; native events re-enter the page under the same names, so `ended → next track`, the five notification buttons and lock-screen progress all reuse existing code.
- Fallbacks: the demo albums are synthesised WAV blobs that MediaPlayer cannot open, so those keep using `<audio>`; a track that fails natively falls back to `<audio>` for that track only.
- "Open with" from a file manager feeds the same path: the external file is registered with the local server and handed straight to `MediaPlayer`.

Verified offline: full `javac` + `d8` rebuild, `node --check` on the page script, and 15 assertions against the shim in isolation with a fake `LocalMusic` bridge (play arguments, position extrapolation, seek, pause, ended, track switch, `blob:` fallback, native-error fallback, volume) — all pass.

## What's new in v1.4.0 (Android)

Shell rebuilt and signed (APK 311,590 bytes, `versionCode 5` / `versionName 1.4.0`), bundling a 90,446-byte `android/assets/index.html`; same `keystore.jks` as v1.3.x, so it installs straight over v1.3.1.

**Background playback stop, measured on a vivo V2445EA / Android 16 over adb:**

- 2:03 into screen-off playback — the exact end of a 2:03 track — `dumpsys media_session` flipped `PLAYING` → `PAUSED`, logcat showed `AudioTrack stop → start → stop`, and the position jumped to 17 s of the next track. Not a slowdown: playback was killed at the track change.
- `dumpsys media.audio_flinger` showed the track running as a Fast track (44.1 kHz → 48 kHz FastMixer, 5.33 ms mix period) with 9 underruns that did **not** grow over 60 s in background — so there is no sustained underrun; the failure is concentrated at the track switch.
- Cause: `audio.preload = 'metadata'` meant every track change had to pull audio from the local HTTP server, while the WebView renderer had already been demoted to background priority. Chromium could not get data in time and stopped the track.

Fixes: `preload = 'auto'` on Android, plus `setTcpNoDelay(true)`, `setSoTimeout(20s)`, a 64 KB output buffer and a 4 → 6 thread pool in the local server. Verified by 6m33s of continuous screen-off playback across 4 tracks with the page's own clock-drift probe staying at 0.2–0.5 s and no `pause` / `error` events.

**Open with / share from the file manager:**

- Two new intent filters on `MainActivity`: `VIEW` (`content` / `file` + `audio/*`, including `OPENABLE`) and `SEND` (`audio/*`), so "Open with" in any file manager and the system share sheet list the app.
- The file is registered with the local server (`content://` resolved through MediaStore, or copied into the app cache when there is no real path), and the page inserts it as a temporary album at the front and plays it. `EXTRA_STREAM` is accepted both as a `Uri` and as a `String`.
- Tested: `file://` and `content://media/...` `VIEW`, plus `SEND` with a string `EXTRA_STREAM`, cold start (process killed) and warm `onNewIntent` — all four play immediately.

`WebView.setWebContentsDebuggingEnabled(true)` is on, and the page logs playback events (`play` / `waiting` / `stalled` / `error` / `ended`, plus a clock-drift probe every 15 s) to logcat under `AWPLAY`, so `adb logcat -s AWPLAY` gives a full timeline if anything misbehaves.

## What's new in v1.3.1 (Android)

Shell rebuilt and signed (new `classes.dex` 45,084 bytes, APK 307,494 bytes, `versionCode 4` / `versionName 1.3.1`), bundling the same 87,755-byte `android/assets/index.html`; signed with the same `keystore.jks` as v1.3.0, so it installs straight over v1.3.0:

- **Six matched action icons, redrawn.** `ic_action_lyrics` (词), `ic_action_prev`, `ic_action_play`, `ic_action_pause`, `ic_action_next` and `ic_action_close` now share one geometry spec: 24 dp canvas, 15 dp solid height, 2.3 dp line weight, rounded corners / round caps, exported at all five screen densities (30 PNGs).
- **System bitmaps replaced.** v1.3.0 used `android.R.drawable.ic_media_*` for previous / play-pause / next — old, fuzzy and mismatched in weight. All five buttons now use the redrawn icons, so strokes, corners and baselines line up inside the notification.
- **Lighter 词 glyph.** The bold Microsoft YaHei glyph was replaced with Noto Sans SC at weight 430, so its stroke contrast sits evenly next to the geometric transport icons.
- **Two-line notification text.** `setSubText(album)` was dropped; the subtitle is simply the page-supplied `Artist - Album` string, avoiding an extra album line on some ROMs.
- **Behaviour unchanged.** Button order, the three-button collapsed layout, the `lyr` / `close` commands and the Android 13+ custom media actions are the same as in v1.3.0.

## What's new in v1.3.0 (Android)

Shell rebuilt and signed (new `classes.dex`, APK 293,477 bytes, `versionCode 3` / `versionName 1.3.0`), bundling the 87,755-byte `android/assets/index.html`:

- **Five-button notification.** `PlaybackService.buildNotification()` now adds 词 / previous / play-pause / next / ✕ in that order; `MediaStyle.setShowActionsInCompactView(1, 2, 3)` keeps the collapsed layout to the middle three. Two white icons were added at all five screen densities: `ic_action_lyrics` (a hand-drawn 词 glyph) and `ic_action_close` (✕).
- **词 button.** A PendingIntent carrying `cmd=lyr` brings `MainActivity` forward; `onNewIntent` forwards the command to the page, where `__playerCmd('lyr')` opens the player in the lyrics view without interrupting playback. If the page is not loaded yet (cold start), the command is parked in `pendingCmd` and sent after `onPageFinished`.
- **✕ button.** On `cmd:close` (or `close` arriving through `MediaSession.Callback.onCustomAction` on Android 13+ system media controls), `PlaybackService` sends `close` to the page (collapse player + pause), releases the wake lock, then calls `stopForeground(true); stopSelf()` to remove the notification and stop the service. A `stopped` flag prevents the page's subsequent paused-state update from posting the notification again.
- **Play/pause action fixed.** It used to send `toggle`, which the page's `__playerCmd` never handled; it now sends `play` or `pause` explicitly.
- **Android 13+ system media controls.** `lyr` and `close` are also registered as `PlaybackState.CustomAction`s, so quick-settings / lock-screen media controls expose the same two buttons.
- **Signing note.** v1.3.0 is signed with the original `keystore.jks` (`CN=Pomodoro Clock`), which differs from the v1.2.1 certificate (`CN=AlbumWall`). If you have v1.2.1 installed, uninstall it before installing v1.3.0 (your local music stays in the system media library); builds from v1.3.0 onward can update in place with the same key.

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

- **v1.3.0 has a different signing certificate from v1.2.1.** v1.2.x was signed in another build (`CN=AlbumWall`), while v1.3.x uses the original local `keystore.jks` (`CN=Pomodoro Clock`). Android will reject installing v1.3.x over v1.2.1 — uninstall the old app first (your music files live in the system media library and are not affected). From v1.3.0 onward (including v1.3.1) the same key allows in-place updates.
- **Android playback moved into the native layer in v1.5.0.** v1.4.0 fixed a full stop (screen off, ~2 min in) but the page's clock probe stayed within 0.2–0.3 s of wall time with no `pause` events, while the audio still had small dropouts — so it was never the media clock, it was the audio output stage: Chromium's media pipeline runs in the WebView renderer, which the system demotes in the background, and the 44.1 kHz → 48 kHz FastMixer buffer occasionally runs dry. v1.5.0 does what every real music player does: decode and output inside the app process via `MediaPlayer`, backed by a foreground service, audio focus and `setWakeMode(PARTIAL_WAKE_LOCK)`, with the WebView reduced to UI through an `<audio>`-shaped shim. Formats MediaPlayer rejects fall back to `<audio>` on the spot, and the demo albums (synthesised WAV blobs) still use `<audio>`.
- **The Windows exe releases the embedded page to a fixed folder** — `%LOCALAPPDATA%\AlbumWall\app\index.html` — and opens it in Edge/Chrome with a dedicated profile (`%LOCALAPPDATA%\AlbumWall\browser`), so the library cache stays out of your everyday browser data. Rebuild it with `windows/build_exe.ps1`; the Android-only 120 Hz rendering work still lives only in `android/assets/index.html`.
- **Scan / import results are cached locally.** On Android the scanned track list (with absolute paths) goes to app-private `library.json`, so the next launch re-registers the tokens from disk and paints the wall without touching MediaStore; deleted files drop out on the next start. The web build and the exe keep the track list plus 320 px cover thumbnails in `localStorage`, so the wall comes back instantly — but browsers hand out no file handles, so playback needs the folder re-attached once (tags then come from the cache, no re-parsing).
- **Codec support is the browser's.** mp3 / m4a / flac / wav are generally fine; anything else depends on the engine.

## Repository layout

```
VERSION                       single source of the version number (exe, APK, release, docs)
index.html                    the whole player (web version, also served by GitHub Pages)
windows/AlbumWall-1.7.7.exe     Windows launcher (~170 KB, embeds the current index.html)
android/AlbumWall-1.7.7.apk   Android build (native MediaPlayer output + five-button notification + scan cache)
android/assets/index.html     Android page source (same page as inside the APK, with lyr / close commands)
docs/demo.gif                 10-second demo
docs/                         screenshots
```

## Build / modify

Edit `index.html` and reload — nothing to install. For the Android side, wire `android/assets/index.html` up to the shell's `LocalMusic` bridge; native → page goes through `window.__playerCmd(c)` with `play`, `pause`, `next`, `prev`, `seek:<ms>`, `lyr` (open player in lyrics view) and `close` (close player and pause); page → native is `LocalMusic.scan()`, `openAllFiles()`, `colorOf()`, `state()` and a few `window.__*` callbacks.

## Credits

Interface and implementation built together with Claude.

## License

MIT
