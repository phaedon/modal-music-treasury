#!/usr/bin/env python3
"""Write the website: every PDF, index.html linking to them, a page for each collection, and usul.html.

Usage: make_index.py OUTPUT_DIR MAKAM_NAMES MAKAM_TEXT USUL_NOTATION USUL_IMAGES_DIR SCORE.ly... SCORE.pdf... SCORE.preview.svg... FONT...

Bazel runs this; see defs.bzl.

Titles, composers and usuls come from each score's \\header block, with names
such as \\UssakTextLC looked up in the shared library.
"""
import html
import re
import shutil
import sys
import unicodedata
from collections import Counter
from pathlib import Path
from urllib.parse import quote

import usuls

OUT, MAKAM_NAMES, MAKAM_TEXT, USUL_NOTATION, USUL_IMAGES, *FILES = map(Path, sys.argv[1:])

TEXTS = dict(
    re.findall(
        r'^(\w+)\s*=\s*"([^"]*)"',
        MAKAM_NAMES.read_text(encoding="utf-8") + MAKAM_TEXT.read_text(encoding="utf-8"),
        re.M,
    )
)


def header_field(source, field, skip=()):
    """Return a header field, \\markup or a single name or string, as plain text."""
    match = re.search(rf'^\s*{field}\s*=\s*(?:\\markup\s*\{{(.*)\}}|(\\\w+|"[^"]*"))', source, re.M)
    if not match:
        return ""
    words = []
    for quoted, name, word in re.findall(r'"([^"]*)"|\\(\w+)|([^\s"\\]+)', match[1] or match[2]):
        if name in skip:
            continue
        if name and name not in TEXTS:
            sys.exit(f"{field}: \\{name} is not defined in names.toml or makam-text.ily")
        words.append(TEXTS[name] if name else quoted or word)
    return " ".join(w for w in words if w)


def plain(text):
    """Return text as it's written in a file name: "Tâhir Bûselik" is "tahir-buselik".

    Returns "" if there are letters with no obvious equivalent, such as Greek ones.
    """
    text = unicodedata.normalize("NFKD", text.replace("ı", "i"))
    text = "".join(c for c in text if not unicodedata.combining(c)).lower()
    if any(c.isalpha() and not c.isascii() for c in text):
        return ""
    return re.sub(r"[^a-z0-9]+", "-", re.sub("['’]", "", text)).strip("-")


# Forms that titles print with an ending: "Uşşak Peşrevi" is a "pesrev".
PLAIN_FORMS = {
    "ayin-i-serifi": "ayin-i-serif",
    "ciftetellisi": "ciftetelli",
    "pesrevi": "pesrev",
    "saz-semaisi": "saz-semai",
}


def name_error(path, score):
    """Return what's wrong if a file name doesn't match its score's header.

    Anything the header leaves out isn't checked. defs.bzl checks the format.
    """
    form = plain(score["form"])
    printed = {
        # Without the form at the end, the title isn't "makam form".
        "makam": plain(score["makam"]) if score["makam"] != score["title"] else "",
        "form": PLAIN_FORMS.get(form, form),
        "composer": plain(score["composer"]),
    }
    parts = path.stem.split("_")
    wrong = []
    for i, (field, expected) in enumerate(printed.items()):
        if expected and parts[i] != expected:
            wrong.append(f'the {field} is "{parts[i]}", but the score says "{score[field]}"')
            parts[i] = expected
    if not wrong:
        return ""
    return "\n  - ".join(
        [f"{path}", *wrong, f"rename it to {'_'.join(parts)}.ly, or correct the score's \\header"]
    )


def turkish_order(text):
    """Sort key for Turkish: ç after c, ı before i, and so on."""
    text = text.replace("I", "ı").replace("İ", "i").lower()
    text = text.translate(str.maketrans("âîû", "aiu"))
    return [ALPHABET.find(letter) for letter in text]


