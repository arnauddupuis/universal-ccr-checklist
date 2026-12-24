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
  name: 'm4-wave-2-correction-review',
  description: 'Milestone M4, second wave: four reviewers on Opus 5.5 run the probes of the first reviews again on the corrected commits of the three branches, each in its own detached checkout',
  phases: [
    { title: 'Review', detail: 'four reviewers that wrote neither the code nor its corrections: D, E (the units and the cells), E (the editor of the levels), F' },
  ],
}

// args: { base: main at the launch, d0/e0/f0: the commits that the first reviews read,
//         d/e/f: the corrected commits, e1: the end of the first round of E }
// The main session moves the four detached checkouts to the corrected commits before the launch and
// saves the four correction reports in docs/step-7/reviews/m4/.

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const WT = ROOT + '/.claude/worktrees/'
const REP = ROOT + '/docs/step-7/reviews/m4/'
const OLD = '/tmp/claude-1000/s/255942815893/scratchpad/'
const SP = '/tmp/claude-1000/s/825097398976/scratchpad/'

const COMMON = (task, before, commit, branch, checkout, scratch, files, constNames) => `You are called as the reviewer of this project.

Milestone: M4, "Units, cells, settings" (docs/step-5/plan.md, "Milestones", row M4; its gate is the row M4 of docs/step-7/gates.md). You read the CORRECTION ROUND of task ${task} of its second wave. The task was reviewed at commit ${args[before]}; the main session decided what to do with each finding (decision D45 of docs/step-7/decisions.md), and an implementer corrected. You say, for each correction, whether it is closed, and what the corrections broke. If your verdict is "merge", this branch goes to main.

Commit to read: ${args[commit]} (branch ${branch}; the corrections are "GIT_OPTIONAL_LOCKS=0 git diff ${args[before]} ${args[commit]}", which also shows merges of main that brought documents, scripts and one content sheet only; the whole task is the diff from main at ${args.base}). Your checkout, a detached checkout of that commit made for you alone: ${checkout}. YOUR SHELL MAY START IN ANOTHER FOLDER: go into your checkout first and check "git rev-parse --show-toplevel" and "git rev-parse HEAD". Its generated files may be those of an older commit: run tools/check.sh in it once, first (some minutes); report its last lines, its exit code, and git status --short before and after.

DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: it runs on another model and Arnaud has asked that sub-agents never use it. Decide by yourself and report.

YOUR SCRATCH FOLDER, yours alone: ${scratch} (create it). Every copy, probe and output goes there. Never write or delete anything else under /tmp, nothing in the checkout beyond what tools/check.sh generates, nothing in the main checkout ${ROOT} (two of its files hold an edit of Arnaud in progress: do not run tools/check.sh there). /tmp is a memory disk with a quota: keep at most one copy of the project, and delete its build and .dart_tool folders when you have finished.

READ, in your checkout (it holds them): ${files}; the brief of the corrections, tools/workflows/m4-wave-2-corrections.js (the constant COMMON and ${constNames}: its numbered corrections are your list); decisions D40 to D45 of docs/step-7/decisions.md.

Rules that your instructions may not hold yet:
- Arnaud, the domain expert, has asked for fewer questions (decision D20). A point of engineering or of presentation is a finding with the correction you recommend, never a question for him. Only a diving question that no file answers goes under "Questions for Arnaud". Nothing from memory: a domain value is compared with REQUIREMENTS.md, quoted with its line.
- D40 to D45 are choices of the main session, not requirements. A place where the code departs from them is a finding; a place where one of them contradicts REQUIREMENTS.md or cannot hold is a finding too, said as such.
- The first reviewers left their probes on this machine, read only. RUN THEM AGAIN on this commit (copy what you need into your scratch folder and adapt it to a changed API): a correction is "closed" only when the probe that proved the finding now prints the right thing AND a fault made in a copy makes a test of the repository fail. A correction reported "done" that a probe still breaks is the finding that matters most.
- Your report: for each numbered correction, "closed" or "not closed" with the evidence; then the findings, in three groups: "Must be corrected before the merge", "Should be corrected, can come later" (say where), "Remarks"; then one line: your verdict, "merge" or "do not merge yet". Keep it as short as the findings allow.
`

