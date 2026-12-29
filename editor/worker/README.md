# Sending corrections from the website

A small function on [Cloudflare Workers](https://workers.cloudflare.com), at
<https://treasury-editor.phaedonsinis.workers.dev>. The editor on the website sends corrections
to it.

1. The reader signs in with GitHub. That only shows who they are, and gives us no access to
   their account.
2. The function checks the correction. Then our GitHub App, "LilyPond Modal Music Editor", puts
   it on a new branch here and opens a pull request, with the reader as the author of the commit.

## Pull requests

The editor also opens scores from the open pull requests here, but not from forks. `/pulls` lists
them, at most a minute old. A correction to one of those is committed to it, but only for the
people in [`.github/score-editors.txt`](../../.github/score-editors.txt). They don't need write
access here. The function reads that file from `main` each time, so a change to it needs no
deploying. If the file can't be read, nobody can add to pull requests.

The editor runs the LilyPond files of a pull request in the browser of whoever opens it. That's
why it leaves out forks, where anyone could put anything.

## What it accepts

It accepts changes to the notes, rests, lengths, ties, slurs and beams of scores, and the removal
of a `\question`. Nothing else. **Keep it that way:** a LilyPond file can hold a program, which runs when anyone
builds the score, and pull requests are built automatically. `onlyCorrections` in
`../source.mjs` checks this.

A reader can have five open corrections, and there can be 40 in all.

## Deploying

After a change to `worker.mjs`, `wrangler.toml` or `../source.mjs`:

    cd editor/worker
    npx wrangler@4 deploy

The first time, sign in before that, and add the two secrets after it. Both come from the
[app's settings](https://github.com/settings/apps) on GitHub:

    npx wrangler@4 login
    npx wrangler@4 deploy
    npx wrangler@4 secret put GITHUB_CLIENT_SECRET
    npx wrangler@4 secret put GITHUB_PRIVATE_KEY < ~/Downloads/NAME-OF-THE-KEY.private-key.pem

Then delete the file with the key. Never commit either of them. If one gets out, make a new one
in the app's settings, delete the old one there, and run its command again.

`npx wrangler@4 tail` shows what the function reports while it runs.

## Tests

    node --test editor/worker/worker.test.mjs
