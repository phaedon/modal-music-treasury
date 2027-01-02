// bazel build //:site && node --test editor/site.test.mjs
import assert from 'node:assert/strict'
import { existsSync, readFileSync } from 'node:fs'
import { test } from 'node:test'
import { readPrintedSigns } from './source.mjs'

const site = new URL('../bazel-bin/site/', import.meta.url)
const read = (path) => readFileSync(new URL(path, site))

test('every score in Byzantine notation has the signs that the editor looks for', async () => {
  const pdfjs = await import(new URL('editor/vendor/pdfjs/legacy/build/pdf.min.mjs', site))
  pdfjs.GlobalWorkerOptions.workerSrc = new URL('editor/vendor/pdfjs/legacy/build/pdf.worker.min.mjs', site).href
  const { commit, scores } = JSON.parse(read('editor/scores.json'))
  for (const name of Object.keys(JSON.parse(read('editor/neumes.json')))) {
    const score = scores.find(({ path }) => path.endsWith(`/${name}.ly`))
    const places = score && `editor/at/${commit}/scores/${score.path.replace('.ly', '.staves.json')}`
    if (!places || !existsSync(new URL(places, site))) continue
    const { signs } = JSON.parse(read(places))
    if (!signs) continue
    const pdf = await pdfjs.getDocument({ data: new Uint8Array(read(`neumes/${name}.pdf`)), verbosity: 0 }).promise
    const printed = await readPrintedSigns(pdf, pdfjs.OPS)
    assert.equal(printed.length, Object.values(signs).flat().length, `${name}: neumes/${name}.pdf and its .staves.json`)
  }
})
