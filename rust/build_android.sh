#!/usr/bin/env bash
set -euo pipefail

# Build the Rust workspace for every Android ABI supported by the app and
# copy the resulting JNI libraries into their owning Android modules.
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
RUST_DIR="$ROOT_DIR/rust"
API="${ANDROID_API_LEVEL:-26}"

if [[ -n "${ANDROID_NDK_HOME:-}" ]]; then
  NDK_DIR="$ANDROID_NDK_HOME"
elif [[ -n "${ANDROID_NDK_ROOT:-}" ]]; then
  NDK_DIR="$ANDROID_NDK_ROOT"
elif [[ -n "${ANDROID_HOME:-}" && -d "$ANDROID_HOME/ndk" ]]; then
  if [[ -d "$ANDROID_HOME/ndk/28.2.13676358" ]]; then
    NDK_DIR="$ANDROID_HOME/ndk/28.2.13676358"
  else
    NDK_DIR="$(find "$ANDROID_HOME/ndk" -mindepth 1 -maxdepth 1 -type d | sort | tail -n 1)"
  fi
else
  echo "Android NDK not found. Set ANDROID_NDK_HOME or ANDROID_NDK_ROOT." >&2
  exit 1
fi

case "$(uname -s):$(uname -m)" in
  Darwin:arm64) HOST_TAG="darwin-arm64" ;;
  Darwin:x86_64) HOST_TAG="darwin-x86_64" ;;
  Linux:x86_64) HOST_TAG="linux-x86_64" ;;
  Linux:aarch64|Linux:arm64) HOST_TAG="linux-aarch64" ;;
  *)
    echo "Unsupported NDK host: $(uname -s) $(uname -m)" >&2
    exit 1
    ;;
esac

TOOLCHAIN="$NDK_DIR/toolchains/llvm/prebuilt/$HOST_TAG/bin"
if [[ ! -d "$TOOLCHAIN" ]]; then
  echo "NDK toolchain not found: $TOOLCHAIN" >&2
  exit 1
fi

if ! command -v cargo >/dev/null 2>&1; then
  echo "Cargo is required to build the Rust Android libraries." >&2
  exit 1
fi

build_abi() {
  local rust_target="$1"
  local abi="$2"
  local clang_prefix="$3"
  local cc_var="CC_${rust_target//-/_}"
  local ar_var="AR_${rust_target//-/_}"
  local target_upper
  target_upper="$(printf '%s' "$rust_target" | tr '[:lower:]-' '[:upper:]_')"
  local linker_var="CARGO_TARGET_${target_upper}_LINKER"
  local clang="$TOOLCHAIN/${clang_prefix}${API}-clang"

  if [[ ! -x "$clang" ]]; then
    echo "Android clang wrapper not found or not executable: $clang" >&2
    exit 1
  fi

  export "$cc_var=$clang"
  export "$ar_var=$TOOLCHAIN/llvm-ar"
  export "$linker_var=$clang"

  echo "=== Building Rust workspace for $abi ($rust_target) ==="
  cargo build --manifest-path "$RUST_DIR/Cargo.toml" --workspace --release --target "$rust_target"

  local target_out="$RUST_DIR/target/$rust_target/release"
  local dsp_out="$ROOT_DIR/audio-dsp/src/main/jniLibs/$abi"
  local usb_out="$ROOT_DIR/usbaudio/src/main/jniLibs/$abi"
  local metadata_out="$ROOT_DIR/app/src/main/jniLibs/$abi"
  mkdir -p "$dsp_out" "$usb_out" "$metadata_out"

  install -m 0644 "$target_out/libecho_dsp.so" "$dsp_out/libecho_dsp.so"
  install -m 0644 "$target_out/libusbaudio_driver.so" "$usb_out/libusbaudio_driver.so"
  install -m 0644 "$target_out/libecho_metadata.so" "$metadata_out/libecho_metadata.so"
}

if command -v rustup >/dev/null 2>&1; then
  rustup target add \
    aarch64-linux-android \
    armv7-linux-androideabi \
    x86_64-linux-android \
    i686-linux-android
fi

build_abi "aarch64-linux-android" "arm64-v8a" "aarch64-linux-android"
build_abi "armv7-linux-androideabi" "armeabi-v7a" "armv7a-linux-androideabi"
build_abi "x86_64-linux-android" "x86_64" "x86_64-linux-android"
build_abi "i686-linux-android" "x86" "i686-linux-android"

echo "=== Rust Android ABI builds completed successfully ==="