ALPHABET = " abcçdefgğhıijklmnoöpqrsştuüvwxyz"
FILTERS = {"makam": "Makam", "form": "Form", "usul": "Usul", "composer": "Composer"}

# Scores with one of these as their "collection" are also listed on a page of their own.
# For each: the page's name, its title in Greek, introduction and further reading.
COLLECTIONS = {
    "Kereakoglow Collection": (
        "kereakoglow",
        # He spelled his name this way on his own march: League's dissertation, pp. 119 and 341.
        "Συλλογὴ Κυριάκογλου",
        "Music written out in the early 1900s by Konstantinos Nikolaou Kereakoglow (1888–1974), "
        "a musician from the village of Kapi on Lesvos. Many of the Ottoman pieces are his own "
        "versions of well-known works. Panayotis League describes the collection in "
        '<a href="#reading"><cite>Echoes of the Great Catastrophe</cite></a>.',
        [
            "League, Panayotis. <cite>Echoes of the Great Catastrophe: Re-Sounding Anatolian "
            "Greekness in Diaspora</cite>. Ann Arbor: University of Michigan Press, 2021. "
            '<a href="https://doi.org/10.3998/mpub.11502911">https://doi.org/10.3998/mpub.11502911</a>.',
            "League, Panayotis Fragkiskos. “Echoes of the Great Catastrophe: Re-Sounding Anatolian "
            "Greekness in Diaspora.” PhD diss., Harvard University, 2017. "
            '<a href="https://nrs.harvard.edu/urn-3:HUL.InstRepos:40046453">'
            "https://nrs.harvard.edu/urn-3:HUL.InstRepos:40046453</a>.",
        ],
    ),
}


def read_score(score):
    source = score.read_text(encoding="utf-8")
    title = header_field(source, "titleLC") or score.stem
    form = header_field(source, "formLC")
    # Older scores have all of it in composername.
    composer = header_field(source, "composername", skip=("MuzikText", "BesteCompText"))
    credit = f'{composer} {header_field(source, "composerdate")}'.strip()
    collection = header_field(source, "collection")
    if collection and collection not in COLLECTIONS:
        sys.exit(f'{score}: "{collection}" is not in COLLECTIONS in make_index.py')
    return {
        "letter": f"{score.parent.name}/{score.stem}.pdf",
        "neumes": f"neumes/{score.stem}.pdf",
        "a4": f"{score.parent.name}/{score.stem}_a4.pdf",
        "title": title,
        "makam": title.removesuffix(form).strip() if form else "",
        # A title says "Uşşak Peşrevi"; on its own the form is a "Peşrev".
        "form": "Peşrev" if form == "Peşrevi" else form,
        "usul": header_field(source, "usulname", skip=("UsuluText",)),
        "composer": re.sub(r"\s*\([^()]*\d[^()]*\)$", "", credit),
        "credit": credit,
        "collection": collection,
        "subtitle": re.sub(r"^\((.*)\)$", r"\1", header_field(source, "subtitleText")),
    }


def first_line(svg):
    """Return the image for use inside the page, so it takes the text colour."""
    svg = svg[svg.index("<svg") :]
    svg = re.sub(r"<style.*?</style>", "", svg, flags=re.S)
    return re.sub(r' width="[^"]*" height="[^"]*"', ' aria-hidden="true"', svg, count=1)


USULS = usuls.read(USUL_NOTATION)
USUL_IDS = {html.escape(TEXTS[u["name"] + "Text"]): usuls.usul_id(u["name"]) for u in USULS}


