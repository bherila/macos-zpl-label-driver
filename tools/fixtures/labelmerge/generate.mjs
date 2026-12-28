#!/usr/bin/env node
/**
 * Regenerate Fixtures/labelmerge with LabelMerge's own PDF code.
 *
 *   node tools/fixtures/labelmerge/generate.mjs --labelmerge <checkout> --check
 *   node tools/fixtures/labelmerge/generate.mjs --labelmerge <checkout> --replace
 *
 * Development only. It imports src/lib/{layout,pdf}.ts from a LabelMerge checkout with
 * installed dependencies, never writes to that checkout, opens no network connection and has no
 * printer path. Ordinary builds and CI use the committed PDFs and do not run it.
 */
import { execFileSync } from 'node:child_process'
import { createHash } from 'node:crypto'
import { mkdtempSync, mkdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs'
import { createRequire } from 'node:module'
import { tmpdir } from 'node:os'
import path from 'node:path'
import { fileURLToPath, pathToFileURL } from 'node:url'
import { crc32, deflateSync } from 'node:zlib'

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../../..')
const output = path.join(root, 'Fixtures/labelmerge')
const argument = (name) => {
  const index = process.argv.indexOf(name)
  return index < 0 ? undefined : process.argv[index + 1]
}
const checkout = argument('--labelmerge')
const replace = process.argv.includes('--replace')
if (!checkout || replace === process.argv.includes('--check')) {
  console.error('usage: generate.mjs --labelmerge <checkout> (--check | --replace)')
  process.exit(2)
}

// The recorded commit must describe the code that ran.
const git = (...args) => execFileSync('git', ['-C', checkout, ...args], { encoding: 'utf8' }).trim()
const sources = ['src/lib', 'package.json', 'pnpm-lock.yaml']
if (git('status', '--porcelain', '--', ...sources) !== '') {
  console.error('LabelMerge has uncommitted changes in its PDF sources; refusing to record a commit for them.')
  process.exit(1)
}
const commit = git('rev-parse', 'HEAD')

const requireFrom = createRequire(path.join(path.resolve(checkout), 'package.json'))
const pdfLibVersion = JSON.parse(readFileSync(requireFrom.resolve('pdf-lib/package.json'), 'utf8')).version
const { runnerImport } = await import(pathToFileURL(path.join(checkout, 'node_modules/vite/dist/node/index.js')).href)
const cacheDir = mkdtempSync(path.join(tmpdir(), 'labelmerge-fixtures-'))
const load = async (file) => (await runnerImport(path.join(path.resolve(checkout), file), {
  root: path.resolve(checkout), configFile: false, envFile: false, cacheDir, logLevel: 'error',
})).module

// pdf-lib stamps the current time; nothing else in these files varies between runs.
const RealDate = Date
const FIXED = RealDate.UTC(2026, 0, 1)
globalThis.Date = class extends RealDate {
  constructor(...args) { super(...(args.length ? args : [FIXED])) }
  static now() { return FIXED }
}

const files = new Map()
try {
  const { DEFAULT_SETTINGS, buildJob } = await load('src/lib/layout.ts')
  const { imagePdf, labelsPdf } = await load('src/lib/pdf.ts')

  const job = (labels, settings) => {
    const built = buildJob(labels.join('\n\n'), { ...DEFAULT_SETTINGS, parserMode: 'blocks', ...settings })
    if (built.error || built.labelCount !== labels.length) throw new Error(built.error ?? 'Labels were split differently.')
    return built
  }
  const labels = async (built, letterProof = false) => {
    const result = await labelsPdf(built, undefined, letterProof)
    if (result.replacedLabels.length || result.embeddedFonts) throw new Error('Fixture text must use the standard fonts.')
    return result.bytes
  }

  // Fictional names, streets and places. Every label differs in line count or text.
  const parcels = [
    'Fictional Recipient One\n101 Example Street\nSuite 1\nSampletown, ZZ 00001',
    'Fictional Recipient Two\nImaginary Goods Department\n202 Placeholder Avenue\nTestville, ZZ 00002',
  ]
  const thermal = job(parcels, { sheet: 'thermal-4x6', fontSize: 24, boldFirstLine: true })
  files.set('thermal-4x6.pdf', await labels(thermal))
  files.set('letter-proof-4x6.pdf', await labels(thermal, true))

  const six = [
    'Fictional Recipient A\n1 Example Street\nSampletown, ZZ 00001',
    'Fictional Recipient B\nUnit 2\n2 Placeholder Avenue\nTestville, ZZ 00002',
    'Fictional Recipient C\n3 Imaginary Lane\nMockford, ZZ 00003',
    'Fictional Recipient D\nSpecimen Company\nFloor 4\n4 Example Street\nSampletown, ZZ 00004',
    'Fictional Recipient E\n5 Placeholder Avenue\nTestville, ZZ 00005',
    'Fictional Recipient F\nDock 6\n6 Imaginary Lane\nMockford, ZZ 00006',
  ]
  const sheet = job(six, { sheet: '5164', fontSize: 14, boldFirstLine: true })
  files.set('avery-5164.pdf', await labels(sheet))
  // The same job through the same code, with each label as its own page. LabelMerge has no 4 x 3 1/3
  // inch thermal stock, so only the sheet geometry is replaced. This is the reference for each region.
  const { labelWidth, labelHeight } = sheet.spec
  files.set('avery-5164-one-up.pdf', await labels({
    ...sheet,
    pageCount: six.length,
    spec: { ...sheet.spec, columns: 1, rows: 1, leftMargin: 0, topMargin: 0, pageWidth: labelWidth, pageHeight: labelHeight },
  }))

  // LabelMerge's designed and uploaded labels are pictures of the printer's dots: at 8 dots/mm it
  // rounds 812.8 x 1219.2 down to 812 x 1219. A browser canvas exports 8-bit RGBA.
  const png = dotPicture(812, 1219)
  files.set('image-4x6.pdf', await imagePdf([png], 4, 6))
  files.set('image-letter-proof-4x6.pdf', await imagePdf([png], 4, 6, true))
} finally {
  globalThis.Date = RealDate
  rmSync(cacheDir, { recursive: true, force: true })
}

/** Bars 1 to 4 dots wide with matching gaps, repeated across the label, plus blocks near each corner. */
function dotPicture(width, height) {
  const black = (x, y) => {
    if (y >= 300 && y < 500 && x >= 20 && x < 780) {
      const phase = (x - 20) % 20
      return phase < 1 || (phase >= 2 && phase < 4) || (phase >= 6 && phase < 9) || (phase >= 12 && phase < 16)
    }
    const nearLeft = x >= 10 && x < 40, nearRight = x >= 742 && x < 802
    const nearTop = y >= 10 && y < 50, nearBottom = y >= 1129 && y < 1209
    return (nearLeft && nearTop) || (nearRight && nearTop) || (nearLeft && nearBottom)
  }
  const raw = Buffer.alloc((width * 4 + 1) * height, 0xff)
  for (let y = 0; y < height; y++) {
    const start = y * (width * 4 + 1)
    raw[start] = 0
    for (let x = 0; x < width; x++) if (black(x, y)) raw.fill(0, start + 1 + x * 4, start + 4 + x * 4)
  }
  const chunk = (type, data) => {
    const body = Buffer.concat([Buffer.from(type, 'latin1'), data])
    const framed = Buffer.alloc(body.length + 8)
    framed.writeUInt32BE(data.length, 0)
    body.copy(framed, 4)
    framed.writeUInt32BE(crc32(body), body.length + 4)
    return framed
  }
  const header = Buffer.alloc(13)
  header.writeUInt32BE(width, 0)
  header.writeUInt32BE(height, 4)
  header.set([8, 6, 0, 0, 0], 8)
  return new Uint8Array(Buffer.concat([
    Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]),
    chunk('IHDR', header), chunk('IDAT', deflateSync(raw)), chunk('IEND', Buffer.alloc(0)),
  ]))
}

