#!/usr/bin/env -S uv run --script
# /// script
# requires-python = ">=3.10"
# dependencies = ["pymupdf==1.26.*", "numpy==2.*"]
# ///
"""Show how the pages of two folders of PDFs differ.

Usage: compare_pdfs.py OLD_DIR NEW_DIR REPORT.html

Writes a self-contained web page with every page that looks different, and
prints a short summary in Markdown. New and removed PDFs are only named in the
summary. Compares what the pages look like, not the files, so a PDF that only has a
new creation date counts as unchanged. Ink that only moved a hair isn't highlighted;
pages where nothing else changed are named in the summary but not shown.
"""
import base64
import html
import sys
from itertools import zip_longest
from pathlib import Path

import numpy as np
import pymupdf

DPI = 220
# How far ink can move without being highlighted, in pixels: about half a millimetre.
# At 5, swapping one kind of sharp for another is barely noticed.
TOLERANCE = 4
# Ink is darker than INK; a place is empty if it is lighter than BLANK. The gap between
# them ignores the grey edges of lines that fall between two pixels.
INK, BLANK = 128, 200
# How much a pixel has to change (out of 255), to ignore invisible rounding.
THRESHOLD = 32


def pages(pdf):
    """Return each page as a greyscale array."""
    with pymupdf.open(pdf) as doc:
        images = [page.get_pixmap(dpi=DPI, colorspace=pymupdf.csGRAY) for page in doc]
    return [
        np.frombuffer(i.samples, np.uint8).reshape(i.height, i.stride)[:, : i.width]
        for i in images
    ]


def pad(page, shape):
    padded = np.full(shape, 255, np.uint8)
    if page is not None:
        padded[: page.shape[0], : page.shape[1]] = page
    return padded


def differs(old, new):
    """Mark every pixel that isn't the same."""
    return np.abs(old.astype(int) - new) > THRESHOLD


def darkest_nearby(page):
    """Give each pixel the darkest value within TOLERANCE of it."""
    height, width = page.shape
    padded = np.pad(page, TOLERANCE, constant_values=255)
    darkest = page.copy()
    reach = range(-TOLERANCE, TOLERANCE + 1)
    for dy in reach:
        for dx in reach:
            if dy * dy + dx * dx <= TOLERANCE * TOLERANCE:
                y, x = TOLERANCE + dy, TOLERANCE + dx
                np.minimum(darkest, padded[y : y + height, x : x + width], out=darkest)
    return darkest


def changes(old, new):
    """Mark the ink on either page that has no ink near it on the other."""
    added = (new < INK) & (darkest_nearby(old) > BLANK)
    removed = (old < INK) & (darkest_nearby(new) > BLANK)
    return added | removed


