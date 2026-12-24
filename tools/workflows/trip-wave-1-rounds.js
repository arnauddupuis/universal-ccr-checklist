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
  name: 'trip-wave-1-rounds',
  description: 'The trip build, wave 1: the two small rounds that its reviews ask for (decision D63): the completion rules of task L (a failed mandatory step still asks its mandatory values), and the seams of task Z joined to the timer model of task T; each by one implementer back in the worktree of its task, then read again. On Opus 5.5.',
  phases: [
    { title: 'L', detail: 'the completion rules: a failed mandatory step, a row whose kind is not decided, the missing rows of the table' },
    { title: 'Z', detail: 'the seams: four contracts written out, the fake that follows them, the timer model where the repository can build it' },
    { title: 'Check', detail: 'one domain-checker on L; one reviewer on Z' },
  ],
}

// args: { main, l: the head of L's branch (main merged), z: the head of Z's branch (main merged) }

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const WT = ROOT + '/.claude/worktrees/'
const SP = '/tmp/claude-1000/s/999080772659/scratchpad/'
const M5 = ROOT + '/docs/step-7/reviews/m5/'
const NO_ADVISOR = `DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: it runs on another model and Arnaud has asked that sub-agents never use it. Decide by yourself and report.`

const COMMON = (task, worktree, branch, head, scratch, reviews) => `You are called as the implementer of this project, for ONE SMALL ROUND on task ${task} of the first wave of THE TRIP BUILD (milestones M5, M6 and M7: Arnaud, the domain expert and only user, leaves on a dive trip on Sunday 2026-12-13 and will run the Sidewinder checklist in the application there: decisions D60 and D61 of docs/step-7/decisions.md; the plan is docs/step-7/reviews/m5/trip-build-plan.md). The task was written and read by its reviewers tonight; the main session decided what this round takes (decision D63, given below point by point: it is not in your worktree). You do what is numbered, and nothing else. Four implementers are cut from main TOMORROW MORNING and build on this: what you leave must be right and must say exactly what it does.

WHERE YOU WORK. You are NOT given a new worktree. Work in the worktree of the task: ${worktree} (branch ${branch}, at ${head}, a clean tree; main at ${args.main} is merged into it: main gained tonight the timer model, lib/ui/run/timers/timer_model.dart with test/timers, and the worksheet table, lib/rules/worksheet_table.dart with test/worksheet). No other agent works in it: if a commit or an edit that is not yours appears while you work, stop and report. YOUR SHELL MAY START IN ANOTHER FOLDER: go into that worktree first, and check "git rev-parse --show-toplevel", "git branch --show-current" and "git status --short" before any change. New commits only: never amend, never a merge, never a push, and no git command that rewrites a file. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH). Run tools/check.sh once before any change (the merge of main was never checked on this branch: a failure is said first, and is yours to understand).

${NO_ADVISOR}

YOUR SCRATCH FOLDER: ${scratch} (it holds the logs and the fault scripts of the implementers of the task). Never write or delete anything else under /tmp, and never write in the main checkout ${ROOT} nor in another worktree. At most one copy of the project in your scratch folder; delete its build and .dart_tool folders at the end.

READ FIRST, in the MAIN checkout, read only (not committed yet): ${reviews}. In your worktree: the brief of the task, tools/workflows/trip-wave-1.js (the constants RULES and the one of your task: their rules hold: nothing about rebreathers, cells, limits or durations from memory; a test names a requirement only beside its sentence of REQUIREMENTS.md, word for word, and says which part it proves; schema version 2 is closed; the wall test is never loosened; an existing test that your change breaks is corrected in the lines that your change makes wrong only), decision D61, and REQUIREMENTS.md.

For each numbered point: a test that fails without it (a fault in the copy of your scratch folder, and what the test printed). tools/check.sh must exit 0 on your last commit, with a clean tree, before you report.
`

const REPORT = `Final report (short): tools/check.sh (the run before any change; the last run: last lines, exit code); the lines of "python3 -I tools/gate.py M5", M6 and M7; the commit you started from and each commit you made; git status --short; each numbered point: done (commit, test, what the fault printed) or not done and why; "FOR THE NEXT TASKS": what changed in the API since the report of the task, written for the implementers of tomorrow; "Decisions taken"; "What I did not do"; "Questions for Arnaud" (a diving question only, or "none"). In the structured answer, "stopped" is true ONLY if you stopped before the end on a point that needs the main session.`

