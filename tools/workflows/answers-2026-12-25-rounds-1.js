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
  name: 'answers-2026-12-25-rounds-1',
  description: 'Build what Arnaud\'s answers of 2026-12-25 settle (decision D130 (e)): three chains, each in its own worktree. A: 25 sentences into REQUIREMENTS.md (a documenter, a domain-checker). B then E: a past checklist typed by hand (FU8, CHK-47) with FU2 and FU10, then the record of an abort (FU7, FU11): an implementer and a reviewer each. D: the extra decimals of a run field (FU9): an implementer, a reviewer. One correction pass per review that says "do not merge yet". Eight agents, sixteen at most.',
  phases: [
    { title: 'Build', detail: 'a documenter and implementers, each in a worktree' },
    { title: 'Review', detail: 'a reviewer or a domain-checker per round, in a checkout of its own' },
    { title: 'Correct', detail: 'one correction pass where a review says do not merge yet' },
  ],
}

// args: { main }

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const SP = '/home/arnaud/.claude/jobs/1e84495a/tmp/'
const RP = SP + 'r25-reports/'
const QF = 'docs/step-7/questions-for-arnaud.md'
const RD = 'docs/step-7/reviews/answers-2026-12-25/'
const NO_ADVISOR = `DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: Arnaud has asked that sub-agents never use it.`
const LONG = `LONG COMMANDS: "timeout 600 /home/arnaud/Local_Installs/flutter/bin/flutter test <file>" in the foreground; tools/check.sh takes more than the ten minutes one foreground call may last: start it as "TMPDIR=<your scratch>/tmp timeout 3000 tools/check.sh > <your scratch>/check.log 2>&1; echo exit $? >> <your scratch>/check.log" in the background (create that tmp folder first) and wait for it, CHANGING NO FILE WHILE IT RUNS; never two at the same time in one worktree (look with "ps" first). KNOWN: a test of test/ui/run/sub_steps_test.dart hangs once in a while in a whole check ("TimeoutException after 0:10:00") and passes alone: if a check times out there, stop it, run it again, and say so. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH). Other agents run checks in other worktrees at the same time: the machine is busy, a check may take twenty minutes.`
const REPORT = (name) => `YOUR REPORT GOES IN A FILE: write the whole report (plain text or Markdown) to ${RP}${name}.md with the Write tool (the folder exists, it is outside the repository; do NOT delete that file when you clean your scratch folder). Return in the field "summary" AT MOST 200 WORDS: what stands, what does not, the verdict or the exit code, and whether something needs the main session. The field "report_file" is that absolute path.`
const SITUATION = `THE SITUATION. Arnaud, the domain expert and the only user so far, answered on 2026-12-25 the follow-ups FU1 to FU11 of ${QF} (lines 51 to 97: read each question and its "- Arnaud:" line) and said "all yes" to the sentences W13 to W38. READ FIRST, WHOLE: decision D130 of docs/step-7/decisions.md (the last row of its table: what is built now, what waits for him); in ${RD}check-of-the-readings.md the sections of YOUR answers AND its list "Readings that would be wider than his words"; in ${RD}map-of-the-code.md the sections of your answers and its "Risks" (the map says where the code stands, with files and lines: verify each before relying on it). WHERE THE MAP AND THE CHECK DIFFER ON WHAT AN ANSWER SETTLES, THE CHECK WINS. THE RULE OF THE READINGS (decision D117 (a)): an answer covers EXACTLY the question that was asked, with his words as typed, for the case the question named, and nothing wider; what his words do not give is not built: it is listed in your report under "Questions for Arnaud" (seven follow-ups, FU12 to FU18, are already asked in ${QF}, "## Follow-ups to your answers of 2026-12-25": do not ask those again). Nothing about rebreathers, O2 cells, thresholds or procedures comes from your memory: every such claim in a comment, a test name or a text cites its source (REQUIREMENTS.md with the sentence, a content sheet, his answer with file and line). You cannot talk to Arnaud.`
const TEXTS = `THE TEXTS OF THE APPLICATION: docs/content/app-texts.md holds one block per text (docs/content/FORMAT.md; decisions D115 (c), D123, D130 (b)). SINCE TODAY 668 blocks (TX20 to TX687) carry "- Arnaud: ok (chat, 2026-12-25)", and the English description of their key in lib/l10n/app_en.arb no longer begins with "Draft, not validated by Arnaud" (test/l10n/draft_mark_test.dart holds the two together; tools/content/tests/test_app_texts_tie.py ties each text to its block). A TEXT AND ITS BLOCK CHANGE IN THE SAME COMMIT. A NEW text: its key in the five ARB files, each description beginning "Draft, not validated by Arnaud: new wording.", a new block at the end of "## Interface texts" with the next number (the head line "Last numbers" follows) and an EMPTY "- Arnaud:" line. AN EXISTING TEXT WITH HIS OK: do not change its Text nor its Shown line unless the round truly needs it (say why); then, by delegation of the main session for this round only and for the blocks you LIST in your report: his ok moves to a line "- History: 2026-12-25, <what changed, without double quotes>, Arnaud: \\"ok (chat, 2026-12-25)\\"" placed before the "Arnaud:" line, the "Arnaud:" line is emptied, and the draft mark goes back at the start of the English description of its key; a text that no path can show any more is removed as FORMAT.md says a block is removed (the head line "Removed"), its key out of the five ARB files. The reading copy is written again in the same commit ("python3 -I -B tools/content/sheet.py view docs/content/app-texts.md docs/step-7/views/app-texts.view.md"), and "python3 -I -B tools/content/sheet.py check docs/content/app-texts.md" passes. No other "Arnaud:" or "History:" line of any sheet is touched; you edit no other content sheet.`
const RULES = `RULES THAT HOLD: those of the rounds before: read tools/workflows/trip-round-k5-part-2.js, the paragraph "RULES THAT HOLD" of its constant FIX (new commits only, never amend, never a merge, never a push, no git command that rewrites a file; COMMIT AS SOON AS A LETTER STANDS; the wall tests never loosened; an existing test corrected in its wrong lines only, never an assertion weakened, each listed with its reason; tools/check.sh at exit 0 on your last commit with a clean tree before you report). A new file of a covered kind needs its Apache header ("python3 -I -B tools/license_headers.py write", then "check"). Add files to git by name. The database schema (lib/data/db/schema.drift) does NOT change and the checklist file format does not change: if your task seems to need one, STOP and report. The kept files under test/data/db/kept/ are never written. You do not edit REQUIREMENTS.md, ${QF}, docs/HANDOFF.md, docs/step-7/decisions.md, docs/content/FORMAT.md, input_data/, CLAUDE.md. A point of engineering or of presentation is a decision you take and list (decision D20), never a question for Arnaud. A fault tried against each new test: say which change of the code makes it fail (try the main ones, restore from HEAD).`

