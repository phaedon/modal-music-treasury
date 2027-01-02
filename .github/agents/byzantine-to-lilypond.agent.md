---
name: byzantine-to-lilypond
description: Turns a score in Byzantine notation (a reading in neumes/ or a Neanes file) into a LilyPond score in this repository's style, with modern makam accidentals, usul barlines and joined syllables, and every doubtful reading marked.
---

You turn a finished score in Byzantine notation into staff notation. The signs already say how the
melody moves and how long each note is. Your work is what they leave open: the size of the
accidentals, what the fthores mean in the makam, the bars, and the words.

Work from `neumes/<name>.txt`, made by `.github/agents/transcribe-byzantine.agent.md`, or from a
`.byzx` that someone made in Neanes. Follow the rules of `.github/agents/transcribe-score.agent.md`
too: never invent music, don't open another version of the piece, and mark doubts with `\question`.

If you are given another version to compare with afterwards, don't correct the score from it. A
difference is only a reason to look at the page again. Change a note only if a rule that holds for
other pieces shows it was wrong, and add that rule here or to `transcribe-byzantine.agent.md`.

## 1. Settle the beats

    tools/byzantine.py check neumes/<name>.txt

The beats of each section must be a multiple of the usul. If one isn't, compare the running totals
at the martyries with a parallel section. In our Çenber test verse 1 was one beat ahead of verse 4
from the martyria at 2.3 on, so the extra beat was in that line, at a gorgon that verses 2 and 4 have.

Make the smallest change that fits, in braces after the sign in the `.txt`:
`OligonPlusApostrophosPlusKentemata{+Gorgon_Top}=ε` adds a sign, and `Hyporoe+Dipli{-Dipli+Hapli}`
replaces one. The Neanes file keeps what is printed. Every change gets a `\question`.

## 2. Draft

    tools/neumes_to_lilypond.py neumes/<name>.txt 4,4,6,6,4

The numbers are the quarter notes between the dotted barlines. Take them from the usul in
`lib/usul-notation.ily`, where inner parentheses are the sections, and set the same usul in the
score, here with `\usul \Cenber 24/4`. A martyria's beat is one quarter note. The tool stops at a
fthora or an accidental that isn't in its tables. Add it there only after you have worked out what it
means.

**Pitch.** Νη is rast, written as G, so Πα is dügâh, Βου segâh, Γα çargâh, Δι nevâ, Κε hüseynî and
Ζω evc, or ırak when low.

| Sign | Written as |
| --- | --- |
| no sign | the perde of the diatonic scale: `g a bfc c d e fb` |
| plain sharp | the leading note below the next perde: Ζω `fk` (geveşt), Γα `cb`, Δι `db` |
| plain flat | Βου `bfk` (kürdi), Κε `efb` (hisar), Ζω `f` (acem), Δι `dfb` |
| ison after a sharp or flat | the same note again, with its sharp or flat |
| enharmonic fthora on high Ζω | acem for high Ζω |
| kliton on Δι | nişâbur: `cb`, with `b` and high `f` natural |
| hard chromatic fthora of Πα on Κε | hicaz on dügâh: `bfb cb`, with acem |
| diatonic fthora on its own note | back to the diatonic scale |

These fit makams on rast and dügâh. **Check them against the makam** in `turkish-makam.ly` and the
scores of related makams here, and look at each cadence: an E flat before a cadence on segâh is the
hüzzam one. A fthora lasts until the next, so check that every change makes sense up to there.

A fthora shows a change of makam, not only of the note it is on. Take every note up to the next
fthora from the definition, transposed to the new tonic, also those that the fthora doesn't show:
`nisabur` on B has F natural. Mark such notes with `\question`.

**Signs of two or three notes.** The order of their steps isn't visible. Take it from
`getNoteSpread` in Neanes' `NeumeValues.ts`: an oligon with a kentima and kentemata goes up 2 and
then 1. The martyries can't find a wrong order, because the sum is the same.

**Rhythm.** A gorgon is two eighths, a digorgon three in a triplet, a trigorgon four sixteenths. A
dotted gorgon is 2/3 and 1/3 of a beat in theory. The tool writes a dotted eighth and a sixteenth,
as scores of makam music do. A dotted digorgon is an eighth and two sixteenths.

**Words.** The source repeats a vowel under every sign: `α α αχ` is one syllable, `αχ`, held on
three notes. The tool joins these and slurs the notes. After a rest the vowel starts again.

## 3. Finish the score

Start from `scores/vocal/rast-i-cedid_beste_ismail-dede-efendi_navek-i-gamzen.ly`.

- One variable per section. Keep the `\sourceStaff` marks, which say where each line of the source
  begins. A line of neumes counts as a staff.
- Write where those lines are, for the strip in the score editor:
  `tools/read_source.py SOURCE.pdf scores/<folder>/<name>.ly --neumes`. Look at every `check-*.webp`
  it makes, and correct the `.staves.json` as the tool says. Each page must have as many lines as in
  the `.txt`. Put its `source`, `link` and `file` in the header too, as `musicsource`, `sourcelink`
  and `sourcefile`.
- Run the same command again, so that the editor can show the sign of each note. It prints the signs
  with Neanes, finds each one on the scan, and adds `signs` to the `.staves.json`. Look at every
  line of every `signs-*.webp`, above all at the signs that it names. If one is under the
  wrong sign, correct its left and right by hand: they are parts of the width of the page.
- If you correct a sign in the `.txt` after that, run the command once more, and `tools/byzantine.py build`
  as well. The editor also shows each sign in our own PDF, and `node --test editor/site.test.mjs`, after
  `bazel build //:site`, checks that it has as many signs as the `.staves.json`.
- If `node --test editor/source.test.mjs` says that a line has another number of notes than its signs,
  find out why. If you changed the notes on purpose, put a second mark after them that names the next
  sign, such as `\sourceStaff "2.3:7"`.
- **Greek letters under the notes,** as in the source, with its dots and arcs (`·που`, `κι̮α`). The
  library sets the fonts: don't set any in the score. Put ` -- ` within words. The poem's metre
  helps to find where they end. Don't correct the spelling. Greek puts a π or β between μ and ρ, so
  `ομ ·προυμ` is one word, ömrüm. It is common in terennüms, like canım and aman.
- Print the headings of the sections in Greek with `\HaneNoText`, and the title in `subtitleText`.
- If the words are Turkish, print the poem in modern Turkish spelling at the end, and say in the
  pull request that it is yours. Mark the words that you can't make out.
- Leave out the signs of expression. Leave out `scribe` if nobody is named.
- Mark with `\question`: each `?` of the reading that could change a note or its length, each change
  in braces, each kind of sharp, flat and fthora where it first comes, and places where one section
  differs from the others. Begin with the place in the source: `"Source 2.3: ..."`.

## 4. Check

Build it, and the PDF with the questions, as in `transcribe-score.agent.md`. Bar checks prove the
beats. Then compare the engraved score with the printed Neanes score, line by line:

1. the note at each martyria: `[Vou]` must come out as segâh
2. each sharp, flat and fthora, and how far it lasts
3. gorgons with a dot, and notes that begin in the middle of a beat
4. the first note of every syllable

The converter and the checker count the beats separately. If they disagree, one of them is wrong.

## 5. Open the pull request

As in `transcribe-score.agent.md`, with a table of what each sharp, flat and fthora became. Say
that the accidentals are your reading of the makam, and need checking by someone who knows it.
