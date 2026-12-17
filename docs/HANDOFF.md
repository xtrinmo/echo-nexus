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
- Lite flavor omits ONNX Runtime at runtime, neural model assets, and custom-font selection; classical DSP remains. Two unreferenced legacy app model files were deleted.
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
