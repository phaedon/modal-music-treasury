import {
  ACCIDENTALS,
  changedLines,
  describeChanges,
  hasLyrics,
  isRest,
  moveNote,
  placeOnStaff,
  readNotes,
  readPassage,
  readQuestions,
  readPrintedSigns,
  readSourceStaves,
  removeQuestion,
  replacePassage,
  setAccidental,
} from './source.mjs'
import { createReusableCompiler } from './vendor/src/index.mjs'

const FIRST_SCORE = 'instrumental/ussak_saz-semai_neyzen-aziz-dede.ly'
const POINTS_PER_MM = 72 / 25.4

const $ = (id) => document.getElementById(id)
const compiler = createReusableCompiler()

const drafts = new Map() // the scores opened earlier, with their changes
// { branch, commit, changed, scores }, and for a pull request { number, title, url }. On the website also
// the `service` that takes corrections and the address of its `photos` or, for a pull request, of all its `files`.
let version
let current // the path of the score on the page
let openings = 0 // how many times a score has been opened
let original
let library // the files and fonts for LilyPond, from loadLibrary
// `places` are the offsets of the notes and rests on the page. The selection goes from `anchor` to
// `selected`, in either direction.
let state
let undos = []
let heads = [] // the note heads and rests on the page: { place, elements, accidentals, space, when }
let keys = [] // key signatures, in order: { when, names }
let asked = [] // for each question in the source: its { order, bars } on the page, if known
// Where the staves are in the source of this score, if we know: what is in its .staves.json. `image` gives
// the address of a page's image, if this server has them or the reader opened the PDF.
let scan
let pointed // the note under the mouse, which the source shows instead of the selection
let engraving = false
let engraved // the text of the page that LilyPond drew last
let running // stops LilyPond

/** A file as it is now, and not a copy that the browser kept, unless `cache` allows that. */
const fetchFile = async (path, cache = 'no-cache') => {
  const response = await fetch(path, { cache })
  if (!response.ok) {
    const { problem } = await response.json().catch(() => ({}))
    throw new Error(problem ?? `${path}: ${response.status}`)
  }
  return response
}
const get = async (path, cache) => (await fetchFile(path, cache)).text()

/** A file from the commit of a version. It never changes, so the browser may keep it. */
const addressAt = ({ files, commit }, path) => (files ? files + path : `at/${commit}/${path}`)
const getAt = (version, path) => get(addressAt(version, path), 'default')

/** The library files that scores include, and the fonts that they add, from the same commit as the scores. */
async function loadLibrary(from) {
  const main = 'lib/makam-includes.ily'
  const source = await getAt(from, main)
  const names = [...source.matchAll(/^\\include "([^"]+)"/gm)]
    .map((m) => m[1])
    .filter((name) => name !== 'turkish-makam.ly') // ships with LilyPond
  const parts = await Promise.all(names.map(async (n) => [`lib/${n}`, await getAt(from, `lib/${n}`)]))
  const fontNames = parts.flatMap(([, text]) =>
    [...text.matchAll(/^[^%\n]*"(fonts\/[^"]+\.[ot]tf)"/gm)].map((m) => m[1]),
  )
  const fonts = await Promise.all(
    fontNames.map(async (name) => {
      const response = await fetchFile(addressAt(from, name), 'default')
      return [name, new Uint8Array(await response.arrayBuffer())]
    }),
  )
  return {
    files: Object.fromEntries([
      [main, source],
      ...parts,
      // lib/fonts.ily looks for them in the folders that LilyPond searches.
      ...fonts.map(([name, font]) => [`search/${name}`, font]),
      ['editor-settings.ily', await get('settings.ily')],
    ]),
    includePaths: fonts.length ? ['search'] : [],
    // In the browser, LilyPond can't add fonts while it runs, as lib/fonts.ily does.
    fonts: Object.fromEntries(fonts),
  }
}

/** What settings.ily wrote to the log. */
function readLog(logs, text) {
  const lines = [0]
  for (let i = text.indexOf('\n'); i >= 0; i = text.indexOf('\n', i + 1)) lines.push(i + 1)
  const notes = new Map()
  const signatures = []
  const questions = []
  for (const log of logs) {
    const [tag, kind, ...rest] = log.trim().split(' ')
    if (tag !== '@editor') continue
    if (kind === 'question')
      questions[Number(rest[0])] = { order: questions.filter(Boolean).length, bars: rest.slice(1) }
    if (kind === 'key') signatures.push({ when: Number(rest[0]), names: rest.slice(1) })
    if ((kind === 'note' || kind === 'rest') && rest[5].endsWith('/score.ly')) {
      const [index, line, column, when, space] = rest.map(Number)
      const place = lines[line - 1] + column
      if (kind === 'rest' && !isRest(text, place)) continue // such as d4\rest
      notes.set(index, { place, when, space: space * POINTS_PER_MM, elements: [], accidentals: [] })
    }
  }
  return { notes, questions, signatures: signatures.sort((a, b) => a.when - b.when) }
}

