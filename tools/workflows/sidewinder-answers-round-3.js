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
  name: 'sidewinder-answers-round-3',
  description: 'The Sidewinder content sheet, third round: Arnaud answered Q41 to Q46 in the file on 2026-12-07. One content-drafter writes what his six answers decide, two domain-checkers check with two lenses, the drafter corrects once. All on Opus 5.5.',
  phases: [
    { title: 'Apply', detail: 'one content-drafter, in the blocks whose Arnaud line is empty' },
    { title: 'Check', detail: 'two domain-checkers with two lenses' },
    { title: 'Correct', detail: 'the drafter, once, on what the checkers found' },
  ],
}

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const SHEET = 'docs/content/sidewinder.md'
const SP = '/tmp/claude-1000/s/999080772659/scratchpad/sw3/'
const HIS = SP + 'sidewinder.as-he-answered.md'
const BEFORE = SP + 'sidewinder.before.md'

const RULES = `WHERE YOU WORK: the main checkout, ${ROOT}. Start every Bash call with "cd ${ROOT} &&". Other checkouts of this project exist under ${ROOT}/.claude/worktrees: implementers are at work there, never read or write in them.

DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: it runs on another model and Arnaud has asked that sub-agents never use it. Decide by yourself and report.

Do NOT run tools/check.sh (it takes minutes and writes generated files): the scripts of the sheets are enough, "python3 -I -B tools/content/sheet.py check ${SHEET}" and "... view ${SHEET} <a file in your scratch folder>". Never write under docs/step-7/views. No git command that changes anything (no commit, no checkout, no restore, no stash).

THE STATE. Arnaud, the domain expert, answered the questions of the sheet IN THE FILE, on the "Arnaud:" lines: Q1 to Q40 on 2026-12-06 (two rounds applied them: docs/step-7/reviews/sidewinder-answers-1/ and -2/, decisions D46, D52 and D54 of docs/step-7/decisions.md), and on 2026-12-07 the six that were open, Q41 to Q46. ${HIS} is the sheet as committed with his six lines exactly as he typed them (read only). The main session then did the one thing that no agent may do (FORMAT.md, "Who may change a sheet", "A block removed after his answer"): his answer "a" to Q42 removes row R12, whose "Arnaud:" line held a remark of his; the block R12 was taken out of the sheet and his words were moved to a "History:" line of row R20, the row that his remark names. ${BEFORE} is the sheet after that move and before this round (read only): "diff ${BEFORE} ${ROOT}/${SHEET}" shows at any moment what the round changed. The check of the sheet FAILS on ${BEFORE} for what the move leaves to do (the numbers of R12, V6 and V7 are neither used nor listed as removed; the KISS item S1.5 is cited nowhere; R12 in three "About" lines): the round ends with a check at exit 0.
The general question F2 (a value exactly on a printed limit) and the three sentences W9 of docs/step-7/questions-for-arnaud.md are NOT answered: nothing is built on a guess of their answers.

HIS SIX LINES, word for word:
- Q41 (must the planned depth be written to complete the checklist? Yes or no): "No (it's optional)"
- Q42 (a: R12 is removed, as your remark says; b: R12 is kept, with its two values mandatory): "a"
- Q43 (when the diver ticks R17, must the text field of the other mixtures be filled? Yes or no): "Yes (I might come back on this later after I field test the app)"
- Q44 (may the ticks of R22 and R23 also stay empty when the checklist is completed? Yes or no): "Yes"
- Q45 (above 13 mV in air: a) orange, as you answered; b) red, as the sentence of the manual and of REQUIREMENTS.md gives): "b (I understand why they say that, it's the safe way of doing it)."
- Q46 (does a reading of exactly 13 mV in air, or exactly 60 mV in oxygen, raise the level? Yes or no): "No (greater than these values)"
Read each question whole on the sheet, with its quotes, before anything else.

HOW HIS ANSWERS ARE READ (rules learned on the sheet of the application's texts, docs/HANDOFF.md, "What the checkers taught"):
- An answer covers exactly the question asked, nothing wider. Q45 asks about the reading above 13 mV IN AIR only: the level above 60 mV in oxygen stays what he answered to Q31, "Orange", a warning (decision D52 (a)). Q46 was written to wait for the general question F2, and he answered it himself, for these two limits: his line decides the edge of the two limits of Q46 and NOTHING about F2 or about any other limit of the sheet (the battery of R20, the other "Waits for: F2").
- His words are never improved, completed or interpreted in silence. What he adds between brackets explains; "I might come back on this later" decides nothing and opens no question.
- REQUIREMENTS.md wins over every other file and is not changed in this round. Where an answer adds to it or differs from one of its sentences, quote both in the report: the main session asks him before REQUIREMENTS.md follows.
- Arnaud has asked for FEWER QUESTIONS (decision D20 of docs/step-7/decisions.md): a new question is written only where a row cannot be written without a decision of diving content that neither his answers, nor REQUIREMENTS.md, nor an earlier answer of his gives (search REQUIREMENTS.md and docs/step-7/questions-for-arnaud.md before writing one). It quotes his line, asks one short thing that he can answer by a letter or by yes or no, and proposes no answer. A point of presentation or of engineering is never a question for him: it goes in the report for the main session. THE EXPECTED NUMBER OF NEW QUESTIONS IN THIS ROUND IS ZERO.
- Nothing from memory: no limit, level, duration, unit, order or wording comes from what you know about rebreathers.
`

