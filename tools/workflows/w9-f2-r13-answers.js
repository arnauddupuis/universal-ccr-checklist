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
  name: 'w9-f2-r13-answers',
  description: 'Arnaud answered F2, W9 (yes to the three sentences) and R13 in the chat on 2026-12-07: in ONE worktree, a documenter records his words and makes REQUIREMENTS.md and its reading follow, a content-drafter makes the Sidewinder sheet follow, an implementer makes the tests follow; then a domain-checker and a reviewer read the whole. All on Opus 5.5.',
  phases: [
    { title: 'Record', detail: 'his words; REQUIREMENTS.md, three sentences; the reading' },
    { title: 'Sheet', detail: 'the weight of row R24 by the setting; the quotes of REQUIREMENTS.md that changed; the origin of the critical level of C1' },
    { title: 'Tests', detail: 'the tests on the shipped Sidewinder file follow; the whole check at exit 0' },
    { title: 'Check', detail: 'one domain-checker and one reviewer on the whole branch' },
  ],
}

// args: { main: the commit of main at the launch }

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const SP = '/tmp/claude-1000/s/999080772659/scratchpad/'

const NO_ADVISOR = `DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: it runs on another model and Arnaud has asked that sub-agents never use it. Decide by yourself and report.`

const HIS = `HIS MESSAGE, whole, as he typed it in the chat on 2026-12-07 (five lines):
F2. It's a rule for all printed limits.
W9. Yes to the 3 of them.
W9 a. Yes
R13. No (only galvanic cells).
My phone. It's a Pixel 8a with Android 16

WHAT HE ANSWERED. Earlier the same day he had written "Q46. Remind me what are F2 and W9 please", and the main session quoted to him, word for word, F2 and W9 as they are filed in docs/step-7/questions-for-arnaud.md (the text under each label, with the three proposed sentences of W9 between backticks), ending with "Yes to the three, or your words? And for F2: one rule for all, or row by row?". A later message of the main session ended with three short things: "W9 (a): "the Imperial setting only changes depths to feet and weights to pounds (lb)." Yes or no? Until then the weight field of R24 takes a number and shows "Unit not decided yet"."; "R13 (new): On this trip, will your Sidewinder carry a solid state sensor? Yes or no. If yes, I have three follow-ups on its low readings and age; if no, nothing more is needed for the trip." (R13 is filed in questions-for-arnaud.md); and "Your phone: model and Android version (the app needs Android 14 or later)."

HOW HIS LINES ARE READ (decided by the main session; nothing wider):
- "W9. Yes to the 3 of them." and "W9 a. Yes": he accepts the three sentences proposed under W9 (a), (b) and (c), character for character as filed between backticks.
- "R13. No (only galvanic cells).": no solid state sensor on his Sidewinder on this trip. It decides nothing about the general question R12 (a solid state sensor below the ranges of the KISS manual), which stays filed and open, nor about F14 (b) or the questions of the cell types sheet.
- "F2. It's a rule for all printed limits.": there is ONE rule for all printed limits, not a decision row by row. WHICH rule is NOT decided by his line: F2 as filed says in brackets "(a value exactly on the printed number is inside the limit, no warning)", but on the Sidewinder sheet he answered that exactly 1.25 V with the printed "(>1.25V)" IS a warning (Q17: "Yes a warning (orange)") and that exactly 13 mV with "between 9 and 13" is NOT (Q46: "No (greater than these values)"). The two fit a rule "read the limit as printed", not the brackets of F2. The main session asks him (a new label, see below). So: his words go on the "Arnaud:" line of F2 exactly; NOTHING in REQUIREMENTS.md, in the reading or on a sheet changes for F2 in this task, and no limit of any sheet is rewritten from it.
- "My phone. It's a Pixel 8a with Android 16": not a diving answer; it is kept in the chat record only.`

