#!/usr/bin/env -S uv run --script
# /// script
# requires-python = ">=3.10"
# dependencies = ["pymupdf==1.26.*", "numpy==2.*", "pillow==11.*"]
# ///
"""Prepare a source for the score editor: small images of its pages, and where its staves are.

Usage: read_source.py SOURCE.pdf SCORE.ly

Writes editor/sources/SCORE/, which isn't committed: 1.webp and so on, and staves.json, with
[left, top, right, bottom] of the lines of each staff as fractions of the page. Left and right are where
its notes begin and end. Check check.webp, which shows what was found, and correct
staves.json by hand where it is wrong. Staves are counted from the top, with the empty ones.
"""
import json
import sys
from pathlib import Path

import numpy as np
import pymupdf
from PIL import Image, ImageDraw

WIDTH = 1600
ROOT = Path(__file__).resolve().parent.parent


def runs(values):
    """The [start, end) of every run of true values."""
    edges = np.flatnonzero(np.diff(np.r_[False, values, False].astype(int)))
    return list(zip(edges[::2].tolist(), edges[1::2].tolist()))


def find_lines(ink):
    """The height of every long, nearly level line, in the middle of the page."""
    height, width = ink.shape
    # Scans are seldom straight. Shift the columns for each small slope, and keep the one where the
    # rows are most unequal: there the lines are level.
    columns = np.arange(0, width, 2)
    rows, across = np.nonzero(ink[:, columns])
    best = None
    for slope in np.arange(-0.03, 0.0301, 0.0005):
        level = np.round(rows - slope * (columns[across] - width / 2)).astype(int)
        strength = np.bincount(level.clip(0, height - 1), minlength=height) / len(columns)
        if best is None or (strength**2).sum() > (best**2).sum():
            best = strength
    thick = best + np.roll(best, 1) + np.roll(best, -1)  # lines are thicker than a pixel, or bend
    return [top + int(np.argmax(best[top:bottom])) for top, bottom in runs(thick > 0.5)]


def find_staves(ink):
    """Groups of five lines at equal distances."""
    lines, staves = find_lines(ink), []
    while len(lines) >= 5:
        five = lines[:5]
        gaps = np.diff(five)
        if gaps.max() <= 1.5 * gaps.min() + 2 and gaps.max() < ink.shape[0] / 25:
            staves.append((five[0], five[4]))
            lines = lines[5:]
        else:
            lines = lines[1:]
    return staves


def note_span(dark, top, bottom):
    """Where the writing on a staff begins and ends. The printed lines are only thin."""
    space = (bottom - top) / 4
    height = dark[int(top - 2 * space) : int(bottom + 2 * space)].sum(0)
    columns = np.flatnonzero(np.convolve(height > 5 + space * 0.8, np.ones(5), "same") >= 2)
    return (int(columns[0]), int(columns[-1])) if len(columns) else None


source, score = Path(sys.argv[1]), Path(sys.argv[2])
folder = ROOT / "editor" / "sources" / score.stem
folder.mkdir(parents=True, exist_ok=True)
staves, checks = {}, []
with pymupdf.open(source) as doc:
    for number, page in enumerate(doc, 1):
        zoom = WIDTH / page.rect.width
        pixels = page.get_pixmap(matrix=pymupdf.Matrix(zoom, zoom))
        image = Image.frombytes("RGB", (pixels.width, pixels.height), pixels.samples)
        image.save(folder / f"{number}.webp", quality=45)
        gray = np.asarray(image.convert("L")).astype(float)
        # Paper can be dark in places, so compare each pixel with the paper around it.
        small = image.convert("L").resize((40, 40 * image.height // image.width), Image.Resampling.BOX)
        paper = np.asarray(small.resize(image.size, Image.Resampling.BILINEAR)).astype(float)
        found = find_staves(gray < paper - 18)
        draw = ImageDraw.Draw(image)
        spans = [note_span(gray < paper * 0.55, *lines) for lines in found]
        # An empty staff is as wide as the others.
        written = [span for span in spans if span] or [(0, WIDTH - 1)]
        margins = tuple(int(x) for x in np.median(written, axis=0))
        for staff, ((top, bottom), span) in enumerate(zip(found, spans), 1):
            left, right = span or margins
            box = [left / image.width, top / image.height, right / image.width, bottom / image.height]
            staves[f"{number}.{staff}"] = [round(x, 4) for x in box]
            draw.rectangle((left, top, right, bottom), outline="red" if span else "gray", width=3)
            draw.text((left + 6, top - 16), f"{number}.{staff}", fill="red", font_size=20)
        checks.append(image)
check = Image.new("RGB", (WIDTH, sum(i.height for i in checks)))
at = 0
for image in checks:
    check.paste(image, (0, at))
    at += image.height
check.save(folder / "check.webp", quality=50)
pages = {str(n): [i.width, i.height] for n, i in enumerate(checks, 1)}
text = json.dumps({"pages": pages, "staves": staves}).replace('], "', '],\n"')
(folder / "staves.json").write_text(text + "\n")
print(f"{len(staves)} staves on {len(checks)} pages: see {folder.relative_to(ROOT)}/check.webp")
