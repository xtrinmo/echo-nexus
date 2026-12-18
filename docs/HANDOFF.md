# Echo Nexus — active handoff

Updated: 2026-12-18

## Current delivery target
- Repository: `xtrinmo/echo-nexus`
- Package/version: `echo.music.iad1tya`, `1.4.12` / versionCode `173`
- Deliverable: arm64-v8a FOSS Lite APK for Android 11–15 budget/mid-range phones.
- Build task: `./gradlew assembleArm64LiteRelease`
- Issue #17 remains open as the permanent handoff log.

## Implemented on the current fix branch
- Spotify WebView cleanup is scoped to Spotify origins; YouTube/Googlevideo origins are not targeted. Regression test: `SpotifyWebAuthIsolationTest`.
- External add-on resolution has an 8-second overall coroutine deadline. OkHttp search/stream calls are async and cancelled with the coroutine; null falls through to YouTube. Timeout test: `AddonResolutionTimeoutTest`.
- BeatThis/Silero model loading is deferred until an active Automix pair; player DataStore preferences are applied asynchronously; Coil has a non-blocking cached/default size; PoToken WebView prewarm is removed; Discord Room song lookup is suspendable and runs off Main.
- Lite flavor has no ONNX Runtime compile dependency or ONNX implementation in its main/Lite source sets. BeatThis, Silero and stem separation live in full-only FOSS/GMS sources; Lite stubs preserve APIs and fall back to classical DSP/no-op behavior. Regression test: `LiteNeuralFallbackTest`. Neural model assets are excluded from Lite.
- Redacted playback trace can be shared from Settings → System → Share playback trace. It records only event/source/result/elapsed/error-code fields.

## Known limitations / validation gates
- Built-in Monochrome/JioSaavn adapters are not used by the normal bounded online playback route yet; YouTube is preferred rather than risking a blocking synchronous request.
- CI must prove Lite variant matching, APK build, arm64-only contents, ONNX/model absence, signature, size and SHA-256. No successful run is claimed yet.
- Android emulator smoke is not a substitute for real-device/network playback. The user's TECNO Spark 10C must confirm online playback, downloads, Spotify-connected playback, add-on settings, background/lock-screen playback and lag.
- A debug-signed APK may require uninstalling an older differently signed app; back up app data/downloads first. Production release remains guarded by the required signing secrets.

## Active work
- Fix branch: `fix/echo-nexus-lite-delivery`
- Pull request [#25](https://github.com/xtrinmo/echo-nexus/pull/25) is open; PR #23 was closed unmerged.
- Latest CI run [#95](https://github.com/xtrinmo/echo-nexus/actions/runs/50181858309) is queued after the final Lite dependency adjustment; earlier run [#92](https://github.com/xtrinmo/echo-nexus/actions/runs/50181688115) is still in progress on an earlier commit.
- Do not claim an APK exists until the verified Actions artifact is present and its package, ABI, size, SHA-256 and signing are recorded.


## Run #113 failure and corrective commit

- Run [#113](https://github.com/xtrinmo/echo-nexus/actions/runs/50182616500) failed at `:app:compileArm64LiteDebugKotlin` before test execution completed. The concrete causes were that the Lite flavor did not include the existing FOSS Cast no-op source set, and main-source `BeatTracker.kt` imported ONNX Runtime despite the Lite dependency being intentionally absent.
- Corrective change: share the existing `src/foss/kotlin` Cast stubs with the `lite` source set; move the full ONNX-backed `BeatTracker` into a shared full-only source directory used by `foss` and `gms`; add a public-API-compatible Lite implementation with no ONNX imports.
- ONNX Runtime dependency is now flavor-scoped to `foss` and `gms`, not Lite. CI explicitly checks `arm64LiteDebugCompileClasspath` and fails if ONNX appears.
- Last.fm credentials were removed from the Gradle source and are read from `LASTFM_API_KEY` / `LASTFM_SECRET` environment variables. No credential values are logged or committed.
- The main-branch release job runs only after APK verification and Android 15 arm64 emulator smoke. It requires production signing and updates the existing stable `nexus-latest` Latest Release with one direct arm64 Lite APK; stale ABI APKs are removed.
- The Run #113 compile errors and this correction are being tracked in Issue #17. This commit does not claim CI success or an APK until a passing run and uploaded APK are verified.


## Run #114 follow-up

- Run [#114](https://github.com/xtrinmo/echo-nexus/actions/runs/50200146695) passed the Lite compile-classpath gate: no ONNX Runtime dependency appeared on `arm64LiteDebugCompileClasspath`.
- Lite BeatTracker now compiles without ONNX imports; Run #114 reported no BeatTracker/OrtSession compiler errors.
- The same run still failed because adding `src/foss/kotlin` as an additional Java source directory did not make the Kotlin Cast stubs visible to the Lite Kotlin compilation. The unresolved symbols remained `CastConnectionHandler` and `CastButton`.
- Follow-up: copy the existing FOSS no-op Cast API sources into the actual `src/lite/kotlin` source set. No Google Cast/GMS dependency is added; the GMS implementation remains unchanged.


## Run #115 emulator-host correction

- Run [#115](https://github.com/xtrinmo/echo-nexus/actions/runs/50201135430) passed: Lite compile-classpath contains zero ONNX Runtime references; required unit tests passed; arm64 Lite Release APK built, verified and uploaded.
- Verified APK metadata from the build log: package `echo.music.iad1tya`, version `1.4.12` (versionCode 173), minSdk 26, targetSdk 36, ABI arm64-v8a, size 61,563,090 bytes, SHA-256 `0c0e652fd8b9a4693832f47c244cb35f72b9fbaad8c457b782b346ee38d8ed28`. It is debug/FOSS-signed (Android Debug certificate SHA-256 `4e4ff1995fae475f59bd8e7da1e15e5f8e80e2272611945c7eecb7c44848551e`). Build verification found DSP native libraries and no ONNX runtime/model assets.
- Emulator smoke failed before install/launch: Android SDK reported `Avd's CPU Architecture 'arm64' is not supported by the QEMU2 emulator on x86_64 host. System image must match the host architecture.` The previous workflow ran an arm64 system image on an x86_64 GitHub runner.
- Corrective change: run the emulator smoke job on the native ARM64 `ubuntu-24.04-arm` hosted runner. The APK build and test jobs remain on the normal Linux runner.
- No Release is claimed until a successful native ARM64 emulator smoke, PR merge and main-branch Pre-release job.


## Run #120 source-boundary finding

- Run [#120](https://github.com/xtrinmo/echo-nexus/actions/runs/50224922687) passed both app and playback Lite compile-classpath dependency checks.
- The stricter source-set gate then found `StemSeparator.kt` still importing ONNX Runtime from `playback/src/main`. The full implementation is moved to `playback/src/full`; Lite receives an API-compatible no-op stub and a regression test.
- Additional corrections: all playback-path add-on lookups are bounded and cancellable; the existing 429/503 pacing gate is wired to actual HTTP responses; manual add-on requests use cancellable OkHttp callbacks.
- Latest Release publishing is aligned with the existing `nexus-latest` stable release, not a separate prerelease tag.


## Run #123 build-script syntax correction

- Run [#123](https://github.com/xtrinmo/echo-nexus/actions/runs/50225735553) confirmed Rust ARM64 JNI compilation and artifact creation, then caught a malformed line in `app/build.gradle.kts`: removing unused GitHub OAuth fields had joined the Last.fm secret declaration to the Flow Neuro BuildConfig declaration.
- Corrected the newline and removed the now-unused synchronous ExtraAudioSources import. The run failed before dependency gates or tests; no APK was produced.
