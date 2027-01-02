// Lets readers send corrections from the website. It runs on Cloudflare Workers.
//
// A reader signs in with GitHub, only to show who they are. Then our GitHub App puts the
// corrected score on a new branch and opens a pull request, with the reader as the author of the
// commit. Corrections to a score in an open pull request are committed there instead, but only for
// the people in EDITORS. Nothing is stored here: the reader's browser keeps a signed note of who they are.

import { describeChanges, onlyCorrections } from '../source.mjs'

const API = 'https://api.github.com'
const SIGN_IN_SECONDS = 10 * 60
const SESSION_SECONDS = 8 * 60 * 60
const LARGEST_REQUEST = 1_000_000
const LONGEST_NOTE = 2000
const OPEN_PER_READER = 5
const OPEN_IN_ALL = 40
const COOKIE = '__Host-sign-in'
const EDITORS = '.github/score-editors.txt' // on the main branch
const LIST_SECONDS = 60 // how long the list of pull requests is kept

/** Why something can't be done, for the reader. */
class Problem extends Error {
  constructor(status, message) {
    super(message)
    this.status = status
  }
}

const utf8 = new TextEncoder()
const toBase64 = (bytes) => btoa(Array.from(bytes, (byte) => String.fromCharCode(byte)).join(''))
const fromBase64 = (text) => Uint8Array.from(atob(text), (c) => c.charCodeAt(0))
const toUrl = (bytes) =>
  toBase64(bytes).replaceAll('+', '-').replaceAll('/', '_').replaceAll('=', '')
const fromUrl = (text) => fromBase64(text.replaceAll('-', '+').replaceAll('_', '/'))
const random = () => toUrl(crypto.getRandomValues(new Uint8Array(32)))
const now = () => Math.floor(Date.now() / 1000)

/** A key for one purpose, made from the app's client secret, so that there is no third secret. */
async function signingKey(env, purpose) {
  const secret = utf8.encode(env.GITHUB_CLIENT_SECRET)
  const algorithm = { name: 'HMAC', hash: 'SHA-256' }
  const base = await crypto.subtle.importKey('raw', secret, algorithm, false, ['sign'])
  const key = await crypto.subtle.sign('HMAC', base, utf8.encode(`treasury-editor ${purpose}`))
  return crypto.subtle.importKey('raw', key, algorithm, false, ['sign', 'verify'])
}

async function seal(env, purpose, value, seconds) {
  const body = toUrl(utf8.encode(JSON.stringify({ ...value, expires: now() + seconds })))
  const signature = await crypto.subtle.sign('HMAC', await signingKey(env, purpose), utf8.encode(body))
  return `${body}.${toUrl(new Uint8Array(signature))}`
}

/** What `seal` was given, or undefined if someone else made it or it is too old. */
async function unseal(env, purpose, sealed) {
  try {
    const [body, signature] = sealed.split('.')
    const key = await signingKey(env, purpose)
    if (!(await crypto.subtle.verify('HMAC', key, fromUrl(signature), utf8.encode(body)))) return
    const value = JSON.parse(new TextDecoder().decode(fromUrl(body)))
    return value.expires > now() ? value : undefined
  } catch {
    return undefined
  }
}

// Signing in ---------------------------------------------------------------------------------

const redirect = (location, cookie) =>
  new Response(null, {
    status: 302,
    headers: { Location: String(location), 'Set-Cookie': cookie, 'Cache-Control': 'no-store' },
  })
const cookie = (value, seconds) =>
  `${COOKIE}=${value}; Path=/; Max-Age=${seconds}; Secure; HttpOnly; SameSite=Lax`
const callback = (url) => new URL('/callback', url).href

