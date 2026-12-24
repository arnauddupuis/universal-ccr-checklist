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
  name: 'step1-transcribe-templates',
  description: 'Transcribe six CCR checklist PDFs into docs/step-1/templates and cross-check each with a blind second reading',
  phases: [
    { title: 'Transcribe', detail: 'one agent per PDF writes the transcription file' },
    { title: 'Blind read', detail: 'one independent agent per PDF returns an ordered skeleton' },
  ],
}

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const SRC = ROOT + '/input_data/checklists_templates/'
const OUT = ROOT + '/docs/step-1/templates/'
const T = args.templates

const SKELETON = {
  type: 'object',
  properties: {
    header_fields: { type: 'array', items: { type: 'string' } },
    sections: {
      type: 'array',
      items: {
        type: 'object',
        properties: {
          title: { type: 'string' },
          page: { type: 'number' },
          items: {
            type: 'array',
            items: {
              type: 'object',
              properties: {
                opening: { type: 'string' },
                sub_items: { type: 'number' },
                values: {
                  type: 'array',
                  items: {
                    type: 'object',
                    properties: { label: { type: 'string' }, printed_unit: { type: 'string' } },
                    required: ['label', 'printed_unit'],
                  },
                },
              },
              required: ['opening', 'sub_items', 'values'],
            },
          },
        },
        required: ['title', 'items'],
      },
    },
    tables: {
      type: 'array',
      items: {
        type: 'object',
        properties: {
          title: { type: 'string' },
          column_labels: { type: 'array', items: { type: 'string' } },
          row_labels: { type: 'array', items: { type: 'string' } },
        },
        required: ['title', 'column_labels', 'row_labels'],
      },
    },
  },
  required: ['header_fields', 'sections', 'tables'],
}

const TRANSCRIBE_SCHEMA = {
  type: 'object',
  properties: {
    file: { type: 'string' },
    skeleton: SKELETON,
    inferred_types: {
      type: 'array',
      items: {
        type: 'object',
        properties: {
          item: { type: 'string' },
          label: { type: 'string' },
          inferred_type: { type: 'string' },
          evidence: { type: 'string' },
        },
        required: ['item', 'label', 'inferred_type', 'evidence'],
      },
    },
    printed_calculations: { type: 'array', items: { type: 'string' } },
    unexplained_terms: { type: 'array', items: { type: 'string' } },
    questions_for_arnaud: { type: 'array', items: { type: 'string' } },
    notes: { type: 'string' },
  },
  required: ['file', 'skeleton', 'inferred_types', 'printed_calculations', 'unexplained_terms', 'questions_for_arnaud', 'notes'],
}

const READING_RULES = `
HOW TO READ THE SOURCE
- Open the PDF with the Read tool. It gives you an image of every page plus a text layer.
- The page IMAGE is authoritative for what exists and in what order. The text layer is unreliable: in these files it drops lines that are only in the image, and it scrambles the order of columns and tables. Use the text layer (or pdftotext) only to copy exact wording once you have located a line in the image.
- Read every page, every column, every table, every header, footer and footnote. Multi-column pages read down the left column first, then the right, unless arrows or numbering printed on the page say otherwise.

WHAT COUNTS AS WHAT
- A "header field" is a blank printed for identification, outside the checklist steps (for example Name, Diver, Date, Dive Location, Dive Buddy).
- A "section" is a group of steps under a title printed on the form. If the form prints no section titles, use one section titled "(no section title printed)". A dashed or ruled separator line with no title does not start a new section: record it as a marker on the item that follows it.
- An "item" is one top-level line the form itself delimits as a step: a tick box, a numbered step, a bullet, a row of a step table, or a line of its own in a list of steps.
- A "sub-item" is a lettered, numbered or bulleted line printed underneath an item and indented under it. Sub-items belong to their item; they are not items.
- A "value" is anything the diver is expected to write: a blank line, an empty box, an empty table cell. A tick box is not a value.
- A "table" is a printed grid with row and column labels where the diver writes values. Record it once as a table, attached to the item or section it sits under, and do not also list its cells as item values.

RECORD WHAT IS PRINTED. DO NOT INTERPRET.
- Copy text verbatim, including the form's own spelling mistakes, capitalisation, symbols, asterisks, square brackets and punctuation.
- Record pre-printed content inside a blank (for example a unit or a threshold printed inside the box) as printed.
- Do not explain what a step is for. Do not add diving knowledge. Do not correct the form.
- If a word or abbreviation is not explained by the document itself and is not in the Glossary section of ${ROOT}/REQUIREMENTS.md, list it as an unexplained term. Do not explain it.
- If you cannot read something with certainty, say so and put it in the questions for Arnaud. Do not guess.

LIMITS
- Do not use the web. Do not run any git command. Do not modify anything under ${ROOT}/input_data.
`

