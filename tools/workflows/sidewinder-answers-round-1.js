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
  name: 'sidewinder-answers-round-1',
  description: 'The Sidewinder content sheet after Arnaud answered its 38 questions in the file: one content-drafter applies his answers, two domain-checkers check (the sources and the values; his words against what was applied), the drafter corrects once. All on Opus 5.5.',
  phases: [
    { title: 'Apply', detail: 'one content-drafter, in the blocks whose Arnaud line is empty' },
    { title: 'Check', detail: 'two domain-checkers with two lenses' },
    { title: 'Correct', detail: 'the drafter, once, on what the checkers found' },
  ],
}

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const SHEET = 'docs/content/sidewinder.md'
const SP = '/tmp/claude-1000/s/825097398976/scratchpad/sidewinder-answers/'
const HIS = SP + 'sidewinder.his-lines.md'

const RULES = `WHERE YOU WORK: the main checkout, ${ROOT}. Start every Bash call with "cd ${ROOT} &&". Other checkouts of this project exist under ${ROOT}/.claude/worktrees: implementers are at work there, never read or write in them.

DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: it runs on another model and Arnaud has asked that sub-agents never use it. Decide by yourself and report.

Do NOT run tools/check.sh (it takes minutes and writes generated files): the scripts of the sheets are enough, "python3 -I -B tools/content/sheet.py check ${SHEET}" and "... view ${SHEET} <a file in your scratch folder>". Never write under docs/step-7/views.

THE STATE. Arnaud, the domain expert, answered the questions of the sheet IN THE FILE, on the "Arnaud:" lines: the 38 questions (Q1 to Q32, Q34, Q36 to Q40), and one remark on the line of row R12. ${HIS} is the sheet exactly as he left it (read only): "diff ${HIS} ${ROOT}/${SHEET}" shows at any moment what was changed since. He wrote in the chat only "I answered the 40 questions"; the one exchange of the chat that matters, on Q18, is in docs/step-7/chat-2026-12-06-sidewinder.md.

HOW HIS ANSWERS ARE READ (rules learned on the sheet of the application's texts, docs/HANDOFF.md, "What the checkers taught"):
- An answer covers exactly the question asked, nothing wider. "Additional information" that he adds (Q7, Q8, Q23, Q24, Q26) explains; it decides nothing about another row. Where it bears on another row, that is a point for the main session, in the report, with his words quoted.
- His words are never improved, completed or interpreted in silence. A hedged line decides nothing. An answer that does not fit its question (Q30: "I answered in Q10", where Q10 asked about the VALUES of some rows and Q30 about the TICKS of all the others) decides only what its words say.
- The remark on R12 and the answers Q10 and Q13 speak of the same row and may not agree (his remark says the field is useless and redundant with R20; Q10 leaves the values of R12 among "the others are mandatory"): show both, decide nothing.
- REQUIREMENTS.md wins over every other file and is not changed in this round. Where an answer adds to it or differs from one of its sentences (for example the weight "by the Metric/Imperial setting" beside "the Imperial setting only changes depths to feet"; the order of the positive check beside "When the two documents order things differently the KISS order leads, except for the gases"), quote both in the report: the main session asks him before REQUIREMENTS.md follows.
- Arnaud has asked for FEWER QUESTIONS (decision D20 of docs/step-7/decisions.md): a new question is written only where a row cannot be written without a decision of diving content that neither his answers, nor REQUIREMENTS.md, nor an earlier answer of his gives (search REQUIREMENTS.md and docs/step-7/questions-for-arnaud.md before writing one). It quotes his line, asks one short thing that he can answer by a letter or by yes or no, and proposes no answer. A point of presentation or of engineering is never a question for him: it goes in the report for the main session.
- Nothing from memory: no limit, level, duration, unit, order or wording comes from what you know about rebreathers.
`

