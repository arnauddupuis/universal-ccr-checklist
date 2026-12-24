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
  name: 'texts-wave-drafters',
  description: 'The drafters of the texts wave (decisions D115 (c), D122): eight content-drafters, each in its own worktree, each writing only its fragment files (one block per key of the application\'s texts, by screen, traced to its source) for Arnaud to validate later. No drafter touches the sheet or an ARB file. Eight agents.',
  phases: [ { title: 'Draft', detail: 'eight drafters, one per group of screens' } ],
}

// args: { main }

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const SP = '/home/arnaud/.claude/jobs/1e84495a/tmp/'
const DIR = 'docs/step-7/reviews/app-texts-1/'
const NO_ADVISOR = `DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: Arnaud has asked that sub-agents never use it.`

const TASKS = [
  { key: 'T1', fragments: '01 (start), 02 (home), 03 (about)', sources: `docs/content/app-texts.md (TX1 to TX3, TX8, TX9, TX13 and their questions); docs/step-7/seeding.md; docs/step-7/reviews/m4/wave-3-map-g-frame-and-home.md; decisions D9 to D11, D44, D53, D121 (the About screen of the application)` },
  { key: 'T2', fragments: '04 (settings), 05 (levels)', sources: `docs/step-7/shell-settings.md; docs/content/cell-types.md; docs/step-7/reviews/m4/wave-3-map-h-settings-and-level-editor.md; decisions D40, D43, D44, D56, D78 to D81, D117 (b), D118 (b) and (d), D119 (c); his answers R17, R18 and R11 in docs/step-7/questions-for-arnaud.md` },
  { key: 'T3', fragments: '06 (units), 09 (refusals and shared words)', sources: `docs/step-7/reviews/m4/wave-3-map-i-units-and-cells.md; docs/step-7/database.md; decisions D44, D69, D118 (b); his answer R10` },
  { key: 'T4', fragments: '07 (cells)', sources: `docs/step-7/reviews/m4/wave-3-map-i-units-and-cells.md; REQUIREMENTS.md, the lines on the cells and the solid state sensor; docs/content/cell-types.md; decision D118 (b); his answer R9` },
  { key: 'T5', fragments: '08 (cell age and warning lines), 15 (notifications of Android)', sources: `docs/step-7/cell-reminders.md; docs/step-7/rules.md; docs/step-7/chat-2026-12-11-timer-alert.md; decisions D51, D59, D62, D63, D76, D100, D113, D114, D118 (d)` },
  { key: 'T6', fragments: '10 (run)', sources: `docs/step-7/rules.md; docs/content/sidewinder.md (for the kinds of rows only); decisions D61, D65, D66, D68, D73, D91` },
  { key: 'T7', fragments: '11 (timers and the offer to redo), 12 (worksheet)', sources: `docs/step-7/rules.md; docs/content/cell-types.md (the worksheet definition WD1); docs/content/app-texts.md (TX10, TX11); decisions D63, D76, D87, D95 to D112` },
  { key: 'T8', fragments: '13 (closing), 14 (history), 16 (reminder lists)', sources: `docs/content/app-texts.md (TX4 to TX7, TX14 to TX19, Q11 to Q26); docs/step-7/reviews/m5/map-m7.md; docs/step-7/chat-2026-12-05-app-texts.md; decisions D36, D67, D76, D118 (c)` },
]