const L = COMMON('L (the completion rules and the closing)', WT + 'wf_7a297838-bd1-1', 'worktree-wf_7a297838-bd1-1', args.l, SP + 'trip-l',
  M5 + 'wave-1-review-l-domain.md (the domain check: its "must" is the reason of this round), ' + M5 + 'wave-1-review-l-rules.md and ' + M5 + 'wave-1-review-l-closing.md (both say "merge"; their "should" that this round takes are named below)') + `
YOUR FILES: lib/rules/completion.dart, test/completion/completion_check_test.dart, test/data/repositories/run_closer_test.dart, docs/step-7/rules.md (section 10). Nothing of lib/data/db unless a point below cannot be done without it (then say why).

THE POINTS (decision D63):
1. (D63 (a); the domain check, "Must" D1 and D2) A FAILED step that is MANDATORY still asks its mandatory values. REQUIREMENTS.md line 84: "a checklist cannot be completed while a mandatory value is missing. A mandatory value of an optional step is needed only when the step is ticked."; line 99: "for the millivolts of the O2 sensors, in air and in oxygen, a tick is not enough, the value must be written." The second sentence of line 84 exempts an OPTIONAL step that is not ticked, and nothing else. So: on a MANDATORY step, a required value is asked when the step is passed AND when it is failed (a mandatory step cannot be skipped, and left unanswered it is refused for the step itself); on an OPTIONAL step, a required value is asked only when the step is passed (ticked): failed, skipped or unanswered, it asks none. The main session's decision D61 (g) said "no value is asked on a failed step": it is corrected by D63 (a) for a mandatory step. Why this is safe for a diver: a completion is refused, an ABORT is never refused (decision D36), so a diver whose display is dead and who cannot read a value aborts, which is what a failed mandatory step leads to anyway. The rows of the table that said otherwise (CP.12, CP.24, and any other: find them), rule 3 of section 10 of rules.md, the clause "failed, its step asks for none" of the test on the shipped Sidewinder file and its title: each follows; a row cites the sentence of FIELD-59 only where the step is optional. On the shipped Sidewinder file: each mandatory step that carries a required value (read them from the sheet lines, never typed), marked failed with its value empty, refuses with that value; with its value typed, it completes (and the failed step is the rules' to judge). The same for the columns of the worksheet per cell at their rows.
2. (D63 (b); the domain check, "Should" 1; the rules review, "Should" 1) A row whose KIND is not decided on its sheet, with a tick or with a tick that is not decided, stops a completion with a reason of its own that names the question (decision D61 (g)); it is not listed as skipped. A row of the table for it. You do NOT change judgeRun (lib/rules/judge_run.dart is not yours): say in your report what it does with such a row today.
3. (D63 (b); the rules review, "Should" 3; the domain check, "Should" 2) The rows of the table that the reviewer's truth table found missing: a tick not decided, answered failed; a mandatory step unanswered with its required value missing (exactly one reason, the step); an optional step unanswered with a value typed; every cell of a value per cell missing; and row CP.1 says what it shows. The table of rules.md section 10 and the test stay in step (your own sync test).
4. (D63 (b); the closing review, "Should" 1) One test in test/data/repositories/run_closer_test.dart: a unit whose cell was CHANGED before the run (the removed cell stays in the unit's history): the run completes, and no position beyond the frozen number of cells is ever asked (the reviewer's fault M12, "the cells of the unit counted with the removed ones", must fail it).
5. The source of rule 3 as the domain check's remark says (the words are those of docs/content/FORMAT.md, "required or optional"; decision D46 (a) says the same in other words): cite what is quoted.
6. Nothing that was right may move: the closing transaction is unchanged; run again the faults of the implementers of the task that concern the completion (their scripts are in your scratch folder) and say which fail.

${REPORT}`