const D = COMMON('D, the settings of the shell and their wiring', 'd0', 'd', 'worktree-wf_44d224c3-b5c-1', WT + 'review-m4w2-d', SP + 'rc-m4w2-d',
  REP + 'wave-2-review-d-shell-settings.md (the first review) and the report of the corrections ' + REP + 'wave-2-correction-report-d-shell-settings.md (trust none of its claims)', 'the constant D') + `
YOUR LENS: the whole correction round of task D; you are its only reviewer. The probes of the first review: ${OLD}rv-m4w2-d (faults/run_faults.py with 18 faults, probes/hung_write_probe_test.dart).

1. The corrections, one by one. The count of the log entries is asserted again and fault R28 fails the disclaimer test. The write that never answers: no behaviour changed (compare shell_settings.dart and settings_repository.dart with the reviewed commit, line by line), the comments and shell-settings.md say what the probe shows, and the adopted test holds it. What the document now tells wave 4: check each of its sentences against the code (does ShellSettings notify on a change of the phone's language; is load() safe to call twice, and which test says so).
2. The 18 faults of the first review, again, and four more in the lines that this round changed: which test fails, or none.
3. What the round may have broken: the first frame (nothing of the application shown before the settings are read or the time limit), the two old storage names, the files that the task may not touch (nothing under lib/l10n, lib/navigation, lib/data/db, lib/data/repositories, lib/reminders; no .arb file).
`

const E_UNITS = COMMON('E, the repositories that the screens read and write', 'e0', 'e', 'worktree-wf_44d224c3-b5c-2', WT + 'review-m4w2-e-writes', SP + 'rc-m4w2-e-units',
  REP + 'wave-2-review-e-writes-and-wave-1-faults.md and ' + REP + 'wave-2-review-e-reads-and-cell-age.md (the two first reviews), and the two reports of the corrections ' + REP + 'wave-2-correction-report-e1-units-and-cells.md and ' + REP + 'wave-2-correction-report-e2-level-editor.md (trust none of their claims)', 'the constant E1') + `
YOUR LENS: the FIRST round of corrections of E (the constant E1 of the brief: deleteCell in the layer and the repository, the typed exception of a row that is gone, the dates on the home screen, the added tests, the wall, the small refusals), as it stands at the final commit. The first round ended at ${args.e1}. Another reviewer reads the second round (the editor of the levels, the edit of a level in the layer and the seeding): do not repeat that. The probes of the first reviews: ${OLD}rv-m4w2-e-writes (faults.py with the faults R8 to E25, probes/zz_writes_probe_test.dart, probes/wall/probe_*.dart) and ${OLD}rv-m4w2-e-reads (probes/reads_probe_test.dart, probes/cost_probe_test.dart, faults.py with the faults A to N).

deleteCell is a new write of the layer, on a schema that is closed: it is the part to attack hardest.
1. deleteCell, on a real file database, through the layer and through the repository: a cell with no value is deleted and its notification memory with it; refused, with the file byte for byte unchanged, while a value of a run in progress, of a completed run, of an aborted run points to it, and while a checklist is in progress on its unit with no value on that cell. Then try to break a closed run with it: every table that references a cell (read schema.drift), the copies of the cells that a run holds, the hash of each closed run before and after a deletion on its unit (verifyClosedRunHashes), the raw SQL that the method runs against the triggers. A mistaken change of cell undone (delete the new cell, clear the removal of the old one): is the unit exactly as before, the overlap rule (D41 (b)) and "one installed cell per position" included? A cell deleted while it is the only cell of its position; a cell of an archived unit; the change signal. Did the schema, the kept schemas, the fingerprints or the two kept files move (git diff of those paths from main: nothing)? Is the pinned list of the interface changed only by the new method?
2. The row that is gone: every write of the two repositories on an id that does not exist gives the typed exception and writes nothing; no StateError is left on a path that a screen can reach (search, then try each method); what the reads give.
3. The dates on the home screen (CellToday): equal to those of the screen of the cell and to ageLimitDates called directly with the cell types as they apply now and the options of the unit, on the shipped files, after an edit of a level and after a reseed that sets it aside (the adopted test, and your own run of PROBE 1).
4. The faults of the two first reviews, all of them, again: each still fails a test, and the seven that passed every test (A, B, D, E, F of READS; E25 outside the R9 test; E21) now fail one. Faults E09, E10, M and C are left as they are by decision D45 (l). Six more one-line faults in the lines of deleteCell and of the row that is gone.
5. The wall: probes b and c now fail the source test; then find another way for a file under lib/ui to reach lib/data/db that the test and the analysis both miss (an export chain through a file of lib/data/repositories or lib/startup, a "part", a deferred import, a library prefix).
6. The comments of the interface and database.md against the code: each sentence that this round added.
7. A point that the second implementer reports and did not correct: the implementations DatabaseUnitsRepository and the one of DiverSettingsRepository keep PUBLIC fields (the database, the shipped content), and a file under lib/ui may import the files that declare them. Prove or refute by a probe under lib/ui of your scratch copy: can a screen reach a write of the layer through a cast of what DiverData.units() or DiverData.diverSettings() gives, with the analysis and the wall test both passing? Say exactly what a last small round must change (the fields private, the wall test extended as it was for the editor), and whether CatalogueRepository, RunStarter, RunCloser or CurrentCellTypes open the same way.
`

