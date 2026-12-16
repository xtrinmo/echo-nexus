# Muse Instructions — Echo Nexus

Short context work korar age poro. Full detail: root `AGENTS.md` + `docs/AUDIT.md`.

## Echo-Nexus ki
Echo Music (v1.4.12)-er community successor. Android music app — streaming, synced lyrics,
offline playback, local media. One login e YouTube / YT Music / Spotify / Discord /
Echo Connect sync goal.

## Goal (priority)
1. Reliable — crash / 0:00 stuck playback nai, boro playlist e song drop nai
2. Fast — instant cold start + play, kom battery
3. Polished — premium, minimal UI
4. Complete sync — duplicate/conflict chara

## Ki change jabe
- Choto, reversible, ek-logical-change PR. Bug fix koro, feature delete koro na.
- Docs/templates/test scaffolding Copilot korte pare.

## Ki change jabe na
- `main` red build e rekho na. Green CI chara merge nai.
- Blind dependency upgrade na. Pinned stack: AGP `9.0.0`, Compose `1.10.2`,
  material3 `1.5.0-alpha18`, adaptive `1.4.0-alpha03`.
  material3 `1.5.0` stable blocked — age `AudioDeviceBottomSheet.kt`,
  `AppearanceSettings.kt`, `ContentSettings.kt` fix lagbe.
- Secret/token code, log, commit, chat e na.
- Phone e local heavy build na — cloud CI only.

## Build kivabe
GitHub Actions `Android CI` (`.github/workflows/android-build.yml`), push/PR/dispatch e chole.
Last green: arm64FossDebug. Per-ABI Release ekhon OOM-fail — debug build proof hisebe dhoro,
release fix alada kaj.

## Proof kivabe dite hobe
Prottek kaj er jonno: problem + expected result + proof.
Proof = green build run link, release/artifact link, joruri hole before/after number
(APK size, cold-start, playlist count). Verify korte na parle guess korbe na — bole dao.
