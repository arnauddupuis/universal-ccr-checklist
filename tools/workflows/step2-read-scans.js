// Copyright 2026 Arnaud Dupuis
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

export const meta = {
  name: 'step2-read-scans',
  description: 'Two independent readings of each hand-filled Sidewinder checklist scan, compared field by field',
  phases: [
    { title: 'Reader A', detail: 'first independent reading of each scan' },
    { title: 'Reader B', detail: 'second independent reading of each scan' },
  ],
}

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const DIR = args.dir
const SCANS = args.scans

const CELL = {
  type: 'object',
  properties: {
    as_written: { type: 'string' },
    certain: { type: 'boolean' },
    alternatives: { type: 'array', items: { type: 'string' } },
    note: { type: 'string' },
  },
  required: ['as_written', 'certain', 'alternatives', 'note'],
}
const READING = {
  type: 'object',
  properties: {
    diver: CELL,
    date: CELL,
    battery_voltage: CELL,
    items: {
      type: 'array',
      items: {
        type: 'object',
        properties: {
          n: { type: 'number' },
          opening: { type: 'string' },
          state: { type: 'string', enum: ['ticked', 'not ticked', 'unclear'] },
          mark: { type: 'string' },
        },
        required: ['n', 'opening', 'state', 'mark'],
      },
    },
    worksheet: {
      type: 'array',
      items: {
        type: 'object',
        properties: { row: { type: 'number' }, mv: CELL, div21: CELL, actual: CELL, pct: CELL },
        required: ['row', 'mv', 'div21', 'actual', 'pct'],
      },
    },
    other_handwriting: {
      type: 'array',
      items: {
        type: 'object',
        properties: { where: { type: 'string' }, text: { type: 'string' }, certain: { type: 'boolean' } },
        required: ['where', 'text', 'certain'],
      },
    },
    pen: { type: 'string' },
    capture: { type: 'string' },
    notes: { type: 'string' },
  },
  required: ['diver', 'date', 'battery_voltage', 'items', 'worksheet', 'other_handwriting', 'pen', 'capture', 'notes'],
}

function prompt(scan, who) {
  const d = DIR + '/' + scan
  return `You are reading one photograph of a paper checklist that a Closed Circuit Rebreather diver filled in by hand. Another agent reads the same photograph separately; the two readings are compared character by character to find out which handwritten values are unambiguous and which are not. Your reading must come only from the images below. Do not open anything under ${ROOT}/docs. Write no file. Do not use the web. Run no git command.

The printed form is transcribed in ${ROOT}/docs/step-1/templates/sidewinder.md is NOT to be opened either; all you need about the form is here: it is titled "Protec Sidewinder Checklist (Adapted from Edd Sorenson)", has two header blanks ("Diver:" and "Date:"), 14 printed steps each with a tick box, and a table titled "Linearity Worksheet" with four printed column labels ("MV", "/ .21", "Actual", "%") and three empty rows.

IMAGES (all are the same photograph, turned upright)
- ${d}/overview.jpg : the whole page, reduced. Use it for layout only.
- ${d}/tile_0.jpg to ${d}/tile_5.jpg : six overlapping tiles at full resolution, in reading order (tile_0 top left, tile_1 top right, tile_2 middle left, tile_3 middle right, tile_4 bottom left, tile_5 bottom right). Read the handwriting from the tiles, never from the overview. Open all six tiles.

HOW TO READ
- Report each handwritten value exactly as written: the same digits, the same separator (a dot, a comma, a dash, a slash, a space), the same symbols (V, v, %, parentheses). Do not normalise, complete, round or correct anything. An empty cell is the empty string "".
- Read each character on its own shape. Do NOT use arithmetic, the other cells of the table, or what a plausible value would be, to decide what a digit is. If two readings of a character are possible, give your best reading in "as_written", set "certain" to false, and list every other reading you consider possible in "alternatives". Say in "note" which character is in doubt and why (overwritten, cut by a line, joined to the next one, faint).
- A value that has been overwritten or corrected: report the final intended value as best you can, set "certain" to false, and describe the correction in "note".
- Do not report printed text as handwriting.

WHAT TO RETURN
- diver: the handwriting on the "Diver:" line.
- date: the handwriting on the "Date:" line.
- battery_voltage: any handwriting next to the printed step "Check voltage of computer battery (>1.25V)". The form has no blank there. Report it as written, including a unit or parentheses if written, and say in "note" where it sits.
- items: the 14 printed steps in page order. "n" is 1 to 14; "opening" is the first four printed words of the step; "state" is whether its tick box carries a handwritten mark; "mark" describes the mark in a few words (for example "check mark inside the box", "check mark starting in the box and running out above it").
- worksheet: the three rows of the "Linearity Worksheet" table, top to bottom, with the four cells of each row under "MV", "/ .21", "Actual" and "%".
- other_handwriting: every other handwritten thing on the page (extra tables, notes, labels, underlines, corrections), with where it is and its text as written. For a hand-drawn table, give one entry per row, cells separated by " | ", plus one entry for its title and one for its header row.
- pen: colour and kind of pen as far as visible, and whether it is the same everywhere.
- capture: what would make this photograph hard for a machine to read: orientation as photographed is sideways (already corrected here), perspective, shadows, glare, blur, paper curl, text showing through from the back of the sheet, what is visible around the sheet.
- notes: anything else the main session should know, in a few sentences.

Before returning, open tile_1 and tile_3 once more and re-read every digit of the worksheet and of the battery voltage on its own shape. (Reader ${who}.)`
}

