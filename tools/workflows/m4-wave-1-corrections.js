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
  name: 'm4-wave-1-corrections',
  description: 'Milestone M4, first wave, corrections after the reviews: three implementers, each back in the worktree of its branch (the data layer and schema version 2, the rules, the notification plumbing)',
  phases: [
    { title: 'Correct', detail: 'three implementers, files kept apart, each runs tools/check.sh' },
  ],
}

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const WT = ROOT + '/.claude/worktrees/'
const REP = ROOT + '/docs/step-7/reviews/m4/'
const SP = '/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/d29a6742-d9e0-4921-9cc8-e204baf9f534/scratchpad/'
const RV = '/tmp/claude-1000/s/255942815893/scratchpad/'

const COMMON = (letter, constName, worktree, branch, start, scratch, reviews, probes) => `You are called as the implementer of this project, for the CORRECTION ROUND of task ${letter} of the first wave of milestone M4, "Units, cells, settings". The task was written by other implementers and then read by reviewers that did not write it. You correct what they found, as the main session decided it, and nothing else.

WHERE YOU WORK. You are NOT given a new worktree. Work in the existing worktree of the task: ${worktree} (branch ${branch}, at ${start}, a clean tree; main is an ancestor of it, so your first check passes there). Run every command from that folder. New commits only: never amend, never a merge, never a push. Commit as soon as a correction stands.

DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: it runs on another model and Arnaud has asked that sub-agents never use it. Decide by yourself and report.

YOUR SCRATCH FOLDER: ${scratch} (it holds the logs and the copies of the authors; you may use and change what is there). Never write or delete anything else under /tmp, and never write in the main checkout ${ROOT}. /tmp is a memory disk with a quota that two reviewers filled: keep at most one copy of the project in your scratch folder, and delete its build and .dart_tool folders when you have finished.

READ FIRST, all in the MAIN checkout (read only; your worktree does not hold them yet):
- the brief of the task: ${ROOT}/tools/workflows/m4-wave-1.js, the constant COMMON (its rules hold for you: nothing from memory, a test names a requirement only beside its sentence, "present behaviour, not decided" for what rests on an open question, a draft mark on every text a diver reads, Arnaud is asked nothing about engineering or presentation) and the constant ${constName};
- the report of the authors and the reviews: ${reviews};
- DECISIONS D40 AND D41 of ${ROOT}/docs/step-7/decisions.md (the last two rows of its table; D41 is not in your worktree). D41 is what the main session decided on the findings of the reviews: it is your specification for this round, letter by letter. D40 and D41 are choices of the main session, not requirements, and not for you to reopen; if one cannot be done as written, stop on that point and report.
The probes of the reviewers are on this machine, read only: ${probes}. Run the ones that proved a finding again on your last commit, and say what each prints now.

FOR EACH CORRECTION: a test that fails without it (make the fault in a copy in your scratch folder and say what the test printed). tools/check.sh must exit 0 on your last commit, with a clean tree, before you report.

Final report: tools/check.sh (last lines, exit code); the line of "python3 -I tools/gate.py M4"; the commit you started from and the commit you ended on; git status --short; then EACH NUMBERED CORRECTION below, one by one: done (commit, test, what the fault printed, what the reviewer's probe prints now), or not done and why; "Decisions taken"; what changed in the API that the next wave must use; the changes you need in files that are not yours; "What I did not do"; "Questions for Arnaud" (a diving question only, or "none").
`

