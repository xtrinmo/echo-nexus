# Echo-Nexus Technology Strategy

**Decision status:** PROPOSED TARGET ARCHITECTURE — implementation and migration are not yet complete.  
**Decision date:** 2026-12-16  
**Applies to:** Android first; iOS and desktop after core and release gates are proven.

## 1. The short answer

Build Echo-Nexus around **Rust + Kotlin**:

- **Rust = the shared product engine.** Portable domain logic, audio/DSP processing, metadata normalization, queue and playback policy, library rules, caching, sync protocol and other deterministic core services.
- **Kotlin = the product interface and platform layer.** Compose UI, Android lifecycle and permissions, Android media/session integration, platform services, and the narrow bridge to Rust.
- **Compose Multiplatform = the preferred GUI path.** Keep the current Android Jetpack Compose application working; evaluate and adopt shared Compose Multiplatform UI incrementally for Android, iOS and desktop only after a representative screen and platform integration pass real tests.
- **C/C++ = legacy or platform-specific exception, not a third core.** Retain only where a concrete NDK/platform/dependency need exists. No new general business logic in C/C++.

This is a target, not a claim that the current repository already follows it completely.

## 2. Why this is the practical choice

### Rust for the engine

Rust gives the project one portable implementation for performance-sensitive and correctness-sensitive logic, with strong compile-time memory and concurrency guarantees. Cargo also provides a single native dependency/build system for Rust modules.

Use Rust where it can be tested independently of Android and reused by more than one client. Do not move Android framework calls, UI state, permissions, MediaSession APIs or lifecycle ownership into Rust just to maximize Rust line count.

### Kotlin for the product and GUI

The existing product is already Kotlin + Jetpack Compose. Kotlin has direct access to Android APIs and avoids introducing a second mobile UI runtime. Compose provides declarative UI, reusable components, animation and accessibility semantics.

Kotlin remains the platform adapter and presentation language—not a competing second implementation of Rust-owned domain rules.

### Compose Multiplatform for expansion

As of this decision, official Kotlin documentation lists Compose Multiplatform as stable for Android, iOS and desktop, while its WebAssembly web target remains Beta. This makes it a credible future GUI reuse path, not a reason to rewrite the Android app immediately.

Adopt it in slices:
1. Establish design tokens and UI-independent state/contracts.
2. Select one representative screen (for example, library or settings) and share it.
3. Verify accessibility, navigation, media controls, performance and platform conventions on Android, iOS and desktop.
4. Expand only if shared UI reduces maintenance without harming native experience.

Do not promise web support until the relevant Compose web target and all required product capabilities pass production acceptance.

## 3. Language policy

| Area | Default | Rule |
|---|---|---|
| Shared engine and domain | Rust | One authoritative implementation per capability |
| Android app, UI and adapters | Kotlin | Use Android APIs directly where appropriate |
| Shared GUI for future clients | Kotlin + Compose Multiplatform | Adopt incrementally after platform verification |
| Existing native USB/fingerprint code | C/C++ temporarily | Keep only with documented owner, tests and a migration/retention decision |
| Build and CI configuration | Gradle Kotlin DSL + Cargo | Tooling/configuration does not count as another app runtime |
| Scripts | Existing shell only where necessary | No new Python/Node runtime dependency for ordinary builds |

Do not add Dart/Flutter, JavaScript/TypeScript/React Native, C#, Go, Python application services, or a separate Rust GUI toolkit unless a future, evidence-backed requirement cannot be met by the selected stack.

A language is not removed merely to make a chart look simple. Before deleting or porting code, verify its callers, behavior, licensing, performance, tests, ABI requirements and replacement parity.

## 4. Target architecture

```text
                  Android / iOS / Desktop clients
                 Kotlin + Compose Multiplatform GUI
                              |
                    Kotlin platform adapters
              lifecycle / permissions / media APIs
                              |
                    narrow stable FFI boundary
                              |
                    Rust Echo-Nexus Core
       domain / queue / metadata / DSP / library / sync
                              |
                  storage and platform adapters
                              |
             OS APIs, filesystem, network, audio I/O

      Existing C/C++ modules: isolated compatibility adapters
      (not a parallel domain engine; remove only after parity)
```

### Rust core crate boundaries

Prefer a small number of cohesive crates. Do not create one crate per feature by default.

