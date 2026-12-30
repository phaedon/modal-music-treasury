# Dragomuse Rik'a 0.1.0

Ottoman Turkish rik'a text face for LilyPond scores. Font family name in software: `Dragomuse Rika` (Regular, Bold).

![The letters and digits, a line in regular and bold, and two lines of the şarkı “Bir goncaya bir hâra”](specimen.png)

Ottoman adaptation by Phaedon Ioannis Sinis, derived from
[Aref Ruqaa](https://github.com/aliftype/aref-ruqaa) by Abdullah Aref and Khaled Hosny.

**License:** the font files in this directory are under the SIL Open Font License 1.1 (see `OFL.txt`),
as required for derivatives of Aref Ruqaa. This applies to the fonts only and is separate from the
license of the rest of the repository.

Changes from Aref Ruqaa: renamed; final/isolated ye rendered without dots; ZWNJ/ZWJ glyphs added.

The picture is made from `specimen.ly`. To make it again, run this at the top of the repository, with
LilyPond 2.26 or newer:

    lilypond --png -dresolution=220 --include . -o fonts/dragomuse-rika/specimen fonts/dragomuse-rika/specimen.ly