const manifest = {
  schemaVersion: 1,
  license: 'MIT',
  provenance: 'Fictional content rendered by LabelMerge\'s own PDF code; generated by tools/fixtures/labelmerge/generate.mjs',
  source: { repository: 'https://github.com/bherila/labelmerge', commit, files: ['src/lib/layout.ts', 'src/lib/pdf.ts', 'src/lib/sheets.ts'], pdfLib: pdfLibVersion },
  physicalQualification: 'not-run',
  fixtures: [...files].map(([name, bytes]) => ({
    path: `Fixtures/labelmerge/${name}`,
    bytes: bytes.length,
    sha256: createHash('sha256').update(bytes).digest('hex'),
    ...describe(name),
  })),
}
/** Page size in points and, for each label, its [x, y, width, height] from the page's top-left corner in points. */
function describe(name) {
  switch (name) {
    case 'thermal-4x6.pdf': return { call: 'labelsPdf(thermal-4x6)', pageCount: 2, pageSize: [288, 432], labels: [[0, 0, 288, 432]] }
    case 'letter-proof-4x6.pdf': return { call: 'labelsPdf(thermal-4x6, letterProof)', pageCount: 2, pageSize: [612, 792], labels: [[162, 180, 288, 432]] }
    case 'avery-5164.pdf': return {
      call: 'labelsPdf(5164)', pageCount: 1, pageSize: [612, 792],
      labels: [36, 276, 516].flatMap((y) => [11.25, 312.75].map((x) => [x, y, 288, 240])),
    }
    case 'avery-5164-one-up.pdf': return { call: 'labelsPdf(5164 job, one label per page)', pageCount: 6, pageSize: [288, 240], labels: [[0, 0, 288, 240]] }
    case 'image-4x6.pdf': return { call: 'imagePdf(4 x 6)', pageCount: 1, pageSize: [288, 432], labels: [[0, 0, 288, 432]] }
    case 'image-letter-proof-4x6.pdf': return { call: 'imagePdf(4 x 6, letterProof)', pageCount: 1, pageSize: [612, 792], labels: [[162, 180, 288, 432]] }
    default: throw new Error(`Undescribed fixture ${name}`)
  }
}
const json = JSON.stringify(manifest, null, 2).replace(/\[[\s\d.,-]+\]/g, (numbers) => numbers.replace(/\s+/g, ' ').replace('[ ', '[').replace(' ]', ']'))
files.set('manifest.json', Buffer.from(`${json}\n`))

let differs = 0
if (replace) mkdirSync(output, { recursive: true })
for (const [name, bytes] of files) {
  const target = path.join(output, name)
  if (replace) writeFileSync(target, bytes)
  else {
    let committed = null
    try { committed = readFileSync(target) } catch { /* reported below */ }
    if (!committed?.equals(Buffer.from(bytes))) { differs++; console.error(`differs: ${name}`) }
  }
}
if (differs) process.exit(1)
console.log(`${replace ? 'Wrote' : 'Matched'} ${files.size - 1} PDFs from LabelMerge ${commit}`)