const SPEC_B = `WHAT IS BUILT, ROUND B (the sections FU8, FU2 and FU10 of the check and of the map):
(a) FU8, the requirement CHK-47. The question (${QF}, line 83) ends: "When is a checklist \\"a past checklist typed by hand\\": a) as soon as you change its date to an earlier day; b) something else, in your words." His words (line 85): "a". REQUIREMENTS.md, line 172, on the two closing lines: "They are not shown when a scanned sheet or a past checklist typed by hand is validated: it is a past sheet." (verify the line and quote it exactly). BUILD: a checklist in progress whose date is changed to an EARLIER CALENDAR DAY than the day it had before that change (the day as the diver reads it on the phone; an earlier time of the same day is NOT one; a later day is NOT one) becomes "a past checklist typed by hand": the origin of the run becomes the word "typed" that the schema already holds, written in the SAME transaction as the date (no change of the schema: if the layer, a trigger or a test of the kept files refuses that write, STOP and report); the head of the run carries it; the two closing lines ("Always perform a bubble check." and "Always know your PO2!": find their keys) are NOT shown for such a run on the final confirmation and on the completed screen. NOT SETTLED BY HIS WORDS, SO NOT BUILT: (1) a date changed back afterwards, or changed to a later day: the run STAYS a past checklist typed by hand (his "as soon as"; the follow-up FU18 (a) asks him): ONE function decides it, with a comment that names FU18 (a); (2) the reminder lists that follow a checklist STAY SHOWN for such a run, even where they sit in the same widget as the two lines (FU18 (b) asks him): a test holds that they stay; (3) nothing about scanned sheets (the import is not built); (4) FU8 is NOT the trigger of anything about cells or ages (REQUIREMENTS.md line 170, FU1, FU2). A run whose date was never moved to an earlier day stays as today and shows the two lines, also when it is started one evening and completed the next morning (a test). The hash of a closed run holds the origin (docs/step-7/database.md): closed runs are untouched and the kept files still verify. THE GATE: docs/step-7/gates.md says what proves CHK-47; a test names CHK-47 with the sentence of REQUIREMENTS.md so that "python3 -I tools/gate.py M7" prints 0 not proven: give its output.
(b) FU2. His words (line 61): "a": for a paper checklist typed today and dated in the past, the age of a cell is judged on the date written on the checklist. The code already does so (the map): NO change of lib/. The tests that call it "present behaviour, not decided (R4)" (test/cells/warning_dates_test.dart) say what is now decided, with his words and the line of FU2; ONE new test: an abort judges the age at the date of the run (kept by decision D118 (c)); docs/step-7/rules.md, R7: the note that it is decided.
(c) FU10. His words (line 93): "b": when the application cannot judge or cannot read a checklist, abort or cancel is the only way out, as today. NOTHING of lib/ changes in behaviour. Comments and test names that call it "the main session's choice" or open cite his answer. No sentence for REQUIREMENTS.md (another agent proposes it).
No new text is expected. YOUR FILES: lib/data/db/ (not schema.drift), lib/data/repositories/, lib/ui/run_closing/, lib/ui/run/ where the date is changed, test/ for them, test/support/fake_runs_repository.dart, docs/step-7/rules.md, docs/step-7/database.md if a sentence became false.`