const BRIEF = (t) => `You are called as the content-drafter of this project (Universal CCR Checklist), for ONE task of the wave that puts every text of the application on its content sheet: ${t.key}, the fragments ${t.fragments}.

You work in your own new git worktree, cut from main at ${args.main}. Check first "git rev-parse --show-toplevel" (your worktree, not ${ROOT}), "git rev-parse --short HEAD" (${args.main}) and "git status --short" (empty): if one differs, STOP and report. Create the branch texts-fragments-${t.key} ("git checkout -b texts-fragments-${t.key}") and commit on it only (new commits; never amend, merge or push). COMMIT EACH FRAGMENT FILE AS SOON AS IT STANDS: a usage limit of the account may cut you, and only what is committed is kept. Run no tools/check.sh and no flutter command. Your scratch folder, yours alone: ${SP}texts-${t.key} (create it; delete it at the end); write nothing under /tmp, nothing in the main checkout nor in another worktree.

${NO_ADVISOR}

THE SITUATION. Arnaud, the domain expert, asked to validate every text a diver reads, line by line (docs/content/app-texts.md, Q5: "Answer a, give them to me and I'll validate them."). The sheet holds TX1 to TX19; the application has 666 other texts in lib/l10n/app_en.arb. Decision D115 (c) of docs/step-7/decisions.md (READ IT WHOLE, with D122) decided how: a second part of the sheet, "## Interface texts", one block per ARB key, tied to its key by a "Key" line; a test fails when an English text and its block differ. The map of the wave is ${DIR}map.md (READ its sections 1, 2, 4 and 5; where it says 636 or 637 blocks, the count is now 666: the plan below is the truth). THE FORM OF A BLOCK: docs/content/FORMAT.md, "The two parts" and the rules of a Text block (origins: lines 114 to 131; the "Shown" line: decision D19), and ${DIR}task-0-report.md, "THE FORM A DRAFTER MUST GIVE A BLOCK OF THE NEW PART" (plain and plural). Eight drafters work at the same time, each on its own files: NOBODY writes the sheet docs/content/app-texts.md, an ARB file, or another drafter's fragment; one agent assembles the fragments afterwards.

YOUR KEYS AND THEIR NUMBERS ARE GIVEN, NOT CHOSEN: ${DIR}fragments/plan.json (made by script): for each of your fragments, its file path, and its "blocks": the TX number and the key of each, in order. You write EXACTLY ONE BLOCK PER ENTRY, in that order, with that number and that key, in that file, and nothing else in the file (no heading but the "### Text TX<n>" of each block, no comment, no question block).

FOR EACH BLOCK:
- "- Key: <the key>".
- "- Text: "<the English text of that key>"": COPIED BY A SCRIPT of yours from lib/l10n/app_en.arb, character for character (never retyped; a plural or select text is copied whole, as the ARB writes it; read in FORMAT.md how a quotation mark inside a text is written, and what the checker "python3 -I -B tools/content/sheet.py" accepts: try it).
- Its origins, as sub-lines, by the rules of FORMAT.md: "REQ "<sentence>"" ONLY when the rule holds (the quoted sentence stands character for character in ONE line of REQUIREMENTS.md, is 15 characters or more, and REALLY gives the text or asks for it: a common word found by chance inside a long sentence is NOT its origin); the forms for Arnaud's own words when he gave the text (an answer on a sheet or in the general list: quote the form FORMAT.md gives, with the question's label); and "PROPOSED" for every text that an agent worded, which is most of them; a PROPOSED text ALSO carries the REQ sentence or the answer that ASKS for it when one exists (the "@<key>" description in app_en.arb usually names the decision and the sentence of REQUIREMENTS.md: verify it before you copy it; a decision of the main session is not an origin form: the text is then PROPOSED).
- "- Shown: <Screen>: <where and when>": the first word(s) are THE NAME OF THE SCREEN from this fixed list, the one of your fragment: Start; Home; About; Settings; Levels; Units; Cells; Cell age lines; Refusals and shared words; Run; Timers; Worksheet; Closing; History; Notifications of Android; Reminder lists. Then plain statements of where and when a diver reads the text, FOUND IN THE CODE (search lib/ for the key: ".<key>" as a whole word, outside lib/l10n; read the widget that shows it and the condition), with references by name and NO quotation of another text (decision D19); when the key is also shown on other screens, say which. Never "probably": if you cannot find where a key is shown, write what you found and list the key in your report.
- One "- Placeholder {name}: <what the application puts there>" line per placeholder or ICU argument of the text, from the call site in the code (a number of months, the name of the unit, a date as YYYY-MM-DD, …): what it IS, not an example value you invent.
- "- Arnaud:" EMPTY, as the model block shows. You write no "ok", no "History:" line, no "Questions:" line.

WHAT YOU NEVER DO: change a wording (the text is the ARB's, whatever you think of it); write a sentence about rebreathers, cells, limits or procedures from your memory (the safety rule of the project: every domain claim cites a file of the repository; what no file gives is an open question, returned in your report); pick a default; validate anything. A text that looks wrong, that states a diving fact for which you find no source, that carries a number or a unit, or whose English and whose use in the code disagree, goes in your report under "Texts to look at", with its TX number, its key and one sentence; it is not corrected and not softened.

YOUR SOURCES beyond REQUIREMENTS.md, the "@key" descriptions and the code: ${t.sources}.

CHECK YOUR FRAGMENTS BEFORE YOU COMMIT: in your scratch folder, copy the folder docs/content, and in the copy of app-texts.md add the part "## Interface texts" with your blocks where FORMAT.md places it; run "python3 -I -B tools/content/sheet.py check <the copy of app-texts.md>" (the checker looks for the other files it reads the way FORMAT.md line 37 says: give it what it needs in the scratch copy, or say exactly what it printed that comes from the scratch set-up). The ONLY failures you may leave are those that come from the numbers of the other drafters' blocks being absent (the holes in the numbering and "Last numbers"): quote them; every other failure is yours to correct. Then a script of yours compares, for each of your blocks, the Text with the ARB text and the Placeholder names with the placeholders of the ARB text: 0 differences.

Final report (the field "report", plain text): your fragments (file, number of blocks, first and last TX); what the checker printed on your scratch sheet; the result of your comparison script; how many blocks carry PROPOSED, a REQ origin, an origin from his words; the keys whose place in the code you could not find; "Texts to look at" (TX, key, one sentence each); what you could not source; your commits; "git status --short"; "Questions for Arnaud" (diving content only, and only what a text of yours leaves open: the main session filters them; none is expected). "stopped" is true only if you stopped before the end on a point that needs the main session.`

const SCHEMA = { type: 'object', properties: {
  branch: { type: 'string' }, worktree: { type: 'string' },
  end_commit: { type: 'string', description: 'the SHORT hash (7 characters) of the last commit' },
  blocks_written: { type: 'integer' }, stopped: { type: 'boolean' },
  texts_to_look_at: { type: 'array', items: { type: 'string' } },
  report: { type: 'string' },
}, required: ['branch', 'worktree', 'end_commit', 'blocks_written', 'stopped', 'texts_to_look_at', 'report'] }

phase('Draft')
const results = await parallel(TASKS.map(t => () =>
  agent(BRIEF(t), { label: `draft:${t.key}`, phase: 'Draft', agentType: 'content-drafter', isolation: 'worktree', schema: SCHEMA })
    .then(r => r ? { task: t.key, ...r } : null)))
const lost = TASKS.map((t, i) => results[i] ? null : t.key).filter(Boolean)
if (lost.length) log(`DRAFTERS LOST: ${lost.join(', ')}`)
return {
  failures: lost.map(k => `${k}: no result`).concat(results.filter(Boolean).filter(r => r.stopped).map(r => `${r.task}: stopped`)),
  tasks: results.filter(Boolean).map(r => ({ task: r.task, branch: r.branch, worktree: r.worktree, end_commit: r.end_commit, blocks_written: r.blocks_written, stopped: r.stopped, to_look_at: r.texts_to_look_at.length })),
  note: 'The full reports are in the journal of the run: extract them to docs/step-7/reviews/app-texts-1/drafter-<task>-report.md.',
}