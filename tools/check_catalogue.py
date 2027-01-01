#!/usr/bin/env python3
"""Check manuscripts/kereakoglow/catalogue.toml, also against the scores.

Usage: check_catalogue.py

Every score from the collection must be in the catalogue, with the same pages, makam and form.
"""
import re
import sys
import tomllib
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CATALOGUE = ROOT / "manuscripts/kereakoglow/catalogue.toml"
# For each part of the catalogue, how its IDs begin and how scores cite it.
PARTS = {
    "book1": ("KNK I.", "Book I"),
    "book2": ("KNK II.", "Book II"),
    "loose": ("KNK loose ", None),
    "wall": ("KNK wall ", None),
}
TEXTS = {"title", "english", "makam", "form", "usul", "composer", "score", "notes"}
NAMES = {"makam": "makams", "form": "forms", "usul": "usuls", "composer": "people"}


def check_score(piece, book, text):
    """What is different in the score of a piece."""
    pages = piece["pages"]
    cited = f"p. {pages[0]}" if len(pages) == 1 else f"pp. {pages[0]}–{pages[-1]}"
    source = f'"Kereakoglow Collection, {book}, {cited}"'
    if book and source not in text:
        yield f"the score doesn't have {source}"
    title = re.search(r"^ *titleUC *=(.*)", text, re.MULTILINE)
    for field in ("makam", "form"):
        name = piece.get(field)
        if not name:
            yield f"has a score, so it needs a {field}"
        elif not title or not re.search(rf"\\{name}Text\b", title[1]):
            yield f"the title of the score doesn't have \\{name}Text"


def check_piece(piece, prefix, book, names):
    """What is wrong with a piece."""
    ids, pages = piece.get("ids"), piece.get("pages")
    if not ids or not pages:
        yield "needs ids and pages"
        return
    for field in piece.keys() - TEXTS - {"ids", "pages"}:
        yield f"unknown field {field}"
    for field in piece.keys() & TEXTS:
        if not isinstance(piece[field], str) or not piece[field].strip():
            yield f"{field} must be a text"
    if not piece.get("title") and not piece.get("english"):
        yield "needs a title or an english description"
    numbers = [re.fullmatch(re.escape(prefix) + r"(\d+)(\.[a-z])?", i) for i in ids]
    if not all(numbers):
        yield f"IDs here are like {prefix}12 or {prefix}12.a"
    elif sorted({int(number[1]) for number in numbers}) != pages:
        yield "the pages don't match the IDs"
    for field, section in NAMES.items():
        if field in piece and piece[field] not in names[section]:
            yield f"{field} {piece[field]} isn't in lib/names.toml"
    if "score" in piece:
        score = ROOT / piece["score"]
        if score.is_file():
            yield from check_score(piece, book, score.read_text(encoding="utf-8"))
        else:
            yield f"there is no {piece['score']}"


def main():
    catalogue = tomllib.loads(CATALOGUE.read_text(encoding="utf-8"))
    names = tomllib.loads((ROOT / "lib/names.toml").read_text(encoding="utf-8"))
    problems = [f"unknown part {part}" for part in catalogue.keys() - PARTS.keys()]
    seen, linked = set(), set()
    for part, (prefix, book) in PARTS.items():
        for piece in catalogue.get(part, []):
            ids = piece.get("ids", [])
            label = ids[0] if ids else f"a piece in {part}"
            problems += [f"{label}: {problem}" for problem in check_piece(piece, prefix, book, names)]
            for id_ in ids:
                if id_ in seen:
                    problems.append(f"{id_} is there twice")
                seen.add(id_)
            if "score" in piece:
                linked.add(piece["score"])
    for score in sorted((ROOT / "scores").rglob("*.ly")):
        path = score.relative_to(ROOT).as_posix()
        text = score.read_text(encoding="utf-8")
        if re.search(r'^ *collection *= *"Kereakoglow Collection"', text, re.MULTILINE) and path not in linked:
            problems.append(f"{path} isn't in the catalogue: add it as the score of its piece")
    if problems:
        sys.exit("\n".join([f"{CATALOGUE.relative_to(ROOT)}:", *problems]))


if __name__ == "__main__":
    main()
