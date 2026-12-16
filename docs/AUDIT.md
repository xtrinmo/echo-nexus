# Echo Nexus — Reverse-Engineer Audit

Status: living document. Every claim below is from the source unless marked *needs runtime check*.
Last verified green build: run **49732440766** (Android CI, arm64FossDebug) = SUCCESS.

## 1. Architecture map (what each part does)
| Area | Files | Role | Notes |
|---|---|---|---|
| App init | `App.kt` | Hilt Application; startup setup | main-thread work in `onCreate` (see §2) |
| Host/UI | `MainActivity.kt` (2380 LOC) | Compose host + all intents | singleTask; many deep-link filters |
| Player core | `echomusic/`, `playback/` | media3/ExoPlayer playback + MediaSession | media3 `1.7.1` |
| Local media | `localmedia/LocalSongScanner.kt` | MediaStore audio/video scan | scanner exists |
| Network/extract | `innertube/`, `utils/` | YouTube/YouTube Music + PipePipe extractor | PoToken paths |
| Integrations | `discord/`, `listentogether/`, `cloud/`, `ai/` | Discord RPC, Listen Together, cloud, AI | |
| Lyrics | `ui/` lyrics screens | lyrics fetch/sync | |

## 2. Startup / cold start (SLOW risk)
`App.onCreate()` runs on the **main thread** synchronously:
- `CrashHandler.install`, `AppContextHolder.initialize`, `NewEpisodesWorker.schedule`,
  `CipherDeobfuscator.initialize`, `YTPlayerUtils.initialize`.
- Then `applicationScope.launch { initializeSettings(); InnerTubeXResolver.init(); observeSettingsChanges() }`
  — dispatcher not pinned to IO; heavy init here can block the first frame.
- `App.kt:366` uses `runBlocking { … }` inside settings flow — must move off hot path.
**Fix plan:** move all non-critical init off main (Dispatchers.IO / WorkManager), gate
`InnerTubeXResolver.init` behind first paint, make splash a real theme (no blank wait),
render Home skeleton first, hydrate network in background.

## 3. Reliability
- Playlist "songs drop / not detected / not played": matching + pagination miss in
  import/sync path — needs full pagination + unmatched-but-shown + alt-source playback.
- 61 files touch `Thread.sleep` / `runBlocking` / `GlobalScope` / `delay` — audit each
  for main-thread blocking (top offenders: startup + network retries).

## 4. Local media & "default music player" (BROKEN)
- `LocalSongScanner` scans MediaStore, but **no VIEW intent-filter for `audio/*` / `video/*`
  in AndroidManifest** (only `text/plain` exists). => OS/file-manager will NOT offer
  Echo Nexus to open a song/video, and it cannot be the default music player for files.
**Fix plan:** add `<intent-filter>` on `MainActivity` for `ACTION_VIEW` with
`scheme content|file` + `mimeType audio/* | video/*` (+ `MUSIC_PLAYER`/`APP_MUSIC` already
present), then route incoming URI → MediaStore resolve → player queue.

## 5. Dependencies (alpha / old — pinned for green)
- `material3 = 1.5.0-alpha18`, `adaptive = 1.4.0-alpha03` (alpha, pinned).
- Stable `material3 1.5.0` **blocked**: API breaks at
  `AudioDeviceBottomSheet.kt:737` (`rememberSliderState(valueRange=…)`),
  `AppearanceSettings.kt:837` (`Slider` track `sliderState`),
  `ContentSettings.kt:311` (`ExposedDropdownMenu`). Fix these 3 files → upgrade to stable.
- AGP `9.0.0` / Compose `1.10.2` pinned; sanitized upgrade requires the above first.

## 6. APK size
- CI "Universal" artifact = **~142–149 MB** because it bundles **all 4 ABIs**
  (arm64-v8a, armeabi-v7a, x86, x86_64).
- Per-ABI flavors already exist. Shipping **arm64-only** drastically cuts size for
  modern phones. (Exact arm64 size: *needs build*.)
- Release build already has `minifyEnabled` + `shrinkResources` + `crunchPngs=false`.

## 7. Prioritized fix queue (one safe change each, green build proof each)
1. [ ] Add audio/video VIEW intent-filters → default-player + file-open support.
2. [ ] Move `App.onCreate` heavy init off main thread; splash-first; background hydrate.
3. [ ] Fix 3 material3-stable API breaks → upgrade material3 to `1.5.0` stable.
4. [ ] Ship arm64-only Release asset (size win) alongside universal.
5. [ ] Big-playlist pagination/match fix (show unmatched, alt-source playback).
6. [ ] Unify login/sync (YouTube/YTM/Spotify/Discord/EchoConnect) — one account store.