const Z = COMMON('Z (the seams), joined to task T (the timer model)', WT + 'wf_7a297838-bd1-4', 'worktree-wf_7a297838-bd1-4', args.z, SP + 'trip-z',
  M5 + 'wave-1-review-z.md (the review of the seams: its four "must" and its "should, tonight") and ' + M5 + 'wave-1-review-t.md (the review of the timer model: its "should" 1, "the seam does not connect", and 3, and its "For the next wave"); the reports of the two tasks, ' + M5 + 'wave-1-report-z.md and ' + M5 + 'wave-1-report-t.md; and, for what the layer now gives, ' + M5 + 'wave-1-report-l.md ("FOR THE NEXT TASKS") with ' + M5 + 'wave-1-review-l-closing.md ("For the next wave": the name RunSummary exists twice)') + `
YOUR FILES: the files of task Z (lib/data/repositories/runs_repository.dart and run_view.dart, lib/ui/run/run_row_parts.dart, lib/ui/run/parts/**, lib/ui/run_closing/**, lib/ui/common/timer_alerts.dart, lib/core/time/clock.dart, test/support/fake_runs_repository.dart, the tests of the seams, the route argument of a run) AND, for this round, the files of task T, which is merged on main and is now yours: lib/ui/run/timers/timer_model.dart and test/timers/**.

THE POINTS (decision D63):
1. (D63 (c); the review of the seams, "Must" M1 to M4) Four contracts, written in the doc comments where the next implementers will read them, in the reviewer's sense: (M1) when the rules cannot judge a run in progress, the read of the run gives the case that says it cannot be read (only an abort is offered), never a view without its judgement; (M2) in the record of a closed run, a value per cell is placed by the cell and the position STORED WITH THE VALUE when it was written, never by the cells of the unit today; (M3) in a record, the age of a cell shows only what was RECORDED at the closing, or nothing: never a fresh judgement; (M4) the computed cells of the worksheet: what the repository gives for each (a number shown, a computation that waits for a reading, a computation that is not done with its reason), and that the second column, whose display is not decided, is "not done, waits for the question" (decision D61 (i)).
2. (D63 (d); the review of the timer model, "Should" 1: THE SEAM DOES NOT CONNECT) Today the seam hands the timed-step part a view of a timed row made of loose fields, while the timer model builds its timer from the row of the checklist file and the cell types file, which no view carries; a part that derived the timer again from the view could disagree with what is stored. Correct it so that the timer of a row is built ONCE: the runs repository (tomorrow's task R) builds it with the model's function on the FROZEN row and cell types of the run, and the view of a timed row CARRIES that timer; the part draws from it with the model's functions and never derives it; the settling of the timers of a run works from what the view carries (row by row, or a function of the model that takes the views' timers and records). For that the pure timer model MOVES out of lib/ui to a place that lib/data/repositories may import without the wall refusing it and that the lint of lib/rules accepts if it is lib/rules (tools/lint/no_numeric_literals.py: read it; a constant of a unit of time is not a domain value, but the lint decides): choose the place by the wall test and the lint, move the file and its tests' imports, keep its tests passing unchanged in what they assert, and say where it is. The names that task Z gave to the fields of a timed view give way to the model's types; nothing is defined twice.
3. (D63 (d); the review of the timer model, "Should" 3 and "For the next wave") In the model: "keep going" chosen before the end has been recorded keeps going (a later stop records the time really held, not the duration); a new start resets it. One row of the model's table for each, in test/timers.
4. (D63 (e); the review of the seams, "Should, tonight") The FAKE follows the contract by default: it refuses a start while a run is in progress, records a started run, answers "gone" or "already closed" from its state, refuses a completion with the reasons of its view, refuses a negative time held; a kinder fake hides tomorrow's bugs. The slot of a timer alert is defined (the number of the row of the run view). The placeholder of a text that shows a value of another row (row R9 of the Sidewinder list shows the planned depth of row R4, which may be empty) is defined in the comment of the view, with one way to get the value by its key. The view of a run carries the optional steps that a completion would record as skipped (filled by the repository from the completion rules).
5. (D63 (e)) The name of the light summary of a past run exists twice (the layer's, in lib/data/db; the seam's, pure): the seam's keeps a name of its own that cannot be confused with it; say which.
6. For EACH task of tomorrow (R, the runs repository; S, the run screen; P, the timer and worksheet parts; A, the timer alerts; then G, C, E, H), your report gives the members it implements or uses AS THEY NOW STAND, and the sentence of each contract of point 1 that binds it: this section is pasted into their briefs.
Nothing of the wall test changes; a seam still imports nothing of lib/data/db (the test that holds it still passes, and a seam that imports the layer in a copy still fails it).

${REPORT}`

const SCHEMA = {
  type: 'object',
  properties: {
    end_commit: { type: 'string' },
    check_exit_code: { type: 'integer' },
    stopped: { type: 'boolean', description: 'true ONLY if you stopped before the end on a point that needs the main session' },
    stopped_on: { type: 'string' },
    report: { type: 'string', description: 'the whole final report, in markdown' },
  },
  required: ['end_commit', 'check_exit_code', 'stopped', 'report'],
}
const ok = (r) => r && !r.stopped && r.check_exit_code === 0

