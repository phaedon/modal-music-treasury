#!/usr/bin/env python3
"""Checks a reading of a score in Byzantine notation, and turns it into a Neanes file.

    tools/byzantine.py check piece.txt               compare the signs with the martyries
    tools/byzantine.py build piece.txt piece.byzx    the same, then write the Neanes file
    tools/byzantine.py lines piece.txt piece.byzx    the same with the lines of the source, to compare
    tools/byzantine.py pdf piece.byzx piece.pdf      print it with Neanes ($NEANES is its program)
    tools/byzantine.py specimen specimen.byzx        every sign with its name

.github/agents/transcribe-byzantine.agent.md explains how a reading is written.
"""

import contextlib
import ctypes
import json
import os
import re
import subprocess
import sys
import tempfile
import time
from pathlib import Path

# The Greek fonts of the LilyPond scores: one for titles and headings, one for the words.
FONTS = Path(__file__).resolve().parent.parent / "fonts"
FONT_FILES = [FONTS / "gfs-solomos/GFSSolomos.otf", FONTS / "gfs-didot-classic/GFSDidot_Classic.otf"]
TITLES, WORDS = "GFS Solomos", "GFS DidotClassic"

STEPS = "Zo Ni Pa Vou Ga Thi Ke".split()
NOTES = [step + octave for octave in ("Low", "", "High") for step in STEPS]
SCALES = """Diatonic SoftChromatic HardChromatic EnharmonicGa EnharmonicZo EnharmonicVou
    Zygos Spathi SpathiGa Kliton""".split()

# How far each sign moves the melody, in steps. The names are those of the Neanes file format.
MOVES = {
    "Ison": 0, "Oligon": 1, "OligonPlusKentimaBelow": 2, "OligonPlusKentima": 2, "Kentima": 2,
    "OligonPlusKentimaAbove": 3, "OligonPlusHypsiliRight": 4, "OligonPlusHypsiliLeft": 5,
    "OligonPlusHypsiliPlusKentimaHorizontal": 6, "OligonPlusHypsiliPlusKentimaVertical": 7,
    "OligonPlusDoubleHypsili": 8,
    "PetastiWithIson": 0, "Petasti": 1, "PetastiPlusOligon": 2, "PetastiPlusKentimaAbove": 3,
    "PetastiPlusHypsiliRight": 4, "PetastiPlusHypsiliLeft": 5,
    "PetastiPlusHypsiliPlusKentimaHorizontal": 6, "PetastiPlusHypsiliPlusKentimaVertical": 7,
    "PetastiPlusDoubleHypsili": 8,
    "Apostrophos": -1, "Elaphron": -2, "ElaphronPlusApostrophos": -3, "Hamili": -4,
    "HamiliPlusApostrophos": -5, "HamiliPlusElaphron": -6,
    "HamiliPlusElaphronPlusApostrophos": -7, "DoubleHamili": -8,
    "PetastiPlusApostrophos": -1, "PetastiPlusElaphron": -2,
    "PetastiPlusElaphronPlusApostrophos": -3, "PetastiHamili": -4,
    "OligonPlusIson": 0, "OligonPlusApostrophos": -1, "OligonPlusElaphron": -2,
    "OligonPlusElaphronPlusApostrophos": -3, "OligonPlusHamili": -4,
    "Kentemata": 1,
    # Two notes: the number is for both together.
    "OligonPlusKentemata": 2, "KentemataPlusOligon": 2, "OligonPlusIsonPlusKentemata": 1,
    "OligonPlusApostrophosPlusKentemata": 0, "OligonPlusElaphronPlusKentemata": -1,
    "OligonPlusElaphronPlusApostrophosPlusKentemata": -2, "OligonPlusHamiliPlusKentemata": -3,
    "OligonKentimaMiddleKentimata": 3, "OligonPlusKentemataPlusHypsiliRight": 5,
    "OligonPlusKentemataPlusHypsiliLeft": 6,
    "Hyporoe": -2, "PetastiPlusHyporoe": -2, "OligonPlusHyporoe": -2,
    "RunningElaphron": -2, "PetastiPlusRunningElaphron": -2, "DoubleApostrophos": -2,
    "IsonPlusApostrophos": -1,
    # Three notes.
    "OligonPlusHyporoePlusKentemata": -1, "OligonPlusRunningElaphronPlusKentemata": -1,
    # Rests.
    "VareiaDotted": 0, "VareiaDotted2": 0, "VareiaDotted3": 0, "VareiaDotted4": 0,
    "Cross": 0, "Breath": 0,
}
TWO_NOTES = {name for name in MOVES if name.endswith("PlusKentemata") or "PlusKentemataPlus" in name} | {
    "KentemataPlusOligon", "OligonKentimaMiddleKentimata", "Hyporoe", "PetastiPlusHyporoe",
    "OligonPlusHyporoe", "RunningElaphron", "PetastiPlusRunningElaphron", "DoubleApostrophos",
    "IsonPlusApostrophos"}