const DOC = `You are called as the documenter of this project. You work in a NEW git worktree of your own, cut from main at ${args.main}: check first "git rev-parse --show-toplevel", "git branch --show-current" and that ${args.main} is an ancestor of your HEAD. You commit on the branch of your worktree only (new commits; never amend, never a merge, never a push, no git command that rewrites a file). Never write in the main checkout ${ROOT} nor in another worktree (many agents are at work under .claude/worktrees). A new worktree has no packages and no generated code: tools/check.sh makes them; run it once before any change (exit 0 is expected; report it). Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH).

${NO_ADVISOR}

YOUR SCRATCH FOLDER: ${SP}w9/doc (create it). Nothing else under /tmp.

THE TASK: Arnaud, the domain expert, answered in the chat. You record his words, REQUIREMENTS.md follows his yes to the three sentences of W9, and the reading of the requirements follows it. TWO OTHER AGENTS CONTINUE IN YOUR WORKTREE AFTER YOU (a content-drafter for the Sidewinder sheet, then an implementer for the tests): tools/check.sh will NOT exit 0 on your commit, because a content sheet quotes a sentence of REQUIREMENTS.md that you change; that is expected: you report EXACTLY which lines of the check fail and why, and you make sure nothing ELSE fails. This task NAMES these files, and you change no other: REQUIREMENTS.md; docs/step-7/questions-for-arnaud.md (the "Arnaud:" lines of F2, W9 and R13, and one new question, below); docs/step-7/chat-2026-12-07-sidewinder.md (a second exchange added after the first, in the same shape); docs/step-7/requirements-reading.json and what its tools generate from it (docs/step-7/requirements-reading.md, docs/step-5/requirements-coverage.md and the other files that tools/step5-plan/generate.py writes); tools/step5-plan/generate.py (its table NEW only). No code, no test, no content sheet, no decisions.md, no HANDOFF.md.

NOTHING FROM MEMORY, AND HIS WORDS ARE NEVER IMPROVED: the three sentences of W9 go into REQUIREMENTS.md character for character as they are filed between backticks under W9 (copy them by script from docs/step-7/questions-for-arnaud.md and compare). You add no word about rebreathers, cells or limits of your own anywhere.

${HIS}

WHAT YOU DO:
1. docs/step-7/chat-2026-12-07-sidewinder.md: read it first (it holds the first exchange of the day: W10). Add the second exchange after it, in the same shape: what he answered (as described above: say plainly that the texts of F2 and W9 were quoted from the file, and give the three short things in the words above); his five lines, exactly; then, marked as ours and not his, how each line is read (the list above, no more). Correct nothing of the first exchange, except one sentence if it is there: the first record says of the reminder of F2 and W9 that it "was done in the chat the same day": that is now shown by his answer; leave it.
2. docs/step-7/questions-for-arnaud.md: the "- Arnaud:" line under F2, under W9 and under R13, in the chat form the file already uses (his words between double quotes, then "(chat, 2026-12-07)"; look at the line under W10): F2: "It's a rule for all printed limits."; W9: his two lines "W9. Yes to the 3 of them." and "W9 a. Yes", each whole in its own quotes on the one line, as W10 does; R13: "No (only galvanic cells).". Then ONE new question, filed right after F2's block, with the next free label of the F family (read the file for the last one used; the labels never change), in these words exactly:
**<label>. The rule of F2, in one case.** You answered F2: "It's a rule for all printed limits." Your two answers on the Sidewinder sheet: exactly 1.25 V with the printed "(>1.25V)" is a warning (Q17); exactly 13 mV with "between 9 and 13" is not (Q46). Which rule is it? a) A printed limit is read as it is written: ">" or "<" leaves the number itself outside, and "between", "min", "max" or "x to y" keep it inside. b) A value exactly on the printed number is always inside the limit: then exactly 1.25 V raises nothing, and Q17 changes. a or b.

- Arnaud:
Nothing else of that file changes (run "git diff" on it and read every changed line).
3. REQUIREMENTS.md, three changes, with NO line of the file added or removed ("wc -l" the same before and after; other documents cite its lines):
 (a) on line 37, the words "the Imperial setting only changes depths to feet." are REPLACED by the sentence of W9 (a): the Imperial setting only changes depths to feet and weights to pounds (lb).
 (b) the sentence of W9 (b), "The negative and the positive check of the Sidewinder are a tick only: no field is added to record their PO2.", is APPENDED AT THE END of the line that W9 (b) cites (the line that says that when a checklist prints a limit but no blank to write the value, "the pre-configured checklist adds a field to record the value": W9 says line 208; check the number against the file as it stands).
 (c) the sentence of W9 (c), "Two more steps are at their Protec place: the positive check, right after the oxygen flush, and the mouthpiece and mushroom valve check, among the assembly steps.", is INSERTED on line 207 RIGHT AFTER the sentence that ends "...the millivolts in air first, then the oxygen flush." (W9 (c) says "added after that sentence"), before whatever follows it on that line today (the line now ends with the four sentences on the ranges of the KISS manual that he accepted the same day as W10 (a): they stay, unchanged, after your insertion).
 "git diff REQUIREMENTS.md" shows three changed lines and nothing else; each old line is kept whole except the replaced words of (a).
4. The reading follows. The procedure is in docs/HANDOFF.md, under "Milestone M0: where it stands": "After any change of REQUIREMENTS.md" (correct the rows and quotes of docs/step-7/requirements-reading.json, "python3 -I tools/requirements-reading/reading.py stamp docs/step-7/requirements-reading.json", render, "python3 -I tools/step5-plan/generate.py", a milestone for each new row in the table NEW, a test names a new row only if its milestone is in tools/gates-done.txt). Read how the change of the same day was made ("git show 3f99d9b" for its diff of the JSON and of generate.py). (a) CHANGES the sentence that existing rows quote (search the JSON for "only changes depths to feet": among them the rows about units, PLAT-30 and PLAT-31 or their neighbours): each such row keeps its identifier and its milestone, gets the new quote, and is marked as the reading marks a row whose sentence changed (read reading.py for the statuses: "same", "reworded", "corrected", "changed", "new"; the weight is a NEW statement: decide, by how the reading treated the earlier changes of a sentence, whether it is one changed row or one changed row plus one new row for the weights, and say why); (b) and (c) are new rows of the family of the Sidewinder checklist (PRE), after its last number, in MC, as the rows of that line are. No row may land in a milestone listed in tools/gates-done.txt (M0, M2, M3) unless it was already there: if a CHANGED row is in such a milestone, a test names it beside its OLD sentence: search test/ and lib/ for the old sentence ("grep -rn 'only changes depths to feet' lib test tools docs/content docs/step-7/*.md"), and LIST every hit in your report for the two agents after you; you change none of them.
5. Run tools/check.sh and report every line that fails and why (expected: the content sheets step, where docs/content/sidewinder.md quotes the old sentence of line 37 as an origin; perhaps a test that quotes it). Commit your work as ONE commit. Then "python3 -I tools/gate.py M0", M2, M3, M4: each line.

YOUR FINAL ANSWER (short; the two agents after you read it): your worktree path, your branch, your commit; "git diff ${args.main} --stat"; the three changed lines of REQUIREMENTS.md with their numbers, before and after; the rows of the reading that changed and that are new (identifier, milestone, status, quote); the "Arnaud:" lines exactly as written and the label of the new question; tools/check.sh: every failing line; the list of every place of the repository that still holds the old sentence of line 37, with file and line; the gate lines; "Points for the main session"; "Questions for Arnaud" (a diving question only, or "none").`

