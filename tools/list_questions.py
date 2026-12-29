#!/usr/bin/env -S uv run --script
# /// script
# requires-python = ">=3.10"
# dependencies = ["pymupdf==1.26.*"]
# ///
"""List the open questions of scores in Markdown, for the comment on a pull request.

Usage: list_questions.py NAME_questions.pdf...

Reads the list at the end of each PDF, which has the bar numbers. See lib/questions.ily.
"""
import re
import sys
from pathlib import Path

import pymupdf

# The footers are smaller than the list.
SMALLEST = 10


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


def plain(text):
    """Keep GitHub from acting on mentions, issue numbers and Markdown."""
    text = re.sub(r"([\\`*_{}\[\]<>#|~&])", r"\\\1", text)
    return text.replace("@", "@\u200b").replace("\\#", "#\u200b")


for pdf in map(Path, sys.argv[1:]):
    found = questions(pdf)
    if not found:  # they are all in passages that the score doesn't use
        continue
    count = "1 open question" if len(found) == 1 else f"{len(found)} open questions"
    print(f"**{count}** in `{pdf.stem.removesuffix('_questions')}`:\n")
    for number, bars, text in found:
        print(f"{number}. **{bars}:** {plain(text)}")
    print()