Initial logical boundaries (not a requirement to create all immediately):
- `echo-core`: domain types, errors, orchestration contracts.
- `echo-audio`: audio processing/DSP and audio-engine abstractions.
- `echo-metadata`: normalization and metadata parsing.
- `echo-library`: library/playlist/queue rules and persistence contracts.
- `echo-sync`: protocol and conflict-resolution logic, only after requirements are specified.

The existing `echo_dsp`, `echo_usbaudio`, and `echo_metadata` crates must be assessed and consolidated only where responsibilities overlap. Do not rename or split crates for aesthetics.

### Kotlin responsibilities

- Compose screens, design system, navigation and accessibility.
- Android lifecycle, permissions, notifications and audio focus.
- MediaSession/Media3 and Android-specific playback integration while it remains the verified platform playback path.
- USB device discovery/permission flow and platform API access.
- Rust bridge, typed DTO conversion, coroutine dispatch and lifecycle cancellation.
- No duplicated business rules that belong in Rust.

## 5. GUI and premium design standard

The framework does not create a premium product by itself. The product needs a coherent visual system and disciplined interaction design.

- Compose design system: typography scale, spacing, shape, color, elevation, icons, motion and component states.
- Signature visual identity: restrained green/black/white, with carefully designed light and dark themes.
- High-quality artwork, album grids, now-playing surfaces, waveform/visualizer and responsive layouts only when they improve music use.
- Motion and glass/blur effects are opt-in design tools; never at the cost of readability, accessibility, battery or frame pacing.
- Every screen has loading, empty, offline, error, permission, selected and recovery states.
- Use stable UI state models; keep expensive audio work and disk/network operations off the main thread.
- Measure frame pacing, startup, scrolling, memory and battery on real devices.

Do not copy another app's protected assets or distinctive interface. Aim for comparable craft, not imitation.

## 6. Rust/Kotlin boundary rules

The JNI boundary must remain small and boring:

- Version the native API and document ownership/lifetime rules.
- Prefer typed request/result structures and explicit error codes/messages.
- Never let a Rust panic unwind across FFI; contain panics at the boundary.
- Do not block the UI thread; define thread affinity and dispatch rules.
- Support cancellation and lifecycle-safe shutdown for long-running operations.
- Avoid frequent tiny JNI calls in audio hot paths; use bounded buffers or batched operations.
- Validate all sizes, offsets, channels, sample rates and handles at the boundary.
- Test ABI compatibility and every shipped Android ABI.
- Keep a Kotlin fallback only when its behavior is explicitly temporary or required for platform access; parity tests and a removal condition are mandatory.

## 7. Migration plan

### Phase 0 — Make the current native path reproducible

- Inventory all Rust crates, C/C++ sources, JNI methods, generated/prebuilt `.so` files and Kotlin call sites.
- Confirm the actual build scripts and CI build every native library from source.
- Pin the tested Rust toolchain and NDK; avoid floating, unverified native toolchains.
- Add ABI matrix checks, symbol/load checks and JNI contract tests.
- Record which native library is used by each app module and product flavor.

### Phase 1 — One Rust core contract

- Define shared domain types, error model, threading and cancellation contracts.
- Separate pure Rust tests from Android integration tests.
- Add fixtures and compatibility tests before changing production call sites.
- Select one small, low-risk duplicated domain capability as the first migration.

### Phase 2 — Consolidate native functionality

- Compare Rust DSP/metadata/USB crates with C/C++ implementations and Kotlin fallbacks.
- Choose one authoritative implementation per capability based on test coverage, device behavior, latency, CPU, memory and maintainability.
- Port only when Rust provides a net benefit and parity is provable.
- Remove obsolete code only after all callers and shipped artifacts are accounted for.

### Phase 3 — Make Rust core authoritative

- Move shared domain rules into Rust in bounded slices.
- Keep Android-only integration in Kotlin.
- Ensure app builds cannot silently use stale or missing native libraries.
- Verify crash recovery, audio lifecycle, offline behavior and data migrations.

### Phase 4 — Reuse the product

- Prove Compose Multiplatform on a representative iOS and desktop slice.
- Keep native platform adapters where APIs require them.
- Publish platform-specific support matrices and release artifacts.
- Treat web as a separate feasibility gate until its UI framework status and product needs justify it.

## 8. Acceptance gates

No phase is complete without evidence for:

