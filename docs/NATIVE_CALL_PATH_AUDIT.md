# Native Call-Path Audit

**Audit basis:** source inspection of the current `main` snapshot `14170d23c51bda8860ef7e659c044d6cc5702ce1`, plus the Rust Android build artifact from PR #9 (run `49754693988`). This document distinguishes source-level call-path evidence from device/runtime verification.

## Executive summary

Echo-Nexus currently packages three Rust JNI libraries across four Android ABIs. The Android Kotlin code has explicit JNI loaders for all three libraries. The USB-audio path has a concrete Kotlin-to-Rust call chain from USB device discovery through Media3's custom audio sink. DSP has conditional native acceleration with Kotlin fallback. Metadata cleaning tries Rust first and falls back to Kotlin.

A second USB-audio implementation exists in C++ under `usbaudio/src/main/cpp`, exporting the same JNI names as the Rust implementation. The inspected `usbaudio/build.gradle.kts` does not declare `externalNativeBuild`; therefore the C++ source is not shown as part of the module's normal Gradle native build. Do not delete it until all Gradle conventions, custom tasks, packaging inputs, and generated APK contents have been checked.

## Rust native artifact map

| Rust workspace crate | Android library name | Build output copied to |
|---|---|---|
| `echo_dsp` | `libecho_dsp.so` | `audio-dsp/src/main/jniLibs/<abi>/` |
| `echo_usbaudio` | `libusbaudio_driver.so` | `usbaudio/src/main/jniLibs/<abi>/` |
| `echo_metadata` | `libecho_metadata.so` | `app/src/main/jniLibs/<abi>/` |

The workspace root `rust/Cargo.toml` contains exactly these three members. The app depends on the `:audio-dsp`, `:dsp-core`, `:usbaudio`, and other product modules. Android's normal `jniLibs` packaging path is used; the app Gradle configuration has a `packaging { jniLibs { ... } }` block.

## DSP: Kotlin / Media3 to Rust

### Product path

1. `MusicService.createExoPlayer()` creates `CustomEqualizerAudioProcessor`, `AutomixDuckAudioProcessor`, `StereoWidenerAudioProcessor`, and `SpatialReverbAudioProcessor`.
2. `MusicService.createRenderersFactory()` inserts these processors into Media3's `DefaultAudioProcessorChain`.
3. The processors receive PCM buffers from Media3 and conditionally invoke `NativeDspBridge`.
4. `dsp-core/.../NativeDspBridge.kt` loads `echo_dsp` with `System.loadLibrary("echo_dsp")`. If loading fails, processors use their Kotlin paths.

### Native call status

| Capability | Kotlin implementation | Rust JNI use observed |
|---|---|---|
| Parametric EQ | `CustomEqualizerAudioProcessor` / Kotlin filter bank | No call to native EQ methods observed in this processor; Rust EQ exports currently appear unused by this production path |
| Stereo widening | `StereoWidenerAudioProcessor` | Calls `nativeStereoWidenerProcessPcm16` when library is loaded and buffers are direct; otherwise Kotlin fallback |
| AutoMix duck | `AutomixDuckAudioProcessor` | Creates/configures/processes/flushes/destroys a Rust handle; native processing is conditional (e.g. no active HP/LP sweep and direct buffers), otherwise Kotlin fallback |
| Reverb / spatial 8D | `SpatialReverbAudioProcessor` | Creates/configures/processes/flushes/destroys a Rust handle when loaded and direct buffers are available; otherwise Kotlin fallback |

The Rust DSP library exports 16 JNI methods for the EQ, widener, reverb and duck bridge. The 16 exported symbols must not be interpreted as 16 production-used operations: the current Kotlin EQ processor is implemented in Kotlin, and its native EQ counterparts have not been observed in the active Media3 processor path.

`DspControllerImpl` stores EQ/reverb state and manages registered processors. `MusicService` constructs its player processors directly; do not assume `DspControllerImpl.createProcessors()` is the sole construction path.

## USB audio: Android USB APIs to Rust

### Observed runtime call chain