/** Send the reader to GitHub. `nonce` is from the editor, which gets it back afterwards. */
async function signIn(url, env) {
  const nonce = url.searchParams.get('nonce') ?? ''
  if (!/^[\w-]{20,100}$/.test(nonce)) throw new Problem(400, 'Start from the editor.')
  const state = random()
  const verifier = random()
  const challenge = await crypto.subtle.digest('SHA-256', utf8.encode(verifier))
  const github = new URL('https://github.com/login/oauth/authorize')
  github.search = new URLSearchParams({
    client_id: env.GITHUB_CLIENT_ID,
    redirect_uri: callback(url),
    state,
    code_challenge: toUrl(new Uint8Array(challenge)),
    code_challenge_method: 'S256',
  })
  const pending = await seal(env, 'sign-in', { nonce, state, verifier }, SIGN_IN_SECONDS)
  return redirect(github, cookie(pending, SIGN_IN_SECONDS))
}

/** GitHub sends the reader back here. Send them on to the editor with a session. */
async function finishSignIn(request, url, env) {
  const cookies = (request.headers.get('Cookie') ?? '').split(/;\s*/)
  const sealed = cookies.find((c) => c.startsWith(`${COOKIE}=`))?.slice(COOKIE.length + 1)
  const pending = await unseal(env, 'sign-in', sealed ?? '')
  // The answer is after the #, which browsers don't send to servers.
  const answer = (values) =>
    redirect(`${env.EDITOR_URL}#${new URLSearchParams(values)}`, cookie('', 0))
  if (!pending || url.searchParams.get('state') !== pending.state)
    return answer({ problem: 'Signing in took too long, or started in another window. Try again.' })
  const { nonce, verifier } = pending
  const code = url.searchParams.get('code')
  if (!code) return answer({ nonce, problem: 'You didn’t sign in, so nothing was sent.' })
  try {
    const response = await fetch('https://github.com/login/oauth/access_token', {
      method: 'POST',
      headers: { Accept: 'application/json', 'Content-Type': 'application/json' },
      body: JSON.stringify({
        client_id: env.GITHUB_CLIENT_ID,
        client_secret: env.GITHUB_CLIENT_SECRET,
        code,
        redirect_uri: callback(url),
        code_verifier: verifier,
      }),
    })
    const { access_token: token } = await response.json()
    if (!token) throw new Error('no token')
    // Only to ask who this is. The token isn't kept.
    const { id, login } = await github(token, 'GET', '/user')
    if (!Number.isSafeInteger(id) || typeof login !== 'string') throw new Error('no user')
    const session = await seal(env, 'session', { id, login }, SESSION_SECONDS)
    return answer({ nonce, session, login })
  } catch (error) {
    console.error('sign-in', error.message)
    return answer({ nonce, problem: 'GitHub couldn’t sign you in. Try again.' })
  }
}

// GitHub -------------------------------------------------------------------------------------

async function github(token, method, path, body) {
  const response = await fetch(API + path, {
    method,
    headers: {
      Accept: 'application/vnd.github+json',
      Authorization: `Bearer ${token}`,
      'User-Agent': 'treasury-editor',
      'X-GitHub-Api-Version': '2022-11-28',
    },
    body: body && JSON.stringify(body),
  })
  if (response.ok) return response.status === 204 ? undefined : response.json()
  const { message } = await response.json().catch(() => ({}))
  console.error('github', method, path, response.status, message)
  const error = new Problem(502, 'GitHub couldn’t do this. Try again later.')
  error.github = response.status
  throw error
}

/** The app's private key. GitHub's file is in PKCS #1, and browsers' code wants PKCS #8. */
export function readPrivateKey(pem) {
  const der = fromBase64(pem.replace(/-----[^-]+-----|\s|\\n/g, ''))
  if (!pem.includes('BEGIN RSA PRIVATE KEY')) return der
  const wrap = (tag, content) => {
    // The length has to be as short as possible: Cloudflare refuses the key otherwise.
    const size = []
    for (let rest = content.length; rest; rest >>= 8) size.unshift(rest & 255)
    const length = content.length < 128 ? size : [0x80 | size.length, ...size]
    return Uint8Array.from([tag, ...length, ...content])
  }
  const version = [2, 1, 0]
  const rsa = [0x30, 13, 6, 9, 0x2a, 0x86, 0x48, 0x86, 0xf7, 13, 1, 1, 1, 5, 0]
  return wrap(0x30, [...version, ...rsa, ...wrap(4, der)])
}

