# How it all fits together

Scores are text files in this repository. Every change to them is a pull request, which GitHub
builds and a person checks. Once it's merged, the website updates itself.

## From a musician to the website

```mermaid
%%{init: {"flowchart": {"wrappingWidth": 340, "rankSpacing": 32}}}%%
flowchart TB
    musician(["<b>Musicians</b><br/>find mistakes, bring scans"])
    engraver(["<b>Engravers</b><br/>write LilyPond"])

    issue["<b>Issue forms</b><br/>correction or<br/>transcription request"]
    agent["<b>AI agents</b><br/>transcribe-score<br/>correct-score"]
    editor["<b>Score editor</b><br/>on the website, with<br/>LilyPond in the browser"]
    worker["<b>Editor service</b><br/>Cloudflare Worker,<br/>GitHub sign-in"]
    local["<b>Own computer</b><br/>Bazel or Frescobaldi"]

    pr["<b>Pull request</b>"]
    ci["<b>GitHub Actions</b><br/>checks, builds every score,<br/>compares old and new pages"]
    review{{"<b>A person checks the music</b><br/>and merges"}}
    main[("<b>main</b><br/>scores, library, website code")]
    site["<b>Website</b> on GitHub Pages<br/>PDFs, search menus, usul player, editor"]

    musician --> issue
    musician --> editor
    engraver --> local
    issue -->|"Phaedon or a<br/>collaborator starts"| agent
    editor --> worker
    agent --> pr
    worker --> pr
    local --> pr
    pr --> ci
    ci -->|"comment: new PDFs, open questions,<br/>before-and-after report"| review
    review -->|"more corrections"| pr
    review -->|merge| main
    main -->|"GitHub Actions builds<br/>and publishes"| site

    classDef person fill:#fde9c8,stroke:#b7791f,color:#3b2a06
    classDef tool fill:#dbeafe,stroke:#2f6db5,color:#0f2c4d
    classDef github fill:#e5e7eb,stroke:#6b7280,color:#1f2937
    classDef result fill:#d9f2df,stroke:#2f855a,color:#123d25
    class musician,engraver,review person
    class agent,editor,worker,local tool
    class issue,pr,ci,main github
    class site result
```

## What the build does

`bazel build //...` makes everything from the source files. It is the same command on your
computer and on GitHub.

```mermaid
%%{init: {"flowchart": {"wrappingWidth": 340, "rankSpacing": 32}}}%%
flowchart LR
    subgraph sources["Source files"]
        names["<b>lib/names.toml</b><br/>makams, usuls, composers"]
        lib["<b>lib/*.ily</b><br/>usuls, notation, page layout"]
        fonts["<b>fonts/</b><br/>Ottoman Turkish and Greek"]
        scores["<b>scores/**/*.ly</b><br/>one file per piece"]
        page["<b>site/</b> and <b>editor/</b><br/>pages, scripts, styles"]
    end

    subgraph downloads["Downloaded by Bazel"]
        lilypond["<b>LilyPond</b><br/>with turkish-makam.ly"]
        wasm["<b>LilyPond for the browser</b><br/>our fork, and pdf.js"]
    end

    engrave["<b>Engrave</b><br/>any warning stops the build"]
    tests["<b>Usul tests</b>"]
    assemble["<b>Assemble the website</b><br/>checks file names<br/>against headers"]

    pdfs["<b>PDFs</b><br/>US Letter and A4"]
    images["<b>Images</b><br/>first lines, usul patterns"]
    site["<b>bazel-bin/site</b><br/>index, usul page,<br/>PDFs, editor"]

    names -->|make_names.py| lib
    lib --> engrave
    fonts --> engrave
    scores --> engrave
    lilypond --> engrave
    lib --> tests
    engrave --> pdfs --> assemble
    engrave --> images --> assemble
    page --> assemble
    wasm --> assemble
    assemble --> site

    classDef source fill:#e5e7eb,stroke:#6b7280,color:#1f2937
    classDef tool fill:#dbeafe,stroke:#2f6db5,color:#0f2c4d
    classDef result fill:#d9f2df,stroke:#2f855a,color:#123d25
    class names,lib,fonts,scores,page source
    class lilypond,wasm,engrave,tests,assemble tool
    class pdfs,images,site result
```

The editor also gets its own copy of `scores/`, `lib/` and `fonts/`, so that it can redraw a
score in the browser.

## Scores in Byzantine notation

Some makam music was printed in Byzantine notation, in books such as *Pandora* (1846). These pieces
come here in two phases, each with its own instructions for an AI agent and its own pull request.

1. **Copy the signs** exactly as printed, without deciding what they mean.
2. **Read them as makam music** and write a LilyPond score like the others.

