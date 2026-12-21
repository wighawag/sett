#!/usr/bin/env bash
# Regenerate media/card.svg, media/preview.png, media/icon.png and the F-Droid icon.
# Needs resvg/usvg (e.g. `nix shell nixpkgs#resvg -c ./media/build.sh`) and ImageMagick.
set -euo pipefail
cd "$(dirname "$0")"
for tool in resvg usvg magick; do command -v "$tool" >/dev/null || { echo "$tool is required" >&2; exit 1; }; done

# The mark lives in icon.svg, card.src.svg and the Android vector drawables.
# Fail before rendering if any copy has drifted.
geom() { grep -o 'd="M[^"]*"\|pathData="M[^"]*"' "$1" | sed 's/^[a-zA-Z]*=//' | grep -E '^"M(70 70|76 184|0 150)' | sed 's/ V256 H0 Z//' | sort -u; }
res=../app/src/main/res/drawable
for f in card.src.svg "$res/ic_launcher_foreground.xml" "$res/ic_launcher_monochrome.xml"; do
  if [ "$(geom icon.svg)" != "$(geom "$f")" ]; then
    echo "error: mark geometry in $f has drifted from icon.svg" >&2
    diff <(geom icon.svg) <(geom "$f") >&2 || true
    exit 1
  fi
done
horizon=$(geom icon.svg | grep '^"M0 150' | tr -d '"' | sed 's/^M0 150 //')
grep -qF "$horizon" "$res/ic_launcher_background.xml" || { echo "error: horizon in ic_launcher_background.xml has drifted" >&2; exit 1; }

usvg --skip-system-fonts --use-fonts-dir fonts card.src.svg card.svg
resvg -w 2560 card.svg /tmp/sett-card@2x.png
magick /tmp/sett-card@2x.png -resize 1280x640 -strip preview.png
resvg -w 1024 icon.svg /tmp/sett-icon@2x.png
magick /tmp/sett-icon@2x.png -resize 512x512 -strip icon.png
mkdir -p ../fastlane/metadata/android/en-US/images
cp icon.png ../fastlane/metadata/android/en-US/images/icon.png
