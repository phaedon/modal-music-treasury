#!/usr/bin/env python3
"""Drafts the notes and words of a LilyPond score from a score in Byzantine notation.

    tools/neumes_to_lilypond.py neumes/piece.txt 4,4,6,6,4
    tools/neumes_to_lilypond.py piece.byzx 4,4,6,6,4

The numbers are the quarter notes between the dotted barlines of the usul. It prints one
\\relative block and one list of syllables for each section, with a \\sourceStaff mark where each
line of the source begins. .github/agents/byzantine-to-lilypond.agent.md says what is left to do.
"""

import json
import re
import sys
import unicodedata
from fractions import Fraction as F
from pathlib import Path

sys.dont_write_bytecode = True
import byzantine as byz  # noqa: E402

# The steps of the signs that stand for more than one note. The rest move once.
SPLIT = {"OligonPlusKentemata": (1, 1), "KentemataPlusOligon": (1, 1),
         "OligonPlusIsonPlusKentemata": (0, 1), "OligonPlusApostrophosPlusKentemata": (-1, 1),
         "OligonPlusElaphronPlusKentemata": (-2, 1),
         "OligonPlusElaphronPlusApostrophosPlusKentemata": (-3, 1),
         "OligonPlusHamiliPlusKentemata": (-4, 1), "OligonKentimaMiddleKentimata": (2, 1),
         "OligonPlusKentemataPlusHypsiliRight": (4, 1), "OligonPlusKentemataPlusHypsiliLeft": (5, 1),
         "Hyporoe": (-1, -1), "PetastiPlusHyporoe": (-1, -1), "OligonPlusHyporoe": (-1, -1),
         "RunningElaphron": (-1, -1), "PetastiPlusRunningElaphron": (-1, -1),
         "DoubleApostrophos": (-1, -1), "IsonPlusApostrophos": (0, -1),
         "OligonPlusHyporoePlusKentemata": (-1, -1, 1),
         "OligonPlusRunningElaphronPlusKentemata": (-1, -1, 1)}
# Of these, a flat belongs to the first note. Elsewhere it belongs to the last.
FALLING = {name for name in SPLIT if "Hyporoe" in name}

# The lengths of the notes that share a beat. In theory a dot lengthens a note by one more part of
# the beat, so a dotted gorgon is 2/3 and 1/3. Staff notation of makam music has 3/4 and 1/4 there,
# and the dotted trigorgon has a note of half a beat for the same reason.
Q = F(1, 4)
SHARES = {"Gorgon": (F(1, 2), F(1, 2)),
          "GorgonDottedLeft": (3 * Q, Q), "GorgonDottedRight": (Q, 3 * Q),
          "Digorgon": (F(1, 3),) * 3, "DigorgonDottedLeft1": (2 * Q, Q, Q),
          "DigorgonDottedLeft2": (Q, 2 * Q, Q), "DigorgonDottedRight": (Q, Q, 2 * Q),
          "Trigorgon": (Q,) * 4, "TrigorgonDottedLeft1": (F(1, 2),) + (F(1, 6),) * 3,
          "TrigorgonDottedRight": (F(1, 6),) * 3 + (F(1, 2),)}

# Perdes of the diatonic scale, from Zo. Ni is rast, which is written as G.
DIATONIC = "fb g a bfc c d e".split()
# What each fthora changes, by the note that it is on. A letter for a high note only has a '.
FTHORES = {("Diatonic", None): {},
           ("Enharmonic", "Zo"): {"Zo'": "f"},                                # acem
           ("Kliton", "Thi"): {"Zo'": "f", "Ga": "cb", "Vou": "b"},           # nişâbur
           ("HardChromaticPa", "Ke"): {"Zo'": "f", "Ga": "cb", "Vou": "bfb"}}  # hicaz on dügâh
