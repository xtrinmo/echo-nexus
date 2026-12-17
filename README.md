<div align="center">

# Echo Nexus

**A community-built Android music player, evolving from Echo Music.**

Playback · Discovery · Lyrics · Offline listening · A Rust-powered audio core

[![Android CI](https://github.com/xtrinmo/echo-nexus/actions/workflows/android-build.yml/badge.svg?branch=main)](https://github.com/xtrinmo/echo-nexus/actions/workflows/android-build.yml)
[![License: GPL-3.0](https://img.shields.io/badge/License-GPL--3.0-blue.svg)](LICENSE)
[![Android 8.0+](https://img.shields.io/badge/Android-8.0%2B-3DDC84?logo=android&logoColor=white)](https://developer.android.com/about/versions/oreo)

[**Download builds**](https://github.com/xtrinmo/echo-nexus/actions/workflows/android-build.yml) · [**Report a bug**](https://github.com/xtrinmo/echo-nexus/issues/new/choose) · [**Contribute**](CONTRIBUTING.md)

</div>

---

## About

Echo Nexus is an independent, community-driven continuation of the Echo Music codebase. It retains the Android/Jetpack Compose application foundation while developing native Rust components for performance-sensitive playback work.

The project direction is:

> **Effortless on the surface. Extraordinary underneath.**

This repository is actively evolving. Feature availability, provider behavior, and platform compatibility can vary by build; items described below are project capabilities or areas of development, not a guarantee that every integration is production-ready.

## Handoff / docs

See [docs/HANDOFF.md](docs/HANDOFF.md) for audit findings, project status, decisions, and next steps.

## Screenshots

| Home | Player / Library | Lyrics |
|:---:|:---:|:---:|
| ![Home screen](Screenshots/Home.png) | ![Player and library](Screenshots/library.png) | ![Lyrics screen](Screenshots/lyrics.png) |

| Search | Apple-inspired theme | Material You theme |
|:---:|:---:|:---:|
| ![Search screen](Screenshots/search%20page.png) | ![Apple-inspired screen](Screenshots/Apple%20inspired%20music%20page.png) | ![Material You screen](Screenshots/Material%20you%20music%20page.png) |

## Project areas

- **Playback:** Media3 / ExoPlayer integration and playback reliability work.
- **Discovery:** YouTube Music and other provider integrations, subject to provider availability and policy.
- **Lyrics:** LRCLib and additional lyric-provider integrations, including timed lyrics.
- **Offline:** Download and cache infrastructure with resume-oriented work.
- **Audio:** Equalizer, effects, DSP, and native audio components.
- **Personalization:** Queue behavior, recommendations, listening history, and customization.
- **Community:** Listen-together and account/service integrations under active development.

## Download and install

1. Open [**Android CI → latest successful run**](https://github.com/xtrinmo/echo-nexus/actions/workflows/android-build.yml).
2. Open the run's **Artifacts** section and download **Echo-Nexus-APKs**.
3. Extract the ZIP and choose an APK:

| APK variant | Intended device |
|---|---|
| `app-arm64-foss-release.apk` | Most modern ARM64 Android phones |
| `app-armeabi-foss-release.apk` | 32-bit ARM devices |
| `app-x86_64-foss-release.apk` | x86_64 Android devices / emulators |
| `app-universal-foss-release.apk` | Broadest ABI coverage; larger download |

4. On your phone, allow your browser or file manager to install apps from that source, then open the APK.

**Important build notes**
- Minimum Android version: **Android 8.0 (API 26)**.
- The current CI fallback APKs are **debug-key signed** when no release keystore is configured. They are suitable for testing, not Play Store distribution.
- A successful build/signature check does not by itself prove that the app launches on every physical device. Emulator smoke testing is being added; real-device verification is still a separate step.
- If Android reports that the app conflicts with an existing Echo Music installation, uninstalling the existing app may be necessary. Back up any data you need first.

## Build from source

### GitHub Actions (recommended)

Fork or clone the repository, push a branch, and open a pull request targeting `main`. The Android CI workflow builds native Rust libraries, runs required unit tests, assembles the APK variants, and audits APK signatures, ABI directories, and required JNI libraries.

The workflow can also be started manually from **Actions → Android CI → Run workflow**.

### Local build

Requirements:
- JDK **21**
- Android SDK with **compileSdk 37**
- Android NDK **28.2.13676358**
- Rust toolchain with Android targets (the CI script installs these)

```bash
git clone https://github.com/xtrinmo/echo-nexus.git
cd echo-nexus

# Create local.properties with your Android SDK location:
echo "sdk.dir=/path/to/Android/Sdk" > local.properties

chmod +x gradlew
./gradlew assembleArm64FossDebug
# Or build the universal debug variant:
./gradlew assembleUniversalFossDebug
```

A full release build is resource-intensive; allow several GB of free memory and disk space.

## Technology

| Layer | Stack |
|---|---|
| Android build | AGP 9.0.0 · Gradle 9.9.x · JDK 21 |
| UI | Kotlin 2.5.0 · Jetpack Compose 1.10.2 · Material 3 |
| Playback | AndroidX Media3 / ExoPlayer |
| Native | Rust · JNI · C++ audio DSP |
| Data | Room · Kotlin serialization |
| Networking | Ktor · OkHttp |
| Dependency injection | Hilt |

Versions are maintained in [`gradle/libs.versions.toml`](gradle/libs.versions.toml).

## Verification status

- [x] CI builds the four FOSS ABI APK variants.
- [x] APK audit checks count, SHA-256, Android signatures, ABI directories, and required JNI libraries.
- [x] Latest completed PR verification: **225 unit tests passed** ([workflow evidence](https://github.com/xtrinmo/echo-nexus/actions/runs/49793075792)).
- [ ] Android emulator install-and-launch smoke test (being added in this PR).
- [ ] Physical-device install and first-launch verification across supported devices.
- [ ] R8 / Kotlin metadata compatibility follow-up: [Issue #15](https://github.com/xtrinmo/echo-nexus/issues/15).

We report build, emulator, and physical-device results separately; one does not imply the others.

## Contributing

Bug reports, reproducible crash logs, documentation improvements, and code contributions are welcome.

- Read [CONTRIBUTING.md](CONTRIBUTING.md) before opening a pull request.
- Use [GitHub Issues](https://github.com/xtrinmo/echo-nexus/issues) for bugs and feature proposals.
- Include device model, Android version, APK variant, and relevant logcat output for installation or launch failures.

## License and credits

This repository contains the [GNU General Public License v3.0](LICENSE). Check individual third-party components and upstream notices for their respective license terms.

Echo Music's original authors deserve credit for the upstream application, architecture, and design. Echo Nexus is an independent community project and is not an official Echo Music release.