def entry(score):
    data = " ".join(f'data-{key}="{html.escape(score[key])}"' for key in FILTERS)
    credit, usul, subtitle = (html.escape(score[key]) for key in ("credit", "usul", "subtitle"))
    if usul in USUL_IDS:
        usul = f'<a href="usul.html#{USUL_IDS[usul]}">{usul}</a>'
    details = " · ".join(d for d in (credit, usul, subtitle) if d)
    a4, letter = quote(score["a4"]), quote(score["letter"])
    edit = f"editor/?score={quote(score['letter'].removesuffix('.pdf'))}.ly"
    if (OUT / score["neumes"]).exists():
        # Both on A4, because four sizes would be too many buttons.
        neumes = quote(score["neumes"])
        pdfs = (
            f'<a href="{neumes}" title="Byzantine notation">📜 Neumes</a>'
            f'<a href="{a4}" title="Staff notation">🎼 Staff</a>'
        )
    else:
        # Windows shows the flag as "US", which still reads well.
        pdfs = f'<a href="{a4}">🌍 A4</a><a href="{letter}">🇺🇸 Letter</a>'
    return (
        f'<li {data}><a class="score" href="{a4}">{html.escape(score["title"])}'
        f'<span class="line">{first_line(IMAGES[score["letter"]])}</span></a>'
        f'<div class="about"><span>{details}</span>'
        f'<span class="sizes">{pdfs}'
        f'<a href="{edit}" title="Correct this score in your browser">✏️ Edit</a>'
        '<button type="button" class="share" title="Copy a link to this piece" hidden>🔗 Link</button></span>'
        "</div></li>"
    )


def menu(key, label, scores):
    counts = Counter(score[key] for score in scores if score[key])
    options = "".join(
        f'<option value="{html.escape(value)}">{html.escape(value)} ({counts[value]})</option>'
        for value in sorted(counts, key=turkish_order)
    )
    return (
        f'<label>{label} <select name="{key}"><option value="">All</option>'
        f"{options}</select></label>"
    )


SCORES, IMAGES, NAME_ERRORS = [], {}, []
for file in FILES:
    path = f"{file.parent.name}/{file.name}"
    if file.suffix == ".ly":
        SCORES.append(read_score(file))
        NAME_ERRORS.append(name_error(file, SCORES[-1]))
    elif file.suffix == ".svg":
        IMAGES[path.replace(".preview.svg", ".pdf")] = file.read_text(encoding="utf-8")
    elif file.suffix in (".otf", ".ttf"):
        (OUT / "fonts").mkdir(exist_ok=True)
        shutil.copyfile(file, OUT / "fonts" / file.name)
    else:
        (OUT / path).parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(file, OUT / path)

if any(NAME_ERRORS):
    sys.exit(
        "\nThese file names don't match their scores:\n\n"
        + "\n\n".join(filter(None, NAME_ERRORS))
        + '\n\nSee "Naming a score" in README.md.\n'
    )


def page_count(pdf):
    pages = len(re.findall(rb"/Type\s*/Page\b", (OUT / pdf).read_bytes()))
    return pages or sys.exit(f"{pdf}: can't count the pages")


# Catches a line or two spilling onto an extra page in only one of the sizes.
for score in SCORES:
    a4, letter = page_count(score["a4"]), page_count(score["letter"])
    if a4 != letter:
        sys.exit(f"{score['title']}: {a4} pages on A4 but {letter} on US Letter")

SCORES.sort(key=lambda s: (turkish_order(s["title"]), s["letter"]))

