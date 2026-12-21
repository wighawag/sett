#!/usr/bin/env bash
# Build the signed release APK for <version> and publish it as a GitHub release.
# Signing comes from release.env.local (see README). Run from a clean main.
set -euo pipefail

version=${1:?usage: scripts/release.sh <version, e.g. 0.1.0>}
root=$(cd "$(dirname "$0")/.." && pwd)
cd "$root"

declared=$(sed -n 's/^ *versionName = "\(.*\)"$/\1/p' app/build.gradle.kts)
[ "$declared" = "$version" ] || { echo "app/build.gradle.kts has versionName $declared, not $version" >&2; exit 1; }
[ -z "$(git status --porcelain)" ] || { echo "working tree is not clean" >&2; exit 1; }
[ -f release.env.local ] || { echo "release.env.local is missing (see README)" >&2; exit 1; }

set -a
# shellcheck disable=SC1091
. ./release.env.local
set +a

git submodule update --init
./gradlew --console=plain clean :app:testDebugUnitTest :app:lintDebug :app:assembleRelease

apk=app/build/outputs/apk/release/app-release.apk
sdk=${ANDROID_HOME:-${ANDROID_SDK_ROOT:?set ANDROID_HOME}}
apksigner=$(find "$sdk"/build-tools -name apksigner -path "*/build-tools/*/apksigner" | sort -V | tail -1)
bash "$apksigner" verify --print-certs "$apk" | grep -E 'Signer.*certificate (DN|SHA-256)'

out="build/sett-$version.apk"
cp "$apk" "$out"
(cd build && sha256sum "sett-$version.apk" > "sett-$version.apk.sha256")

git tag -a "v$version" -m "Sett $version"
git push origin "v$version"
gh release create "v$version" "$out" "$out.sha256" --title "Sett $version" \
  --notes-file "fastlane/metadata/android/en-US/changelogs/$(sed -n 's/^ *versionCode = \([0-9]*\)$/\1/p' app/build.gradle.kts).txt"
