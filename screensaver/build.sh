#!/bin/bash
# Build the screensaver's ASCII art from the paintings listed in paintings.tsv.
# Usage: [STYLE=ascii|braille] build.sh [columns] [rows]
# ASCII art goes to art/ and Braille art to art-braille/. The screensaver reads
# the style to show from the file "style" next to it.
# Needs ImageMagick, plus ascii-image-converter for ASCII (set AIC if it isn't
# on PATH).
set -euo pipefail

columns=${1:-320}
rows=${2:-80}
style=${STYLE:-ascii}
dir=$(dirname "$(realpath "$0")")
pictures=${MONET_PICTURES:-$HOME/pictures}
aic=${AIC:-$HOME/dev/ascii-image-converter/ascii-image-converter}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

case $style in
  ascii) art=$dir/art ;;
  braille) art=$dir/art-braille ;;
  *) echo "Unknown STYLE: $style (use ascii or braille)" >&2; exit 1 ;;
esac

mkdir -p "$art"
rm -f "$art"/*.ans

while IFS=$'\t' read -r slug region gravity contrast saturation file; do
  [[ -z $slug || $slug == \#* ]] && continue

  image=$work/$slug.png
  magick "$pictures/$file" "$image"

  if [[ $region != - ]]; then
    magick "$image" -crop "$region" +repage "$image"
  fi

  # Monet's haze maps almost every pixel to the same character. Balancing the
  # contrast locally brings out detail without blowing out skies or losing dark
  # water, which a single global boost does.
  magick "$image" -gravity "$gravity" -resize '1600x900^' -extent 1600x900 \
    -auto-gamma -clahe "25x25%+128+$contrast" -modulate "100,$saturation" -unsharp 0x1.5 "$image"

  if [[ $style == braille ]]; then
    preview=()
    [[ -n ${PREVIEW_DIR:-} ]] && mkdir -p "$PREVIEW_DIR" && preview=("$PREVIEW_DIR/$slug.png")
    "$dir/braille.py" "$image" "$columns" "$rows" "${preview[@]}" > "$art/$slug.ans"
  else
    "$aic" "$image" -C -d "$columns,$rows" | grep -v '^$' > "$art/$slug.ans"
    if [[ -n ${PREVIEW_DIR:-} ]]; then
      mkdir -p "$PREVIEW_DIR/$slug"
      "$aic" "$image" -C -d "$columns,$rows" --save-img "$PREVIEW_DIR/$slug" --only-save >/dev/null
    fi
  fi
  echo "$slug ($style): ${columns}x$rows"
done < "$dir/paintings.tsv"
