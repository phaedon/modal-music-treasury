// Changes notes in LilyPond source as text, so that everything else in the file stays the same.

const LETTERS = 'cdefgab'
const NOTE = /([a-g][a-z]*)([',]*)/y

/** The accidentals to choose from, lowest first: the end of the note's name, and its size. */
export const ACCIDENTALS = [
  { suffix: 'fbm', commas: -8, label: 'Büyük mücenneb flat' },
  { suffix: 'fk', commas: -5, label: 'Küçük mücenneb flat' },
  { suffix: 'fb', commas: -4, label: 'Bakiye flat' },
  { suffix: 'fc', commas: -1, label: 'Koma flat' },
  { suffix: '', commas: 0, label: 'Natural' },
  { suffix: 'c', commas: 1, label: 'Koma sharp' },
  { suffix: 'b', commas: 4, label: 'Bakiye sharp' },
  { suffix: 'k', commas: 5, label: 'Küçük mücenneb sharp' },
  { suffix: 'bm', commas: 8, label: 'Büyük mücenneb sharp' },
]

const nearest = (from, letter) => {
  // The octave of `letter` that is at most three steps from `from`, as \relative counts.
  const up = (((letter - from) % 7) + 7) % 7
  return from + (up > 3 ? up - 7 : up)
}

const octaveMarks = (octaves) => (octaves < 0 ? ',' : "'").repeat(Math.abs(octaves))

/** The text without comments and strings, at the same offsets. */
function blank(text) {
  return text.replace(/%\{[\s\S]*?%\}|%[^\n]*|"(?:\\.|[^"\\])*"/g, (match) =>
    match.replace(/[^\n]/g, ' '),
  )
}

