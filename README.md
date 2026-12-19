# mcpelauncher-updates

ARM64 compatibility support currently covers Minecraft 1.21.130 through the
1.26.45 release line. It supplies the maintained PlayFab replacement used by
DRM-protected Minecraft releases.

Use the packaged release archive for normal launcher installations. It includes
the matching PlayFab dependency. To build it yourself, run `make release_zips`
with an Android NDK installed.

## Non-Android launcher hosts

`MCPELAUNCHER_UPDATES_VALIDATE=OFF` disables the optional Google Play
validation/download worker. `MCPELAUNCHER_UPDATES_STANDALONE=ON` also disables
the Android PairIP JNI bridge, for hosts that invoke `mod_preinit` directly.
These options preserve the local compatibility hooks while avoiding Android-only
validation paths. They are intended for port maintainers, not ordinary Android
launcher installs.

## Disclaimer

- Do not use it for piracy!
- Source Code contains less code than the releases
- Untested

## About this repository

This is [bmac](https://github.com/Riftal-Games/bmac)'s maintained copy of
[minecraft-linux/mcpelauncher-updates](https://github.com/minecraft-linux/mcpelauncher-updates). bmac builds its
compatibility mod from the `bmac` branch. The code is the work of the original authors and contributors; bmac
maintains this repository on its own and sends nothing back upstream.

Licence: MIT; see [LICENSE](LICENSE).

- `main` is upstream's `main`.
- `pr-4` is the head of upstream's pull request 4 (`145560d`).
- `bmac` is `pr-4` plus bmac's commits. The PlayFab preload covers releases up to 1.26.71.1. The Google Play
  validation code and the vendored Google-Play-API and protobuf are removed, so the
  `MCPELAUNCHER_UPDATES_VALIDATE` option described above does not exist on this branch.

### Building bmac's release

Releases named `bmac-<n>` hold the arm64 `libmcpelauncher-updates.so` that bmac fetches, a `SHA256SUMS` file and the
licence texts of what is linked into the library. Each release's notes name the commit it was built from. To rebuild
one, check that commit out and run, with the Android NDK 27.1.12297006, CMake and Ninja installed:

```sh
ANDROID_NDK_ROOT=/path/to/ndk/27.1.12297006 scripts/build-bmac.sh
```

The script refuses any other NDK version. It builds with `MCPELAUNCHER_UPDATES_STANDALONE=ON`, without debug
information, stripped, and with the checkout's and the NDK's paths mapped to fixed names, so the library's bytes do
not depend on where either folder is. It writes the release files to `out/bmac/` and prints the library's size and
sha256, which should equal the release's. Checked with the NDK's macOS build and CMake 4.3.1; the NDK's Linux
build has not been compared.