SHARPS = {"Zo": "fk", "Ni": "gb", "Pa": "ab", "Ga": "cb", "Thi": "db"}
FLATS = {"Pa": "afb", "Vou": "bfk", "Thi": "dfb", "Ke": "efb", "Zo": "f"}


class Problem(Exception):
    pass


def bare(text):
    """The letters without accents, dots and small arcs, and with one spelling of ου."""
    text = "".join(c for c in unicodedata.normalize("NFD", text.lower())
                   if not unicodedata.combining(c))
    return text.replace("οο", "ου")


def notes(elements):
    """Returns sections: a title and its notes, each a dict with step, name, length and words."""
    title, sections, scale, position = "", [], {}, None
    for element in elements:
        kind = element["elementType"]
        if element.get("modeChange"):
            position = byz.NOTES.index(element["modeChangePhysicalNote"])
        if kind == "TextBox" and element.get("paragraphStyleId") != "title":
            title = element["content"]
            sections.append((title, [], []))
        if kind == "Martyria" and "fthora" in element:
            raise Problem("A fthora on a martyria isn't supported yet")
        if kind != "Note":
            continue
        if not sections:
            sections.append((title, [], []))
        _, line, beats = sections[-1]
        main, where = element["quantitativeNeume"], element.get("place", main_name(element))
        signs = {v for k, v in element.items() if k in FIELDS}
        for change, sign in element.get("changes", []):
            (signs.add if change == "+" else signs.remove)(sign)
        new = []
        if main in byz.RESTS:
            if byz.RESTS[main]:
                new = [{"step": None, "name": "r", "length": F(byz.RESTS[main])}]
        else:
            for step in SPLIT.get(main, (byz.MOVES[main],)):
                position += step
                new.append({"step": position, "length": F(1), "sign": None, "move": step})
        for note in new:
            note |= {"where": where, "words": None, "changed": bool(element.get("changes"))}
        if not new:
            continue
        gorgons = [(0, "Gorgon")] if main in byz.RUNNING else []
        for sign in signs:
            shape = re.sub(r"(_Top|_Bottom|_Left|_Right)?$", "", sign)
            if sign in byz.TIMES:
                new[-1]["length"] += byz.TIMES[sign]
            elif "orgon" in sign:
                second = shape.endswith("Secondary")
                shape = shape.removesuffix("Secondary")
                if shape not in SHARES:
                    raise Problem(f"{where}: {sign} isn't supported yet")
                first = second or len(new) == 1 or len(new) == 2 and main in byz.GORGON_FIRST
                gorgons.append((0 if first else len(new) - 1, shape))
            elif shape.startswith(("Sharp", "Flat")):
                flat = shape.startswith("Flat")
                # A sharp of a hyporoe is on its second note, as is a flat that stands below it.
                at = -1 if flat or main in FALLING or main == "KentemataPlusOligon" else 0
                new[at]["sign"] = "flat" if flat else "sharp"
            elif any(shape == f for f in byz.FTHORES):
                on = new[0] if sign.endswith("_Bottom") and len(new) > 1 else new[-1]
                on["fthora"] = shape
        beats += [(len(line) + at, shape) for at, shape in sorted(gorgons)]
        line += new
        words = element.get("lyrics")
        if words:
            parts = words.split("\u00a0")
            parts = parts[:len(new) - 1] + ["\u00a0".join(parts[len(new) - 1:])]
            for note, part in zip(new, parts):
                # 'που ου' on one note is one syllable.
                first, *more = part.split("\u00a0")
                vowel = re.search(r"(ου|[αεηιουω])$", bare(first))
                more = [m for m in more if not (vowel and bare(m) == vowel[1])]
                note["words"] = first + "".join(more)
    for _, line, beats in sections:
        for at, shape in beats:
            share_beat(line, at, SHARES[shape])
        for n, note in enumerate(line):
            if note["step"] is not None:
                scale = name_note(note, line[n - 1] if n else None, scale)
    return [(title, line) for title, line, _ in sections]