const APPLY = `You are called as the content-drafter of this project, to WRITE ON ONE CONTENT SHEET WHAT SIX ANSWERS OF ARNAUD DECIDE.

The sheet: ${ROOT}/${SHEET} (the merged Sidewinder checklist). Its format: docs/content/FORMAT.md, version 3, whole (the forms are shown on the fixture tools/content/tests/fixtures/sample-unit.md), with "The \`Arnaud:\` line and \`History:\`", "Who may change a sheet", "A block removed after his answer" and "Questions that concern every unit". Its source documents: those your instructions list for the Sidewinder, and the sheet of the cell types docs/content/cell-types.md, which must stay beside the sheet.

${RULES}
YOUR SCRATCH FOLDER: ${SP}drafter (create it). Nothing else under /tmp.

READ FIRST: docs/step-7/reviews/sidewinder-answers-2/report-drafter.md and correction-report.md (how the last round wrote a merged row, a removed block, a limit with an open level and an open edge); decisions D46, D47, D50, D52 and D54 of docs/step-7/decisions.md.

WHAT YOU MAY CHANGE: only ${SHEET}, and in it only the blocks whose "Arnaud:" line is EMPTY, the head (its "Removed" list and "Last numbers"), and the "About" line of a question where it names a removed block only if the check asks for it (read FORMAT.md first: an answered question may name a removed block once the head lists it as removed). You never write or change an "Arnaud:" or a "History:" line. The answered question blocks keep every other line as it is.

THE TASK. For each point: read the question as asked and his line again; write exactly what his words decide, in the form of FORMAT.md version 3; his answer is the origin ("ANSWER Q41" and so on); every step of a source still appears (kept, merged with a row you name, or under "Source items that are not a row").
1. Q41 ("No (it's optional)"): the planned depth (value V1 of row R4, which row R9 names since Q6) is optional: the mark "? (Q41)" leaves; the "Questions:" line of R9 follows.
2. Q42 ("a"): row R12 is removed. The block is already out and his remark is on a "History:" line of R20. You finish: the head lists R12 and its values V6 and V7 as removed; the KISS item S1.5 ("My PPO2 display uses ________ batteries and they have ________ hours left on them.") must be accounted for. TWO FORMS EXIST, and you choose by his words and by FORMAT.md, and say why: (A) merged on row R20 ("Source: merged, KISS S1.5", with its "Printed" line, and a "Why" that says only what his words say: his remark names R20 as the row that makes it redundant, his answer to Q13 says that the PPO2 display of that item is the dive computer whose battery is on R20, and his answer to Q42 removes the row; the two blanks of the item get no value); or (B) a block under "Source items that are not a row" with "Kept: no" and "ANSWER Q42" as its origin. The History line on R20 says "merged into this row": if you choose (B), say in the report that the History line (which you cannot change) then says more than the sheet, for the main session. His remark also says "We should have a field to input the current voltage of the battery (like my manual addition on the Protec sheet)": row R20 already holds that field (value V14); change nothing for it, and say so. The marks "? (Q10)" of V6 and V7 left with the block.
3. Q43 ("Yes ..."): when the diver ticks row R17, its text field (value V20) must be filled; R17 itself stays optional (his answer to Q14). Write it in the form that FORMAT.md gives for a value that is required on an optional step; if FORMAT.md cannot say "required once the step is ticked", write the nearest form that says nothing more than his words, and report the point under "What the format still cannot write", with the line of FORMAT.md.
4. Q44 ("Yes"): the ticks of rows R22 and R23 may stay empty: their "Step:" lines.
5. Q45 ("b ..."): the level of the limit above 13 mV in air, on its column of the worksheet W1, is the red level, a critical warning (the word that FORMAT.md uses), with ANSWER Q45 among its origins and the sentence of REQUIREMENTS.md that the question quotes. The level of the limit above 60 mV in oxygen does NOT change.
6. Q46 ("No (greater than these values)"): on the two limits that carry "? (Q46)" (above 13 mV in air, above 60 mV in oxygen), a reading exactly on the number does not raise the level: the edge that FORMAT.md writes for "above, the number itself excluded", with ANSWER Q46 as its origin. The block of Q46 keeps its line "Waits for: F2" (it is an answered block); if the check refuses that line beside his answer, change nothing and report it.
7. What follows from the six points and nothing more: the "Questions:" and "About" lines of the rows and of the OPEN questions follow the rows as they now are. No other mark of the sheet is touched (those that wait for F2 or for W9 (a) stay).
The check must pass: "python3 -I -B tools/content/sheet.py check ${SHEET}" exits 0, without weakening a row to get there. Then write the view in your scratch folder and read your sheet there as he will: which questions does it still list as open, and is each one really waiting for him?

FINAL REPORT (it is the whole of what the main session and two checkers read):
- the check: command, last lines that are not "info", exit code; "diff ${BEFORE} ${SHEET} | grep -c '^[<>]'";
- the six points, one by one: his words; what you wrote, on which blocks, with the exact new lines; or why nothing was written; for point 2, the form you chose and why;
- the order of the list after the changes (the row identifiers in order);
- the open questions as the view now lists them, each with what it waits for;
- "Where an answer adds to or differs from REQUIREMENTS.md" (both quoted, with the line of REQUIREMENTS.md): in particular what lines 143 to 151 say of a range "printed by a checklist" and of the ranges of a manual, beside his answers to Q31, Q45 and Q46, which apply a range of the KISS MANUAL to galvanic cells on the Sidewinder, with a red level above 13 mV in air (decision D52 (f)); and whether any sentence of REQUIREMENTS.md speaks of a value exactly on a limit;
- "What the format still cannot write" (or "nothing"), "Points for the main session" (presentation, engineering);
- "Questions for Arnaud": the new questions exactly as written on the sheet, or "none".`