const APPLY = `You are called as the content-drafter of this project, to APPLY ARNAUD'S ANSWERS to one content sheet.

The sheet: ${ROOT}/${SHEET} (the merged Sidewinder checklist, a first draft of 49 rows). Its format: docs/content/FORMAT.md, whole, with "The \`Arnaud:\` line and \`History:\`" and "Questions that concern every unit". Its source documents: those your instructions list for the Sidewinder (the transcription docs/step-1/templates/sidewinder.md, docs/step-5/research/sidewinder/, docs/step-3/evidence/), and the sheet of the cell types docs/content/cell-types.md, against which this sheet is checked.

${RULES}
YOUR SCRATCH FOLDER: ${SP}drafter (create it). Nothing else under /tmp.

WHAT YOU MAY CHANGE: only ${SHEET}, and in it only the blocks whose "Arnaud:" line is EMPTY (the rows, the notes N, the list, the section, the sources, the model, the worksheet), plus NEW question blocks at the end of "Questions for Arnaud" (numbers after Q40; a number is never used again). You never write or change an "Arnaud:" or a "History:" line. The 38 question blocks and the block of row R12 have a filled line: you change nothing in them. If his remark on R12 needs R12 itself to change, do not change it: say in the report exactly what would change, and write the one question that the decision needs, if it needs one.

THE TASK, answer by answer (Q1 to Q40, then the remark on R12):
1. Read the question as it was asked, with its quotes, and his line. Say what his words decide for the rows that the question is about.
2. Write it on those rows as FORMAT.md says a decided value is written, with his answer as its origin (the form of an origin that cites an answer of the sheet is in FORMAT.md; if FORMAT.md has no form for it, stop on that point and report, do not invent one). Each "? (Qn)" that his answer settles leaves the sheet. A row that his answers merge, move, remove or turn into a reminder is written as FORMAT.md says for that case, and every step of a source still appears: kept, merged with a row you name, or under "Source items that are not a row".
3. Where his answer does not settle a "? (Qn)" (it does not fit the question, it answers part of it, or it meets another answer), leave that mark as it is and explain in the report; write a new question only under the rule above.
4. Some answers need what FORMAT.md cannot write today (the handoff names: a unit that follows the Metric or Imperial setting for a depth or a weight; metres, feet, kg, lb; perhaps a duration in hours and minutes). Do NOT change FORMAT.md or any script, and do not bend a row to fit: leave the mark and list, for the main session, each thing that the format lacks, with the row, his words and the line of FORMAT.md that stops you.
5. Four questions wait for a general question (Q10 for F16, Q17 for F2, Q18 for F6, Q28 for F17) and he answered them on the sheet: his answer decides the rows of THIS sheet; the general question stays open and is not yours.
6. The check must pass: "python3 -I -B tools/content/sheet.py check ${SHEET}" exits 0, without weakening a row to get there. Then write the view in your scratch folder and read your sheet there as he will.

FINAL REPORT (it is the whole of what the main session and two checkers read):
- the check: command, last lines, exit code; "diff ${HIS} ${SHEET} | grep -c '^[<>]'";
- a table, one line per answer (Q1 ... Q40, R12): his words; what they decide; what you wrote and on which rows; or why nothing was written;
- the rows merged, moved, removed or turned into a reminder, and the order of the list after the changes (the row identifiers in order);
- "What the format cannot write", "Where an answer adds to or differs from REQUIREMENTS.md" (both quoted, with the line of REQUIREMENTS.md), "Points for the main session" (presentation, engineering, additional information of his that bears on another row);
- "Questions for Arnaud": the new questions exactly as written on the sheet, or "none".`

const CHECK_SOURCES = (report) => `You are called as the domain-checker of this project.

To check: the content sheet ${ROOT}/${SHEET}, after a content-drafter applied the answers that Arnaud wrote on its "Arnaud:" lines. ${HIS} is the sheet as he left it, before the drafter: "diff ${HIS} ${ROOT}/${SHEET}" is what you check, block by block.

${RULES}
YOUR SCRATCH FOLDER: ${SP}check-sources (create it). You change no file of the repository.

YOUR LENS: THE SOURCES AND THE VALUES. Another checker compares each answer of Arnaud with what was written for it, word by word: do not repeat that.
1. Every block that changed: each text against its source by the script and by your own reading of the source (the transcription, the KISS checklist, the quotes M1 to M10 of the manual against docs/step-3/evidence); each value, unit, limit, level, side, duration and role against the sentence that gives it (REQUIREMENTS.md with its line, his answer, the cell types sheet docs/content/cell-types.md). Give each a status with its source: confirmed, differs (both quoted), or not sourced.
2. The limits that the answers bring: Q17 (the battery at exactly 1.25 V), Q31 (the ranges of the KISS manual on the millivolt steps and the level above them), Q34, Q22: is each written with the number, the side, the edge and the level that his words and the quoted source give, and nothing more? How do they stand beside the levels of the cell types sheet and the sentences of REQUIREMENTS.md on a range printed by a checklist ("the most conservative of the two applies")?
3. The order of the list after the changes, row by row, against his answers on places (Q12, Q16, Q20, Q21, Q23 to Q26, Q36, Q37) and the sentences of REQUIREMENTS.md on the merged Sidewinder checklist; every step of each source still appears (kept, merged with a named row, or under "Source items that are not a row"): count the items of each transcription and the places where each lands.
4. The format: "python3 -I -B tools/content/sheet.py check ${SHEET}" (exit code, output); then what the script does not check and FORMAT.md asks (its section on the limits of the script). No "Arnaud:" or "History:" line changed (compare them all with ${HIS}); no block with a filled "Arnaud:" line changed.
5. What the drafter says the format cannot write: is each point true (read FORMAT.md at the line it cites), and is any row bent to fit?

Report: the items checked, each with its status and source; then "Must be corrected", "Should be corrected", "Remarks"; "Questions for Arnaud" (a diving question that no file answers, or "none"); one line: your verdict.

THE REPORT OF THE DRAFTER (trust none of its claims):
${report}`