FIELDS = {"timeNeume", "gorgonNeume", "secondaryGorgonNeume", "fthora", "accidental"}


def main_name(element):
    return f"sign {element.get('id')}"


def share_beat(line, at, shares):
    """The gorgon on note `at` puts it, and any that follow, into the beat of the note before."""
    if at == 0 or at - 1 + len(shares) > len(line):
        raise Problem(f"{line[at]['where']}: the gorgon has too few notes around it")
    for n, share in enumerate(shares):
        note = line[at - 1 + n]
        if note["length"] - 1 + share > 0:
            note["length"] -= 1 - share
        elif n:
            raise Problem(f"{note['where']}: two gorgons on one note")
        else:
            # Between two gorgons: from the middle of one beat to the middle of the next.
            note["length"] += share


def name_note(note, last, scale):
    step = byz.STEPS[note["step"] % 7]
    high = note["step"] >= byz.NOTES.index("ZoHigh")
    if fthora := note.get("fthora"):
        shape = "Diatonic" if fthora.startswith("Diatonic") else fthora
        key = (shape, None if shape == "Diatonic" else step)
        if shape == "Diatonic" and not re.sub("High$|Low$", "", fthora).endswith(step):
            raise Problem(f"{note['where']}: {fthora} on {step} moves the scale, and isn't supported yet")
        if key not in FTHORES:
            raise Problem(f"{note['where']}: {fthora} on {step} isn't in the table of fthores yet")
        scale = FTHORES[key]
    name = scale.get(step + "'" * high, scale.get(step) or DIATONIC[note["step"] % 7])
    if note["sign"]:
        table = SHARPS if note["sign"] == "sharp" else FLATS
        if step not in table:
            raise Problem(f"{note['where']}: a {note['sign']} on {step} isn't in the table yet")
        name = table[step]
    elif note["move"] == 0 and last and last["step"] == note["step"] and last.get("sign"):
        # An ison repeats the note before, with its sharp or flat.
        name, note["sign"] = last["name"], last["sign"]
    note["name"] = name
    return scale


def words(line):
    """Joins the vowels that a held syllable repeats: 'α α αχ' is one syllable, αχ, on three notes."""
    syllables, held, vowel = [], None, None
    for n, note in enumerate(line):
        note["held"] = False
        text = note["words"]
        if note["step"] is None:
            # After a rest the vowel is sung again, so it's a syllable of its own.
            held = None
            continue
        if text:
            plain = bare(text)
            last = not any(other["words"] for other in line[n + 1:])
            goes_on = held and held["open"] and (
                plain.startswith(vowel) or last and plain == "ι" and vowel == "α")
            if goes_on:
                rest = plain[len(vowel):] if plain.startswith(vowel) else plain
                if rest:
                    held["text"] += text if not plain.startswith(vowel) else text[-len(rest):]
                    held["open"] = False
                note["held"] = True
                continue
            found = re.search(r"(ου|[αεηιουω])([^αεηιουω]*)$", plain)
            held = {"text": text, "open": bool(found) and not found[2], "where": note["where"]}
            vowel = found[1] if found else "?"
            syllables.append(held)
        elif held:
            note["held"] = True
    return syllables


def spell(length):
    """The note values of a length, longest first."""
    values = []
    for value, text in ((F(4), "1"), (F(3), "2."), (F(2), "2"), (F(3, 2), "4."), (F(1), "4"),
                        (3 * Q, "8."), (F(1, 2), "8"), (Q, "16")):
        while length >= value:
            values.append((value, text))
            length -= value
    if length:
        raise Problem(f"Can't write a note of {length} beats")
    return values


