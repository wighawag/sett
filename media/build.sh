#!/usr/bin/env bash
# Regenerate the mark files (mark.py), media/card.svg, media/preview.png, media/icon.png and the F-Droid icon.
# Needs resvg/usvg (e.g. `nix shell nixpkgs#resvg -c ./media/build.sh`) and ImageMagick.
set -euo pipefail
cd "$(dirname "$0")"
for tool in python3 resvg usvg magick; do command -v "$tool" >/dev/null || { echo "$tool is required" >&2; exit 1; }; done

# Every file that carries the mark is generated from mark.py.
python3 mark.py

usvg --skip-system-fonts --use-fonts-dir fonts card.src.svg card.svg
resvg -w 2560 card.svg /tmp/sett-card@2x.png
magick /tmp/sett-card@2x.png -resize 1280x640 -strip preview.png
resvg -w 1024 icon.svg /tmp/sett-icon@2x.png
magick /tmp/sett-icon@2x.png -resize 512x512 -strip icon.png
mkdir -p ../fastlane/metadata/android/en-US/images
cp icon.png ../fastlane/metadata/android/en-US/images/icon.png
