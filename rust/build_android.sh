#!/usr/bin/env bash
set -euo pipefail

export PATH="$HOME/.cargo/bin:$PATH"

# Build every Rust JNI library for the Android ABIs shipped by Echo Nexus.
# Supports Linux and macOS NDK host toolchains; API 26 matches app minSdk.

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
RUST_DIR="$ROOT_DIR/rust"
API_LEVEL="${ANDROID_API_LEVEL:-26}"
NDK_VERSION="${ANDROID_NDK_VERSION:-28.2.13676358}"

fail() {
  echo "ERROR: $*" >&2
  exit 1
}

if [[ -n "${ANDROID_NDK_HOME:-}" ]]; then
  NDK_DIR="$ANDROID_NDK_HOME"
elif [[ -n "${ANDROID_NDK_ROOT:-}" ]]; then
  NDK_DIR="$ANDROID_NDK_ROOT"
else
  SDK_ROOT="${ANDROID_SDK_ROOT:-${ANDROID_HOME:-}}"
  if [[ -z "$SDK_ROOT" ]]; then
    for candidate in "$HOME/Android/Sdk" "$HOME/Library/Android/sdk"; do
      if [[ -d "$candidate/ndk" ]]; then
        SDK_ROOT="$candidate"
        break
      fi
    done
  fi
  [[ -n "$SDK_ROOT" ]] || fail "Set ANDROID_NDK_HOME (preferred) or ANDROID_SDK_ROOT/ANDROID_HOME."
  NDK_DIR="$SDK_ROOT/ndk/$NDK_VERSION"
  if [[ ! -d "$NDK_DIR" && -d "$SDK_ROOT/ndk" ]]; then
    NDK_DIR="$(find "$SDK_ROOT/ndk" -mindepth 1 -maxdepth 1 -type d -print | sort -V | tail -n 1)"
  fi
fi

[[ -d "$NDK_DIR" ]] || fail "Android NDK directory not found: $NDK_DIR"
[[ -f "$NDK_DIR/source.properties" ]] || fail "Not an Android NDK installation: $NDK_DIR"

case "$(uname -s)" in
  Linux) HOST_TAG="linux-x86_64" ;;
  Darwin)
    if [[ "$(uname -m)" == "arm64" && -d "$NDK_DIR/toolchains/llvm/prebuilt/darwin-arm64" ]]; then
      HOST_TAG="darwin-arm64"
    else
      HOST_TAG="darwin-x86_64"
    fi
    ;;
  *) fail "Unsupported build host: $(uname -s). Supported hosts: Linux and macOS." ;;
esac

TOOLCHAIN="$NDK_DIR/toolchains/llvm/prebuilt/$HOST_TAG/bin"
[[ -d "$TOOLCHAIN" ]] || fail "NDK host toolchain not found: $TOOLCHAIN"
command -v cargo >/dev/null 2>&1 || fail "Rust Cargo is not installed or not on PATH."
command -v rustup >/dev/null 2>&1 || fail "rustup is required to verify Android target installation."

