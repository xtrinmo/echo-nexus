# Echo Nexus — Handoff / Audit Summary

**Repository:** xtrinmo/echo-nexus  
**Branch:** main  
**Work directory:** /root/echo-nexus-audit  
**Auth:** xtrinmo (GitHub CLI authenticated)

## Project goal

Echo Nexus is an independent, community-built Android music player, evolving from Echo Music (v1.4.12). Goal: keep every feature and screen, but make it faster, more reliable, more polished and more premium than the original — without breaking anything.

- **Upstream/fork origin:** Echo Music (v1.4.12). Echo Nexus is an independent community project and is not an official Echo Music release.
- **Target platform:** Android 8.0+ (API 26+)
- **Product direction:** Reliable · Fast · Polished · Complete sync (YouTube, YouTube Music, Spotify, Discord, Echo Connect, Listen Together)
- **License:** GPL-3.0

## Current status

| Item | Status | Evidence |
|------|--------|----------|
| Git working tree | clean | `git status` clean |
| Branch `main` tracks `origin/main` | verified | `git branch` / `git remote -v` |
| Last commit | `3fbd82f ci: block release publishing without production keystore` | `git log --oneline -5` |
| Last Actions run | Android CI run #49981616153 | `gh run list` |
| Open issues | #15, #17, #19, #20 (+ others) | `gh issue list` |
| Open PRs | none open | `gh pr list` |

## Audit findings so far

| Finding | Detail | Evidence |
|---------|--------|----------|
| `app/reply_next.json` | Unreferenced large JSON dump (~14 KB); looks like YouTube watch-next debug dump | `git grep reply_next` → no matches (exit 1) |
| `app/yt_video_next.json` | Unreferenced large JSON dump (~600 KB) | `git grep yt_video_next` → no matches |
| `app/server.json` | Contains `name: "Metrolist Server"`, `region: "Poland"`, `serverUrl: "wss://metroserverx.meowery.eu/ws"` | `cat app/server.json` |
| `app/server.json` local reference | None | `git grep server.json` → no local code reference |
| `ListenTogetherServers.kt` | Fetches upstream Echo-Music `server.json` and hardcodes `"Metrolist Server"` | `app/src/main/kotlin/com/music/echo/listentogether/ListenTogetherServers.kt:31,40` |
| `server.json` grep exit code | exit 0 (matched the name string) | `git grep -n -E 'reply_next|server\.json|Metrolist Server'` |

## Decisions made so far

### Verified decisions
1. **Do not delete `app/server.json`** — pending user decision. It is not referenced locally but `ListenTogetherServers.kt` hardcodes `"Metrolist Server"` and fetches the upstream Echo-Music `server.json`.
2. **Clean up `app/reply_next.json` and `app/yt_video_next.json`** — both unreferenced; approved for removal on branch `ci/cleanup-unreferenced-jsons` via PR referencing Issue #20.

