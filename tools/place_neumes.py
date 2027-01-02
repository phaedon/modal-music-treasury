"""Finds each sign of a score in Byzantine notation on a scan of its source. read_source.py uses this.

Neanes prints the reading with the lines of the source. That print has the same signs in the same
order, and says exactly where each one is. So this looks for the printed signs on the line of the
scan, in that order. They keep their size, and only the spaces between them may change.
"""
import collections
import re
import sys
import tempfile
from pathlib import Path

import numpy as np
import pymupdf

sys.dont_write_bytecode = True
import byzantine as byz  # noqa: E402
import neumes_to_lilypond  # noqa: E402

ZOOM = 3.2  # makes the signs of the print about as large as on a page of 1600 pixels
LEAST = 0.5  # how much a sign should look like the print, from 0 to 1
OTHER_SPACE = 0.016  # what a space that is a step wider or narrower than in print costs


def read_signs(path):
    """By line, such as 2.3: its signs, and how many notes each has in the LilyPond score."""
    elements, _, problems = byz.read(path)
    if problems:
        raise byz.Problem("\n".join(problems))
    signs, page = {}, "?"
    for line in Path(path).read_text(encoding="utf-8").splitlines():
        line = re.sub(r"(^|\s)#.*", "", line).strip()
        if found := re.fullmatch(r"page (\S+)", line):
            page = found[1]
        elif found := re.fullmatch(r"(\d+)\|\s*(.*)", line):
            signs[f"{page}.{found[1]}"] = found[2].split()
    counts, resting = collections.Counter(), None
    for _, notes in neumes_to_lilypond.notes(elements):
        for note in notes:
            line, sign = re.match(r"(\S+), sign (\d+)", note["where"]).groups()
            rest = note["step"] is None
            # Rests in a row count as one, because a long rest can be written as several.
            counts[line, int(sign)] += not (rest and resting == line)
            resting = line if rest else None
    return elements, {line: [(sign, counts[line, n]) for n, sign in enumerate(tokens, 1)]
                      for line, tokens in signs.items()}


def print_lines(elements):
    """The lines that Neanes prints: for each an image, and the left and right of its signs in it."""
    with tempfile.TemporaryDirectory() as folder:
        byz.write(elements, f"{folder}/lines.byzx", source_lines=True)
        byz.pdf(f"{folder}/lines.byzx", f"{folder}/lines.pdf")
        lines = []
        with pymupdf.open(f"{folder}/lines.pdf") as document:
            for page in document:
                pixels = page.get_pixmap(matrix=pymupdf.Matrix(ZOOM, ZOOM), colorspace=pymupdf.csGRAY)
                ink = np.frombuffer(pixels.samples, np.uint8).reshape(pixels.height, pixels.stride) < 140
                base = vareia = None
                blocks = page.get_text("rawdict")["blocks"]
                for char in (c for b in blocks for row in b.get("lines", []) for s in row["spans"] for c in s["chars"]):
                    code, (left, y) = ord(char["c"]), char["origin"]
                    # The groups of SBMuFL: signs of quantity, and the cross, pauses and martyries.
                    quantity = 0xE000 <= code < 0xE0A0
                    if (quantity or code == 0xE0A0) and (base is None or abs(y - base) > 25):
                        base = y
                        lines.append((ink, round(y * ZOOM), []))
                    if code == 0xE0A0:
                        vareia = left
                    elif quantity or any(a <= code < b for a, b in ((0xE0C0, 0xE0D0), (0xE0E0, 0xE0F0), (0xE130, 0xE150))):
                        if base is not None and abs(y - base) < 12:
                            start = left if vareia is None else vareia
                            lines[-1][2].append((start * ZOOM, char["bbox"][2] * ZOOM))
                            vareia = None
    return lines


