# Echo Nexus — active handoff

Updated: 2026-12-18

## Current delivery target
- Repository: `xtrinmo/echo-nexus`
- Package/version: `echo.music.iad1tya`, `1.4.12-lite.1` / versionCode `174` (Lite only)
- Deliverable: arm64-v8a FOSS Lite APK for Android 11–15 budget/mid-range phones.
- Build task: `./gradlew assembleArm64LiteDebug -PliteTestBuild=true -PechoLite=true` (debug-signed test APK; no R8/minify)
- Issue #17 remains open as the permanent handoff log.

## Implemented on the current fix branch
- Spotify WebView cleanup is scoped to Spotify origins; YouTube/Googlevideo origins are not targeted. Regression test: `SpotifyWebAuthIsolationTest`.
- External add-on resolution has an 8-second overall coroutine deadline. OkHttp search/stream calls are async and cancelled with the coroutine; null falls through to YouTube. Timeout test: `AddonResolutionTimeoutTest`.
- BeatThis/Silero model loading is deferred until an active Automix pair; player DataStore preferences are applied asynchronously; Coil has a non-blocking cached/default size; PoToken WebView prewarm is removed; Discord Room song lookup is suspendable and runs off Main.
- Lite flavor has no ONNX Runtime compile dependency or ONNX implementation in its main/Lite source sets. BeatThis, Silero and stem separation live in full-only FOSS/GMS sources; Lite stubs preserve APIs and fall back to classical DSP/no-op behavior. Regression test: `LiteNeuralFallbackTest`. Neural model assets are excluded from Lite.
- Redacted playback trace can be shared from Settings → System → Share playback trace. It records only event/source/result/elapsed/error-code fields.

## Known limitations / validation gates
- Built-in Monochrome/JioSaavn adapters are not used by the normal bounded online playback route yet; YouTube is preferred rather than risking a blocking synchronous request.
- CI must prove Lite variant matching, APK build, arm64-only contents, ONNX/model absence, debug certificate fingerprint, size and SHA-256, then Android 15 ARM64 emulator smoke. Do not claim a release until the Pre-release asset is present.
- Android emulator smoke is not a substitute for real-device/network playback. The user's TECNO Spark 10C must confirm online playback, downloads, Spotify-connected playback, add-on settings, background/lock-screen playback and lag.
- A debug-signed APK cannot update a production-signed install. Uninstall the old app before installing the TEST build; uninstalling can erase app data and downloads, so back them up first. Future test APKs may also use a different debug certificate. Stable release remains behind the production signing guard.