# Two notes, of which a gorgon above shortens the first and not the second.
GORGON_FIRST = {name for name in TWO_NOTES if "Hyporoe" in name or "RunningElaphron" in name} | {
    "KentemataPlusOligon"}
THREE_NOTES = {"OligonPlusHyporoePlusKentemata", "OligonPlusRunningElaphronPlusKentemata"}
# A running elaphron puts its first note into the beat before, without a gorgon over it.
RUNNING = {name for name in TWO_NOTES | THREE_NOTES if "RunningElaphron" in name}
RESTS = {"VareiaDotted": 1, "VareiaDotted2": 2, "VareiaDotted3": 3, "VareiaDotted4": 4,
         "Cross": 0, "Breath": 0}

# What each added sign does to the number of beats. A gorgon puts its note into the beat before.
TIMES = {"Klasma_Top": 1, "Klasma_Bottom": 1, "Hapli": 1, "Dipli": 2, "Tripli": 3, "Tetrapli": 4,
         "Koronis": 0}
GORGONS = {"Gorgon_Top": -1, "Gorgon_Bottom": -1, "GorgonDottedLeft": -1, "GorgonDottedRight": -1,
           "Digorgon": -2, "DigorgonDottedLeft1": -2, "DigorgonDottedLeft2": -2,
           "DigorgonDottedRight": -2, "Trigorgon": -3, "TrigorgonDottedLeft1": -3,
           "TrigorgonDottedLeft2": -3, "TrigorgonDottedRight": -3,
           "Argon": 0, "Hemiolion": 1, "Diargon": 2}
EXPRESSIONS = """Homalon HomalonConnecting Antikenoma Psifiston PsifistonSlanted Heteron
    HeteronConnecting HeteronConnectingLong Endofonon Cross_Top""".split()
FTHORES = """DiatonicNiLow DiatonicPa DiatonicVou DiatonicGa DiatonicThi DiatonicKe DiatonicZo
    DiatonicNiHigh HardChromaticPa HardChromaticThi SoftChromaticPa SoftChromaticThi Enharmonic
    Zygos Kliton Spathi GeneralSharp GeneralFlat""".split()
ACCIDENTALS = [f"Sharp_{n}_Left" for n in (2, 4, 6, 8)] + [f"Flat_{n}_Right" for n in (2, 4, 6, 8)]
BARS = ["MeasureBarRight", "MeasureBarTop", "MeasureBarDouble", "MeasureBarTheseos"]

FIELDS = {}  # sign -> where it goes in the Neanes file
FIELDS |= dict.fromkeys(TIMES, "timeNeume")
FIELDS |= dict.fromkeys(GORGONS, "gorgonNeume")
FIELDS |= dict.fromkeys([g + "Secondary" for g in
                         ("Gorgon", "GorgonDottedLeft", "GorgonDottedRight", "Digorgon", "Trigorgon")],
                        "secondaryGorgonNeume")
FIELDS |= dict.fromkeys(EXPRESSIONS, "vocalExpressionNeume")
FIELDS |= dict.fromkeys([f + place for f in FTHORES for place in ("_Top", "_Bottom")], "fthora")
FIELDS |= dict.fromkeys([f + "_TopSecondary" for f in FTHORES], "secondaryFthora")
FIELDS |= dict.fromkeys(ACCIDENTALS, "accidental")
FIELDS |= dict.fromkeys(BARS, "measureBarRight")
SECONDARY_BEATS = {"DigorgonSecondary": -2, "TrigorgonSecondary": -3}


class Problem(Exception):
    pass


def lyric(text):
    """'_' holds the syllable before, and '~' stands for a space, for two syllables on one sign."""
    if text is None:
        return {}
    if text == "_":
        return {"isMelisma": True}
    return {"lyrics": text.replace("~", "\u00a0")}