PAGE = """<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>%(title)s</title>
<meta name="description" content="%(description)s">
<link rel="stylesheet" href="common.css">
<style>
form { display: flex; flex-wrap: wrap; gap: 12px; margin: 32px 0 0; font: 14px/1.4 var(--font-ui); }
label { flex: 1 1 150px; min-width: 0; color: var(--text-secondary); }
select { display: block; width: 100%%; margin-top: 4px; }
form button { align-self: end; }
#none { margin-top: 32px; }

.ottoman { width: fit-content; margin: 0; font: clamp(30px, 6vw, 42px)/1.5 "Dragomuse Rika", serif; color: var(--text-primary); }
.greek { margin: 0 0 20px; font: clamp(26px, 5vw, 34px)/1.3 "GFS Solomos", var(--font-score); color: var(--text-primary); }
.latin { margin: 0 0 20px; font-size: 16px; font-style: italic; }

#pieces { list-style: none; margin: 32px 0 0; padding: 0; }
#pieces > li { padding: 24px 0; border-top: 1px solid var(--gridline); }
.score { color: inherit; font: 23px/1.3 var(--font-score); text-decoration: none; }
.score:hover { color: var(--accent); }
.line { display: block; overflow-x: auto; margin: 10px 0 8px; color: var(--text-primary); }
.line svg { display: block; width: 100%%; min-width: 544px; }
.line text { font-family: var(--font-score); white-space: pre; }
.line text[font-family="Dragomuse Rika"] { font-family: "Dragomuse Rika", serif; }
.line text[font-family="GFS DidotClassic"] { font-family: "GFS DidotClassic", var(--font-score); }
.about { display: flex; flex-wrap: wrap; align-items: center; justify-content: space-between; gap: 8px 16px; font: 15px/1.5 var(--font-ui); color: var(--text-secondary); }
.about span:first-child a { color: inherit; }
.sizes { display: flex; flex-wrap: wrap; gap: 8px; }
.sizes a, .share { height: auto; padding: 4px 12px; border: 1px solid var(--gridline); border-radius: 8px; background: var(--surface-raised); color: var(--text-primary); font: 14px/1.5 var(--font-ui); text-decoration: none; white-space: nowrap; }
#reading { padding-top: 32px; border-top: 1px solid var(--gridline); font-size: 16px; }
#reading h2 { margin: 0 0 12px; font: 600 19px/1.3 var(--font-ui); }
#reading p { margin-bottom: 12px; padding-left: 1.5em; text-indent: -1.5em; overflow-wrap: anywhere; }
.sizes a:hover { border-color: var(--accent); }
</style>
</head>
<body>
%(nav)s
%(intro)s
<form hidden>
%(menus)s
<button type="reset">Show all</button>
</form>
<p id="none" role="status" hidden>No pieces match.</p>
<ul id="pieces">
%(items)s
</ul>
%(end)s
<p id="copied" class="spoken" role="status"></p>
<script>
// The choices are kept in the address, so a filtered list can be linked to.
const form = document.querySelector("form");
const menus = [...form.querySelectorAll("select")];
const items = [...document.querySelectorAll("#pieces > li")];

function show() {
  let any = false;
  for (const item of items) {
    item.hidden = menus.some((m) => m.value && m.value !== item.dataset[m.name]);
    any ||= !item.hidden;
  }
  document.querySelector("#none").hidden = any;
  form.querySelector("button").hidden = menus.every((m) => !m.value);
}

function load() {
  const chosen = new URLSearchParams(location.search);
  for (const m of menus) {
    m.value = chosen.get(m.name) ?? "";
    if (m.selectedIndex < 0) m.value = "";
  }
  show();
}

function save() {
  const chosen = new URLSearchParams();
  for (const m of menus) if (m.value) chosen.set(m.name, m.value);
  history.replaceState(null, "", chosen.size ? "?" + chosen : location.pathname);
  show();
}

// A link to all versions of a piece: the full list, filtered by everything known about it.
async function share(button) {
  const { dataset } = button.closest("li"), chosen = new URLSearchParams();
  for (const m of menus) if (dataset[m.name]) chosen.set(m.name, dataset[m.name]);
  const link = new URL("./?" + chosen, location.href).href;
  try {
    await navigator.clipboard.writeText(link);
  } catch {
    prompt("Copy this link:", link);
    return;
  }
  const label = button.textContent;
  if (label === "✓ Copied") return;
  button.textContent = "✓ Copied";
  document.querySelector("#copied").textContent = "Link copied";
  setTimeout(() => {
    button.textContent = label;
    document.querySelector("#copied").textContent = "";
  }, 2000);
}

for (const button of document.querySelectorAll(".share")) {
  button.hidden = false;
  button.addEventListener("click", () => share(button));
}
form.addEventListener("change", save);
form.addEventListener("reset", () => setTimeout(save));
addEventListener("pageshow", load);
form.hidden = false;
load();
</script>
</body>
</html>
"""

