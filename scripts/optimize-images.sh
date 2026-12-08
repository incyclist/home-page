#!/usr/bin/env bash
# Regenerate responsive AVIF, WebP and cropped banner variants from the
# original JPEG/PNG sources in src/.
#
# Requires ImageMagick 7 (`magick`) built with AVIF (libheif) and WebP support.
# Usage: scripts/optimize-images.sh

set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
SRC="$DIR/../src"

if ! command -v magick >/dev/null 2>&1; then
  echo "error: ImageMagick 'magick' command not found in PATH" >&2
  exit 1
fi

convert_variants() {
  local input="$1"
  local outbase="$2"
  local avif_q="$3"
  local webp_q="$4"
  shift 4
  for w in "$@"; do
    magick "$input" -strip -resize "${w}x>" -quality "$avif_q" -define heic:speed=4 "${outbase}-${w}.avif"
    magick "$input" -strip -resize "${w}x>" -quality "$webp_q" -define webp:method=6 "${outbase}-${w}.webp"
  done
}

echo "Generating hero image variants..."
convert_variants "$SRC/assets/hero-san-boldo-1920.jpg" "$SRC/assets/hero-san-boldo" 38 70 640 800 1200 1920
convert_variants "$SRC/assets/hero-san-boldo-1920.jpg" "$SRC/assets/hero-san-boldo" 36 70 1440

echo "Generating cropped page-banner variants..."
for w in 800 1200 1920; do
  h=$(( w * 420 / 1920 ))
  magick "$SRC/assets/hero-san-boldo-1920.jpg" -strip -gravity center -crop 1920x420+0+0 +repage -resize "${w}x${h}!" -quality 40 -define heic:speed=4 "$SRC/assets/banner-san-boldo-${w}.avif"
  magick "$SRC/assets/hero-san-boldo-1920.jpg" -strip -gravity center -crop 1920x420+0+0 +repage -resize "${w}x${h}!" -quality 72 -define webp:method=6 "$SRC/assets/banner-san-boldo-${w}.webp"
done
magick "$SRC/assets/hero-san-boldo-1920.jpg" -strip -gravity center -crop 1920x420+0+0 +repage -resize "1200x262!" -quality 75 -interlace Plane "$SRC/assets/banner-san-boldo-1200.jpg"

echo "Generating mobile screenshot variants..."
for name in mobile-ride-tablet mobile-ride-phone mobile-workouts; do
  convert_variants "$SRC/assets/screenshots/${name}-1400.jpg" "$SRC/assets/screenshots/${name}" 52 80 700 960 1400
done

echo "Generating desktop screenshot variants..."
for name in menglonnais cptcoook workout cascais; do
  convert_variants "$SRC/content/uploads/2024/11/${name}.jpg" "$SRC/content/uploads/2024/11/${name}" 52 80 768 1024 1536
done

echo "Generating About page screenshot variants..."
convert_variants "$SRC/content/uploads/2020/04/incyclist-miami-beach.jpg" "$SRC/content/uploads/2020/04/incyclist-miami-beach" 52 80 768 1200

echo "Generating Maps API key guide step variants..."
for i in 1 2 3 4 5 6 7 8 9; do
  convert_variants "$SRC/maps-api-key/img/step-${i}.jpg" "$SRC/maps-api-key/img/step-${i}" 52 80 640 1000
done

echo "Generating badge, macOS prompt, and header logo variants..."
magick "$SRC/assets/badges/google-play-badge.png" -strip -resize "388x>" -quality 85 -define webp:method=6 "$SRC/assets/badges/google-play-badge.webp"
magick "$SRC/content/uploads/2025/01/warning-mac.jpg" -strip -resize "300x>" -quality 60 "$SRC/content/uploads/2025/01/warning-mac-300.avif"
magick "$SRC/content/uploads/2025/01/warning-mac.jpg" -strip -resize "300x>" -quality 82 "$SRC/content/uploads/2025/01/warning-mac-300.webp"
magick "$SRC/content/uploads/2020/04/cropped-f855ee7c-b381-40a6-ab04-df48c7626f75_200x200.png" -strip -define webp:lossless=false -quality 90 "$SRC/content/uploads/2020/04/incyclist-logo-200.webp"

echo "Done regenerating responsive image variants."