## Active work
- Fix branch: `fix/echo-nexus-lite-delivery`
- Pull request [#25](https://github.com/xtrinmo/echo-nexus/pull/25) is open; PR #23 was closed unmerged.
- Run [#125](https://github.com/xtrinmo/echo-nexus/actions/runs/50227243776) passed compile-classpath and all 385 unit tests (0 failures, 0 errors, 6 skips), then was cancelled during the old Release/R8 APK build when the fast debug workflow was pushed. Run [#127](https://github.com/xtrinmo/echo-nexus/actions/runs/50229380663) passed Lite Kotlin compilation, classpath/source boundary checks and all 385 unit tests; debug APK assembly succeeded, but the first APK verification script failed. The APK was built but not uploaded to the normal delivery artifact. The next run adds an always-uploaded diagnostic APK artifact and line-level failure tracing.
- Do not claim an APK exists until the verified Actions artifact is present and its package, ABI, size, SHA-256 and signing are recorded.


## Run #113 failure and corrective commit

- Run [#113](https://github.com/xtrinmo/echo-nexus/actions/runs/50182616500) failed at `:app:compileArm64LiteDebugKotlin` before test execution completed. The concrete causes were that the Lite flavor did not include the existing FOSS Cast no-op source set, and main-source `BeatTracker.kt` imported ONNX Runtime despite the Lite dependency being intentionally absent.
- Corrective change: share the existing `src/foss/kotlin` Cast stubs with the `lite` source set; move the full ONNX-backed `BeatTracker` into a shared full-only source directory used by `foss` and `gms`; add a public-API-compatible Lite implementation with no ONNX imports.
- ONNX Runtime dependency is now flavor-scoped to `foss` and `gms`, not Lite. CI explicitly checks `arm64LiteDebugCompileClasspath` and fails if ONNX appears.
- Last.fm credentials were removed from the Gradle source and are read from `LASTFM_API_KEY` / `LASTFM_SECRET` environment variables. No credential values are logged or committed.
- The main-branch release job runs only after APK verification and Android 15 ARM64 emulator smoke. It creates the separate `v1.4.12-lite.1` debug-signed Pre-release and posts the direct APK URL to Issue #17. It never modifies `nexus-latest`. Stable publishing remains guarded by `KEYSTORE_BASE64`, `STORE_PASSWORD`, `KEY_ALIAS`, and `KEY_PASSWORD`.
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


## Lite TEST delivery pipeline (2026-12-18)

- The Lite TEST artifact is intentionally debug-signed and is not a stable/production release. Tag: `v1.4.12-lite.1`; title: **Echo Nexus Lite arm64 TEST build (debug signed)**.
- Lite flavor version is `1.4.12-lite.1` / versionCode `174`; package remains `echo.music.iad1tya` so installation requires uninstalling any production-signed copy first. This may erase app data and downloaded files; back them up first.
- PR CI order: compile `:app:compileArm64LiteDebugKotlin` first, required unit tests second, debug APK assembly third. No R8/minify step is used for this TEST APK.
- Emulator smoke is a separate ARM64 runner job after the APK artifact has been uploaded; it does not block the APK upload step.
- Gradle task-output/build cache, Rust Cargo cache, Android NDK cache and Robolectric cache are enabled. Rust source diffs trigger a Rust build; otherwise committed ARM64 JNI libraries are verified in place (ELF architecture, JNI exports, SHA-256) without recompilation.
- `org.gradle.configuration-cache` is deliberately not enabled until plugin compatibility is proven; `--parallel` and `--build-cache` are used.
- The Lite manifest overlay removes Google Cast provider metadata and the Cast reconnection service. Lite Cast API stubs remain in place for the shared playback path.
- Stable production signing remains a separate manual gate. This workflow never moves or overwrites `nexus-latest`.
- Local environment limitation: this sandbox cannot resolve GitHub over the network and has no checked-out Android project/SDK, so a local Android APK build cannot be claimed. CI is the Android compiler/emulator verifier.


## Run #126 workflow parser failure and correction

- Run [#126](https://github.com/xtrinmo/echo-nexus/actions/runs/50229225074) failed before job creation (zero jobs). The workflow-level shell here-document delimiter was not indented inside the YAML `run: |` block, so the YAML block ended early.
- Corrective change: indent the complete issue-comment here-document inside the block scalar. Also normalize shell `printf` newline escapes and grep regular-expression escapes in the APK verification/static audit steps.
- This was a workflow syntax failure, not a Kotlin, unit-test, or APK failure. No APK was produced by Run #126.


## Run #127 APK verification failure (2026-12-18)

- Run [#127](https://github.com/xtrinmo/echo-nexus/actions/runs/50229380663) completed Kotlin compile, dependency/source boundary checks and required tests successfully. Test report: 385 tests, 0 failures, 0 errors, 6 skipped.
- `Build arm64 Lite TEST APK (debug signed; skip R8/minify)` succeeded.
- `Verify arm64 Lite APK` failed before the normal artifact upload. The GitHub job-log download exceeded the connector's 64 MiB decoded-message limit (reported payload ~299.7 MB), so the exact failed shell assertion could not be retrieved through that endpoint.
- Follow-up pipeline change: always upload a short-lived diagnostic APK artifact immediately after build, search all APK output directories rather than assuming one exact path, and use an ERR trap plus explicit markers for package/version/ABI/native-library/model/signature checks. This allows APK inspection even if a verification assertion fails.


## Run #127 verification follow-up

- The first verification implementation failed after the debug APK assembly step. The full Actions job log exceeded the connector's decoded-response limit, so the exact failing assertion could not be read from the log endpoint.
- Source inspection found over-escaped newline and regular-expression sequences in the verification shell block. The next revision normalizes these escapes, emits explicit diagnostics for each gate, searches all APK output folders, and uploads the built APK to a short-retention diagnostic artifact even when verification fails.
- Do not treat the debug APK as verified until the diagnostic run passes every gate.
