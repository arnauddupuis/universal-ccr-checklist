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
  name: 'sidewinder-answers-round-2',
  description: 'The Sidewinder content sheet, second round on the answers of Arnaud of 2026-12-06: one content-drafter writes the answers that FORMAT.md version 3 can now take (Q4, Q6, Q9, Q11, Q19, Q25, Q26, Q31), two domain-checkers check, the drafter corrects once. All on Opus 5.5.',
  phases: [
    { title: 'Apply', detail: 'one content-drafter, in the blocks whose Arnaud line is empty' },
    { title: 'Check', detail: 'two domain-checkers with two lenses' },
    { title: 'Correct', detail: 'the drafter, once, on what the checkers found' },
  ],
}

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const SHEET = 'docs/content/sidewinder.md'
const SP = '/tmp/claude-1000/s/825097398976/scratchpad/sw2/'
const HIS = SP + 'sidewinder.before.md'

const RULES = `WHERE YOU WORK: the main checkout, ${ROOT}. Start every Bash call with "cd ${ROOT} &&". Other checkouts of this project exist under ${ROOT}/.claude/worktrees: implementers are at work there, never read or write in them.

DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: it runs on another model and Arnaud has asked that sub-agents never use it. Decide by yourself and report.

Do NOT run tools/check.sh (it takes minutes and writes generated files): the scripts of the sheets are enough, "python3 -I -B tools/content/sheet.py check ${SHEET}" and "... view ${SHEET} <a file in your scratch folder>". Never write under docs/step-7/views.

THE STATE. On 2026-12-06 Arnaud, the domain expert, answered the questions of the sheet IN THE FILE, on the "Arnaud:" lines (Q1 to Q32, Q34, Q36 to Q40, and one remark on the line of row R12). A first round applied what the format could then write (reports: docs/step-7/reviews/sidewinder-answers-1/, decision D46 of docs/step-7/decisions.md). SIX of his answers waited for a growth of the format, which is now on main: docs/content/FORMAT.md is version 3 (decisions D47 and D50). ${HIS} is the sheet as it stands on main before this round (read only): "diff ${HIS} ${ROOT}/${SHEET}" shows at any moment what this round changed. Questions Q41 to Q45, the general question F2 and the three sentences W9 were sent to him on 2026-12-06 (docs/step-7/last-message-to-arnaud.md) and are NOT answered: nothing is built on a guess of their answers.

HOW HIS ANSWERS ARE READ (rules learned on the sheet of the application's texts, docs/HANDOFF.md, "What the checkers taught"):
- An answer covers exactly the question asked, nothing wider. "Additional information" that he adds (Q7, Q8, Q23, Q24, Q26) explains; it decides nothing about another row. Where it bears on another row, that is a point for the main session, in the report, with his words quoted.
- His words are never improved, completed or interpreted in silence. A hedged line decides nothing. An answer that does not fit its question (Q30: "I answered in Q10", where Q10 asked about the VALUES of some rows and Q30 about the TICKS of all the others) decides only what its words say.
- The remark on R12 and the answers Q10 and Q13 speak of the same row and may not agree (his remark says the field is useless and redundant with R20; Q10 leaves the values of R12 among "the others are mandatory"): show both, decide nothing.
- REQUIREMENTS.md wins over every other file and is not changed in this round. Where an answer adds to it or differs from one of its sentences (for example the weight "by the Metric/Imperial setting" beside "the Imperial setting only changes depths to feet"; the order of the positive check beside "When the two documents order things differently the KISS order leads, except for the gases"), quote both in the report: the main session asks him before REQUIREMENTS.md follows.
- Arnaud has asked for FEWER QUESTIONS (decision D20 of docs/step-7/decisions.md): a new question is written only where a row cannot be written without a decision of diving content that neither his answers, nor REQUIREMENTS.md, nor an earlier answer of his gives (search REQUIREMENTS.md and docs/step-7/questions-for-arnaud.md before writing one). It quotes his line, asks one short thing that he can answer by a letter or by yes or no, and proposes no answer. A point of presentation or of engineering is never a question for him: it goes in the report for the main session.
- Nothing from memory: no limit, level, duration, unit, order or wording comes from what you know about rebreathers.
`