1. Reproducible clean build from a fresh checkout.
2. Rust unit and integration tests.
3. Kotlin unit and Android instrumentation tests.
4. JNI boundary and ABI load tests.
5. Real-device playback and audio-route verification.
6. Performance comparison against the previous implementation.
7. Error handling, cancellation, shutdown and recovery tests.
8. License and dependency review.
9. Documentation and contributor instructions.
10. Reviewable PR with CI evidence and rollback plan.

A successful compile alone is not proof of runtime correctness or performance.

## 9. Toolchain policy

- Use the latest stable Rust release that has passed the repository's CI and ABI matrix; pin that exact version for reproducible builds and update deliberately.
- Use stable Kotlin, Compose, Android Gradle Plugin, Gradle and NDK versions that are mutually compatible and verified by CI.
- Do not adopt preview/nightly compilers or alpha UI dependencies in production paths without a documented exception.
- Keep dependency versions centralized and avoid unnecessary libraries.
- Upgrade one logical dependency group at a time with tests and release notes.



## 10. Current repository evidence and blockers

The following facts were checked against the inspected `main` snapshot. They describe the repository as it exists, not the target state.

- The tree contains 988 Kotlin files, 10 Rust files, 27 C/C++ source/header files, one Java file, three JavaScript files and four Python files. These are raw path counts, not weighted code or runtime measurements.
- The Rust workspace has three members: `echo_dsp`, `echo_usbaudio` and `echo_metadata`. Matching Kotlin JNI bridge/loader code exists for the DSP, USB audio and metadata libraries.
- The Android app uses Kotlin, Jetpack Compose and Media3. The current app should not be rewritten to a new UI stack as part of the Rust-core migration.
- The USB-audio module also contains a substantial C++ JNI bridge, descriptor parser and USB stream engine. The fingerprinting area contains C++/CMake code. Their responsibilities and runtime callers must be mapped before deciding whether to retain or port them.
- `rust/build_android.sh` currently selects a macOS NDK toolchain path (`darwin-x86_64`) and falls back to a macOS SDK directory. That makes the script unsuitable as-is for the repository's Ubuntu GitHub Actions runner.
- The inspected `.github/workflows/android-build.yml` does not invoke `rust/build_android.sh`; it installs the NDK with a permissive `|| true` and marks the required unit-test step `continue-on-error: true`. A green workflow therefore does not currently prove that Rust native libraries were rebuilt or that those unit tests passed.
- The Rust build script copies generated shared libraries into module `jniLibs` directories. CI must build them from source for each supported ABI and verify the resulting artifacts, rather than silently packaging stale checked-in binaries.

### Immediate engineering queue

1. Make Rust Android cross-compilation work on the Ubuntu CI runner using detected NDK paths and the correct host prebuilt toolchain; fail loudly when prerequisites are missing.
2. Add a CI job that builds all supported Rust Android targets from a clean checkout and verifies each expected shared library and exported JNI symbol.
3. Make required unit tests fail the workflow; remove `continue-on-error: true` from required test steps.
4. Map every Kotlin JNI declaration to its native implementation and every native library to its Gradle packaging path.
5. Compare Rust and C++ implementations of DSP/USB/metadata, record the actual production call path and choose one authoritative implementation per responsibility.
6. Add native unit tests and JNI integration tests before moving production callers.
7. Benchmark audio latency, underruns, CPU, memory and battery on physical Android devices before claiming the Rust path is faster or more reliable.

These are the first practical gates. Do not start a large rewrite before they are closed.

## 11. Decision summary

**Target:** Rust core + Kotlin/Compose GUI + minimal native glue.

**Preferred future GUI reuse:** Compose Multiplatform for Android, iOS and desktop, introduced incrementally.

**Not approved by default:** a new Flutter/React Native/Electron/Tauri/Slint application layer, a parallel C++ engine, or a multi-language microservice architecture.

**Important:** This architecture deliberately optimizes for reliability, speed, premium UX and long-term maintainability—not for the smallest theoretical number of source files. Current code must be audited before any rewrite or deletion.

## References

- Rust releases: https://blog.rust-lang.org/releases/
- Compose Multiplatform supported platforms and stability: https://kotlinlang.org/docs/multiplatform/supported-platforms.html
- Compose Multiplatform production readiness: https://kotlinlang.org/docs/multiplatform/faq.html
- Android Developers — Kotlin Multiplatform: https://developer.android.com/kotlin/multiplatform/