const SHEET = (doc) => `You are called as the content-drafter of this project, to make ONE CONTENT SHEET FOLLOW THREE ANSWERS OF ARNAUD AND THE SENTENCES OF REQUIREMENTS.md THAT CAME FROM THEM.

WHERE YOU WORK: NOT the main checkout. A documenter has just worked in the git worktree ${doc.worktree} (branch ${doc.branch}, at ${doc.end_commit}); you continue there: start every Bash call with "cd ${doc.worktree} &&", and check "git rev-parse --show-toplevel", "git branch --show-current" and "git status --short" (clean) first. An implementer continues after you in the same worktree. You commit your work on that branch as ONE new commit (never amend, never a merge, never a push, no git command that rewrites a file). Never write in the main checkout ${ROOT} nor in another worktree.

${NO_ADVISOR}

Do NOT run tools/check.sh: the scripts of the sheets are enough ("python3 -I -B tools/content/sheet.py check docs/content/sidewinder.md" and "... view docs/content/sidewinder.md docs/step-7/views/sidewinder.view.md": in THIS task you DO write the reading copy, in the same commit as the sheet: a commit that changes a sheet carries its reading copy). YOUR SCRATCH FOLDER: ${SP}w9/drafter (create it). Nothing else under /tmp.

The sheet: docs/content/sidewinder.md (the merged Sidewinder checklist). Its format: docs/content/FORMAT.md, version 3 (with "The \`Arnaud:\` line and \`History:\`", "Who may change a sheet", "Questions that concern every unit": how a row is written once a general question is answered). The rounds before: docs/step-7/reviews/sidewinder-answers-3/ and decision D57 of docs/step-7/decisions.md.

${HIS}

WHAT CHANGED BEFORE YOU, in this worktree (the documenter's report is at the end): REQUIREMENTS.md line 37 now says "the Imperial setting only changes depths to feet and weights to pounds (lb)." in place of "the Imperial setting only changes depths to feet."; two sentences were added on the lines of the Sidewinder checklist (the negative and the positive check are a tick only; two more steps at their Protec place); the same day, line 207 gained the sentences on the ranges of the KISS manual ("A reading above 13 mV in air is a critical warning (red): the manual says "DO NOT DIVE" outside that range." and its neighbours).

WHAT YOU MAY CHANGE: only docs/content/sidewinder.md (and its reading copy, generated), and in the sheet only the blocks whose "Arnaud:" line is EMPTY, the head, and what the check asks of a line of an answered question when a quote of REQUIREMENTS.md that it carries has changed (read FORMAT.md and the checker first: a REQ quote of an ANSWERED question whose sentence has since been corrected is a record and gives an info line, not a failure: then you leave it). You never write or change an "Arnaud:" or a "History:" line. Nothing from memory: no unit, limit, level or wording comes from what you know about rebreathers.

THE TASK:
1. THE WEIGHT (his answers to Q9 on the sheet and to W9 (a)): the value of row R24 that still carries "? (Q9)" (the unit of the weight) is written with the unit that follows the Metric or Imperial setting, in the form that FORMAT.md gives for a weight ("kg or lb"), with ANSWER Q9 and the new sentence of line 37 as its origins. With it, question Q9 is no longer open in the reading copy.
2. THE QUOTES OF REQUIREMENTS.md THAT CHANGED: every origin of a row that quotes the old sentence of line 37 ("the Imperial setting only changes depths to feet.") now quotes the sentence as it stands (the depths of rows R4, R40, R41 and any other: find them all with the check, which fails on each). The statement about depths is unchanged; only the quote follows.
3. THE ORIGIN OF THE CRITICAL LEVEL OF COLUMN C1 (decision D57 (d)): the limit above 13 mV in air cited, for its level, the sentence of line 88 of REQUIREMENTS.md ("If the manufacturer's manual says that diving is "prohibited" outside the limit, it is a critical warning (red)."), which stands under "Printed limits that are not about cells". REQUIREMENTS.md now has his own sentence for it on line 207: the origin cites that sentence in place of the one of line 88; the other origins of the limit stay (the quotes of the manual, his answers). For the limit above 60 mV in oxygen on column C3 and for the edge of both limits, the same line 207 now has a sentence each ("A reading above 60 mV in oxygen is a warning (orange)."; "A reading of exactly 13 mV or exactly 60 mV raises nothing."): add each as an origin beside his answers, changing no level, side, edge or number. And the two notes that show the ranges (rows R50 and R51) may cite "The millivolt steps of the Sidewinder show the ranges of the KISS manual: 9 to 13 mV in air, 35 to 60 mV in oxygen." as an origin, if their blocks are open to you; their texts do not change.
4. NOTHING ELSE: no row is rewritten for F2 (see how his line is read), the battery limit of row R20 stays as it is, nothing is written for a solid state sensor, and W9 (b) and (c) change no row (the sheet already writes the negative and the positive check as ticks only and the two steps at their Protec place: check it, and if a row DIFFERS from one of the two new sentences, change nothing and say it first in your report).
The check must pass: "python3 -I -B tools/content/sheet.py check docs/content/sidewinder.md" exits 0; then the same on docs/content/cell-types.md and docs/content/app-texts.md (they may quote the changed sentence too: if one fails for that, it is NOT yours to change: report its failing lines exactly). Then write the reading copy, read it as he will (which questions does it still list as open), and commit the sheet and its reading copy together.

FINAL REPORT (the implementer after you and two checkers read it): the check of each of the three sheets (exit code, the lines that are not "info"); your commit; "git diff ${doc.end_commit} --stat"; each of the four points: what you wrote, on which blocks, with the exact old and new lines; the open questions as the reading copy now lists them; what the generated checklist file will carry differently (the unit of the weight; the sources of the limits): say it so that the implementer knows which tests of test/rules must follow; "Points for the main session"; "Questions for Arnaud": none expected.

THE REPORT OF THE DOCUMENTER:
${doc.report}`