function transcribePrompt(t) {
  return `You are transcribing one printed checklist for a Closed Circuit Rebreather (CCR) so that software and other agents can rely on the transcription without opening the PDF. A CCR diver's life depends on this checklist being complete and exact, so nothing may be dropped, reordered, reworded or filled in from memory.

Source: ${SRC}${t.file} (${t.pages} page(s))
Write exactly one file: ${OUT}${t.slug}.md (create the directory if needed). Write no other file.
${READING_RULES}
FORMAT OF THE FILE YOU WRITE (Markdown, in this order)

# <title of the checklist exactly as printed>

- Source: \`input_data/checklists_templates/${t.file}\`
- Pages: ${t.pages}
- Printed version, date, author or publisher: <as printed, or "none printed">

## Header fields
One bullet per header field: the printed label verbatim, and what kind of blank it is (line, box).

## Section: <section title verbatim> (page N)
Then one block per item, numbered within the document as S<section number>.<item number>:

### S1.1
- Text: "<the item verbatim, on one line>"
- Page: <n>
- Tick mark: <tick box | blank line before the text | circle | none>
- Sub-items: <"none", or a list, one per line, each verbatim in quotes with its printed letter or number>
- Values to write: <"none", or a list: printed label verbatim, printed unit verbatim or "no unit printed", any pre-printed content of the blank>
- Printed limits: <"none", or every threshold, range or tolerance printed for this item, verbatim>
- Printed durations: <"none", or every duration printed for this item, verbatim>
- Printed markers: <"none", or asterisks, square brackets, bold, italics, separators, arrows, with the exact text they apply to>

Put each table under the item or section it belongs to, as a Markdown table reproducing its printed row and column labels, with empty cells left empty and pre-printed cell content copied verbatim.

## Printed calculations
Every place where the form itself tells the diver to compute something (divide, multiply, compare an expected value with a measured one, difference between two readings). Quote the instruction verbatim and name the item. Write "None printed." if there is none.

## Other printed text
Everything printed that is not a header field, a section title, an item or a table: warnings, footnotes, footers, logos (name them, do not describe them at length), page numbers, instructions between sections.

## Inferred data types
A table with one row per value to write: item reference, printed label, inferred type, evidence. Inferred type is one of: free text, date, integer, decimal number, percentage, choice, yes/no. The evidence must quote what is printed that supports the inference (a unit, an example, a printed range, the shape of the blank). If the form does not show the precision or the unit, write "not shown on the form". This section is the only place where you infer anything.

## Terms not explained by the document
A plain list. No explanations.

## Questions for Arnaud
A plain list of what could not be read or decided from the document alone. Write "None." if there is none.

WHEN THE FILE IS WRITTEN
Re-open the PDF page images once more and check your file against them line by line: every printed line is in the file, in page order, and nothing is in the file that is not printed. Fix the file if needed.

Then return the structured result:
- file: the path you wrote.
- skeleton: header_fields (printed labels in order); sections in page order, each with its title, page, and its items in order, where "opening" is the first six words of the item verbatim, "sub_items" is the number of sub-items, and "values" lists each value to write with its printed label and printed unit (use "" when no unit is printed); tables with their title (or the label of the top-left cell), column labels and row labels.
- inferred_types: the rows of your Inferred data types section.
- printed_calculations, unexplained_terms, questions_for_arnaud: as in the file.
- notes: anything the main session must know about this document that does not fit elsewhere, in a few sentences.`
}

function blindPrompt(t) {
  return `You are doing an independent second reading of one printed checklist for a Closed Circuit Rebreather (CCR). Another agent is transcribing the same document separately. Your reading will be compared with theirs to catch dropped or reordered lines, so it must come only from the PDF. Do not open, list or search anything under ${ROOT}/docs. Write no file.

Source: ${SRC}${t.file} (${t.pages} page(s))
${READING_RULES}
RETURN the structured skeleton of the document:
- header_fields: the printed labels of the header fields, in order.
- sections: in page order. For each: its title verbatim, its page, and its items in order. For each item: "opening" is the first six words of the item verbatim; "sub_items" is the number of sub-items printed under it; "values" lists each value the diver writes for that item, with its printed label verbatim and its printed unit verbatim (use "" when no unit is printed).
- tables: every printed table the diver fills, with its title (or the label of its top-left cell), its column labels and its row labels, verbatim.

Before returning, count the tick boxes, numbered steps and bullets on each page image and check that your item counts match.`
}

