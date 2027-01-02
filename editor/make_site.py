#!/usr/bin/env python3
"""Write the editor for the website: the page, LilyPond, and a copy of the scores and library.

Usage: make_site.py OUTPUT_DIR PATH=FILE...

PATH is where the file goes, or scores/..., lib/..., fonts/... or neumes/... for the scores and the library.
Bazel runs this; see site/defs.bzl. On the website the page reads the same addresses as from serve.py, but
they are files, and only main is there.
"""

import hashlib
import json
import shutil
import sys
from pathlib import Path

from scores import scores

# Signs readers in and sends their corrections. See worker/README.md.
SERVICE = "https://treasury-editor.phaedonsinis.workers.dev"
# Where the page gets manuscripts/, which would make the website ten times as large.
PHOTOS = "https://raw.githubusercontent.com/phaedon/modal-music-treasury/main/"

OUT = Path(sys.argv[1])
FILES = dict(argument.split("=", 1) for argument in sys.argv[2:])

texts = {}
fonts = {}
for name, file in sorted(FILES.items()):
    if name.startswith(("scores/", "lib/", "neumes/")):
        texts[name] = Path(file).read_text(encoding="utf-8")
    elif name.startswith("fonts/"):
        fonts[name] = Path(file).read_bytes()
    else:
        (OUT / name).parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(file, OUT / name)

# A new address for each version, so that a browser never mixes old files with new ones.
version = hashlib.sha256(json.dumps(texts).encode())
for name, font in fonts.items():
    version.update(name.encode() + hashlib.sha256(font).digest())
version = version.hexdigest()[:16]
for name, content in {**{name: text.encode() for name, text in texts.items()}, **fonts}.items():
    target = OUT / "at" / version / name
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_bytes(content)


def write_json(name, value):
    (OUT / name).write_text(json.dumps(value, ensure_ascii=False), encoding="utf-8")


# Browsers may keep a file for ten minutes. So the page's own files get new addresses too, and
# versions.json says which page is the latest: see loadLatestPage in app.mjs.
digest = hashlib.sha256()
for name, file in sorted(FILES.items()):
    if name not in texts and name not in fonts:
        digest.update(name.encode() + hashlib.sha256(Path(file).read_bytes()).digest())
page = digest.hexdigest()[:16]


def add_page(name, *links):
    """Add the version of the page to the links in a file."""
    text = (OUT / name).read_text(encoding="utf-8")
    for link in links:
        before, quote = link[:-1], link[-1]
        if text.count(link) != 1:
            sys.exit(f"{name} should have {link} once.")
        text = text.replace(link, f"{before}?page={page}{quote}")
    (OUT / name).write_text(text, encoding="utf-8")


add_page("index.html", 'href="style.css"', 'src="app.mjs"')
add_page("app.mjs", "from './source.mjs'")

main = {"branch": "main", "changed": [], "service": SERVICE, "photos": PHOTOS, "page": page}
write_json("versions.json", [main])
# Which scores were printed in Byzantine notation, and the fingerprints of what they were printed from.
prints = {Path(name).stem: text for name, text in texts.items() if name.endswith(".byzx")}
write_json("neumes.json", {name: hashlib.sha256(text.encode()).hexdigest() for name, text in prints.items()})
write_json("scores.json", {"commit": version, "scores": scores(texts)})