/** A token for our app, for this repository only. It lasts an hour. */
async function appToken(env) {
  const algorithm = { name: 'RSASSA-PKCS1-v1_5', hash: 'SHA-256' }
  const pem = readPrivateKey(env.GITHUB_PRIVATE_KEY)
  const key = await crypto.subtle.importKey('pkcs8', pem, algorithm, false, ['sign'])
  const part = (value) => toUrl(utf8.encode(JSON.stringify(value)))
  const claims = { iat: now() - 60, exp: now() + 300, iss: env.GITHUB_CLIENT_ID }
  const unsigned = `${part({ alg: 'RS256', typ: 'JWT' })}.${part(claims)}`
  const signature = await crypto.subtle.sign(algorithm.name, key, utf8.encode(unsigned))
  const { token } = await github(
    `${unsigned}.${toUrl(new Uint8Array(signature))}`,
    'POST',
    `/app/installations/${env.GITHUB_INSTALLATION_ID}/access_tokens`,
    {
      repositories: [env.REPOSITORY.split('/')[1]],
      permissions: { contents: 'write', pull_requests: 'write' },
    },
  )
  return token
}

// Pull requests ------------------------------------------------------------------------------

const OPEN_PULLS = `query($owner: String!, $name: String!) {
  repository(owner: $owner, name: $name) {
    pullRequests(states: OPEN, first: 100, orderBy: { field: CREATED_AT, direction: DESC }) {
      nodes {
        number title url headRefName headRefOid isCrossRepository
        files(first: 100) { nodes { path changeType } }
      }
    }
  }
}`

/** The scores that a pull request changes, or whose staves in the source it changes, as that shows too. */
function changedScores(files) {
  const deleted = files.filter((file) => file.changeType === 'DELETED').map((file) => file.path)
  const scores = files
    .filter((file) => !deleted.includes(file.path))
    .map((file) => file.path.match(/^scores\/([a-z0-9-]+\/[a-z0-9_-]+)(?:\.ly|\.staves\.json)$/)?.[1])
    .filter(Boolean)
    .map((name) => `${name}.ly`)
  return [...new Set(scores)].filter((path) => !deleted.includes(`scores/${path}`))
}

/** The open pull requests with scores, except those from forks: they aren't ours to change. */
async function openPulls(token, env) {
  const [owner, name] = env.REPOSITORY.split('/')
  const { data } = await github(token, 'POST', '/graphql', {
    query: OPEN_PULLS,
    variables: { owner, name },
  })
  const pulls = data?.repository?.pullRequests?.nodes
  if (!pulls) throw new Problem(502, 'GitHub couldn’t do this. Try again later.')
  return pulls
    .filter((pull) => !pull.isCrossRepository && pull.headRefName !== env.BRANCH)
    .map((pull) => ({
      number: pull.number,
      title: pull.title,
      url: pull.url,
      branch: pull.headRefName,
      commit: pull.headRefOid,
      // Where the editor reads the files of that commit.
      files: `https://raw.githubusercontent.com/${env.REPOSITORY}/${pull.headRefOid}/`,
      changed: changedScores(pull.files?.nodes ?? []),
    }))
    .filter((pull) => pull.changed.length)
}

let listed = { until: 0 } // the last list of pull requests, while this copy of the function runs

/** For the menu of the editor. Anyone may ask, so GitHub isn't asked each time. */
async function listPulls(env) {
  if (listed.until <= now())
    listed = { pulls: await openPulls(await appToken(env), env), until: now() + LIST_SECONDS }
  return listed.pulls
}