const SPEC_E = `WHAT IS BUILT, ROUND E, ON TOP OF ROUND B IN THE SAME WORKTREE (the sections FU7 and FU11 of the check and of the map):
(a) FU7. The question (${QF}, line 79): "For a checklist aborted after some readings are typed: does its record also carry the age warning of the cells that have no reading yet? Yes or no." His words (line 81): "yes". BUILD: the record of a checklist aborted AFTER some readings also carries the age warning of the cells that have NO reading yet, the way the record of an abort before any reading carries it since the round of R16 (decision D118 (c); test/data/repositories/r16_abort_age_test.dart; lib/data/repositories/run_closer.dart): AGE CAUSES ONLY, with the same treatment of the info of the month before a limit that the R16 round chose (the main session's choice, D118 (c)); ONLY the cells with no value of the run (a cell with a reading is judged as before, once, never twice); NOT the infos of a missing installation date or manufacture date (FU17 asks him): a test holds that they are not added; a position with two cells at the date: as the R16 round does. The stored record verifies its hash after the database is opened again (a test).
(b) FU11. The question (line 95) ends: "Is that what the record of an aborted checklist should say: a) yes, as today; b) the time held is recorded, with no warning for a timer that the abort stopped." His words (line 97): "b (the checklist was aborted, so we don't know if the timed check would have completed. The fact that the diver abort the checklist is a strong indication that he knows that his CCR is not safe to dive)." BUILD: in the record of an ABORTED checklist, a timer that THE ABORT stopped (it was running when the abort was confirmed and the closing stopped it: lib/ui/run/run_join.dart, beforeClosing) has its time held recorded and NO warning "stopped before its duration", neither the warning nor the critical one, for every kind of timed row (the negative check, the positive check, the pre-breathe, a timed sub-step). UNCHANGED, each held by a test: a timer that the diver stopped himself BEFORE aborting keeps its warning (REQUIREMENTS.md, line 92: quote it); a COMPLETION (the big button, its dialog "A timer is running") keeps its warnings exactly as today; a run in progress shows what it shows today; THE ALERTS OF THE TIMERS AT A CLOSING (the rounds K20, K21, K21b; decisions D126 to D128): not one line of their behaviour changes and their tests pass UNTOUCHED. THE LIMIT, documented and tested as it is: nothing stores "stopped by an abort"; when an abort FAILS after the timers were stopped (decision D124 (d)) and the diver aborts again later, the dialog can remember the stopped steps across its own touches only: say exactly what the record carries in each case. A new aborted run simply stores one warning fewer: no change of the schema nor of the form of the hash. docs/step-7/rules.md (R11, 2.8) follows.
No new text is expected; a "Shown" line of the sheet that became false is a point for your report unless THE TEXTS lets you correct it. YOUR FILES: lib/data/repositories/, lib/rules/ if the rule itself must know, lib/ui/run/run_join.dart, lib/ui/run_closing/, test/ for them, test/support/fake_runs_repository.dart, docs/step-7/rules.md.`

const SPEC_D = `WHAT IS BUILT, ROUND D (the section FU9 of the check and of the map):
FU9. The question (${QF}, line 87): "You added: \\"The exception is the correclty formatted number with 2 decimal, we should just silently drop the extra decimal and accept the value.\\" Example: the field takes 2 decimals and you type 10.2399. The application keeps 10.23 (cut, not rounded) and shows no message. Is that right? Yes or no." His words (line 89): "yes". His answer U3 (find the line that starts with "**U3." in ${QF} and its "- Arnaud:" line): "Refuse and show a message. The exception is the correclty formatted number with 2 decimal, we should just silently drop the extra decimal and accept the value." BUILD: in a field of a run that takes 2 decimals, a correctly formatted number with MORE decimals is accepted: the number kept, stored and judged is the number CUT to 2 decimals (10.2399 gives 10.23; never rounded: 9.999 gives 9.99), with no message; the field then shows the number that is kept (when it does so is your choice of engineering, said in the report; the diver must never see one number while another is stored). UNCHANGED, each held by a test: a number with a space, a unit, a sign or anything around it is still refused with its message (U3; the sentence W27); the editor of the levels (lib/ui/levels/level_dialog.dart) and every field that is not a field of a run; a field of a run that takes ANOTHER number of decimals than 2, if the code has one (say which fields exist, with file and line): his words name "2 decimal" only, so such a field refuses as today, with its message. The text runTooManyDecimals: if a path can still show it, it stays as it is; if none can, it leaves the five ARB files and the sheet as THE TEXTS says. The texts TX195 and TX505, which decision D123 (c) kept deferred for FU9: read them and say whether a sentence of theirs is now false. "python3 -I tools/gate.py M0" stays green (test/core/numbers/research_cases_test.dart): give its output. A note for the report, not a question: the kept value is the one judged (13.004 mV kept as 13.00 raises nothing on a limit "above 13"): one test states it.
YOUR FILES: lib/core/numbers/, lib/ui/run/ (the fields), lib/l10n/*.arb and docs/content/app-texts.md with its reading copy ONLY as THE TEXTS says, test/ for them.`