const A = COMMON('A, the data layer and schema version 2', 'A', WT + 'wf_e397a7dc-305-1', 'worktree-wf_e397a7dc-305-1', 'ae4e118', SP + 'm4-a',
  REP + 'report-a-data-layer.md, ' + REP + 'review-a-migration-and-methods.md (called LAYER below) and ' + REP + 'review-a-what-comes-next.md (called NEXT below)',
  RV + 'rv-m4w1-a-layer (py/, out/, the copies proj/ and proj2/) and ' + RV + 'rv-m4w1-a-next (probe/layer_probe_test.dart, probe/api_probe_test.dart)') + `
YOUR FILES: those of task A, and for this round ALSO lib/data/seeding/** and its tests (correction 3 needs them). Not yours: lib/rules/**, lib/platform/**, pubspec.*, android/**, lib/ui/**, lib/app.dart, lib/l10n/**.

SCHEMA VERSION 2 IS NOT ON MAIN YET. Until this branch is merged you may still change version 2 itself (schema.drift, the kept schema drift_schemas/app_database/drift_schema_v2.json, the fingerprint, the generated steps) and write its kept file test/data/db/kept/closed_runs_v2.sqlite again, ONCE, at the end of this round, when every change of the schema is in. Version 1, its kept file and the hash form do not move. Say in your report every line of the schema that changed in this round. After this round version 2 is closed for good.

THE CORRECTIONS.
1. (LAYER M1) The migration must not stop on a file of version 1 that already held a row pointing to nothing before the migration: keep the check for what the migration itself breaks. A test that migrates such a file, built from the kept file of version 1, with nothing changed. database.md, "Adding a schema version", says it.
2. (D41 (a); LAYER M2, NEXT M1) While a checklist is in progress on a unit, setCellRemovalDate and addCell of an installed cell are refused with the refusal of a run in progress. A test of the two-call sequence of the reviewers, and of each method alone. database.md line 112 and decision 54 say what is held and what is left to M5 (the cells created on demand for a checklist dated in the past: say what M5 will have to open, change nothing for it now).
3. (D41 (d); NEXT M2 and S1; the two points that the author's report lists under "Changes I need in files that are not mine") An edit of a level is compared with the SHIPPED level, in editLevel, in LevelEditor and in the seeding: it applies only while the shipped level at its place is decided, with the level word, the side, the edge and the unit that it had when the diver edited its number; otherwise the shipped level applies and is what a new run freezes, and the edit is kept, set aside, never applied. A new edit of a level whose shipped limit is undecided is refused. The editor must be able to show, for a level: its shipped value, the diver's number, and whether the edit applies or is set aside (a read for the screen of wave 3: add LevelEditor.shippedOf or a view of the three). If "set aside" needs a column, add it to version 2 now. Tests that seed again with a changed sheet (the level word; the side; the unit; the level left undecided; then the sheet back to what it was: say what happens to the edit that was set aside, and why) and then judge what a new run freezes, and that a run in progress keeps its own copy. seeding.md line 72 and its decisions follow.
4. (D41 (b); LAYER S2, NEXT M4) Two cells of one position never overlap in time: a typed refusal of the layer in every write that sets a date of a cell (addCell, correctCell, changeCell, setCellRemovalDate, clearCellRemovalDate). The day of a change belongs to both cells. Only cells that both have an installation date are compared. No trigger. A file that already holds two overlapping cells still opens, reads, and lets each be corrected or removed (a correction that makes an existing overlap smaller or leaves it as it was is not refused: say how you decide it). Tests on the two sequences of the reviewers (probe P2 of LAYER, probe P1 of NEXT).
5. (D41 (c); NEXT M5) The test of the day of a change and the comment of cellsInstalledAt are named and worded "present behaviour, not decided (R8)": question R8 of docs/step-7/questions-for-arnaud.md is new and open. That a cell without an installation date counts as installed at every date before its removal goes in the table of decisions of database.md, as present behaviour tied to question R2, with a test named the same way.
6. (D41 (f); NEXT S5) The identifier of a remembered cell notification is between 1 and 1,999,999,999 (the CHECK of the table narrowed); database.md says that 2,000,000,000 and above are kept for notifications that are not rows.
7. (D41 (n); LAYER S3, NEXT S3) deleteUnit on a unit whose only run is in progress refuses with the refusal of a run in progress. A change of cell dated before the installation of the cell in place, and a correction that puts the installation after the removal, are refusals of the layer that a screen can explain, not a raw constraint error.
8. (LAYER S1) A test that the migration writes its version inside its transaction (the reviewer's fault C7 passed every test).
9. (NEXT S8 and its remark on the signal) The writes of a run announce the unit of the run. The test of the change signal asserts that a listener can read the committed row when the signal arrives, and covers correctCell, editLevel, resetLevel, the closing of a run and a write that fails (which announces nothing).
10. (LAYER S4, NEXT M6, S6, S7) database.md and seeding.md say what the code now does, with nothing stale: line 15 on schema_upgrade.dart; point 3 of "Adding a schema version" and its code sample (the version written inside the transaction); the list of what M5 to M11 need, with these added: a unit brought back from four cells to three cannot get a checklist dated in the past with four cells while the trigger of the copies of a run compares with the number of cells of today (M5 decides; relaxing it is a version 3); the range of the notification numbers; what an export and an import carry of the notification memory (D41 (g): on another phone "scheduled" means "to schedule here", "shown" still prevents a repeat); what the scheduler of wave 4 must do itself because the layer does not (D41 (g): changeCell keeps the scheduled rows of the old cell; a deleted unit or cell leaves pending numbers on the phone).
NOT IN THIS ROUND (do not do them): a repository of units and cells for the screens and the other points of NEXT S2 (wave 2); CELL-05a on the shipped O2ptima file (its sheet does not exist yet); triggers for the rules that the reviewers list as held by the layer only.
`