const CHECK_SOURCES = (report) => `You are called as the domain-checker of this project.

To check: the content sheet ${ROOT}/${SHEET}, after a content-drafter wrote on it what six answers of Arnaud decide (Q41 to Q46). "diff ${BEFORE} ${ROOT}/${SHEET}" is what the drafter did; "diff ${HIS} ${BEFORE}" is what the main session did before it (the block R12 removed, his remark moved to a History line of R20). You check both, block by block.

${RULES}
YOUR SCRATCH FOLDER: ${SP}check-sources (create it). You change no file of the repository.

YOUR LENS: THE SOURCES AND THE VALUES. Another checker compares each answer of Arnaud with what was written for it, word by word: do not repeat that.
1. Every block that changed: each text against its source by the script and by your own reading of the source (the two transcriptions, the quotes M1 to M10 of the manual against docs/step-3/evidence); each value, unit, limit, level, side, edge and "required" against the sentence that gives it (REQUIREMENTS.md with its line, his answer, the cell types sheet docs/content/cell-types.md). Give each a status with its source: confirmed, differs (both quoted), or not sourced.
2. The two limits of the worksheet W1 above the ranges of the KISS manual: the number of each against its quote (M6: 13 mV in air; M7: 60 mV in oxygen), the side (above), the edge (the number itself does NOT raise: his answer to Q46), the level (air: critical, his answer to Q45 and the sentence of REQUIREMENTS.md on "prohibited"; oxygen: a warning, his "Orange" of Q31, unchanged). Is anything else of the worksheet or of the cell limits changed? Then generate the checklist file from the sheet into your scratch folder ("python3 -I -B tools/content/generate.py folder docs/content <your scratch folder>/gen"; read the script's help first if this form is refused) and compare, value by value, what the file carries for every changed row and column with the sheet: the step (mandatory or optional), each value with its type, unit and whether it is required, each limit with its level, side, edge, number, unit and sources; and that nothing of row R12 (its text, V6, V7) is left in the file while row R20 keeps its tick, its voltage field and its limit as before.
3. The item KISS S1.5 after the removal of R12: where it lands (merged on R20, or "Source items that are not a row"), its "Printed" line character for character against docs/step-5/research/sidewinder/kiss-predive-checklist.md, and whether every other item of each source still appears: count the items of each transcription and the places where each lands. The order of the list after the change: only R12 left, nothing else moved.
4. The format: "python3 -I -B tools/content/sheet.py check ${SHEET}" (exit code, the lines that are not "info"); then what the script does not check and FORMAT.md asks (its section on the limits of the script), and "A block removed after his answer": the History line of R20 against the form that FORMAT.md gives, his words in it character for character against the "Arnaud:" line of R12 in ${HIS}. No "Arnaud:" line differs between ${HIS} and the sheet except the one of the removed block (compare them all by script); no block with a filled "Arnaud:" line changed, except what FORMAT.md lets the check ask of an "About" line.
5. What the drafter says the format cannot write (the field of R17 required once the step is ticked, if it says so): is each point true (read FORMAT.md at the line it cites), and is any row bent to fit? What does the generated file say for that field, and what would an application that follows the file ask of the diver: more than his "Yes" to Q43, or less?

Report: the items checked, each with its status and source; then "Must be corrected", "Should be corrected", "Remarks"; "Questions for Arnaud" (a diving question that no file answers, or "none"); one line: your verdict.

THE REPORT OF THE DRAFTER (trust none of its claims):
${report}`

