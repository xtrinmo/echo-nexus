# Echo Nexus

**An independent, community-built successor of Echo Music.**

Echo Nexus carries forward everything that made Echo Music great — a beautiful Material You /
Apple-inspired interface, unlimited ad-free streaming, synced lyrics, and deep customization —
and rebuilds the most fragile parts of the playback hot-path in **Rust** for reliability and speed.

> Fork base: **Echo Music `v1.4.12` (173)** — the latest upstream release. Nothing removed; everything refined.
> Build: cloud-built via **GitHub Actions** so you never need a 16&nbsp;GB workstation to compile it.

---

## Why a successor?

Echo Music is excellent, but a few hot paths caused real-world pain:

| Pain | Echo Nexus fix |
|------|----------------|
| `0:00` / `403` playback (WebView PoToken + ExoPlayer prepare chain) | Rust **resolver** (JioSaavn 320k DES → InnerTube VISIONOS / ANDROID_VR 1.65 direct URLs) — **no WebView, no PoToken** |
| Cache / download stalls | Rust **cache** — real files, Range-resume, LRU 2 GB, dual-quality 96k→320k background upgrade |
| Queue lag / OOM | Rust **queue** engine — shuffle/repeat/history, Smart Skip |
| Lyrics drift | Rust **lyrics** — LRCLib staged fallback + word-level timing |
| Recommendations feel static | Rust **brain** — affinity, AI DJ, Offline Mix, Smart Skip |

Everything else that already works (Compose UI, C++ DSP, FFmpeg export, ONNX audio models,
QuickJS, Media3, Room, Coil, Ktor) is **kept and polished**, not thrown away.

---

## Screenshots

| Home | Player | Lyrics |
|------|--------|--------|
| ![Home](Screenshots/Home.png) | ![Player](Screenshots/library.png) | ![Lyrics](Screenshots/lyrics.png) |

| Search | Apple-style | Material You |
|--------|-------------|--------------|
| ![Search](Screenshots/search%20page.png) | ![Apple](Screenshots/Apple%20inspired%20music%20page.png) | ![Material](Screenshots/Material%20you%20music%20page.png) |

---

## Features

- **Unlimited streaming** — YouTube Music + JioSaavn 320 kbps + optional FLAC lossless, with automatic failover.
- **Synced lyrics** — LRCLib + multiple providers, word timing, tap-to-seek, translation.
- **Echo Find** — identify unknown music by mic fingerprint or a lyric line.
- **Video as music** — play YouTube video audio, toggle/hide video, SponsorBlock skip.
- **Podcasts** — PodcastIndex + iTunes + RSS, incl. Bangla shows and live FM.
- **Echo Brain** — offline taste engine, AI DJ, Made-For-You mixes, Smart Skip.
- **Downloads & offline** — real files with resume, background quality upgrade.
- **Audio lab** — 10-band EQ, reverb presets, crossfade, gapless, speed/pitch.
- **Listen Together / Echo Connect** — LAN synced party listening.
- **Widgets, Android Auto, Spotify import, Last.fm & Discord RPC.**
- **Data Saver, Odesli share links, karaoke scoring, Playlist DNA.**

---

## Download

Grab the latest APK from **Actions → Android CI → latest run → Artifacts**
(`Echo-Nexus-Universal-APK`), or from **Releases**.

- `minSdk 26` (Android 8+) · `targetSdk 36` · `arm64-v8a` recommended
- Debug builds are signed with the standard Android debug key (installable, not for store distribution).

---

## Build it yourself

**Cloud (recommended, no local SDK needed):** push to `main` — GitHub Actions builds the APK on an
Ubuntu runner (JDK 21, SDK 37, NDK 28.2). Artifacts are uploaded automatically. Manual trigger:
Actions → *Android CI* → **Run workflow**.

**Local:**
```bash
git clone https://github.com/xtrinmo/echo-nexus
cd echo-nexus
echo "sdk.dir=/path/to/Android/Sdk" > local.properties   # SDK 37 + NDK 28.2.13676358
./gradlew assembleArm64FossDebug     # or assembleUniversalFossDebug
```

You need JDK 21, Android SDK **compileSdk 37**, and **NDK 28.2.13676358**. A machine with ≥8 GB RAM
and ≥10 GB free disk is advised for a full release build.

---

## Tech stack

Versions verified from `gradle/libs.versions.toml` (build green on CI, run `49720123068`).

| Layer | Technology |
|-------|-----------|
| Build | **AGP 9.0.0**, Gradle 9.9.x, KSP 2.3.13, JDK 21 |
| UI | **Kotlin 2.5.0**, Jetpack **Compose 1.10.2**, Material 3 (Material You), Activity 1.12.3, Lifecycle 2.10.0 |
| Playback | **Media3 / ExoPlayer 1.7.1** + Rust AAudio hot-path |
| Hot-path | **Rust** crates: `echo-resolver`, `echo-cache`, `echo-core` (queue), `echo-lyrics`, `echo-brain`, `echo-audio`, `echo-db`, `echo-connect` |
| Audio DSP | **C++** (`echo_dsp`) biquad / reverb / duck |
| Media | **ffmpeg-kit 6.0-2** (MP3/ID3 export), **ONNX Runtime** (beat/VAD), **QuickJS** |
| Data | **Room 2.8.5** (schema v52, 22 entities) + Rust JSON store |
| Network | **Ktor 3.6.1** / OkHttp, **NewPipeExtractor v0.27.1** |
| Images | **Coil 3.3.0** |
| DI | **Hilt 2.60.1** |

---

## Status & roadmap

- [x] Base forked from Echo Music **v1.4.12** (latest upstream)
- [x] Cloud CI build (GitHub Actions) produces an installable APK
- [x] Rust resolver / cache / queue / lyrics / brain crates: `cargo test` green (50 tests)
- [ ] Rust hot-path JNI wiring into the Kotlin service (in progress)
- [ ] arm64/universal release signing + GitHub Releases

---

## Community & contributing

Echo Nexus is an **independent community project** and a spiritual successor to Echo Music.
All credit for the original architecture, design, and features belongs to the **Echo Music** authors.
Contributions, bug reports, and ideas are welcome — open an issue or a PR.

## License

Inherits the same license as the upstream **Echo Music** project (see [LICENSE](LICENSE)).

## Credits

- **Echo Music** team — original app and design
- **NewPipe / BravePipe**, **Media3**, **Jetpack Compose**, **Rust** and the whole open-source ecosystem
- Everyone in the community who keeps ad-free music alive
