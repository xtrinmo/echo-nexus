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

  echo "=== Building $android_abi ($rust_target) with $HOST_TAG, API $API_LEVEL ==="
  export "CC_$target_key=$linker"
  export "AR_$target_key=$TOOLCHAIN/llvm-ar"
  export "CARGO_TARGET_${target_key_upper}_LINKER=$linker"

  cargo build --locked --manifest-path "$RUST_DIR/Cargo.toml" --release --target "$rust_target"

  local target_out="$RUST_DIR/target/$rust_target/release"
  local -a libraries=(
    "libecho_dsp.so:$ROOT_DIR/audio-dsp/src/main/jniLibs/$android_abi/libecho_dsp.so"
    "libusbaudio_driver.so:$ROOT_DIR/usbaudio/src/main/jniLibs/$android_abi/libusbaudio_driver.so"
    "libecho_metadata.so:$ROOT_DIR/app/src/main/jniLibs/$android_abi/libecho_metadata.so"
  )

  for entry in "${libraries[@]}"; do
    local source="${entry%%:*}"
    local destination="${entry#*:}"
    [[ -s "$target_out/$source" ]] || fail "Expected Rust library was not produced: $target_out/$source"
    mkdir -p "$(dirname "$destination")"
    install -m 0644 "$target_out/$source" "$destination"
    echo "Verified: $destination"
  done
}

build_abi "aarch64-linux-android" "arm64-v8a" "aarch64-linux-android"
build_abi "armv7-linux-androideabi" "armeabi-v7a" "armv7a-linux-androideabi"
build_abi "x86_64-linux-android" "x86_64" "x86_64-linux-android"
build_abi "i686-linux-android" "x86" "i686-linux-android"

echo "=== All Rust Android JNI libraries built and copied successfully ==="