const B = COMMON('B, the rules that M4 calls', 'B', WT + 'wf_e397a7dc-305-2', 'worktree-wf_e397a7dc-305-2', '5f6fede', SP + 'm4-b',
  REP + 'report-b-rules.md, ' + REP + 'review-b-rules.md (called RULES below) and ' + REP + 'check-b-warning-dates.md (called DATES below)',
  RV + 'rv-m4w1-b-rules (copy/test/review/walk_test.dart, answers_test.dart, gr11_absent_test.dart, faults.py) and ' + RV + 'rv-m4w1-b-dates (py/, probe/zz_probe_dates_test.dart, cases_all.json)') + `
YOUR FILES: lib/rules/**, test/rules/**, test/cells/**, docs/step-7/rules.md. Nothing else. The rules stay pure and hold no domain value; the lint is not yours to weaken; every new or changed row has its line in rules.md and the same line in its test.

THE CORRECTIONS.
1. (D41 (h); RULES S1 and R2) The function of the dates gives each day that is the same under every answer, and says "not decided", with its question or its reason, only for the day that an open part moves. An open edge: the day the time before starts is given (it does not depend on the edge), the day the limit is reached is not decided. A general rule of the time before that cannot be read (GR4, or GR5 for its level): the day the limit is reached is still given. An open side, hardware condition or cell type, which move every day: nothing dated, as today. The shape of the result changes: say exactly what the scheduler of wave 4 and the screen of a cell read (the day to notify, its level, "at least", the day the limit is reached, each possibly not decided with its question). It still agrees with judgeCellAge on every day: the walk of the repository and the reviewer's own walk (walk_test.dart: 0 differences on about 12 million days before your change). Decision 9.57 of rules.md, rows R13.10 and those of GR4 and GR5, and section 2.9 follow.
2. (D41 (o); DATES S1) For a solid state sensor without a manufacture date, the function of the dates says "not decided" with question Q2 for its age from manufacture (the level is open), not "the date is missing". judgeCellAge does not change. A test named "present behaviour, not decided (Q2, Q4)" on the real generated file says what both functions give, and section 2.9 lists it under what is shown as decided while a question is open.
3. (D41 (m); RULES S2) test/cells/warning_dates_test.dart no longer names CHK-19 in a way that tools/gate.py counts: the sentence stays quoted, with a line that says that the test of the home screen and the test of the scheduler will name the requirement.
4. The small points: RULES R3 (the helper of the repository compares every age key of the file, and does not skip a whole quantity because one of its levels is not dated); RULES R4 and DATES R3 (the test of CHK-46 computes its expected day apart from the function it tests; a probe a year after the limit; the assertion on groupCount, which can never fail, replaced or dropped); RULES R5 (section 1 of rules.md lists the requirements that R13 and the gate test name); RULES R6 and DATES R2 (2.9: "from its manufacture date on", not "on every day").
5. Nothing that was right may move: the recomputed cases of /tmp/claude-1000/rc-m3-code (0 differences) and the probe on real values with Arnaud's 27 confirmed cells (${SP}rv-j-corr/dom, ${SP}rv-j-domain/copy/test/probe; the same output line for line), run on your last commit; the scripts of your predecessors are in your scratch folder (run_probes.sh, cmp.py). And the comparison of the domain-checker (py/compare.py with cases_all.json: 490 checks, 0 differ): run its probe again and say what it prints (the expected shape of an entry may have to follow your change of correction 1: say what you adapted).
NOT IN THIS ROUND: remark R1 of RULES (decision 9.55 and the key of a rule that cannot be read): leave it as it is.
`