const E_EDITOR = COMMON('E, the repositories that the screens read and write', 'e0', 'e', 'worktree-wf_44d224c3-b5c-2', WT + 'review-m4w2-e-reads', SP + 'rc-m4w2-e-editor',
  REP + 'wave-2-review-e-writes-and-wave-1-faults.md and ' + REP + 'wave-2-review-e-reads-and-cell-age.md (the two first reviews), section 1.3 and section 4.2 of ' + REP + 'wave-3-map-h-settings-and-level-editor.md (what the editor screen needs), and the two reports of the corrections ' + REP + 'wave-2-correction-report-e1-units-and-cells.md and ' + REP + 'wave-2-correction-report-e2-level-editor.md (trust none of their claims)', 'the function E2') + `
YOUR LENS: the SECOND round of corrections of E (the function E2 of the brief: the editor of the levels as an interface that holds no layer, one refusal type, the change signal, the whole count, the bound of a part, the order, and D44 (l): a level whose cell type the sheet left undecided), which is "GIT_OPTIONAL_LOCKS=0 git diff ${args.e1} ${args.e}". Another reviewer reads the first round (deleteCell, the units and the cells): do not repeat that. The probes of the first reviews: ${OLD}rv-m4w2-e-writes (probes/wall/probe_a_editor_database.dart and probe_d_diverdata.dart; faults.py with F10, F12, F5) and ${OLD}rv-m4w2-e-reads (probes/reads_probe_test.dart). The probes of the review of the corrections of wave 1 on the edit of a level may still be on this machine: ${OLD}rc-m4w1-a-edits (if it is gone, write your own from docs/step-7/reviews/m4/correction-review-a-edits-and-overlap.md).

Correction 6 changes what a NEW RUN FREEZES, so what a diver is judged with: it is the part to attack hardest. Read docs/step-7/seeding.md whole, lib/data/seeding/frozen_copies.dart and editLevel of the layer as they stand.
1. D44 (l), through the seeding of the application, on files of yours: the diver edits the number of a level whose cell type is decided; the sheet then leaves the cell type of that level undecided and the application is seeded again; then the sheet goes back. After each step: what a new run freezes (decode it from the run's own row), what the cell types "as they apply now" hold, what the editor shows (shipped value, the diver's number, applied or set aside, editable or not), whether a new edit is refused by the editor AND by the layer, and whether a run that was in progress keeps its copy byte for byte. Find a sequence after which a diver is judged with a number at a place where the sheet has decided nothing, and one after which an edit that should apply is silently lost. Every other case of D41 (d) (the level word, the side, the edge, the unit, the level undecided, moved, removed) still behaves as the review of wave 1 found. The two kept files: every hash still verifies, and nothing of the schema, the kept schemas or the fingerprints moved.
2. The editor holds no layer: probes a and d no longer compile or fail the source test; then find another way from the interface to a LocalDatabase or to the ShippedContent (a getter, a type exported by level_editor.dart, the implementation class imported directly by a file under lib/ui: does the wall test refuse that import, or can a screen build the implementation itself?). A fake of the interface can be written with public constructors only: write one in your scratch copy for the screen of section 4.2 of the map and say what was missing.
3. One refusal type: each refusal of the editor (not shipped, not decided, not a whole count, not storable, a level that is gone) reaches the caller as the typed exception of the repositories, with nothing written; level_editor.dart exports no refusal of the layer; the mapping is an exhaustive switch.
4. The whole count: the editor and the rules call ONE function (make it differ in a copy: does a test fail?); 12.5 months refused, 12 and 12.0: what the rules do and what the editor does; no unit and no number written in the editor (search lib/data/repositories for digits and unit words); the lint of lib/rules unchanged; rules.md.
5. The bound of a part: read from the shipped file, never a number in the code (change the number in a copy of the generated file: the read follows); what it gives while the bound or its edge is not decided. The order of the levels: a file whose identifiers are in another order. The change signal: an edit, a reset, and a write that fails (which announces nothing).
6. At least eight one-line faults in the lines that this round changed (the editor, editApplies, editLevel): which test fails, or none. F10, F12 and F5 again.
`