1. `MusicService` owns a `UsbAudioDriver` and lazy `UsbDacManager`.
2. When bit-perfect USB DAC support is enabled, `MusicService` registers the manager.
3. `UsbDacManager` observes USB attach/detach and permission events, opens the device with Android `UsbManager.openDevice()`, reads raw descriptors, and calls `UsbAudioDriver.parseDescriptors()`.
4. The manager publishes a `Connected` state containing the `UsbDeviceConnection`, capabilities and file descriptor.
5. `MusicService` creates `UsbDacAudioSink` and wraps it with `RoutingAudioSink`; the router selects it only when bit-perfect mode is enabled, a DAC is connected, and the format is supported.
6. `UsbDacAudioSink` calls `UsbAudioDriver.startStream()`, `getAvailableWrite()`, `writeAudio()`, `hasPendingData()`, `flushStream()`, and `stopStream()`.
7. `UsbAudioDriver.kt` loads `usbaudio_driver`. Its native JNI methods map to `rust/echo_usbaudio/src/lib.rs`, which owns descriptor parsing, the ring buffer and USB stream engine.

The wrapper has JVM fallbacks for host tests. Those fallbacks do not prove Android native playback.

### C++ duplicate implementation

The following C++ source exists:
- `usbaudio/src/main/cpp/CMakeLists.txt`
- `usbaudio/src/main/cpp/jni_bridge.cpp`
- `usbaudio/src/main/cpp/descriptor_parser.cpp`
- `usbaudio/src/main/cpp/spsc_ring_buffer.cpp`
- `usbaudio/src/main/cpp/usb_stream_engine.cpp`

The C++ JNI bridge exports the same `Java_echo_music_usbaudio_UsbAudioDriver_*` entry-point names as the Rust crate. However, the inspected `usbaudio/build.gradle.kts` is a plain Android library configuration and contains no `externalNativeBuild` block. The inspected app Gradle file packages JNI libraries but does not configure this CMake project.

**Classification:** duplicate legacy/native source present; not shown as wired into the inspected module Gradle build; final "unbuilt/unreferenced" classification remains pending a repo-wide audit of convention plugins, custom tasks, generated artifacts, and APK contents. Do not remove it yet.

## Metadata: Kotlin wrapper to Rust

1. `NativeMetadataCleaner.kt` loads `echo_metadata` and declares `nativeClean`.
2. `MetadataCleaner.clean()` calls `NativeMetadataCleaner.nativeClean()` first when the library is loaded.
3. If the library is unavailable or the native call returns null, the Kotlin implementation performs the cleaning fallback.
4. Rust implementation: `rust/echo_metadata/src/lib.rs`.

The module-level wrapper path is confirmed. All higher-level application callers of `MetadataCleaner.clean()` still need to be enumerated before claiming the complete product call graph.

## Artifact proof from PR #9

GitHub Actions run: https://github.com/xtrinmo/echo-nexus/actions/runs/49754693988

Artifact: `Rust-Android-JNI-12-ABI` (artifact ID `16977918611`).

The downloaded archive was independently inspected:
- 12 non-empty `.so` files (3 libraries × 4 ABIs).
- All file sizes and SHA-256 hashes matched the generated manifest.
- ELF machine types matched the ABI: AArch64, ARM, x86-64 and i386.
- JNI symbols checked with `nm -D --defined-only`: 16 DSP + 14 USB-audio + 1 metadata exports per ABI = 124/124 checks passed.

This is native build/artifact proof, not proof of physical USB DAC playback or a completed APK release. At the time of this audit, the full Android workflow was still running its unit-test step; no green workflow claim is made here.

## Next verification work

1. Enumerate all Gradle convention plugins and custom tasks for CMake/NDK references; inspect APK/AAB contents for the selected `libusbaudio_driver.so`.
2. Compare Rust and C++ USB behavior, thread-safety, transfer scheduling, error paths and licensing before any removal.
3. Trace every production caller of `MetadataCleaner.clean()`.
4. Identify every call-site of `DspControllerImpl.createProcessors()` and native EQ exports.
5. Add Android instrumentation/native smoke tests for library load and representative JNI calls.
6. Only then decide whether to consolidate or retire duplicate native implementations.