const APPLY = `You are called as the content-drafter of this project, to WRITE ON ONE CONTENT SHEET THE ANSWERS OF ARNAUD THAT THE FORMAT CAN NOW TAKE.

The sheet: ${ROOT}/${SHEET} (the merged Sidewinder checklist). Its format: docs/content/FORMAT.md, version 3, whole (what version 3 adds is listed near its head; the forms are shown on the fixture tools/content/tests/fixtures/sample-unit.md), with "The \`Arnaud:\` line and \`History:\`" and "Who may change a sheet". Its source documents: those your instructions list for the Sidewinder, and the sheet of the cell types docs/content/cell-types.md, which holds the worksheet definition WD1 and its parts and must stay beside the sheet.

${RULES}
YOUR SCRATCH FOLDER: ${SP}drafter (create it). Nothing else under /tmp.

READ FIRST: docs/step-7/reviews/sidewinder-answers-1/report-drafter.md ("What the format cannot write": the six points, with his words) and correction-report.md; decisions D46, D47 and D50 of docs/step-7/decisions.md; docs/step-7/reviews/format-growth-1/report-2-sheets.md, its section for the content-drafter (one exact example line for each new form, and for each of the six answers the lines that the sheet can now take), and report-3-small-round.md, "For the content-drafter" (what the checker now refuses).

WHAT YOU MAY CHANGE: only ${SHEET}, and in it only the blocks whose "Arnaud:" line is EMPTY, the head (its "Removed" list and "Last numbers"), and NEW question blocks at the end (a number is never used again). You never write or change an "Arnaud:" or a "History:" line. The answered question blocks and the block of row R12 have a filled line: you change nothing in them (R12 waits for his answer to Q42).

THE TASK. For each point: read the question as asked and his line again; write exactly what his words decide, in the form of FORMAT.md version 3; his answer is the origin; every step of a source still appears (kept, merged with a row you name, or under "Source items that are not a row").
1. Q4 ("Yes"): the KISS header fields "NAME:" and "DATE:" are the fields of rows R1 and R2: merged on those rows; blocks N1 and N2 leave the sheet (the head lists them as removed; an answered question may name a removed block).
2. Q6 ("Yes"): one value for the planned depth of the header (R4) and of the step on the bailout system (R9): the text of R9 names the value of the header; the value of R9 leaves. Whether that value must be written is question Q41, open: its mark stays.
3. Q9 (a) and the depths: a depth follows the Metric or Imperial setting ("m or ft"; REQUIREMENTS.md line 37). THE WEIGHT (row R24) IS NOT WRITTEN: "kg or lb" waits for Arnaud's yes to W9 (a) (decisions D47 (4) and D50 (f)); its mark stays, and your report says so.
4. Q11 ("c"): row R10 keeps its tick and its sentence; the application shows the age of each cell from its installation date, in a field under the sentence (decision D46 (d), D47 (6) and (7)): the value is of the type that the application fills, per cell, and the sentence holds no blank for it; its "Why" says what changed from the printed words and cites his answer. No limit with a number is written on it.
5. Q19 (a): the surface interval (row R22) is a duration in hours and minutes; optional by his answer to Q10.
6. Q25 ("a"): "Turn displays on" (R39) is the step of R11: R39 leaves the list, and its KISS item is merged on R11.
7. Q26 (b) ("No"): one row, not two (decision D46 (c)): R42 is the whole KISS item merged with the Protec step, with the Protec words; R43 leaves the list. Say where R44 then stands, and check it against his answers to Q24 and Q37.
8. Q31 ("a) Yes. b) Orange (it should not happen but could)"): the ranges of the KISS manual are shown on the millivolt steps, and a reading ABOVE them raises a level. Write on the columns of the worksheet W1 that hold the readings in air and in oxygen the limit of the high end of each range, with the manual's quote as its origin (M6 for the air, M7 for the oxygen) and his answer. THE LEVEL IS A QUESTION: he answered "Orange", and question Q45 asks him whether the manual's "DO NOT DIVE" makes it red: the level is written "? (Q45)" for the air; for the oxygen, read Q45 as it is asked (it asks about the air only) and decide nothing: if Q45 does not cover the oxygen, the level of the oxygen limit is his "Orange" as answered, a warning, with ANSWER Q31 as its origin. THE EDGE IS A QUESTION: whether a reading exactly on the number raises it is given by no source: the side is decided (above), the edge is a new question of the sheet that waits for the general question F2 ("at ? (Qn) or above"). THE LOW ENDS of the ranges (9 mV, 35 mV) are NOT written as limits of the columns: for a galvanic cell the levels of the cell types sheet already judge them, and for a solid state sensor the level is question R12 of docs/step-7/questions-for-arnaud.md, filed and not sent (decision D47): say so in the report, write nothing for it. THE WORDS THAT SHOW THE RANGES to the diver ("a) Yes": the ranges are shown): a row of the kind that FORMAT.md gives for a sentence of a manual shown under a step, under R11 for the air and under R42 for the oxygen, with the manual's own sentence as printed (quotes M6 and M7) and nothing added; if FORMAT.md cannot place it, leave it and report.
9. What follows from the eight points and nothing more: the marks "? (Q9)", "? (Q10)", "? (Q19)" that these answers settle leave the sheet; those that wait for Q41, Q42, Q43, Q44, Q45, F2 or W9 (a) stay, each with its question; the "Questions:" lines and the "About" lines of the OPEN questions follow the rows as they now are (Q45 is about the columns that now hold its limit).
The check must pass: "python3 -I -B tools/content/sheet.py check ${SHEET}" exits 0, without weakening a row to get there. Then write the view in your scratch folder and read your sheet there as he will: which questions does it still list as open, and is each one really waiting for him?

FINAL REPORT (it is the whole of what the main session and two checkers read):
- the check: command, last lines, exit code; "diff ${HIS} ${SHEET} | grep -c '^[<>]'";
- the eight points, one by one: his words; what you wrote, on which blocks, with the exact new lines; or why nothing was written;
- the rows and blocks that left the sheet, and the order of the list after the changes (the row identifiers in order);
- the open questions as the view now lists them, each with what it waits for;
- "What the format still cannot write" (or "nothing"), "Points for the main session" (presentation, engineering, proposals of wording that he will see);
- "Questions for Arnaud": the new questions exactly as written on the sheet, or "none".`

