# Modal Music Treasury

[![Scores](https://github.com/phaedon/modal-music-treasury/actions/workflows/scores.yml/badge.svg)](https://github.com/phaedon/modal-music-treasury/actions/workflows/scores.yml)

**Read the scores: <https://phaedon.github.io/modal-music-treasury/>**

Makam and related music from Turkey, Greece, the Balkans and their neighbours,
engraved with [LilyPond](https://lilypond.org), plus the shared library of makam, usul
and text definitions the scores are built on.

**Found a mistake, or have a score to add?** See [how to contribute](CONTRIBUTING.md). You
don't need to know LilyPond.

## Adam Good

This collection exists because of **Adam Good**. For some two decades he has engraved
Turkish classical music in LilyPond and shared his scores generously with friends and
collaborators. Many of the scores here are his work, a small sample of a much larger
library, and so are the foundations of the makam, usul and text definitions they're
built on.

His work reaches well beyond this repository. He worked with LilyPond's developers to
bring [native support for Turkish classical music](https://lilypond.org/doc/v2.27/Documentation/notation/turkish-classical-music)
into LilyPond itself. He is the author of `turkish-makam.ly`, the file that provides the
note names, accidentals and makam key signatures for every score here, and that now
ships with LilyPond for anyone to use.

Thank you, Adam. Most saz semâîsi are in ten, but yours go to eleven.

## Building

Install [Bazelisk](https://github.com/bazelbuild/bazelisk), which runs the right
version of [Bazel](https://bazel.build):

    brew install bazelisk      # macOS

Bazel then downloads LilyPond itself, on macOS or x86_64 Linux. The website also
needs `python3`. From anywhere in the repo:

    bazel build //...                                                    # everything
    bazel build //scores/instrumental:ussak_saz-semai_neyzen-aziz-dede   # a single score
    bazel build //:site                                                  # the website
    bazel build //lib:usul-tests                                         # the tests of the usuls

Every score is made on US Letter paper and, with `_a4` added to its name, on A4. The
build fails if the two have different numbers of pages. To fix that, adjust the
spacing in the score's `\paper` block.

The page spacing that scores share is set in `lib/page-layout.ily`. A score only needs a
`\paper` block where it differs, for example to fit a page. The last page is stretched to
the bottom (`ragged-last-bottom = ##f`); if that spreads a short page out too much, set
`ragged-last-bottom = ##t` in the score.

`bazel build //neumes` prints the scores in Byzantine notation, on A4, with a version of Neanes
that it downloads. On Linux this needs Xvfb (`sudo apt-get install xvfb`). On the website, a piece
whose `.byzx` and `.ly` have the same name gets buttons for both notations, **Neumes** and **Staff**.

PDFs go in `bazel-bin/scores/`, and the website in `bazel-bin/site/`: open
`index.html` there to browse every score. LilyPond warnings are errors.

New scores in the existing folders are picked up automatically. A new folder under
`scores/` only needs a copy of `scores/vocal/BUILD.bazel`.

The build uses [rules_lilypond](https://github.com/rpwoodbu/rules_lilypond). Text
fonts still come from your system, except the one for Ottoman Turkish in `fonts/`.

### Editing with Frescobaldi

[Frescobaldi](https://frescobaldi.org) needs its own **LilyPond 2.26 or newer**
(`brew install lilypond`, or <https://lilypond.org/download.html>). Add the full path
of the repo to the LilyPond include path in the preferences, because scores include
the shared library as `lib/makam-includes.ily`.

## Layout

For diagrams of how the parts work together, see [How it all fits together](docs/architecture.md).

| Path | Contents |
| --- | --- |
| `scores/instrumental/` | Peşrev, saz semâîsi, longa |
| `scores/vocal/` | Beste |
| `lib/` | Shared library |
| `fonts/` | [Dragomuse Rik'a](fonts/dragomuse-rika/README.md), for Ottoman Turkish text, and [two fonts](#greek-text) of the Greek Font Society |
| `site/` | Bazel rules for the scores and website, and what makes its pages |
| `editor/` | The [score editor](editor/README.md), which corrects scores in the browser |
| `neumes/` | Pieces copied from books in Byzantine notation: a `.txt` to read and correct, and the [Neanes](https://neanes.github.io/neanes/) file made from it |
| `tools/` | The score formatter, the tools for Byzantine notation (to Neanes, and to LilyPond), the scripts for `names.toml` and the list of questions, and the before-and-after comparison of PDFs |
| `manuscripts/` | [Photos of the manuscripts](manuscripts/README.md) that some scores were transcribed from |
| `docs/` | [Diagrams of the whole system](docs/architecture.md), notes on the Kereakoglow Collection, and images for this README |

The library:

| File | Contents |
| --- | --- |
| `makam-includes.ily` | The one file scores include; pulls in the `.ily` files below and `turkish-makam.ly` |
| `fonts.ily` | Loads the fonts in `fonts/`, and sets the fonts of Greek text |
| `makam-notation.ily` | Staff style, section names, segno/coda, tuplets, text spanners |
| `usul-notation.ily` | `\usul`, the beaming and dotted barlines of each usul, and drum patterns |
| `usul-engraving.ily` | Beams and dotted barlines set by hand, and the kudüm staff |
| `usul-tests.ly` | Tests that each usul's barlines, beams and patterns fit its time signature |
| `ottoman-text.ily` | Lyrics and verses in the Ottoman alphabet |
| `page-layout.ily` | US Letter or A4 page, fonts, page spacing, bar numbers, titles, headers and footers |
| `names.toml` | Makam, form, usul and composer names with diacritics, and composers' years |
| `makam-names.ily` | The same names as LilyPond commands; made from `names.toml` |
| `questions.ily` | `\question`, which marks doubtful places for whoever checks the score |
| `makam-text.ily` | Other words with diacritics, such as "Hâne" and "Usûlü:" |

Note names, accidentals and makam key signatures come from `turkish-makam.ly`,
which ships with LilyPond.

## Naming a score

Files are named `makam_form_composer.ly`, for example
`tahir-buselik_saz-semai_kemani-riza-efendi.ly`:

- Use lower-case letters without accents or dots: `ussak`, not `Uşşak`.
- Put underscores between the parts, and hyphens between the words of one part.
- Spell everything out. The form is the plain word: `pesrev`, `saz-semai`, `longa`,
  `beste`.
- Name the composer as printed on the score.
- If needed, add a fourth part to tell pieces apart: the opening words of a vocal piece
  (`acem-asiran_beste_zekai-dede_bin-cefa-gorsem.ly`), or the version (`as-played`).

The build checks this, on your computer and on pull requests. A name in the wrong
format stops it straight away. Once the scores are engraved, `bazel build //...` or
`bazel build //:site` also compares the makam, form and composer with the score's
`\header` block, and suggests the right name if they differ.

The name becomes the PDF's web address, so renaming a score breaks links to it.

## Writing a score

The easiest start is to copy an existing piece. Every score begins with:

```lilypond
\version "2.26.0"

\include "lib/makam-includes.ily"
```

**Accidentals** are suffixes on the note name, named by their size in commas
(ninths of a whole tone):

| | Koma (1) | Bakiye (4) | Küçük mücenneb (5) | Büyük mücenneb (8) |
| --- | --- | --- | --- | --- |
| Sharp | `fc` | `fb` | `fk` | `fbm` |
| Flat | `bfc` | `bfb` | `bfk` | `bfbm` |

So `fb` is F *sharp* bakiye, not F flat.

**Key signatures** are lowercase and take the makam's own tonic, for example
`\key a \ussak`, `\key g \rast` or `\key f \acemasiran`. LilyPond's
[`turkish-makam.ly`](https://gitlab.com/lilypond/lilypond/-/blob/master/ly/turkish-makam.ly)
lists every makam with its tonic in a comment. With the wrong tonic you get the
wrong signature, and no warning.

**The library's musical terms and names are capitalised**, and names are case-sensitive:

| | Example |
| --- | --- |
| Usul, with a time signature | `\usul \AksakSemai 10/8` |
| Title text, upper / title case | `\UssakText` / `\UssakTextLC` |
| Section name | `\Hane "I." ""`, `\Hane "IV." \SenginSemaiText` |
| Drum pattern | `\HafifPattern`, or Cantemir's `\HafifCantemir` |

### Naming variables

How a name is written depends on what it stands for:

| Style | Used for | Examples |
| --- | --- | --- |
| `PascalCase` | Musical terms and names that the library provides | `\AksakSemai`, `\HafifPattern`, `\Hane`, `\UssakText` |
| `camelCase` | Technical helpers in the library, and everything a score defines | `\usul`, `\kudumStaff`; `haneThree`, `melodyForm` |
| `hyphens` | Functions and values written in Scheme | `split-greek` |

Some older helpers in the library, such as `\StaffOverrides` and `\MySkip`, don't follow this.

**In a score,** write `haneThree`, not `HaneThree`, `hanethree` or `hane-three`. Names can't have
digits, so write numbers out. Use the same words in every score:

| | Names |
| --- | --- |
| Sections | `haneOne`, `teslim`, `mulazime`, `aranagme`, `karar`, or `sectionOne` |
| Endings | `teslimFirstEnding`, `teslimSecondEnding` |
| Part of a song | Its first words: `birGoncaya` |
| The form of the whole piece: its sections in order, its barlines and its line breaks | `melodyForm`, `barlinesForm`, `breaksForm` |
| Words | `verseOne`, `verseTwo`, and `verseOneOttoman` for the same words in Ottoman letters |
| The poem under the music | `poem` |

Leave out what the score doesn't need, such as an empty verse.

A `\new Voice` has the same name as the variable in it, such as `"melodyForm"`.

### Header, barlines and questions

**The composer** goes in three fields of the `\header`. The name is also printed at the top of
every page after the first:

```lilypond
composername = \NeyzenAzizDede
composerdate = \NeyzenAzizDedeDATE
composerfield = \markup {\MuzikText \composername \composerdate}
```

**Whoever wrote the music down** goes in `scribe = "Adam Good"`, which prints "Transcription:
Adam Good" at the bottom left of the first page.

**Bar numbers** are printed at the start of each line by the library. Every full barline
starts a new number, and so does each first or second ending that has a barline before it.
In an usul of 16/4 or longer, dotted barlines start a new number too, so that every section can
be counted.

**The usul** is set with `\usul`, in place of `\time`: `\usul \DevriKebir 28/4`. The same usul
fits other note values, such as 14/2. `\usul` sets the beams, and draws the dotted barlines of
usuls that have them. They cancel accidentals, as a full barline does.

- To leave the dotted barlines out, put `\submeasureBarsOff` after `\usul`.
- If a piece divides its usul differently, write the groups in place of the name. Inner
  parentheses make the dotted barlines: `\usul #'((1 1 1) (1 1)) 5/4` has one after 3 beats.
- When a second ending replaces only the end of a cycle, put `\partial` before it, with its
  length, as in `tahir-buselik_pesrev_kemani-riza-efendi.ly`.

**Drum patterns** go on a staff of their own, and fit the last `\usul` above them in the file.
Cantemir's are printed as written. To continue the dotted barlines through the drum staff, add
`\submeasureBarsOn`, as in `beyati_pesrev_seyfettin-osmanoglu.ly`:

```lilypond
\new DrumStaff { \kudumStaff \submeasureBarsOn \HafifVelvele }
```

**Doubtful places** are marked with `\question` before the note, or before several in braces.
Begin with the place in the source, as `page.staff`:

```lilypond
\question "Source 2.8: the sign is faded, could be sharp" d4
\question "Source 1.2: faint marks could be a tie" { c8 c }
```

This prints nothing in the score, so it can stay until someone knows the answer. Then delete
`\question` and its text. To see the places highlighted, with a list of the questions at the end:

    bazel build //scores/instrumental:NAME_questions

The [score editor](editor/README.md) highlights them too. If a question isn't about a note,
such as a missing repeat sign, put it before the nearest one.

### Ottoman Turkish text

Lyrics in the Ottoman alphabet go in a line of their own, under the ones in Latin letters. The
poem under the music has both side by side. These commands set the font, its size and the
spacing:

```lilypond
\new Lyrics \with \OttomanLyrics \lyricsto "melodyForm" { بر غون جه يه }

\OttomanVerses {
  \OttomanVerse "Bir goncaya bir hâra nigâh eyledi bülbül" "بر غنجه يه بر خاره نگاه ايلدى بلبل"
}
```

For other text, every score can use the font, Dragomuse Rik'a, by name:

```lilypond
\markup \override #'(font-name . "Dragomuse Rika") "حاجى عارف بك"
```

To print the title in Ottoman Turkish under the subtitle, set
`subtitleOttoman = "بر غنجه يه بر خاره نگاه ايلدى بلبل"` in the `\header`.

The bold is `"Dragomuse Rika Bold"`. To see both: `bazel build //fonts/dragomuse-rika:example`.
The website uses the font too. Its score editor has only the regular one.

### Greek text

Greek text needs no commands. The library finds it and sets its font:

- **GFS Didot Classic** in the music, such as the lyrics, and in small print
- **GFS Solomos** in titles, subtitles and the poem under the music

Both are from the [Greek Font Society](https://greekfontsociety-gfs.gr/typefaces/19th_century),
and have no bold or italic. In GFS Solomos, ν looks like a Latin r. If a poem has verses that
aren't also under the notes, GFS Didot Classic is easier to sing from:

```lilypond
\markup \override #'(greek-font . "GFS DidotClassic") \column { … }
```

### Adding a name

Makams, forms, usuls, composers and poets are in `lib/names.toml`, one on each line, in
alphabetical order:

```toml
[makams]
Ussak = "Uşşak"

[people]
AhmetRasim = { name = "Ahmet Râsim Bey", born = "1864?", died = 1932 }
```

That makes the commands `\UssakText` (UŞŞAK), `\UssakTextLC` (Uşşak), `\AhmetRasim` and
`\AhmetRasimDATE`. The comments in the file explain the rest.

The commands are in `lib/makam-names.ily`, which `bazel build` updates by itself before it
starts (see `tools/bazel`). Without Bazel, such as in Frescobaldi, run this after changing
`names.toml`:

    tools/make_names.py

Either way, commit both files. Pull requests fail if they don't match. Updating needs
[uv](https://docs.astral.sh/uv/) or Python 3.11 or later.

### Formatting

To tidy the indentation, braces and trailing spaces of every score (needs
[uv](https://docs.astral.sh/uv/)):

    tools/format_scores.py

Add file names to format only those. Frescobaldi's own Format command does the same,
if it's set to indent by two spaces. Pull requests get a warning about scores that
need formatting, but can still be merged.

Where to break the lines of music is up to you. One bar per line makes mistakes
easiest to find; in a long usul, one phrase per line may read better.

## Automatic builds

GitHub Actions runs `bazel build //...` on every pull request and every push to `main`
(see `.github/workflows/scores.yml`).

- **Pull requests:** a comment links to the PDFs of new scores, with their open questions and a
  PDF that highlights them (see `\question` [above](#writing-a-score)). It also lists the pages of
  existing ones that look different, with a
  [before-and-after report](#seeing-what-changed). It's updated after every build. All the
  PDFs together are attached to the workflow run as `scores`.
- **`main`:** the PDFs are published to the website linked at the top.

New scores appear on the site automatically, with an image of their first line. The
makam, form, usul and composer menus are filled in from each score's `\header`:
`titleLC`, `formLC`, `usulname` and `composername`.

A score with a `collection` in its `\header` is also listed on that collection's own page,
such as `kereakoglow.html`, which the site's menu links to. To add a collection, add its name,
its title in Greek, an introduction and further reading to `COLLECTIONS` in
`site/make_index.py`.

### The usul page

`usul.html` shows and plays the drum patterns in `lib/usul-notation.ily`: correct a
pattern there, and the notation, timeline and sound all follow. To add an usul, write
its pattern like the others there, with `\usulPattern`, then add a line to `USULS` in
`site/usuls.py`. The build stops if a pattern doesn't fit its time signature.

Some usuls in the library aren't on the page:

- without a pattern yet: Ağır Zeybek, Darb-ı Fetîh, Devr-i Revân, Karşılama, Nim Fahte, Oynak,
  Tamzara and Zeybek
- with a pattern that has no syllables: Beste Devr-i Revân, Evsat, Fer, Nim Sakîl and Remel
- with a pattern that nobody has added to the page: Bileşik Sofyân, Çenber Ağır and Nim Berefşân

## Seeing what changed

A small edit to a score can move notes all over the page, and the source doesn't show
that. So every pull request gets a comment naming the PDFs that look different, with a
link to a report that lays the old and new pages on top of each other:

![Three staves with the changed bars highlighted in yellow, the old notes in red and the new ones in blue](docs/visual-comparison.png)

- **Red** is the old version, and **blue** is the new one.
- **Grey** is unchanged.
- **Yellow** marks the areas to look at.

Buttons at the top of the report switch between this view and the plain pages from
before and after. If more than one PDF changed, a list at the side links to each score,
with its A4 version next to it.

Notes that moved by less than about half a millimetre stay grey. If a PDF has only
shifts that small, the comment lists it under "Differences too small to show" and the
report leaves it out. To change the sensitivity, edit `TOLERANCE` in
`tools/compare_pdfs.py`. New and removed scores are named in the comment too, but not
shown.

To make the report yourself (needs [uv](https://docs.astral.sh/uv/)), keep a copy of
the website from before your change and compare:

    bazel build //:site && cp -RL bazel-bin/site /tmp/before
    # make your changes
    bazel build //:site && tools/compare_pdfs.py /tmp/before bazel-bin/site /tmp/changes.html

## Upgrading LilyPond

Bazel's LilyPond version is set by `rules_lilypond`, so move to a release with the
new version in `MODULE.bazel`. Then, with the new LilyPond also installed for its
`convert-ly`, commit your work and run:

    convert-ly -e lib/*.*ly scores/*/*.ly
    bazel build //...
    git diff

`convert-ly` updates old syntax and the `\version` lines, but it can't fix
everything. Read its "Not smart enough" messages, and look at the
[before-and-after report](#seeing-what-changed) on the pull request: some changes
alter the output without any warning.

## License

- **Scores:** the files in `scores/`, and the PDFs and images made from them, are under
  [CC BY-NC 4.0](https://creativecommons.org/licenses/by-nc/4.0/). You can share and
  adapt them for non-commercial purposes if you give credit. The full text is in
  [`LICENSE-SCORES`](LICENSE-SCORES).
- **The fonts** in `fonts/` are under the SIL Open Font License 1.1, which is in the folder of
  each. Those of the Greek Font Society are copies of the originals. Don't change them: the
  license reserves their names.
- **The photos** in `manuscripts/` are published with permission, and aren't under any of these
  licenses. See [`manuscripts/README.md`](manuscripts/README.md).
- **Everything else:** the shared library in `lib/`, the website and the build are under
  the [MIT license](LICENSE-CODE).

The license for the scores covers our engravings, not the music itself. Many of the
pieces are old enough to be in the public domain, but some are not, and their composers,
lyricists or publishers keep their rights. A score with its own copyright notice follows
that notice.

Every page has the license and the address of this repository in small print at the bottom
right. When a composer or another rights holder has their own terms, put their notice in the
score's `\header`. It's printed at the bottom left of every page, and the small print
then leaves the license out:

    copyright = "© 2014 Phaedon Ioannis Sinis. Free to download, print and perform with credit."

For two lines, see
[`kurdili-hicazkar_saz-semai_phaedon-sinis.ly`](scores/instrumental/kurdili-hicazkar_saz-semai_phaedon-sinis.ly).
