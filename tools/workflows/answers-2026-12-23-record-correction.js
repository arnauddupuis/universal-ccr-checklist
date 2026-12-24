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
  name: 'answers-2026-12-23-record-correction',
  description: 'The record track of Arnaud\'s answers (R16) continued in its worktree after "do not merge yet": one implementer in the existing worktree, then one reviewer in a checkout of its own. Two agents.',
  phases: [
    { title: 'Correct', detail: 'the anchor only for a cell whose age warning the screen showed' },
    { title: 'Review', detail: 'one reviewer on the branch' },
  ],
}

// args: { worktree, branch, tip, base }

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const SP = '/home/arnaud/.claude/jobs/1e84495a/tmp/'
const RV = 'docs/step-7/reviews/answers-2026-12-23/'
const NO_ADVISOR = `DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: Arnaud has asked that sub-agents never use it.`

const SITUATION = `THE SITUATION. The round builds what Arnaud's answers R16, R15 and R6 of 2026-12-23 settle (decision D117 (b), T3, of docs/step-7/decisions.md: read it with "git show main:docs/step-7/decisions.md | grep '^| D117'"). R16, the question: "A checklist aborted before any reading is typed records no warning for the age of a cell, though the screen showed that warning at the first row of the readings. Should the record of such an abort carry it?" His words: "Yes it should carry it". THE RULE: his answer covers exactly that question and nothing wider. The report of the first implementer and its review are on main: "git show main:${RV}round-1-record-report.md" and "git show main:${RV}round-1-record-review.md". The review's verdict was "do not merge yet" for ONE point, and it lists five points to correct later: this continuation does the "must" and those five.`

const SPEC = `WHAT IS CORRECTED:
(a) THE "MUST" OF THE REVIEW: in the abort before any reading of a cell, an anchor value (the stored value with no number at the age row) is given ONLY to a cell whose age, judged at the date of the run exactly as the run screen judges it for that row, gives a warning that the screen showed about its age: the causes cellAge and cellAgeNearing (DECISION OF THE MAIN SESSION: the information of the month before a limit, cellAgeNearing, IS part of "the age warning the screen showed": REQUIREMENTS.md, the sentence on cells nearing their end of life, describes it as one warning with an info during that month, then a warning at the limit: find and quote the line as it stands on main, "git show main:REQUIREMENTS.md"; it is recorded at the level the screen showed it; rules.md says so as a decision of the main session that Arnaud can overrule, not as his words). A cell with NO age warning, and a cell with ONLY an information about a missing installation or manufacture date, gets NO stored row and NO warning from this round: for such a unit the abort stores exactly what it stored before the round. Follow the correction the review gives (judgeCellAge with the cell of the run, its type, the frozen cell types, the date of the run, the hardware options of the unit), after verifying it in the code. TESTS: a clean unit (all cells young, dates entered): after an abort before any reading, no value row at the age row, no warning, and its cells can still be deleted and have their type and position corrected (the two behaviours the review's probes 5 and 7 found broken); a unit with only missing-date infos: the same, and what was recorded for it before the round is still recorded, no more; a unit with one old cell and two young: one row and one warning, for the old cell only, and the two young cells can still be deleted and corrected.
(b) THE REVIEW'S "SHOULD" 2: a test for each untested guard (a list where the age row does not apply to the unit's hardware; a position holding two cells at the date of the run).
(c) "SHOULD" 3: a test that pins what "before any reading" means in the code (a reading typed then cleared leaves a row about that cell: state what the abort then records, as it does today, and name the follow-up FU7 of docs/step-7/questions-for-arnaud.md in the test: an abort after some readings is asked of him), and the sentence in rules.md that says it.
(d) "SHOULD" 4 and the false doc comment: docs/step-7/database.md, "Closing a run with its warnings", says the step that stores the anchor values at an abort and its side effect: A CELL THAT CARRIES A RECORDED AGE WARNING FROM SUCH AN ABORT CAN NO LONGER BE DELETED NOR HAVE ITS TYPE OR POSITION CORRECTED, as any cell that a closed run points to (name the decisions the review cites); the doc comment of RunEntryCellAge is made true.
(e) "SHOULD" 5: the comment of test/data/repositories/r6_millivolts_in_air_later_test.dart cites R6 by its LABEL and its words, not by line numbers (the file changes when he answers).`

