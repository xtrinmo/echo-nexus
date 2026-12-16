# AGENTS.md — Echo Nexus

This file gives AI agents / Copilot the context to work on this repo safely.

## What this is
**Echo Nexus** is a community-maintained successor to Echo Music (v1.4.12). Goal: keep
every feature and screen, but make it faster, more reliable, more polished and more
premium than the original — without breaking anything.

## Product goals (priority order)
1. **Reliable**: no crash, no 0:00 / stuck playback, no dropped items in big playlists.
2. **Fast**: instant cold start, instant play, no jank, low battery drain.
3. **Polished**: immersive, minimal, Apple/NVIDIA-grade UI.
4. **Complete sync**: one login, all platforms (YouTube, YouTube Music, Spotify, Discord,
   Echo Connect, Listen Together) synced into one system, no duplicates/conflicts.

## Hard rules (DO NOT break)
- **Never leave `main` with a failing build.** Every change must reach green CI
  (`Android CI` workflow, arm64FossDebug) before merge.
- **No blind upgrades.** Do not bump a dependency unless the build is proven green after.
  Current pinned proven-green stack (do not casually change):
  - AGP `9.0.0`, Compose `1.10.2`, material3 `1.5.0-alpha18`, adaptive `1.4.0-alpha03`.
  - material3 `1.5.0` stable is **blocked** by known API breaks (see docs/AUDIT.md);
    upgrading requires code fixes in `AudioDeviceBottomSheet.kt`, `AppearanceSettings.kt`,
    `ContentSettings.kt` first.
- **Do not remove user features** to fix a bug. Fix the bug.
- **No secrets/tokens** in code, logs, commits, or chat.
- One logical change per PR. Small, reviewable, reversible.

## Build & verify (cloud only — phone must not build)
CI: GitHub Actions `Android CI` (workflow_dispatch + push). The workflow installs the
pinned Android NDK, installs the four Rust Android targets, builds all three Rust JNI
libraries for all four ABIs via `rust/build_android.sh`, then builds and packages the
Android app. The Rust build script supports Linux and macOS NDK host toolchains; set
`ANDROID_NDK_HOME` to override automatic SDK/NDK discovery. Do not add local-gradle
steps that exceed phone RAM.

## Quality standard / proof for every task
- State the **problem** and **expected result**.
- Give **proof**: build run link (green), before/after numbers where relevant
  (APK size, cold-start seconds, playlist detect/play counts).
- If something can't be verified, say so — do not guess.

## Key modules (map)
- `App.kt` — Application init (startup cost; keep main-thread work minimal).
- `MainActivity.kt` — UI host + intents (MUSIC_PLAYER / VIEW / MEDIA_PLAY_FROM_SEARCH).
- `echomusic/` — player core; `ui/` — screens; `playback/` — MusicService/session;
  `localmedia/LocalSongScanner.kt` — MediaStore local audio/video scan.
- `innertube/`, `discord/`, `listentogether/`, `cloud/`, `ai/` — integrations.

## How work is split
- **Copilot agent**: docs, templates, small self-contained refactors, test scaffolding,
  issues-in-scope code with clear acceptance criteria.
- **Main manager**: cloud build/release, dependency/correctness decisions, anything
  needing end-to-end verification on device.
