# Third-party notices

The APK in the GitHub Release of this repository is a compiled binary of
**touchHLE** (https://github.com/touchHLE/touchHLE), an open-source high-level
emulator for early iPhone OS apps. touchHLE is licensed under the Mozilla
Public License 2.0 (MPL-2.0).

- Upstream source: https://github.com/touchHLE/touchHLE
- Build commit: `d3a0e7d99ab86cee6a63cb52a542fec0a926b3a1`
- Upstream license: https://github.com/touchHLE/touchHLE/blob/trunk/LICENSE

To obtain the corresponding source for the binary in this repo's Release,
clone the upstream repository at the commit above:

```sh
git clone https://github.com/touchHLE/touchHLE
cd touchHLE
git checkout d3a0e7d99ab86cee6a63cb52a542fec0a926b3a1
git submodule update --init
```

touchHLE statically links several other open-source libraries, each licensed
under permissive or weak-copyleft terms. The most notable ones (transitively
included in the APK):

| Library            | License        | Upstream                                                |
|--------------------|----------------|---------------------------------------------------------|
| dynarmic           | 0BSD           | https://github.com/merryhime/dynarmic                   |
| SDL2               | Zlib           | https://github.com/libsdl-org/SDL                       |
| OpenAL Soft        | LGPL-2.0+      | https://github.com/kcat/openal-soft                     |
| stb_image          | MIT or Public  | https://github.com/nothings/stb                         |
| PVRTDecompress     | MIT            | (vendored in touchHLE)                                  |

## Trademarks and disclaimer

iPhone, iPod, iPad and iOS are trademarks of Apple Inc., registered in the
U.S. and other countries. SEGA, Super Monkey Ball and related marks are
trademarks of SEGA. This repository is not affiliated with, endorsed by, or
sponsored by any of these companies, the touchHLE project, or Other Ocean
Interactive.

The APK does **not** contain any third-party game data. To play any game in
touchHLE you must lawfully provide your own `.ipa` file, copied to the
emulator's `touchHLE_apps/` folder on the device.