const SPEC_A = `WHAT IS DONE, ROUND A:
(a) REQUIREMENTS.md, the source of truth of the project: the sentences W13 to W38 of docs/step-7/reviews/answers-2026-12-23/proposed-sentences.md, to which he answered "all yes" (${QF}, the "- Arnaud:" line under "## Sentences for REQUIREMENTS.md from your answers of 2026-12-23"), the eleven optional ones included, EXCEPT W30, WHICH IS HELD (decision D130 (d)): 25 sentences, in ONE COMMIT that passes the whole check. THE PATTERN is the round T4 of 2026-12-23: read the constant T4_SPEC of tools/workflows/answers-2026-12-23-rounds-1.js and its report docs/step-7/reviews/answers-2026-12-23/round-1-requirements-report.md (how the files that follow REQUIREMENTS.md are regenerated; what quotes a sentence character for character). RULES: each sentence is COPIED BY SCRIPT from between the backticks of its entry, never retyped; it goes where its entry says (it replaces, or it is added after which words); WHERE THE ENTRY NAMES NO PLACE: at the END of the existing line of REQUIREMENTS.md that the entry gives as the line concerned; if the entry gives no line either, at the end of the line that treats its subject (say which and why; of two candidates, the one whose sentence it completes); NO LINE IS ADDED OR REMOVED ("wc -l REQUIREMENTS.md" equal before and after): more than two hundred tests quote sentences by their line number. A sentence that an answer of 2026-12-25 completes (W27, W31, W33, W36: the check of the readings says how) is written AS WORDED: it is right for its case. THEN EVERYTHING THAT QUOTES A CHANGED SENTENCE CHARACTER FOR CHARACTER follows in the same commit: the "Origin: REQ" and "Quote: REQ" lines of docs/content/*.md (ONLY the quoted sentence: W22 replaces a sentence that thirteen Origin lines of docs/content/app-texts.md quote; the "- Arnaud: ok (chat, 2026-12-25)" lines of those blocks are NOT touched and stay: decision D130 (b); a quote of an ANSWERED question that no longer matches is kept as the record of what he was asked: check 17), docs/step-7/requirements-reading.json and what is generated from it, the tests and the comments of lib/ and test/ that quote an old sentence (the quote only; lib/startup/timer_alerts_wiring.dart, around line 118, for W22), the ARB "description" lines that quote one (the five files; descriptions only, NEVER a text; a description keeps its beginning as it is, with or without the draft mark), the reading copies ("python3 -I -B tools/content/sheet.py view <sheet> <view>" for each sheet you touched). A NEW ROW of requirements-reading.json that falls under a milestone whose gate is done (tools/gates-done.txt) needs a test that names it: if an existing test already proves the sentence, name the requirement there (the comment or the name of the test only, no logic); if none does, DO NOT WRITE THAT SENTENCE in this round: list it under "Held: needs a test" with the reason. Partial is fine: say exactly which of the 25 are in.
(b) THE SENTENCES THAT HIS ANSWERS OF 2026-12-25 GIVE, PROPOSED IN A FILE, NOT IN REQUIREMENTS.md: write ${RD}proposed-sentences.md in the form of the file of 2026-12-23: labels W39, W40, and so on, in the order of the lines of REQUIREMENTS.md; for each: the line concerned, quoted; where the sentence would go (an existing line: no line may be added); the sentence between backticks; his words exactly, with the label of the question; "Yes, or your words?". One entry per point that the check of the readings lists under "Also to propose", with the companions of W27 (FU9), W31 (FU4 (3)), W33 (FU3) and W36 (FU7), FU10 (the exception to "never blocks", line 174) and FU11 (the exception to line 92), EACH IN THE NARROW WORDING OF THE CHECK (FU3: two of three cells entered only; FU4: 0 as his words give it, and a critical level below the warning level for levels judged below a bound; FU8: the term of line 172 only; FU9: a field that takes 2 decimals; FU11: a timer that the abort stopped, in the record of an aborted checklist). What waits for FU12 to FU18 (${QF}, "## Follow-ups to your answers of 2026-12-25") is NOT proposed: list it at the end under "Wait for a follow-up" with its label; W30 is listed there with FU12. No sentence states a number, a level, a unit or a case that his words and the question do not give.
(c) THE DOCUMENTS THAT STILL CALL AN ANSWERED POINT OPEN, each in a small commit after (a): docs/step-7/requirements-findings.md and the like (a note with the date and "answered: see ${QF}", never his words reworded); the list "Wait for a follow-up" of the file of 2026-12-23 gets one note per item answered.
YOU DO NOT WRITE: docs/step-7/rules.md, docs/step-7/gates.md, a TEXT of an ARB file, any "Arnaud:" or "History:" line, ${QF}, docs/HANDOFF.md, docs/step-7/decisions.md, docs/content/FORMAT.md, a row or a text of a content sheet, code of lib/ beyond a quoted sentence in a comment (other agents write code in other worktrees at the same time). tools/check.sh exits 0 on your last commit with a clean tree.`

