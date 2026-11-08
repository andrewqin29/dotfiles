#!/bin/bash
# Rebuild the ASCII version of Vantablack's "dot hands" wallpaper.
# Usage: dot-hands-ascii.sh [columns] [rows]
#
# ascii-image-converter picks the characters, but its own PNG output would need
# rescaling, which blurs it. So the characters are drawn here at exact screen
# pixels instead. Very dark areas map to blank spaces, so black stays black.
set -euo pipefail

screen_width=2560
screen_height=1440
columns=${1:-320}
rows=${2:-80}

source_image=$HOME/.local/state/omarchy/current/theme/backgrounds/0-dot-hands.webp
output=$HOME/.config/omarchy/backgrounds/vantablack/dot-hands-ascii.png
aic=${AIC:-$HOME/dev/ascii-image-converter/ascii-image-converter}
# JetBrains Mono merges characters like == into ligatures, so use a font without them.
font=/usr/share/fonts/liberation/LiberationMono-Regular.ttf
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

cell_width=$((screen_width / columns))
cell_height=$((screen_height / rows))
point_size=$(awk -v w="$cell_width" 'BEGIN { printf "%.3f", w / 0.6 }')

# The source is itself a dot grid, which clashes with the character grid and
# leaves bands and holes. Blurring merges the dots into smooth tones first, and
# the level change restores the brightness that shrinking the image loses.
magick "$source_image" -gravity center -resize "${screen_width}x${screen_height}^" \
  -extent "${screen_width}x${screen_height}" -blur 0x9 -level 2%,26% "$work/soft.png"

draw=()
row=0
while IFS= read -r line; do
  if [[ -n ${line// /} ]]; then
    printf '%s' "${line//%/%%}" > "$work/$row.txt"
    draw+=(-annotate "+0+$((row * cell_height))" "@$work/$row.txt")
  fi
  row=$((row + 1))
done < <("$aic" "$work/soft.png" -d "$columns,$rows" | grep -v '^$')

mkdir -p "$(dirname "$output")"
magick -size "${screen_width}x${screen_height}" xc:black -font "$font" -pointsize "$point_size" \
  -fill white -gravity northwest -kerning 0 "${draw[@]}" "$output"

echo "$output"