const L_CHECK = (fix) => `You are called as the domain-checker of this project.

To check: ONE small round on the COMPLETION RULES of the trip build (what stops a checklist from being completed), after a domain check tonight said "do not merge yet". The commit is ${fix.end_commit}, on the branch worktree-wf_7a297838-bd1-1, whose worktree is ${WT}wf_7a297838-bd1-1 (its implementer has finished: you read it there, READ ONLY: start every Bash call with "cd ${WT}wf_7a297838-bd1-1 &&" and check "git rev-parse --short HEAD" first; you change no file anywhere, run no git command that changes anything, and do not run tools/check.sh). The round is "GIT_OPTIONAL_LOCKS=0 git diff ${args.l} ${fix.end_commit}". Your scratch folder, if you need one: ${SP}dc-trip-l2 (create it); nothing else under /tmp.

${NO_ADVISOR}

READ: the first domain check, ${M5}wave-1-review-l-domain.md (in the main checkout, read only); REQUIREMENTS.md of the worktree, lines 84 to 86, 93 and 99, and every other sentence with "mandatory", "optional", "skipped", "failed", "cannot be completed".

THE DECISION THE ROUND APPLIES (D63 (a), of the main session): a FAILED step that is MANDATORY still asks its mandatory values (lines 84 and 99); the second sentence of line 84 ("A mandatory value of an optional step is needed only when the step is ticked.") exempts an OPTIONAL step that is not ticked (failed, skipped or unanswered), and nothing else; an abort is never refused.

WHAT TO CHECK, one by one, each with a status (confirmed, with its source; differs, both quoted; not sourced):
1. Section 10 of docs/step-7/rules.md: each rule against the sentence it cites, word for word; the table, row by row: the expected result of each row against the sentences (build your own table of the tick (mandatory, optional, not decided) by the state of the step (unanswered, passed, failed, skipped) by the value (required, optional, not decided; missing, half typed, present) and say for each combination what lines 84 to 86 and 99 give, then what the table gives: every difference is a finding; a combination that the sentences do not decide is said as such, with what the code does).
2. Your two "must" of the first check (D1, D2): closed or not, with the rows and the test lines.
3. On the shipped Sidewinder file (generate it from the sheet into your scratch folder, "python3 -I -B tools/content/generate.py" as its help says; read the sheet docs/content/sidewinder.md): the list of the mandatory steps that carry a required value, as the tests read it from the sheet, against the sheet lines themselves; for each, the test holds that the step FAILED with its value empty refuses the completion with that value, and with its value typed completes; the optional steps R15 and R17: failed with the field empty, they complete (the second sentence of line 84).
4. A row whose kind is not decided on its sheet stops a completion and names its question (decision D61 (g)); no shipped file has one today: say that you looked.
5. Each requirement named by a test that changed: the quote word for word at its line, the identifier that docs/step-7/requirements-reading.md gives, the part it says it proves.

Report: the items checked, each with its status and its source; then "Must be corrected", "Should be corrected", "Remarks"; "Questions for Arnaud" (a diving question that no file answers, or "none": the decision of a failed mandatory step is taken from the text of lines 84 and 99; if you find a sentence that says otherwise, quote it); one line: your verdict, "merge" or "do not merge yet".

THE REPORT OF THE IMPLEMENTER (trust none of its claims):
${fix.report}`