build_abi() {
  local rust_target="$1"
  local android_abi="$2"
  local clang_prefix="$3"
  local linker="$TOOLCHAIN/${clang_prefix}${API_LEVEL}-clang"
  local target_key="${rust_target//-/_}"
  local target_key_upper
  target_key_upper="$(printf '%s' "$rust_target" | tr '[:lower:]-' '[:upper:]_')"

  [[ -x "$linker" ]] || fail "Android clang linker is missing or not executable: $linker"
  rustup target list --installed | grep -Fxq "$rust_target" ||
    fail "Rust target $rust_target is not installed. Run: rustup target add $rust_target"

  if [[ "${VERIFY_ONLY:-0}" == "1" ]]; then
    echo "=== Verifying committed $android_abi JNI libraries ($rust_target) ==="
  else
    echo "=== Building $android_abi ($rust_target) with $HOST_TAG, API $API_LEVEL ==="
  fi
  export "CC_$target_key=$linker"
  export "AR_$target_key=$TOOLCHAIN/llvm-ar"
  export "CARGO_TARGET_${target_key_upper}_LINKER=$linker"

  if [[ "${VERIFY_ONLY:-0}" != "1" ]]; then
    cargo build --locked --manifest-path "$RUST_DIR/Cargo.toml" --release --target "$rust_target"
  fi

  local target_out="$RUST_DIR/target/$rust_target/release"
  local -a libraries=(
    "libecho_dsp.so:$ROOT_DIR/audio-dsp/src/main/jniLibs/$android_abi/libecho_dsp.so:Java_echo_music_dsp_core_NativeDspBridge_nativeEqCreate,Java_echo_music_dsp_core_NativeDspBridge_nativeEqDestroy,Java_echo_music_dsp_core_NativeDspBridge_nativeEqConfigure,Java_echo_music_dsp_core_NativeDspBridge_nativeEqReset,Java_echo_music_dsp_core_NativeDspBridge_nativeEqProcessPcm16,Java_echo_music_dsp_core_NativeDspBridge_nativeStereoWidenerProcessPcm16,Java_echo_music_dsp_core_NativeDspBridge_nativeReverbCreate,Java_echo_music_dsp_core_NativeDspBridge_nativeReverbDestroy,Java_echo_music_dsp_core_NativeDspBridge_nativeReverbConfigure,Java_echo_music_dsp_core_NativeDspBridge_nativeReverbFlush,Java_echo_music_dsp_core_NativeDspBridge_nativeReverbProcessPcm16,Java_echo_music_dsp_core_NativeDspBridge_nativeDuckCreate,Java_echo_music_dsp_core_NativeDspBridge_nativeDuckDestroy,Java_echo_music_dsp_core_NativeDspBridge_nativeDuckConfigure,Java_echo_music_dsp_core_NativeDspBridge_nativeDuckFlush,Java_echo_music_dsp_core_NativeDspBridge_nativeDuckProcessPcm16"
    "libusbaudio_driver.so:$ROOT_DIR/usbaudio/src/main/jniLibs/$android_abi/libusbaudio_driver.so:Java_echo_music_usbaudio_UsbAudioDriver_nativeGetVersion,Java_echo_music_usbaudio_UsbAudioDriver_nativeTestRingBufferWrite,Java_echo_music_usbaudio_UsbAudioDriver_nativeTestRingBufferRead,Java_echo_music_usbaudio_UsbAudioDriver_nativeTestRingBufferFlush,Java_echo_music_usbaudio_UsbAudioDriver_nativeParseDescriptors,Java_echo_music_usbaudio_UsbAudioDriver_nativeCalculateNominalPacketSamples,Java_echo_music_usbaudio_UsbAudioDriver_nativeStartStream,Java_echo_music_usbaudio_UsbAudioDriver_nativeGetAvailableWrite,Java_echo_music_usbaudio_UsbAudioDriver_nativeStopStream,Java_echo_music_usbaudio_UsbAudioDriver_nativeWriteAudio,Java_echo_music_usbaudio_UsbAudioDriver_nativeSetVolumeMultiplier,Java_echo_music_usbaudio_UsbAudioDriver_nativeFlushStream,Java_echo_music_usbaudio_UsbAudioDriver_nativeGetFramesPlayed,Java_echo_music_usbaudio_UsbAudioDriver_nativeHasPendingData"
    "libecho_metadata.so:$ROOT_DIR/app/src/main/jniLibs/$android_abi/libecho_metadata.so:Java_com_music_echo_metadata_cleaner_NativeMetadataCleaner_nativeClean"
  )

  local readelf="$TOOLCHAIN/llvm-readelf"
  local nm="$TOOLCHAIN/llvm-nm"
  [[ -x "$readelf" ]] || fail "NDK llvm-readelf is missing: $readelf"
  [[ -x "$nm" ]] || fail "NDK llvm-nm is missing: $nm"

  case "$android_abi" in
    arm64-v8a) expected_machine="AArch64" ;;
    armeabi-v7a) expected_machine="ARM" ;;
    x86_64) expected_machine="Advanced Micro Devices X86-64" ;;
    x86) expected_machine="Intel 80386" ;;
    *) fail "No ELF machine mapping for Android ABI: $android_abi" ;;
  esac

  local manifest_dir="$ROOT_DIR/build/reports/rust-android-native"
  mkdir -p "$manifest_dir"
  local manifest="$manifest_dir/manifest.txt"
  [[ -f "$manifest" ]] || : > "$manifest"

  for entry in "${libraries[@]}"; do
    local source="${entry%%:*}"
    local remainder="${entry#*:}"
    local destination="${remainder%%:*}"
    local symbols_csv="${remainder#*:}"
    local built
    if [[ "${VERIFY_ONLY:-0}" == "1" ]]; then
      built="$destination"
      [[ -s "$built" ]] || fail "Committed JNI library is missing or empty: $built"
    else
      built="$target_out/$source"
      [[ -s "$built" ]] || fail "Expected Rust library was not produced: $built"
      mkdir -p "$(dirname "$destination")"
      install -m 0644 "$built" "$destination"
      [[ -s "$destination" ]] || fail "Copied JNI library is empty: $destination"
    fi

    local machine
    machine="$("$readelf" -h "$destination" | awk -F: '/^[[:space:]]*Machine:/ { sub(/^[[:space:]]*/, "", $2); print $2; exit }')"
    [[ "$machine" == "$expected_machine" ]] ||
      fail "Wrong ELF machine for $android_abi: $destination reports '$machine', expected '$expected_machine'"

    local exported
    exported="$("$nm" -D --defined-only "$destination")"
    local -a expected_symbols
    IFS=',' read -r -a expected_symbols <<< "$symbols_csv"
    for symbol in "${expected_symbols[@]}"; do
      grep -Fq "$symbol" <<< "$exported" ||
        fail "Missing JNI export '$symbol' in $destination"
    done

    local size
    size="$(wc -c < "$destination" | tr -d ' ')"
    local digest
    if command -v sha256sum >/dev/null 2>&1; then
      digest="$(sha256sum "$destination" | awk '{print $1}')"
    else
      digest="$(shasum -a 256 "$destination" | awk '{print $1}')"
    fi
    printf '%s\t%s\t%s\t%s\t%s\n' "$android_abi" "$source" "$size" "$machine" "$digest" >> "$manifest"
    echo "Verified ELF + JNI exports: $destination ($size bytes, $machine)"
  done
}