const TESTS = (doc, sheet) => `You are called as the implementer of this project, for ONE SMALL TASK: THE TESTS FOLLOW a change of REQUIREMENTS.md and of the Sidewinder content sheet, after three answers of Arnaud, the domain expert, in the chat on 2026-12-07.

WHERE YOU WORK. You are NOT given a new worktree: a documenter, then a content-drafter, have just worked in ${doc.worktree} (branch ${doc.branch}); you continue there. YOUR SHELL MAY START IN ANOTHER FOLDER: go into that worktree first, and check "git rev-parse --show-toplevel", "git branch --show-current", "git log --oneline -4" and "git status --short" (clean) before any change; check that ${args.main} is an ancestor of HEAD. No other agent works in it now. New commits only: never amend, never a merge, never a push, no git command that rewrites a file. Never write in the main checkout ${ROOT} nor in another worktree. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH).

${NO_ADVISOR}

YOUR SCRATCH FOLDER: ${SP}w9/tests (create it). Nothing else under /tmp; at most one copy of the project in it, its build and .dart_tool folders deleted at the end.

${HIS}

WHAT CHANGED BEFORE YOU (the two reports are at the end; trust none of their claims, read the diff: "git diff ${args.main} HEAD"): REQUIREMENTS.md (line 37: "the Imperial setting only changes depths to feet and weights to pounds (lb)."; two sentences added on the lines of the Sidewinder checklist) with its reading; docs/content/sidewinder.md with its reading copy (the weight of row R24 now follows the Metric or Imperial setting; the origins of several rows quote the new sentences; the origin of the critical level of column C1 cites his sentence of line 207 in place of the sentence of line 88).

WHAT YOU DO:
1. Run tools/check.sh: it regenerates assets/checklists from the sheet and fails where a test or a text held the old content. That list is your work list: report it whole (each failure, what it expected, what it now gets).
2. Make each follow, each expected value read from the sheet, from the generated file by a reader of its own, or from the quoted sentence of REQUIREMENTS.md, never typed from the failure message: in test/rules/shipped_sidewinder_values_test.dart, the test of the weight of row R24, named "present behaviour, not decided" for question Q9, now holds what the sheet decides (a number whose unit follows the setting of weights; what the rules do with it: nothing is judged on it: say so in its name); the test of column C1 in test/rules/shipped_files_run_test.dart quotes the sentence of line 88 of REQUIREMENTS.md as the origin of the critical level: it now quotes the sentence of line 207 that the sheet cites, and may NAME its requirement (docs/step-7/requirements-reading.md gives the identifier of "A reading above 13 mV in air is a critical warning (red): ..." and of its neighbours on line 207: PRE-40 to PRE-43; name each only beside its sentence, word for word, in a test that proves it on the shipped file: above 13 mV in air critical; above 60 mV in oxygen a warning; exactly on either number nothing; the ranges shown by the two notes); every other place of lib/, test/ and tools/ that quotes the OLD sentence of line 37 (the documenter lists them; search again yourself): a comment, the description of a text in lib/l10n (the note under the Metric or Imperial setting, "settingsMeasurementNote", SAYS to a diver what the setting changes: its English text and its four translations must now be true: the setting changes depths to feet AND weights to pounds; pressures stay in bar: change the five texts, all drafts, and the test that holds them), a test name. A requirement is named only beside its sentence as it stands NOW.
3. One thing left by the review of the tests of the round before (docs/step-7/reviews/sidewinder-answers-3/tests-review.md, "Should be corrected", 1): in test/rules/shipped_files_run_test.dart, the whole runs assert that every recorded limit warning at a place carries a key that the oracle raises at that place (the reviewer's fault M5: the limit of C1 also applied to C3 passed every whole run). Do it; that fault must now fail a whole run.
4. NOT YOURS: lib/rules, lib/data, the content sheets, the reading copies, REQUIREMENTS.md, the reading. If a test can only pass with a change of one of them, stop on that point and report. Other implementers are at work in other worktrees on lib/data/db, lib/rules/completion.dart, lib/rules/worksheet_table.dart, lib/ui/run, lib/startup, lib/app.dart, lib/ui/settings (a later task changes the settings screen: you touch only the five texts of "settingsMeasurementNote" in lib/l10n and the tests that hold them, nothing of lib/ui/settings).
5. tools/check.sh exits 0 on your last commit, with a clean tree. Then "python3 -I tools/gate.py M0", M2, M3, M4.
FAULTS, at least six, each in a copy in your scratch folder: the weight back to an open unit; the weight given the unit of a depth; the level of C1 lowered in the generated file only; the limit of C1 also applied to C3 (the reviewer's M5); the note of the setting saying depths only; a test of PRE-41 made to pass at exactly 13 mV. Say what each test printed.

Final report: tools/check.sh (the first run with its work list; the last run: last lines, exit code); the gate lines; each commit you made; git status --short; what you did with each item of the work list; the five texts of the note of the setting, before and after; the faults and what each printed; "Decisions taken"; "What I did not do"; "Questions for Arnaud" (a diving question only, or "none").

THE REPORT OF THE DOCUMENTER:
${doc.report}

THE REPORT OF THE CONTENT-DRAFTER:
${sheet}`