const IMPL_SCHEMA = { type: 'object', properties: {
  end_commit: { type: 'string', description: 'the SHORT hash (7 characters) of the last commit' },
  branch: { type: 'string' }, worktree: { type: 'string', description: 'absolute path' },
  final_check_exit: { type: 'integer', description: 'the exit code of tools/check.sh on the last commit; -1 if it was not run' },
  stopped: { type: 'boolean', description: 'true ONLY if you stopped before the end on a point that needs the main session' },
  report_file: { type: 'string' }, summary: { type: 'string' },
}, required: ['end_commit', 'branch', 'worktree', 'final_check_exit', 'stopped', 'report_file', 'summary'] }
const REVIEW_SCHEMA = { type: 'object', properties: {
  verdict: { type: 'string', enum: ['merge', 'do not merge yet'] },
  report_file: { type: 'string' }, summary: { type: 'string' },
}, required: ['verdict', 'report_file', 'summary'] }

const NEW_WT = (branch, scratch) => `WHERE YOU WORK: in your own new git worktree, cut from main at ${args.main}. Check first "git rev-parse --show-toplevel" (your worktree, NOT ${ROOT}), "git rev-parse --short HEAD" (${args.main}) and "git status --short" (empty): if one differs, STOP and report what was printed. Create the branch ${branch} ("git checkout -b ${branch}") and commit on it only. A new worktree has no packages and no generated files: run tools/check.sh once, FIRST, before any edit (it must exit 0), and change no file while it runs. YOUR SCRATCH FOLDER, yours alone: ${SP}${scratch} (create it; at most ONE copy of the project in it; delete it at the end). Write nothing under /tmp, nothing in the main checkout ${ROOT}, nothing in another worktree.`
const OLD_WT = (wt, branch, tip, scratch) => `WHERE YOU WORK: in an EXISTING git worktree, not a new one and not the folder you are started in: ${wt}, on its branch ${branch}, whose tip is ${tip} (its last author has finished). START EVERY Bash CALL WITH "cd ${wt} &&" and give every file tool an absolute path under that folder. Check first "git rev-parse --show-toplevel" (that path), "git branch --show-current" (${branch}), "git rev-parse --short HEAD" (${tip}), "git status --short" (empty) and that no tools/check.sh runs there ("ps"): if one differs, or a command is refused because of the folder, STOP and report exactly what was printed. New commits on that branch only. main has moved on or will: do NOT merge it. YOUR SCRATCH FOLDER, yours alone: ${SP}${scratch} (create it; at most ONE copy of the project in it; delete it at the end). Write nothing under /tmp, nothing in the main checkout ${ROOT}, nothing in another worktree.`
const FINAL_IMPL = (base) => `Final report (in the file): a sentence of this brief, of the check or of the map that the code proved FALSE, first; the first tools/check.sh and the one on your last commit (last lines, the count of tests, exit codes; a rerun if any); the worktree path, the branch, your commits; "git status --short"; "GIT_OPTIONAL_LOCKS=0 git diff --stat ${base} HEAD" whole; each letter: done (commit, tests, the faults tried and what failed) or not done and why; every text or block of the sheet touched, with the reason; what a diver sees before and after; "FOR THE DEVICE TESTER"; "Decisions taken"; "What I did not do"; "Questions for Arnaud" (diving content only, beyond FU12 to FU18; none is expected).`

const BUILD = (letter, spec, where, base, name) => `You are called as the implementer of this project (Universal CCR Checklist), for ONE ROUND, round ${letter} of Arnaud's answers of 2026-12-25.

${where}

${LONG}

${NO_ADVISOR}

${SITUATION}

${RULES}

${TEXTS}

${spec}

${FINAL_IMPL(base)}

${REPORT(name)}`