const FIX = `You are called as the implementer of this project (Universal CCR Checklist), to CONTINUE ONE ROUND in the worktree where it was built, after its review said "do not merge yet".

YOU WORK IN AN EXISTING GIT WORKTREE, not in a new one and not in the folder you are started in: ${args.worktree}, on its branch ${args.branch}, whose tip is ${args.tip} (by another implementer, which has finished: tools/check.sh passed there on that commit, so its packages and generated files are in place). START EVERY Bash CALL WITH "cd ${args.worktree} &&" and give every file tool an absolute path under that folder. Check first "git rev-parse --show-toplevel" (that path), "git branch --show-current" (${args.branch}), "git rev-parse --short HEAD" (${args.tip}) and "git status --short" (empty): if one differs, or if a command is refused because of the folder, STOP and report exactly what was printed. You commit on that branch only, new commits (never amend, never a merge, never a push, no git command that rewrites a file). COMMIT AS SOON AS A POINT STANDS. main has moved on (REQUIREMENTS.md changed there in five lines): do not merge it; read main's files with "git show main:<path>".

EVERY LONG COMMAND IN THE FOREGROUND WITH A TIME LIMIT ("timeout 3000 tools/check.sh"; "timeout 600 /home/arnaud/Local_Installs/flutter/bin/flutter test <file>"), never as a background command that you wait on. Never two tools/check.sh at the same time in the worktree, and change no file while one runs. Other agents run checks on this machine: a check may take twenty minutes. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH).

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}answers-t3-record-b (create it). Write nothing under /tmp, nothing in the main checkout ${ROOT}, nothing in another worktree. At most ONE copy of the project in it; delete it at the end.

${SITUATION} READ THE REPORT AND THE REVIEW WHOLE FIRST.

THE SAFETY RULE OF THE PROJECT: nothing about rebreathers, O2 cells, thresholds or procedures comes from your memory; every such claim cites a file of the repository; what no file says is an open question, returned under "Questions for Arnaud", never guessed. The rules of the rounds before hold (tools/workflows/trip-round-k5-part-2.js, the paragraph "RULES THAT HOLD" of its constant FIX): an existing test corrected in its wrong lines only, never an assertion weakened, each listed with its reason; the wall tests never loosened; schema version 2 is CLOSED and the kept files are never written; tools/check.sh at exit 0 on your last commit with a clean tree before you report. BEFORE YOU BUILD ON A SENTENCE OF THIS BRIEF OR OF THE REVIEW ABOUT WHAT THE CODE DOES, VERIFY IT IN THE CODE; if one is false, say it FIRST.

YOUR FILES: those of the first round (lib/rules/judge_run.dart, lib/rules/run_input.dart, lib/data/repositories/run_closer.dart, the closing part of lib/data/repositories/database_runs_repository.dart and of the layer it calls, lib/data/repositories/run_view.dart for the one doc comment, docs/step-7/rules.md, docs/step-7/database.md, the tests of the round and those that follow). No ARB file, no screen, nothing of the settings, the notifications, the cells screens or REQUIREMENTS.md.

${SPEC}
Plant three faults for (a) (an anchor for every cell again; an anchor for a cell with only a missing-date info; no anchor for a cell in its month before the limit) and report which test fails for each.

Final report (the field "report", plain text): a sentence of this brief or of the review that the code proved false, FIRST; tools/check.sh on your last commit (last lines, exit code); the worktree, the branch, your commits; "git status --short"; "GIT_OPTIONAL_LOCKS=0 git diff --stat ${args.tip} HEAD" whole; each letter: done (commit, tests, faults and what they printed) or not done and why; "Decisions taken"; "What I did not do"; "Questions for Arnaud": none is expected. "stopped" is true ONLY if you stopped before the end on a point that needs the main session.`

const FIX_SCHEMA = { type: 'object', properties: {
  end_commit: { type: 'string', description: 'the SHORT hash (7 characters) of the last commit of the branch' },
  final_check_exit: { type: 'integer' }, stopped: { type: 'boolean' }, report: { type: 'string' },
}, required: ['end_commit', 'final_check_exit', 'stopped', 'report'] }

