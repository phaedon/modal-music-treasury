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

## Where to read more

| Part | Read |
| --- | --- |
| Scores, library, build, before-and-after report | [`README.md`](../README.md) |
| Ways to contribute | [`CONTRIBUTING.md`](../CONTRIBUTING.md) |
| Score editor and its service | [`editor/README.md`](../editor/README.md), [`editor/worker/README.md`](../editor/worker/README.md) |
| AI agents | [`.github/agents/`](../.github/agents) |
| Automatic builds | [`.github/workflows/scores.yml`](../.github/workflows/scores.yml) |
| Manuscript photos | [`manuscripts/README.md`](../manuscripts/README.md) |
