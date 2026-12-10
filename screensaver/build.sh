#!/bin/bash
# Build the screensaver's Braille art (art/) from the paintings in paintings.tsv.
# Usage: build.sh [columns] [rows]
# Set PREVIEW_DIR to also save a PNG of each. Needs ImageMagick.
set -euo pipefail

columns=${1:-320}
rows=${2:-80}
dir=$(dirname "$(realpath "$0")")
pictures=${MONET_PICTURES:-$HOME/pictures}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

mkdir -p "$dir/art" ${PREVIEW_DIR:+"$PREVIEW_DIR"}
rm -f "$dir"/art/*.ans

while IFS=$'\t' read -r slug region gravity contrast saturation file; do
  [[ -z $slug || $slug == \#* ]] && continue

  crop=()
  [[ $region != - ]] && crop=(-crop "$region" +repage)

  # Monet's haze has little contrast. Raising it locally brings out detail
  # without blowing out skies or losing dark water, as a global boost would.
  magick "$pictures/$file" "${crop[@]}" -gravity "$gravity" -resize '1600x900^' -extent 1600x900 \
    -auto-gamma -clahe "25x25%+128+$contrast" -modulate "100,$saturation" -unsharp 0x1.5 "$work/$slug.png"

  "$dir/braille.py" "$work/$slug.png" "$columns" "$rows" \
    ${PREVIEW_DIR:+"$PREVIEW_DIR/$slug.png"} > "$dir/art/$slug.ans"
  echo "$slug: ${columns}x$rows"
done < "$dir/paintings.tsv"