const CHECK_WORDS = (report) => `You are called as the domain-checker of this project.

To check: the content sheet ${ROOT}/${SHEET}, after a content-drafter applied the answers that Arnaud wrote on its "Arnaud:" lines. ${HIS} is the sheet as he left it, before the drafter.

${RULES}
YOUR SCRATCH FOLDER: ${SP}check-words (create it). You change no file of the repository.

YOUR LENS: HIS WORDS AGAINST WHAT WAS WRITTEN. Another checker compares the texts and the values with their sources: do not repeat that.
1. His 39 lines, one by one (Q1 to Q32, Q34, Q36 to Q40, and the line of R12): read the question as it was asked, with its quotes; read his line; then read every line of the sheet that the drafter changed for it. For each: does what was written say exactly what he answered to THAT question; is anything written that his words do not say (a wider reading, an "additional information" turned into a decision, a letter of a two-part question applied to the wrong part); is anything he decided left unwritten with no reason given? Status for each: applied as said; applied wider than said (quote); not applied (the reason given, and whether it holds); does not fit its question (say what a concrete case would show him).
2. The answers that meet each other: Q10, Q13 and the remark on R12; Q10, Q14, Q27 and Q30 (which ticks and which values are optional); Q24, Q26 and Q37 (where the positive check, the oxygen flush and R44 go, and what is left of R43); Q9 and the units. For each group: is what the sheet now says the only reading of his words? If another reading exists, say both.
3. Each NEW question: it quotes his line exactly; it asks one thing, of diving content, that he can answer by a letter or by yes or no; it proposes no answer and defines no word that he left open; it is not already answered by REQUIREMENTS.md (quote the line if it is), by an earlier answer in docs/step-7/questions-for-arnaud.md or in the plan ("Answers from Arnaud"), or by another of his 39 lines. A question that he would find already answered is the finding that matters most: he has asked for fewer questions.
4. Is a question MISSING: a row that the drafter decided where his words do not decide?
5. No "Arnaud:" or "History:" line differs from ${HIS} (compare them all by script); no block with a filled "Arnaud:" line changed.
6. The drafter's lists "Where an answer adds to or differs from REQUIREMENTS.md" and "Points for the main session": is each true, and is one missing?

Report: the 39 lines with their status; then "Must be corrected", "Should be corrected", "Remarks"; "Questions for Arnaud" (or "none"); one line: your verdict.

THE REPORT OF THE DRAFTER (trust none of its claims):
${report}`

const CORRECT = (report, a, b) => `You are called as the content-drafter of this project, for ONE CORRECTION PASS on the sheet ${ROOT}/${SHEET}, which another content-drafter changed to apply the answers that Arnaud wrote on its "Arnaud:" lines. Two domain-checkers read the result. You correct what they found under "Must be corrected" and "Should be corrected", and nothing else.

${RULES}
YOUR SCRATCH FOLDER: ${SP}drafter-corrections (create it). Nothing else under /tmp.

WHAT YOU MAY CHANGE: only ${SHEET}, only the blocks whose "Arnaud:" line is EMPTY, and the NEW question blocks (those after Q40, whose "Arnaud:" line is empty). You never write or change an "Arnaud:" or a "History:" line. Where the two checkers disagree, or where a finding asks for a decision that is not yours (a reading of his words, a change of FORMAT.md, a sentence of REQUIREMENTS.md), change nothing for it and say so. Where a finding says that a new question is already answered, remove the question and write the row from the answer it cites.

The check must pass at the end: "python3 -I -B tools/content/sheet.py check ${SHEET}" exits 0.

FINAL REPORT: the check (command, last lines, exit code); each finding of each checker: corrected (the rows, what changed), or not corrected and why; the list of the new questions as they now stand on the sheet, exactly as written; what is left for the main session.

THE REPORT OF THE FIRST DRAFTER:
${report}

THE REPORT OF THE CHECKER OF THE SOURCES AND THE VALUES:
${a}

THE REPORT OF THE CHECKER OF HIS WORDS:
${b}`

phase('Apply')
const applied = await agent(APPLY, { label: 'content-drafter: apply the answers of Arnaud to the Sidewinder sheet', phase: 'Apply', agentType: 'content-drafter' })
if (!applied) return { applied: null }

phase('Check')
const [sources, words] = await parallel([
  () => agent(CHECK_SOURCES(applied), { label: 'domain-checker: the sources and the values', phase: 'Check', agentType: 'domain-checker' }),
  () => agent(CHECK_WORDS(applied), { label: 'domain-checker: his words against what was written', phase: 'Check', agentType: 'domain-checker' }),
])

phase('Correct')
const corrected = await agent(CORRECT(applied, sources || '(this checker did not answer)', words || '(this checker did not answer)'), { label: 'content-drafter: one correction pass', phase: 'Correct', agentType: 'content-drafter' })
return { applied, sources, words, corrected }
