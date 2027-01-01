#!/usr/bin/env -S uv run --script
# /// script
# requires-python = ">=3.10"
# dependencies = ["pymupdf==1.26.*"]
# ///
"""List the open questions of scores in Markdown, for the comment on a pull request.

Usage: list_questions.py NAME_questions.pdf...

Reads the list at the end of each PDF, which has the bar numbers. The words come from the score,
because Ottoman letters can't be copied out of a PDF. See lib/questions.ily.
"""
import re
import sys
import unicodedata
from pathlib import Path

import pymupdf

# The footers are smaller than the list.
SMALLEST = 10

SCORES = Path(__file__).resolve().parent.parent / "scores"


def questions(pdf):
    """Return (number, bars, text) for each question."""
    lines = []
    with pymupdf.open(pdf) as doc:
        for number, page in enumerate(doc, 1):
            for block in page.get_text("dict", sort=True)["blocks"]:
                for line in block.get("lines", []):
                    spans = [span["text"] for span in line["spans"] if span["size"] >= SMALLEST]
                    text = "".join(spans).strip()
                    if text and not text.endswith(f"- p {number}"):  # the running header
                        lines.append(text)
    if "Questions" not in lines:
        return []
    start = len(lines) - lines[::-1].index("Questions")
    text = " ".join(" ".join(lines[start:]).split())
    entries = re.split(r"(?:^| )(\d+)\. (Bars? \d+(?:, \d+)*): ", text)[1:]
    return list(zip(entries[::3], entries[1::3], entries[2::3]))


def latin(text):
    """Return only the Latin letters and digits, which are the same in the PDF and the score."""
    return "".join(c for c in text if c in "0123456789" or unicodedata.name(c, "").startswith("LATIN"))


def written(name):
    """Return the questions as written in the score, by their Latin letters."""
    found = {}
    for score in SCORES.rglob(f"{name}.ly"):
        for text in re.findall(r'\\question\s+"((?:[^"\\]|\\.)*)"', score.read_text("utf-8")):
            text = " ".join(re.sub(r"\\(.)", r"\1", text).split())
            found.setdefault(latin(text), set()).add(text)
    # Leave out those that differ only in other letters: the PDF can't tell which is which.
    return {key: texts.pop() for key, texts in found.items() if len(texts) == 1}


def plain(text):
    """Keep GitHub from acting on mentions, issue numbers and Markdown."""
    text = re.sub(r"([\\`*_{}\[\]<>#|~&])", r"\\\1", text)
    return text.replace("@", "@\u200b").replace("\\#", "#\u200b")


for pdf in map(Path, sys.argv[1:]):
    found = questions(pdf)
    if not found:  # they are all in passages that the score doesn't use
        continue
    count = "1 open question" if len(found) == 1 else f"{len(found)} open questions"
    name = pdf.stem.removesuffix("_questions")
    exact = written(name)
    print(f"**{count}** in `{name}`:\n")
    for number, bars, text in found:
        print(f"{number}. **{bars}:** {plain(exact.get(latin(text), text))}")
    print()