const DOC_A = `You are called as the documenter of this project (Universal CCR Checklist), for ONE TASK, round A of Arnaud's answers of 2026-12-25, which changes REQUIREMENTS.md, the source of truth of the project, and the files that quote it.

${NEW_WT('answers25-a-requirements', 'r25-a')}

${LONG}

${NO_ADVISOR}

${SITUATION}

New commits only (never amend, merge or push); add files to git by name; a new file of a covered kind needs its Apache header ("python3 -I -B tools/license_headers.py write", then "check").

${SPEC_A}

Final report (in the file): the first tools/check.sh and the one on your last commit (last lines, the count of tests, exit codes); FOR EACH OF W13 TO W38: in or held, the line of REQUIREMENTS.md, the place chosen and why, the sentence as it now stands in the file; "wc -l REQUIREMENTS.md" before and after; every file that followed a changed sentence, with the count of lines changed; the rows added to requirements-reading.json and the test that names each; "Held: needs a test"; the entries of the new proposed-sentences.md (labels and one line each) and its "Wait for a follow-up"; the documents of (c); the worktree path, the branch, your commits; "git status --short"; "GIT_OPTIONAL_LOCKS=0 git diff --stat ${args.main} HEAD" whole; "What I did not do"; "Questions for Arnaud" (none is expected).

${REPORT('a-documenter')}`

const CHECK_A = (fix, n, prev) => `You are called as the domain-checker of this project (Universal CCR Checklist). You report only: you change no file and commit nothing.

YOUR CHECKOUT: you are given a NEW git worktree of your own; make it a detached checkout of the commit to read: "git checkout --detach ${fix.end_commit}", then check "git rev-parse --show-toplevel" (your worktree, not ${ROOT} and not ${fix.worktree}) and "git rev-parse --short HEAD" (${fix.end_commit}). You run NO tools/check.sh and no flutter command (the documenter ran the whole check; the main session runs it again on the merged tree); you may run "python3 -I -B tools/content/sheet.py check <sheet>" for the three sheets, "python3 -I tools/gate.py <milestone>" and git commands. Scratch folder if needed: ${SP}r25-a-check-${n} (delete it at the end); nothing under /tmp.

${NO_ADVISOR}

${SITUATION}

A documenter has changed REQUIREMENTS.md and the files that quote it (the commits ${args.main}..${fix.end_commit} of the branch ${fix.branch}: "GIT_OPTIONAL_LOCKS=0 git diff ${args.main} ${fix.end_commit}"), and has written ${RD}proposed-sentences.md. Its report: ${fix.report_file} (read it whole).${prev ? ` THIS IS THE SECOND CHECK: the first one said "do not merge yet"; its report is ${prev.report_file}: verify each point it asked for, then check the rest again.` : ''} WHAT IT WAS ASKED:
${SPEC_A}

CHECK, ONE BY ONE, each with a status and its source: (1) each of the 25 sentences in REQUIREMENTS.md is CHARACTER FOR CHARACTER the sentence between the backticks of its entry (compare by script), stands where the entry says or where the rule of the brief puts it, and its place does not change the meaning of the line it joins nor of a sentence a test quotes; W30 is NOT written; nothing else of REQUIREMENTS.md changed (the diff, line by line); "wc -l" is equal; (2) each sentence against HIS WORDS (the question and the "- Arnaud:" line it comes from): nothing wider; (3) everything that quoted an old sentence follows: grep each REPLACED sentence in the whole repository (docs/content, docs/step-7, lib, test, the five ARB files): what is left, and is it right that it is left (a quote of an answered question; a history); (4) no "Arnaud:" or "History:" line changed anywhere (the diff of docs/content); no TEXT of an ARB file changed (compare the values of the keys, by script, before and after); the three sheets pass the checker and the reading copies are those the script writes; (5) the rows of requirements-reading.json: each new row quotes its sentence exactly, and each row under a done gate is named by a test that really proves it (open the test); (6) the new proposed-sentences.md: each entry against the check of the readings: narrow, no number or case that his words do not give, nothing that waits for FU12 to FU18 proposed, W30 listed with FU12; (7) the gates: "python3 -I tools/gate.py" for each milestone of tools/gates-done.txt prints 0 not proven.
Say "do not merge yet" for: a sentence that differs from its entry or from his words; W30 written; a line added or removed; a place that changes a meaning; an old quote left where it must follow; an "Arnaud:" or "History:" line or an ARB text changed; a proposed sentence wider than his words. Everything else goes under "Should be corrected (later)".

Final report (in the file): your verdict; "Must be corrected before the merge" (each with file, line and the exact correction); "Should be corrected (later)"; the list of what you checked with status and source; "Questions for Arnaud" (diving content only; or "none").

${REPORT('a-domain-check-' + n)}`