/** Every \relative block that starts on a given pitch: where it is, and that pitch in steps. */
function relativeBlocks(code) {
  const blocks = []
  for (const match of code.matchAll(/\\relative\s+([a-g])[a-z]*([',]*)\s*\{/g)) {
    const start = match.index + match[0].length
    let end = start
    for (let depth = 1; end < code.length && depth; end++) {
      if (code[end] === '{') depth++
      if (code[end] === '}') depth--
    }
    blocks.push({ start, end, from: LETTERS.indexOf(match[1]) + 7 * countMarks(match[2]) })
  }
  return blocks
}

const countMarks = (marks) => (marks[0] === ',' ? -marks.length : marks.length)

/** Whether there is a rest at `offset`, and not a note. */
export const isRest = (text, offset) => /^[rR](?![a-zA-Z])/.test(text.slice(offset, offset + 2))

/** The \relative block around `offset`, if it has no chords. */
function plainBlock(code, blocks, offset) {
  const block = blocks.findLast((b) => b.start <= offset && offset < b.end)
  return block && !/<(?!<)[^<>]*[a-g][^<>]*>(?!>)/.test(code.slice(block.start, block.end)) ? block : undefined
}

/**
 * The notes at the given offsets, which LilyPond reports, in source order, without the
 * rests. `step` is the note's height in staff steps, and `before` is the one that its octave is
 * relative to. Notes that this prototype can't change, such as those in chords, have no `step`.
 */
export function readNotes(text, offsets) {
  const code = blank(text)
  const blocks = relativeBlocks(code)
  const notes = []
  for (const offset of [...new Set(offsets)].sort((a, b) => a - b)) {
    NOTE.lastIndex = offset
    const match = NOTE.exec(code)
    if (!match) continue
    const note = { offset, name: match[1], marks: match[2], length: match[0].length }
    const block = plainBlock(code, blocks, offset)
    if (block) {
      const previous = notes.findLast((n) => n.block === block)
      note.block = block
      note.before = previous ? previous.step : block.from
      note.step = nearest(note.before, LETTERS.indexOf(note.name[0])) + 7 * countMarks(note.marks)
    }
    notes.push(note)
  }
  return notes
}

/**
 * Move the note at `offset` by `steps` staff steps. It takes the accidental of the key
 * signature, whose altered notes are `key`. The next note keeps its pitch, so its octave marks
 * can change. Returns the new text and the new offsets of `offsets`, or nothing if it can't.
 */
export function moveNote(text, offsets, offset, steps, key = []) {
  const notes = readNotes(text, offsets)
  const index = notes.findIndex((note) => note.offset === offset)
  const note = notes[index]
  if (note?.step === undefined) return undefined

  const step = note.step + steps
  const letter = ((step % 7) + 7) % 7
  const name = key.find((n) => n[0] === LETTERS[letter]) ?? LETTERS[letter]
  const edits = [
    { ...note, text: name + octaveMarks((step - nearest(note.before, letter)) / 7) },
  ]
  const next = notes[index + 1]
  if (next && next.block === note.block) {
    const nextLetter = LETTERS.indexOf(next.name[0])
    edits.push({
      ...next,
      text: next.name + octaveMarks((next.step - nearest(step, nextLetter)) / 7),
    })
  }

  let result = text
  for (const edit of [...edits].reverse())
    result = result.slice(0, edit.offset) + edit.text + result.slice(edit.offset + edit.length)
  const moved = (place) =>
    edits.reduce((sum, e) => sum + (e.offset < place ? e.text.length - e.length : 0), place)
  return { text: result, moved }
}

/** Give the note at `offset` another accidental. Octaves don't depend on it. */
export function setAccidental(text, offset, suffix) {
  NOTE.lastIndex = offset
  const match = NOTE.exec(text)
  if (!match || match[1].slice(1) === suffix) return undefined
  const change = suffix.length + 1 - match[1].length
  return {
    text: text.slice(0, offset + 1) + suffix + text.slice(offset + match[1].length),
    moved: (place) => (place > offset ? place + change : place),
  }
}

const DURATION = String.raw`(?:\d+|\\breve|\\longa)\.*(?:\*\d+(?:/\d+)?)*`
const ITEM = new RegExp(String.raw`([a-g][a-z]*|[rsR](?![a-zA-Z]))([',]*)([!?]*)(${DURATION})?`, 'y')
const ATTACHED = /[~()[\]]*/y
const SUFFIXES = [...ACCIDENTALS.map((a) => a.suffix), 'eb', 't', 'fi', 'fu', 'ft'] // all that LilyPond has

const readAt = (pattern, text, offset) => {
  pattern.lastIndex = offset
  return pattern.exec(text)
}

const gcd = (a, b) => (b ? gcd(b, a % b) : Math.abs(a))
const fraction = (top, bottom) => {
  const by = gcd(top, bottom) || 1
  return [top / by, bottom / by]
}
const add = ([a, b], [c, d]) => fraction(a * d + c * b, b * d)

/** A duration such as 8. or 1*3/4 as a fraction of a whole note. */
function lengthOf(duration) {
  const [, base, dots, factors] = duration.match(/^(\d+|\\breve|\\longa)(\.*)(.*)$/)
  const whole = { '\\breve': [2, 1], '\\longa': [4, 1] }[base] ?? [1, Number(base)]
  const dotted = 2 ** dots.length
  let length = fraction(whole[0] * (2 * dotted - 1), whole[1] * dotted)
  for (const [, top, bottom = 1] of factors.matchAll(/\*(\d+)(?:\/(\d+))?/g))
    length = fraction(length[0] * top, length[1] * bottom)
  return length
}

/** The notes and rests of a \relative block, each with the duration that it has or takes over. `notes` are
 * the notes of the block. */
function blockItems(code, block, notes) {
  const items = notes.map((note) => note.offset)
  for (const rest of code.slice(block.start, block.end).matchAll(/(?<![\\a-zA-Z#'-])[rsR](?![a-zA-Z])/g))
    items.push(block.start + rest.index)
  let current
  return items
    .sort((a, b) => a - b)
    .map((offset) => {
      const match = readAt(ITEM, code, offset)
      const inherited = current
      current = match[4] ?? current
      const end = offset + match[0].length
      return { offset, end, own: match[4], inherited, duration: current }
    })
}

/** Notes and rests as typed, or a problem to show. */
function readTyped(typed) {
  const items = []
  for (let at = 0; at < typed.length; ) {
    const space = /[\s|~()[\]]+/y
    const skipped = readAt(space, typed, at)
    if (skipped) {
      at += skipped[0].length
      continue
    }
    const word = typed.slice(at).match(/^\S+/)[0]
    const match = readAt(ITEM, typed, at)
    const after = match && typed[at + match[0].length]
    if (!match || (after && !/[\s|~()[\]]/.test(after))) {
      const sharp = word.match(/^([a-g])(#|is)/i)
      if (sharp) {
        const letter = sharp[1].toLowerCase()
        return { problem: `Write ${letter} sharp as ${letter}b (bakiye), or another size such as ${letter}c (koma).` }
      }
      return { problem: `“${word}” isn’t a note or rest that this box can read.` }
    }
    const [, name, marks, , own] = match
    const rest = 'rsR'.includes(name)
    if (!rest && !SUFFIXES.includes(name.slice(1))) return { problem: `There is no note “${name}”.` }
    if (rest && marks) return { problem: `“${word}” isn’t a rest.` }
    if (own && /^\d/.test(own) && !/^(1|2|4|8|16|32|64|128)(?!\d)/.test(own))
      return { problem: `“${word}”: a length is 1, 2, 4, 8, 16, 32 or 64.` }
    items.push({ at, name, marks, own, rest, length: match[0].length })
    at += match[0].length
  }
  return items.length ? { items } : { problem: 'Type at least one note or rest.' }
}

/**
 * The part of the source from the note or rest at `first` to the one at `last`, ready to be
 * replaced. `near` is the pitch that the first note typed is close to, and `before` is the one
 * that its octave is relative to.
 * `typed` is how to show it: the first note is as close as possible to the pitch it has now, so
 * it needs no octave marks, and always has its length. Returns a `problem` if it can't be done.
 */
export function readPassage(text, offsets, first, last) {
  const code = blank(text)
  const blocks = relativeBlocks(code)
  const block = plainBlock(code, blocks, first)
  const lastBlock = plainBlock(code, blocks, last)
  if (!block || !lastBlock)
    return { problem: 'This prototype can’t replace notes in a passage with chords.' }
  if (block !== lastBlock) return { problem: 'Select notes from one section only.' }
  if (offsets.some((o) => o >= block.start && o < block.end && !/[a-grR]/.test(code[o])))
    return { problem: 'This prototype can’t replace notes in a passage with lengths on their own.' }

  const notes = readNotes(text, offsets).filter((note) => note.block?.start === block.start)
  const items = blockItems(code, block, notes)
  const start = items.find((item) => item.offset === first)
  const { end: noteEnd } = items.find((item) => item.offset === last)
  const end = noteEnd + readAt(ATTACHED, code, noteEnd)[0].length
  const source = text.slice(first, end)
  if (/[\\{}<>#%"^_]|-/.test(source))
    return { problem: 'There is more than notes in this selection, such as a tuplet, text or an open question. Select fewer notes.' }
  if (/\\(grace|slashedGrace|acciaccatura|appoggiatura)\s*$/.test(code.slice(0, first)))
    return { problem: 'This prototype can’t replace a grace note.' }
  if (!start.duration) return { problem: 'The first note or rest takes its length from another section.' }

  const inside = items.filter((item) => item.offset >= first && item.offset < end)
  const firstNote = notes.find((note) => note.offset >= first && note.offset < end)
  const before = notes.findLast((note) => note.offset < first)?.step ?? block.from
  // Without the octave marks of the first note, and with the length of the first note or rest.
  const marks = firstNote ? firstNote.offset + firstNote.name.length : end
  const shown = (a, b) => text.slice(a, Math.min(b, marks)) + text.slice(Math.max(a, marks + (firstNote?.marks.length ?? 0)), b)
  return {
    first,
    end,
    before,
    near: firstNote?.step ?? before,
    inherited: start.inherited,
    duration: start.duration,
    length: inside.map((item) => lengthOf(item.duration)).reduce(add),
    count: notes.filter((note) => note.offset >= first && note.offset < end).length,
    lastDuration: inside.at(-1).duration,
    nextNote: notes.find((note) => note.offset >= end),
    nextItem: items.find((item) => item.offset >= end),
    typed: shown(first, start.end) + (start.own ? '' : start.duration) + shown(start.end, end),
  }
}

/**
 * Replace a passage. Every other note keeps its pitch and length, so the first one after it can
 * get new octave marks or a length of its own. `difference` is how much longer the new notes
 * are, as a fraction of a whole note. `moved` has no answer for the notes that are gone.
 */
export function replacePassage(text, passage, typed) {
  typed = typed.trim()
  const { items, problem } = readTyped(typed)
  if (problem) return { problem }

  const edits = [] // in `typed`
  let step = passage.before
  let duration = passage.duration
  let length = [0, 1]
  let firstNote = true
  for (const [i, item] of items.entries()) {
    duration = item.own ?? duration
    length = add(length, lengthOf(duration))
    let { marks } = item
    if (!item.rest) {
      const letter = LETTERS.indexOf(item.name[0])
      const pitch = nearest(firstNote ? passage.near : step, letter) + 7 * countMarks(marks)
      if (firstNote) marks = octaveMarks((pitch - nearest(step, letter)) / 7)
      firstNote = false
      step = pitch
    }
    const own = i === 0 && !item.own && passage.inherited !== duration ? duration : ''
    const word = typed.slice(item.at, item.at + item.length)
    const tail = word.slice(item.name.length + item.marks.length)
    edits.push({ ...item, text: item.name + marks + tail + own })
  }
  let inserted = ''
  let at = 0
  const added = []
  for (const edit of edits) {
    inserted += typed.slice(at, edit.at)
    if (!/^s/.test(edit.name)) added.push(passage.first + inserted.length) // spaces aren’t on the page
    inserted += edit.text
    at = edit.at + edit.length
  }
  inserted += typed.slice(at)

  // The next note or rest, and the next note, which are often the same.
  const after = []
  const { nextNote, nextItem } = passage
  if (nextNote) {
    const letter = LETTERS.indexOf(nextNote.name[0])
    after.push({
      offset: nextNote.offset + nextNote.name.length,
      length: nextNote.marks.length,
      text: octaveMarks((nextNote.step - nearest(step, letter)) / 7),
    })
  }
  if (nextItem && !nextItem.own && duration !== passage.lastDuration)
    after.push({ offset: nextItem.end, length: 0, text: passage.lastDuration })
  const all = [
    { offset: passage.first, length: passage.end - passage.first, text: inserted },
    ...after.sort((a, b) => a.offset - b.offset),
  ]
  let result = ''
  let place = 0
  for (const edit of all) {
    result += text.slice(place, edit.offset) + edit.text
    place = edit.offset + edit.length
  }
  result += text.slice(place)
  return {
    text: result,
    added,
    difference: add(length, [-passage.length[0], passage.length[1]]),
    countChange: items.filter((item) => !item.rest).length - passage.count,
    moved: (o) =>
      o >= passage.first && o < passage.end
        ? undefined
        : all.reduce((sum, e) => sum + (e.offset < o || (e === all[0] && e.offset <= o) ? e.text.length - e.length : 0), o),
  }
}

/** Every \question in the source, in order: its text, and where the mark starts and ends. */
export function readQuestions(text) {
  return [...blank(text).matchAll(/\\question(?![a-zA-Z])/g)].flatMap((match) => {
    const string = readAt(/\s*"((?:\\[\s\S]|[^"\\])*)"\s*/y, text, match.index + match[0].length)
    if (!string) return []
    const end = match.index + match[0].length + string[0].length
    return [{ start: match.index, end, text: string[1].replace(/\\([\s\S])/g, '$1') }]
  })
}

// Music that braces can follow without belonging to it, unlike those after \relative c'.
const IN_PASSING = new RegExp(
  String.raw`(?:\||(?<!\\(?:relative|transpose\s+\S+|afterGrace|key)\s+)(?<![\w\\'",.:/-])${ITEM.source}[~()[\]]*)\s*$`,
)

/**
 * Remove one of the marks that `readQuestions` finds, and leave its music. Braces that only held
 * the marked notes together go too, so that the notes around them can be selected together.
 */
export function removeQuestion(text, { start, end }) {
  const code = blank(text)
  const cuts = [[start, end]]
  if (code[end] === '{' && IN_PASSING.test(code.slice(0, start))) {
    let close = end + 1
    for (let depth = 1; close < code.length; close++) {
      if (code[close] === '{') depth++
      if (code[close] === '}' && --depth === 0) break
    }
    const inside = text.slice(end + 1, close)
    // A comment before the brace would run on over what follows it.
    const simple = code.slice(end + 1, close) === inside && inside.trim() && /^[\s|~]/.test(code.slice(close + 1))
    if (simple) {
      cuts[0][1] = end + 1 + inside.match(/^\s*/)[0].length
      cuts.push([close - inside.match(/\s*$/)[0].length, close + 1])
    }
  }
  let result = text
  for (const [from, to] of [...cuts].reverse()) result = result.slice(0, from) + result.slice(to)
  return {
    text: result,
    moved: (place) =>
      place === undefined
        ? undefined
        : cuts.reduce((sum, [from, to]) => sum - (to <= place ? to - from : 0), place),
  }
}

const TIED = new RegExp(String.raw`[a-g][a-z]*[',]*[!?]*(?:${DURATION})?[\s()[\]]*~`, 'y')

/**
 * Where notes are in the source: for each of `offsets`, the `staff` of the last \sourceStaff before it in
 * the same variable, such as 2.3 or none. `along` is how far along that staff the note is, from
 * 0 to 1, if all of its notes are equally far apart. Notes without a mark aren't in the answer.
 *
 * In Byzantine notation `signs` has the signs of each staff: the left and right of each on the page, and how
 * many notes it has. Then `span` is where the note's sign is, and `sign` its number, from 1. The notes are counted from the mark, or
 * from the sign that it names, as in 2.3:7. A tied note isn't another one, and rests in a row are
 * one. `expected` and `counted` are how many notes that part of the staff should have, and has.
 */
export function readSourceStaves(text, offsets, signs = {}) {
  const code = blank(text)
  const marks = [...code.matchAll(/^\w+\s*=|\\sourceStaff(?![a-zA-Z])/gm)].map(({ index, 0: found }) => {
    const [staff, sign] = readAt(/\s*"([^"]*)"/y, text, index + found.length)?.[1].split(':') ?? []
    return { index, staff, sign: sign && Number(sign) }
  }) // a new variable has no staff until its first mark
  const places = new Map()
  const staves = new Map() // for each, its parts: the first has no number, or the sign that it begins with
  let before // the note or rest before this one
  for (const offset of [...new Set(offsets)].sort((a, b) => a - b)) {
    const mark = marks.findLast(({ index }) => index < offset)
    const last = before
    before = { offset, mark, rest: isRest(text, offset) }
    if (!mark?.staff) continue
    places.set(offset, { staff: mark.staff })
    if (!staves.has(mark.staff)) staves.set(mark.staff, [])
    const parts = staves.get(mark.staff)
    if (!parts.length || (mark.sign && parts.at(-1).mark !== mark)) parts.push({ mark, sign: mark.sign ?? 1, notes: [] })
    const { notes } = parts.at(-1)
    const same = notes.length && last.mark.staff === mark.staff && (before.rest ? last.rest : readAt(TIED, code, last.offset))
    if (same) notes.at(-1).push(offset)
    else notes.push([offset])
  }
  for (const [staff, parts] of staves) {
    const all = parts.flatMap(({ notes }) => notes.flat())
    all.forEach((offset, i) => (places.get(offset).along = all.length > 1 ? i / (all.length - 1) : 0.5))
    parts.forEach(({ sign, notes }, k) => {
      const own = (signs[staff] ?? []).slice(sign - 1, parts[k + 1] && parts[k + 1].sign - 1)
      const spans = own.flatMap(([left, right, count], i) => Array(count).fill({ span: [left, right], sign: sign + i }))
      if (!spans.length) return
      notes.forEach((offsets, i) => {
        // If a correction changed how many there are, spread them over the signs.
        const n = notes.length === spans.length ? i : Math.floor(((i + 0.5) * spans.length) / notes.length)
        for (const offset of offsets)
          Object.assign(places.get(offset), { ...spans[n], expected: spans.length, counted: notes.length })
      })
    })
  }
  return places
}

/**
 * The left and right of notes `from` to `to` along a staff, as readSourceStaves gives them. `box` is the
 * staff in the .staves.json file, whose `direction` is "rtl" if the source is read from right to left.
 */
export function placeOnStaff([left, , right], [from, to], direction) {
  const x = (along) => left + along * (right - left)
  return direction === 'rtl' ? [x(1 - to), x(1 - from)] : [x(from), x(to)]
}

/**
 * Where Neanes printed each sign, in a PDF that pdf.js opened: its `page`, and its `left`, `right`, `top` and
 * `bottom` as parts of that page. The last two are those of its whole line, with the words. They are in the
 * same order as in the .byzx. `OPS` are the numbers that pdf.js has for what a PDF can do.
 */
export async function readPrintedSigns(pdf, OPS) {
  const signs = []
  for (let number = 1; number <= pdf.numPages; number++) {
    const page = await pdf.getPage(number)
    const widths = new Map() // of each character, in thousandths of its size
    const { fnArray, argsArray } = await page.getOperatorList()
    fnArray.forEach((operator, i) => {
      if (operator !== OPS.showText) return
      for (const glyph of argsArray[i][0]) if (glyph.unicode) widths.set(glyph.unicode, glyph.width)
    })
    const { width, height } = page.getViewport({ scale: 1 })
    const { items } = await page.getTextContent({ disableNormalization: true })
    for (const { str, transform, width: length } of items) {
      const [size, , , , x, y] = transform
      const characters = [...str]
      const wide = (character) => (character === ' ' ? 0 : ((widths.get(character) ?? 0) * size) / 1000)
      // pdf.js writes a space where there is a gap, however wide.
      const gaps = characters.filter((character) => character === ' ').length
      const gap = gaps && (length - characters.reduce((sum, character) => sum + wide(character), 0)) / gaps
      let left = x
      let start // of a vareia, which belongs to the next sign
      for (const character of characters) {
        const right = left + (character === ' ' ? gap : wide(character))
        if (character === VAREIA) start = left
        else if (isSign(character) && right > left) {
          const edges = { left: (start ?? left) / width, right: right / width }
          // The lines are 3.2 times as far apart as the signs are large.
          signs.push({ page: number, ...edges, top: 1 - (y + 1.6 * size) / height, bottom: 1 - (y - 1.6 * size) / height })
          start = undefined
        }
        left = right
      }
    }
  }
  return signs
}

const VAREIA = '\ue0a0'
// In the font of Neanes: signs of quantity, crosses and breaths, pauses, martyries, and other shapes of the first.
const isSign = (character) => /[\ue000-\ue09f\ue0c0-\ue0cf\ue0e0-\ue0ef\ue130-\ue14f\uf000-\uf0ff]/.test(character)

/** Whether the score has words under its notes. */
export const hasLyrics = (text) =>
  [...blank(text).matchAll(/\\(?:lyricmode|addlyrics|lyricsto)\b[^{]*\{([^{}]*)/g)].some((m) =>
    /\p{L}/u.test(m[1].replace(/\\\w+/g, '')),
  )

const VERBATIM = new RegExp(
  [
    String.raw`%\{[\s\S]*?(?:%\}|$)|%[^\n]*`, // comments
    String.raw`"(?:\\[\s\S]|[^"\\])*(?:"|$)`,
    String.raw`\\(?:[a-zA-Z]+|[\s\S]|$)`, // commands
    String.raw`[#$]`, // Scheme, which readScheme reads to its end
    String.raw`[\p{L}\p{M}\p{N}]+|[\s\S]`,
  ].join('|'),
  'uy',
)
const FREE = new RegExp(
  String.raw`[\s|~()[\]]+|(?:[a-g](?:${SUFFIXES.filter(Boolean).join('|')})?[',]*[!?]*|[rs])(?:${DURATION})?(?![\p{L}\p{M}\p{N}])`,
  'uy',
)

/** The end of the Scheme expression that starts at `at`, after its # or $. */
function schemeEnd(text, at) {
  let depth = 0
  for (const token = /"(?:\\[\s\S]|[^"\\])*(?:"|$)|;[^\n]*|#\\[\s\S]|[()]|\s+|[^\s()";]+/y; ; ) {
    token.lastIndex = at
    const match = token.exec(text)
    if (!match) return text.length
    if (depth === 0 && /^\s/.test(match[0])) return at
    at = token.lastIndex
    if (match[0] === '(') depth++
    if (match[0] === ')' && --depth <= 0) return at
  }
}

/** Everything in the source but notes, rests, their lengths, ties, slurs, beams and spaces. */
function skeleton(text) {
  const parts = []
  for (let at = 0; at < text.length; ) {
    const free = readAt(FREE, text, at)
    if (free) {
      at += free[0].length
      continue
    }
    const [part] = readAt(VERBATIM, text, at)
    const end = part === '#' || part === '$' ? schemeEnd(text, at + 1) : at + part.length
    parts.push(text.slice(at, end))
    at = end
  }
  return parts
}

/** The parts of the source, with each \question and its text as one: `mark` is true for those. */
function markedParts(text) {
  const parts = []
  for (const part of skeleton(text)) {
    const last = parts.at(-1)
    if (part[0] === '"' && last?.part === '\\question') Object.assign(last, { part: `\\question ${part}`, mark: true })
    else parts.push({ part })
  }
  return parts
}

/**
 * Whether two versions of a score differ only in their notes, and in questions that were answered:
 * a \question can go, with the braces after it, but not come or change. LilyPond files can hold
 * programs, so this keeps people from adding one, or anything else that the editor can't change.
 */
export function onlyCorrections(before, after) {
  const old = markedParts(before)
  const now = markedParts(after)
  const braces = [] // for each one that is open: whether it was kept
  let at = 0
  let answered = false // whether the part before was a question that went
  for (const { part, mark } of old) {
    const kept = part === now[at]?.part
    if (part === '}' && braces.length) {
      if (braces.pop() !== kept) {
        // A brace that went has to take its other half with it, even if there is another one here.
        if (!kept) return false
        answered = false
        continue
      }
    } else if (part === '{') {
      if (!kept && !answered) return false
      braces.push(kept)
    } else if (!kept && !mark) return false
    if (kept) at++
    answered = Boolean(mark && !kept)
  }
  return at === now.length
}

/** The description of the pull request: a note, then the changed lines. */
export function describeChanges(note, before, after) {
  const lines = changedLines(before, after).flatMap((change) => [
    `@@ line ${change.number} @@`,
    ...(change.before === undefined ? [] : [`-${change.before}`]),
    ...(change.after === undefined ? [] : [`+${change.after}`]),
  ])
  const intro = note.trim() ? [note.trim(), ''] : []
  return [...intro, 'Changed in the score editor:', '', '```diff', ...lines, '```', ''].join('\n')
}

/** Lines that differ: `before` is missing for a new line, and `after` for one that is gone. */
export function changedLines(before, after) {
  const old = before.split('\n')
  const now = after.split('\n')
  let start = 0
  while (start < old.length && start < now.length && old[start] === now[start]) start++
  let end = 0
  while (end < Math.min(old.length, now.length) - start && old.at(-1 - end) === now.at(-1 - end)) end++
  const a = old.slice(start, old.length - end)
  const b = now.slice(start, now.length - end)
  // The longest common subsequence of the lines in between.
  const common = Array.from({ length: a.length + 1 }, () => new Uint16Array(b.length + 1))
  for (let i = a.length - 1; i >= 0; i--)
    for (let j = b.length - 1; j >= 0; j--)
      common[i][j] =
        a[i] === b[j] ? common[i + 1][j + 1] + 1 : Math.max(common[i + 1][j], common[i][j + 1])
  const changes = []
  for (let i = 0, j = 0; i < a.length || j < b.length; ) {
    if (i < a.length && j < b.length && a[i] === b[j]) {
      i++
      j++
      continue
    }
    const gone = []
    const fresh = []
    const number = start + i + 1
    while ((i < a.length || j < b.length) && !(i < a.length && j < b.length && a[i] === b[j]))
      if (j >= b.length || (i < a.length && common[i + 1][j] >= common[i][j + 1])) gone.push(a[i++])
      else fresh.push(b[j++])
    for (let k = 0; k < Math.max(gone.length, fresh.length); k++)
      changes.push({ number: number + Math.min(k, gone.length), before: gone[k], after: fresh[k] })
  }
  return changes
}