def engrave(line, groups):
    """Writes the notes as one bar per cycle of the usul, one line per dotted barline."""
    edges, total = [], F(0)
    while total <= sum(n["length"] for n in line):
        for group in groups:
            total += group
            edges.append(total)
    now, pieces = F(0), []
    for n, note in enumerate(line):
        rest, first = note["length"], True
        while rest:
            if rest < 0:
                raise Problem(f"{note['where']}: the length of a note is {rest}")
            into = now % 1
            room = next(e for e in edges if e > now) - now
            part = min(rest, room)
            if into:
                whole = part % 1 == 0 and into == F(1, 2) and part == 1
                part = part if whole or into + part <= 1 else 1 - into
            elif part > 1 and part % 1 and part != F(3, 2):
                part = F(int(part))
            for value, text in ([(part, None)] if part.denominator % 3 == 0 else spell(part)):
                rest -= value
                pieces.append({"at": now, "length": value, "text": text, "note": note, "n": n,
                               "first": first, "tie": bool(rest) and note["step"] is not None})
                now += value
                first = False
        same = [p for p in pieces if p["n"] == n]
        for piece in same[:-1]:
            piece["tie"] = note["step"] is not None
    out, row, place, before, i = [], [], None, 0, 0
    slur = False
    while i < len(pieces):
        beat = [p for p in pieces[i:i + 6] if p["at"] < int(pieces[i]["at"]) + 1]
        size = 1
        if beat[0]["length"].denominator % 3 == 0:
            third = beat[0]["length"].denominator
            size = next(k for k in range(1, len(beat) + 1)
                        if sum(p["length"] for p in beat[:k]) in (F(1, 2), F(1))
                        and (third == 3 or sum(p["length"] for p in beat[:k]) == F(1, 2)))
        text = []
        for piece in beat[:size]:
            note, n = piece["note"], piece["n"]
            source = re.match(r"\d+\.\d+", note["where"])
            if source and source[0] != place:
                place = source[0]
                # If a tuplet begins with the line, the mark goes before it.
                (text or row).append(f'\\sourceStaff "{place}"')
            if size > 1:
                piece["text"] = {F(1, 3): "8", F(2, 3): "4", F(1, 6): "16"}[piece["length"]]
            if note["step"] is None:
                text.append("r" + piece["text"])
                continue
            staff = note["step"] - byz.NOTES.index("Ni") + 4  # from middle C, where \relative starts
            move, before = staff - before, staff
            mark = "'" * ((move + 3) // 7) if move > 3 else "," * ((3 - move) // 7)
            text.append(note["name"] + mark + piece["text"] + "~" * piece["tie"])
            following = next((x for x in line[n + 1:]), None)
            if piece["first"] and not note["held"] and following and following.get("held"):
                text[-1] += "("
                slur = True
            ends = not piece["tie"] and not (following and following.get("held"))
            if slur and ends:
                text[-1] += ")"
                slur = False
        row.append(f"\\tuplet 3/2 {{ {' '.join(text)} }}" if size > 1 else text[0])
        last = beat[size - 1]
        i += size
        end = last["at"] + last["length"]
        if end in edges:
            bar = " |" if end % sum(groups) == 0 else ""
            out.append("  " + " ".join(row) + bar)
            row = []
    if row:
        out.append("  " + " ".join(row) + "  % not a whole cycle")
    return out


def main(args):
    if len(args) != 2 or not re.fullmatch(r"\d+(,\d+)*", args[1]):
        return __doc__
    source, groups = Path(args[0]), [int(n) for n in args[1].split(",")]
    try:
        if source.suffix == ".byzx":
            elements = json.loads(source.read_text(encoding="utf-8"))["staff"]["elements"]
        else:
            elements, _, problems = byz.read(source)
            if problems:
                return "\n".join(problems)
        for title, line in notes(elements):
            syllables = words(line)
            print(f"% {title}: {sum(n['length'] for n in line)} beats")
            print("\\relative c' {", *engrave(line, groups), "}", sep="\n")
            print("%", " ".join(s["text"] for s in syllables), "\n")
    except (Problem, byz.Problem) as problem:
        return str(problem)


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