const NO_MERGE = {
  B: `any path where the two closing lines are hidden for a run whose date was never moved to an earlier day, or shown for one whose date was; the reminder lists hidden; the origin written outside the transaction of the date; "an earlier day" judged wrongly around midnight or a change of time zone (probe it); a closed run, its hash or a kept file touched; the schema or the format changed; FU8 used for anything about cells or ages; a behaviour of lib/ changed for FU2 or FU10; the gate of M7 not at 0 not proven, or CHK-47 named by a test that does not prove it`,
  E: `the infos of a missing date added to the record; a cell with a reading judged twice or differently than before; the age warnings wrong for a cell with no reading (probe: one reading of three; all but one; a cell past each limit); a record whose hash does not verify after reopening; a timer that the diver stopped himself losing its warning; a completion whose warnings changed; a warning lost for a timer the abort did not stop; ANY change of the behaviour of the alerts of the timers at a closing, or one of their tests edited; the limit of a failed abort described falsely`,
  D: `a number rounded where it must be cut (probe: 9.999, 10.2399, 0.005, a negative number if a field takes one, very long tails); the field showing one number while another is stored or judged; a space, a unit or a sign accepted; the editor of the levels or a field outside a run changed; a field of another number of decimals changed; a text removed that a path can still show, or left though none can; the gate of M0 not green`,
}
const REVIEW = (letter, spec, base, fix, n, prev) => `You are called as the reviewer of this project (Universal CCR Checklist). You read ONE ROUND that another agent wrote and has finished: round ${letter} of Arnaud's answers of 2026-12-25, the commits ${base}..${fix.end_commit} of the branch ${fix.branch}. You fix nothing and commit nothing.

YOUR CHECKOUT: you are given a NEW git worktree of your own; make it a detached checkout of the commit to read: "git checkout --detach ${fix.end_commit}", then check "git rev-parse --show-toplevel" (your worktree, not ${ROOT} and not ${fix.worktree}) and "git rev-parse --short HEAD" (${fix.end_commit}). A new checkout has no packages and no generated files: run tools/check.sh in it ONCE, first; report its last lines, its exit code, and "git status --short" before and after. YOUR SCRATCH FOLDER, yours alone: ${SP}r25-${letter.toLowerCase()}-review-${n} (create it; at most one copy of the project in it; delete it at the end). Your probe tests are written in your worktree or in that copy, never committed, and deleted at the end; a fault you plant is reverted ("git status --short" empty at the end, generated files apart). Write nothing under /tmp, nothing in the main checkout nor in another worktree.

${LONG}

${NO_ADVISOR}

${SITUATION}

A point of engineering is a finding with the correction you recommend, never a question for Arnaud (decision D20).

THE IMPLEMENTER'S REPORT: ${fix.report_file} (read it whole).${prev ? ` THIS IS THE SECOND REVIEW: the first one said "do not merge yet"; its report is ${prev.report_file}: verify each point of its "Must be corrected before the merge" against the code, then look at what the correction changed.` : ''} WHAT THE IMPLEMENTER WAS ASKED TO BUILD:
${spec}

${TEXTS}

SINCE ROUND K14 EVERY REVIEWER OF THIS PROJECT FOUND BY ITS OWN PROBES A CASE THAT THE IMPLEMENTER'S TESTS DID NOT HAVE: write and run probes of your own, on the real database where the round touches it, and plant at least four faults of your own to see which test catches each. If you say "merge", this goes to main and into the next package that Arnaud dives with. Say "do not merge yet" for: ${NO_MERGE[letter]}; a reading WIDER than his words (the list of the check of the readings); a text of the application or a block of the sheet changed beyond what THE TEXTS allows, or an "Arnaud:" or "History:" line touched outside it; the tie test or the draft-mark test weakened; a test of an earlier round weakened. Everything else goes under "Should be corrected (later)".

Final report (in the file): a sentence of the brief or of the implementer's report that the code proved false, FIRST; your verdict; tools/check.sh (last lines, the count of tests, exit code, git status before and after); "Must be corrected before the merge" (each with file, line and what to do); "Should be corrected (later)"; your probes, case by case; your faults and what caught each; "FOR THE DEVICE TESTER"; "Questions for Arnaud" (diving content only; none is expected).

${REPORT(letter.toLowerCase() + '-review-' + n)}`

const CORRECT = (letter, role, spec, fix, review, scratch, name) => `You are called as the ${role} of this project (Universal CCR Checklist), to CORRECT round ${letter} of Arnaud's answers of 2026-12-25 after its review said "do not merge yet".

${OLD_WT(fix.worktree, fix.branch, fix.end_commit, scratch)}

${LONG}

${NO_ADVISOR}

${SITUATION}

${role === 'implementer' ? RULES + '\n\n' + TEXTS : 'New commits only (never amend, merge or push); add files to git by name.'}

THE REVIEW: ${review.report_file} (read it whole). Correct EVERY point of its "Must be corrected before the merge", each verified first in the code (a point that the code proves false is not corrected: say why, with file and line); of its "Should be corrected (later)" take only what is one line; nothing else. The report of the round as it stood: ${fix.report_file}. WHAT THE ROUND WAS ASKED:
${spec}

tools/check.sh exits 0 on your last commit with a clean tree.

Final report (in the file): each point of the review: corrected (commit, the test, the fault that makes it fail) or not and why; tools/check.sh on your last commit (last lines, the count of tests, exit code); your commits; "git status --short"; "GIT_OPTIONAL_LOCKS=0 git diff --stat ${fix.end_commit} HEAD" whole; "What I did not do"; "Questions for Arnaud" (none is expected).

${REPORT(name)}`

