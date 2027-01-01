#!/usr/bin/env -S uv run --script
# /// script
# requires-python = ">=3.10"
# dependencies = ["pymupdf==1.26.*", "numpy==2.*", "pillow==11.*"]
# ///
"""Prepare a source for the score editor: small images of its pages, and where its staves are.

Usage: read_source.py SOURCE.pdf SCORE.ly [--neumes]
       read_source.py manuscripts/BOOK/PAGE.jpg... SCORE.ly [--neumes]

Writes the pages as images to editor/sources/SCORE/, which isn't committed, because we may not be
allowed to share them. Where the staves are goes next to the score, in SCORE.staves.json, which is
committed: [left, top, right, bottom] of the lines of each staff, as fractions of the page. Left and
right are its first and last note or rest. Staves are counted from the top, with the empty ones.

Look at check-1.webp and so on, which show the staves, and correct SCORE.staves.json by hand where it
is wrong. This script can't tell a clef, a signature or a repeat sign from a note, so the left of a
staff that has one is usually wrong. Fill in its source and link too, the same as in the header of
the score.

Once the score has its \\sourceStaff marks, run this again. If SCORE.staves.json is already there,
this only makes the images, and makes sure that SOURCE.pdf is the same PDF. Then they also show, in
blue, where the editor will look for each note. To find the staves again, delete that file first.

For a source that is read from right to left, add "direction": "rtl" to SCORE.staves.json. Left and
right stay as they are on the page, so the first note of a staff is at its right.

The photos in manuscripts/ are in this repository, so the editor shows those. Their pages have the
numbers of the book, and only the images with the staves, such as check-23.webp, are made.

With --neumes, for Byzantine notation, a staff is a line of neumes with its words. Ornaments and big
letters can look like one: delete those, and other pieces on the page, and number the rest again.
Then run it once more. With the reading in neumes/SCORE.txt and Neanes, it finds each sign and adds
"signs": for each line, the left and right of its signs, and how many notes each has in the score.
Look at signs-1.webp and so on, which draw a line under each sign, and correct "signs" by hand where
it is wrong. What is there stays. To find the signs of a line again, delete that line from "signs".
"""
import hashlib
import json
import re
import sys
import unicodedata
from pathlib import Path

import numpy as np
import pymupdf
from PIL import Image, ImageDraw

sys.dont_write_bytecode = True
import place_neumes  # noqa: E402

WIDTH = 1600
ROOT = Path(__file__).resolve().parent.parent


SLICES = 40  # the page is cut into this many upright slices, in which even a bent line is level


def thin(ink, most):
    """The ink of lines: what is at most `most` pixels high. That leaves out beams and note heads."""
    runs = np.zeros(ink.shape, int)
    for row in range(len(ink)):
        runs[row] = np.where(ink[row], (runs[row - 1] if row else 0) + 1, 0)
    for row in range(len(ink) - 2, -1, -1):
        runs[row] = np.where(ink[row] & ink[row + 1], runs[row + 1], runs[row])
    return ink & (runs <= most)


def at(profile, offset):
    """Each row's value `offset` pixels lower, or 0 outside the page."""
    offset = round(offset)
    moved = np.zeros_like(profile)
    if offset >= 0:
        moved[: len(profile) - offset] = profile[offset:]
    else:
        moved[-offset:] = profile[:offset]
    return moved


def five_lines(profile, space):
    """How much every row of every slice looks like the top line of a staff with this space."""
    lines = np.sort([at(profile, i * space) for i in range(5)], axis=0)
    gaps = np.mean([at(profile, (i + 0.5) * space) for i in range(4)], axis=0)
    outside = np.maximum(at(profile, -space), at(profile, 5 * space))  # or it is a line too high or low
    return lines[1:].mean(0) * 0.5 + lines[1] * 0.5 - gaps - 0.5 * outside  # one line may be faint