const CHECK = (doc, sheet, tests) => `You are called as the domain-checker of this project.

To check: ONE branch, ${doc.branch}, at ${tests.end_commit}, in the worktree ${doc.worktree} (three agents wrote it one after the other and have finished: you read it there, READ ONLY: start every Bash call with "cd ${doc.worktree} &&" and check "git rev-parse --short HEAD" first; you change no file anywhere, run no git command that changes anything, and do not run tools/check.sh). The change is "GIT_OPTIONAL_LOCKS=0 git diff ${args.main} ${tests.end_commit}". Your scratch folder: ${SP}w9/check (create it); nothing else under /tmp.

${NO_ADVISOR}

${HIS}

WHAT TO CHECK, one by one, each with a status (confirmed, with its source; differs, both quoted; not sourced):
1. REQUIREMENTS.md: exactly three lines changed and the same number of lines; each change is, character for character, the sentence filed between backticks under W9 (a), (b), (c) of docs/step-7/questions-for-arnaud.md (compare by script); (a) replaces the old words and nothing else on line 37; (b) and (c) stand where W9 says; the four sentences on the ranges of the KISS manual that he accepted as W10 (a) are still on line 207, unchanged. Read each changed line whole: can a new sentence be misread where it stands; does any OTHER sentence of the file now contradict one (search: "feet", "bar", "pounds", "Imperial", "adds a field to record the value", "These added fields are mandatory", "KISS order", "Protec order", "tick")? Quote each pair and say how a reader tells which applies. NOTHING of the file changed for F2.
2. The record of his words: the second exchange of docs/step-7/chat-2026-12-07-sidewinder.md holds his five lines exactly and what he answered; what is ours is marked as ours and says no more than the reading given above (in particular: F2 decides that there is ONE rule, not which; R13 decides nothing about the general question R12). The "Arnaud:" lines of F2, W9 and R13 in questions-for-arnaud.md hold his words and nothing else; the new question filed after F2 quotes his line, his answer to Q17 and his answer to Q46 exactly as they stand on the Sidewinder sheet (read the sheet), and asks one thing; no other line of the file changed. Does tools/content/sheet.py now read F2 as answered ("python3 -I -B tools/content/sheet.py check" on the three sheets of docs/content: exit codes, and every info line that names F2): does ANY row of any sheet change its meaning because F2 has an answer (a question that "waits for F2" and has no answer of its own, a mark that the checker now treats as decided)? That would be the finding that matters most.
3. The reading: every row whose quote changed or is new: the quote is found character for character in REQUIREMENTS.md at its line; the row says what its quote says and no more; identifiers and milestones kept for changed rows; new rows after the last number of their family; nothing in a milestone of tools/gates-done.txt that was not already there.
4. The Sidewinder sheet ("git diff ${args.main} ${tests.end_commit} -- docs/content/sidewinder.md"): the weight of row R24 follows the setting, with his answer to Q9 and the new sentence as origins; every other changed line is an origin that follows a sentence of REQUIREMENTS.md, and NO text, level, side, edge, number, unit, tick or "required" of any other row changed (generate the checklist file from the sheet at ${args.main} and at ${tests.end_commit} into your scratch folder, with "python3 -I -B tools/content/generate.py" as its help says, and account for every difference of the two Sidewinder files); no "Arnaud:" or "History:" line changed (compare them all by script); the reading copy is the one the tool writes from the sheet (write it to your scratch folder and "cmp").
5. The texts that a diver reads and that changed: the note under the Metric or Imperial setting ("settingsMeasurementNote") in the five files of lib/l10n: the English against line 37 of REQUIREMENTS.md as it now stands, sentence by sentence (depths to feet, weights to pounds, every pressure in bar also in Imperial, PO2 always in bar); the four translations say the same and no more; all still drafts.
6. The tests that name a requirement of line 207 or of line 37: the quote word for word, the identifier that the reading gives it, and that the test proves the part it says on the shipped file.

Report: the items checked, each with its status and its source; then "Must be corrected", "Should be corrected", "Remarks"; "Questions for Arnaud" (a diving question that no file answers, or "none"); one line: your verdict, "merge" or "do not merge yet".

THE THREE REPORTS (trust none of their claims):
DOCUMENTER:
${doc.report}

CONTENT-DRAFTER:
${sheet}

IMPLEMENTER:
${tests.report}`

