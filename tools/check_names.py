#!/usr/bin/env python3
"""Check the names of the variables that scores define, such as haneThree.

Usage: check_names.py [SCORE.ly...]

Checks every score if none are named. They start with a small letter, and each word after the
first with a capital. `bazel build` runs this for every score. It can only tell that words are
run together, as in "hanethree", if it knows them all: add new ones to WORDS.
"""
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

# Words that the names of variables are often made of.
WORDS = """
    aranagme hane haneye karar kudum meyan mulazime nakarat saz taksim teslim zemin
    barlines breaks form lyrics melody ottoman part poem section staff usul verse
    one two three four five six seven eight nine ten
    first second third fourth last end ending
    bars break create lines mark midi print text
""".split()

RUN_TOGETHER = re.compile(f"(?:{'|'.join(WORDS)}){{2,}}")
# The longest first, so that "ending" isn't taken for "end".
WORD = re.compile("|".join(sorted(WORDS, key=len, reverse=True)))

# A definition starts its line. Those in blocks such as \header are indented.
DEFINITION = re.compile(r'^(?:"([^"\n]+)"|([A-Za-z][\w-]*))(?:\.[\w.-]+)?[ \t]*=', re.MULTILINE)


def blank_comments(source):
    """Replace block comments with empty lines, to keep the line numbers."""
    return re.sub(r"%\{.*?%\}", lambda match: "\n" * match[0].count("\n"), source, flags=re.DOTALL)


def suggestion(name):
    """Return the name as it should be. It's the same if there is nothing wrong with it."""
    words = []
    for part in re.split(r"[-_\s]+", name):
        # Each piece is a word with its capital, if it has one.
        for piece in re.findall(r"[A-Z]?[^A-Z]+|[A-Z]", part):
            lower = piece.lower()
            known = lower not in WORDS and RUN_TOGETHER.fullmatch(lower)
            words += WORD.findall(lower) if known else [lower]
    return "".join(words[:1] + [word[0].upper() + word[1:] for word in words[1:]])


def main():
    paths = [Path(path) for path in sys.argv[1:]] or sorted(ROOT.glob("scores/*/*.ly"))
    problems = []
    for path in paths:
        source = blank_comments(path.read_text(encoding="utf-8"))
        for match in DEFINITION.finditer(source):
            name = match[1] or match[2]
            better = suggestion(name)
            if name == better and re.fullmatch("[A-Za-z]+", name):
                continue
            line = source.count("\n", 0, match.start()) + 1
            advice = f"use {better}" if name != better else "use only the letters A-Z"
            problems.append(f"{path}:{line}: {name}: {advice}")
    if problems:
        sys.exit("\n".join(problems) + '\n\nSee "Naming variables" in README.md.')


if __name__ == "__main__":
    main()
