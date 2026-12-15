#!/usr/bin/env python3
"""Sharki — большие пиксельные часы для карточки в терминале."""
import shutil
import sys
import time
from datetime import datetime

FG = (159, 120, 132)  # #9f7884

# Компактные 3x5-глифы в духе 7-сегментных цифр с референса.
GLYPHS = {
    "0": ["111", "101", "101", "101", "111"],
    "1": ["010", "110", "010", "010", "111"],
    "2": ["111", "001", "111", "100", "111"],
    "3": ["111", "001", "111", "001", "111"],
    "4": ["101", "101", "111", "001", "001"],
    "5": ["111", "100", "111", "001", "111"],
    "6": ["111", "100", "111", "101", "111"],
    "7": ["111", "001", "010", "010", "010"],
    "8": ["111", "101", "111", "101", "111"],
    "9": ["111", "101", "111", "001", "111"],
    ":": ["0", "1", "0", "1", "0"],
}


def render_clock(text, cols, rows):
    # 4 цифры по 3 px + двоеточие 1 px + 4 промежутка по 1 px = 17 px.
    pxw = 2 if cols >= 32 else 1
    symbols = [GLYPHS[c] for c in text]
    heights = len(symbols[0])
    block_cols = sum(len(s[0]) for s in symbols) * pxw + (len(symbols) - 1)
    x0 = max(0, (cols - block_cols) // 2)
    total_h = heights + 3
    y0 = max(1, (rows - total_h) // 2)

    out = ["\x1b[2J\x1b[H", "\x1b[?25l"]
    filled = "\x1b[48;2;%d;%d;%dm" % FG
    empty = "\x1b[49m"

    for y in range(heights):
        out.append("\x1b[%d;%dH" % (y0 + 1 + y, x0 + 1))
        for si, sym in enumerate(symbols):
            row = sym[y]
            for px in row:
                if px == "1":
                    out.append(filled + " " * pxw)
                else:
                    out.append(empty + " " * pxw)
            if si != len(symbols) - 1:
                out.append(empty + " ")
        out.append("\x1b[0m")

    date = datetime.now().strftime("%Y-%m-%d")
    dx = max(0, (cols - len(date)) // 2)
    out.append("\x1b[%d;%dH\x1b[38;2;159;120;132m%s\x1b[0m" % (y0 + heights + 2, dx + 1, date))
    sys.stdout.write("".join(out))
    sys.stdout.flush()


def main():
    try:
        while True:
            size = shutil.get_terminal_size(fallback=(48, 14))
            now = datetime.now().strftime("%H:%M")
            render_clock(now, size.columns, size.lines)
            time.sleep(1)
    except KeyboardInterrupt:
        pass
    finally:
        sys.stdout.write("\x1b[?25h\x1b[0m\n")
        sys.stdout.flush()


if __name__ == "__main__":
    main()
