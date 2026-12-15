#!/usr/bin/env python3
"""Sharki — светлая карточка музыкального плеера (playlist / now playing)."""
import shutil
import sys
import time

BG = (243, 243, 243)
FG = (86, 78, 81)
MUTED = (160, 144, 146)
ROSE = (159, 120, 132)
PINK = (217, 106, 140)
PALE = (252, 231, 226)

TRACKS = [
    ("Playboi Carti", "Right Now", "Die Lit", "3:27"),
    ("Playboi Carti", "Fell In Luv", "Die Lit", "3:26"),
    ("Playboi Carti", "Foreign", "Die Lit", "2:22"),
    ("Playboi Carti", "Pull Up", "Die Lit", "3:36"),
    ("Playboi Carti", "Mileage", "Die Lit", "2:38"),
    ("Playboi Carti", "FlatBed Freestyle", "Die Lit", "3:14"),
    ("Playboi Carti", "No Time", "Die Lit", "2:47"),
    ("Playboi Carti", "Middle Of The Summer", "Die Lit", "2:17"),
    ("Playboi Carti", "Choppa Won't Miss", "Die Lit", "3:38"),
]


def rgb(fg=None, bg=None):
    code = ""
    if fg:
        code += "\x1b[38;2;%d;%d;%dm" % fg
    if bg:
        code += "\x1b[48;2;%d;%d;%dm" % bg
    return code


def fit(text, width):
    if width <= 0:
        return ""
    if len(text) > width:
        return text[: max(1, width - 1)] + "…"
    return text.ljust(width)


def draw(pos):
    cols, rows = shutil.get_terminal_size(fallback=(80, 20))
    out = ["\x1b[2J\x1b[H\x1b[?25l"]
    header = "Playlist (41 items, length: 2 hours, 7 minutes, 40 seconds) Volume: 89%"
    out.append(rgb(FG) + fit(header, cols) + "\x1b[0m\r\n")
    out.append("\r\n")
    col_artist, col_title, col_album, col_time = 16, 25, 14, 5
    line = (
        fit("Artist", col_artist)
        + " "
        + fit("Track Title", col_title)
        + " "
        + fit("Album", col_album)
        + " "
        + fit("Time", col_time)
    )
    out.append(rgb(ROSE) + fit(line, cols) + "\x1b[0m\r\n")
    out.append(rgb(ROSE) + ("─" * cols) + "\x1b[0m\r\n")

    visible_rows = max(3, rows - 6)
    start = max(0, 5 - visible_rows // 2)
    for i, (artist, title, album, length) in enumerate(TRACKS[start : start + visible_rows], start=start):
        row = (
            fit(artist, col_artist)
            + " "
            + fit(title, col_title)
            + " "
            + fit(album, col_album)
            + " "
            + fit(length, col_time)
        )
        if i == 5:
            out.append(rgb(FG, PALE) + fit(row, cols) + "\x1b[0m\r\n")
        else:
            out.append(rgb(MUTED if i < 5 else FG) + fit(row, cols) + "\x1b[0m\r\n")

    # прогресс-бар: 2:34 / 3:14
    total = 194
    cur = 154 + int(pos) % 12
    bar_w = max(10, cols - 2)
    done = int(bar_w * cur / total)
    bar = "─" * done + ">" + "─" * max(0, bar_w - done - 1)
    out.append(rgb(PINK) + fit(bar, cols) + "\x1b[0m\r\n")
    now = 'Playing: Playboi Carti "Die Lit" (2018) - FlatBed Freestyle [2:%02d/3:14]' % cur
    out.append(rgb(FG) + fit(now, cols) + "\x1b[0m\r\n")
    sys.stdout.write("".join(out))
    sys.stdout.flush()


def main():
    started = time.time()
    try:
        while True:
            draw(time.time() - started)
            time.sleep(1)
    except KeyboardInterrupt:
        pass
    finally:
        sys.stdout.write("\x1b[?25h\x1b[0m\n")
        sys.stdout.flush()


if __name__ == "__main__":
    main()