def find_staves(ink):
    """The top, bottom, left and right of the lines of each staff."""
    height, width = ink.shape
    step = width // SLICES
    lines = thin(ink, 6)
    lines = lines | np.roll(lines, 1, 0) | np.roll(lines, -1, 0)
    profile = lines[:, : step * SLICES].reshape(height, SLICES, step).mean(2)
    # The staves of a page are about the same size: the one that fits best in the most slices.
    fits = {space: np.sort(five_lines(profile, space), axis=0)[-15:].sum() for space in np.arange(6, 26, 0.5)}
    like = five_lines(profile, space := max(fits, key=fits.get))
    near = np.max([at(like, offset) for offset in range(-2, 3)], axis=0)

    # Follow a staff from slice to slice, from wherever it is clearest.
    good, staves = 0.35, []
    free = near.copy()
    while True:
        start = np.unravel_index(free.argmax(), free.shape)
        if free[start] < good:
            break
        path = {start[1]: int(start[0])}
        for way in (1, -1):
            row, missed, column = start[0], 0, start[1] + way
            while 0 <= column < SLICES and missed < 4:
                reach = 2 + missed
                rows = slice(max(0, row - reach), row + reach + 1)
                best = int(like[rows, column].argmax()) + rows.start
                if like[best, column] > good / 2:
                    row, missed = best, 0
                    path[column] = best
                else:
                    missed += 1
                column += way
        for column in range(SLICES):  # no other staff is as close as this
            row = path.get(column, int(np.median(list(path.values()))))
            free[max(0, int(row - 7 * space)) : int(row + 7 * space), column] = 0
        if len(path) >= SLICES / 8:
            top = float(np.median(list(path.values())))
            clear = np.mean([near[row, column] for column, row in path.items()])
            staves.append((clear, top, top + 4 * space, min(path) * step, (max(path) + 1) * step))
    # Words or the lines of an usul can look a little like a staff.
    usual = np.median([clear for clear, *_ in staves]) if staves else 0
    return sorted(tuple(staff) for clear, *staff in staves if clear > usual / 2)


def note_span(dark, top, bottom, left, right):
    """Where the writing on a staff begins and ends. The printed lines are only thin."""
    space = (bottom - top) / 4
    rows = slice(max(0, int(top - 2 * space)), int(bottom + 2 * space))
    height = dark[rows, left:right].sum(0)
    columns = np.flatnonzero(np.convolve(height > 5 + space * 0.8, np.ones(5), "same") >= 2)
    return (left + int(columns[0]), left + int(columns[-1])) if len(columns) else None


def blank(text):
    """The same text with spaces for comments, strings, and commands that are followed by a pitch."""
    pitch = r"[a-g][a-z]*[',]*"
    skip = rf"""%\{{.*?%\}}|%[^\n]*|"(?:[^"\\]|\\.)*"|\\(?:key|relative)\s+{pitch}|\\transpose\s+{pitch}\s+{pitch}"""
    return re.sub(skip, lambda found: re.sub(r"[^\n]", " ", found[0]), text, flags=re.S)


NOTE = re.compile(r"(?<![\w\\.#'-])(?:[a-g](?:fbm|fb|fc|fk|bm|b|c|k)?|[rR])(?![a-zA-Z])")


def notes_of_staves(text):
    """The names of the notes and rests on each staff of the source, as the editor finds them."""
    code = blank(text)
    staff, notes = None, {}
    for found in re.finditer(rf"^\w+\s*=|\\sourceStaff(?![a-zA-Z])|{NOTE.pattern}", code, re.M):
        if found[0].startswith("\\"):
            name = re.match(r'\s*"([^"]*)"', text[found.end() :])
            staff = name and name[1].split(":")[0]  # 2.3:7 goes on with sign 7 of 2.3
        elif found[0].endswith("="):
            staff = None  # a new variable has no staff until its first mark
        elif staff:
            notes.setdefault(staff, []).append(found[0])
    return notes


