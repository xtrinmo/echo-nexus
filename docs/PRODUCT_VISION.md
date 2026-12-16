# Echo-Nexus Product Vision

> **The freedom of open source. The soul of music. The precision of great engineering. The beauty of world-class design.**

**Product principle:** Effortless on the surface. Extraordinary underneath.  
**Engineering principle:** Engine-first. Quality-driven. Performance-obsessed. Community-powered.

Echo-Nexus aims to become a reference-quality open music platform: excellent for listeners, dependable for musicians and music enthusiasts, understandable and extensible for developers, and welcoming to the open-source community.

This document defines the intended quality bar. It is a direction and acceptance framework—not a claim that every capability described here already exists.

## 1. The four pillars

### 1.1 Music experience

The listener experience comes first.

- Playback must be dependable across supported sources, devices, audio routes and app lifecycle transitions.
- Library, playlists, queue, history, metadata, artwork and lyrics should be coherent and predictable.
- Offline use should be a first-class experience, with transparent download, cache and storage behavior.
- Audio controls should be discoverable, responsive and accessible; advanced controls must not overwhelm ordinary listening.
- Provider integrations must respect provider terms, user privacy, and applicable access restrictions.
- Every advertised feature must have a verified implementation path and documented limitations.

### 1.2 Developer experience

The repository should be a place where skilled engineers—and first-time contributors—can make safe progress.

- Maintain a clear module map, architecture decisions, build instructions and dependency ownership.
- Prefer small, cohesive modules and stable interfaces over unnecessary rewrites.
- Use Rust, Kotlin, C/C++, or other technologies where each is demonstrably appropriate; language choice is not a scorecard.
- Document public APIs, data contracts, threading rules, error behavior and extension points.
- Make builds reproducible and tests meaningful; required test failures must fail CI.
- Provide focused issues, contribution guidance, code review expectations and actionable diagnostics.

### 1.3 UI/UX and visual design

The interface should be recognizable, calm, precise and premium—not merely decorated.

- Establish a consistent design system for color, typography, spacing, shape, elevation, iconography, motion and component states.
- Use a restrained NVIDIA-inspired green, black and white identity, while preserving excellent light and dark themes.
- Take inspiration from the clarity, restraint and craft of leading consumer software; do not copy proprietary assets or distinctive protected interfaces.
- Treat Liquid Glass-like materials, blur, translucency and motion as optional tools—not default decoration.
- Prioritize hierarchy, readability, touch targets, one-handed use, responsive layouts and accessibility.
- Design every state: loading, empty, offline, permission denied, partial failure, playback error, success, selection and recovery.
- Respect reduced-motion preferences and avoid effects that harm battery, frame pacing, contrast or readability.

### 1.4 Open-source community

The project should earn trust through transparency and contribution quality.

- Preserve upstream attribution, license obligations and third-party notices.
- Keep roadmap, known limitations, security reporting and release status honest.
- Welcome contributions with clear scope, respectful reviews and reproducible instructions.
- Credit contributors and upstream projects accurately.
- Avoid artificial activity metrics, inflated feature counts and unsupported superiority claims.
- Make important product and architecture decisions reviewable through issues and decision records.

## 2.1 Technology architecture: Rust core, Kotlin GUI

Echo-Nexus should use a deliberately small, practical application stack:

- **Rust is the platform-independent product core.** Over time, move domain rules, playback orchestration, queue/state transitions, audio processing, metadata normalization, library logic, sync protocol and other reusable engine behavior into well-defined Rust crates.
- **Kotlin + Jetpack Compose is the Android GUI and platform adapter.** Kotlin owns Android UI, lifecycle, permissions, MediaSession/Media3 integration where Android APIs require it, platform services and the boundary to the Rust core.
- **Keep the boundary explicit.** Prefer a small, versioned JNI interface with typed request/result models, documented threading, cancellation, error mapping and ownership rules. Do not expose Rust implementation details throughout UI code.
- **Do not add a third application language by default.** C/C++ may remain behind a narrow adapter when an Android/NDK API or existing native dependency requires it. It should not become a second competing domain core.
- **Cross-platform GUI direction:** first stabilize the Rust core and Android Kotlin interface. Evaluate Kotlin Multiplatform/Compose Multiplatform for additional GUI targets before introducing Swift, Dart, JavaScript/TypeScript, C# or another UI stack. Native platform-specific code is permitted only for a documented platform requirement.
- **No parallel implementations.** Each domain capability must have one authoritative implementation. Kotlin should call the Rust core rather than reimplementing the same business rules; temporary migration adapters must have an owner, parity tests and a removal condition.
- **Do not perform a blind rewrite.** Preserve working behavior while migrating one bounded capability at a time. Compare old and new behavior with fixtures, contract tests and regression tests before switching the production path.
- **Keep build tooling proportional.** Use Cargo for Rust and the existing Gradle/Android toolchain for the app. Avoid extra package managers, code generators, runtimes and wrapper layers unless they solve a demonstrated problem.

The target is **Rust for the engine, Kotlin for the Android experience, and the smallest possible native/platform glue**. This is an architectural direction, not a claim that the migration is complete.

## 2.2 Practical Rust-core migration gates

A module is not considered migrated merely because a Rust crate or JNI function exists. Each migration must:

1. Identify the current source of truth, callers, data contracts and user-visible behavior.
2. Define a Rust API that is independent of Android UI and can be tested on a host machine where practical.
3. Provide deterministic unit tests and fixtures for edge cases, errors and backward compatibility.
4. Add JNI integration tests or Android instrumentation coverage for the platform boundary.
5. Verify threading, cancellation, memory ownership, panic containment and error conversion.
6. Build and package every supported Android ABI from source in CI; do not rely on untracked or stale prebuilt shared libraries.
7. Compare behavior and performance against the existing implementation on representative real devices.
8. Switch callers only after parity and rollback are demonstrated; remove the old implementation only after usage and compatibility checks.
9. Update architecture documentation, module ownership and contributor build instructions.

### Migration order

Use dependency-aware slices, not a repository-wide rewrite:

- **Stage 0 — Foundation:** reproducible Cargo/NDK builds, CI ABI matrix, JNI contract conventions, native test strategy and an inventory of every current Kotlin/native implementation.
- **Stage 1 — Pure domain logic:** migrate platform-independent logic with clear inputs/outputs first (for example metadata normalization and queue/domain rules), where tests can prove parity.
- **Stage 2 — Audio engine:** consolidate DSP and playback-engine responsibilities behind Rust APIs; retain Android Media3/MediaSession integration in Kotlin where platform APIs are required.
- **Stage 3 — Library and sync core:** move portable data/domain rules and sync protocol into Rust only after persistence, migrations, offline behavior and conflict rules are specified and tested.
- **Stage 4 — Platform expansion:** reuse the Rust core for additional clients; choose the GUI strategy after a working Android product and platform feasibility evidence exist.

Do not set calendar deadlines or claim a stage complete without the required evidence.
## 2. Experience principles

1. **Clarity before spectacle.** The user should understand what is happening and what they can do next.
2. **Fast by design.** Avoid unnecessary work on startup, the main thread, playback hot paths and rendering.
3. **Reliable under failure.** Network loss, provider errors, process death and storage pressure must have understandable outcomes.
4. **Consistent, not identical.** Shared behavior and design language should adapt to each platform's conventions.
5. **Progressive complexity.** Simple listening stays simple; advanced capabilities remain available without cluttering the core flow.
6. **Respect user control.** Make permissions, downloads, sync, data export and deletion behavior understandable.
7. **Honest capability boundaries.** Clearly distinguish implemented, experimental, planned, unsupported and unverified features.

## 3. Engineering quality gates

A feature is not Production Ready merely because it compiles or has a visible screen.