function norm(s) {
  return String(s || '').toLowerCase().replace(/[^a-z0-9]+/g, ' ').trim().split(' ').slice(0, 4).join(' ')
}
function flat(sk) {
  const out = []
  ;(sk.sections || []).forEach((s, si) => (s.items || []).forEach((it, ii) =>
    out.push({ key: norm(it.opening), opening: it.opening, ref: 'S' + (si + 1) + '.' + (ii + 1), section: s.title, subs: it.sub_items, nvalues: (it.values || []).length })))
  return out
}
function compare(a, b) {
  const m = []
  const ha = (a.header_fields || []).map(norm), hb = (b.header_fields || []).map(norm)
  const hOnlyA = ha.filter(x => !hb.includes(x)), hOnlyB = hb.filter(x => !ha.includes(x))
  if (hOnlyA.length || hOnlyB.length) m.push({ kind: 'header_fields', transcriber_only: hOnlyA, blind_only: hOnlyB })
  const sa = (a.sections || []).map(s => s.title + ' [' + (s.items || []).length + ']')
  const sb = (b.sections || []).map(s => s.title + ' [' + (s.items || []).length + ']')
  if (sa.length !== sb.length || sa.some((x, i) => norm(x) !== norm(sb[i]) || x.replace(/.*\[/, '') !== sb[i].replace(/.*\[/, '')))
    m.push({ kind: 'sections', transcriber: sa, blind: sb })
  const fa = flat(a), fb = flat(b)
  const kb = fb.map(x => x.key), ka = fa.map(x => x.key)
  const poolB = kb.slice(), onlyA = []
  fa.forEach(x => { const i = poolB.indexOf(x.key); if (i >= 0) poolB.splice(i, 1); else onlyA.push(x.ref + ' "' + x.opening + '"') })
  const poolA = ka.slice(), onlyB = []
  fb.forEach(x => { const i = poolA.indexOf(x.key); if (i >= 0) poolA.splice(i, 1); else onlyB.push(x.ref + ' "' + x.opening + '"') })
  if (onlyA.length || onlyB.length) m.push({ kind: 'items', transcriber_only: onlyA, blind_only: onlyB })
  const commonA = fa.filter(x => kb.includes(x.key)).map(x => x.key)
  const commonB = fb.filter(x => ka.includes(x.key)).map(x => x.key)
  const firstDiff = commonA.findIndex((x, i) => x !== commonB[i])
  if (firstDiff >= 0) m.push({ kind: 'order', at_index: firstDiff, transcriber: commonA.slice(firstDiff, firstDiff + 4), blind: commonB.slice(firstDiff, firstDiff + 4) })
  const detail = []
  fa.forEach(x => {
    const y = fb.find(z => z.key === x.key)
    if (y && (x.subs !== y.subs || x.nvalues !== y.nvalues))
      detail.push({ item: x.ref + ' "' + x.opening + '"', transcriber: { sub_items: x.subs, values: x.nvalues }, blind: { sub_items: y.subs, values: y.nvalues } })
  })
  if (detail.length) m.push({ kind: 'sub_items_or_values', differences: detail })
  const ta = (a.tables || []).map(t => t.title + ' ' + t.row_labels.length + 'x' + t.column_labels.length)
  const tb = (b.tables || []).map(t => t.title + ' ' + t.row_labels.length + 'x' + t.column_labels.length)
  if (ta.length !== tb.length || ta.some((x, i) => x.replace(/.* /, '') !== tb[i].replace(/.* /, ''))) m.push({ kind: 'tables', transcriber: ta, blind: tb })
  return { mismatches: m, counts: { transcriber_items: fa.length, blind_items: fb.length, transcriber_sections: sa.length, blind_sections: sb.length } }
}

const results = await parallel(T.map(t => async () => {
  const [tr, bl] = await Promise.all([
    agent(transcribePrompt(t), { label: 'transcribe:' + t.slug, phase: 'Transcribe', schema: TRANSCRIBE_SCHEMA }),
    agent(blindPrompt(t), { label: 'blind:' + t.slug, phase: 'Blind read', schema: SKELETON }),
  ])
  if (!tr || !bl) {
    log(t.slug + ': ' + (!tr ? 'transcriber' : 'blind reader') + ' returned nothing')
    return { slug: t.slug, failed: !tr ? 'transcriber' : 'blind', transcriber: tr, blind: bl }
  }
  const cmp = compare(tr.skeleton, bl)
  log(t.slug + ': ' + cmp.counts.transcriber_items + ' items vs ' + cmp.counts.blind_items + ' (blind), ' + cmp.mismatches.length + ' mismatch group(s)')
  return {
    slug: t.slug,
    file: tr.file,
    counts: cmp.counts,
    mismatches: cmp.mismatches,
    blind_skeleton: cmp.mismatches.length ? bl : undefined,
    transcriber_skeleton: cmp.mismatches.length ? tr.skeleton : undefined,
    inferred_types: tr.inferred_types,
    printed_calculations: tr.printed_calculations,
    unexplained_terms: tr.unexplained_terms,
    questions_for_arnaud: tr.questions_for_arnaud,
    notes: tr.notes,
  }
}))
return results