def soften(ink):
    """Half the size and a little blurred, so that signs needn't fit to the pixel."""
    height, width = (n // 2 for n in ink.shape)
    small = ink[: height * 2, : width * 2].reshape(height, 2, width, 2).mean((1, 3))
    for axis in (0, 1):
        small = np.apply_along_axis(np.convolve, axis, small, np.ones(3) / 3, "same")
    return small


def likeness(sign, line):
    """How much the line looks like the sign at each step, from 0 to 1. The sign may sit higher or lower."""
    height, width = sign.shape
    best = np.full(line.shape[1], -1.0)
    for top in range(0, len(line) - height + 1, 2):
        parts = np.lib.stride_tricks.sliding_window_view(line[top : top + height], sign.shape)[0]
        sizes = np.sqrt((parts**2).sum((1, 2))) + 1.5  # so that specks look like nothing
        found = np.einsum("xij,ij->x", parts, sign) / sizes / (np.linalg.norm(sign) + 1e-6)
        best[: len(found)] = np.maximum(best[: len(found)], found)
    return best


def fit(signs, gaps, costs, line):
    """Where each sign is on the line: the places that look most like the signs, in order, with
    spaces as close to those of the print as they can be. `costs` says what a step more or less
    costs in each space. Also how much each looks like its sign."""
    likely = [likeness(sign, line) for sign in signs]
    steps = np.arange(line.shape[1])
    total, before = likely[0] - OTHER_SPACE / 2 * np.abs(steps - 15), []
    for sign, gap, cost, here in zip(signs, gaps, costs, likely[1:]):
        best, origin = np.full(len(steps), -np.inf), np.zeros(len(steps), int)
        for space in range(-12, 160):
            move = sign.shape[1] + space
            if 2 <= move < len(steps):
                value = np.full(len(steps), -np.inf)
                value[move:] = total[:-move] - min(0.6, cost * abs(space - gap))
                better = value > best
                best[better], origin[better] = value[better], steps[better] - move
        before.append(origin)
        total = best + here
    places = [int(total.argmax())]
    for origin in reversed(before):
        places.append(int(origin[places[-1]]))
    places.reverse()
    return [(x, here[x]) for x, here in zip(places, likely)]


def place(path, staves, pages):
    """Where the signs are: by line, [left, right, number of notes] of each, left and right as parts
    of the page. `pages` has the ink of each page, and `staves` the places of the lines. A sign that
    isn't printed on its line has None for left and right. Also returns what should be looked at."""
    elements, signs = read_signs(path)
    if missing := sorted(set(signs) ^ set(staves)):
        raise byz.Problem(f"Only the reading or only the .staves.json has these lines: {', '.join(missing)}")
    printed = print_lines(elements)
    if len(printed) != len(signs):
        raise byz.Problem(f"Neanes prints {len(printed)} lines, and the reading has {len(signs)}")
    places, doubts = {}, []
    for (line, tokens), (ink, base, found) in zip(signs.items(), printed):
        # Neanes puts the martyria that begins a section at the end of the line before.
        extra = len(tokens) - len(found)
        if extra and not (extra == 1 and tokens[0][0].startswith("[")):
            raise byz.Problem(f"{line}: Neanes prints {len(found)} signs, and the reading has {len(tokens)}")
        scan = pages[line.split(".")[0]]
        height, width = scan.shape
        left, top, right, bottom = staves[line]
        top, tall = top * height, (bottom - top) * height
        west, east = max(0, int(left * width) - 30), min(width, int(right * width) + 40)
        above = max(0, round(top + 0.04 * tall) - 32)
        printed_line = soften(ink[base - 72 : base + 20])
        edges = [(int(a / 2), max(int(a / 2) + 4, int(np.ceil(b / 2)))) for a, b in found]
        # A source can leave much more space around a martyria.
        martyries = [sign.startswith("[") for sign, _ in tokens[extra:]]
        costs = [OTHER_SPACE / 8 if a or b else OTHER_SPACE for a, b in zip(martyries, martyries[1:])]
        fits = fit([printed_line[:, a:b] for a, b in edges],
                   [(after[0] - before[1]) / 2 for before, after in zip(found, found[1:])], costs,
                   soften(scan[above : above + 156, west:east]))  # without the words
        places[line] = [[None, None, count] for _, count in tokens[:extra]]
        for n, ((a, b), (x, alike), (sign, count)) in enumerate(zip(edges, fits, tokens[extra:]), 1 + extra):
            places[line].append([round((west + 2 * x + part) / width, 4) for part in (0, 2 * (b - a))] + [count])
            if count and alike < LEAST:
                doubts.append(f"{line}, sign {n} ({sign})")
    return places, doubts