def rest(beats, total):
    return f"{beats:55} beats, {total + beats:3} in this section"


def read(path):
    """Returns the elements of the Neanes file, the results of the martyries, and the problems."""
    head, elements, results, problems = {}, [], [], []
    position = beats = total = 0
    after_gorgon = False  # whether the note before this one has a gorgon
    ids = iter(range(1, 10**9))
    page = "?"

    def add(element):
        elements.append({"id": next(ids), **element})

    for number, line in enumerate(Path(path).read_text(encoding="utf-8").splitlines(), 1):
        line = re.sub(r"(^|\s)#.*", "", line).strip()
        if not line:
            continue
        if field := re.fullmatch(r"(title|heading|start|scale):\s*(.+)", line):
            head[field[1]] = field[2]
            continue
        if field := re.fullmatch(r"page (\S+)", line):
            page = field[1]
            continue
        if line == "new page" and elements:
            elements[-1]["pageBreak"] = True
            continue
        if field := re.fullmatch(r"text:\s*(.+)", line):
            # A heading within the piece, such as that of a verse.
            add({"elementType": "TextBox", "alignment": "center", "content": field[1],
                 "fontFamily": TITLES, "fontSize": 20, "height": 24,
                 "marginTop": 12, "marginBottom": 12})
            if beats:
                results.append(rest(beats, total))
            results.append(field[1])
            beats = total = 0
            continue
        field = re.fullmatch(r"(\d+)\|\s*(.*)", line)
        if not field:
            problems.append(f"line {number}: can't read {line!r}")
            continue
        if not elements:
            if head.get("start") not in NOTES or head.setdefault("scale", "Diatonic") not in SCALES:
                raise Problem("The reading needs 'start:' with one of " + " ".join(NOTES)
                              + ", and 'scale:', if any, with one of " + " ".join(SCALES))
            if "title" in head:
                add({"elementType": "TextBox", "paragraphStyleId": "title", "content": head["title"],
                     "fontFamily": TITLES, "height": 34})
            # The heading is printed as text, and tells Neanes where the melody starts.
            add({"elementType": "RichTextBox", "modeChange": True,
                 "content": f'<p style="text-align:center;"><span style="font-family:{TITLES};font-size:20px;">'
                            f'{head.get("heading", "")}</span></p>',
                 "modeChangePhysicalNote": head["start"], "modeChangeScale": head["scale"], "height": 20,
                 "marginBottom": 12})
            position = NOTES.index(head["start"])
        place = f"{page}.{field[1]}"
        for nth, token in enumerate(field[2].split(), 1):
            where = f"{place}, sign {nth} ({token})"
            doubt = token.endswith("?")
            token = token.rstrip("?")
            if martyria := re.fullmatch(r"\[(\w+)(.*)\]", token):
                printed, extra = martyria[1], [s for s in martyria[2].split("+") if s]
                if printed not in STEPS and printed not in NOTES and printed != "illegible":
                    problems.append(f"{where}: no note is called {printed!r}")
                    continue
                now = NOTES[position]
                good = printed == "illegible" or printed in (now, re.sub("Low$|High$", "", now))
                total += beats
                results.append((place, printed, now, beats, total, good))
                beats = 0
                # Neanes works out the note itself. A typed one would move the melody to it and
                # so hide a mistake.
                element = {"elementType": "Martyria", "auto": True, "note": now}
                for sign in extra:
                    if FIELDS.get(sign) != "fthora":
                        problems.append(f"{where}: {sign!r} isn't a fthora")
                    element["fthora"] = sign
                add(element)
                continue
            signs, _, text = token.partition("=")
            # {+Hapli} or {-Hapli}: a change for the LilyPond score only.
            changes = re.findall(r"([+-])(\w+)", "".join(re.findall(r"\{(.*?)\}", signs)))
            signs = re.sub(r"\{.*?\}", "", signs)
            main, *added = signs.split("+")
            element = {"elementType": "Note", "quantitativeNeume": main,
                       "place": where, "changes": changes}
            if main == "vareia" and added:
                main, *added = added
                element |= {"quantitativeNeume": main, "vareia": True}
            if main not in MOVES:
                problems.append(f"{where}: no sign is called {main!r}")
                continue
            position += MOVES[main]
            if not 0 <= position < len(NOTES):
                raise Problem(f"{where}: the melody leaves the range that Neanes can write")
            beats += RESTS.get(main, 3 if main in THREE_NOTES else 2 if main in TWO_NOTES else 1)
            beats -= main in RUNNING
            for sign in added:
                slot = FIELDS.get(sign)
                if slot is None:
                    problems.append(f"{where}: no sign is called {sign!r}")
                elif slot in element:
                    problems.append(f"{where}: two signs of the kind of {sign!r}")
                else:
                    element[slot] = sign
                    beats += TIMES.get(sign, 0) + GORGONS.get(sign, 0)
                    if slot == "secondaryGorgonNeume":
                        beats += SECONDARY_BEATS.get(sign, -1)
            # A note between two gorgons is a syncopation: it lasts a whole beat, from the middle
            # of one to the middle of the next. So the second gorgon saves nothing.
            gorgon = GORGONS.get(element.get("gorgonNeume"), 0) < 0
            starts = gorgon and (main not in TWO_NOTES | THREE_NOTES or main in GORGON_FIRST)
            if starts and after_gorgon:
                beats += 1
            after_gorgon = gorgon and main not in GORGON_FIRST | THREE_NOTES and not any(
                sign in TIMES for sign in added)
            element |= lyric(text or None)
            if doubt:
                element["lyricsColor"] = "#0000FF"
            add(element)
        if elements:
            elements[-1]["lineBreak"] = True
    if beats:
        results.append(rest(beats, total))
    if not elements:
        raise Problem("The reading has no lines of signs")
    return elements, results, problems