/** Put the pages on screen, and find the note heads and rests by their colors. See settings.ily. */
function showPages(output, notes) {
  const names = Object.keys(output)
    .filter((name) => name.endsWith('.svg'))
    .sort((a, b) => a.localeCompare(b, 'en', { numeric: true }))
  const pages = names.map((name, page) => {
    // Glyphs have the same ids on every page, but all pages are in one document.
    const svg = new TextDecoder()
      .decode(output[name])
      .replace(/(id="|href="#|url\(#)/g, `$1p${page}-`)
    const root = new DOMParser().parseFromString(svg, 'image/svg+xml').documentElement
    for (const group of root.querySelectorAll('g[fill], path[fill]')) {
      const color = group.getAttribute('fill').match(/^rgb\(([\d.]+)%, ([\d.]+)%, ([\d.]+)%\)$/)
      if (!color) continue
      const [red, green, blue] = color.slice(1).map((c) => Math.round(c * 2.55))
      if (blue < 16 || blue > 31 || red > 31 || green > 31) continue
      const note = notes.get(red + (green << 5) + (((blue - 16) >> 1) << 10))
      if (!note) continue
      group.setAttribute('fill', '#000')
      note[blue & 1 ? 'accidentals' : 'elements'].push(group)
    }
    return root
  })
  $('pages').replaceChildren(...pages)
  return [...notes.values()].filter((note) => note.elements.length)
}

/** Engrave the latest text. Edits made in the meantime start it again. */
async function engrave() {
  if (engraving) return
  engraving = true
  try {
    for (let done = false; !done; ) {
      const { text } = state
      const opening = openings
      const stale = () => text !== state.text || opening !== openings
      const start = performance.now()
      $('status').textContent = 'Engraving…'
      try {
        const { files: output, logs } = await compiler.compile(text, {
          signal: (running = new AbortController()).signal,
          ...library,
          includeSettings: 'editor-settings.ily',
          backend: 'cairo',
        })
        if (stale()) continue
        const { notes, questions, signatures } = readLog(logs, text)
        heads = showPages(output, notes)
        keys = signatures
        asked = questions
        engraved = text
        state.places = [...new Set(heads.map((head) => head.place))]
        $('problem').hidden = true
        showQuestions()
        $('status').textContent = `Engraved in ${((performance.now() - start) / 1000).toFixed(1)} s`
        showSelection()
      } catch (error) {
        if (stale()) continue
        $('problem').hidden = false
        $('problem').querySelector('pre').textContent = String(error.message ?? error)
        $('status').textContent = 'Couldn’t engrave this version'
      }
      done = true
    }
  } finally {
    engraving = false
  }
}

const range = () => [
  Math.min(state.anchor, state.selected),
  Math.max(state.anchor, state.selected),
]

/** The selected note, if there is only one. */
const selectedNote = () =>
  state.anchor === state.selected
    ? readNotes(state.text, state.places).find((note) => note.offset === state.selected)
    : undefined

const counted = (count, name) => (count ? `${count} ${name}${count === 1 ? '' : 's'}` : '')

function showSelection() {
  const [first, last] = range()
  for (const head of heads)
    for (const element of head.elements)
      element.classList.toggle('selected', head.place >= first && head.place <= last)
  const note = state.selected === undefined ? undefined : selectedNote()
  showSource()
  showAccidentals(note)
  for (const button of document.querySelectorAll('[data-key]'))
    button.disabled = state.selected === undefined || (/Up|Down/.test(button.dataset.key) && !note)
  const chosen = state.places.filter((place) => place >= first && place <= last)
  const rests = chosen.filter((place) => isRest(state.text, place)).length
  const line = `line ${state.text.slice(0, state.selected).split('\n').length}`
  $('selected').textContent = !note
    ? chosen.length > 1
      ? `Selected: ${[counted(chosen.length - rests, 'note'), counted(rests, 'rest')].filter(Boolean).join(' and ')}`
      : rests
        ? `Selected: rest, ${line}`
        : ''
    : note.step === undefined
      ? `Selected: ${note.name}. This prototype can’t move it.`
      : `Selected: ${note.name}, ${line}`
}

/**
 * Show the staves of the source that the selected notes, or the one under the mouse, come from. Where
 * on a staff they are is only an estimate, unless the places of its signs are known. Then also show
 * those signs in our own score in Byzantine notation, which doesn't need the source.
 */
function showSource() {
  const [first, last] = pointed === undefined ? range() : [pointed, pointed]
  $('source').hidden = !scan
  if (!scan) return
  for (const head of heads)
    for (const element of head.elements) element.classList.toggle('pointed', head.place === pointed)
  const found = new Map() // by staff: from where to where on the page the notes are
  const signs = new Map() // by staff: the numbers of the first and last sign
  for (const [place, { staff, along, span, sign }] of readSourceStaves(state.text, state.places, scan.signs)) {
    if (!(place >= first && place <= last)) continue // also if nothing is selected
    const [x] = placeOnStaff(scan.staves[staff] ?? [0, 0, 1], [along, along], scan.direction)
    const [west, east] = span ? [span[0] - 0.004, span[1] + 0.004] : [x - 0.03, x + 0.03]
    const [from, to] = found.get(staff) ?? [west, east]
    found.set(staff, [Math.min(from, west), Math.max(to, east)])
    if (!sign) continue
    const [lowest, highest] = signs.get(staff) ?? [sign, sign]
    signs.set(staff, [Math.min(lowest, sign), Math.max(highest, sign)])
  }
  const hint = (place) =>
    paragraph(first >= 0 ? `No place in ${place} is marked for this note.` : `Choose a note to see it in ${place}.`)
  $('source').classList.toggle('unopened', !scan.image)
  if (scan.image) // otherwise see askForSource
    showPart('book', [...found], sourceShape(), () =>
      found.size ? [...found].map(([staff, span]) => sourceStaff(staff, span)) : [{ content: hint('the source') }],
    )
  $('print').hidden = !scan.signs
  if (!scan.signs) return
  const { problem, shape = 0.13 } = scan.print ?? {} // about as high, until it has loaded
  showPart('print', [[...signs], !scan.print, problem], problem ? undefined : shape, () => {
    if (problem) return [{ content: paragraph(problem) }]
    if (!scan.print) return [{ content: paragraph('Loading…') }]
    return signs.size ? printedLines(signs) : [{ content: hint('our score in Byzantine notation') }]
  })
}

/**
 * Show staves in a part of the strip, unless they are there already. Each has its `content`, and may have
 * a name for `where` it is, and the `link` to its page. With a `shape`, the part always has that height.
 */
function showPart(id, shown, shape, staves) {
  const part = $(id)
  const key = JSON.stringify([shown, shape])
  if (part.dataset.shown === key) return
  part.dataset.shown = key
  const all = staves()
  const box = part.querySelector('.shown')
  box.replaceChildren(...all.map(({ content }) => content))
  box.classList.toggle('shaped', Boolean(shape))
  part.style.setProperty('--shape', shape ?? 0)
  part.querySelector('.where').textContent = all.flatMap(({ where }) => where ?? []).join('; ')
  const links = new Map(all.flatMap(({ link }) => (link ? [[link.dataset.page, link]] : [])))
  for (const [page, link] of links) link.textContent = links.size > 1 ? `Page ${page}` : 'Whole page'
  part.querySelector('.links').replaceChildren(...links.values())
  // If there are several staves, show the one where the selection was extended.
  box.scrollTop = state.selected > state.anchor ? box.scrollHeight : 0
  shareRoom()
}

/** Tell the style sheet how much room the open parts need. */
function shareRoom() {
  const open = ['book', 'print'].filter((id) => $(id).open && !$(id).hidden)
  const shapes = open.map((id) => Number($(id).style.getPropertyValue('--shape')))
  $('source').style.setProperty('--shapes', shapes.reduce((sum, shape) => sum + shape, 0) || 1)
}

function paragraph(text) {
  const element = document.createElement('p')
  element.textContent = text
  return element
}

function sourceStaff(staff, span) {
  const box = scan.staves[staff]
  if (!box)
    return { content: paragraph(staff === 'none' ? 'These notes aren’t in the source.' : `We don’t know where staff ${staff} is.`) }
  const [page, number] = staff.split('.')
  const link = document.createElement('a')
  link.target = '_blank'
  link.dataset.page = page
  const address = scan.image(page)
  address.then(
    (url) => (link.href = url),
    () => link.replaceWith('This page can’t be shown.'),
  )
  return {
    where: `page ${page}, staff ${number}`,
    link,
    content: strip(address, scan.pages[page], sourceBox(staff), span),
  }
}

/** The part of its page that shows a staff of the source. */
function sourceBox(staff) {
  const [page, number] = staff.split('.')
  // The staff with everything up to the ones above and below it, such as words and high notes. On the
  // left, all of the page, because a clef and a key signature come before the first note. In a source
  // that is read from right to left they are on the right, where a wider margin has room for them.
  const [, top, , bottom] = scan.staves[staff]
  // At the edge of a page, as much as there is between other staves.
  const gaps = Object.entries(scan.staves).map(([name, [, , , end]]) => {
    const [page, number] = name.split('.')
    return (scan.staves[`${page}.${Number(number) + 1}`]?.[1] ?? 0) - end
  })
  const widest = Math.max(...gaps)
  const margin = Math.min(1.2 * (bottom - top), widest > 0 ? widest : Infinity)
  const above = scan.staves[`${page}.${number - 1}`]?.[3] ?? top - margin
  const below = scan.staves[`${page}.${Number(number) + 1}`]?.[1] ?? bottom + margin
  const edges = Object.entries(scan.staves).filter(([name]) => name.startsWith(`${page}.`)).map(([, b]) => b)
  const rtl = scan.direction === 'rtl'
  const west = rtl ? Math.max(0, Math.min(...edges.map((b) => b[0])) - 0.03) : 0
  const east = Math.min(1, Math.max(...edges.map((b) => b[2])) + (rtl ? 0.1 : 0.03))
  return [west, above, east, below]
}

const shapeOf = ([width, height], [west, top, east, bottom]) => ((bottom - top) * height) / ((east - west) * width)

/** The shape of the highest staff of the source. */
const sourceShape = () =>
  (scan.shape ??= Math.max(
    ...Object.keys(scan.staves).map((staff) => shapeOf(scan.pages[staff.split('.')[0]], sourceBox(staff))),
  ))

/** The lines of our own score in Byzantine notation with these signs of the source. */
function printedLines(chosen) {
  const { signs, size, image, address, west, east } = scan.print
  const lines = new Map() // by the page and top of a line: its first sign, and from where to where the signs are
  let before = 0 // how many signs the staves before this one have
  for (const [staff, all] of Object.entries(scan.signs)) {
    const [first, last] = chosen.get(staff) ?? [1, 0]
    for (const sign of signs.slice(before + first - 1, before + last)) {
      const line = `${sign.page} ${sign.top}`
      const { span: [from, to] } = lines.get(line) ?? { span: [1, 0] }
      lines.set(line, { sign, span: [Math.min(from, sign.left - 0.004), Math.max(to, sign.right + 0.004)] })
    }
    before += all.length
  }
  return [...lines.values()].map(({ sign: { page, top, bottom }, span }) => {
    const number = new Set(signs.filter((s) => s.page === page && s.top <= top).map((s) => s.top)).size
    const link = document.createElement('a')
    Object.assign(link, { target: '_blank', href: `${address}#page=${page}` })
    link.dataset.page = page
    return {
      where: `page ${page}, line ${number}`,
      link,
      content: strip(image(page), size, [west, top, east, bottom], span),
    }
  })
}

/** A part of a page, with the signs or notes between `from` and `to` highlighted. All are parts of the page. */
function strip(address, [width, height], [west, top, east, bottom], [from, to]) {
  const element = document.createElement('div')
  element.className = 'staff'
  element.style.aspectRatio = `1 / ${shapeOf([width, height], [west, top, east, bottom])}`
  const image = document.createElement('img')
  image.alt = ''
  address.then((url) => (image.src = url), () => undefined)
  image.style.width = `${100 / (east - west)}%`
  image.style.left = `${(-100 * west) / (east - west)}%`
  image.style.top = `${(-100 * top) / (bottom - top)}%`
  const here = document.createElement('div')
  here.className = 'here'
  here.style.left = `${(100 * Math.max(0, from - west)) / (east - west)}%`
  here.style.right = `${(100 * Math.max(0, east - to)) / (east - west)}%`
  element.append(image, here)
  return element
}

/**
 * Our own score in Byzantine notation, if this one was made from it: where its signs are, and images of
 * its pages. Otherwise, what the `problem` is. It's printed when the website is built, so for a
 * pull request it can be `older`.
 */
async function loadPrint(path, version, signs) {
  const name = path.split('/')[1].replace(/\.ly$/, '')
  const printed = JSON.parse(await get('neumes.json'))[name] // the fingerprint of what it was printed from
  if (!printed) return { problem: 'Our score in Byzantine notation will be here when this piece is on the website.' }
  const address = `../neumes/${name}.pdf`
  const { pdf, OPS } = await openPdf(await (await fetchFile(address)).blob())
  const found = await readPrintedSigns(pdf, OPS)
  if (found.length !== Object.values(signs).flat().length)
    return { problem: 'Our score in Byzantine notation has other signs than this version, so it can’t be shown.' }
  const neumes = await getAt(version, `neumes/${name}.byzx`).catch(() => undefined)
  const { width, height } = (await pdf.getPage(1)).getViewport({ scale: 1 })
  const size = [width, height]
  const west = Math.min(...found.map((sign) => sign.left)) - 0.02
  const east = Math.max(...found.map((sign) => sign.right)) + 0.02
  return {
    address,
    signs: found,
    size,
    west,
    east,
    shape: Math.max(...found.map(({ top, bottom }) => shapeOf(size, [west, top, east, bottom]))),
    image: drawPages(pdf, 2400), // wide, because only a part is shown, and print should look sharp
    older: !neumes || (await fingerprint(new Blob([neumes]))) !== printed,
  }
}

/** Where the staves are in the source of a score, if we know, and its images, if we have them. */
async function loadSource(path, version) {
  const places = await fetch(addressAt(version, `scores/${path.replace(/\.ly$/, '.staves.json')}`))
  if (!places.ok) return
  const source = await places.json()
  if (source.photos) return { ...source, image: (page) => readPhoto(version, source.photos[page]) }
  const kept = await keptPdf(source)
  const image = kept && (await openPdf(kept).then(({ pdf }) => drawPages(pdf), () => undefined))
  if (image) return { ...source, image }
  // On the editor's own server, tools/read_source.py can have made them.
  const folder = `sources/${path.split('/')[1].replace(/\.ly$/, '')}`
  const page = versions[0].service ? undefined : await fetch(`${folder}/1.webp`, { method: 'HEAD', cache: 'no-cache' })
  return page?.ok ? { ...source, image: async (n) => `${folder}/${n}.webp` } : source
}

/** The address of a photo in manuscripts/, downloaded once. */
const photos = new Map()
function readPhoto(version, path) {
  const address = version.photos ? version.photos + path : addressAt(version, path)
  if (!photos.has(address)) {
    const photo = fetchFile(address, 'default').then(async (response) => URL.createObjectURL(await response.blob()))
    photo.catch(() => photos.delete(address)) // try again next time
    photos.set(address, photo)
  }
  return photos.get(address)
}

/** The images of a PDF aren't ours to publish, so ask for it. It never leaves the browser. */
function askForSource() {
  const source = scan
  const text = document.createElement('p')
  const link = document.createElement('a')
  // Anyone can propose a link in a pull request, so don't let it run code.
  if (/^https?:\/\//.test(source.link)) Object.assign(link, { href: source.link, target: '_blank', rel: 'noopener' })
  link.textContent = link.hostname || source.source
  text.append('To see the source of each note here, download “', source.file, '” from ', link, ' and open it. It isn’t sent anywhere.')
  const choose = document.createElement('input')
  Object.assign(choose, { type: 'file', accept: '.pdf,application/pdf', hidden: true })
  const open = document.createElement('button')
  open.textContent = 'Open PDF…'
  open.onclick = () => choose.click()
  const said = document.createElement('p')
  said.setAttribute('role', 'status')

  const show = async (file, same) => {
    said.textContent = 'Opening…'
    try {
      const image = drawPages((await openPdf(file)).pdf)
      await image(Object.keys(source.pages)[0])
      if (same) await keepPdf(source, file)
      source.image = image
      if (scan === source) showSource()
    } catch {
      said.textContent = 'This PDF can’t be opened.'
    }
  }
  choose.onchange = async () => {
    const [file] = choose.files
    choose.value = '' // so that the same file can be chosen again
    if (!file) return
    if ((await fingerprint(file)) === source.sha256) return show(file, true)
    const anyway = document.createElement('button')
    anyway.textContent = 'Use it anyway'
    anyway.onclick = () => show(file, false)
    said.replaceChildren(`“${file.name}” isn’t the same PDF, so it may show the wrong staves. `, anyway)
  }
  $('book').querySelector('.shown').replaceChildren(text, open, choose, said)
}

async function fingerprint(file) {
  const hash = await crypto.subtle.digest('SHA-256', await file.arrayBuffer())
  return Array.from(new Uint8Array(hash), (byte) => byte.toString(16).padStart(2, '0')).join('')
}

// The browser keeps the PDFs that were opened, so that they needn't be chosen again. If it can't, for
// example in a private window, they only have to be.
const keptAt = ({ sha256 }) => `source-${sha256}.pdf`
const keptPdf = async (source) => {
  const kept = await globalThis.caches?.match(keptAt(source)).catch(() => undefined)
  return kept?.blob()
}
const keepPdf = async (source, file) => {
  const kept = await globalThis.caches?.open('sources').catch(() => undefined)
  await kept?.put(keptAt(source), new Response(file)).catch(() => undefined)
}

async function openPdf(file) {
  const address = (path) => new URL(`vendor/pdfjs/${path}`, document.baseURI).href
  const pdfjs = await import(address('legacy/build/pdf.min.mjs')) // large, so only when there is a PDF
  pdfjs.GlobalWorkerOptions.workerSrc = address('legacy/build/pdf.worker.min.mjs')
  const pdf = await pdfjs.getDocument({ data: await file.arrayBuffer(), wasmUrl: address('wasm/') }).promise
  return { pdf, OPS: pdfjs.OPS }
}

/** A function that gives the address of the image of a page, made when it's needed. */
function drawPages(pdf, width = 1600) {
  const images = new Map()
  const draw = async (number) => {
    const page = await pdf.getPage(Number(number))
    const canvas = document.createElement('canvas')
    const viewport = page.getViewport({ scale: width / page.getViewport({ scale: 1 }).width })
    Object.assign(canvas, { width: viewport.width, height: viewport.height })
    await page.render({ canvas, viewport, intent: 'print' }).promise // doesn't wait for the screen
    page.cleanup()
    // toBlob would wait until the browser has nothing else to do, which can take a second.
    const image = await fetch(canvas.toDataURL('image/jpeg', 0.8))
    return URL.createObjectURL(await image.blob())
  }
  return (number) => {
    if (!images.has(number)) images.set(number, draw(number))
    return images.get(number)
  }
}

/** The buttons show the selected note's accidental. The highest is at the top, as on a staff. */
function showAccidentals(note) {
  $('accidentals').disabled = !note
  for (const button of $('accidentals').querySelectorAll('button')) {
    button.setAttribute('aria-pressed', String(note?.name.slice(1) === button.dataset.suffix))
    button.querySelector('code').textContent = note ? note.name[0] + button.dataset.suffix : ''
  }
}

/** The open questions, in the order of the score and with the numbers that they have there. */
function showQuestions() {
  const known = (i) => asked[i] ?? { order: Infinity, bars: [] }
  const questions = readQuestions(state.text)
    .map((question, i) => ({ ...question, i, ...known(i) }))
    .sort((a, b) => (a.order === b.order ? a.i - b.i : a.order - b.order))
  $('questions').hidden = questions.length === 0
  $('questions').querySelector('ol').replaceChildren(
    ...questions.map((question, n) => {
      const item = document.createElement('li')
      const find = document.createElement('button')
      find.className = 'find'
      const where = document.createElement('b')
      const bars = question.bars.length
        ? `${question.bars.length > 1 ? 'Bars' : 'Bar'} ${question.bars.join(', ')}: `
        : ''
      where.textContent = `${n + 1}. ${bars}`
      find.append(where, question.text)
      find.addEventListener('click', () => findQuestion(question))
      item.append(find)
      const done = document.createElement('button')
      done.textContent = 'Answered'
      done.setAttribute('aria-label', `Answered: ${question.text}`)
      done.addEventListener('click', () => answerQuestion(question))
      item.append(done)
      return item
    }),
  )
}

/** Select the first note or rest that a question is about, and show it. */
function findQuestion({ end }) {
  const place = state.places.filter((p) => p >= end).sort((a, b) => a - b)[0]
  if (place === undefined) return
  select(place)
  heads.find((head) => head.place === place)?.elements[0].scrollIntoView({ block: 'center' })
  $('pages').focus({ preventScroll: true })
}

function answerQuestion(question) {
  closeReplace()
  asked = asked.toSpliced(question.i, 1)
  apply(removeQuestion(state.text, question))
}

function showChanges() {
  const changes = changedLines(original, state.text)
  $('unchanged').hidden = changes.length > 0
  $('propose').hidden = changes.length === 0
  $('propose').textContent = version.number
    ? `Add to pull request #${version.number}…`
    : 'Create pull request…'
  $('undo').disabled = undos.length === 0
  $('diff').replaceChildren(
    ...changes.map(({ number, before, after }) => {
      const block = document.createElement('div')
      const title = document.createElement('small')
      title.textContent = `Line ${number}`
      const lines = [
        ['before', '-', before],
        ['after', '+', after],
      ].filter(([, , content]) => content !== undefined).map(([name, sign, content]) => {
        const line = document.createElement('pre')
        line.className = name
        line.textContent = `${sign} ${content}`
        return line
      })
      block.append(title, ...lines)
      return block
    }),
  )
}

function select(place, extend = false) {
  closeReplace()
  pointed = undefined
  const anchor = extend && place !== undefined ? (state.anchor ?? place) : place
  state = { ...state, anchor, selected: place }
  showSelection()
}

function move(steps) {
  if (!selectedNote()) return
  const chosen = heads.filter((head) => head.place === state.selected)
  if (!chosen.length) return
  const key = keys.findLast((k) => k.when <= chosen[0].when)?.names ?? []
  const change = moveNote(state.text, state.places, state.selected, steps, key)
  if (!change) return
  for (const head of heads) {
    if (chosen.includes(head)) {
      // Move it now. LilyPond then redraws the stem, accidental and everything around it.
      head.shift = (head.shift ?? 0) - (steps * head.space) / 2
      for (const element of head.elements)
        element.setAttribute('transform', `translate(0 ${head.shift})`)
      for (const element of head.accidentals) element.setAttribute('visibility', 'hidden')
    }
  }
  apply(change)
}

function alter(suffix) {
  if (!selectedNote()) return
  const change = setAccidental(state.text, state.selected, suffix)
  if (change) apply(change)
}

function apply(change) {
  // Notes that the change removes have no new place, and it can add others.
  pointed = undefined
  const kept = state.places.filter((place) => change.moved(place) !== undefined)
  undos.push({ state, back: new Map(kept.map((place) => [change.moved(place), place])) })
  const added = change.added ?? []
  state = {
    text: change.text,
    places: [...kept.map(change.moved), ...added],
    anchor: change.added ? added[0] : change.moved(state.anchor),
    selected: change.added ? added.at(-1) : change.moved(state.selected),
  }
  for (const head of heads) {
    if (head.place === undefined) continue
    head.place = change.moved(head.place)
    if (head.place === undefined)
      for (const element of [...head.elements, ...head.accidentals])
        element.setAttribute('opacity', '0.25')
  }
  showSelection()
  showQuestions()
  showChanges()
  engrave()
}

function undo() {
  if (!undos.length) return
  closeReplace()
  const previous = undos.pop()
  pointed = undefined
  // The heads move back when LilyPond has redrawn the page.
  for (const head of heads) head.place = previous.back.get(head.place)
  state = previous.state
  // If a question came back, their bars are known again when LilyPond has redrawn the page.
  if (readQuestions(state.text).length !== asked.length) asked = []
  showSelection()
  showQuestions()
  showChanges()
  engrave()
}

let passage // what the box replaces

function openReplace() {
  if (state?.selected === undefined) return
  const [first, last] = range()
  passage = readPassage(state.text, state.places, first, last)
  $('replace').hidden = false
  $('typed').value = passage.typed ?? ''
  $('typed').disabled = passage.problem !== undefined
  placeReplace()
  check()
  if (passage.problem) $('cancel').focus()
  else {
    $('typed').focus()
    $('typed').select()
  }
}

function closeReplace() {
  if ($('replace').hidden) return
  $('replace').hidden = true
  passage = undefined
  $('pages').focus({ preventScroll: true })
}

/** Below the selected note or rest, or above it if there is no room. */
function placeReplace() {
  const head = heads.find((h) => h.place === state.selected)
  if (!head) return
  const note = head.elements[0].getBoundingClientRect()
  const box = $('replace').getBoundingClientRect()
  const top = note.bottom + 40 + box.height < innerHeight ? note.bottom + 40 : note.top - 40 - box.height
  $('replace').style.top = `${Math.max(8, Math.min(top, innerHeight - box.height - 8))}px`
  $('replace').style.left = `${Math.max(8, Math.min(note.left - 60, innerWidth - box.width - 8))}px`
}

const LENGTHS = { 1: 'whole note', 2: 'half', 4: 'quarter', 8: 'eighth', 16: 'sixteenth', 32: 'thirty-second' }

function describe([top, bottom]) {
  const count = Math.abs(top)
  const name = LENGTHS[bottom] ? LENGTHS[bottom] + (count === 1 ? '' : 's') : `/${bottom}`
  return `${count}${LENGTHS[bottom] ? ' ' : ''}${name} too ${top > 0 ? 'long' : 'short'}`
}

/** Say what is wrong with what has been typed so far, and return the change. */
function check() {
  const change = passage.problem ? passage : replacePassage(state.text, passage, $('typed').value)
  const uneven = !change.problem && change.difference[0] !== 0
  const lyrics = !change.problem && change.countChange !== 0 && hasLyrics(state.text)
  $('check').textContent =
    change.problem ??
    [
      uneven ? `${describe(change.difference)}.` : 'Same length as before.',
      lyrics ? 'The words after this may move to other notes.' : '',
    ].join(' ')
  $('check').className = change.problem || uneven || lyrics ? 'wrong' : ''
  $('apply').disabled = change.problem !== undefined
  $('apply').textContent = uneven ? 'Replace anyway' : 'Replace'
  return { ...change, uneven }
}

function replace() {
  const change = check()
  if (change.problem) return
  closeReplace()
  if (change.text !== state.text) apply(change)
}

$('typed').addEventListener('input', check)
$('typed').addEventListener('keydown', (event) => {
  if (event.key !== 'Enter' || event.shiftKey || event.isComposing) return
  event.preventDefault()
  // A different length is usually a slip, so it takes the button.
  if (!check().uneven) replace()
})
$('replace').addEventListener('submit', (event) => {
  event.preventDefault()
  replace()
})
$('replace').addEventListener('keydown', (event) => {
  if (event.key === 'Escape') closeReplace()
  event.stopPropagation()
})
$('cancel').addEventListener('click', closeReplace)
$('pages').addEventListener('scroll', () => passage && placeReplace())

/** The note or rest nearest to the mouse. */
function placeAt(event) {
  let best
  for (const head of heads) {
    if (head.place === undefined) continue
    const box = head.elements[0].getBoundingClientRect()
    const distance = Math.hypot(
      event.clientX - (box.left + box.right) / 2,
      event.clientY - (box.top + box.bottom) / 2,
    )
    if (distance < 24 && !(best?.distance <= distance)) best = { distance, place: head.place }
  }
  return best?.place
}

$('pages').addEventListener('click', (event) => select(placeAt(event), event.shiftKey))

// The source follows the mouse, and goes back to the selection when the mouse leaves the score.
let pointing
$('pages').addEventListener('pointermove', (event) => {
  if (!scan || event.pointerType === 'touch') return
  cancelAnimationFrame(pointing)
  pointing = requestAnimationFrame(() => {
    // Between notes, the last one stays, so that the strip doesn't flicker.
    pointed = placeAt(event) ?? pointed
    showSource()
  })
})
$('pages').addEventListener('pointerleave', () => {
  cancelAnimationFrame(pointing)
  pointed = undefined
  showSource()
})

// Each part can be closed. The browser remembers it, if it may.
for (const id of ['book', 'print']) {
  const part = $(id)
  try {
    part.open = localStorage.getItem(`closed-${id}`) === null
  } catch {}
  part.addEventListener('toggle', () => {
    shareRoom()
    try {
      if (part.open) localStorage.removeItem(`closed-${id}`)
      else localStorage.setItem(`closed-${id}`, 'yes')
    } catch {}
  })
}

document.addEventListener('keydown', (event) => {
  if ($('proposal').open) return
  if ((event.metaKey || event.ctrlKey) && event.key === 'z' && !event.shiftKey) {
    event.preventDefault()
    undo()
    return
  }
  if (event.target.matches?.('select')) return
  if (event.metaKey || event.ctrlKey || event.altKey || state?.selected === undefined) return
  if (event.key === 'Enter' && !event.target.closest?.('button, summary')) {
    event.preventDefault()
    openReplace()
    return
  }
  const higher = { '+': 1, '=': 1, '-': -1, '−': -1 }[event.key]
  if (higher) {
    event.preventDefault()
    const now = ACCIDENTALS.findIndex((a) => a.suffix === selectedNote()?.name.slice(1))
    const next = now < 0 ? undefined : ACCIDENTALS[now + higher]
    if (next) alter(next.suffix)
    return
  }
  const by = { ArrowUp: 1, ArrowDown: -1 }[event.key]
  const along = { ArrowRight: 1, ArrowLeft: -1 }[event.key]
  if (!by && !along) return
  event.preventDefault()
  if (by) move(by * (event.shiftKey ? 7 : 1))
  else {
    const places = [...state.places].sort((a, b) => a - b)
    const next = places[places.indexOf(state.selected) + along]
    if (next !== undefined) select(next, event.shiftKey)
  }
})
$('undo').addEventListener('click', undo)
// The same as the keys, for screens without a keyboard.
for (const button of document.querySelectorAll('[data-key]'))
  button.addEventListener('click', () => {
    const { key, shift } = button.dataset
    $('pages').dispatchEvent(
      new KeyboardEvent('keydown', { key, shiftKey: shift !== undefined, bubbles: true, cancelable: true }),
    )
  })
for (const { suffix, commas, label } of [...ACCIDENTALS].reverse()) {
  const button = document.createElement('button')
  button.dataset.suffix = suffix
  const size = document.createElement('b')
  size.textContent = commas > 0 ? `+${commas}` : String(commas).replace('-', '−')
  button.append(size, label, document.createElement('code'))
  button.addEventListener('click', () => alter(suffix))
  $('accidentals').append(button)
}

const proposals = new Map() // by score: the { text, url } of its last new pull request
const scoreKey = () => `${version.branch}:${current}`

function showProposal(message, wrong = false, url = undefined) {
  $('proposal-status').className = wrong ? 'wrong' : ''
  $('proposal-status').textContent = message
  if (!url) return
  const link = document.createElement('a')
  Object.assign(link, { href: url, target: '_blank', rel: 'noopener', textContent: url })
  $('proposal-status').append(' ', link)
}

function openProposal() {
  const sent = proposals.get(scoreKey())
  const done = sent?.text === state.text
  const waiting = engraved !== state.text
  const target = version.number ? `Add to pull request #${version.number}` : 'Create a pull request'
  $('proposal-heading').textContent = target
  $('send').textContent = version.number ? target : 'Create pull request'
  $('proposal-form').hidden = done || waiting
  $('send').hidden = done || waiting
  showReader()
  if (done) showProposal('These changes already have a pull request:', false, sent.url)
  else if (waiting)
    showProposal('Wait until LilyPond has engraved this version. If it reports a problem, correct that first.', true)
  else {
    showProposal('')
    $('pr-title').value = `Correct ${$('score').selectedOptions[0].text}`
  }
  $('proposal').showModal()
}

// On the website, readers sign in with GitHub, which takes them to other pages and back. What
// they were doing waits in this browser tab. So does the session, a signed note of who they are.
const stored = (name) => JSON.parse(sessionStorage.getItem(name) ?? 'null')
const store = (name, value) =>
  value ? sessionStorage.setItem(name, JSON.stringify(value)) : sessionStorage.removeItem(name)

/** In the dialog, either who is signed in or the button to do so. */
function showReader() {
  const sending = !$('proposal-form').hidden
  const reader = version.service && stored('reader')
  $('signed-in').hidden = !reader
  $('reader').textContent = reader?.login ?? ''
  const needed = sending && Boolean(version.service) && !reader
  $('sign-in').hidden = $('sign-in-note').hidden = !needed
  $('send').hidden = !sending || needed
}

function signIn() {
  keepDraft()
  const nonce = Array.from(crypto.getRandomValues(new Uint8Array(24)), (byte) =>
    byte.toString(16).padStart(2, '0'),
  ).join('')
  const changed = [...drafts].filter(([, draft]) => draft.original !== draft.state.text)
  store('waiting', {
    nonce,
    branch: version.branch,
    score: $('score').value,
    title: $('pr-title').value,
    note: $('pr-note').value,
    drafts: changed.map(([key, { original, state }]) => [key, original, state.text]),
  })
  location.assign(`${version.service}/sign-in?${new URLSearchParams({ nonce })}`)
}

/** After signing in: take the session from the address, and put back what was there before. */
function returnFromSignIn() {
  const answer = new URLSearchParams(location.hash.slice(1))
  const waiting = stored('waiting')
  store('waiting', undefined)
  if (location.hash) window.history.replaceState(null, '', location.pathname + location.search)
  if (!waiting) return undefined
  // Someone else's link could hold a session too, but not this number.
  if (answer.get('session') && answer.get('nonce') === waiting.nonce)
    store('reader', { session: answer.get('session'), login: answer.get('login') })
  for (const [key, original, text] of waiting.drafts)
    drafts.set(key, {
      original,
      state: { text, places: [], anchor: undefined, selected: undefined },
      undos: [],
    })
  return { ...waiting, problem: answer.get('problem') }
}

$('sign-in').addEventListener('click', signIn)
$('sign-out').addEventListener('click', () => {
  store('reader', undefined)
  showReader()
})

/** The server checks the score against the one on GitHub, then makes the pull request or commit. */
async function sendProposal() {
  const key = scoreKey()
  const { branch, number } = version
  const { text } = state
  $('send').disabled = $('proposal-close').disabled = true
  showProposal('Sending the correction to GitHub…')
  try {
    const { service } = version
    const headers = { 'Content-Type': 'application/json' }
    if (service) headers.Authorization = `Bearer ${stored('reader')?.session}`
    const response = await fetch(service ? `${service}/correction` : 'correction', {
      method: 'POST',
      headers,
      body: JSON.stringify({
        branch,
        path: current,
        before: original,
        after: text,
        title: $('pr-title').value.trim(),
        note: $('pr-note').value,
        description: describeChanges($('pr-note').value, original, text),
      }),
    })
    const { url, problem } = await response.json()
    if (service && response.status === 401) {
      store('reader', undefined)
      showReader()
    }
    if (!url) throw new Error(problem)
    if (!number) proposals.set(key, { text, url })
    else if (key === scoreKey()) {
      // The pull request has this version now, so later changes are compared with it.
      original = text
      showChanges()
    }
    $('pr-note').value = ''
    $('proposal-form').hidden = true
    $('send').hidden = true
    showProposal(number ? 'Added:' : 'Created:', false, url)
  } catch (error) {
    showProposal(error.message, true)
  } finally {
    $('send').disabled = $('proposal-close').disabled = false
  }
}

$('propose').addEventListener('click', openProposal)
$('proposal-close').addEventListener('click', () => $('proposal').close())
// A correction goes to the score that is open, so that can't change while it is sent.
$('proposal').addEventListener('cancel', (event) => $('send').disabled && event.preventDefault())
$('proposal-form').addEventListener('submit', (event) => {
  event.preventDefault()
  if (!$('send').disabled) sendProposal()
})

/** Keep the changes to the score on the page, for when it is opened again. */
function keepDraft() {
  if (current) drafts.set(scoreKey(), { original, state, undos })
  current = undefined
}

/** Show a score, with any changes made to it since the page was opened. */
async function openScore(path) {
  closeReplace()
  keepDraft()
  current = path
  const opening = ++openings
  $('score').value = path
  const address = new URL(location.href)
  address.searchParams.set('branch', version.branch)
  address.searchParams.set('score', path)
  window.history.replaceState(null, '', address)

  let draft = drafts.get(scoreKey())
  if (!draft) {
    current = undefined // there is nothing to keep until it has loaded
    const text = await getAt(version, `scores/${path}`)
    if (opening !== openings) return // another score was chosen in the meantime
    current = path
    draft = {
      original: text,
      state: { text, places: [], anchor: undefined, selected: undefined },
      undos: [],
    }
  }
  ;({ original, state, undos } = draft)
  scan = undefined
  pointed = undefined
  for (const part of [$('book'), $('print')]) {
    delete part.dataset.shown
    part.style.removeProperty('--shape')
    part.querySelector('.note').hidden = true
    for (const child of part.querySelectorAll('.where, .links, .shown')) child.replaceChildren()
    part.querySelector('.shown').classList.remove('shaped')
  }
  loadSource(path, version).catch(() => undefined).then((found) => {
    if (opening !== openings) return
    scan = found
    showSource()
    if (scan && !scan.image) askForSource()
    if (!scan?.signs) return
    const cannot = (error) => ({ problem: `Our score in Byzantine notation can’t be shown. ${error.message}` })
    loadPrint(path, version, scan.signs).catch(cannot).then((print) => {
      if (opening !== openings) return
      found.print = print
      if (print.older) {
        const note = $('print').querySelector('.note')
        note.textContent = 'This was printed from another version of the neumes, so some signs may differ.'
        note.hidden = false
      }
      showSource()
    })
  })
  engraved = undefined
  heads = []
  keys = []
  asked = []
  $('pages').replaceChildren()
  $('pages').scrollTop = 0
  $('problem').hidden = true
  showSelection()
  showQuestions()
  showChanges()
  running?.abort() // the last score can take seconds
  await engrave()
}

/** Fill the menu of scores. Those that the pull request changes come first. */
function showScores(scores, changed) {
  const group = ({ path }) => {
    if (changed.includes(path)) return 'In this pull request'
    const folder = path.split('/')[0]
    return folder[0].toUpperCase() + folder.slice(1)
  }
  const groups = [...Map.groupBy(scores, group)].map(([label, members]) => {
    const element = document.createElement('optgroup')
    element.label = label
    const options = members.map(({ path, title, subtitle, composer }) => {
      const name = [title, subtitle && `(${subtitle})`].filter(Boolean).join(' ')
      return new Option([name, composer].filter(Boolean).join(' – '), path)
    })
    element.append(...options.sort((a, b) => a.text.localeCompare(b.text, 'tr')))
    return element
  })
  const first = groups.filter((element) => element.label === 'In this pull request')
  $('score').replaceChildren(...new Set([...first, ...groups]))
}

let versions
let unlisted = false // whether the open pull requests couldn't be loaded
let choices = 0 // how many times a version has been chosen

/** What the menu shows for a score. A new one goes by the name of its file. */
function scoreOf(path, published) {
  const [title, ...others] = path
    .split('/')[1]
    .replace(/\.ly$/, '')
    .split('_')
    .map((part) => part[0].toUpperCase() + part.slice(1).replaceAll('-', ' '))
  return published.find((score) => score.path === path) ?? { path, title, composer: others.join(' – ') }
}

/**
 * On the website, the browser may have kept this page from before an update. Then load it again.
 * Only once for each update: the website's own copies can be out of step for a moment.
 */
async function loadLatestPage() {
  const { page } = versions[0]
  if (!page || page === new URL(import.meta.url).searchParams.get('page')) return
  if (stored('page') === page) return
  store('page', page)
  location.reload()
  await new Promise(() => {}) // do nothing more here
}

/** On the website, the open pull requests come from the service. Without them, main still works. */
async function addPullRequests() {
  const { service } = versions[0]
  if (!service) return
  try {
    const pulls = JSON.parse(await get(`${service}/pulls`))
    versions.push(...pulls.map((pull) => ({ ...pull, service })))
  } catch (error) {
    unlisted = true
    console.warn('No pull requests:', error)
  }
}

/** Show the scores of main or a pull request, as they are on GitHub now. */
async function openVersion(branch, path) {
  const choice = ++choices
  const chosen = versions.find((v) => v.branch === branch)
  if (!chosen && unlisted)
    throw new Error('The open pull requests couldn’t be loaded. Check your connection, then reload the page.')
  if (!chosen) throw new Error(`There is no open pull request with scores from the branch ${branch}.`)
  $('version').value = branch
  $('status').textContent = 'Getting the scores from GitHub…'
  if (!chosen.scores) {
    const latest = JSON.parse(await get(`scores.json?${new URLSearchParams({ branch })}`))
    // The website only knows main. For a pull request it shows the scores that this one changes.
    if (chosen.files) chosen.scores = chosen.changed.map((path) => scoreOf(path, latest.scores))
    else Object.assign(chosen, latest)
  }
  const loaded = await loadLibrary(chosen)
  if (choice !== choices) return
  closeReplace()
  if (version) keepDraft()
  version = chosen
  library = loaded
  showScores(chosen.scores, chosen.changed)
  const paths = chosen.scores.map((score) => score.path)
  const wanted = [path, ...chosen.changed, FIRST_SCORE, ...paths]
  await openScore(wanted.find((candidate) => paths.includes(candidate)))
}

const report = (error) => {
  $('status').textContent = String(error)
}

$('score').addEventListener('change', () => {
  $('pages').focus({ preventScroll: true })
  openScore($('score').value).catch(report)
})
$('version').addEventListener('change', () => {
  $('pages').focus({ preventScroll: true })
  openVersion($('version').value).catch((error) => {
    if (version) $('version').value = version.branch
    report(error)
  })
})

try {
  versions = JSON.parse(await get('versions.json'))
  await loadLatestPage()
  const preloaded = compiler.preload({
    onProgress: ({ loadedBytes, totalBytes }) => {
      $('status').textContent = `Loading LilyPond… ${Math.round((100 * loadedBytes) / totalBytes)}%`
    },
  })
  await addPullRequests()
  const { branch: main, here } = versions[0] // with serve.py --here, the branch that is checked out, and no others
  $('version').append(
    ...versions.map(({ branch, number, title }) => new Option(number ? `#${number} ${title}` : branch, branch)),
  )
  for (const element of document.querySelectorAll('.versions')) element.hidden = versions.length < 2 && !here
  await preloaded
  const asked = new URLSearchParams(location.search)
  const waiting = returnFromSignIn()
  await openVersion(here ? main : (waiting?.branch ?? asked.get('branch') ?? main), waiting?.score ?? asked.get('score'))
  if (waiting) {
    openProposal()
    if (!$('proposal-form').hidden) {
      $('pr-title').value = waiting.title
      $('pr-note').value = waiting.note
      if (waiting.problem) showProposal(waiting.problem, true)
    }
  }
} catch (error) {
  report(error)
}