const REVIEW = (doc, tests) => `You are called as the reviewer of this project.

You read ONE small branch: REQUIREMENTS.md gains three sentences that Arnaud, the domain expert, said yes to in the chat on 2026-12-07 (W9 (a), (b), (c) of docs/step-7/questions-for-arnaud.md), the reading of the requirements and the Sidewinder content sheet follow, and the tests follow. Three agents wrote it one after the other (a documenter, a content-drafter, an implementer). A domain-checker reads, at the same time as you, his words, the sentences, the reading and the sheet value by value: do not repeat that. YOU read the tests and the code-side texts. If both of you say "merge", it goes to main today.

Commit to read: ${tests.end_commit} (branch ${doc.branch}, cut from main at ${args.main}); the change is "GIT_OPTIONAL_LOCKS=0 git diff ${args.main} ${tests.end_commit}". YOUR CHECKOUT: you are given a NEW git worktree of your own; make it a detached checkout of the commit to read: "git checkout --detach ${tests.end_commit}", then check "git rev-parse --show-toplevel" and "git rev-parse HEAD". A new checkout has no packages and no generated files: run tools/check.sh in it once, first; report its last lines, its exit code, and git status --short before and after. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH). You commit nothing.

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}w9/review (create it). Never write or delete anything else under /tmp, nothing in the main checkout ${ROOT} nor in another worktree. At most one copy of the project; delete its build and .dart_tool folders at the end. You start no device.

Rules that your instructions may not hold yet: Arnaud has asked for fewer questions (decision D20 of docs/step-7/decisions.md): a point of engineering or of presentation is a finding with the correction you recommend, never a question for him. Nothing from memory. A thing is right only when a fault made in a copy makes a test of the repository fail.

WHAT TO LOOK AT:
1. tools/check.sh; "python3 -I tools/gate.py M0", M2, M3, M4: the same lines as on main (run them on ${args.main} too if you need the comparison: "git stash" is forbidden; use "git show ${args.main}:<file>" or a second copy in your scratch folder).
2. Every place of lib/, test/ and tools/ that held the old sentence of line 37 of REQUIREMENTS.md ("the Imperial setting only changes depths to feet.") now holds the sentence as it stands, or does not quote it: search the whole checkout; a test that names a requirement quotes its sentence word for word as REQUIREMENTS.md has it NOW (the mechanical check of tools/gate.py and of the test report holds some of it: say which part it holds and which it does not).
3. The tests of test/rules that changed: each expected value is read from the sheet, from the generated file by a reader of its own, or from a quoted sentence, never typed; the weight of row R24 (what the generated file carries for it; what the rules do with a number typed there under each setting: nothing judged; is the number stored as typed, and does anything convert it); the requirements of line 207 that are now named (PRE-40 to PRE-43 or those the reading gives): each test proves the part it names on the shipped file (above 13 mV in air: critical; above 60 mV in oxygen: a warning; exactly on the number: nothing; the two notes show the ranges); the whole runs now assert that every recorded limit warning at a place carries a key that the oracle raises there: plant the fault "the limit of column C1 also applied to column C3" in a copy: a whole run fails.
4. The note under the Metric or Imperial setting (the five texts of "settingsMeasurementNote" and the tests that hold them): the screen of the settings still shows it at 200% in the five languages with nothing cut (test/ui/screens_test.dart ran in the check: say that you saw its cases pass); nothing of lib/ui/settings changed.
5. Eight faults of your own in what the branch changed; for each, which test fails, or none.

Your report: tools/check.sh; the gate lines; point by point, what holds and what does not; the faults; then "Must be corrected before the merge", "Should be corrected, can come later", "Remarks"; "Questions for Arnaud" (or "none"); one line: your verdict, "merge" or "do not merge yet".

THE REPORT OF THE IMPLEMENTER (trust none of its claims):
${tests.report}`