function cmpCell(path, a, b, out) {
  const x = String(a.as_written || '').trim(), y = String(b.as_written || '').trim()
  if (x !== y) out.push({ field: path, A: x, B: y, A_certain: a.certain, B_certain: b.certain, A_alt: a.alternatives, B_alt: b.alternatives, A_note: a.note, B_note: b.note })
  else if (!a.certain || !b.certain) out.push({ field: path, agreed: x, doubt: true, A_certain: a.certain, B_certain: b.certain, A_alt: a.alternatives, B_alt: b.alternatives, A_note: a.note, B_note: b.note })
}

const results = await parallel(SCANS.map(scan => async () => {
  const [a, b] = await Promise.all([
    agent(prompt(scan, 'A'), { label: 'A:' + scan.slice(-9), phase: 'Reader A', schema: READING }),
    agent(prompt(scan, 'B'), { label: 'B:' + scan.slice(-9), phase: 'Reader B', schema: READING }),
  ])
  if (!a || !b) { log(scan + ': a reader returned nothing'); return { scan, failed: true, A: a, B: b } }
  const diffs = []
  cmpCell('diver', a.diver, b.diver, diffs)
  cmpCell('date', a.date, b.date, diffs)
  cmpCell('battery_voltage', a.battery_voltage, b.battery_voltage, diffs)
  for (let r = 0; r < 3; r++) {
    const ra = a.worksheet[r], rb = b.worksheet[r]
    if (!ra || !rb) { diffs.push({ field: 'worksheet row ' + (r + 1), A: ra ? 'present' : 'missing', B: rb ? 'present' : 'missing' }); continue }
    for (const c of ['mv', 'div21', 'actual', 'pct']) cmpCell('row' + (r + 1) + '.' + c, ra[c], rb[c], diffs)
  }
  const ticks = []
  for (let i = 0; i < 14; i++) {
    const ia = a.items[i], ib = b.items[i]
    if (!ia || !ib || ia.state !== ib.state) ticks.push({ n: i + 1, A: ia && ia.state, B: ib && ib.state, A_mark: ia && ia.mark, B_mark: ib && ib.mark })
  }
  const hard = diffs.filter(d => !d.doubt).length
  log(scan + ': ' + hard + ' value(s) read differently, ' + (diffs.length - hard) + ' agreed with doubt, ' + ticks.length + ' tick difference(s)')
  return {
    scan,
    A: { diver: a.diver.as_written, date: a.date.as_written, battery: a.battery_voltage.as_written, worksheet: a.worksheet.map(r => [r.mv.as_written, r.div21.as_written, r.actual.as_written, r.pct.as_written]) },
    B: { diver: b.diver.as_written, date: b.date.as_written, battery: b.battery_voltage.as_written, worksheet: b.worksheet.map(r => [r.mv.as_written, r.div21.as_written, r.actual.as_written, r.pct.as_written]) },
    differences: diffs,
    tick_differences: ticks,
    items_A: a.items.map(i => i.n + ':' + i.state + ' (' + i.mark + ')'),
    battery_note: [a.battery_voltage.note, b.battery_voltage.note],
    other_handwriting: { A: a.other_handwriting, B: b.other_handwriting },
    pen: [a.pen, b.pen],
    capture: [a.capture, b.capture],
    notes: [a.notes, b.notes],
  }
}))
return results