const CHECK_WORDS = (report) => `You are called as the domain-checker of this project.

To check: the content sheet ${ROOT}/${SHEET}, after a content-drafter wrote on it what six answers of Arnaud decide (Q41 to Q46). "diff ${BEFORE} ${ROOT}/${SHEET}" is what the drafter did; "diff ${HIS} ${BEFORE}" is what the main session did before it (the block R12 removed, his remark moved to a History line of R20).

${RULES}
YOUR SCRATCH FOLDER: ${SP}check-words (create it). You change no file of the repository.

YOUR LENS: HIS WORDS AGAINST WHAT WAS WRITTEN. Another checker compares the texts and the values with their sources and reads the generated file: do not repeat that.
1. The six answers, one by one: read the question as it was asked, with its quotes; read his line; then read every line of the sheet that changed for it. For each: does what was written say exactly what he answered to THAT question; is anything written that his words do not say (a wider reading, a bracket turned into a decision, Q45 applied to the oxygen, Q46 applied to another limit or taken as an answer to F2); is anything he decided left unwritten with no reason given? Status for each: applied as said; applied wider than said (quote); not applied (the reason given, and whether it holds); does not fit its question (say what a concrete case would show him).
2. The answers that meet each other: Q10, Q13, his remark on R12 and Q42 (the row is removed: is "merged into R20" what his words say, or more? His remark: "That field is never going to be filled, it's useless. We should have a field to input the current voltage of the battery (like my manual addition on the Protec sheet). It's redundant with R20 (which is much better)". Say which of the two forms, merged on R20 or "Source items that are not a row", says his words and nothing more, and whether the History line on R20 is then true); Q6, Q10 and Q41 (the planned depth: optional as a value of the header AND where R9 names it); Q14 and Q43 (R17 optional, its field required once ticked); Q10, Q30 and Q44 (the values and the ticks of R22 and R23); Q31, Q45 and Q46 (air and oxygen: two levels, one edge). For each group: is what the sheet now says the only reading of his words? If another reading exists, say both.
3. Each NEW question, if any (none is expected): it quotes his line exactly; it asks one thing, of diving content, that he can answer by a letter or by yes or no; it proposes no answer; it is not already answered by REQUIREMENTS.md, by docs/step-7/questions-for-arnaud.md, by the plan ("Answers from Arnaud") or by another of his lines. A question that he would find already answered is the finding that matters most.
4. Is a question MISSING: a row that the drafter decided where his words do not decide?
5. The view ("python3 -I -B tools/content/sheet.py view ${SHEET} <a file in your scratch folder>"): which questions does it list as open, and is each one really waiting for him (for what: F2, W9 (a), something else)? Does the view show him the two levels (red in air, orange in oxygen) and the edge as he would expect to read them?
6. The drafter's list "Where an answer adds to or differs from REQUIREMENTS.md": is each true (read the lines of REQUIREMENTS.md), and is one missing? Decision D52 (f) says that one sentence will be proposed to him for REQUIREMENTS.md on the ranges of the KISS manual applied to galvanic cells on the Sidewinder: quote the sentences of REQUIREMENTS.md that such a sentence would stand beside (lines 143 to 151), and say exactly what his answers to Q31, Q45 and Q46 add to them, in his words only. Do not write the sentence.

Report: the answers with their status; then "Must be corrected", "Should be corrected", "Remarks"; "Questions for Arnaud" (or "none"); one line: your verdict.

THE REPORT OF THE DRAFTER (trust none of its claims):
${report}`