/** Whether a reader is on the list of people who can add to pull requests. */
async function isEditor(token, env, login) {
  const file = await github(
    token,
    'GET',
    `/repos/${env.REPOSITORY}/contents/${EDITORS}?ref=${env.BRANCH}`,
  )
  const names = readContent(file)
    .split('\n')
    .map((line) => line.replace(/#.*/, '').trim().toLowerCase())
  return names.includes(login.toLowerCase())
}

// Corrections --------------------------------------------------------------------------------

const readContent = (file) => new TextDecoder().decode(fromBase64(file.content.replace(/\s/g, '')))

/** The reader's note, as plain text: GitHub would act on mentions and on "fixes #1". */
function quote(note) {
  if (!note) return ''
  const longest = Math.max(2, ...[...note.matchAll(/`+/g)].map((ticks) => ticks[0].length))
  const fence = '`'.repeat(longest + 1)
  return `${fence}text\n${note}\n${fence}`
}

/** The reader's note for a commit message. GitHub would act on mentions and on "fixes #1" there too,
 * also with a link or GH-1, so something invisible goes in between. */
const defuse = (note) => note.replace(/[@#]|:(?=\/\/)|\bGH(?=-\d)/gi, '$&\u200b')

async function readCorrection(request) {
  const text = await request.text()
  if (text.length > LARGEST_REQUEST) throw new Problem(413, 'That score is too long to send.')
  let correction
  try {
    correction = JSON.parse(text)
  } catch {
    correction = undefined
  }
  const fields = ['path', 'before', 'after', 'title', 'note']
  if (!correction || fields.some((name) => typeof correction[name] !== 'string'))
    throw new Problem(400, 'The correction can’t be read.')
  if (!/^[a-z0-9-]+\/[a-z0-9_-]+\.ly$/.test(correction.path))
    throw new Problem(400, 'That isn’t the path of a score.')
  if (!['undefined', 'string'].includes(typeof correction.branch))
    throw new Problem(400, 'The correction can’t be read.')
  if (correction.note.length > LONGEST_NOTE) throw new Problem(400, 'The note is too long.')
  // GitHub would act on some of the other characters.
  const title = correction.title.replace(/[^\p{L}\p{M}\p{N} .,’'“”"()–-]/gu, '').trim().slice(0, 200)
  if (!title) throw new Problem(400, 'The correction needs a title.')
  return { ...correction, title, note: correction.note.trim() }
}

const authorOf = (reader) => ({
  name: reader.login,
  email: `${reader.id}+${reader.login}@users.noreply.github.com`,
})

/** Stop if the score on GitHub isn't the one that the reader changed. */
function compare(file, before, after, advice) {
  const current = readContent(file)
  if (current === after) throw new Problem(409, 'This correction has been made already.')
  if (current !== before)
    throw new Problem(
      409,
      `This score has changed since you opened it. ${advice}, so that your correction doesn’t undo someone else’s.`,
    )
}

/** Commit a correction to the pull request that the score is in. */
async function addToPull(token, env, reader, { branch, path, before, after, title, note }) {
  const [allowed, pulls] = await Promise.all([
    isEditor(token, env, reader.login).catch((error) => {
      if (error.github === 404) return false
      throw error
    }),
    openPulls(token, env),
  ])
  if (!allowed)
    throw new Problem(
      403,
      'Only the people on the list of score editors can add to an open pull request. You can write your correction as a comment there.',
    )
  const pull = pulls.find((p) => p.branch === branch)
  if (!pull) throw new Problem(404, 'That pull request isn’t open any more.')
  if (!pull.changed.includes(path)) throw new Problem(400, 'That score isn’t in this pull request.')

  const file = `/repos/${env.REPOSITORY}/contents/scores/${path}`
  const latest = await github(token, 'GET', `${file}?ref=${encodeURIComponent(branch)}`)
  compare(latest, before, after, 'Reload the page in a minute to get the latest version')
  // GitHub refuses this if the file isn't the version that was compared.
  await github(token, 'PUT', file, {
    message: `${title}\n\n${describeChanges(defuse(note), before, after)}`,
    content: toBase64(utf8.encode(after)),
    sha: latest.sha,
    branch,
    author: authorOf(reader),
  })
  listed = { until: 0 }
  return { url: pull.url }
}

async function correct(request, env) {
  const [, sealed] = (request.headers.get('Authorization') ?? '').match(/^Bearer (\S+)$/) ?? []
  const reader = await unseal(env, 'session', sealed ?? '')
  if (!reader) throw new Problem(401, 'Sign in again to send this.')
  const correction = await readCorrection(request)
  const { path, before, after, title, note } = correction
  if (before === after) throw new Problem(400, 'There are no changes to send.')
  if (!onlyCorrections(before, after))
    throw new Problem(400, 'Only notes, rests, ties, slurs and beams can be corrected here, and questions answered.')

  const token = await appToken(env)
  if (correction.branch !== undefined && correction.branch !== env.BRANCH)
    return addToPull(token, env, reader, correction)
  const repository = `/repos/${env.REPOSITORY}`
  const file = `${repository}/contents/scores/${path}`
  const [published, pulls] = await Promise.all([
    github(token, 'GET', `${file}?ref=${env.BRANCH}`).catch((error) => {
      throw error.github === 404 ? new Problem(404, 'That score isn’t published.') : error
    }),
    github(token, 'GET', `${repository}/pulls?state=open&per_page=100`),
  ])
  compare(published, before, after, 'Reload the page in a few minutes to get the latest version')
  const ours = pulls.map((pull) => pull.head.ref).filter((ref) => /^correct-u\d+-/.test(ref))
  if (ours.filter((ref) => ref.startsWith(`correct-u${reader.id}-`)).length >= OPEN_PER_READER)
    throw new Problem(429, 'You have several corrections waiting. Send more when they’ve been looked at.')
  if (ours.length >= OPEN_IN_ALL)
    throw new Problem(429, 'Many corrections are waiting to be looked at. Try again another day.')

  const { object } = await github(token, 'GET', `${repository}/git/ref/heads/${env.BRANCH}`)
  const stem = path.split('/')[1].replace(/\.ly$/, '')
  const time = new Date().toISOString().replace(/\D/g, '').slice(0, 14)
  const branch = `correct-u${reader.id}-${stem}-${time}`
  await github(token, 'POST', `${repository}/git/refs`, {
    ref: `refs/heads/${branch}`,
    sha: object.sha,
  })
  try {
    // GitHub refuses this if the file isn't the version that was compared.
    await github(token, 'PUT', file, {
      message: title,
      content: toBase64(utf8.encode(after)),
      sha: published.sha,
      branch,
      author: authorOf(reader),
    })
    const sender = `Sent from the website by [${reader.login}](https://github.com/${reader.login}).`
    const pull = await github(token, 'POST', `${repository}/pulls`, {
      title,
      body: `${sender}\n\n${describeChanges(quote(note), before, after)}`,
      head: branch,
      base: env.BRANCH,
    })
    return { url: pull.html_url }
  } catch (error) {
    await github(token, 'DELETE', `${repository}/git/refs/heads/${branch}`).catch(() => {})
    throw error
  }
}

export default {
  async fetch(request, env) {
    const url = new URL(request.url)
    const editor = new URL(env.EDITOR_URL).origin
    const headers = {
      'Access-Control-Allow-Origin': editor,
      'Cache-Control': 'no-store',
      Vary: 'Origin',
    }
    try {
      if (request.method === 'GET' && url.pathname === '/sign-in') return await signIn(url, env)
      if (request.method === 'GET' && url.pathname === '/callback')
        return await finishSignIn(request, url, env)
      if (request.method === 'GET' && url.pathname === '/pulls')
        return Response.json(await listPulls(env), { headers })
      if (url.pathname !== '/correction') throw new Problem(404, 'There is nothing here.')
      if (request.headers.get('Origin') !== editor)
        throw new Problem(403, 'Only the editor can do this.')
      if (request.method === 'OPTIONS')
        return new Response(null, {
          status: 204,
          headers: {
            ...headers,
            'Access-Control-Allow-Headers': 'Authorization, Content-Type',
            'Access-Control-Allow-Methods': 'POST',
            'Access-Control-Max-Age': '86400',
          },
        })
      if (request.method !== 'POST') throw new Problem(405, 'There is nothing here.')
      return Response.json(await correct(request, env), { headers })
    } catch (error) {
      if (!(error instanceof Problem)) console.error(error.stack)
      const problem = error instanceof Problem ? error.message : 'Something went wrong. Try again later.'
      return Response.json({ problem }, { status: error.status ?? 500, headers })
    }
  },
}
