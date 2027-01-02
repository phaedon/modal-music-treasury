// node --test editor/
import assert from 'node:assert/strict'
import { existsSync, globSync, readFileSync } from 'node:fs'
import { test } from 'node:test'
import {
  ACCIDENTALS,
  changedLines,
  describeChanges,
  hasLyrics,
  isRest,
  moveNote,
  placeOnStaff,
  onlyCorrections,
  readNotes,
  readPassage,
  readPrintedSigns,
  readQuestions,
  readSourceStaves,
  removeQuestion,
  replacePassage,
  setAccidental,
} from './source.mjs'

const offsets = (text) => {
  const start = text.indexOf('{')
  return [...text.matchAll(/(?<![\\a-z])[a-g][a-z]*[',]*(?=[\d\s}])/g)]
    .map((m) => m.index)
    .filter((i) => i > start)
}
const steps = (text) => readNotes(text, offsets(text)).map((n) => n.step)

test('reads octaves as \\relative does', () => {
  assert.deepEqual(steps("\\relative c' { g'8 a bfc c, c'' }"), [11, 12, 13, 7, 21])
})

test('every move changes one pitch only', () => {
  const text = "\\relative c' {\n  g'8 a a16 bfc c4 % g a\n  f'8. e,16 d fb'2\n}\n"
  const places = offsets(text).filter((i) => i < text.indexOf('%') || i > text.indexOf("f'8."))
  const before = readNotes(text, places)
  for (const [i, note] of before.entries())
    for (const by of [-9, -7, -4, -1, 1, 3, 4, 7, 12]) {
      const { text: after, moved } = moveNote(text, places, note.offset, by, ['bfc'])
      const expected = before.map((n, j) => n.step + (i === j ? by : 0))
      assert.deepEqual(readNotes(after, places.map(moved)).map((n) => n.step), expected)
      assert.equal(after.includes('% g a'), true)
    }
})

test('uses the key signature, and moving back restores the marks', () => {
  const text = "\\relative c' { a'4 c d }"
  const places = offsets(text)
  const up = moveNote(text, places, places[0], 1, ['bfc'])
  assert.equal(up.text, "\\relative c' { bfc'4 c d }")
  const back = moveNote(up.text, places.map(up.moved), places[0], -1, ['bfc'])
  assert.equal(back.text, text)
  assert.equal(changedLines(text, up.text).length, 1)
})

test('an accidental changes the name only', () => {
  const text = "\\relative c' { bfc''8. a, }"
  const places = offsets(text)
  for (const { suffix } of ACCIDENTALS.filter((a) => a.suffix !== 'fc')) {
    const { text: after, moved } = setAccidental(text, places[0], suffix)
    assert.equal(after, `\\relative c' { b${suffix}''8. a, }`)
    assert.equal(after[moved(places[1])], 'a')
  }
  assert.equal(setAccidental(text, places[0], 'fc'), undefined)
})

const replace = (text, first, last, typed) => {
  const places = offsets(text)
  const passage = readPassage(text, places, places[first], places[last])
  return passage.problem ? passage : { shown: passage.typed, ...replacePassage(text, passage, typed) }
}

test('replacing notes leaves the others alone', () => {
  const text = "\\relative c' { g'8 a a a16 bfc }"
  const result = replace(text, 0, 1, 'g16 a g fb')
  assert.equal(result.shown, 'g8 a')
  assert.equal(result.text, "\\relative c' { g'16 a g fb a8 a16 bfc }")
  assert.deepEqual(result.difference, [0, 1])
  assert.equal(result.countChange, 2)
  assert.deepEqual(result.added.map((o) => result.text[o]), ['g', 'a', 'g', 'f'])
  assert.equal(result.text.slice(result.moved(text.indexOf('a16'))).startsWith('a16'), true)
})

test('lengths and octaves carry over', () => {
  const text = "\\relative c' { g'8 a r c,4 d }"
  assert.equal(replace(text, 1, 1, 'a16 g').text, "\\relative c' { g'8 a16 g r8 c,4 d }")
  assert.equal(replace(text, 1, 1, "d'").text, "\\relative c' { g'8 d'' r c,,4 d }")
  assert.equal(replace(text, 0, 0, 'g').text, text)
  assert.equal(replace(text, 0, 0, 'r').text, "\\relative c' { r8 a' r c,4 d }")
  assert.equal(replace(text, 2, 3, 'c2').text, "\\relative c' { g'8 a r c,2 }")
})

test('replaces rests, and passages that start or end with one', () => {
  const text = "\\relative c' { g'8 r a, r4 r c'8 }"
  const places = [...text.matchAll(/(?<= )(?:[a-g]|r(?!e))/g)].map((m) => m.index).filter((i) => i > text.indexOf('{'))
  assert.deepEqual(places.map((place) => isRest(text, place)), [false, true, false, true, true, false])
  const change = (first, last, typed) => {
    const passage = readPassage(text, places, places[first], places[last])
    return passage.problem ? passage : { shown: passage.typed, ...replacePassage(text, passage, typed ?? passage.typed) }
  }
  // What the box shows at first changes nothing, but it writes the first length out.
  assert.equal(change(1, 1).shown, 'r8')
  assert.equal(change(1, 2).shown, 'r8 a')
  assert.equal(change(1, 2).text, text.replace('r a', 'r8 a'))
  assert.equal(change(3, 5).shown, 'r4 r c8')
  assert.equal(change(3, 5).text, text)
  assert.equal(change(4, 4).shown, 'r4')
  assert.equal(change(4, 4).text, text.replace('r c', 'r4 c'))

  assert.equal(change(1, 1, 'f').text, "\\relative c' { g'8 f a, r4 r c'8 }")
  assert.equal(change(1, 1, 'r16 g').text, "\\relative c' { g'8 r16 g a,8 r4 r c'8 }")
  assert.equal(change(0, 1, 'g4').text, "\\relative c' { g'4 a,8 r4 r c'8 }")
  assert.equal(change(3, 4, 'r2').text, "\\relative c' { g'8 r a, r2 c'8 }")
  const rests = change(1, 2, 'r8 r')
  assert.equal(rests.text, "\\relative c' { g'8 r8 r r4 r c8 }")
  assert.equal(rests.countChange, -1)
  assert.equal(rests.added.length, 2)
})

test('measures the difference', () => {
  const text = "\\relative c' { g'8. a16 b4 }"
  assert.deepEqual(replace(text, 0, 1, 'g8 a16').difference, [-1, 16])
  assert.deepEqual(replace(text, 0, 1, 'g8 a16 b c').difference, [1, 16])
})

test('explains what it can’t read or replace', () => {
  const text = "\\relative c' { g'8 \\tuplet 3/2 { a8 b c } \\grace d16 e4 }"
  assert.match(replace(text, 0, 1, 'g').problem, /tuplet/)
  assert.match(replace(text, 4, 5, 'g').problem, /grace/)
  assert.equal(replace(text, 1, 3, 'a4 b8').problem, undefined)
  for (const [typed, problem] of [['f#16', /fb/], ['h8', /isn’t a note/], ['g3', /length/], ['gz', /no note/], ['', /at least/]])
    assert.match(replace(text, 0, 0, typed).problem, problem)
})

test('lists added and removed lines', () => {
  assert.deepEqual(changedLines('a\nb\nc', 'a\nx\ny\nc'), [
    { number: 2, before: 'b', after: 'x' },
    { number: 3, before: undefined, after: 'y' },
  ])
  assert.deepEqual(changedLines('a\nb\nc', 'a\nc'), [{ number: 2, before: 'b', after: undefined }])
})

test('describes the changes for a pull request', () => {
  const changes = 'Changed in the score editor:\n\n```diff\n@@ line 2 @@\n-b\n+c\n```\n'
  assert.equal(describeChanges(' ', 'a\nb', 'a\nc'), changes)
  assert.equal(describeChanges('B is flat.\n', 'a\nb', 'a\nc'), `B is flat.\n\n${changes}`)
})

test('tells changes to notes from others', () => {
  const text =
    '% a note\nx = \\relative c\' { \\key a \\ussak g\'8 a-. #(f "c") \\tuplet 3/2 { b c d } }\n\\header { title = "a b" }'
  const change = ([from, to]) => {
    assert.ok(text.includes(from), from)
    return onlyCorrections(text, text.replace(from, () => to))
  }
  assert.equal(onlyCorrections(text, text), true)
  for (const pair of [
    ["g'8 a", "g'16 a( g~ fb) r8 a"],
    ['b c d', 'bfc4 [c8]'],
    [' }\n', '\n}\n'],
  ])
    assert.equal(change(pair), true, pair[1])
  for (const pair of [
    ['b c d', 'b #(system "x") d'],
    ['b c d', 'b $(system "x") d'],
    ['b c d', 'b \\evil d'],
    ['b c d', 'b "x" d'],
    ['b c d', 'b evil d'],
    ['b c d', 'b % d'],
    ['b c d', 'b <c e> d'],
    ['% a note\n', '% a \nnote '],
    ['% a note\n', '% a note '],
    ['(f "c")', '(a "c")'],
    ['(f "c")', '(f "d")'],
    ['"a b"', '"a c"'],
    ['3/2', '3/4'],
    ['a-.', 'a.'],
  ])
    assert.equal(change(pair), false, pair[1])
})

const answer = (text, index = 0) => removeQuestion(text, readQuestions(text)[index])

test('finds the open questions', () => {
  const text = '% \\question "no" c\nx = { \\question "2.8: a \\"b\\" % c" d4 \\question\n  "Second" { c8 c } \\questions "no" }'
  assert.deepEqual(readQuestions(text).map((q) => q.text), ['2.8: a "b" % c', 'Second'])
})

test('removes one mark and keeps the music', () => {
  const text = "\\relative c' {\n  c4 d\n  \\question \"One\" { e8 f } | \\question \"Two\" g4 a\n}"
  const places = [...text.matchAll(/(?<= )[a-g](?=\d| |\n)/g)].map((m) => m.index).filter((i) => i > 14)
  const { text: after, moved } = answer(text)
  assert.equal(after, "\\relative c' {\n  c4 d\n  e8 f | \\question \"Two\" g4 a\n}")
  assert.deepEqual(places.map((p) => after[moved(p)]), places.map((p) => text[p]))
  assert.equal(places.map((p) => text[p]).join(''), 'cdefga')
  assert.equal(moved(undefined), undefined)
  assert.equal(answer(text, 1).text, text.replace('\\question "Two" ', ''))
})

test('keeps braces that something else needs', () => {
  for (const before of [
    "x = \\relative c''",
    '\\transpose c d',
    '\\afterGrace c1',
    '\\tuplet 3/2',
    '\\repeat volta 2',
    '\\alternative {',
    '<<',
    'x =',
  ])
    assert.equal(answer(`${before} \\question "Q" { c8 d } |`).text, `${before} { c8 d } |`, before)
  const comment = 'c4 \\question "Q" { c8 d % e\n } |'
  assert.equal(answer(comment).text, 'c4 { c8 d % e\n } |')
})

test('a correction can answer questions, but not ask or change them', () => {
  const text =
    'x = { \\question "One" { c8 d } | e4 \\question "Two" f \\question "Two" \\tuplet 3/2 { g8 a b } }\ny = { \\bar "|." }'
  const change = (...pairs) => {
    let after = text
    for (const [from, to] of pairs) {
      assert.ok(after.includes(from), from)
      after = after.replace(from, () => to)
    }
    return onlyCorrections(text, after)
  }
  const one = ['\\question "One" { c8 d }', 'c8 e']
  const two = ['\\question "Two" f', 'g']
  const three = ['\\question "Two" \\tuplet', '\\tuplet']
  for (const pairs of [[], [one], [two], [three], [one, two, three], [['\\question "One" {', '{']]])
    assert.equal(change(...pairs), true, JSON.stringify(pairs))
  for (const [index] of [0, 1, 2].entries()) assert.equal(onlyCorrections(text, answer(text, index).text), true)
  for (const pair of [
    ['"One"', '"Other"'],
    ['"One"', '#(system "x")'],
    ['"One" { c8 d }', '"One" c8 d'],
    ['\\question "One" { c8 d }', '{ c8 d'],
    ['\\question "One" { c8 d }', 'c8 d }'],
    ['\\question "One"', '"One"'],
    ['\\question "One"', '\\question'],
    ['\\question "One"', '\\evil "One"'],
    ['\\question "One"', '\\question "One" \\question "One"'],
    ['e4', '\\question "New" e4'],
    ['{ g8 a b }', 'g8 a b'],
    ['\\tuplet 3/2 ', ''],
    ['\\bar "|."', ''],
    ['"|."', ''],
  ])
    assert.equal(change(pair), false, pair.join(' -> '))
  assert.equal(onlyCorrections(answer(text).text, text), false)
})

test('finds the staff of the source that a note is on', () => {
  const text = `% \\sourceStaff "9.9"
one = { \\sourceStaff "1.1" c4 d | \\sourceStaff "1.2" e f }
two = { g a }
three = { \\sourceStaff "1.2" b c' \\sourceStaff "none" r4 }`
  const place = (note) => text.indexOf(note, text.indexOf('one'))
  const notes = ['c4', 'd |', 'e f', 'f }', 'g a', 'a }', "b c'", "c' ", 'r4'].map(place)
  const staves = readSourceStaves(text, [...notes].reverse())
  assert.deepEqual(
    notes.map((note) => staves.get(note)?.staff),
    ['1.1', '1.1', '1.2', '1.2', undefined, undefined, '1.2', '1.2', 'none'],
  )
  assert.deepEqual(
    notes.slice(2, 8).map((note) => staves.get(note)?.along),
    [0, 1 / 3, undefined, undefined, 2 / 3, 1],
  )
  // The mark moves with the music.
  const longer = text.replace('c4', "c8 c d'2 e, f g")
  assert.equal(readSourceStaves(longer, [longer.indexOf('e f }')]).get(longer.indexOf('e f }')).staff, '1.2')
})

test('finds notes on a staff that is read from either side', () => {
  const box = [0.25, 0.1, 0.75, 0.2]
  assert.deepEqual(placeOnStaff(box, [0, 0.25]), [0.25, 0.375])
  assert.deepEqual(placeOnStaff(box, [0, 0.25], 'rtl'), [0.625, 0.75])
  assert.deepEqual(placeOnStaff(box, [1, 1], 'rtl'), [0.25, 0.25])
})

test('finds the sign of the source that a note is on', () => {
  const signs = { 1.1: [[0.1, 0.2, 1], [0.2, 0.3, 2], [0.4, 0.5, 0], [0.5, 0.6, 1], [0.7, 0.8, 1]] }
  const read = (text, signs) => {
    const offsets = [...text.matchAll(/[a-gr]\d/g)].map(({ index }) => index)
    const places = readSourceStaves(text, offsets, signs)
    return offsets.map((offset) => places.get(offset).span?.[0])
  }
  // A tied note is still the same one, and rests in a row are one.
  assert.deepEqual(read('\\sourceStaff "1.1" c4( d8 e8~ | e4) r4 | r2 f4', signs), [0.1, 0.2, 0.2, 0.2, 0.5, 0.5, 0.7])
  // With a note too many, they are spread over the signs, but a mark can say where to go on.
  assert.deepEqual(read('\\sourceStaff "1.1" c4 g4 d8 e8 r4 f4', signs), [0.1, 0.2, 0.2, 0.2, 0.5, 0.7])
  assert.deepEqual(read('\\sourceStaff "1.1" c4 g4 \\sourceStaff "1.1:2" d8 e8 r4 f4', signs), [0.1, 0.1, 0.2, 0.2, 0.5, 0.7])
  assert.deepEqual(read('\\sourceStaff "1.1" c4 d8', {}), [undefined, undefined])
})

test('finds the signs in a PDF that Neanes made', async () => {
  const width = { '\ue0a0': 500, '\ue000': 1000, '\uf009': 300, '\ue0f0': 0, '\ue0e0': 500, '\ue138': 200, α: 400 }
  const item = (str, x, width) => ({ str, width, transform: [20, 0, 0, 20, x, 500] })
  const page = {
    getViewport: () => ({ width: 500, height: 1000 }),
    getOperatorList: async () => ({
      fnArray: [1, 44],
      argsArray: [null, [[-5, ...Object.entries(width).map(([unicode, width]) => ({ unicode, width }))]]],
    }),
    // A vareia with its sign, a hyporoe and a gorgon, a word, and a pause with a martyria after a gap.
    getTextContent: async () => ({
      items: [item('\ue0a0\ue000', 50, 30), item('\uf009', 100, 6), item('\ue0f0', 100, 0), item('α', 100, 8), item('\ue0e0 \ue138', 150, 24)],
    }),
  }
  const signs = await readPrintedSigns({ numPages: 1, getPage: async () => page }, { showText: 44 })
  const round = (x) => Math.round(1000 * x) / 1000
  assert.deepEqual(signs.map(({ left, right }) => [round(left), round(right)]), [[0.1, 0.16], [0.2, 0.212], [0.3, 0.32], [0.34, 0.348]])
  assert.deepEqual([signs[0].page, round(signs[0].top), round(signs[0].bottom)], [1, 0.468, 0.532])
})

test('knows whether there are lyrics', () => {
  assert.equal(hasLyrics('\\new Lyrics \\lyricsto "Melody" { _ }'), false)
  assert.equal(hasLyrics('\\new Lyrics \\lyricsto "Melody" { Bin ce -- fâ }'), true)
})

test('leaves chords alone', () => {
  const text = "\\relative c' { <c e>4 d }"
  assert.equal(moveNote(text, [text.indexOf('d }')], text.indexOf('d }'), 1), undefined)
})

test('every score agrees with the file that says where its staves are', () => {
  const root = new URL('../', import.meta.url)
  for (const name of globSync('scores/*/*.staves.json', { cwd: root })) {
    const { source, photos, pages, link, file, sha256, direction, staves, signs = {} } = JSON.parse(readFileSync(new URL(name, root), 'utf8'))
    const score = readFileSync(new URL(name.replace('.staves.json', '.ly'), root), 'utf8')
    for (const text of photos ? [source] : [source, link, file])
      assert.ok(text && score.includes(`"${text}"`), `${name}: ${text}`)
    if (photos) {
      assert.deepEqual(Object.keys(photos), Object.keys(pages))
      for (const [page, photo] of Object.entries(photos)) {
        assert.match(photo, new RegExp(`^manuscripts/[\\w/-]+/${page}\\.jpg$`))
        assert.ok(existsSync(new URL(photo, root)), `${name}: there is no ${photo}`)
      }
    } else assert.match(sha256, /^[0-9a-f]{64}$/)
    assert.ok(direction === undefined || direction === 'rtl', `${name}: ${direction}`)
    for (const [, staff] of score.matchAll(/^[^%\n]*?\\sourceStaff "(.*?)(?::\d+)?"/gm))
      assert.ok(staff === 'none' || staves[staff], `${name} has no staff ${staff}`)
    assert.deepEqual(Object.keys(signs).filter((staff) => !staves[staff]), [])
    // Notes as LilyPond would report them: not those in words, comments, commands or other variables.
    const plain = score.replace(/%[^\n]*|"(?:\\.|[^"\\])*"|\\[a-zA-Z]+/g, (found) => ' '.repeat(found.length))
    const offsets = [...score.matchAll(/\\relative[^{]*\{[^]*?^\}/gm)].flatMap(({ index, 0: block }) => {
      const start = index + block.indexOf('{')
      return [...plain.slice(start, index + block.length).matchAll(/(?<![a-zA-Z])(?:[a-g][a-z]*|[rR])(?![a-zA-Z])/g)]
        .map((note) => start + note.index)
    })
    for (const [offset, { staff, expected, counted }] of readSourceStaves(score, offsets, signs))
      assert.equal(counted, expected, `${name}, line ${score.slice(0, offset).split('\n').length}: the signs of ${staff} have ${expected} notes, and the score has ${counted}. Name a sign in the mark, such as "${staff}:7", or correct the .staves.json`)
  }
})
