#!/usr/bin/env bash
# Reproducible build of touchHLE for AArch64 Android.
# Tested on Ubuntu 22.04 / x86_64 with Java 17, Rust 1.95, NDK 25.2.9519653,
# Gradle 8.11.1.
#
# This script is idempotent: re-running with the same toolchain reproduces
# the same APK from the same upstream commit.
set -euo pipefail

TOUCHHLE_COMMIT="d3a0e7d99ab86cee6a63cb52a542fec0a926b3a1"
BOOST_VERSION="1.81.0"
BOOST_TAR_NAME="boost_${BOOST_VERSION//./_}.tar.bz2"
BOOST_URL="https://archives.boost.io/release/${BOOST_VERSION}/source/${BOOST_TAR_NAME}"

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VENDOR_DIR="${ROOT}/vendor/touchHLE"

# ---- Pre-flight ------------------------------------------------------------

require() {
    command -v "$1" >/dev/null 2>&1 || { echo "missing: $1" >&2; exit 1; }
}

require git
require curl
require tar
require cmake
require make
require gcc
require g++
require cargo
require rustup
require gradle
require java

[ -n "${ANDROID_HOME:-}" ]     || { echo "ANDROID_HOME is not set" >&2; exit 1; }
[ -n "${ANDROID_NDK_HOME:-}" ] || { echo "ANDROID_NDK_HOME is not set" >&2; exit 1; }
[ -d "${ANDROID_NDK_HOME}" ]   || { echo "ANDROID_NDK_HOME points to non-existent dir" >&2; exit 1; }

export ANDROID_SDK_ROOT="${ANDROID_HOME}"
export ANDROID_SDK_HOME="${ANDROID_HOME}"
export ANDROID_NDK="${ANDROID_NDK_HOME}"
export ANDROID_NDK_ROOT="${ANDROID_NDK_HOME}"

# ---- 1. Vendor touchHLE at the pinned commit -------------------------------

if [ ! -d "${VENDOR_DIR}/.git" ]; then
    echo "[1/5] cloning touchHLE…"
    mkdir -p "$(dirname "${VENDOR_DIR}")"
    git clone https://github.com/touchHLE/touchHLE.git "${VENDOR_DIR}"
fi

(
    cd "${VENDOR_DIR}"
    git fetch --depth 50 origin "${TOUCHHLE_COMMIT}" || true
    git checkout --quiet "${TOUCHHLE_COMMIT}"
    git submodule update --init --depth 1
)

# ---- 2. Boost source -------------------------------------------------------

BOOST_DEST="${VENDOR_DIR}/vendor/boost"
if [ ! -f "${BOOST_DEST}/Jamroot" ]; then
    echo "[2/5] fetching Boost ${BOOST_VERSION}…"
    mkdir -p "${BOOST_DEST}"
    curl -L --max-time 600 -o "/tmp/${BOOST_TAR_NAME}" "${BOOST_URL}"
    tar xjf "/tmp/${BOOST_TAR_NAME}" --strip-components=1 -C "${BOOST_DEST}"
    rm "/tmp/${BOOST_TAR_NAME}"
fi

# ---- 3. Rust toolchain -----------------------------------------------------

echo "[3/5] ensuring Rust target & cargo-ndk…"
rustup target add aarch64-linux-android >/dev/null
if ! cargo ndk --version >/dev/null 2>&1; then
    cargo install cargo-ndk --locked
fi

# ---- 4. Configure local.properties for the Android Gradle project -----------

cat > "${VENDOR_DIR}/android/local.properties" <<EOF
sdk.dir=${ANDROID_HOME}
ndk.dir=${ANDROID_NDK_HOME}
EOF

# ---- 5. Build the APK ------------------------------------------------------

echo "[4/5] running gradle assembleDebug…"
(
    cd "${VENDOR_DIR}/android"
    gradle assembleDebug --console=plain --no-daemon
)

OUT="${VENDOR_DIR}/android/app/build/outputs/apk/debug/app-debug.apk"

echo "[5/5] done."
echo
echo "  APK: ${OUT}"
ls -la "${OUT}"