def find_neumes(ink):
    """The top, bottom, left and right of each line of neumes, found by its long flat signs."""
    length = np.zeros(len(ink))
    for row, line in enumerate(ink):
        edges = np.flatnonzero(np.diff(np.concatenate(([0], line.astype(int), [0]))))
        runs = edges[1::2] - edges[::2]
        length[row] = runs[(runs >= WIDTH * 0.034) & (runs < WIDTH * 0.14)].sum()
    length = np.convolve(length, np.ones(25) / 25, "same")
    lines = []
    for row in np.argsort(-length):
        if length[row] < WIDTH * 0.0075:
            break
        if all(abs(row - other) > WIDTH * 0.056 for other in lines):
            lines.append(int(row))
    found = []
    for row in sorted(lines):
        # Without the big initial, which stands lower.
        height = ink[max(0, row - 50) : row + 4].sum(0)
        columns = np.flatnonzero(np.convolve(height >= 4, np.ones(9), "same") >= 5)
        if len(columns):
            found.append((row - 68, row + 84, int(columns[0]), int(columns[-1])))
    return found


def write(known):
    """One staff on each line, so that a correction is easy to see."""

    def value(field):
        if not isinstance(field, dict):
            return json.dumps(field, ensure_ascii=False)
        return "{\n" + ",\n".join(f'    "{k}": {json.dumps(v)}' for k, v in field.items()) + "\n  }"

    return "{\n" + ",\n".join(f'  "{k}": {value(v)}' for k, v in known.items()) + "\n}\n"


def pdf_pages(source):
    """The number and the image of each page."""
    with pymupdf.open(source) as doc:
        for number, page in enumerate(doc, 1):
            zoom = WIDTH / page.rect.width
            pixels = page.get_pixmap(matrix=pymupdf.Matrix(zoom, zoom))
            yield number, Image.frombytes("RGB", (pixels.width, pixels.height), pixels.samples)


def photo_pages(photos):
    """The same for photos, as small as the pages of a PDF."""
    for photo in photos:
        with Image.open(photo) as image:
            size = (WIDTH, round(WIDTH * image.height / image.width))
            yield int(photo.stem), image.convert("RGB").resize(size, Image.Resampling.LANCZOS)


neumes = "--neumes" in sys.argv[1:]
files = [Path(name) for name in sys.argv[1:] if name != "--neumes"]
if len(files) < 2:
    sys.exit(__doc__)
*sources, score = files
if not score.is_file() or score.suffix != ".ly":
    sys.exit(f"There is no score {score}.")
places = score.with_suffix(".staves.json")
known = json.loads(places.read_text(encoding="utf-8")) if places.exists() else None
photos = {}
if sources[0].suffix == ".pdf":
    if len(sources) > 1:
        sys.exit("Give one PDF, or photos.")
    digest = hashlib.sha256(sources[0].read_bytes()).hexdigest()
    if known and known.get("sha256") != digest:
        sys.exit(f"This isn't the source that {places.name} is about. That one is “{known.get('file', known['source'])}”.")
else:
    for photo in sources:
        path = photo.resolve()
        if not path.is_relative_to(ROOT / "manuscripts") or not path.stem.isdecimal():
            sys.exit(f"{photo} isn't a numbered page in manuscripts/.")
        photos[path.stem] = path.relative_to(ROOT).as_posix()
    if len(photos) < len(sources):
        sys.exit("Two photos have the same page number.")
    if known and known.get("photos") != photos:
        sys.exit(f"These aren't the photos that {places.name} is about.")
