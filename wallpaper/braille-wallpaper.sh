#!/bin/bash
# Turn an image into a dithered Braille-dot wallpaper and set it as the background.
# Usage: braille-wallpaper.sh IMAGE [COLUMNS] [ROWS]
#
# Uses the screensaver's converter (screensaver/braille.py), drawn at exact
# screen pixels. The default 320x80 grid matches the screensaver; fewer cells
# give bigger cells and dots. Each grid size is saved as its own file, named
# NAME-braille-COLUMNSxROWS.png (NAME defaults to the image's name), so sizes
# can be compared. They go in this folder, under the theme's name; install.sh links
# those folders into Omarchy's backgrounds.
#
# Options, as environment variables:
#   GRAVITY      which part to keep (ImageMagick gravity: center by default,
#                north for the top, and so on). With SCALE, where to place the
#                picture instead: south sits it on the bottom edge.
#   SCALE        percent of the screen width the picture takes (default 100,
#                filling the screen). Below 100 it's shrunk onto black, with
#                the dots the same size.
#   HEIGHT       like SCALE, but percent of the screen height the picture takes.
#                GROUND and OFFSET work the same with it.
#   GROUND       with SCALE, percent of the picture's height at its bottom to
#                mirror out to both screen edges, so ground doesn't stop where
#                the picture does. Use with GRAVITY=south.
#   OFFSET       with SCALE, percent of the screen width to shift the picture
#                sideways (positive moves it right, default 0).
#   GRAY=1       drop the color first, for neutral gray dots.
#   CONTRAST     local contrast strength (CLAHE clip limit, e.g. 2.5; off by
#                default). Brings out shading in pictures whose tones are
#                bunched together, such as evenly lit marble.
#   BLACK_POINT  percent of brightness treated as pure black (default 6), so a
#                dark backdrop gets no stray dots or shading.
set -euo pipefail

image=${1:?Usage: braille-wallpaper.sh IMAGE [COLUMNS] [ROWS]}
columns=${2:-320}
rows=${3:-80}
screen_width=2560
screen_height=1440
screen=${screen_width}x$screen_height
black_point=${BLACK_POINT:-6}
gravity=${GRAVITY:-center}
scale=${SCALE:-100}
ground=${GROUND:-0}
shift=$((screen_width * ${OFFSET:-0} / 100))
gray=()
[[ ${GRAY:-0} == 1 ]] && gray=(-colorspace Gray -colorspace sRGB)
# Tone changes go on the picture before it's placed, so the black around it
# doesn't skew the contrast.
tone=("${gray[@]}")
[[ -n ${CONTRAST:-} ]] && tone+=(-clahe "25x25%+128+$CONTRAST")

dotfiles=$(dirname "$(dirname "$(realpath "$0")")")
theme=$(< "$HOME/.local/state/omarchy/current/theme.name")
name=${NAME:-$(basename "${image%.*}")}
output=$dotfiles/wallpaper/$theme/$name-braille-${columns}x$rows.png
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

if [[ -n ${HEIGHT:-} ]]; then
  size=x$((screen_height * HEIGHT / 100))
elif (( scale < 100 )); then
  size=$((screen_width * scale / 100))x$screen_height
fi

if [[ -z ${size:-} ]]; then
  magick "$image" -resize "$screen^" -gravity "$gravity" -extent "$screen" "${tone[@]}" "$work/placed.png"
else
  magick "$image" -resize "$size" "${tone[@]}" "$work/picture.png"
  read -r width height < <(magick identify -format '%w %h\n' "$work/picture.png")
  layers=(-size "$screen" xc:black)

  if (( ground > 0 )); then
    # Mirror the bottom strip sideways until it spans the screen.
    strip=$((height * ground / 100))
    magick "$work/picture.png" -gravity south -crop "x$strip+0+0" +repage -virtual-pixel mirror \
      -set option:distort:viewport "$(printf '%dx%d%+d+0' "$screen_width" "$strip" "$((-((screen_width - width) / 2 + shift)))")" \
      -distort SRT 0 +repage "$work/ground.png"
    layers+=("$work/ground.png" -gravity south -composite)
  fi

  magick "${layers[@]}" "$work/picture.png" -gravity "$gravity" -geometry "$(printf '%+d+0' "$shift")" \
    -composite "$work/placed.png"
fi

magick "$work/placed.png" "${gray[@]}" -level "${black_point}%,100%" "$work/prepared.png"

mkdir -p "$(dirname "$output")"
"$dotfiles/screensaver/braille.py" "$work/prepared.png" "$columns" "$rows" "$output" "$screen" > /dev/null

omarchy theme bg set "$output"
echo "$output"
