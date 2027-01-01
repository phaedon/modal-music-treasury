#!/bin/sh
# Downloads LilyPond and pdf.js for the browser into editor/vendor, which isn't committed.
set -eu
cd "$(dirname "$0")"
commit=0d3511f9e3c51a455cf5edb69f684b64ecd6c7ac
release=https://github.com/phaedon/lilypond-wasm/releases/download/0.3.1

rm -rf vendor
mkdir -p vendor/dist
curl -fsSL "https://codeload.github.com/phaedon/lilypond-wasm/tar.gz/$commit" |
  tar xz -C vendor --strip-components 1 "lilypond-wasm-$commit/src" "lilypond-wasm-$commit/LICENSE" \
    "lilypond-wasm-$commit/licenses"
for file in lilypond.mjs lilypond.wasm runtime.data.bin; do
  curl -fsSL -o "vendor/dist/$file" "$release/$file"
done
shasum -a 256 -c <<SUMS
6415f64d04e05d8deef1644dcfe9d4968b3b452ac4b340ebd06da31e8295a961  vendor/dist/lilypond.mjs
66b4a630cfd536eb7e6b921f889c6b2ec7a9cdaada07260db787c8a0f2ed406d  vendor/dist/lilypond.wasm
513c83e0e6d8b83dfce494d37b7ef59c63d9241202df0b83b1eb93c013eb089b  vendor/dist/runtime.data.bin
SUMS

# pdf.js opens PDFs of sources.
curl -fsSL -o vendor/pdfjs.tgz https://registry.npmjs.org/pdfjs-dist/-/pdfjs-dist-6.5.438.tgz
echo "7461aefcd27c4ef0dd76f9ca5760f09466eb6b3f934432670c12132e7b3d6faa  vendor/pdfjs.tgz" | shasum -a 256 -c
mkdir vendor/pdfjs
tar xzf vendor/pdfjs.tgz -C vendor/pdfjs --strip-components 1 \
  package/LICENSE package/wasm package/legacy/build/pdf.min.mjs package/legacy/build/pdf.worker.min.mjs
rm vendor/pdfjs.tgz