# Default to all supported ABIs for local/full builds. CI Lite sets ANDROID_ABIS=arm64-v8a.
IFS=',' read -r -a selected_abis <<< "${ANDROID_ABIS:-arm64-v8a,armeabi-v7a,x86_64,x86}"
manifest_dir="$ROOT_DIR/build/reports/rust-android-native"
mkdir -p "$manifest_dir"
manifest="$manifest_dir/manifest.txt"
: > "$manifest"

for android_abi in "${selected_abis[@]}"; do
  case "$android_abi" in
    arm64-v8a) build_abi "aarch64-linux-android" "arm64-v8a" "aarch64-linux-android" ;;
    armeabi-v7a) build_abi "armv7-linux-androideabi" "armeabi-v7a" "armv7a-linux-androideabi" ;;
    x86_64) build_abi "x86_64-linux-android" "x86_64" "x86_64-linux-android" ;;
    x86) build_abi "i686-linux-android" "x86" "i686-linux-android" ;;
    *) fail "Unsupported Android ABI in ANDROID_ABIS: $android_abi" ;;
  esac
done

[[ -s "$manifest" ]] || fail "Rust Android artifact manifest is missing or empty."
manifest_count="$(wc -l < "$manifest" | tr -d ' ')"
expected_count="$(( ${#selected_abis[@]} * 3 ))"
[[ "$manifest_count" == "$expected_count" ]] ||
  fail "Expected $expected_count verified JNI libraries, found $manifest_count."
echo "=== Verified $manifest_count Rust Android JNI libraries across ${#selected_abis[@]} ABI(s) ==="
cat "$manifest"
