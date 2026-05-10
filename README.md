# touchHLE Android — local build

A reproducible recipe for building [touchHLE](https://github.com/touchHLE/touchHLE)
(an open-source high-level emulator for early iPhone OS apps) for AArch64
Android, plus a prebuilt debug APK published as a GitHub Release.

> **What this is not:** a fork of touchHLE, a port to 32-bit Android, or a
> patch with new features. The source compiled is upstream
> [`touchHLE/touchHLE@d3a0e7d`](https://github.com/touchHLE/touchHLE/commit/d3a0e7d99ab86cee6a63cb52a542fec0a926b3a1)
> verbatim. Bug reports about touchHLE itself should go upstream, not here.

## Hardware compatibility

- **Required:** AArch64 (ARM64) CPU, Android 5.0+ (API 21+).
- **Will not work:** ARMv7-A 32-bit devices (Snapdragon S1/S2/S3 with chips
  like MSM7225A, MSM7227A, MSM8225, …). The emulator's CPU JIT (`dynarmic`)
  emits ARM64 host code only.
- Realistic target: a budget 2018+ Android phone (Snapdragon 4xx and up,
  4 GB RAM). Older / weaker hardware may render but stutter heavily.

## Releases

Prebuilt APKs are attached to the [Releases](../../releases) of this repo.
Install via `adb install`:

```sh
adb install -r touchhle-d3a0e7d-debug.apk
```

…or copy to the device and tap the file in a file manager (you may need to
enable "Install from unknown sources").

## Loading a game (e.g. Super Monkey Ball)

touchHLE expects you to provide your own legally obtained iOS app. After
installing the APK:

1. Launch **touchHLE** once. It will create the directory
   `Android/data/org.touchhle.android/files/touchHLE_apps/` on your device's
   internal storage (path may differ per device; touchHLE shows it on first
   launch).
2. Copy your `.ipa` (or unpacked `.app` bundle) into that folder using a USB
   cable, file manager, or `adb push`. Example:

   ```sh
   adb push "Monkey Ball.ipa" /sdcard/Android/data/org.touchhle.android/files/touchHLE_apps/
   ```
3. Re-open touchHLE. The picker should now list the game. Tap to launch.

[Super Monkey Ball v1.0.2 is currently rated 5 stars on Android in the
official touchHLE compatibility database](https://appdb.touchhle.org/apps/1).
Older `1.0` builds also boot but have not been re-tested under recent
touchHLE releases.

## Building from source

The actual build was performed on a stock x86_64 Linux box with the script
[`build-android.sh`](./build-android.sh). To reproduce:

```sh
./build-android.sh
```

Required tooling (the script will not install these for you):

- Java 17 (`openjdk-17-jdk` or equivalent)
- Android command-line tools at `$ANDROID_HOME` with:
  - `platforms;android-34`
  - `build-tools;34.0.0`
  - `ndk;25.2.9519653` (the exact NDK version touchHLE was tested with)
- Rust **1.85+** (cargo-ndk needs `edition2024`)
- `rustup target add aarch64-linux-android`
- `cargo install cargo-ndk`
- Gradle **8.11.1+** on `PATH`
- `cmake`, `ninja-build`, `make`, `gcc`, `g++`
- Boost source 1.81 (the script downloads and unpacks it under
  `vendor/touchHLE/vendor/boost/`)

A clean build takes about **3 minutes** on a 4-core Linux VM. Output:

- `vendor/touchHLE/android/app/build/outputs/apk/debug/app-debug.apk`

## Repository layout

```
.
├── README.md                  this file
├── LICENSE                    MIT (covers the contents of this repo only)
├── NOTICES.md                 third-party / upstream license attribution
├── build-android.sh           reproducible build script
└── .github/workflows/build.yml  CI: smoke-checks the script on every push
```

## License

The original files in **this repository** (build script, README, etc.) are
MIT-licensed — see [LICENSE](./LICENSE).

The compiled APK redistributed via GitHub Releases is built from upstream
**touchHLE** sources and is therefore covered by the **Mozilla Public
License 2.0**. See [NOTICES.md](./NOTICES.md) for the exact upstream commit
and other third-party attribution.

## Disclaimer

This repository is not affiliated with the touchHLE project, Apple, SEGA,
Other Ocean Interactive, or any other third party. iPhone, iOS, iPod and
iPad are trademarks of Apple Inc. SEGA and Super Monkey Ball are trademarks
of SEGA. Use touchHLE only with software you have obtained legally.
