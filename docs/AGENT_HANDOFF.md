# Echo Nexus — Agent Handoff

> Canonical continuation record. Read this file and [HANDOFF Issue #17](https://github.com/xtrinmo/echo-nexus/issues/17) before doing any work. Update both after every task and before ending a session. If a fact is not evidenced here or by a fresh repository check, treat it as unknown.

## Session record

- **Date/time:** 2026-12-17 16:31 Asia/Dhaka (UTC+06:00)
- **Agent/model:** ChatGPT / GPT-6
- **Goal:** Establish a repo-grounded handoff, link it from README, and open a review PR.
- **Base:** `main` at `3fbd82faaf6c8ede856e3090d4129d56ec830676`.
- **Branch:** `docs/agent-handoff` (created from `main`; PR #18 open).
- **Local checkout:** `/root/echo-nexus-audit` was not available in this execution environment. No local working-tree status is claimed. Repository reads/writes were performed through GitHub.
- **Evidence:** commit [`94c8e09`](https://github.com/xtrinmo/echo-nexus/commit/94c8e09e7a2e0163bf65c985165785c9e3c24b12); [PR #18](https://github.com/xtrinmo/echo-nexus/pull/18); [HANDOFF Issue #17](https://github.com/xtrinmo/echo-nexus/issues/17). PR: [#18](https://github.com/xtrinmo/echo-nexus/pull/18) (open; documentation-only).

## Project goal and origin

Echo Nexus is an independent, community-maintained Android music-player successor/continuation of **Echo Music**. The repository metadata verifies this is a fork; its parent/source repository is [EchoMusicApp/Echo-Music](https://github.com/EchoMusicApp/Echo-Music). README describes the project as a community continuation; `AGENTS.md` describes a goal of preserving the original feature set while improving reliability, speed, polish, and integrations.

- **Target platform:** Android. App namespace: `echo.music.iad1tya`; min SDK 26 (Android 8.0); compile SDK 37; target SDK 36.
- **Stack:** Kotlin, Jetpack Compose, AndroidX Media3/ExoPlayer, Rust/JNI, C++ audio DSP; Gradle/AGP; Room, Hilt, Ktor/OkHttp.
- **Product direction in README:** “Effortless on the surface. Extraordinary underneath.”
- Do not describe cross-platform desktop/mobile clients as implemented; not verified.

## Current status (verified against GitHub)

### Completed
- PR **#14** merged: Rust Android ABI build, blocking tests, and APK packaging.
- PR **#16** merged: Android emulator smoke test and automated verified APK release-note workflow. Merge commit: `d213136fb696217e680e8457d950b8ced89ad997`.
- PR #16 validation is Actions **run #40**, [run link](https://github.com/xtrinmo/echo-nexus/actions/runs/49968705723): Android CI build and Android 15 emulator install/launch jobs succeeded; release job was skipped for the PR event.
- Main contains the production signing guard, commit [`3fbd82f`](https://github.com/xtrinmo/echo-nexus/commit/3fbd82faaf6c8ede856e3090d4129d56ec830676). It fails the Publish Release job before artifact download if `KEYSTORE_BASE64` is empty.
- Main CI **run #42**, [run link](https://github.com/xtrinmo/echo-nexus/actions/runs/49981616153): Rust JNI build, required unit tests, APK verification/upload, and emulator smoke job succeeded. Overall workflow conclusion is **failure** because Publish Release stopped at “Require production release keystore” (expected until signing is configured). Do not report the whole workflow as green.
- The CI build job uploads `Echo-Nexus-APKs`; unit-test and Rust JNI evidence are separate artifacts.

### Pending / open
- Open issues: [#2](https://github.com/xtrinmo/echo-nexus/issues/2) (audio/video VIEW intent), [#3](https://github.com/xtrinmo/echo-nexus/issues/3) (required tests), [#4](https://github.com/xtrinmo/echo-nexus/issues/4) (Last.fm client-embedded secret remediation/rotation), [#5](https://github.com/xtrinmo/echo-nexus/issues/5) (release APK matrix), [#6](https://github.com/xtrinmo/echo-nexus/issues/6) (master audit/rebuild program), [#11](https://github.com/xtrinmo/echo-nexus/issues/11) (Rust USB-audio runtime path), [#13](https://github.com/xtrinmo/echo-nexus/issues/13) (labeler startup failure), [#15](https://github.com/xtrinmo/echo-nexus/issues/15) (R8/Kotlin metadata and APK size), and this handoff [#17](https://github.com/xtrinmo/echo-nexus/issues/17).
- Open PRs: [#1](https://github.com/xtrinmo/echo-nexus/pull/1), [#7](https://github.com/xtrinmo/echo-nexus/pull/7), [#8](https://github.com/xtrinmo/echo-nexus/pull/8), [#9](https://github.com/xtrinmo/echo-nexus/pull/9), [#10](https://github.com/xtrinmo/echo-nexus/pull/10), [#12](https://github.com/xtrinmo/echo-nexus/pull/12). Re-check state before acting.
- Release keystore is not configured/available to the workflow as of run #42; production Release publication is therefore blocked.
- Physical-device install/first-launch validation: **not verified**.
- Last.fm remediation/credential rotation: **not verified; Issue #4 remains open**.

## Audit findings — JSON files and credentials

### `app/reply_next.json`
- File exists at repository root under `app/`.
- Its JSON shape includes YouTube `responseContext`, watch-next response/tracking fields, and related response data. It looks like a captured YouTube watch-next response/debug dump, not a normal application configuration file.
- GitHub code search returned **0 indexed matches** for `reply_next`. This is not equivalent to a local `git grep`.
- **Local reference status: unknown / not verified.** The requested `git grep` was not run in `/root/echo-nexus-audit` because that local path was unavailable here. Do not call the file unused or delete it until local grep and packaging/runtime checks are recorded.

### `app/server.json`
- File exists and contains a small JSON config with `name: "Metrolist Server"`, `region: "Poland"`, and a WebSocket `serverUrl`.
- GitHub code search returned **0 indexed matches** for `server.json` and `Metrolist Server`.
- **Local grep result / exit code: unknown / not verified.** Usage by code or runtime is unknown. Treat this as a configured remote endpoint, not as proven-dead data. Do not remove it.

### Git grep and APK packaging
- Required exact local command:
  ```bash
  git grep -n -E 'reply_next|server\.json|Metrolist Server' -- .
  rc=$?
  echo "exit:$rc"
  ```
- Record the raw output and exit code in this file and Issue #17 after it is run in a real clone. Exit 1 with no matches means no literal matches in tracked files at that commit; it does not prove no indirect/dynamic/runtime use.
- Both JSON files are at `app/` root, not under the default Android source locations `app/src/main/assets/` or `app/src/main/res/`. `app/build.gradle.kts` has no declared custom `sourceSets` block. Therefore these files are **not automatically packaged as Android assets/resources by the default source-set layout**. Final APK inclusion and any custom task elsewhere have **not been verified**; inspect the APK and the full build scripts before concluding.
- `app/yt_video_next.json` also exists and is a large YouTube watch-next response capture. Treat response dumps as potentially stale and containing tracking/visitor data; do not copy their contents into issues or logs.

### Security / credential risks
- `app/build.gradle.kts` lines 49–53 currently define Last.fm key/secret literals and place them into generated `BuildConfig` fields. Values are deliberately omitted here. This is a confirmed client-embedded-secret risk tracked by open Issue #4. Do not paste values into chat, docs, issues, logs, or commits. Rotation/revocation has not been verified.
- GitHub OAuth BuildConfig inputs are read from root `local.properties` first, then environment variables `GH_CLIENT_ID` / `GH_CLIENT_SECRET`.
- Release signing in CI reads GitHub Actions Secrets. Exact names referenced by the workflow/Gradle contract: `KEYSTORE_BASE64`, `STORE_PASSWORD`, `KEY_ALIAS`, `KEY_PASSWORD`. Never store their values in this file or source control.
- Gradle can use a root `keystore.jks` or `app/keystore/release.keystore` for local signing; passwords/alias are consumed from environment variables. Keep keystore files and local configuration untracked.
- Other project properties (for example `FLOW_NEURO_API_KEY`) are read from Gradle project properties. Do not assume all values are secret-free; inspect the source and avoid logging values.
- `app/google-services.json` is present in the repository tree and is used conditionally by the Google Services/Firebase build setup. Review whether its current tracked status is intentional; do not print its contents.

## Decisions

### Verified decisions / existing repository behavior
- Main-branch CI builds Android and Rust JNI components; required unit tests are a blocking step in the workflow.
- PR #16 added a separate Android 15/API 35 x86_64 emulator smoke job and artifact-based release-note generation.
- Production Release publishing now requires `KEYSTORE_BASE64`; without it, the release job intentionally fails before download/publish. The main build and APK artifacts can still succeed.
- CI fallback per-ABI release APKs are debug-key signed and must not be represented as production-signed.
- The four signing secret names listed above are the exact names currently referenced by workflow/Gradle. Do not substitute `KEYSTORE_PASSWORD`; current Gradle reads `STORE_PASSWORD`.
- One logical change per PR; no secrets in source/logs/commits; do not claim a feature/build is verified without evidence.

### Owner instructions (must obey)
- Do **not** delete files without explicit approval.
- Do **not** merge any PR to `main` without explicit approval.
- Do **not** publish or update a GitHub Release without explicit approval.
- Do not trigger rebuilds/reruns merely for convenience; ask/obtain authorization if not already requested.
- Never reveal secret/token values.

### Proposals — not approved decisions
- Remove `app/reply_next.json` or `app/server.json`: **not approved**; first obtain local grep output and prove APK/runtime non-use.
- Move Last.fm signing to a backend and rotate the exposed shared secret: security direction in Issue #4, but provider/account owner action and implementation are pending.
- Configure production signing secrets and verify certificate fingerprint: pending owner-controlled setup.
- Treat the large captured YouTube JSON files as candidates for later cleanup only after reference and history review; no deletion authorized.

## Repository structure

- `app/`: Android application module; source in `app/src/main/kotlin/`, resources in `app/src/main/res/`, assets in `app/src/main/assets/`, JNI libs in `app/src/main/jniLibs/`, native C++ in `app/src/main/cpp/`.
- Kotlin modules included by `settings.gradle.kts`: `core`, `domain`, `playback`, `lyrics`, `metadata`, `innertube`, `lrclib`, `betterlyrics`, `kugou`, `simpmusic`, `youlyplus`, `paxsenixlyrics`, `shazamkit`, `artistvideo`, `canvas`, `echomusiccanvas`, `applecanvas`, `unison`, `usbaudio`, `dsp-core`, `audio-dsp`.
- `rust/`: Rust workspace/crates and `build_android.sh` for Android JNI builds.
- `.github/workflows/`: GitHub Actions workflows.
- `docs/`: audit and integration docs; this file is the canonical AI handoff.
- `scripts/`: emulator smoke script and supporting scripts.
- Root guidance/docs: `AGENT.md`, `AGENTS.md`, `DESIGN.md`, `SETUP.md`, `CONTRIBUTING.md`, `README.md`.
- `Screenshots/`: README/project screenshots.

## Build and CI

### Workflows and triggers
- `.github/workflows/android-build.yml` — **Android CI**; push to `main`, PR targeting `main`, or manual `workflow_dispatch`. Builds Rust JNI for four Android ABIs, runs required tests, assembles/audits APKs, runs emulator smoke, uploads artifacts, then attempts Release publication on non-PR events. Build job timeout: 90 minutes.
- `.github/workflows/android-emulator-smoke.yml` — manual only; takes a successful Android CI run ID, downloads its existing `Echo-Nexus-APKs` artifact, then installs/launches on Android 15/API 35 x86_64 emulator. It does not rebuild APKs.
- `.github/workflows/contributors.yml` — push to `main` or manual; updates the README contributors section and pushes a bot commit. Latest observed run for the signing-guard push failed; exact cause not verified.
- `.github/workflows/issue-responder.yml` — on new issue opened; posts an acknowledgement.
- `.github/workflows/labeler.yml` — on PR opened/synchronized/reopened; applies labels. Issue #13 tracks observed `startup_failure`.
- `.github/workflows/stale-issues.yml` — daily schedule (`30 1 * * *`, UTC) or manual; marks/closes stale issues.

### Local build (workstation, not phone)
Repository guidance specifies JDK 21, Android SDK/compile SDK 37, Android NDK `28.2.13676358`, and Rust Android targets. Configure `local.properties` with `sdk.dir`; never commit local config.
- Per-ABI debug example from README: `./gradlew assembleArm64FossDebug`
- Universal FOSS debug example: `./gradlew assembleUniversalFossDebug`
- Universal GMS debug example from `AGENTS.md`: `./gradlew assembleUniversalGmsDebug`
- CI Rust JNI step: `bash rust/build_android.sh`
- CI required tests: `:core:testDebugUnitTest`, `:lyrics:testDebugUnitTest`, `:app:testUniversalGmsDebugUnitTest`
- CI release APK fallback tasks (when release keystore secret is absent): `assembleArm64FossRelease`, `assembleArmeabiFossRelease`, `assembleX86_64FossRelease`, `assembleUniversalFossRelease` (minified, debug-signed).
- With signing configured, workflow also defines `assembleUniversalGmsRelease`; do not assume the resulting release was published unless the release job is green.

### Artifacts and outputs
- APK build output: `app/build/outputs/apk/**/*.apk`.
- CI APK artifact: `Echo-Nexus-APKs` (four expected ABI APK variants in the audited fallback path).
- Other artifacts: `Rust-Android-JNI-12-ABI`, `Echo-Nexus-Unit-Test-Reports`, and `Echo-Nexus-Emulator-Smoke-Log`.
- Run #42 shows the APK verification/upload steps succeeded; its Release job failed at the keystore guard. Do not call that workflow fully green.
- No exact APK size/hash is recorded in this handoff; fetch the artifact or inspect the run summary before quoting one.

## Changed files and current state

- Prior main commit `3fbd82f`: only `.github/workflows/android-build.yml` changed (+11 lines), adding the production keystore guard. No app source changed in that commit.
- This handoff task is intended to change only `docs/AGENT_HANDOFF.md` and `README.md` on branch `docs/agent-handoff`.
- At this point, no source files, JSON files, secrets, release assets, or APKs have been modified by the handoff task.
- Local working tree state: **unknown / not available** (no local checkout mounted). Verify with `git status --short --branch` in the owner's clone.
- Main HEAD observed before this documentation branch: `3fbd82faaf6c8ede856e3090d4129d56ec830676`.

## Known risks / files needing review

1. Last.fm shared secret embedded in `app/build.gradle.kts` and BuildConfig; Issue #4.
2. Release job intentionally fails until production signing secret is configured; run #42 evidence.
3. `app/reply_next.json`, `app/yt_video_next.json`: captured YouTube watch-next response data with tracking/visitor fields; usage unknown.
4. `app/server.json`: Metrolist Server endpoint config; usage unknown.
5. `app/google-services.json` is tracked; verify intended exposure/configuration.
6. R8/Kotlin metadata compatibility and APK size follow-up: Issue #15.
7. Labeler `startup_failure`: Issue #13.
8. Physical-device verification is not established by emulator success.

## Exact next steps (in order)

1. In the real clone at `/root/echo-nexus-audit`, run the exact `git grep` command above and record raw output plus exit code here and in Issue #17.
2. Search references to `server.json` and the endpoint through all source/build scripts; inspect packaged APK contents before classifying either JSON as unused.
3. Continue Issue #4: plan a safe Last.fm credential rotation/remediation without printing or committing values.
4. Resolve the signing setup only with owner-controlled keystore creation/secret configuration; verify certificate fingerprint and then observe a fresh authorized workflow run.
5. Address remaining open issues/PRs in their own scoped tasks; re-check state before work.

## Session close checklist / do not do

- Before starting: read this file and [Issue #17](https://github.com/xtrinmo/echo-nexus/issues/17).
- After every task and before ending: update this file and Issue #17 with timestamp, agent/model, goal, evidence, branch/working-tree/build state, findings, exact next step, do-not-do list, and open questions.
- **Do not** delete files, merge to `main`, or publish/update a Release without explicit owner approval.
- **Do not** expose secrets, infer local grep output, claim an unverified file is unused, or call a build green when a job failed.
- **Open questions for owner:** Please provide the raw local `git grep` output/exit code; confirm whether/when production signing secrets will be configured; confirm owner-controlled Last.fm rotation status.


## 2026-12-17 — arm64-v8a-first audit (read-only)

### Owner direction
- Primary engineering target is **arm64-v8a** for budget/mid-range Android 11–15+ devices with low-to-mid RAM.
- Do not spend refinement effort on armeabi-v7a, x86, or x86_64 yet. Keep them out of the immediate optimization/test scope; no ABI configuration has been changed.
- No fixes, merges, deletions, Release publishing, secret changes, or device installs were performed in this audit.
- Installed APK identity is still unknown pending owner screenshots and APK filename/source. TECNO Spark 10C is one real-device sample, not the only target.

### Repository/build configuration (main at 3fbd82f)
- `app/build.gradle.kts`: namespace `echo.music.iad1tya` (line 34); compileSdk 37 (35); minSdk 26 (40); targetSdk 36 (41); versionCode 173 / versionName 1.4.12 (42–43).
- Product flavors: dimensions `abi` and `variant` (89); `foss` and `gms` variants (92–102); ABI flavors `universal`, `arm64`, `armeabi`, `x86`, `x86_64` (104–127). arm64 flavor filters to `arm64-v8a` (108–112).
- Release build enables minification and resource shrinking (lines 159–160). JNI libraries use legacy packaging (218); META-INF exclusions at 223–229.
- Workflow `.github/workflows/android-build.yml` currently builds four FOSS release APKs serially (lines 177–182): arm64, armeabi-v7a, x86_64, universal. It does not build a separate x86 APK; universal contains x86. Workflow verification expects exactly four APKs (191–195) and verifies the expected ABI directories and three required JNI libraries (206–245).
- CI also builds Rust JNI libraries for all configured Android ABI targets (workflow lines 52 onward); that work is broader than the owner's new arm64-first priority. No workflow changes made.

### Latest CI artifact evidence — run #46
- [Run #46](https://github.com/xtrinmo/echo-nexus/actions/runs/50064428520) is a successful **pull_request** Android CI run at commit `d2f6684bc680a94e31a3ea47c6f1d3df43d6298c`, not a main-branch build at current main `3fbd82f`. Treat its APK measurements as evidence for that PR commit only.
- Build job: [job 154343340579](https://github.com/xtrinmo/echo-nexus/actions/runs/50064428520/job/154343340579). Rust JNI build, required unit tests, APK build, APK count/size/SHA/signature/ABI verification, and upload succeeded. Android 15 x86_64 emulator universal APK install/launch smoke succeeded. Release job was skipped (PR event).
- `Echo-Nexus-APKs` artifact archive size: 475,365,350 bytes (all four APKs, not the APK size).
- Exact APK measurements from build log:
  - arm64: 104,952,133 bytes (101M); SHA-256 `3e9e1df6185020b0c07e5427436f7dee2133bfd98644042653c85278f68077c0`; ABI directory only `arm64-v8a`.
  - armeabi-v7a: 103,920,780 bytes (100M); SHA-256 `728c4164a43d91edf7539cca726f214b2370d049824ea239665a5a42122abadf`.
  - universal: 173,182,165 bytes (166M); SHA-256 `d11c04f9a6ea70376ec17d5135533e1b8613996fcbb5feb8a0b54a4d7d0c7d51`; ABI dirs arm64-v8a, armeabi-v7a, x86, x86_64.
  - x86_64: 107,932,751 bytes (103M); SHA-256 `1f34a600e9ef12f8d3f672cff87a24a681277a41dda7e18296c2091fd8bff96e`.
- All four APKs were v2-signature verified with the CI debug certificate; these are not production-key-signed release APKs.

### arm64 APK size breakdown (run #46)
CI ZIP analysis for `app-arm64-foss-release.apk` (1,489 entries; uncompressed / compressed bytes):
- `lib/`: 49,980,448 / 21,319,225
- `assets/`: 45,793,782 / 32,819,198
- `com/`: 33,426,790 / 13,324,082
- `res/`: 29,849,838 / 23,286,082
- `classes.dex`: 11,530,828 / 5,297,279
- `classes3.dex`: 8,239,068 / 3,458,408
- `resources.arsc`: 3,831,740 / 3,831,740
Largest individual entries:
- `lib/arm64-v8a/libonnxruntime.so`: 28,637,280 / 10,573,089
- `assets/beat_this_final0_q8.onnx`: 23,138,816 / 19,526,407
- `assets/beatthis/beat_this_small.onnx`: 10,499,000 / 8,008,920
- `lib/arm64-v8a/libavcodec.so`: 10,153,232 / 5,647,358
- `assets/vocals_umxhq_int8.onnx`: 9,054,206 / 3,203,798
- Kuromoji IPADIC dictionary files under `com/atilika/kuromoji/ipadic/` are also individually large (for example tokenInfoDictionary.bin 9,411,048 / 2,845,158).
- Fonts `res/fU.ttf` and `res/au.ttf` are 4,607,592 / 2,743,362 and 3,997,148 / 2,350,812 respectively.
- Interpretation: APK size is not primarily caused by extra ABIs in the arm64 split. The largest cost centres are ONNX Runtime/native media libraries, bundled ONNX models, Japanese tokenizer dictionary data, fonts/resources, and DEX. No asset/library has been classified as unused; usage analysis is still required before any removal.

### Native libraries
- Workflow verifies `libecho_dsp.so`, `libusbaudio_driver.so`, and `libecho_metadata.so` exist for each ABI (workflow lines 237–245).
- Source tree has arm64 JNI libraries: `app/src/main/jniLibs/arm64-v8a/libecho_metadata.so` (1,774,816 bytes), `audio-dsp/src/main/jniLibs/arm64-v8a/libecho_dsp.so` (357,744 bytes), and `usbaudio/src/main/jniLibs/arm64-v8a/libusbaudio_driver.so` (465,520 bytes). These source-file sizes are not identical to final packaged sizes after stripping/compression.
- CI logs show additional arm64 shared objects in the final app including ONNX Runtime, FFmpeg/FFmpegKit components, QuickJS, and libc++ shared runtime. Exact final APK inventory should be extracted from the arm64 APK artifact if a complete .so list is needed; the present size audit reports the largest entries and category totals, not every library.
- No claim that any bundled native library or model is unused.

### Android compatibility / foreground service audit
- Manifest declares `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_MEDIA_PLAYBACK`, `FOREGROUND_SERVICE_DATA_SYNC`, `POST_NOTIFICATIONS`, and `MusicService` with `android:foregroundServiceType="mediaPlayback"` (manifest lines 6, 14–16, 499–508). MusicService creates its low-importance notification channel and installs a Media3 `EchoNotificationProvider` (MusicService around lines 1317–1333).
- MainActivity requests `POST_NOTIFICATIONS` on Android 13+ in `onStart()` (MainActivity around lines 333–345). Media-session notifications are exempt from Android 13 notification permission behavior; if permission is denied, FGS must still have a notification and user visibility differs (Android docs).
- Android 11 / API 30: minSdk 26 means install/runtime compatibility is allowed. Android 11 foreground-service type requirements are relevant to camera/microphone; music playback is a declared mediaPlayback service. Test notification channel and lock-screen/media controls.
- Android 12 / API 31 and 12L / API 32: because targetSdk is 36, app is subject to background-FGS-start restrictions on these OS versions. User-initiated playback from visible UI/notification/widget should be tested; invalid background starts can throw `ForegroundServiceStartNotAllowedException`. MusicService has a catch/log hook for this exception (around lines 1208–1217 and listener around 1248–1258); presence of a catch is not proof all call paths are safe.
- Android 13 / API 33: POST_NOTIFICATIONS runtime permission applies to ordinary notifications; media-session notifications are exempt, but if denied they are not shown in the normal notification drawer in the same way. Test both granted and denied states, while confirming media playback still starts and controls work.
- Android 14 / API 34: targetSdk 36 triggers typed-FGS requirements. Manifest has the mediaPlayback service type and specific permission. Validate runtime service promotion and notification behavior; missing type/permission can cause MissingForegroundServiceTypeException or SecurityException. Also separately inspect microphone FGS use paths; manifest declares microphone type permission and two microphone services.
- Android 15 / API 35: targetSdk 36 triggers restrictions preventing mediaPlayback/dataSync FGS launches from BOOT_COMPLETED receivers. The playback service should start from user interaction; audit any boot receiver paths. dataSync FGS operations have a six-hour per-24-hour timeout for target 35+; this affects download/export services if they run as dataSync, not ordinary mediaPlayback. No evidence yet of a confirmed Android 15 playback incompatibility.
- Current Media3 version is 1.7.1 (version catalog). AndroidX release notes say 1.7.1 is the same code as 1.6.1 (May 2025); current stable listed by AndroidX docs on this audit date is 1.11.1 (Nov 25, 2026). This is a dependency-age/maintenance flag, not proof that 1.7.1 causes the playback failure. Any upgrade needs compatibility review and API-level regression tests; no upgrade made.

### Performance / buffer observations
- MusicService DefaultLoadControl uses 360,000 ms min/max buffer, 150 ms startup threshold, 500 ms rebuffer threshold (MusicService around lines 2455–2460). Six minutes is a time target, not six minutes of preallocated RAM; actual memory depends on bitrate, allocator, source and buffering behavior. It can nevertheless increase sustained buffering/network/memory pressure and should be benchmarked on low-RAM arm64 devices, not changed by guess.
- AudioTrack PCM buffer is configured around 750–1,200 ms (MusicService around lines 5931–5937); comments associate this with analysis/render allocation and GC resilience. Profile audio underruns, GC, memory, CPU and thermal behavior before altering.
- Release build enables R8 minification and resource shrinking. Image-loading and Compose recomposition have not yet been profiled; no measured startup/jank/RAM numbers exist.

### Proposed arm64-first test matrix (plan only; not run)
- API 30 / Android 11, API 31 / Android 12, API 32 / Android 12L, API 33 / Android 13, API 34 / Android 14, API 35 / Android 15.
- Prefer arm64-v8a physical devices for native ABI verification. Emulator images on available CI runners may be x86_64; these can validate OS behavior but do not substitute for arm64 native-device tests. Add at least one low-RAM arm64 physical device per relevant OS band / test-farm slot where available.
- At every API: cold start/time-to-first-frame, local/downloaded audio, online audio, background/lock-screen playback, notification permission allow/deny, Bluetooth route, interruption/audio focus, process death/restart, queue transitions, repeated track skip, long playback, low-storage/network loss, and service restart.
- Performance gates to define and measure: cold/warm startup p50/p95; tap-to-audio p50/p95; UI frame jank/slow frames; peak and steady-state PSS/RSS; Java/Kotlin/native heap; GC pause frequency; CPU/thermal/battery; audio underruns/rebuffer count; APK download/install size. Set numeric acceptance targets only after baseline measurements on representative budget devices.
- Keep owner’s TECNO Spark 10C as one real-device validation sample, not the sole release gate.

### Next steps
1. Wait for owner screenshots / APK filename/source to identify the installed build; do not replace/uninstall it.
2. Continue arm64-only read-only dependency/native/asset inventory and identify candidate optimization opportunities with evidence; no deletion without explicit approval.
3. Inspect boot receiver and Media3 foreground-service start/resumption call paths for Android 12–15.
4. Obtain full arm64 APK artifact inventory and profile startup, memory, Compose/image jank and playback buffer behavior.
5. Propose an arm64-focused CI/test matrix separately; do not change workflows or ABI outputs until owner approval.
6. Keep Issue #17 open permanently. This handoff update is on the existing `docs/agent-handoff` branch/PR #18, not merged to main.

## 2026-12-17 — Section A: large assets / AI model investigation (read-only)

### Scope and provenance
- Built on the earlier arm64 audit; no model, font, dictionary, native library, Gradle dependency, source file, workflow, or Release asset was removed or changed.
- APK evidence is from Android CI run [#46](https://github.com/xtrinmo/echo-nexus/actions/runs/50064428520), PR commit `d2f6684bc680a94e31a3ea47c6f1d3df43d6298c`, not main HEAD `3fbd82f`.
- The APK artifact archive is 475,365,350 bytes. The full archive exceeds the available artifact-materialization limit, so this pass did not extract every APK entry. Previously recorded run #46 ZIP analysis provides exact compressed/uncompressed values for the largest entries; GitHub main tree blob sizes provide exact repository source sizes for other files. Where per-entry APK compression or mapping was not exposed, it is marked unknown rather than guessed.

### A.1 Model inventory and active paths

| Asset | Repository path / source bytes | APK path / run #46 size | Active code evidence and load behavior |
|---|---|---|---|
| Beat This! small0 network | `playback/src/main/assets/beatthis/beat_this_small.onnx`, 10,499,000 B | `assets/beatthis/beat_this_small.onnx`; 10,499,000 uncompressed / 8,008,920 compressed | **Active** automix beat/downbeat network. MusicService reads it in `scope.launch(Dispatchers.IO)` at lines 1853–1877. |
| Beat This! log-mel front end | `playback/src/main/assets/beatthis/mel_spectrogram.onnx`, 302,301 B | `assets/beatthis/mel_spectrogram.onnx`; exact APK compressed size not in recorded log | **Active** with small0 network; same IO loader. Both sessions are created in `BeatThisTracker` lines 26–38. |
| Silero VAD | `playback/src/main/assets/silero/silero_vad.onnx`, 2,204,103 B | `assets/silero/silero_vad.onnx`; exact APK compressed size not in recorded log | **Active optional** voice-activity detector for automix vocal timing. Loaded after Beat This! succeeds, inside the same IO coroutine at MusicService lines 1894–1900. Failure is caught; voice timing is omitted. |
| Beat This! final0 Q8 | `app/src/main/assets/beat_this_final0_q8.onnx`, 23,138,816 B | `assets/beat_this_final0_q8.onnx`; 23,138,816 uncompressed / 19,526,407 compressed | **No active MusicService load found.** Separate app `smart/BeatTracker.kt` declares `MODEL_ASSET`, but its private `session()` is not called by the class's own code; the active service instead instantiates playback-module `BeatThisTracker` with small0. Strong dead/incomplete asset candidate, but not removed. |
| Vocal separation model | `app/src/main/assets/vocals_umxhq_int8.onnx`, 9,054,206 B | `assets/vocals_umxhq_int8.onnx`; 9,054,206 uncompressed / 3,203,798 compressed | **No loader/caller identified in the active service path.** Do not confuse with Silero VAD. The source `StemSeparator` expects a map of four Spleeter models; this single asset is not loaded by that class in the inspected paths. Strong orphan candidate; not removed. |

Primary code:
- [MusicService model initialization, IO dispatcher and graceful catch](https://github.com/xtrinmo/echo-nexus/blob/main/app/src/main/kotlin/com/music/echo/playback/MusicService.kt#L1853-L1900)
- [BeatThisTracker creates mel + network ONNX sessions](https://github.com/xtrinmo/echo-nexus/blob/main/playback/src/main/kotlin/echo/music/iad1tya/playback/audio/BeatThisTracker.kt#L26-L38)
- [BeatAnalyzer optional tracker and VAD](https://github.com/xtrinmo/echo-nexus/blob/main/playback/src/main/kotlin/echo/music/iad1tya/playback/audio/BeatAnalyzer.kt#L777-L784)
- [BeatAnalyzer fallback to onset/DSP statistics if tracker absent or fails](https://github.com/xtrinmo/echo-nexus/blob/main/playback/src/main/kotlin/echo/music/iad1tya/playback/audio/BeatAnalyzer.kt#L499-L540)
- [Silero detector session](https://github.com/xtrinmo/echo-nexus/blob/main/playback/src/main/kotlin/echo/music/iad1tya/playback/audio/VocalDetector.kt#L17-L47)
- [Separate app BeatTracker model path](https://github.com/xtrinmo/echo-nexus/blob/main/app/src/main/kotlin/echo/music/iad1tya/playback/smart/BeatTracker.kt#L12-L58)
- [StemSeparator requires four model byte arrays](https://github.com/xtrinmo/echo-nexus/blob/main/playback/src/main/kotlin/echo/music/iad1tya/playback/audio/StemSeparator.kt#L15-L39)

### A.2 Native/media runtime and other large data

| Component | Repository source / dependency | APK evidence | Use / load assessment |
|---|---|---|---|
| ONNX Runtime | `com.microsoft.onnxruntime:onnxruntime-android:1.28.0` in app Gradle line 372 and playback Gradle lines 46–49 | `lib/arm64-v8a/libonnxruntime.so`, 28,637,280 uncompressed / 10,573,089 compressed | Needed by active Beat This! and Silero sessions. Native runtime is first initialized when `OrtEnvironment.getEnvironment()` is reached from model constructors, currently on the IO model-load coroutine. It is packaged even when no AI feature is used. |
| FFmpeg / FFmpegKit | app Gradle line 370: `libs.ffmpeg.kit.audio` | `lib/arm64-v8a/libavcodec.so`, 10,153,232 / 5,647,358; other FFmpeg .so sizes not available from the recorded APK summary | No direct FFmpegKit callsite was identified in the examined active paths. Main playback is Media3; automix `AudioDecoder` uses Android `MediaCodec`; `LocalFileDownloader` uses OkHttp. Treat FFmpegKit as a removable candidate only after exhaustive symbol/reference and dependency checks. |
| Kuromoji IPADIC | app Gradle line 323: `libs.kuromoji.ipadic` | `com/atilika/kuromoji/ipadic/`; `tokenInfoDictionary.bin` 9,411,048 / 2,845,158; complete dictionary total not recorded | Library is a Japanese morphological analyzer. The exact user-facing caller/initialization thread was not established in this pass; preserve until Japanese lyric/search use and dictionary data dependencies are traced. |
| QuickJS | app Gradle line 371: `io.github.dokar3:quickjs-kt-android:1.0.14` | QuickJS native library exact APK name/size not available in recorded APK summary | User-visible community JS add-on/module execution. `QuickJsExecutor.loadModule()` runs on `Dispatchers.Default`; ModuleManager uses IO for network/cache work. Not needed for ordinary YouTube playback unless a selected add-on is used. |
| Google Sans Flex | `app/src/main/res/font/google_sans_flex.ttf`, 4,607,592 B | APK `res/fU.ttf` matches size: 4,607,592 / 2,743,362 | User-selectable font. |
| Sans Flex | `app/src/main/res/font/sans_flex.ttf`, 3,997,148 B | APK `res/au.ttf` matches size: 3,997,148 / 2,350,812 | User-selectable font. |
| Other source fonts | `dot_gothic_16.ttf` 2,069,236 B; `inter.ttf` 876,576 B; `jetbrains_mono.ttf` 187,208 B; `plus_jakarta_sans.ttf` 176,288 B; `outfit.ttf` 110,884 B; `bbh_bartle_regular.ttf` 17,880 B | Exact APK inclusion/mapping/entry compression not separately exposed | FontSelectionScreen exposes System, Google Sans, Sans Flex, Outfit and Plus Jakarta Sans. Theme default is System; bundled families are selected on demand. Do not assume all source fonts survive release resource shrinking. |
| Rust metadata | `app/src/main/jniLibs/arm64-v8a/libecho_metadata.so`, 1,774,816 B source | APK `lib/arm64-v8a/libecho_metadata.so`; individual final size not separately reported | Loaded when `NativeMetadataCleaner` is first referenced by `MetadataCleaner.clean()`. Kotlin cleaner fallback remains if native load fails or native result is null. Not a stream decoder. |
| Rust DSP | `audio-dsp/src/main/jniLibs/arm64-v8a/libecho_dsp.so`, 357,744 B source | APK `lib/arm64-v8a/libecho_dsp.so`; individual final size not separately reported | `NativeDspBridge` declares System.loadLibrary, but active `DspControllerImpl` builds Kotlin Media3 AudioProcessors and no call from that controller to NativeDspBridge was found. Native bridge's full production call graph remains unverified. |
| USB audio | `usbaudio/src/main/jniLibs/arm64-v8a/libusbaudio_driver.so`, 465,520 B source | APK `lib/arm64-v8a/libusbaudio_driver.so`; individual final size not separately reported | Loaded when `UsbAudioDriver` initializes through `UsbDacManager`; specific USB DAC path only. Without native library, JVM-style parser fallback exists but Android native stream operations return no stream; built-in Media3 phone-speaker playback does not use this USB path. |

Code evidence:
- [app Gradle dependencies](https://github.com/xtrinmo/echo-nexus/blob/main/app/build.gradle.kts#L320-L372)
- [playback ONNX dependency](https://github.com/xtrinmo/echo-nexus/blob/main/playback/build.gradle.kts#L46-L49)
- [QuickJS executor load on Default dispatcher](https://github.com/xtrinmo/echo-nexus/blob/main/app/src/main/kotlin/echo/music/iad1tya/data/sources/module/QuickJsExecutor.kt#L47-L90)
- [Font selection default and supported bundled families](https://github.com/xtrinmo/echo-nexus/blob/main/app/src/main/kotlin/com/music/echo/ui/screens/settings/FontSelectionScreen.kt#L64-L110)
- [Theme selects System font by default preference](https://github.com/xtrinmo/echo-nexus/blob/main/app/src/main/kotlin/com/music/echo/ui/theme/Theme.kt#L24-L59)
- [Metadata native fallback](https://github.com/xtrinmo/echo-nexus/blob/main/metadata/src/main/kotlin/com/music/echo/metadata/cleaner/MetadataCleaner.kt#L8-L10)
- [Native metadata library load](https://github.com/xtrinmo/echo-nexus/blob/main/metadata/src/main/kotlin/com/music/echo/metadata/cleaner/NativeMetadataCleaner.kt#L5-L14)
- [Kotlin DSP controller builds Media3 processors](https://github.com/xtrinmo/echo-nexus/blob/main/audio-dsp/src/main/kotlin/echo/music/dsp/controller/DspControllerImpl.kt#L63-L100)
- [USB driver native load and fallback](https://github.com/xtrinmo/echo-nexus/blob/main/usbaudio/src/main/kotlin/echo/music/usbaudio/UsbAudioDriver.kt#L18-L65)

### A.3 Thread/startup/performance interpretation
- The active Beat This! + Silero models are read and initialized in `Dispatchers.IO`, not the main thread (MusicService 1853–1900). However, the current code attempts this model initialization unconditionally when MusicService is created, not only after the user enables Smart Crossmix/automix. This can compete for CPU and native memory during service startup/playback even if the user never uses automix. It is a plausible avoidable cost, not a proven cause of the owner's playback failure.
- Beat analysis itself uses a two-thread, below-normal-priority `analysisDispatcher` (MusicService 369–390) and may fetch/decode audio for analysis. It is not the ordinary Media3 stream decoder.
- `beat_this_small` + `mel_spectrogram` are a pair; both sessions are created by BeatThisTracker. Removing one alone disables model beat tracking. If absent or inference fails, BeatAnalyzer falls back to classical onset/DSP statistics.
- Silero is optional; failure removes vocal timing cues but does not inherently stop regular playback or beat analysis.
- The app-level `beat_this_final0_q8` class has no invoked private session path in its current implementation; no active service loader uses it. `vocals_umxhq_int8` has no identified loader. Do not retain these as active-feature requirements without further code evidence.
- Normal online/local playback path is Media3; do not remove Media3, resolver, cache/download path, Android decoder, or playback service as part of an AI-size optimization.

### A.4 License / redistribution notes
- Beat This! small0 model and mel front-end: repository includes MIT license at `playback/src/main/assets/beatthis/LICENSE`; model conversion attribution points to the published weights.
- Silero VAD: repository includes MIT license at `playback/src/main/assets/silero/LICENSE`.
- ONNX Runtime Android 1.28.0: Maven metadata identifies MIT license.
- FFmpegKit: upstream project documents LGPL v3 by default; a bundle built with GPL-enabled components becomes GPL v3. Confirm the exact resolved AAR/build variant and preserve the corresponding notices/source obligations before redistributing.
- QuickJS Kotlin Android wrapper 1.0.14 is listed as Apache 2.0; verify bundled QuickJS engine notices too.
- Kuromoji IPADIC is Apache 2.0, but its repository documents third-party dictionary data and NOTICE obligations.
- Google Sans Flex, Plus Jakarta Sans and other Google Fonts families should be distributed with their applicable font license notices (typically OFL 1.1); Google Sans names are trademarks and must not imply Google affiliation.
- `beat_this_final0_q8.onnx` and `vocals_umxhq_int8.onnx` have no adjacent model-specific license notice identified in the app assets. Confirm provenance/license before shipping them in a public release or serving them from a model-download endpoint.
- Repository root is GPL-3.0. Rust crate Cargo manifests do not declare a more specific per-crate license; preserve the repository license and audit dependency notices.

### A.5 Optimization options — proposal only

1. **Keep as-is:** no implementation risk and no size saving. Not recommended as the long-term choice because model initialization currently occurs on MusicService creation even when automix is not used.
2. **On-demand model download:** move only verified/needed AI model files out of base APK; download on first explicit Automix/Smart Crossmix use, store under app-private `filesDir/models/<model-version>/`, verify pinned SHA-256 and expected byte count, download to a temporary file then atomically rename, keep one previous compatible version for rollback, and expose progress/retry. No model download at app startup. Offline playback/search remain unaffected; first-time AI use requires internet, and absent/corrupt models must fall back to DSP-only analysis. Known compressed saving from the three large model entries is 30,739,125 B, plus compressed savings for mel/Silero not separately recorded. ONNX Runtime (10,573,089 B compressed) remains in base unless separately split.
3. **Arm64 Lite + Full flavors (recommended proposal):** introduce an explicit feature dimension alongside existing ABI/variant dimensions. Lite keeps Media3, resolver, cache, downloads and ordinary local/online playback, but excludes ONNX Runtime and all AI model payloads; Full keeps AI models and ONNX runtime. In Lite, gate the model initialization and remove/replace ONNX-referencing classes at source-set/dependency level so no missing-class crash can occur. BeatAnalyzer's DSP/onset fallback can remain; Smart Crossmix loses neural beat tracking and Silero vocal timing. Known lower-bound size saving is 41,312,214 B (three measured ONNX models + ONNX Runtime) plus compressed mel/Silero savings. Removing the two large optional font families as part of a system-font-only Lite profile adds 5,094,174 B known saving. That gives an estimated APK around 58–59 MB before any additional optional-library/dictionary cuts; exact size requires a built and audited Lite APK.
4. **Smaller/quantized replacement models:** benchmark a smaller beat tracker and smaller VAD against the current model on a labelled test set. Compare BPM error, beat/downbeat phase error, false/missed vocal boundaries, CPU time, peak native memory and thermal cost. The `beat_this_final0_q8` file is not a safe drop-in replacement: its class is not integrated and no quality comparison is available. No replacement is recommended until this benchmark exists.
5. **Fonts/dictionary/R8:** Release already enables minification and resource shrinking (`app/build.gradle.kts:159-160`). Keep System as the default and consider a Lite profile without optional font selection; subset any retained variable font only after validating Bengali/English/Japanese glyph coverage and shaping. Kuromoji's largest single dictionary blob is 2,845,158 compressed bytes; do not remove it until Japanese lyric/search callers and dictionary NOTICE obligations are traced. Resource shrinking does not automatically remove arbitrary `assets/` model files.

### A.6 Smallest safe music-only arm64 proposal
- Proposed baseline: keep Media3, InnerTubeX resolver, queue, search, local/downloaded playback, cache, notifications and Android codecs. Exclude ONNX Runtime and all AI model payloads; gate model initialization; use the existing classical DSP/onset fallback for any retained basic crossfade/automix. Use Android System font and remove custom-font picker only if approved.
- This removes AI beat tracking, Silero voice-activity timing and any model-based stem/vocal separation path. It does **not** intentionally remove ordinary online streaming or downloaded/local playback.
- Known minimum saving: 41.31 MB from the three measured models plus ONNX Runtime, plus mel/Silero compressed savings not reported; optional two large fonts add 5.09 MB if removed. Indicative size: roughly 58–59 MB with the known cuts, not a verified build size.
- Do not yet cut FFmpegKit, Kuromoji, QuickJS, USB audio or native metadata: their exact user-facing call paths and full APK entry sizes remain incompletely traced. The safest Lite candidate is therefore not yet the absolute smallest possible APK.
- No option has been implemented. Owner approval is required before removing AI features, models, runtime, or fonts.

### Section A status
- **Findings:** active Beat This! small0 + mel and Silero VAD load on IO from MusicService creation; DSP fallback exists; final0 and vocals_umxhq are strong unused/orphan candidates; ONNX runtime and optional large fonts are major package costs.
- **Proven:** model file sizes and main active load path; fallback behavior; model load thread; two large font mappings; Release R8/resource shrinking enabled.
- **Not proven:** full per-entry APK inventory for all FFmpeg/QuickJS/native libraries; Kuromoji callsite; every font's final APK inclusion; exact model-license provenance for final0/vocals_umxhq; measured device startup/RAM cost.
- **Next:** proceed to Section B lifecycle audit; do not implement any A optimization without explicit approval.
- **Issue #17 remains permanently open. PR #18 handoff branch remains unmerged; PR #21 duplicate remains open and contains a `Closes #17` body conflict. Future canonical handoff filename remains `docs/HANDOFF.md`; no duplicate consolidation or merge performed.


## 2026-12-17 — Section B: Android 11–15 service lifecycle audit (read-only)

### B.1 Every identified MusicService start/bind/promotion/resumption path

1. Activity warm start: MainActivity.onCreate() calls startService(Intent(MusicService)) with the comment “pre-start MusicService for warmup” (MainActivity lines 400–406). This is a normal service start while the Activity is foreground, not a direct FGS start.
2. Activity bind: MainActivity.onStart() calls bindService(..., BIND_AUTO_CREATE) (lines 330–349); onStop() unbinds (350–353). MusicService.onBind() returns the Media3 super binder or its MusicBinder (MusicService 6249). PlayerConnection is built from that binder.
3. Media session / system controllers: manifest exports .playback.MusicService with MediaSessionService, MediaLibraryService, legacy MediaBrowserService and Vivo widget actions (manifest 499–508). Android System UI/lock screen, Wear, Android Auto and authorized controllers connect through the MediaLibrarySession. onGetSession() returns the initialized session (MusicService 6284–6285).
4. Media3 foreground promotion: MusicService does not call startForeground() directly. It creates a low-importance notification channel and installs EchoNotificationProvider before creating the player/session (MusicService 1317–1365). The provider delegates to Media3's DefaultMediaNotificationProvider (EchoNotificationProvider 17–56). Media3 manages the media session FGS transition when playback becomes active. Exact timing is a runtime test item, not proven by source inspection alone.
5. Physical media buttons: manifest registers EchoMediaButtonReceiver for android.intent.action.MEDIA_BUTTON (manifest 543–547). It starts foreground service only when MusicService.canHandleMediaButton() says service is running and queue is non-empty (receiver 14–29; MusicService 8740–8753). Otherwise it deliberately ignores the button to avoid a Media3 resumption request with no notification/FGS promotion.
6. Android Auto: MediaLibraryService action + automotive metadata connect Auto. MediaLibrarySessionCallback.onPlaybackResumption() offers the saved queue only to verified automotive callers and only when AutoplayOnAutomotiveConnectKey is true; default is false. Non-Auto callers and Auto with the setting off receive a never-completing future (callback 448–482). This is deliberate “no unexpected auto-play”, but must be tested with Auto reconnect.
7. Widget actions: MusicWidgetReceiver sends MusicService intents for play/pause/next/previous/etc. from widget clicks (receiver 50–80). It calls context.startService() on Android O+ rather than startForegroundService(), and silently swallows exceptions. Widget refresh/options callbacks only send a service intent if MusicService is already running (receiver 15–48). Cold-service widget taps are a high-value Android 12+ test.
8. Bluetooth reconnect: MusicService registers an AudioDeviceCallback; on Bluetooth A2DP/SCO device add, it calls player.play() only if ResumeOnBluetoothConnectKey is true (default false) and the player is READY but paused (MusicService 1164–1205). It does not start MusicService from this callback; service must already exist.
9. Headset / wired / Bluetooth disconnect: ExoPlayer is built with setHandleAudioBecomingNoisy(true) (MusicService 2472–2480). The service's runtime ACTION_AUDIO_BECOMING_NOISY receiver only records a diagnostic event (MusicService 515–530); ExoPlayer owns the pause behavior. Wired/BT disconnect should be tested; wired headset connect does not have an auto-resume path in the inspected callback.
10. USB DAC: Bit-perfect USB DAC is opt-in (default false). When enabled, MusicService registers UsbDacManager; attach/detach and USB permission are handled by a runtime receiver. On detach, routing is flushed and playback is paused if bit-perfect mode is active (MusicService 316–323, 1444–1472; UsbDacManager 53–110, 160–178). This does not start MusicService.
11. Notification actions: EchoNotificationProvider wraps Media3's default media notification; MediaLibrarySessionCallback exposes authorized commands for system notification/mini-player/lock screen/Wear/Android Auto (callback 250–315). These actions are session commands, not a separate app receiver/startService path.
12. Download service: MusicService auto-download calls Media3 DownloadService.sendAddDownload(... ExoDownloadService, request, false) (MusicService 3677–3684). ExoDownloadService is a Media3 DownloadService, has a RESTART intent filter, and uses PlatformScheduler (manifest 513–519; ExoDownloadService 22–37).
13. Audio export: AudioExportService.start() calls ContextCompat.startForegroundService() (AudioExportService 460–469); its manifest type is dataSync. It posts a foreground notification in onStartCommand (66–93).
14. WorkManager: App disables the default WorkManager initializer and provides configuration (manifest 482–490; App.kt 58–75). App schedules NewEpisodesWorker every 6 hours (App.kt 118; NewEpisodesWorker 134–140); MainActivity schedules AiRecommendationWorker daily when enabled (MainActivity 480–497). UpdateDownloadWorker uses setForeground(ForegroundInfo(... DATA_SYNC)) (UpdateDownloadWorker 25–41); WorkManager's SystemForegroundService is declared dataSync (manifest 531–535).
15. Task removal / stop: MusicService saves the queue, retains playback when configured and active, and otherwise stops foreground/removes notification/releases the session (MusicService 6251–6285). OnDestroy unregisters audio-device/USB callbacks, abandons focus and releases session/player.

### B.2 ForegroundServiceStartNotAllowedException handling

- Catch/log hooks exist in App.startForegroundService() (App.kt 66–78), MainActivity.startForegroundService() (MainActivity 381–395), and MusicService.startForegroundService() (MusicService 1208–1218). The MediaSessionService listener also logs and reports the exception (MusicService 1248–1260).
- These are context-specific wrappers, not proof that every possible framework/library start path is intercepted. The MediaSessionService listener reports but does not retry/recover the playback request.
- Widget code uses startService(), not FGS start, and silently catches any exception (MusicWidgetReceiver 50–80).
- AudioExportService's helper invokes ContextCompat.startForegroundService but has no local catch at its start method (AudioExportService 460–469); whether an outer Context override catches it depends on the caller's Context.
- UpdateDownloadWorker catches any exception from setForeground() and discards it (UpdateDownloadWorker 26–41). This is a proven observability gap: a failed foreground promotion can be hidden while the worker continues.
- Conclusion: partially caught, not universally or transparently handled. No actual exception reproduction is established from source alone.

### B.3 Android 11–15 risk table

| OS | Risk / evidence | Severity | Proven vs hypothesis | Required test |
|---|---|---|---|---|
| Android 11 / API 30 | Service warm-start/bind, mediaPlayback FGS, low-importance channel and Media3 media notification; ExoPlayer noisy handling. Manifest has mediaPlayback permission/type (manifest 14–15, 499–508; MusicService 1317–1365, 2472–2480). | Low | Static declarations/paths proven; OEM-specific lockscreen behavior not tested. | Cold app start; online + local song; screen off; lockscreen play/pause/next; wired unplug and BT disconnect. |
| Android 12 / 12L / API 31–32 | targetSdk 36 activates background FGS start restrictions. Risk paths: external MediaSession controller/Auto, headset media button, widget click, AudioExportService, downloads. ForegroundServiceStartNotAllowedException is caught only through several wrappers/listener, not globally. Widget uses startService and suppresses failures. | High | Platform restriction and source entrypoints proven; an actual failure on this app/device remains unproven. | With app backgrounded and process cold: tap widget Play; headset Play; reconnect Auto; tap in-app export; auto-download. Capture service start/FGS exception logs and whether notification/audio appears. |
| Android 13 / API 33 | MainActivity requests POST_NOTIFICATIONS every onStart when permission is missing (MainActivity 333–345). Media-session notifications are exempt; ordinary download/export/update notifications are not. Denial should not block media-session playback but hides non-exempt notifications; FGS notices remain in Task Manager, not drawer. | Medium | Permission request code proven; exact OEM UI/permission state behavior requires test. | Fresh install: Allow, deny, relaunch after denial; verify media notification/lockscreen controls still work and download/export notifications behave as expected. |
| Android 14 / API 34 | MusicService declares mediaPlayback type + permission. ExoDownloadService, AudioExportService and WorkManager SystemForegroundService declare dataSync; microphone services declare microphone. Media3 sets notification provider before player/session setup. Runtime promotion/type/permission must still be verified. | Medium | Manifest types/permissions proven; runtime promotion not measured. | Trigger each service from visible UI; verify correct type in dumpsys/logcat, no MissingForegroundServiceTypeException/SecurityException; separately test microphone widget/tile under while-in-use restrictions. |
| Android 15 / API 35 | targetSdk 36 triggers BOOT_COMPLETED FGS restrictions and dataSync timeout. Source manifest has RECEIVE_BOOT_COMPLETED permission but no app-defined BOOT_COMPLETED receiver/filter. ExoDownloadService is dataSync with PlatformScheduler; AudioExportService is dataSync and implements onTimeout; WorkManager SystemForegroundService is dataSync; UpdateDownloadWorker's setForeground errors are swallowed. | High for long downloads/exports; low for boot playback | Source declarations and AudioExportService timeout handler proven; merged WorkManager manifest and inherited Media3 DownloadService timeout behavior unverified. No app-owned MusicService boot-start path found. | Cold boot/reschedule; verify no MusicService auto-start. On API35, force short dataSync timeout with compat flag for ExoDownloadService, AudioExportService and UpdateDownloadWorker; ensure each cancels/stops cleanly and next job can start. |
| Android 16 / API 36 (future coverage) | Android 16 job quotas affect WorkManager/JobScheduler/DownloadManager jobs, including ExoDownloadService PlatformScheduler and periodic workers. Target-36-only changes include fixed-rate missed-task coalescing and large-screen orientation/resizability behavior; no scheduleAtFixedRate or fixed-orientation manifest path identified. | Medium for background jobs on API36; not applicable to API30–35 | Platform behavior documented; app-specific impact unmeasured. | Add API36 smoke: WorkManager periodic work after backgrounding, DownloadService scheduler, Android Auto/BT, and large-screen resizing if supported. |

### B.4 Audio focus, noisy route, Bluetooth and USB

- Player audio attributes use USAGE_MEDIA/CONTENT_TYPE_MUSIC with ExoPlayer's automatic audio-focus handling disabled (MusicService 2472–2487). MusicService manually requests AUDIOFOCUS_GAIN after player enters BUFFERING/READY with playWhenReady (onEvents around 4470–4480).
- AudioFocusRequest accepts delayed focus gain. Focus LOSS and LOSS_TRANSIENT pause; LOSS_TRANSIENT_CAN_DUCK reduces volume to 20%; GAIN restores volume and may resume playback after 300 ms if it was playing (MusicService 2499–2586).
- ExoPlayer handles AUDIO_BECOMING_NOISY because setHandleAudioBecomingNoisy(true) is enabled. The service receiver logs the event only.
- Bluetooth codec telemetry is in BluetoothAudioTracker; playback resume is a separate optional MusicService preference. BT disconnect and wired unplug should be tested as route/noisy events.
- USB DAC is an explicit optional path; detach callback pauses in bit-perfect mode and stream/routing is flushed. It is not the normal phone-speaker path.

### B.5 BOOT_COMPLETED, exact alarms, jobs and Android 16 target implications

- Source manifest declares RECEIVE_BOOT_COMPLETED (line 12) but has no app-owned receiver with a BOOT_COMPLETED intent filter. WorkManager's dependency may merge its own reschedule receiver; merged manifest was not available in this read-only source pass. No MusicService boot-start callsite was found.
- No SCHEDULE_EXACT_ALARM / USE_EXACT_ALARM permission or AlarmManager exact-alarm call was found in inspected source. Scheduling found is WorkManager periodic work and Media3 PlatformScheduler/JobScheduler.
- Android 15 target-35+ changes apply on API35 because app target is 36: dataSync/mediaProcessing FGS timeouts and BOOT_COMPLETED restrictions. The six-hour dataSync quota is shared by the app's dataSync FGS services; AudioExportService currently uses dataSync even though it transcodes audio. Its onTimeout handler is present. Consider whether export should use Android 15's mediaProcessing type (separate quota and matching permission) in a future approved change; do not change now.
- Android 16-only changes do not backport to Android 11–15 just because targetSdk is 36. On API30–35, the target thresholds introduced by Android 12, 13, 14 and 15 apply. On API36 devices, Android 16 job runtime quotas affect WorkManager/JobScheduler/DownloadManager jobs even when associated with an FGS; this matters to NewEpisodesWorker, AiRecommendationWorker and ExoDownloadService scheduling. Target-36-specific fixed-rate scheduling changes were not matched to an app callsite. Large-screen orientation/resizability and MediaStore version changes need separate API36 testing if the app uses those paths.

Official platform references:
- Android 12 background FGS restrictions: https://developer.android.com/develop/background-work/services/fgs/restrictions-bg-start
- Android 13 notification permission/media-session exemption: https://developer.android.com/develop/ui/compose/notifications/notification-permission
- Android 14 FGS type/permission requirements: https://developer.android.com/about/versions/14/changes/fgs-types-required
- Android 15 FGS timeout/BOOT restrictions: https://developer.android.com/develop/background-work/services/fgs/timeout and https://developer.android.com/about/versions/15/behavior-changes-15
- Android 16 FGS/job quota changes: https://developer.android.com/develop/background-work/services/fgs/changes and https://developer.android.com/about/versions/16/behavior-changes-16

### B.6 Proven bugs vs unproven risks

Proven source-level weaknesses (not yet reproduced as user-visible failures):
- Widget cold-start uses startService() and suppresses all exceptions without logging.
- UpdateDownloadWorker silently discards setForeground() exceptions.
- MainActivity retries the POST_NOTIFICATIONS request whenever onStart runs and permission remains denied.
- AudioExportService uses dataSync for an operation that includes FFmpeg transcoding; Android 15 offers mediaProcessing for that class of workload.
- MusicService is prestarted during Activity onCreate, and the same onCreate path attempts neural model loading (see Section A). This is a confirmed startup-work path, not a measured jank cause.

Theoretical/platform risks requiring tests:
- Android 12+ background FGS rejection from external controller/widget/download/export entrypoints.
- Android 15 six-hour dataSync quota and inherited Media3/WorkManager timeout handling.
- OEM-specific Bluetooth/wired headset noisy behavior and Android Auto reconnect.
- Android 16 JobScheduler quota effect on background periodic/download jobs.
- No confirmed Android 11–15 playback FGS regression or BOOT_COMPLETED service-start bug is established.

### Section B status
- Findings: service is warm-started and bound from MainActivity; Media3 owns playback FGS promotion; Auto-only resumption; media-button guard; widget cold-start risk; Bluetooth/USB/audio-focus behavior traced; download/export/WorkManager dataSync paths identified.
- Proven: manifest service types/permissions, identified callsites, permission request path, notification setup, noisy handling, focus policy, AudioExportService timeout handler, WorkManager/PlatformScheduler use, no app-owned BOOT_COMPLETED receiver in source manifest.
- Unverified: actual runtime promotion timing, all merged WorkManager receivers, inherited Media3 DownloadService timeout handling, OEM behavior and Android 12/15 exceptions on real devices.
- Next: Section C diagnostics/logging and one-session phone reproduction preparation. No service lifecycle code changes made.
- Issue #17 remains permanently open. PR #18 handoff branch remains unmerged; PR #21 duplicate remains open and still has a Closes #17 conflict.


## 2026-12-17 — Section C: playback failure diagnostics and reproduction preparation (read-only)

### C.1 Existing error and diagnostic surfaces

**Media3 / service**
- MusicService AnalyticsListener records audio underrun, audio sink error, codec error, AudioTrack create/release, player errorCodeName/cause, playWhenReady and playback suppression reason into MixDiagLog (MusicService 473–503).
- MusicService.onPlayerError() logs mediaId/errorCode/message, calls reportException(), and applies recovery branches: add-on-to-YouTube fallback, broken-download-to-stream fallback, 429/503 pacing, retry limit, aggressive cache/decryption cache clear, audio renderer recovery, HTTP 416 recovery, cache/stream corruption, page reload, HTTP 403 URL refresh, network wait, generic IO retry, auto-skip/stop (MusicService 4779–4920).
- PlaybackError UI recognizes HTTP 429/5xx, 403, network errors and age restriction; it shows Media3 error code and Retry (PlaybackError.kt 31–150). 416/cache/decoder details are not consistently presented as distinct user-facing categories.
- PlayerConnection.onPlayerErrorChanged() adds only a generic “Player Error” plus PlaybackException.message to PlaybackLogManager (PlayerConnection 663–667). PlaybackLogManager retains 500 entries in memory and resets on process death (PlaybackLogManager.kt 1–50).
- MixDiagLog is the stronger persistent diagnostic surface: app-private filesDir/mixlog/mix.log plus one rotated mix.1.log, each capped at 2 MiB; queued background writer, flush every 2 seconds, queue capped at 5,000. It captures underruns, sink/codec/track events, route, power, car mode, focus and player error summaries (MixDiagLog.kt 1–109; MusicService 481–503, 1227–1243, 2514).
- MixLogExport.share() can share that mix log through FileProvider (MixLogExport.kt 1–39), but repository search did not find a UI callsite. PlaybackLogsDialog can copy the in-memory PlaybackLogManager list to clipboard, but repository search did not find a UI callsite; it does not create a file (PlaybackLogsDialog.kt 39–100). Thus an accessible phone-only playback-log export is **not confirmed**.
- CrashHandler captures uncaught fatal exceptions, writes manufacturer/device/Android/app version/stack trace, then opens CrashActivity with Share and Copy (CrashHandler.kt 13–129; CrashActivity.kt 48–116). It deliberately suppresses background network exceptions and ForegroundServiceStartNotAllowedException, so ordinary playback/network failures do not create a crash report. On normal fatal path it kills the process without delegating to the previously installed uncaught handler; Firebase Crashlytics capture must not be assumed.
- App plants Timber.DebugTree only in DEBUG (App.kt 108–112). The Crashlytics Gradle plugin is conditionally applied only if app/google-services.json exists (app/build.gradle.kts 24–31). The FOSS CI build has no confirmed remote crash reporting; the installed APK's flavor/config is still unknown. CrashUtils.reportException() calls Timber and an optional exceptionReporter callback; no registration of exceptionReporter was found in the inspected default source (CrashUtils.kt 1–8).
- InnerTubeXResolver forwards InnerTubeX log event tags/messages/details to Timber without redacting event.details (InnerTubeXResolver.kt 177–188). PoTokenGenerator logs videoId/sessionId and the first 20 characters of streaming/video PoTokens (PoTokenGenerator.kt 46–100, 155–161). MusicService logs the full 403 DataSpec URI (MusicService.kt 4879–4884) and full add-on stream URL (5673–5700). ExtensionManager logs add-on base URL/search query and response errors (ExtensionManager.kt 362–430). These are sensitive logging surfaces; do not ask the owner to share raw logcat or unredacted logs.

### C.2 Current ability to distinguish failure classes

| Failure class | Existing signal | Current limitation |
|---|---|---|
| InnerTubeX extraction / player response | InnerTubeX logger events; PoTokenGenerator/WebView logs; MusicService resolver exception bubbles to PlaybackException | No stable per-attempt trace ID or structured extraction start/end timing; logger details are not redacted. |
| CDN HTTP 403 / expired signed URL | MusicService walks cause chain for InvalidResponseCodeException and calls InnerTubeXResolver.onRefused(); PlaybackError recognizes 403 | MusicService currently logs the complete signed URL; MixDiagLog does not provide a sanitized status/host-only record. |
| HTTP 416 / range | isRangeNotSatisfiableError() strict recovery path | No structured request-range/cache-key trace to show whether range mismatch came from cache or server. |
| HTTP 429 / 503 pacing | isRateLimitedError()/handleRateLimitedError(); add-on pacing cooldown; UI says server busy | No consistent per-attempt status/Retry-After timing record across resolver and data source. |
| Cache / downloaded file | isFullyDownloaded checks cached spans; corrupted download may fall back to stream; cache clear and URL invalidation paths | No single trace showing source selected, cache hit/miss, byte range and cache fallback sequence. |
| Decoder / AudioTrack | AnalyticsListener codec/sink/underrun; MediaCodec.CodecException errorCode/transient/recoverable/diagnosticInfo | Existing log is split across Timber and MixDiagLog; no unified attempt timeline or first-audio timestamp. |
| Add-on routing | ExtensionManager HTTP logs and MusicService fallback to YouTube | Logs include full endpoint/query and stream URL; no end-to-end timing or sanitized source-selection trace. |

### C.3 Upstream Issue #1117 — Spotify connection correlation

Upstream issue [EchoMusicApp/Echo-Music #1117](https://github.com/EchoMusicApp/Echo-Music/issues/1117) is open and reports exactly: Spotify connected → online tracks stuck at 0:00; downloaded tracks still play; disconnect/logout → online playback works. It has only the automated acknowledgement; no maintainer diagnosis is present.

**Strongest code-level correlation found: shared WebView authentication storage.**
- Spotify login starts with CookieManager.removeAllCookies() (SpotifyLoginWebView.kt 35–63).
- Explicit Spotify logout calls clearWebAuthSession() from SpotifyImportRepository.logout() (SpotifyImportRepository.kt 136–150).
- clearWebAuthSession() deletes all WebStorage data, WebViewDatabase credentials, session cookies and all cookies globally; it is not scoped to Spotify origins (WebAuthSessionCleaner.kt 18–31).
- PoTokenWebView creates a WebView and loads local BotGuard HTML with base URL https://www.youtube.com (PoTokenWebView.kt 35–105). Android WebView's CookieManager/WebStorage are shared across WebViews in the app process, so Spotify login/logout cleanup can also reset YouTube-origin WebView state used by the PoToken path.
- This is a real cross-origin side effect and a strong hypothesis consistent with the issue's online-only symptom. It is not yet proven that this state reset is the exact cause of the 0:00 failure. SpotifySessionManager.clearSession() also calls the same global clear on a Spotify 401 (SpotifySessionManager.kt 80–91, 122).
- SpotifyPlaybackResolver is used by SpotifyQueue to map Spotify playlist tracks to YouTube search results (SpotifyQueue.kt 22–60; SpotifyPlaybackResolver.kt 25–120). It is not the normal YouTube search/home playback resolver and MusicService's standard stream path does not consume Spotify access tokens.
- **Candidate fix, not implemented:** replace global Spotify WebView cleanup with Spotify-origin-scoped cookie removal and do not call WebStorage.deleteAllData() on logout; avoid removeAllCookies() at Spotify login start. Consider a dedicated WebView process/profile if reliable per-origin deletion cannot be guaranteed. Add instrumentation test proving YouTube-origin cookies/storage survive Spotify login/logout while Spotify credentials are removed. Do not change this until approved.

### C.4 Add-on routing — can it block ordinary online playback?

- ExtensionManager.getAddons() defaults the stored list to [] (ExtensionManager.kt 140–150), so a fresh install has no add-ons and no add-on lookup.
- AddonEndpoint.enabled defaults true when a user adds an endpoint (ExtensionManager.kt 25–34). PreferExtensionAudioKey defaults true in MusicService (5465–5475); PreferredAudioAddonIdKey defaults empty, meaning Automatic/all enabled providers. JioSaavn and Monochrome extra sources default false (MusicService 5465–5484).
- If any add-on is enabled, normal non-downloaded songs can enter the add-on-first path before YouTube fallback (MusicService 5435–5500, 5640–5705). Fully downloaded songs are resolved from cache/local path before this online resolver branch, so downloaded playback bypasses the add-on lookup.
- Add-on OkHttp client has connectTimeout 8 s, readTimeout 10 s, callTimeout 15 s per request (ExtensionManager.kt 76–82). It tries the configured base plus up to three source-prefix alternatives (BASE_ALTERNATIVES "", "/c", "/a") and up to four search query variants (TrackMatcher.kt 99–120; ExtensionManager.kt 343–363). It breaks a candidate loop for DNS/refused/connect-timeout errors, but reachable hosts with read timeouts/TLS/protocol errors can continue to other candidates/prefixes. There is no overall resolver timeout. In the pathological slow-host case, one add-on could hold stream resolution for up to roughly 4 bases × 4 query variants × 15 s = 240 s, plus stream fetch; this is an upper-bound scenario, not measured normal behavior.
- MusicService runs this inside the blocking ResolvingDataSource resolver path with runBlocking(Dispatchers.IO) (MusicService.kt 5408–5445, 5520–5705). A slow enabled add-on can therefore leave the player at 0:00 while downloaded tracks still work. This is a plausible independent cause if the owner has add-ons installed; it is not the default fresh-install state.
- **Conclusion:** Spotify account token use is not directly part of normal MusicService resolution. The global WebView cleanup is the stronger Spotify-specific code link. Add-on routing is a separate potential blocker only if one or more endpoints are configured/enabled.

### C.5 Minimal redacted debug patch proposal — not implemented

Proposed branch: diagnostics/redacted-playback-trace  
Proposed PR title: Add redacted playback trace and shareable diagnostics

Scope (logging only; no playback behavior changes):
1. Generate one short trace ID per user playback attempt; carry it through resolver, data source, Media3 player error and MixDiagLog.
2. Emit structured events: tap/start, source selection (online/download/local/add-on), cache hit/miss, add-on attempt/fallback, InnerTubeX extract start/end, PoToken success/timeout/fallback, resolved stream metadata, data-source open/first byte/HTTP status, player BUFFERING/READY/ENDED, first audio position advancing, audio underrun, decoder/sink error, final recovery/skip.
3. Record only safe fields: trace ID, source enum, hashed mediaId/add-on ID, elapsed milliseconds, HTTP status, MIME type, bitrate, byte counts/range lengths, expiry delta, error class/code and sanitized cause class.
4. Redaction rules: never log cookies, Authorization, visitorData, SAPISID, sp_dc/sp_key, Spotify tokens, PoTokens, full session IDs, full signed URLs, URL query/fragment, response bodies or raw request headers. For URLs keep scheme + host + a path category only; hash media IDs with a per-install random salt. Do not log song title/artist.
5. Remove current full-URL and token-prefix logging from MusicService, InnerTubeXResolver/PoTokenGenerator and add-on diagnostics as part of the logging-only patch.
6. Add a real Settings > Diagnostics > Share playback log action using FileProvider. Export a bounded text file (last 5–10 minutes, capped size) with the trace and existing MixDiagLog. Do not rely on the currently unreferenced PlaybackLogsDialog/MixLogExport helpers.
7. Tests: URL/query/header/token redaction unit tests; simulated extraction exception, HTTP 403/416/429/503, read timeout, cache hit/miss, corrupt download, add-on timeout/fallback, decoder error and audio underrun. CI API30/33/35 smoke. Verify no raw token/URL in exported fixture logs.

Privacy: logs should contain no account credentials, song names, full URLs, token values or request/response bodies. The user should be able to share the file directly from the phone through Android's share sheet, with no PC or ADB.

### C.6 Exact phone reproduction script (preserve state first)

Do not clear app data/cache, reinstall, logout Spotify or disable add-ons before the first baseline. Keep current Spotify and add-on settings unchanged so the original state is captured.

0. Send two identity screenshots first: (a) Android Settings → Apps → Echo Music → App info, showing version/package if visible; (b) Settings → About phone → Android version. Also include the APK filename/source if known. No APK Extractor is needed.
1. Online test: on stable Wi-Fi or mobile data, open normal Home/Search (not Spotify-imported playlist and not an add-on-specific source), choose one ordinary YouTube Music song, tap Play once, wait 30 seconds. Capture player screenshot with title, elapsed timer, spinner/error state. Note Wi-Fi vs mobile data and exact wait.
2. Downloaded test: open Downloads and play one already-downloaded song. Wait 15 seconds. Capture player screenshot with elapsed timer/error. Do not create a new download if none is already available; report “no downloaded test track”.
3. Airplane/local test: enable Airplane mode and ensure Wi-Fi is off. Play the same downloaded song from Downloads/local library. Wait 15 seconds and capture screenshot. Then turn Airplane mode off.
4. After those baseline results only: if Extensions/Add-ons settings show any enabled endpoints, keep Spotify connected, disable Prefer Extension Audio or all add-ons, and repeat the same online song once. Capture the before/after settings. If no add-ons are configured, skip this test.
5. Only after logs/screenshots are preserved, optionally test Spotify disconnect. Note that logout globally clears WebView cookies/storage in current code, so a successful playback after logout supports a shared-WebView-state hypothesis but does not isolate Spotify token logic.
6. If the app visibly exposes Playback Logs, use Copy and paste the text; otherwise there is no confirmed accessible playback-log export in the current UI. Do not use raw ADB/logcat. Wait for the redacted export patch approval if structured logs are needed.

Interpretation:
- Online fails + downloaded and airplane-local pass: focus on InnerTubeX/PoToken, CDN HTTP, add-on routing, Spotify WebView state.
- Online and downloaded both fail: inspect MusicService/Media3/decoder/cache/service lifecycle.
- Downloaded passes online fails only while an add-on is enabled: add-on-first resolution is implicated.
- Online recovers only after Spotify logout: compare WebView storage cleanup path; not proof of a Spotify API-token conflict.

### Section C status
- **Findings:** existing Media3/player error and audio diagnostics exist, but no unified redacted resolver-to-audio trace or confirmed phone-accessible export. Existing logs can expose full signed URLs and token prefixes.
- **Strongest hypothesis:** Spotify login/logout globally clears WebView cookies/storage, including YouTube-origin state used by PoTokenWebView; upstream Issue #1117 reports matching symptoms. Not yet reproduced on the owner's device.
- **Independent hypothesis:** enabled add-ons can delay ordinary online stream resolution before YouTube fallback; fresh install has no add-ons.
- **Prepared:** minimal redacted logging patch scope, branch/PR title/description, privacy rules and exact phone test script. No branch or code patch created because owner approval is required for code changes.
- **Next:** Section D performance baseline and Media3/buffer assessment. Issue #17 remains open; no fixes or merges.


## 2026-12-17 — Section D: performance baseline and Media3/buffer assessment (read-only)

### D.1 Proven startup and main-thread work

- MainActivity binds MusicService and explicitly pre-starts it for warmup (MainActivity.kt 348, 404–406). MusicService.onCreate creates the player/session and starts model initialization.
- App.onCreate synchronously calls CipherDeobfuscator.initialize() and YTPlayerUtils.initialize() (App.kt 108–116). CipherDeobfuscator -> PlayerConfigStore.initialize() reads bundled config and cached overlay synchronously; remote refresh is scheduled separately. YTPlayerUtils.initialize() calls PoTokenGenerator.initialize(), which launches a GlobalScope coroutine on Dispatchers.Main and creates/prewarms PoTokenWebView (PoTokenGenerator.kt 18–42). This is main-thread WebView creation/JS work during startup, even before the first play tap.
- MusicService starts BeatThisTracker/Silero VAD ONNX initialization in Dispatchers.IO on service creation (MusicService.kt 1830–1905). The analysis work is background/low priority, but it starts during app warmup even if the user only wants ordinary music playback. This is CPU/RAM pressure, not proven UI-thread blocking. MusicService's own comments describe large analysis/render allocations and a historical ~270 ms GC pause on the playback thread; this is a code comment, not a measurement on the owner's phone.
- createExoPlayer() performs two runBlocking blocks containing multiple synchronous DataStore reads (MusicService.kt 2428–2492). MusicService is created on the service/main looper, so the initial player construction blocks main while waiting for IO. The same createExoPlayer() is called from crossfade secondary-player prebuffering inside the service's Main.immediate scope (MusicService.kt 7218–7330 and 8232); that can also block main during playback when crossfade is enabled.
- DataStore.get(key) helpers use runBlocking(Dispatchers.IO) (DataStore.kt 16, 23–30). The coroutine runs on IO, but the caller thread is synchronously blocked. Any Main-thread caller still stalls UI.
- currentPresenceSong() wraps a Room query in runBlocking(Dispatchers.IO) (MusicService.kt 5360–5364). DiscordPresenceManager invokes the song provider inside withContext(Dispatchers.Main.immediate) (DiscordPresenceManager.kt 300–326), so when Discord RPC is active this database read blocks main.
- App.newImageLoader() has a runBlocking fallback to read MaxImageCacheSizeKey if cachedCoilCacheSize has not yet been populated (App.kt 360–392). The value is prefetched asynchronously in App.onCreate on IO, so this is a race: usually cache is ready, but if Coil asks first, its factory caller (normally main) blocks.
- No synchronous OkHttp/HTTP request on main was found in the reviewed playback/startup path. ExtensionManager's OkHttp execute calls run inside withContext(Dispatchers.IO); Coil performs image fetches through its own dispatchers. Resolver runBlocking is on the Media3 loading/resolver thread, not the UI thread.

### D.2 Direct runBlocking locations found in reviewed startup/playback files

| File + lines | Thread context | Effect |
|---|---|---|
| App.kt 360–392 (runBlocking at ~366) | ImageLoader factory caller, normally main | Fallback DataStore read can stall first image/UI composition if async prefetch has not completed. |
| DataStore.kt 16–30 (two helpers) | Work runs on IO; caller is blocked | Shared synchronous preference API; main-thread callsites still block main. |
| MusicService.kt 2428–2445, 2480–2492 | Main service looper in initial createExoPlayer; also Main scope during secondary-player prebuffer | Multiple nested synchronous DataStore reads delay startup/crossfade work. |
| MusicService.kt 5360–5364 | Called through DiscordPresenceManager's Main.immediate callback when RPC enabled | Main-thread wait for Room query. |
| MusicService.kt 5439–5440, 5479–5484, 5557 | Media3 ResolvingDataSource / stream-loading thread | Not UI jank directly, but blocks the stream-resolution path and can leave player at 0:00. |
| PoTokenGenerator.kt 55–80 (runBlocking at ~58 and cleanup ~70) | Called from resolver path; blocks that resolver thread while WebView work is dispatched to Main | PoToken timeout/cleanup delays stream resolution; not normally a direct main-thread runBlocking. |

The repository's GitHub code-search endpoint returned no indexed code matches, so this is the complete direct-occurrence list from the high-risk startup/playback files reviewed, not a claim that no isolated runBlocking exists in every unrelated module. No runBlocking was found in the reviewed PlayerConnection, InnerTubeXResolver, ExtensionManager, SpotifySessionManager, MainActivity, or lyrics helper files.

### D.3 Compose and image-loading candidates (not yet measured)

- Player screen reads playback position and duration every 200 ms while playing (Player.kt 1150–1170). Because position is held in the Player composable, this can invalidate the player UI subtree five times per second.
- Synced Lyrics polls position every 50 ms (Lyrics.kt 639–657). It only changes currentLineIndex when the active line changes, so it is a 20 Hz polling loop but not necessarily 20 Hz recomposition.
- FloatingMiniPlayer polls progress every 300 ms when the Nothing theme is active and the mini player is non-inline; paused interval is 1 second (FloatingMiniPlayer.kt 250–266).
- HomeScreen collects at least 21 StateFlows at its root (HomeScreen.kt 452–488). Any emitted value can invalidate that large composable; the streams are mostly lists/settings, so actual jank must be profiled rather than assumed.
- PlayerBackgroundStyle.GRADIENT is the default. GLOW_ANIMATED is optional and uses an infinite transition plus animated color/gradient calculations (Player.kt 350–370, 1318–1348). It is a candidate only when selected.
- Coil ImageLoader memory cache is 25% of the app memory-class budget; disk cache defaults to 512 MiB via MaxImageCacheSizeKey, user-configurable, and disabled when set <=0 (App.kt 120–130, 360–400). 512 MiB is disk storage, not RAM. Hardware bitmaps are enabled on supported API levels and crossfade is enabled. CoilBitmapLoader uses ImageLoader's suspend execute path and timeout; no synchronous network on main was found.
- HomeScreen uses multiple lazy lists/rows and remote artwork. Lazy containers reduce off-screen work, but many image requests plus large memory cache may pressure low-RAM devices. Measure actual hit rate, decode time, memory and jank before changing cache limits.
- Kuromoji IPADIC Tokenizer is lazy-initialized on first Japanese lyric romanization; romanizeJapanese() runs tokenization on Dispatchers.Default (LyricsUtils.kt 1253, 1646–1649). It is not an app-startup load.
- Theme defaults to AppFont.SYSTEM / FontFamily.Default. Google Sans, Sans Flex, Outfit and Plus Jakarta font families are only selected when user chooses them (Theme.kt 43–60); custom font resources are not required for basic playback.
- QuickJS is extension-script runtime, FFmpeg is feature-specific audio export/transform, and Rust metadata/DSP/USB libraries are feature-specific. They are not part of ordinary ExoPlayer stream playback unless the corresponding feature is invoked.
- PoTokenWebView prewarm is the exception: it is initiated during App startup on Main. ONNX BeatThis/Silero model initialization is background IO but starts with the warmed MusicService. Both are startup cost candidates.

### D.4 Measurable baseline plan

Before any optimization, instrument and capture:
1. Cold start: force-stop, launch, timestamp launch-to-first-home-content and launch-to-interactive. 5 runs; report p50/p95.
2. Warm start: return from background with process alive; measure time to interactive.
3. Tap-to-audio: tap Play to first audio-position-advancing event (not merely Player.STATE_READY); capture p50/p95 across online, downloaded and airplane-local tracks.
4. Search: submit query to first result and full result list; separately measure home content readiness.
5. Scroll jank: Home, Search, Player and Lyrics; frame durations, percent >16.7 ms and >33.3 ms, longest stall, dropped frames. Use Macrobenchmark FrameTimingMetric/JankStats and Perfetto.
6. Memory: PSS/RSS, Java heap, native heap and peak after cold start, home loaded, 5–10 min playback, opening Player/Lyrics, and optional AI screen; record GC count and pause durations.
7. Playback stability: time buffered, allocator bytes, cache hit/miss, first byte, underrun count/duration, rebuffer count/duration, HTTP status and decoder errors.
8. Power/thermal: 10-minute playback on Wi-Fi and mobile data; CPU use, thermal status, battery delta and audio-route changes.

CI API 30, 33 and 35 x86_64 emulators can gate install/start, service lifecycle, notification permission, media-session controls, online/local fake-server tests, and API-specific behavior. Use Macrobenchmark for repeatable relative regression signals.
x86_64 emulator cannot validate arm64 native ABI/library loading, ARM CPU scheduling, real Mali GPU/driver, OEM AudioTrack/codec behavior, Bluetooth/USB audio, thermal throttling, low-RAM process pressure or real battery use.
Physical arm64 matrix: TECNO Spark 10C plus at least one other budget/mid-range arm64 phone; cover Android 11/API30, 13/API33 and 15/API35 across devices. API31/32 and 34 can be emulator lifecycle coverage until a physical device is available.
Do not invent acceptance thresholds before the baseline. Set cold-start, tap-to-audio, jank and PSS targets from measured p50/p95 and define a regression budget.

### D.5 Media3 1.7.1 vs current stable 1.11.1

- Repository version catalog pins Media3 1.7.1. Android's release notes explicitly say 1.7.1 has the same code as 1.6.1 (May 16, 2025), so the project is behind the current stable 1.11.1 (Sep 10, 2026); 1.12.0-rc01 is not stable.
- Relevant changes since 1.7.1:
  - 1.8.0 adds clearer cross-thread DefaultAudioSink exceptions and preload/playback thread checks; can expose latent thread misuse rather than silently tolerate it.
  - 1.9.1 fixes repeated retries of FileNotFoundException, adjusts dynamic scheduling to reduce CPU wakeups, and fixes a possible ANR around wake-lock release.
  - 1.9.3 fixes gapless playback stuck in compressed offload mode. App AudioOffload defaults false and is forced false during crossfade, so this is not the default path.
  - 1.10.1 fixes propagation of ForegroundServiceStartNotAllowedException across thread boundaries and decoder-recovery crashes.
  - 1.11.0 reduces OOM risk when prioritizeTimeOverSizeThresholds is true by falling back to buffer byte size if heap is tight; enables dynamic scheduling by default; improves AudioTrack initialization retry to at least 1 second; adds 100 ms underrun grace; changes AudioSink.configure signature and tightens MediaSession threading.
  - 1.11.1 fixes a playback stall when prewarming a non-transitioning secondary renderer. The app uses a secondary ExoPlayer for crossfade rather than this exact secondary-renderer feature, so test crossfade but do not assume the fix applies.
- Project Kotlin is 2.5.0; Media3 1.11.0's Kotlin metadata baseline is 2.2.0, so version direction is compatible, but R8/metadata issue #15 must be retested. No custom ForwardingAudioSink.configure override was found in the reviewed paths; still compile-test all modules.
- Recommendation: upgrade to stable 1.11.1 in a separate branch after baseline and root-cause logging, not now and not to 1.12 RC. It offers relevant LoadControl memory, AudioTrack, MediaSession and FGS fixes, but it will not fix InnerTubeX extraction, CDN responses or Spotify WebView cleanup by itself. Test online/download/offline, 403/416/429/503, cache/range, notification/media buttons, API30/33/35, crossfade/Automix, focus/noisy/Bluetooth/USB and low-memory behavior before merge.

### D.6 Buffer policy — current risk and A/B proposals

Current MusicService configuration: minBuffer=360,000 ms, maxBuffer=360,000 ms, bufferForPlayback=150 ms, bufferForPlaybackAfterRebuffer=500 ms, prioritizeTimeOverSizeThresholds=true (MusicService.kt 2455–2466).

Media3 1.7.1 DefaultLoadControl allocates in 64 KiB segments and normally computes a minimum target of 200 segments (~12.5 MiB). With prioritizeTimeOverSizeThresholds=true, it prioritizes the 360-second time threshold over the byte target; it does not preallocate six minutes, but incrementally continues loading until the time threshold. Equal min/max removes useful time-based adaptation.

Compressed audio payload for a full 360 seconds (decimal bitrate):
| Bitrate | Payload bytes | Approx MiB |
|---|---:|---:|
| 128 kbps | 5,760,000 | 5.49 |
| 160 kbps | 7,200,000 | 6.87 |
| 256 kbps | 11,520,000 | 10.99 |
| 320 kbps | 14,400,000 | 13.73 |

This is payload-only; allocator segment rounding, sample metadata, decoder buffers and other app/native memory add overhead. The separate AudioTrack PCM buffer is 750–1200 ms (MusicService.kt 5925–5950), not another 360-second PCM buffer. The source comment says this PCM range was chosen after a historical ~270 ms GC pause; that is not a current-device measurement.

A/B candidates, not changes:
- Low-RAM: min 15 s / max 45 s / start 500 ms / rebuffer 1,000 ms / prioritizeTimeOverSizeThresholds=false.
- Balanced: min 30 s / max 90 s / start 250–500 ms / rebuffer 1,000–1,500 ms / prioritize=false.
- Higher-jitter network: min 60 s / max 120 s / start 500 ms / rebuffer 1,500 ms / prioritize=false.
Compare against current 360/360/150/500/true. Measure tap-to-audio, rebuffer count/duration, buffered seconds, allocator bytes, PSS/native heap, CPU and battery at 128/160/256/320 kbps on Wi-Fi/mobile. Do not change buffer until the baseline proves it contributes to memory pressure or stalls.

### Section D status
- Proven risks: synchronous DataStore reads on main during player creation; main-thread PoTokenWebView prewarm; main-thread Room read when Discord presence is enabled; 360-second time-priority buffer; frequent progress polling; ONNX initialization during service warmup.
- Hypotheses: these explain the owner's lag; no real-device Perfetto/Macrobenchmark/PSS baseline exists.
- Recommendation: first capture the baseline; then isolate main-thread blocking and lazy-load optional AI models. Controlled Media3 1.11.1 branch is recommended after root-cause diagnostics. Buffer A/B only after measuring.
- No code or dependency changes made.
