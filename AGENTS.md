# Notes for coding agents

Read `README.md` first: it covers the layout, file names, how scores are written, and
the build.

- **To transcribe a PDF or scan into a score,** follow every step of
  `.github/agents/transcribe-score.agent.md`.
- **To transcribe a score in Byzantine notation,** follow every step of
  `.github/agents/transcribe-byzantine.agent.md`. It makes a Neanes file, not LilyPond.
- **To turn a score in Byzantine notation into LilyPond,** follow every step of
  `.github/agents/byzantine-to-lilypond.agent.md`.
- **To correct a score** from a list or a comment, also in a pull request that you opened
  yourself, follow every step of `.github/agents/correct-score.agent.md`.
- Build with `bazel build //...`. LilyPond warnings are errors: fix the cause, never
  the check.
- `lib/usul-tests.ly` tests every usul in that build. If one of its tests fails, fix the usul,
  not the test.
- Run `tools/format_scores.py` on any score you change.
- The key signature doesn't change note names. Each note carries its own accidental, and
  `fb` is F *sharp* bakiye.
- Every score uses `lib/`, so a change there can alter all of them.
- This repository is public. Don't commit source scans, except to a collection in `manuscripts/`
  that we have permission to publish. Never change the ones there.
- Don't add playback of the scores' melodies. The sound on the usul page is fine.