### Proposals (not yet decided)
- Remove `app/server.json` (pending user decision).
- Create "Echo Nexus" project board (To do / Doing / Done) separate from "Router Phoenix".
- Document Rust JNI / native audio core architecture (Issue #19).

## Repo structure

| Path | Purpose |
|------|---------|
| `app/` | App module; contains `reply_next.json`, `server.json`, `build.gradle.kts`, `src/` |
| `app/src/main/kotlin/com/music/echo/...` | Main Kotlin source |
| `.github/workflows/` | CI workflows |
| `docs/` | Documentation (AUDIT.md, ECHO_CONNECT.md, HANDOFF.md) |
| `gradle/` | Gradle version catalog (`libs.versions.toml`) |

## How build works

### GitHub Actions workflows

| Workflow | Triggers |
|----------|----------|
| `.github/workflows/android-build.yml` | `push` (`main`), `pull_request` (`main`), `workflow_dispatch` |
| `.github/workflows/android-emulator-smoke.yml` | `workflow_dispatch` (input: `run_id`) |
| `.github/workflows/contributors.yml` | `push` (`main`), `workflow_dispatch` |
| `.github/workflows/issue-responder.yml` | `issues` (`types: [opened]`) |
| `.github/workflows/labeler.yml` | `pull_request_target` (`types: [opened, synchronize, reopened]`) |
| `.github/workflows/stale-issues.yml` | `schedule` (`30 1 * * *`), `workflow_dispatch` |

### Local build

Requirements: JDK 21, Android SDK compileSdk 37, NDK 28.2.13676358, Rust toolchain with Android targets.

```bash
git clone https://github.com/xtrinmo/echo-nexus.git
cd echo-nexus
echo "sdk.dir=/path/to/Android/Sdk" > local.properties
chmod +x gradlew
./gradlew assembleArm64FossDebug
```

### Where APK/Artifacts are found

GitHub Actions → Android CI run → **Artifacts** section → download **Echo-Nexus-APKs** ZIP. Variants: `app-arm64-foss-release.apk`, `app-armeabi-foss-release.apk`, `app-x86_64-foss-release.apk`, `app-universal-foss-release.apk`.

## Changed files list

| File | Change |
|------|--------|
| `docs/HANDOFF.md` | Created (this file) |
| `README.md` | Link to `docs/HANDOFF.md` added (pending commit) |

## Known risks / unused / risky files

- `app/reply_next.json` — unreferenced, ~14 KB, safe to remove.
- `app/yt_video_next.json` — unreferenced, ~600 KB, safe to remove.
- `app/server.json` — hardcoded `"Metrolist Server"` in `ListenTogetherServers.kt`; do not delete pending user decision.
- Last Android CI run #49981616153 shows failures — investigate before merge.

## Next steps in order

1. Commit `docs/HANDOFF.md` on a branch, open PR referencing Issue #17.
2. Update README with link to `docs/HANDOFF.md`.
3. Update Issue #17 with comment linking HANDOFF and PR.
4. Branch `ci/cleanup-unreferenced-jsons`, remove `app/reply_next.json` and `app/yt_video_next.json`.
5. Push, open PR referencing Issue #20, wait for Android CI.
6. Report PR link, Actions run link, result.
7. Update `docs/HANDOFF.md` and Issue #17 comment with all results.
8. Do not merge until user approval.

## Secret handling structure

- Secrets come from **GitHub Secrets** (repository settings → Secrets and variables → Actions) and **local config** (`local.properties` for `sdk.dir`).
- No actual secret/token values in HANDOFF, README, Issues, or commits.

## Do not do without approval

- Do not delete files (except approved cleanup of `reply_next.json`/`yt_video_next.json`).
- Do not merge to `main`.
- Do not publish a Release.

## Do-not-do list

- No force-push to `main`.
- No secrets/tokens in code, logs, commits, or chat.
- No blind dependency upgrades.

## Open questions

- Whether to delete `app/server.json` (pending user decision).
- Whether to create separate "Echo Nexus" project board.

## 2026-12-18 — playback fixes in progress

- Owner direction: prioritize a downloadable arm64-v8a Lite APK for Android 11–15; no further audit reports.
- PR #23 branch `fix/spotify-origin-cookie-isolation` contains Spotify-origin-only WebView cookie/WebStorage cleanup and an 8-second cancellable external add-on resolution deadline with YouTube fallback and redacted source-choice logs.
- Follow-up compile-safety correction: `ExtensionManager.fetchStream` is now `suspend`, matching its use of cancellable OkHttp `executeRequest`; commit `8eb49247ed45341559a232478bee4b353e5f49bd`.
- Validation is pending on Actions. No APK, playback pass, merge, or signing claim is made yet.
- Next implementation targets: lazy Automix model initialization, startup/main-thread blocking removal, deferred PoToken WebView warmup, arm64-only Lite packaging, and APK artifact verification.
- Signing: no production keystore values or signing keys were accessed or changed.

## 2026-12-18 — arm64 Lite build path

- Additional playback/startup changes are on `fix/spotify-origin-cookie-isolation`: Automix BeatThis/Silero models now load only after Automix is used; player-start DataStore reads and Discord Room lookup no longer use main-thread `runBlocking`; Coil image-loader creation uses an asynchronous cache-size prefetch with a non-blocking default; PoToken WebView warmup is deferred by 1.5 seconds.
- Playback buffering is bounded to 30s minimum / 90s maximum, with size-priority enabled for low-memory devices.
- Lite build mode: `-PechoLite=true`. The app module excludes ONNX model assets and the app runtime dependency; the playback module uses ONNX Runtime as compile-only so normal/classical DSP fallback remains available without the runtime.
- Android CI is being narrowed to one `arm64-v8a` FOSS Lite APK. Verification now checks the single APK's ABI/native libraries and rejects ONNX model assets or the ONNX Runtime native library.
- The emulator smoke job was switched to an ARM64 Android 15 image to match the APK. This remains pending and may be constrained by hosted-runner ARM emulation.
- No APK size/hash or playback pass is claimed until the artifact and test jobs complete.

## 2026-12-18 — CI handoff / current blocker

- Consolidated implementation is on PR [#24](https://github.com/xtrinmo/echo-nexus/pull/24), branch `fix/arm64-lite-playback`, head `bb3cfa5a3c03e34aca06aa82a9ee435facc51260`.
- PR #23 is closed as superseded. PR #24 includes the dedicated `lite` app/playback product flavor, `-PechoLite=true` packaging switch, ONNX compile-only/runtime exclusion, and CI assertions for no model assets or ONNX Runtime in the APK.
- The Android CI workflow was simplified to one arm64 Lite build/verification and an ARM64 Android 15 emulator smoke. Duplicate build/verification steps were removed.
- Two earlier workflow runs for head `810466e` completed with failure and returned no jobs through the connector. The current head has no associated pull_request run visible to the connector. The connector exposes no workflow-dispatch action.
- Exact manual workflow trigger steps are at the top of Issue #17. Owner must run Actions → Android CI → Run workflow → branch `fix/arm64-lite-playback`.
- No APK artifact, hash, size, emulator pass, or physical playback pass is verified yet. Do not claim delivery until the artifact is downloaded and verified.

## 2026-12-18 — workflow repair

- PR #24 head advanced to `0ab89a42207b5b2df37022633f28a54bfb262776`.
- Fixed duplicate `runtime-smoke` / `release` job definitions and removed a stray shell fragment from `.github/workflows/android-build.yml`; there is now one build job, one ARM64 smoke job, and one guarded release job.
- The release job downloads `Echo-Nexus-Arm64-Lite-APK`, matching the build artifact name.
- Current head has no PR Actions run visible through the connector. Manual dispatch steps remain at the top of Issue #17. APK delivery is still blocked on that run/artifact.


## 2026-12-18 — arm64 Lite delivery session

- Owner's delivery target: one downloadable `arm64-v8a` APK for Android 11–15, online search/playback working, responsive on budget/mid-range phones. No further broad audit.
- Consolidated implementation branch: `fix/arm64-lite-playback`; previous head `bb3cfa5a3c03e34aca06aa82a9ee435facc51260`; PR [#24](https://github.com/xtrinmo/echo-nexus/pull/24).
- Implemented on PR #24: Spotify-origin-only WebView cleanup; cancellable 8-second add-on resolution deadline with YouTube fallback; lazy BeatThis/Silero Automix loading; non-blocking DataStore/Room/image-loader startup paths; deferred PoToken WebView warmup; bounded 30s/90s buffer; arm64-only Lite flavor excluding ONNX runtime and model assets; classical DSP fallback; redacted playback source-choice logs.
- Removed the two app-level orphan ONNX assets after caller search found no loader in the active path. Lite also excludes the playback module's ONNX assets/runtime dependency at packaging time.
- CI trigger adjustment commit `084c55a0905a4313348922a2d4bd55ba6d50581c`: Android CI now includes `fix/arm64-lite-playback` in push branches; release publication is restricted to `main` so feature-branch validation cannot publish.
- Validation as of this note: no Actions run, APK artifact, size, SHA-256, emulator pass, or physical playback pass is verified. The GitHub integration returned no run/status for the push-trigger commit. If no run appears, owner can manually trigger Actions → Android CI → Run workflow → branch `fix/arm64-lite-playback`; no signing secrets are needed for debug-signed CI APK.
- Production Release remains blocked without production signing secrets; never expose or change secret values. Do not call a debug-signed artifact a stable production Release. Physical playback on TECNO Spark 10C remains unverified.

### CI compile-failure correction — 2026-12-18

- A previous run on the superseded branch `fix/spotify-origin-cookie-isolation` at head `d9e77628a7877f5d8e3e439c4afb9fb73dc010a1` stopped before APK packaging: the build job failed during Gradle Kotlin DSL script compilation in the app build script. No APK artifact was produced; emulator and release jobs were skipped.
- On the consolidated delivery branch, moved the Android `plugins {}` block directly after imports in `app/build.gradle.kts`, before `echoLite` and local-properties initialization. This restores Gradle's required plugins-block ordering. Existing dependency, signing and secret configuration was not changed.
- Fix commit: `c482b36c0e7221123a8ac430945c9b5bb2284a6c`.
- Current status remains unverified until Android CI is manually dispatched or a run is otherwise observed. No APK, hash, size, emulator or physical playback pass is claimed.

## 2026-12-18 — Run #90 failure and correction

- Android CI run [#90](https://github.com/xtrinmo/echo-nexus/actions/runs/50181675418) completed **failed**. Rust JNI build and native artifact upload succeeded; required Gradle test/build stage failed during Kotlin DSL script compilation before tests actually ran or APK packaging began.
- Exact failure: `app/build.gradle.kts:228` called `sourceSets.getByName("main").assets.exclude("**/*.onnx")`; Android's assets source-set receiver has no such `exclude` overload, so Gradle reported a receiver type mismatch. This was a build-script compile error, not a unit-test assertion or playback failure.
- Current delivery branch removes that invalid app-level assets exclusion. The two orphan app assets are deleted from source, and the playback module scopes its assets by source set: FOSS/GMS include `src/main/assets`; Lite has an empty asset source set. This is the correct Lite exclusion boundary and avoids the invalid API call.
- The current workflow still builds one arm64 Lite APK, verifies ABI/signature/package/no ONNX runtime or model assets, uploads `Echo-Nexus-Arm64-Lite-APK`, then runs Android 15 ARM64 emulator install/launch smoke. No APK is available from Run #90; no test, APK, signature, emulator or playback pass is claimed.
- Follow-up CI must run on the corrected branch head. Merge and publish only after required tests, APK verification and emulator smoke succeed. Debug signing remains expected when production keystore is absent; do not publish a stable production release in that case.

## 2026-12-18 — Run #90 failure and current retries

- Android CI run [#90](https://github.com/xtrinmo/echo-nexus/actions/runs/50181675418), commit `47328171e88168e579792de9f32ff5ff2791a2a3`, failed in Gradle script compilation at `app/build.gradle.kts:228`: `sourceSets.getByName("main").assets.exclude("**/*.onnx")` is not a supported Android asset-source API. NDK setup, Rust JNI compilation for all ABIs, JNI manifest upload, and Robolectric prefetch passed; required unit tests/build did not execute because Gradle script compilation failed. No APK artifact; only `Rust-Android-JNI-12-ABI` was uploaded.
- The PR head subsequently advanced to `f4a8162261adee87f90066c5dbdd9a8983ba7595`; the current app Gradle file no longer contains the unsupported `assets.exclude` call. That head changed the emulator job to a native ARM64 runner.
- Current push validation: [Run #104](https://github.com/xtrinmo/echo-nexus/actions/runs/50182249813), in progress. Pull-request validation: [Run #105](https://github.com/xtrinmo/echo-nexus/actions/runs/50182256501), queued.
- Do not merge or publish until the current head has passing required tests, successful arm64 Lite APK verification/artifact, and successful ARM64 Android emulator smoke. No APK size/hash/signing verification is available yet.