const Z_REVIEW = (fix) => `You are called as the reviewer of this project.

You read ONE small round on THE SEAMS of the trip build (milestones M5, M6 and M7: decisions D60 and D61 of docs/step-7/decisions.md; the plan is docs/step-7/reviews/m5/trip-build-plan.md, section 4): the interface of the runs repository and its view types, the slot of the timer and worksheet parts, the stubs of the closing, the interface of the timer alerts, a fake, and, joined to them in this round, the pure timer model. A reviewer read the seams tonight and said "do not merge yet" for four contracts that were not written; the reviewer of the timer model found that the seam and the model did not connect. One implementer did the round. TOMORROW MORNING four implementers code against these files without talking to each other (R, the runs repository; S, the run screen; P, the timer and worksheet parts; A, the timer alerts), and four more the day after (G, C, E, H). If your verdict is "merge", it goes to main tonight.

Commit to read: ${fix.end_commit} (branch worktree-wf_7a297838-bd1-4); the round is "GIT_OPTIONAL_LOCKS=0 git diff ${args.z} ${fix.end_commit}"; the whole of the seams is "git diff ${args.main} ${fix.end_commit}". YOUR CHECKOUT: you are given a NEW git worktree of your own; make it a detached checkout of the commit to read: "git checkout --detach ${fix.end_commit}", then check "git rev-parse --show-toplevel" and "git rev-parse HEAD". A new checkout has no packages and no generated files: run tools/check.sh in it once, first; report its last lines, its exit code, and git status --short before and after. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH). You commit nothing.

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}rl-trip-z (create it). Never write or delete anything else under /tmp, nothing in the main checkout ${ROOT} nor in another worktree. At most one copy of the project; delete its build and .dart_tool folders at the end. You start no device.

READ, in the MAIN checkout, read only: ${M5}wave-1-review-z.md and ${M5}wave-1-review-t.md (the two reviews the round answers; the probes of the first reviewer of the seams are under ${SP}rv-trip-z, read only). In your checkout: the three maps (docs/step-7/reviews/m5/map-m5.md, map-m6.md, map-m7.md) as far as you need them, and the plan, sections 3 and 4. Nothing from memory. Arnaud has asked for fewer questions (decision D20): a point of engineering or of presentation is a finding with the correction you recommend, never a question for him.

WHAT TO LOOK AT:
1. The four contracts (M1 to M4 of the first review): each is written where the implementer who needs it will read it, in words that two readers cannot take two ways; quote each sentence and say who is bound by it. Then the "should, tonight" of the first review: the fake follows the contract BY DEFAULT (for each sentence of the contract that the fake can break, a test of the fake; make the fake kinder in a copy: a test fails); the slot of a timer alert; the placeholder of a value shown in another row's text; the optional steps that a completion would record as skipped.
2. THE TIMER, END TO END, as the three implementers of tomorrow will meet it: the model is where lib/data/repositories can import it (the wall test passes; say where it is and that the lint of that folder passes); R can build the timer of each timed row of the SHIPPED Sidewinder list (rows R35, R37, R46: read docs/content/sidewinder.md) from the frozen row and cell types and put it in the view; P can draw it every second from the view alone and save a start and a time held through the seam; G can settle the timers of a run when the screen comes back from what the view carries: WRITE a probe in your scratch folder that does all three against the fake and the model (a throwaway test file in your copy), for the three rows, and say what did not fit. The view of a timed row defines nothing that the model also defines. "Keep going" before the end is recorded now records the time really held; a new start resets it.
3. For each of the eight tasks (R, S, P, A, G, C, E, H): read its work items in the maps and the section of the implementer's report written for it; list every need that no member serves, and every sentence of that section that the code does not bear out. This section is pasted into tomorrow's briefs: an error in it costs a task.
4. The wall: a seam imports nothing of the layer (make one import it in a copy: the test fails); the tests of the timer model still assert what they asserted before the move (diff test/timers against main: only imports and the new rows).
5. Eight faults of your own in what the round changed; for each, which test fails, or none.

Your report: tools/check.sh; point by point, what holds and what does not, with the evidence; then "Must be corrected before the merge" (only what would make tomorrow's tasks build on something wrong), "Should be corrected, can come later" (say where: the brief of which task, Thursday), "Remarks"; "FOR THE BRIEFS OF TOMORROW": the corrections to the implementer's section for each task, if any, as sentences ready to paste; "Questions for Arnaud" (or "none"); one line: your verdict, "merge" or "do not merge yet". Keep it short.

THE REPORT OF THE IMPLEMENTER (trust none of its claims):
${fix.report}`

const [l, z] = await parallel([
  async () => {
    const fix = await agent(L, { label: 'implementer L (small round): a failed mandatory step still asks its values', phase: 'L', agentType: 'implementer', schema: SCHEMA })
    if (!ok(fix)) return { fix, check: null }
    const check = await agent(L_CHECK(fix), { label: 'domain-checker: L after its round, the completion table', phase: 'Check', agentType: 'domain-checker' })
    return { fix, check }
  },
  async () => {
    const fix = await agent(Z, { label: 'implementer Z (small round): the contracts, the fake, the timer model joined', phase: 'Z', agentType: 'implementer', schema: SCHEMA })
    if (!ok(fix)) return { fix, review: null }
    const review = await agent(Z_REVIEW(fix), { label: 'reviewer: Z after its round, the timer end to end', phase: 'Check', agentType: 'reviewer', isolation: 'worktree' })
    return { fix, review }
  },
])
return { l, z }