const CHECK_SOURCES = (report) => `You are called as the domain-checker of this project.

To check: the content sheet ${ROOT}/${SHEET}, after a content-drafter wrote on it the answers of Arnaud that FORMAT.md version 3 can now take (the eight points of its report). ${HIS} is the sheet as it stood before this round: "diff ${HIS} ${ROOT}/${SHEET}" is what you check, block by block.

${RULES}
YOUR SCRATCH FOLDER: ${SP}check-sources (create it). You change no file of the repository.

YOUR LENS: THE SOURCES AND THE VALUES. Another checker compares each answer of Arnaud with what was written for it, word by word: do not repeat that.
1. Every block that changed: each text against its source by the script and by your own reading of the source (the transcription, the KISS checklist, the quotes M1 to M10 of the manual against docs/step-3/evidence); each value, unit, limit, level, side, duration and role against the sentence that gives it (REQUIREMENTS.md with its line, his answer, the cell types sheet docs/content/cell-types.md). Give each a status with its source: confirmed, differs (both quoted), or not sourced.
2. The limits that this round brings (Q31): the high end of each range of the KISS manual on its column of the worksheet, with the number of the quote (M6 for the air, M7 for the oxygen; docs/step-3/evidence also holds 35 to 65 mV for the Shearwater manuals: REQUIREMENTS.md line 103 gives which end applies), the side "above", the edge left as a question that waits for F2, and the level: "? (Q45)" where question Q45 asks it, his "Orange" (a warning) only where his answer stands unasked. Nothing is written for the low ends (decision D47: question R12 is filed, not sent), and the weight of row R24 is NOT in "kg or lb" (it waits for his yes to W9 (a)). Is any of these decided on the sheet beyond his words? Then generate the checklist file from the sheet into your scratch folder ("python3 -I -B tools/content/generate.py folder docs/content <your scratch folder>/gen") and compare, value by value, what the file carries for every changed row and column with the sheet: the type, the unit or the setting unit, required, per cell, each limit with its level, side, edge, number, unit and sources.
3. The order of the list after the changes, row by row, against his answers on places (Q12, Q16, Q20, Q21, Q23 to Q26, Q36, Q37) and the sentences of REQUIREMENTS.md on the merged Sidewinder checklist; every step of each source still appears (kept, merged with a named row, or under "Source items that are not a row"): count the items of each transcription and the places where each lands.
4. The format: "python3 -I -B tools/content/sheet.py check ${SHEET}" (exit code, output); then what the script does not check and FORMAT.md asks (its section on the limits of the script). No "Arnaud:" or "History:" line changed (compare them all with ${HIS}); no block with a filled "Arnaud:" line changed.
5. What the drafter says the format cannot write: is each point true (read FORMAT.md at the line it cites), and is any row bent to fit?

Report: the items checked, each with its status and source; then "Must be corrected", "Should be corrected", "Remarks"; "Questions for Arnaud" (a diving question that no file answers, or "none"); one line: your verdict.

THE REPORT OF THE DRAFTER (trust none of its claims):
${report}`