const REVIEW_SCHEMA = { type: 'object', properties: {
  verdict: { type: 'string', enum: ['merge', 'do not merge yet'] }, report: { type: 'string' },
}, required: ['verdict', 'report'] }

const REVIEW = (fix) => `You are called as the reviewer of this project. You read the CONTINUATION of one round: the commits ${args.tip}..${fix.end_commit} of the branch ${args.branch} (the whole round is ${args.base}..${fix.end_commit}; its first part was reviewed: "git show main:${RV}round-1-record-review.md", verdict "do not merge yet" for one point).

YOUR CHECKOUT: you are given a NEW git worktree of your own; make it a detached checkout of the commit to read: "git checkout --detach ${fix.end_commit}", then check "git rev-parse --show-toplevel" (your worktree, not ${ROOT} and not ${args.worktree}) and "git rev-parse --short HEAD" (${fix.end_commit}). A new checkout has no packages and no generated files: run "timeout 3000 tools/check.sh" in it once, first, in the FOREGROUND; report its last lines, its exit code, and "git status --short" before and after. Every long command in the foreground with a time limit. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH). You commit nothing and change no file beyond what tools/check.sh generates.

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}rv-answers-t3-record-b (create it). Write nothing under /tmp, nothing in the main checkout nor in another worktree. At most one copy of the project in it; delete it at the end. Nothing about diving from memory: a file and a line, or "not sourced". A point of engineering is a finding with the correction you recommend, never a question for Arnaud (decision D20).

${SITUATION}

WHAT THE CONTINUATION WAS ASKED:
${SPEC}

If you say "merge", this goes to main and into the next package that Arnaud installs. Say "do not merge yet" for: anything recorded in a closed run that the question plus his words do not give (a row or a warning for a cell whose age warning the screen did not show; anything in an abort AFTER a reading; anything in a completed run); a warning recorded at another level or with another limit than the screen showed; a recorded run whose hash no longer verifies; a schema or format version opened; a kept file written; a cell of a unit with no recorded age warning that can no longer be deleted or corrected after such an abort; a test of an earlier round weakened. Everything else goes under "Should be corrected (later)".

YOUR LENS: (1) the seven probes of the first review, run again on this commit (a non-cell value typed then abort; a reading typed then cleared; the age row ticked then abort; deleteCell and correctCell after the abort, on a clean unit and on a unit with one old cell; a reason that cannot be stored, then the abort without it: the warnings once), plus: a cell exactly on the day its month before the limit starts, the day before, the day of the limit; a unit with a hardware option that removes the age row; two aborts of two runs of the same unit: the second also records. (2) What the screen showed against what is recorded, cell by cell, level by level, for each probe. (3) Letters (b) to (e): done, true. (4) "GIT_OPTIONAL_LOCKS=0 git diff ${args.tip} ${fix.end_commit} -- test" hunk by hunk: no assertion weakened; every hunk of the diff belongs to a letter. (5) Four faults of your own planted in your copy: which test fails for each, or none.

Final report (the field "report", plain text): a sentence of the brief or of the implementer's report that the code proved false, FIRST; your verdict; tools/check.sh (last lines, exit code, git status before and after); "Must be corrected before the merge"; "Should be corrected (later)"; your probes; your faults and what caught each; "Questions for Arnaud": none is expected.

THE IMPLEMENTER'S REPORT:
${fix.report}`

phase('Correct')
const fix = await agent(FIX, { label: 'correct:record', phase: 'Correct', agentType: 'implementer', schema: FIX_SCHEMA })
if (!fix) return { failures: ['the implementer returned nothing'], fix: null, review: null }
log(`record: correction ended at ${fix.end_commit} (check exit ${fix.final_check_exit}, stopped ${fix.stopped})`)
if (fix.stopped || fix.final_check_exit !== 0) return { failures: ['the implementer stopped or its check failed'], fix, review: null }
phase('Review')
const review = await agent(REVIEW(fix), { label: 'review:record-b', phase: 'Review', agentType: 'reviewer', isolation: 'worktree', schema: REVIEW_SCHEMA })
return { failures: review ? [] : ['the reviewer returned nothing'], end_commit: fix.end_commit, verdict: review && review.verdict, fix_report: fix.report, review_report: review && review.report }