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
