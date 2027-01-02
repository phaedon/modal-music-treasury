# Score editor prototype

Click a note in the browser, move it with the arrow keys, and choose its accidental. To add,
remove or change notes and rests, shift-click to select some, press Enter and type. The note
moves at once, and LilyPond, which also runs in the browser, redraws the page.

If the score has open questions, marked with `\question`, they are highlighted, and listed beside
it. "Answered" removes a question from the source.

## On the website

`bazel build //:site` puts the editor in `editor/`, with LilyPond and a copy of the scores and
`lib/`. Readers sign in with GitHub to send a correction, which becomes a pull request. A small
function does that: see [`worker/`](worker/README.md). Each score on the website has an
"Edit" button that opens it in the editor.

Under "Version" are also the open pull requests that have scores. The people in
[`.github/score-editors.txt`](../.github/score-editors.txt) can add corrections to those.

## The source beside the score

For a score with `\sourceStaff` marks, a strip under the page shows the staff of the source that the
note under the mouse, or the selected one, comes from. Where the staves are is in
`NAME.staves.json`, next to the score, with a link to the source. In staff notation, where the note is on
the staff is an estimate. In Byzantine notation that file also says where each sign is, and how many
notes it has, so the strip shows the note's own sign. A test checks those numbers against the score.

For a source in [`manuscripts/`](../manuscripts/README.md), the editor shows our photos. Other
sources aren't in this repository, because we may not be allowed to share them. So the editor says
where to download the PDF, and "Open PDF" shows it. [pdf.js](https://mozilla.github.io/pdf.js/)
reads it in the browser, which keeps it for the next time. It isn't sent anywhere.

If the score was made from a file in `neumes/`, a second strip shows the same signs in our own score in
Byzantine notation. That needs no source, so everyone sees it. The editor finds the signs in the PDF that
the website has, in the same order as in `NAME.staves.json`. For a pull request that changes the
neumes, it says that the PDF is from another version, and a new piece only has one once it's merged.
`serve.py` prints that PDF with Bazel, from the files that are checked out.

Readers can close either strip, and the browser remembers that. The strips always have the height of their
highest staff, so that they never grow over the note under the mouse.

To add the marks to another score, you need
[uv](https://docs.astral.sh/uv/getting-started/installation/):

1. `tools/read_source.py SOURCE.pdf scores/FOLDER/NAME.ly` finds the staves, writes
   `NAME.staves.json` and makes numbered images of the pages. Instead of a PDF, you can give it
   photos in `manuscripts/`, such as `manuscripts/kereakoglow/book1/24.jpg`.
   For Byzantine notation, add `--neumes`.
2. Look at those images, and use their numbers in the marks, as described in
   `lib/source-staves.ily`.
3. Correct the left and right of each staff in `NAME.staves.json`. Left is its first note or rest,
   after any clef, key signature, time signature or repeat sign. Right is its last note or rest,
   before any empty bar. If the source is read from right to left, like Ali Ufkî’s, add
   `"direction": "rtl"` to the file. Left and right stay as they are on the page, so right is then
   the first note.
4. Run the script again. Now the images also show, in blue, where the editor will look for each
   note. The first and last line of every staff must be on its first and last note. Those between
   are only estimates, but if they drift far away, a note or a mark is probably missing.
5. If the score was read from Byzantine notation and has its signs in `neumes/NAME.txt`, that second run
   also finds each sign on the scan. Check them in `signs-*.webp`. The editor then uses those places,
   not the blue lines.
6. Commit both files. `python3 editor/serve.py --here` shows the last commit on your computer, under
   the name of its branch, and sends nothing to GitHub.

## On your own computer

Here the button "Create pull request" pushes the correction to a new branch and opens a pull
request from your account, with the GitHub login of the `gh` command.

    editor/fetch-engine.sh          # once: about 35 MB, into editor/vendor
    python3 editor/serve.py         # then open http://localhost:8137/editor/index.html
    node --test editor/source.test.mjs
    bazel build //:site && node --test editor/site.test.mjs    # the PDFs in Byzantine notation

Choose a score from the menu. Changes stay until you close or reload the page.

The scores and `lib/` come from GitHub, not from the files on your computer. Under "Version",
choose `main` or an open pull request that changes a score or its `.staves.json`. For a pull request,
the button adds your correction to it as a commit.

## Files

`source.mjs` changes the source, `settings.ily` links notes and rests on the page to it, and `app.mjs`
is the page. `serve.py` serves it here, and `make_site.py` writes it for the website. LilyPond comes from [our fork](https://github.com/phaedon/lilypond-wasm) of
[goodgriefgnome/lilypond-wasm](https://github.com/goodgriefgnome/lilypond-wasm).

## License

The files here are under the [MIT license](../LICENSE-CODE), like the rest of the code in this
repository. LilyPond is under the GPL-3.0, and `fetch-engine.sh` downloads its license and
those of its libraries into `vendor/`. Anyone who publishes the editor together with LilyPond
has to follow the GPL-3.0 for the two as a whole: include those licenses, and offer the source
of the same version of LilyPond and its libraries. The scores, `lib/` and the rest of the
website keep their own licenses.
