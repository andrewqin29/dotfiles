#!/usr/bin/env python3
"""Convert an image to colored Braille art with ordered (Bayer) dithering.

Usage: braille.py IMAGE COLUMNS ROWS [PREVIEW.png [WIDTHxHEIGHT]]

Each character cell holds a 2x4 grid of Braille dots, so the image is sampled
at one pixel per dot. A dot is on when its brightness beats its threshold in a
repeating 4x4 Bayer matrix, so brightness shows as dot density. The 8 on/off
answers are the character itself: U+2800 plus one bit per dot.

Every cell gets two colors from the pixels it covers: its average color,
brightened, for the dots, and the same color, dimmed, behind them. Writes ANSI
art to stdout, one line per row, and optionally a PNG of how it should look.
"""

import os
import subprocess
import sys

# Bigger thresholds turn on later, spread so each brightness level adds dots
# as evenly as possible.
BAYER = [
    [0, 8, 2, 10],
    [12, 4, 14, 6],
    [3, 11, 1, 9],
    [15, 7, 13, 5],
]

# Braille dot numbering: bit for the dot at (column, row) within a cell.
DOT_BITS = {
    (0, 0): 0x01, (0, 1): 0x02, (0, 2): 0x04, (0, 3): 0x40,
    (1, 0): 0x08, (1, 1): 0x10, (1, 2): 0x20, (1, 3): 0x80,
}

# Lit dots cover only a small part of a cell, so the shade sets most of how
# bright the art looks. Lower SHADE_GAIN for darker gaps between the dots.
DOT_GAIN = float(os.environ.get("BRAILLE_DOT_GAIN", 1.6))
SHADE_GAIN = float(os.environ.get("BRAILLE_SHADE_GAIN", 0.55))


def read_pixels(image, width, height):
    raw = subprocess.run(
        ["magick", image, "-resize", f"{width}x{height}!", "-depth", "8", "rgb:-"],
        capture_output=True, check=True,
    ).stdout
    return [raw[i:i + 3] for i in range(0, len(raw), 3)]


def scaled(color, gain):
    return tuple(min(255, round(channel * gain)) for channel in color)


def convert(image, columns, rows):
    """Return rows of cells, each (dot bits, dot color, shade color)."""
    width, height = columns * 2, rows * 4
    pixels = read_pixels(image, width, height)
    art = []

    for row in range(rows):
        line = []
        for column in range(columns):
            bits = 0
            total = [0, 0, 0]
            for (dx, dy), bit in DOT_BITS.items():
                x, y = column * 2 + dx, row * 4 + dy
                r, g, b = pixels[y * width + x]
                total[0] += r
                total[1] += g
                total[2] += b
                brightness = (0.299 * r + 0.587 * g + 0.114 * b) / 255
                if brightness > (BAYER[y % 4][x % 4] + 0.5) / 16:
                    bits |= bit
            average = tuple(channel / 8 for channel in total)
            line.append((bits, scaled(average, DOT_GAIN), scaled(average, SHADE_GAIN)))
        art.append(line)
    return art


def ansi(art):
    lines = []
    for line in art:
        cells = []
        for bits, (fr, fg, fb), (br, bg, bb) in line:
            cells.append(f"\x1b[0;38;2;{fr};{fg};{fb};48;2;{br};{bg};{bb}m{chr(0x2800 + bits)}\x1b[0m")
        lines.append("".join(cells))
    return "\n".join(lines) + "\n"


def preview(art, path, width=None, height=None):
    """Draw the art as square dots on each cell's shade.

    Cells are 8x18 pixels, as in the screensaver's terminal, unless a picture
    size is given. Cells then share it out, and when it doesn't divide evenly
    some rows or columns get a pixel more than others.
    """
    rows, columns = len(art), len(art[0])
    width, height = width or columns * 8, height or rows * 18
    cell_width, cell_height = width / columns, height / rows
    image = bytearray(width * height * 3)
    # Dots grow with the cells: a quarter of the cell width, at least a pixel.
    dot = max(1, int(cell_width / 4 + 0.5))

    def edges(index, size):
        return round(index * size), round((index + 1) * size)

    for row, line in enumerate(art):
        top, bottom = edges(row, cell_height)
        for column, (bits, dot_color, shade) in enumerate(line):
            left, right = edges(column, cell_width)
            for y in range(top, bottom):
                start = (y * width + left) * 3
                image[start:start + (right - left) * 3] = bytes(shade) * (right - left)
            for (dx, dy), bit in DOT_BITS.items():
                if not bits & bit:
                    continue
                x0 = left + round((dx * 2 + 1) * (right - left) / 4 - dot / 2)
                y0 = top + round((dy * 2 + 1) * (bottom - top) / 8 - dot / 2)
                for y in range(y0, y0 + dot):
                    start = (y * width + x0) * 3
                    image[start:start + dot * 3] = bytes(dot_color) * dot

    header = f"P6 {width} {height} 255\n".encode()
    subprocess.run(["magick", "ppm:-", path], input=header + bytes(image), check=True)


def main():
    if len(sys.argv) not in (4, 5, 6):
        sys.exit(__doc__.split("\n\n")[1])
    image, columns, rows = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
    art = convert(image, columns, rows)
    sys.stdout.write(ansi(art))
    if len(sys.argv) >= 5:
        size = sys.argv[5].split("x") if len(sys.argv) == 6 else (None, None)
        preview(art, sys.argv[4], *(int(n) if n else None for n in size))


if __name__ == "__main__":
    main()