const C = COMMON('C, the notification plumbing', 'C', WT + 'wf_e397a7dc-305-3', 'worktree-wf_e397a7dc-305-3', 'edcd05b', SP + 'm4-c',
  REP + 'report-c-notifications.md and ' + REP + 'review-c-notifications.md (called REVIEW below, findings 1 to 13)',
  RV + 'rv-m4w1-c-notif (tools/faults.py and its copies)') + `
YOUR FILES: lib/platform/**, test/platform/**, integration_test/cell_notification_test.dart. Not pubspec.*, not android/** and not tools/** in this round: nothing below needs them (if you find that one does, stop on that point and report). You build no Android package and start no device.

THE CORRECTIONS.
1. (REVIEW 1) Nothing reaches the shade without the permission: in the fake (show and fire) and in the fixture that plays the Android side in the tests. Without the permission a notification that fires still leaves the pending list, as the Java of the plugin does. The contract test is split: scheduling needs no permission; nothing is shown without it.
2. (REVIEW 2) The fixture gives a touch what the notification itself carries (the payload of the notification in the shade, as the Java reads it from the notification's own intent), not a value that the test passes. Contract tests on the fake and on the adapter: a touch on a notification shown at once gives back what it opens; so does a touch on a notification that fired after a schedule. The reviewer's fault A1 (show() without its payload) must now fail a test.
3. (D41 (l); REVIEW 8) Showing a notification says whether it could be shown: show() returns an outcome of ours (shown, or not allowed), on the fake and on the adapter alike, so that the scheduler records "shown" only when it was.
4. (D41 (k); REVIEW 7) The time zone of the phone is read at each scheduling, not once at the start. Tests: a zone that changes between two schedules; the cases that the reviewer found right stay right (summer time, a moment that has passed, a zone that the database does not know).
5. (D41 (j); REVIEW 9) A channel takes its importance explicitly, as a value of ours (no type of the plugin in the interface); the adapter maps it. The interface offers the default importance of Android and the others that the plugin has; which channel uses which is the scheduler's.
6. (D41 (f); REVIEW 6) The numbers: 1 to 1,999,999,999 belong to the rows of the table that remembers the cell notifications; 2,000,000,000 and above are for notifications that are not rows. The documentation of NotificationKey says so, and says that "never shared" holds only if the caller cancels what the table no longer holds (D41 (g)). The probe of the integration test takes a number of the upper range instead of 4242, so that it can never touch a notification of a real cell.
7. (REVIEW 3 and 4) An adapter test at a time whose minute is not zero (the reviewer's fault A2 must fail a test). A test that holds "the adapter is the only file of lib/ that imports the three packages", as test/data/db/schema_test.dart holds drift inside lib/data/db.
8. (REVIEW 10 and 13) The steps of the two-phase probe of the restart, corrected for the device-tester and written whole in your report: "flutter test" stops the application at its end (force-stop), also with --no-uninstall, so the step after phase 1 records whether the alarm is there without failing on it; the application is then launched once from the launcher and sent to the background with the home key (the exact commands), "stopped=false" is checked again, and only then the device is restarted; the proof is the alarm of the system at the expected instant after the restart, read before any launch; the second phase reinstalls another package (its define changes the build), which makes the plugin schedule again, so it proves the plugin's storage only; what only a device can settle is listed as such; the probe runs on a device that holds no data of the application. If the integration test must change for these steps (the number of correction 6; a line that prints what the device-tester must read), change it, and keep its Linux run honest (it is not skipped, and its name says what it does there).
`

const SCHEMA = {
  type: 'object',
  properties: {
    worktree_path: { type: 'string' },
    branch: { type: 'string' },
    start_commit: { type: 'string' },
    end_commit: { type: 'string' },
    check_exit_code: { type: 'integer' },
    gate_m4_line: { type: 'string' },
    stopped_on: { type: 'string', description: 'empty when nothing stopped the task' },
    report: { type: 'string', description: 'the whole final report, in markdown' },
  },
  required: ['worktree_path', 'branch', 'end_commit', 'check_exit_code', 'report'],
}

phase('Correct')
const [a, b, c] = await parallel([
  () => agent(A, { label: 'implementer A (corrections): the data layer and schema version 2', phase: 'Correct', agentType: 'implementer', schema: SCHEMA }),
  () => agent(B, { label: 'implementer B (corrections): the rules that M4 calls', phase: 'Correct', agentType: 'implementer', schema: SCHEMA }),
  () => agent(C, { label: 'implementer C (corrections): the notification plumbing', phase: 'Correct', agentType: 'implementer', schema: SCHEMA }),
])
return { a, b, c }