const F = COMMON('F, the logic of the scheduler of the cell reminders', 'f0', 'f', 'worktree-wf_44d224c3-b5c-3', WT + 'review-m4w2-f-code', SP + 'rc-m4w2-f',
  REP + 'wave-2-review-f-scheduler.md and ' + REP + 'wave-2-check-f-reminder-days.md (the two first reviews), and the report of the corrections ' + REP + 'wave-2-correction-report-f-reminder-scheduler.md (trust none of its claims)', 'the constant F') + `
YOUR LENS: the whole correction round of task F; you are its only reviewer. The probes of the first reviews: ${OLD}rv-m4w2-f-code (probes/zz_review_product_test.dart, probes/zz_review_faults_test.dart with F1 to F3, mutate.py with 28 faults, product.out and mutate.out as they printed before) and ${OLD}rv-m4w2-f-days (probes/expected_days.py, days_probe_test.dart, cells.json, compare.py, faults.sh).

1. Correction 1 (D45 (m)) changes when a diver is notified: a reminder whose moment has passed, with its alarm still listed, is now shown at once under the same number. Run the product probe whole again (1680 cases, five modes): mode plain and mode deadAlarm at 0 failures; for the three other modes say, case by case, whether what is left is one of the two sequences that D45 (p) accepts and the document now describes, or something else. Then look for what the correction can break: a reminder shown twice (the alarm rings between the reading of the pending list and the cancel inside show(): read the adapter's show() and the plugin's source in the pub cache, and say what the diver gets); a reminder shown at 08:59 of its day; a reminder shown on or after the day of the limit; "shown" recorded when show() said "not allowed". Is anything still "left to the phone", and if so is the case proven?
2. Corrections 2 and 3: probes F1, F2 and F3 (F3 adapted to deleteUnit(unitId, delete)) pass; then try the new methods: a deletion that throws (nothing cancelled, no row changed, the same exception out); a deletion kept (pending and shown numbers cancelled, the rows gone with the cell); a pass queued behind the lock while a deletion runs; deleteCell of a cell with a reminder in the shade; an error of schedule() or show() in every branch of a pass that remembers a row first (ScheduleNew, ShowNow, ScheduleAgain): does the next pass ever record "shown" for a reminder that was never shown?
3. The days must not have moved: the comparison of the domain check, run by you (expected_days.py, days_probe_test.dart, compare.py: 953 comparisons, 0 differences before), and its 13 faults (faults.sh). If the author changed an expectation of a walk, check that D40 (l) says so.
4. The 28 faults of mutate.py again (M2 and M23 now fail a test), and six more in the lines that this round changed. The test of the imports refuses the reviewer's conditional import. The names of requirements: CHK-46 on the invented file says its part; nothing else moved ("python3 -I tools/gate.py M4").
5. docs/step-7/cell-reminders.md against the code, sentence by sentence, for the sections that this round changed (2, 3, 4, 5, 6.1, 6.5), and "The API that the next waves use" of the report against the signatures in the code.
6. The diff touches only lib/reminders/**, test/reminders/**, docs/step-7/cell-reminders.md and test/platform/notifications/notifications_test.dart (plus what the merges of main brought). No word that a diver reads.
`

phase('Review')
const [d, eUnits, eEditor, f] = await parallel([
  () => agent(D, { label: 'reviewer: D corrected, the settings of the shell', phase: 'Review', agentType: 'reviewer' }),
  () => agent(E_UNITS, { label: 'reviewer: E corrected, the units and the cells, deleteCell', phase: 'Review', agentType: 'reviewer' }),
  () => agent(E_EDITOR, { label: 'reviewer: E corrected, the editor of the levels and what a run freezes', phase: 'Review', agentType: 'reviewer' }),
  () => agent(F, { label: 'reviewer: F corrected, the scheduler of the cell reminders', phase: 'Review', agentType: 'reviewer' }),
])
return { d, eUnits, eEditor, f }