const CHECK_WORDS = (report) => `You are called as the domain-checker of this project.

To check: the content sheet ${ROOT}/${SHEET}, after a content-drafter wrote on it the answers of Arnaud that FORMAT.md version 3 can now take (the eight points of its report). ${HIS} is the sheet as it stood before this round.

${RULES}
YOUR SCRATCH FOLDER: ${SP}check-words (create it). You change no file of the repository.

YOUR LENS: HIS WORDS AGAINST WHAT WAS WRITTEN. Another checker compares the texts and the values with their sources: do not repeat that.
1. The answers that this round wrote (Q4, Q6, Q9, Q11, Q19, Q25, Q26, Q31), one by one, and every other line of his that a changed block cites: read the question as it was asked, with its quotes; read his line; then read every line of the sheet that the drafter changed for it. For each: does what was written say exactly what he answered to THAT question; is anything written that his words do not say (a wider reading, an "additional information" turned into a decision, a letter of a two-part question applied to the wrong part); is anything he decided left unwritten with no reason given? Status for each: applied as said; applied wider than said (quote); not applied (the reason given, and whether it holds); does not fit its question (say what a concrete case would show him).
2. The answers that meet each other: Q10, Q13 and the remark on R12; Q10, Q14, Q27 and Q30 (which ticks and which values are optional); Q24, Q26 and Q37 (where the positive check, the oxygen flush and R44 go, and what is left of R43); Q9 and the units. For each group: is what the sheet now says the only reading of his words? If another reading exists, say both.
3. Each NEW question: it quotes his line exactly; it asks one thing, of diving content, that he can answer by a letter or by yes or no; it proposes no answer and defines no word that he left open; it is not already answered by REQUIREMENTS.md (quote the line if it is), by an earlier answer in docs/step-7/questions-for-arnaud.md or in the plan ("Answers from Arnaud"), or by another of his 39 lines. A question that he would find already answered is the finding that matters most: he has asked for fewer questions.
4. Is a question MISSING: a row that the drafter decided where his words do not decide?
5. No "Arnaud:" or "History:" line differs from ${HIS} (compare them all by script); no block with a filled "Arnaud:" line changed.
6. The drafter's lists "Where an answer adds to or differs from REQUIREMENTS.md" and "Points for the main session": is each true, and is one missing?

Report: the answers with their status; then "Must be corrected", "Should be corrected", "Remarks"; "Questions for Arnaud" (or "none"); one line: your verdict.

THE REPORT OF THE DRAFTER (trust none of its claims):
${report}`

const CORRECT = (report, a, b) => `You are called as the content-drafter of this project, for ONE CORRECTION PASS on the sheet ${ROOT}/${SHEET}, on which another content-drafter wrote the answers of Arnaud that FORMAT.md version 3 can now take. Two domain-checkers read the result. You correct what they found under "Must be corrected" and "Should be corrected", and nothing else.

${RULES}
YOUR SCRATCH FOLDER: ${SP}drafter-corrections (create it). Nothing else under /tmp.

WHAT YOU MAY CHANGE: only ${SHEET}, only the blocks whose "Arnaud:" line is EMPTY, the head, and the question blocks whose "Arnaud:" line is empty. You never write or change an "Arnaud:" or a "History:" line. Where the two checkers disagree, or where a finding asks for a decision that is not yours (a reading of his words, a change of FORMAT.md, a sentence of REQUIREMENTS.md), change nothing for it and say so. Where a finding says that a new question is already answered, remove the question and write the row from the answer it cites.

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