def report(path):
    elements, results, problems = read(path)
    for result in results:
        if isinstance(result, str):
            print(result)
            continue
        place, printed, now, beats, total, good = result
        print(f"{'ok      ' if good else 'MISMATCH'} {place:6} printed {printed:10} signs give {now:8} "
              f"{beats:3} beats, {total:3} in this section")
    for problem in problems:
        print("PROBLEM ", problem)
    martyries = [r for r in results if not isinstance(r, str)]
    wrong = sum(not r[-1] for r in martyries)
    legible = sum(r[1] != "illegible" for r in martyries)
    print(f"{legible - wrong} of {legible} legible martyries agree; {len(problems)} other problems")
    return elements, wrong + len(problems)


def write(elements, path, source_lines=False):
    # Neanes fills only the lines that it breaks itself. One with a break in it stays short.
    drop = {"place", "changes"} | (set() if source_lines else {"lineBreak"})
    elements = [{k: v for k, v in e.items() if k not in drop} for e in elements]
    # Neanes doesn't open a file without the size and margins, here A4 at 96 to the inch.
    page = {"pageSize": "A4", "pageSizeUnit": "mm", "pageWidth": 210 / 25.4 * 96, "pageHeight": 297 / 25.4 * 96,
            "topMargin": 72, "bottomMargin": 72, "leftMargin": 72, "rightMargin": 72,
            "lineHeight": 86, "lyricsVerticalOffset": 0,
            "lyricsDefaultFontFamily": WORDS, "lyricsDefaultFontSize": 17, "lyricsMinimumSpacing": 4.8,
            "lyricsMelismaCutoffWidth": 6.7, "neumeDefaultFontFamily": "Neanes",
            "neumeDefaultFontSize": 26.67, "neumeDefaultColor": "#000000", "neumeDefaultSpacing": 0,
            "neumeDefaultStrokeWidth": 0,
            # Otherwise it leaves out a fthora that it doesn't expect on that note, and says nothing.
            "noFthoraRestrictions": True}
    score = {"version": "1.1", "pageSetup": page, "staff": {"elements": elements}}
    Path(path).write_text(json.dumps(score, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")


def specimen(path):
    elements = [{"elementType": "RichTextBox", "modeChange": True, "content": "<p>Signs</p>",
                 "modeChangePhysicalNote": "Pa", "modeChangeScale": "Diatonic", "height": 20}]
    signs = [(n, {"quantitativeNeume": n}) for n in MOVES]
    # Neanes draws an argon only on this sign.
    signs += [(n, {"quantitativeNeume": "KentemataPlusOligon" if n in ("Argon", "Hemiolion", "Diargon")
                   else "Ison", slot: n})
              for n, slot in FIELDS.items() if "Secondary" not in n]
    signs.append(("vareia", {"quantitativeNeume": "Ison", "vareia": True}))
    for k, (name, fields) in enumerate(signs, 1):
        elements.append({"elementType": "Note", "lyrics": name, "lyricsFontSize": 9, **fields})
        if k % 4 == 0:
            elements[-1]["lineBreak"] = True
    write([{"id": k, **e} for k, e in enumerate(elements, 1)], path)


@contextlib.contextmanager
def fonts(folder):
    """Neanes only knows installed fonts. This lends it those of the repository and installs nothing."""
    if sys.platform != "darwin":
        settings = Path(folder) / "fonts.conf"
        settings.write_text(f'''<?xml version="1.0"?><!DOCTYPE fontconfig SYSTEM "fonts.dtd">
<fontconfig><include>/etc/fonts/fonts.conf</include><dir>{FONTS}</dir></fontconfig>''')
        yield {"FONTCONFIG_FILE": str(settings)}
        return
    foundation = ctypes.CDLL("/System/Library/Frameworks/CoreFoundation.framework/CoreFoundation")
    text = ctypes.CDLL("/System/Library/Frameworks/CoreText.framework/CoreText")
    foundation.CFURLCreateFromFileSystemRepresentation.restype = ctypes.c_void_p
    foundation.CFURLCreateFromFileSystemRepresentation.argtypes = [
        ctypes.c_void_p, ctypes.c_char_p, ctypes.c_long, ctypes.c_bool]
    for function in (text.CTFontManagerRegisterFontsForURL, text.CTFontManagerUnregisterFontsForURL):
        function.restype = ctypes.c_bool
        function.argtypes = [ctypes.c_void_p, ctypes.c_uint32, ctypes.c_void_p]
    session = 3  # until the user logs out, for every program
    lent = []
    try:
        for file in FONT_FILES:
            path = str(file).encode()
            url = foundation.CFURLCreateFromFileSystemRepresentation(None, path, len(path), False)
            # This fails if the font is installed or already lent, and then it isn't ours to take back.
            if text.CTFontManagerRegisterFontsForURL(url, session, None):
                lent.append(url)
        yield {}
    finally:
        for url in lent:
            text.CTFontManagerUnregisterFontsForURL(url, session, None)


def downloaded_neanes():
    """The Neanes that Bazel downloads to print the scores for the website."""
    def bazel(*args):
        made = subprocess.run(["bazel", *args], cwd=FONTS.parent, capture_output=True, text=True)
        if made.returncode:
            raise Problem("There is no Neanes: install it, or set $NEANES. Bazel says:\n" + made.stderr)
        return made.stdout.strip()

    bazel("build", "//neumes")
    listed = next(Path(bazel("info", "output_base"), "external").glob("*neanes+neanes/neanes.txt"))
    return str(listed.parent / listed.read_text(encoding="utf-8").splitlines()[0])


def pdf(source, target):
    neanes = os.environ.get("NEANES") or "/Applications/Neanes.app/Contents/MacOS/Neanes"
    if not Path(neanes).exists():
        neanes = downloaded_neanes()
    # Neanes writes the PDF next to the score, may keep running, and hides failures.
    with tempfile.TemporaryDirectory() as folder:
        copy = Path(folder).resolve() / "score.byzx"
        copy.write_bytes(Path(source).read_bytes())
        with open(Path(folder) / "log", "w+") as log, fonts(folder) as settings:
            process = subprocess.Popen(
                [neanes, "--no-sandbox", "--no-update", f"--user-data-dir={folder}/profile",
                 "--disable-backgrounding-occluded-windows", "--silent-pdf", str(copy)],
                stdout=log, stderr=log, env=os.environ | settings)
            try:
                for _ in range(600):
                    done = "Successfully wrote" in Path(log.name).read_text()
                    if done or process.poll() is not None:
                        break
                    time.sleep(0.1)
            finally:
                process.terminate()
                process.wait()
            made = copy.with_suffix(".pdf")
            if not made.exists():
                raise Problem("Neanes made no PDF. Its output:\n" + Path(log.name).read_text())
            Path(target).write_bytes(made.read_bytes())


def main(args):
    try:
        match args:
            case ["check", source]:
                return bool(report(source)[1])
            case ["build" | "lines" as command, source, target]:
                elements, wrong = report(source)
                write(elements, target, source_lines=command == "lines")
                return bool(wrong)
            case ["pdf", source, target]:
                return pdf(source, target)
            case ["specimen", target]:
                return specimen(target)
    except Problem as problem:
        return str(problem)
    return __doc__


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