HOME_INTRO = """<h1>Modal Music Treasury</h1>
<p class="ottoman" lang="ota" dir="rtl">خزينهٔ مقامات موسيقى</p>
<p class="latin" lang="ota-Latn">Hazine-i Makâmât-ı Mûsikî</p>
<p>Makam and related music from Turkey, Greece, the Balkans and their neighbours, engraved with
<a href="https://lilypond.org">LilyPond</a> with significant extensions for Ottoman music support by
<a href="https://github.com/phaedon/modal-music-treasury#adam-good">Adam Good</a>.
<a href="https://github.com/phaedon/modal-music-treasury">Source on GitHub</a>.</p>"""


def site_nav(current):
    """Return the site's menu. current is the name of the page it's for."""

    def link(name, text):
        here = ' aria-current="page"' if name == current else ""
        return f'<a href="{name}.html"{here}>{text}</a>'

    used = {score["collection"] for score in SCORES}
    collections = "".join(
        f"<li>{link(name, collection.removesuffix(' Collection'))}</li>"
        for collection, (name, *_) in COLLECTIONS.items()
        if collection in used
    )
    if collections:
        collections = f'<li><span id="collections">Collections</span><ul aria-labelledby="collections">{collections}</ul></li>'
    return (
        f'<nav class="site" aria-label="Site"><ul><li>{link("index", "Scores")}</li>'
        f'<li>{link("usul", "Usûl")}</li>{collections}</ul></nav>'
    )


def write_list(name, title, description, intro, scores, end=""):
    """Write a page that lists scores, with menus to filter them."""
    page = PAGE % {
        "title": title,
        "description": description,
        "nav": site_nav(name),
        "intro": intro,
        "menus": "\n".join(menu(key, label, scores) for key, label in FILTERS.items()),
        "items": "\n".join(map(entry, scores)),
        "end": end,
    }
    (OUT / f"{name}.html").write_text(page, encoding="utf-8")


for collection, (name, greek, about, reading) in COLLECTIONS.items():
    scores = [score for score in SCORES if score["collection"] == collection]
    if not scores:
        continue
    write_list(
        name,
        f"{collection} – Modal Music Treasury",
        f"Scores from the {collection}, in A4 and US Letter.",
        f'<h1>{collection}</h1>\n<p class="greek" lang="el">{greek}</p>\n<p>{about}</p>',
        scores,
        '<section id="reading">\n<h2>Further reading</h2>\n'
        + "\n".join(f"<p>{work}</p>" for work in reading)
        + "\n</section>",
    )

write_list(
    "index",
    "Modal Music Treasury",
    "Makam and related music from Turkey, Greece, the Balkans and their neighbours. "
    "Scores in A4 and US Letter.",
    HOME_INTRO,
    SCORES,
)

SITE = Path(__file__).parent
shutil.copyfile(SITE / "common.css", OUT / "common.css")
(OUT / "usul.html").write_text(
    usuls.page(
        (SITE / "usul.html").read_text(encoding="utf-8").replace("<!--NAV-->", site_nav("usul")),
        USULS,
        {f.name.removesuffix(".cropped.svg"): f.read_text(encoding="utf-8") for f in USUL_IMAGES.glob("*.cropped.svg")},
        TEXTS,
        SCORES,
    ),
    encoding="utf-8",
)

# The page's old address, so that links to it still work, also those to a single usul.
(OUT / "usuls.html").write_text(
    """<!DOCTYPE html>
<html lang="en">
<meta charset="utf-8">
<title>Usûl – Modal Music Treasury</title>
<link rel="canonical" href="usul.html">
<script>location.replace("usul.html" + location.hash);</script>
<noscript><meta http-equiv="refresh" content="0; url=usul.html"></noscript>
<p>This page is now at <a href="usul.html">usul.html</a>.</p>
</html>
""",
    encoding="utf-8",
)