const SCHEMA = {
  type: 'object',
  properties: {
    worktree: { type: 'string' },
    branch: { type: 'string' },
    end_commit: { type: 'string' },
    check_exit_code: { type: 'integer', description: 'the exit code of the last run of tools/check.sh' },
    stopped: { type: 'boolean', description: 'true ONLY if you stopped before the end on a point that needs the main session' },
    stopped_on: { type: 'string' },
    report: { type: 'string', description: 'the whole final answer, in markdown' },
  },
  required: ['worktree', 'branch', 'end_commit', 'stopped', 'report'],
}

phase('Record')
const doc = await agent(DOC, { label: 'documenter: his words, REQUIREMENTS.md after W9, the reading', phase: 'Record', agentType: 'documenter', isolation: 'worktree', schema: SCHEMA })
if (!doc || doc.stopped) return { doc, sheet: null, tests: null, checks: null }

phase('Sheet')
const sheet = await agent(SHEET(doc), { label: 'content-drafter: the Sidewinder sheet follows W9 (a) and line 207', phase: 'Sheet', agentType: 'content-drafter' })
if (!sheet) return { doc, sheet, tests: null, checks: null }

phase('Tests')
const tests = await agent(TESTS(doc, sheet), { label: 'implementer: the tests and the note of the setting follow', phase: 'Tests', agentType: 'implementer', schema: SCHEMA })
if (!tests || tests.stopped || tests.check_exit_code !== 0) return { doc, sheet, tests, checks: null }

phase('Check')
const checks = await parallel([
  () => agent(CHECK(doc, sheet, tests), { label: 'domain-checker: his words, the three sentences, the reading, the sheet', phase: 'Check', agentType: 'domain-checker' }),
  () => agent(REVIEW(doc, tests), { label: 'reviewer: the tests and the texts that follow', phase: 'Check', agentType: 'reviewer', isolation: 'worktree' }),
])
return { doc, sheet, tests, checks }
