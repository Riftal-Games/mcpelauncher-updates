#!/usr/bin/env bash
# Builds bmac's arm64 libmcpelauncher-updates.so and the files of a release, the same bytes from any checkout.
#
#   ANDROID_NDK_ROOT  the Android NDK 27.1.12297006 folder (ANDROID_NDK_HOME is read when this is unset)
#
# Needs CMake and Ninja. The build runs in android-arm64/ and the release files go to out/bmac/; both are removed
# first, so every run is a build from nothing. The last lines printed are the library's size and sha256.
set -euo pipefail

ndk_version=27.1.12297006

root="$(cd "$(dirname "$0")/.." && pwd -P)"
build="$root/android-arm64"
out="$root/out/bmac"
lib=libmcpelauncher-updates.so

ndk="${ANDROID_NDK_ROOT:-${ANDROID_NDK_HOME:-}}"
if [ -z "$ndk" ]; then
  echo "build-bmac: set ANDROID_NDK_ROOT to the Android NDK $ndk_version folder" >&2
  exit 2
fi
if [ ! -f "$ndk/source.properties" ]; then
  echo "build-bmac: no source.properties in the NDK folder, so its version is unknown" >&2
  exit 2
fi
ndk="$(cd "$ndk" && pwd -P)"
found="$(sed -n 's/^Pkg\.Revision *= *//p' "$ndk/source.properties" | tr -d '[:space:]')"
if [ "$found" != "$ndk_version" ]; then
  echo "build-bmac: the NDK is ${found:-of an unknown version}; this build needs $ndk_version" >&2
  exit 2
fi

# The two folders go into CMAKE_CXX_FLAGS below, which CMake splits at spaces.
case "$root$ndk" in
  *[[:space:]]*)
    echo "build-bmac: the checkout's path and the NDK's path must not contain spaces" >&2
    exit 2
    ;;
esac

# The compiler writes the source and NDK header paths into the library wherever a header uses __FILE__, and into
# debug information, which the linker's build id is computed over. Mapping both folders to fixed names and
# leaving debug information out keeps the bytes the same wherever the checkout and the NDK are.
cxx_flags="-g0 -ffile-prefix-map=$root=mcpelauncher-updates -ffile-prefix-map=$ndk=ndk"

rm -rf "$build" "$out"
cmake -S "$root" -B "$build" -G Ninja \
  -DANDROID_PLATFORM=21 -DANDROID_ABI=arm64-v8a \
  -DCMAKE_TOOLCHAIN_FILE="$ndk/build/cmake/android.toolchain.cmake" \
  -DCMAKE_BUILD_TYPE=Release -DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
  -DCMAKE_CXX_FLAGS="$cxx_flags" \
  -DCMAKE_SHARED_LINKER_FLAGS="-Wl,--strip-all" \
  -DMCPELAUNCHER_UPDATES_STANDALONE=ON
cmake --build "$build" --parallel

# The library holds this repository's code and, from the NDK, the static C++ runtime, the compiler's runtime and
# the C start-up objects. The NDK's two notice files carry the licence texts of those.
mkdir -p "$out"
cp "$build/$lib" "$out/$lib"
cp "$root/LICENSE" "$out/LICENSE"
cp "$ndk/NOTICE" "$out/NDK-NOTICE"
cp "$ndk/NOTICE.toolchain" "$out/NDK-NOTICE.toolchain"
(cd "$out" && shasum -a 256 "$lib" LICENSE NDK-NOTICE NDK-NOTICE.toolchain >SHA256SUMS)

commit="$(git -C "$root" rev-parse HEAD 2>/dev/null || echo unknown)"
if [ -n "$(git -C "$root" status --porcelain 2>/dev/null)" ]; then
  commit="$commit, with local changes"
fi
echo "build-bmac: commit $commit"
echo "build-bmac: NDK $found, $(cmake --version | head -n 1), ninja $(ninja --version)"
echo "build-bmac: release files in out/bmac/"
echo "size   $(wc -c <"$out/$lib" | tr -d '[:space:]') bytes"
echo "sha256 $(shasum -a 256 "$out/$lib" | cut -d ' ' -f 1)"