folder = ROOT / "editor" / "sources" / score.stem
folder.mkdir(parents=True, exist_ok=True)
staves, checks, plain, inks = {}, {}, {}, {}
notes = notes_of_staves(score.read_text(encoding="utf-8"))
for number, image in photo_pages(sources) if photos else pdf_pages(sources[0]):
    if not photos:
        image.save(folder / f"{number}.webp", quality=45)
    gray = np.asarray(image.convert("L")).astype(float)
    # Paper can be dark in places, so compare each pixel with the paper around it.
    small = image.convert("L").resize((40, 40 * image.height // image.width), Image.Resampling.BOX)
    paper = np.asarray(small.resize(image.size, Image.Resampling.BILINEAR)).astype(float)
    draw = ImageDraw.Draw(image)
    dark = gray < paper * 0.68
    inks[str(number)] = dark
    plain[number] = image.copy()
    if known:
        found, spans = [], []
    elif neumes:
        found = find_neumes(dark)
        spans = [(left, right) for _, _, left, right in found]
    else:
        found = find_staves(gray < paper - 18)
        spans = [note_span(dark, *lines) for lines in found]
    # An empty staff is as wide as the others.
    written = [span for span in spans if span] or [(0, WIDTH - 1)]
    margins = tuple(int(x) for x in np.median(written, axis=0))
    for staff, ((top, bottom, *_), span) in enumerate(zip(found, spans), 1):
        left, right = span or margins
        box = [left / image.width, top / image.height, right / image.width, bottom / image.height]
        staves[f"{number}.{staff}"] = [round(x, 4) for x in box]
    for name, (left, top, right, bottom) in (known["staves"] if known else staves).items():
        if name.startswith(f"{number}."):
            left, right = left * image.width, right * image.width
            top, bottom = top * image.height, bottom * image.height
            draw.rectangle((left, top, right, bottom), outline="red", width=3)
            draw.text((4, top), name, fill="red", font_size=20)
            # The editor takes the notes of a staff to be equally far apart, unless it has their signs.
            names = [] if known and name in known.get("signs", {}) else notes.get(name, [])
            if known and known.get("direction") == "rtl":
                names = names[::-1]
            for i, note in enumerate(names):
                x = left + (right - left) * (i / (len(names) - 1) if len(names) > 1 else 0.5)
                draw.line((x, top - 20, x, bottom + 20), fill="blue", width=2)
                draw.text((x, bottom + 20), note, fill="blue", font_size=16, anchor="mt")
    checks[number] = image
for number, image in checks.items():
    image.save(folder / f"check-{number}.webp", quality=60)
reading = ROOT / "neumes" / f"{score.stem}.txt"
if known and neumes and reading.exists():
    try:
        places_of_signs, doubts = place_neumes.place(reading, known["staves"], inks)
    except (place_neumes.byz.Problem, place_neumes.neumes_to_lilypond.Problem) as problem:
        sys.exit(str(problem))
    # What someone corrected by hand stays.
    known["signs"] = {line: known.get("signs", {}).get(line, found) for line, found in places_of_signs.items()}
    places.write_text(write(known), encoding="utf-8")
    for number, image in plain.items():
        draw = ImageDraw.Draw(image)
        for line, signs in known["signs"].items():
            if not line.startswith(f"{number}."):
                continue
            low = known["staves"][line][3] * image.height
            for n, (left, right, count) in enumerate(signs, 1):
                if left is not None:
                    color = ("gray" if not count else "red" if n % 2 else "blue")
                    draw.rectangle((left * image.width, low, right * image.width, low + 5), fill=color)
                    draw.text((left * image.width, low + 5), str(n), fill=color, font_size=16)
        image.save(folder / f"signs-{number}.webp", quality=60)
    print(f"{sum(map(len, known['signs'].values()))} signs: see {folder.relative_to(ROOT)}/signs-*.webp")
    if doubts:
        print("Look at these first, which look least like the print: " + "; ".join(doubts))
if not known:
    pages = {str(n): [i.width, i.height] for n, i in checks.items()}
    if photos:
        known = {"source": "", "photos": photos}
    else:
        name = unicodedata.normalize("NFC", sources[0].name)
        known = {"source": "", "link": "", "file": name, "sha256": digest}
    known |= {"pages": pages, "staves": staves}
    places.write_text(write(known), encoding="utf-8")
print(f"{len(known['staves'])} staves on {len(checks)} pages: see {folder.relative_to(ROOT)}/check-*.webp")