def overlay(old, new, changed):
    """Old ink in red, new ink in blue, unchanged ink in grey, changes highlighted."""
    # The highlight covers every square that has a change in it or next to it.
    size = 24
    rows, cols = (np.arange(n) // size for n in changed.shape)
    squares = np.zeros((rows[-1] + 3, cols[-1] + 3), bool)
    y, x = np.nonzero(changed)
    for dy in range(3):
        for dx in range(3):
            squares[rows[y] + dy, cols[x] + dx] = True
    near = squares[1:-1, 1:-1][rows][:, cols]

    image = np.stack([new, np.minimum(old, new), old], axis=-1)
    moved = near & differs(old, new)
    image[~moved] = (128 + new[~moved] // 2)[:, None]
    image[near & ~moved & (new > 200)] = (255, 240, 130)
    return image


def img(array, name):
    height, width = array.shape[:2]
    space = pymupdf.csRGB if array.ndim == 3 else pymupdf.csGRAY
    png = pymupdf.Pixmap(space, width, height, array.tobytes(), False).tobytes("png")
    data = base64.b64encode(png).decode()
    return f'<img class="{name}" alt="{name}" src="data:image/png;base64,{data}">'


def contents(names):
    """List the scores by folder, with a link to each one's section."""
    if len(names) < 2:
        return ""
    folders = {}
    for name in names:
        folder, _, file = name.rpartition("/")
        score = file.removesuffix(".pdf").removesuffix("_a4")
        folders.setdefault(folder, {}).setdefault(score, []).append(name)
    lists = []
    for folder, scores in folders.items():
        items = []
        for score, files in scores.items():
            # Long names can break after an underscore.
            label = html.escape(score).replace("_", "_<wbr>")
            links = [f'<a href="#{html.escape(files[0])}">{label}</a>']
            links += [f'<a href="#{html.escape(name)}">A4</a>' for name in files[1:]]
            items.append(f"<li>{' '.join(links)}</li>")
        lists.append(f"<h3>{html.escape(folder)}</h3><ul>{''.join(items)}</ul>")
    return f'<aside aria-label="Contents">{"".join(lists)}</aside>'


def main():
    old_dir, new_dir, report = map(Path, sys.argv[1:])
    for folder in (old_dir, new_dir):
        if not any(folder.rglob("*.pdf")):
            sys.exit(f"No PDFs in {folder}")

    old_names, new_names = (
        {p.relative_to(d).as_posix() for p in d.rglob("*.pdf")} for d in (old_dir, new_dir)
    )
    names = sorted(old_names & new_names)
    summary, sections, shown, nudged = [], [], [], []
    for name in names:
        old_pages, new_pages = pages(old_dir / name), pages(new_dir / name)
        changed, figures, slightly = [], [], False
        for number, (old, new) in enumerate(zip_longest(old_pages, new_pages), 1):
            shape = tuple(max(s) for s in zip(*(p.shape for p in (old, new) if p is not None)))
            a, b = pad(old, shape), pad(new, shape)
            marked = changes(a, b)
            if old is not None and new is not None and not marked.any():
                slightly = slightly or differs(a, b).any()
                continue
            changed.append(number)
            figures.append(
                f"<figure><figcaption>Page {number}</figcaption>"
                + img(overlay(a, b, marked), "changes") + img(a, "before") + img(b, "after")
                + "</figure>"
            )
        if not changed:
            if slightly:
                nudged.append(name)
            continue
        what = f"page{'s' * (len(changed) > 1)} {', '.join(map(str, changed))}"
        if len(old_pages) != len(new_pages):
            what += f" (was {len(old_pages)} long, now {len(new_pages)})"
        summary.append(f"- `{name}`: {what}")
        shown.append(name)
        title = html.escape(name)
        sections.append(f'<h2 id="{title}">{title}: {what}</h2>' + "".join(figures))

    if summary:
        print(f"**{len(summary)} of {len(names)} existing PDFs look different:**\n")
        print("\n".join(summary))
    else:
        print(f"All {len(names)} existing PDFs look the same as before.")
    for label, only in (
        ("Differences too small to show", nudged),
        ("New", new_names - old_names),
        ("Removed", old_names - new_names),
    ):
        if only:
            print(f"\n{label}: " + ", ".join(f"`{name}`" for name in sorted(only)))

    report.write_text(
        PAGE.replace("CONTENTS", contents(shown))
        + ("".join(sections) or "<p>No visible changes.</p>")
        + PAGE_END,
        encoding="utf-8",
    )


PAGE = """<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Score changes</title>
<style>
body { font: 1rem/1.5 system-ui, sans-serif; margin: 0 auto; max-width: 60rem; padding: 0 1rem 3rem; color: #222; background: #eee; }
nav { position: sticky; top: 0; padding: .75rem 0; background: #eee; }
nav label { margin-right: 1rem; }
h2 { font-size: 1.1rem; margin: 2rem 0 0; }
figure { margin: 1rem 0; }
img { display: none; width: 100%; border: 1px solid #ccc; }
h2 { scroll-margin-top: 4rem; overflow-wrap: anywhere; }
aside { font-size: .8rem; line-height: 1.35; overflow-wrap: anywhere; }
aside h3 { font-size: 1em; margin: 1rem 0 .25rem; }
aside ul { list-style: none; margin: 0; padding: 0; }
aside li { padding: .2rem 0; }
aside a { color: inherit; text-decoration: none; }
aside a + a { color: #666; margin-left: .25rem; }
aside a:hover { text-decoration: underline; }
aside a[aria-current] { color: #00c; font-weight: bold; }
@media (min-width: 60rem) {
  body:has(aside) { max-width: 78rem; display: grid; grid-template-columns: 18rem minmax(0, 1fr); column-gap: 2rem; }
  body:has(aside) > * { grid-column: 2; }
  body > aside { grid-column: 1; grid-row: 1 / 3; position: sticky; top: 0; align-self: start; box-sizing: border-box; max-height: 100vh; overflow-y: auto; padding-bottom: 1rem; }
}
.old { color: #c00; }
.new { color: #00c; }
body:has(#changes:checked) img.changes,
body:has(#before:checked) img.before,
body:has(#after:checked) img.after { display: block; }
</style>
</head>
<body>
CONTENTS
<nav>
<label><input type="radio" name="view" id="changes" checked> Changes
(<span class="old">removed</span>, <span class="new">added</span>)</label>
<label><input type="radio" name="view" id="before"> Before</label>
<label><input type="radio" name="view" id="after"> After</label>
</nav>
<main>
"""

PAGE_END = """</main>
<script>
// Mark the score being read in the contents, and keep it in view there.
const aside = document.querySelector("aside");
const links = aside ? [...aside.querySelectorAll("a")] : [];
const titles = links.map(link => document.getElementById(link.getAttribute("href").slice(1)));
let current;
function mark() {
  const next = links[Math.max(0, titles.findLastIndex(t => t.getBoundingClientRect().top < 100))];
  if (next === current) return;
  current?.removeAttribute("aria-current");
  current = next;
  current.setAttribute("aria-current", "true");
  const list = aside.getBoundingClientRect(), item = current.getBoundingClientRect();
  if (item.top < list.top || item.bottom > list.bottom) {
    aside.scrollTop += item.top - list.top - list.height / 2;
  }
}
if (aside) {
  addEventListener("scroll", mark, { passive: true });
  mark();
}
</script>
</body>
</html>
"""

if __name__ == "__main__":
    main()