Each sign only says how far to move from the note before, so one wrong sign moves everything after
it. Keeping the phases apart shows whether a mistake was made in copying the page or in
understanding it.

```mermaid
%%{init: {"flowchart": {"wrappingWidth": 340, "rankSpacing": 32}}}%%
flowchart TB
    scan(["<b>Scan of the book</b><br/>stays out of the repository"])
    copy["<b>Phase 1: copy the signs</b><br/>transcribe-byzantine agent"]
    txt["<b>neumes/NAME.txt</b><br/>the reading, which people<br/>can check and correct"]
    check["<b>byzantine.py</b><br/>compares the melody with the<br/>note names in the book"]
    byzx["<b>neumes/NAME.byzx</b><br/>for the Neanes editor"]
    convert["<b>Phase 2: read them as makam music</b><br/>byzantine-to-lilypond agent, from a<br/>draft by neumes_to_lilypond.py"]
    places["<b>read_source.py --neumes</b><br/>finds each sign on the scan"]
    ly["<b>scores/**/NAME.ly</b><br/>the score in staff notation"]
    staves["<b>NAME.staves.json</b><br/>where the signs are,<br/>without the scan itself"]
    site["<b>Website</b><br/>PDFs in both notations, and an editor<br/>that shows the sign of each note"]

    scan --> copy --> txt
    txt --> check --> byzx
    check -->|"mismatch: look<br/>at the page again"| copy
    txt --> convert --> ly
    txt --> places --> staves
    scan --> places
    byzx -->|"Bazel prints it<br/>with Neanes"| site
    ly -->|"Bazel engraves it<br/>with LilyPond"| site
    staves --> site

    classDef source fill:#e5e7eb,stroke:#6b7280,color:#1f2937
    classDef tool fill:#dbeafe,stroke:#2f6db5,color:#0f2c4d
    classDef result fill:#d9f2df,stroke:#2f855a,color:#123d25
    class scan,txt,byzx,ly,staves source
    class copy,check,convert,places tool
    class site result
```

- **The book checks the copy.** It prints the name of the note here and there (a *martyria*). If the
  signs lead to another note, something before it was misread. The beats must fit the usul too.
- **The Neanes file keeps what is printed,** also where the book is wrong. Changes that only the
  LilyPond score needs are in braces in the `.txt`.
- **A person who knows the makam checks the accidentals.** The signs don't give their exact size, so
  they are the agent's reading. Doubtful places are marked with `\question`.
- **In the score editor,** choosing a note shows its sign in our own Byzantine score. Readers who
  have the book's PDF can open it, to see the sign there too.

### How the editor finds the exact sign

For a source in staff notation, the editor only knows where each staff begins and ends. It assumes
that the notes between are equally far apart, so the place it shows is an estimate. For Byzantine
notation it shows the sign itself, because of phase 1:

1. **Every sign is already listed, in order.** The LilyPond score is made from that list, so we know
   how many notes each sign stands for. Matching notes to signs is counting, not measuring.
2. **We know what to look for on the scan.** Neanes prints the same signs, with the same lines as
   the book. `read_source.py` looks for the shape of each printed sign on that line of the scan, in
   order, and lets only the spaces between them change. A sign that looks too little like the print
   is listed, for a person to check.
3. **Our own PDF needs no searching.** Its signs are characters, so the PDF itself says where each
   one is.

If a correction adds or removes notes, the count for that line no longer fits. A test then stops the
build on GitHub, until someone marks where the line goes on.

Staff notation has no such list: those scores go from the scan straight to LilyPond, without a copy
of what is printed where.

The first piece made this way is the
[Râst-ı Cedîd beste](../scores/vocal/rast-i-cedid_beste_ismail-dede-efendi_navek-i-gamzen.ly) by
İsmâil Dede Efendi, from its [copy of *Pandora*](../neumes/rast-i-cedid_beste_ismail-dede-efendi_navek-i-gamzen.txt).

## Where to read more

| Part | Read |
| --- | --- |
| Scores, library, build, before-and-after report | [`README.md`](../README.md) |
| Ways to contribute | [`CONTRIBUTING.md`](../CONTRIBUTING.md) |
| Score editor and its service | [`editor/README.md`](../editor/README.md), [`editor/worker/README.md`](../editor/worker/README.md) |
| AI agents | [`.github/agents/`](../.github/agents) |
| Byzantine notation | [`transcribe-byzantine`](../.github/agents/transcribe-byzantine.agent.md), then [`byzantine-to-lilypond`](../.github/agents/byzantine-to-lilypond.agent.md) |
| Automatic builds | [`.github/workflows/scores.yml`](../.github/workflows/scores.yml) |
| Manuscript photos | [`manuscripts/README.md`](../manuscripts/README.md) |