| Gate | Required evidence |
|---|---|
| Functional behavior | Real implementation connected to the intended user flow; no placeholder actions presented as complete |
| Correctness | Unit, integration and regression tests appropriate to the risk |
| Failure handling | Recoverable errors, useful diagnostics, no avoidable crash or project/library data loss |
| Performance | Measured startup, interaction, playback, memory, CPU/GPU, battery and thermal impact where relevant |
| Device/platform verification | Tests on the actual supported device classes and OS versions |
| Accessibility | Semantics, screen-reader labels, contrast, touch targets, keyboard support and reduced motion |
| Release integrity | Reproducible build, accurate signing label, artifact verification, checksums and source revision |
| Documentation | User-facing behavior, limitations, configuration and maintenance notes updated |

A gate that cannot yet be tested must be marked **BLOCKED** or **NOT VERIFIED**, not silently treated as passed.

## 4. UI/UX acceptance checklist

Before a screen or interaction is called complete, review:

- [ ] Clear information hierarchy and a coherent primary action.
- [ ] Consistent design tokens and reusable components.
- [ ] Correct typography, spacing, alignment and icon meaning.
- [ ] Light and dark theme behavior, including contrast.
- [ ] Loading, empty, error, offline and permission states.
- [ ] Touch target size, screen-reader semantics and focus order.
- [ ] Responsive behavior on compact and expanded layouts.
- [ ] Motion is purposeful, interruptible and performance-conscious.
- [ ] No dead controls, misleading affordances or decorative fake functionality.
- [ ] Real-device screenshots and interaction evidence attached to the relevant PR when UI changes.

## 5. Platform strategy

Android is the first delivery target. Other platforms must be evaluated and delivered as real products, not empty project scaffolds or marketing checkboxes.

For each platform, verify its application entry point, native integration, media stack, packaging, signing, CI runner, automated tests, supported features and known gaps. Cross-platform claims require working artifacts and platform-specific verification.

Shared code is valuable when it improves correctness and maintainability. Native adapters and platform-specific UI are appropriate when they provide a better user experience or access to required system capabilities.

## 6. Sync and data trust

Cross-device sync is a product capability, not a label for local network features.

Before claiming account-based sync, establish:
- A real service/backend and documented API contract.
- Authentication, authorization and secure credential handling.
- Data ownership, export, deletion and retention behavior.
- Offline-first operation and explicit conflict-resolution rules.
- Duplicate prevention, retries, idempotency and schema migration.
- Privacy boundaries and observability without leaking personal data.
- Successful integration tests using at least two independent clients.

LAN listening/party synchronization and account-based library synchronization must be named and documented separately.

## 7. Release and communication rules

- Every release identifies its source commit and build workflow.
- Debug-signed builds are explicitly labelled and never represented as store-ready production builds.
- ABI-specific artifacts are published only after their contents are verified.
- Checksums and artifact sizes are generated from the actual release files.
- Release notes state what changed, what was tested, what remains limited and any migration or security concerns.
- A green workflow is meaningful only when required tests actually ran and could fail the workflow.

## 8. Status vocabulary

Use these labels consistently in issues, roadmap entries and reports:

- **PLANNED** — accepted direction; no implementation claim.
- **INVESTIGATING** — evidence gathering or design work in progress.
- **IMPLEMENTED** — code exists; verification is incomplete.
- **TESTED** — relevant automated tests and builds passed.
- **VERIFIED** — acceptance evidence exists for the stated device/platform scope.
- **BLOCKED** — a named dependency, owner action or unavailable test prevents progress.
- **DEPRECATED** — intentionally being phased out, with migration guidance where needed.

## 9. What success looks like

Echo-Nexus succeeds when listeners trust it with their everyday music, contributors enjoy improving it, developers can understand and extend it, and the wider community can verify its claims.

The ambition is world-class quality. The proof must be working software, thoughtful design, maintainable engineering, accessible experiences, trustworthy releases and a healthy community—not slogans or feature-count competition.

---

**Scope note:** This vision does not assert that all listed features, platforms, sync services or quality gates are currently implemented. Current status must be established in the reverse-engineering report and feature verification matrix.