const ok = (f) => f && !f.stopped && f.final_check_exit === 0

const runRound = async (letter, o) => {
  const out = { letter, base: o.base, fix: null, review: null, fix2: null, review2: null, merge: false }
  out.fix = await agent(o.build, { label: `${letter}:build`, phase: 'Build', agentType: o.builder, schema: IMPL_SCHEMA, ...(o.newWorktree ? { isolation: 'worktree' } : {}) })
  if (!out.fix) { log(`${letter}: the builder returned nothing`); return out }
  log(`${letter}: built to ${out.fix.end_commit} (check exit ${out.fix.final_check_exit}, stopped ${out.fix.stopped})`)
  if (!ok(out.fix)) return out
  out.review = await agent(o.review(out.fix, 1, null), { label: `${letter}:review`, phase: 'Review', agentType: o.reviewer, isolation: 'worktree', schema: REVIEW_SCHEMA })
  if (!out.review) { log(`${letter}: the reviewer returned nothing`); return out }
  log(`${letter}: review 1: ${out.review.verdict}`)
  if (out.review.verdict === 'merge') { out.merge = true; return out }
  out.fix2 = await agent(o.correct(out.fix, out.review), { label: `${letter}:correct`, phase: 'Correct', agentType: o.builder, schema: IMPL_SCHEMA })
  if (!out.fix2) { log(`${letter}: the correction returned nothing`); return out }
  log(`${letter}: corrected to ${out.fix2.end_commit} (check exit ${out.fix2.final_check_exit}, stopped ${out.fix2.stopped})`)
  if (!ok(out.fix2)) return out
  out.review2 = await agent(o.review(out.fix2, 2, out.review), { label: `${letter}:review-2`, phase: 'Review', agentType: o.reviewer, isolation: 'worktree', schema: REVIEW_SCHEMA })
  if (out.review2) log(`${letter}: review 2: ${out.review2.verdict}`)
  out.merge = !!out.review2 && out.review2.verdict === 'merge'
  return out
}

const chainA = () => runRound('A', {
  base: args.main, builder: 'documenter', reviewer: 'domain-checker', newWorktree: true,
  build: DOC_A,
  review: (fix, n, prev) => CHECK_A(fix, n, prev),
  correct: (fix, review) => CORRECT('A', 'documenter', SPEC_A, fix, review, 'r25-a-correct', 'a-documenter-correction'),
})
const chainD = () => runRound('D', {
  base: args.main, builder: 'implementer', reviewer: 'reviewer', newWorktree: true,
  build: BUILD('D', SPEC_D, NEW_WT('answers25-d-decimals', 'r25-d'), args.main, 'd-implementer'),
  review: (fix, n, prev) => REVIEW('D', SPEC_D, args.main, fix, n, prev),
  correct: (fix, review) => CORRECT('D', 'implementer', SPEC_D, fix, review, 'r25-d-correct', 'd-implementer-correction'),
})
const chainBE = async () => {
  const b = await runRound('B', {
    base: args.main, builder: 'implementer', reviewer: 'reviewer', newWorktree: true,
    build: BUILD('B', SPEC_B, NEW_WT('answers25-b-past-checklist', 'r25-b'), args.main, 'b-implementer'),
    review: (fix, n, prev) => REVIEW('B', SPEC_B, args.main, fix, n, prev),
    correct: (fix, review) => CORRECT('B', 'implementer', SPEC_B, fix, review, 'r25-b-correct', 'b-implementer-correction'),
  })
  if (!b.merge) { log('E is not started: round B is not at "merge"'); return [b] }
  const tip = b.fix2 || b.fix
  const e = await runRound('E', {
    base: tip.end_commit, builder: 'implementer', reviewer: 'reviewer', newWorktree: false,
    build: BUILD('E', SPEC_E, OLD_WT(tip.worktree, tip.branch, tip.end_commit, 'r25-e') + ' Round B, on which you build, is reviewed ("merge"): its report is ' + tip.report_file + '; do not change what it built beyond what round E needs, and say each such change.', tip.end_commit, 'e-implementer'),
    review: (fix, n, prev) => REVIEW('E', SPEC_E, tip.end_commit, fix, n, prev),
    correct: (fix, review) => CORRECT('E', 'implementer', SPEC_E, fix, review, 'r25-e-correct', 'e-implementer-correction'),
  })
  return [b, e]
}

phase('Build')
const all = (await parallel([chainA, chainBE, chainD])).flat().filter(Boolean)
const brief = (x) => x && { end_commit: x.end_commit, branch: x.branch, worktree: x.worktree, final_check_exit: x.final_check_exit, stopped: x.stopped, verdict: x.verdict, report_file: x.report_file, summary: x.summary }
return { main: args.main, rounds: all.map(r => ({ letter: r.letter, base: r.base, merge: r.merge, build: brief(r.fix), review: brief(r.review), correction: brief(r.fix2), review2: brief(r.review2) })) }