const CORRECT = (report, a, b) => `You are called as the content-drafter of this project, for ONE CORRECTION PASS on the sheet ${ROOT}/${SHEET}, on which another content-drafter wrote what six answers of Arnaud decide (Q41 to Q46). Two domain-checkers read the result. You correct what they found under "Must be corrected" and "Should be corrected", and nothing else. If neither found anything to correct, change nothing and say so.

${RULES}
YOUR SCRATCH FOLDER: ${SP}drafter-corrections (create it). Nothing else under /tmp.

WHAT YOU MAY CHANGE: only ${SHEET}, only the blocks whose "Arnaud:" line is EMPTY, the head, and the question blocks whose "Arnaud:" line is empty. You never write or change an "Arnaud:" or a "History:" line. Where the two checkers disagree, or where a finding asks for a decision that is not yours (a reading of his words, a change of FORMAT.md, a sentence of REQUIREMENTS.md, the History line of R20), change nothing for it and say so. Where a finding says that a new question is already answered, remove the question and write the row from the answer it cites.

The check must pass at the end: "python3 -I -B tools/content/sheet.py check ${SHEET}" exits 0.

FINAL REPORT: the check (command, the last lines that are not "info", exit code); each finding of each checker: corrected (the rows, what changed), or not corrected and why; the new questions as they now stand on the sheet, exactly as written, or "none"; what is left for the main session.

THE REPORT OF THE FIRST DRAFTER:
${report}

THE REPORT OF THE CHECKER OF THE SOURCES AND THE VALUES:
${a}

THE REPORT OF THE CHECKER OF HIS WORDS:
${b}`

phase('Apply')
const applied = await agent(APPLY, { label: 'content-drafter: write his six answers on the Sidewinder sheet', phase: 'Apply', agentType: 'content-drafter' })
if (!applied) return { applied: null }

phase('Check')
const [sources, words] = await parallel([
  () => agent(CHECK_SOURCES(applied), { label: 'domain-checker: the sources and the values', phase: 'Check', agentType: 'domain-checker' }),
  () => agent(CHECK_WORDS(applied), { label: 'domain-checker: his words against what was written', phase: 'Check', agentType: 'domain-checker' }),
])

phase('Correct')
const corrected = await agent(CORRECT(applied, sources || '(this checker did not answer)', words || '(this checker did not answer)'), { label: 'content-drafter: one correction pass', phase: 'Correct', agentType: 'content-drafter' })
return { applied, sources, words, corrected }
