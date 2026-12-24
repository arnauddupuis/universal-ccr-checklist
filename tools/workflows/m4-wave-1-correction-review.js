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
  name: 'm4-wave-1-correction-review',
  description: 'Milestone M4, first wave: four reviewers run the probes of the first reviews again on the corrected commits of the three branches, each in its own detached checkout',
  phases: [
    { title: 'Review', detail: 'four reviewers that wrote neither the code nor its corrections, all on Opus 5.5' },
  ],
}

// args: { base: main, a0/b0/c0: the commits that the first reviews read, a/b/c: the corrected commits }
// The main session makes the four detached checkouts before the launch and saves the three correction
// reports in docs/step-7/reviews/m4/.

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const WT = ROOT + '/.claude/worktrees/'
const REP = ROOT + '/docs/step-7/reviews/m4/'
const SP = '/tmp/claude-1000/s/255942815893/scratchpad/'
const OLD = '/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/d29a6742-d9e0-4921-9cc8-e204baf9f534/scratchpad/'

const COMMON = (task, before, commit, branch, checkout, scratch, files) => `You are called as the reviewer of this project.

Milestone: M4, "Units, cells, settings" (docs/step-5/plan.md, "Milestones", row M4; its gate is the row M4 of docs/step-7/gates.md). You read the CORRECTION ROUND of task ${task} of its first wave. The task was reviewed at commit ${args[before]}; the main session decided what to do with each finding (decision D41 of ${ROOT}/docs/step-7/decisions.md, read in the MAIN checkout: your checkout does not hold it), and an implementer corrected. You say, for each correction, whether it is closed, and what the corrections broke. If your verdict is "merge", this branch goes to main.

Commit to read: ${args[commit]} (branch ${branch}; the corrections are "GIT_OPTIONAL_LOCKS=0 git diff ${args[before]} ${args[commit]}"; the whole task is the diff from main at ${args.base}). Your checkout, a detached checkout of that commit made for you alone: ${checkout}. A new checkout has no packages and no generated files: run tools/check.sh in it once, first (some minutes); report its last lines, its exit code, and git status --short before and after.

DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: it runs on another model and Arnaud has asked that sub-agents never use it. Decide by yourself and report.

YOUR SCRATCH FOLDER, yours alone: ${scratch} (create it). Every copy, probe and output goes there. Never write or delete anything else under /tmp, nothing in the checkout beyond what tools/check.sh generates, nothing in the main checkout. /tmp is a memory disk with a quota that the first reviewers filled: keep at most one copy of the project, and delete its build and .dart_tool folders when you have finished.

READ, in the main checkout (read only): ${files}; the brief of the corrections, ${ROOT}/tools/workflows/m4-wave-1-corrections.js (the constant COMMON and the constant of your task: its numbered corrections are your list); decisions D40 and D41.

Rules that your instructions may not hold yet:
- Arnaud, the domain expert, has asked for fewer questions (decision D20). A point of engineering or of presentation is a finding with the correction you recommend, never a question for him. Only a diving question that no file answers goes under "Questions for Arnaud". Nothing from memory: a domain value is compared with REQUIREMENTS.md, quoted with its line.
- D40 and D41 are choices of the main session, not requirements. A place where the code departs from them is a finding; a place where one of them contradicts REQUIREMENTS.md or cannot hold is a finding too, said as such.
- The first reviewers left their probes on this machine. RUN THEM AGAIN on this commit (copy what you need into your scratch folder and adapt it to a changed API): a correction is "closed" only when the probe that proved the finding now prints the right thing AND a fault made in a copy makes a test of the repository fail. A correction reported "done" that a probe still breaks is the finding that matters most.
- Your report: for each numbered correction, "closed" or "not closed" with the evidence; then the findings, in three groups: "Must be corrected before the merge", "Should be corrected, can come later" (say where), "Remarks"; then one line: your verdict, "merge" or "do not merge yet". Keep it as short as the findings allow.
`

const LAYER = COMMON('A, the data layer and schema version 2', 'a0', 'a', 'worktree-wf_e397a7dc-305-1', WT + 'review-m4w1c-a-layer', SP + 'rc-m4w1-a-layer',
  REP + 'review-a-migration-and-methods.md (the first review of your lens), ' + REP + 'review-a-what-comes-next.md, and the report of the corrections ' + REP + 'correction-report-a-data-layer.md (trust none of its claims)') + `
YOUR LENS: schema version 2 as it is CLOSED by this commit, the migration, and the corrections 1, 2, 6, 7, 8 and 10 of the brief. Another reviewer reads the corrections 3, 4, 5 and 9 (the edit of a level against the shipped level and the seeding, the cells that overlap, the change signal): do not repeat that. The probes of the first review of this lens: ${SP}rv-m4w1-a-layer (py/, out/, proj/, proj2/); the older attacks: /tmp/claude-1000/rv-m2w2b-db, /tmp/claude-1000/rc-m2w2a-db, /tmp/claude-1000/rev-m2w1-dba.

1. The corrections of your lens, one by one, with their probes: the file of version 1 with a row that points to nothing now migrates with nothing changed, and a migration that itself leaves such a row is still refused (make one in a copy); the two calls that changed the cell of a position under a checklist in progress (probe P1) are refused, each alone and together, and what the documents now say is what the code does; the range of the notification numbers; the refusals that a screen can explain; the version written inside the transaction (the fault C7 now fails a test).
2. Version 2 was changed again in this round (the author lists every line) and its kept file written again: this commit closes it for good. Do the whole closing again, as the first review did: the kept file of version 1 byte for byte that of main; the kept file of version 2 written again on request in a copy with the same bytes, with values that are not defaults in every new column and table, any column added in this round among them; the schema of a migrated file against a created one; the fingerprint refuses a file whose schema is not the kept one; tools/check.sh fails on a schema that changes now without a version 3. Then the eight files of version 1 of the first review, migrated again: every row of version 1 unchanged, every hash verifies.
3. The raw attacks of the first review on a migrated file and on a created one, in the four modes, again: nothing that held may have stopped holding, and any trigger or constraint that this round added or changed is attacked too.
4. What the corrections may have broken: the pinned list of the methods of the interface; "nothing outside lib/data/db imports drift"; the hash form and its pinned bytes; the test of the run tables; no file of tasks B and C touched. Make at least six one-line faults in the code that this round changed: which test fails, or none.
`

const EDITS = COMMON('A, the data layer and schema version 2', 'a0', 'a', 'worktree-wf_e397a7dc-305-1', WT + 'review-m4w1c-a-edits', SP + 'rc-m4w1-a-edits',
  REP + 'review-a-what-comes-next.md (the first review of your lens), ' + REP + 'review-a-migration-and-methods.md, and the report of the corrections ' + REP + 'correction-report-a-data-layer.md (trust none of its claims)') + `
YOUR LENS: the corrections 3, 4, 5 and 9 of the brief: the edit of a level against the SHIPPED level, in the layer, in the editor and in the seeding (D41 (d)); two cells of one position that never overlap in time (D41 (b)); what is named "not decided" (D41 (c)); the change signal. Another reviewer reads the migration, the closing of version 2 and the other corrections: do not repeat that. The probes of the first review of this lens: ${SP}rv-m4w1-a-next/probe (layer_probe_test.dart with P1 to P10, api_probe_test.dart); those of the other first review: ${SP}rv-m4w1-a-layer (its probe P2).

Correction 3 changes what a run freezes, so what a diver is judged with: it is the part to attack hardest. Read docs/step-7/seeding.md whole and lib/data/seeding/** as they stand.

1. The edit of a level, on files of yours, through the seeding of the application: the diver edits the number of a level; then the sheet changes, one thing at a time, and the application is seeded again: the level word; the side; the edge; the unit; the number alone (the edit must still apply: the diver's number wins over a new shipped number, as before); the level left undecided; the level moved to another cell type; the level removed; then the sheet back to what it was. After each: what a new run freezes (decode it from the run's own row), what the cell types file "as it applies now" holds, what the editor can show (the shipped value, the diver's number, applied or set aside), whether a new edit is accepted or refused, and whether a run that was in progress keeps its copy byte for byte. Find a sequence after which a diver is judged with a level word, a side, an edge or a unit that the sheet does not have, or with a number where the sheet has decided nothing; and one after which an edit that should apply is silently lost. The probes P9 and P10 of the first review, again.
2. Where the set-aside state lives: if a column was added to version 2 for it, is it held by a constraint, written by the migration for an edited level of a file of version 1, and in the kept file of version 2 with a value that is not a default? Does the hash of a closed run see what it must (a run closed while an edit was set aside)?
3. The cells that overlap: the two sequences of the first reviews (P2 of one, P1 of the other) are refused with a refusal that a screen can explain; the day of a change belongs to both cells; a cell without an installation date is not compared; a file that already holds an overlap opens, reads, and each cell can be corrected or removed (find a correction that should be allowed and is refused, and one that makes an overlap worse and is accepted); every write that sets a date goes through the check (list them from the interface and try each); the refusal comes before any write (the file is unchanged after it).
4. What is not decided is named so: the day of a change (question R8), a cell without an installation date (question R2); no test, comment or document presents either as decided.
5. The change signal: every write of a run announces the unit; a listener can read the committed row when the signal arrives; a failed write announces nothing; the writes that the first review found untested are tested (make each stop announcing in a copy: which test fails).
6. Make at least six one-line faults in the code of the seeding and of the editor that this round changed: which test fails, or none.
`

const RULES = COMMON('B, the rules that M4 calls', 'b0', 'b', 'worktree-wf_e397a7dc-305-2', WT + 'review-m4w1c-b-rules', SP + 'rc-m4w1-b-rules',
  REP + 'review-b-rules.md and ' + REP + 'check-b-warning-dates.md (the two first reviews), and the report of the corrections ' + REP + 'correction-report-b-rules.md (trust none of its claims)') + `
YOUR LENS: the whole correction round of task B; you are its only reviewer. The probes of the first reviews: ${SP}rv-m4w1-b-rules (copy/test/review/walk_test.dart, answers_test.dart, gr11_absent_test.dart, faults.py and its lists of faults) and ${SP}rv-m4w1-b-dates (py/gen.py, extra.py, compare.py, r13.py, probe/zz_probe_dates_test.dart, cases_all.json).

1. Correction 1 changed the shape of what the function of the dates returns (D41 (h)). Adapt the walk of the first review to it and run it whole again (about 12 million days, 0 differences before): on every day, what judgeCellAge returns agrees with the dates, a day given as "not decided" included (on such a day the judgement must itself be undecided between the answers). Then answers_test.dart: for an open edge, the day the time before starts is given and is the day that EVERY answer gives; the day the limit is reached is not decided. Search again for a returned day that some answer of an open point would move, and for a day that every answer gives and that is not returned (an open edge with a limit of zero months; GR4 open; GR5 open; an edge open together with an edited number). Is the new shape one that the scheduler of D40 (l) and D41 (h) can use without guessing: what does it read to schedule, and can it mistake "not decided" for "no notification ever"?
2. Correction 2 (D41 (o)): on the real generated file, a solid state sensor without a manufacture date: the function of the dates says "not decided" with question Q2; judgeCellAge gives what it gave before (compare with the first domain check); the test is named "present behaviour, not decided (Q2, Q4)"; nothing presents Q2 or Q4 as decided.
3. Corrections 3 and 4: "python3 -I tools/gate.py M4" no longer counts CHK-19 from this branch, and the other seven requirements of the first review are still named beside their sentences word for word; the helper of the repository now compares every age key (make a fault in a copy in which the function of the dates drops one level: does the helper catch it now); the test of CHK-46 computes its expected day apart; rules.md section 1 and 2.9.
4. Nothing that was right may move, run by you on this commit: the recomputed cases of /tmp/claude-1000/rc-m3-code (0 differences); the probe on real values with Arnaud's 27 confirmed cells (${OLD}rv-j-corr/dom and ${OLD}rv-j-domain/copy/test/probe: the same output line for line); the comparison of the domain check (compare.py: 490 checks, 0 differ; adapt the reading of an entry to the new shape and say what you adapted); the fifteen faults of the first review in a copy of docs/content/cell-types.md still fail the gate test; table_sync still fails on a changed Result cell and on a changed expected value.
5. The eighteen one-line faults of the first review (faults.py), again, and six more in the lines that this round changed: which test fails, or none. The lint passes and the diff touches only lib/rules/**, test/rules/**, test/cells/** and docs/step-7/rules.md.
`

const NOTIF = COMMON('C, the notification plumbing', 'c0', 'c', 'worktree-wf_e397a7dc-305-3', WT + 'review-m4w1c-c-notif', SP + 'rc-m4w1-c-notif',
  REP + 'review-c-notifications.md (the first review) and the report of the corrections ' + REP + 'correction-report-c-notifications.md (trust none of its claims)') + `
YOUR LENS: the whole correction round of task C; you are its only reviewer. The probes of the first review: ${SP}rv-m4w1-c-notif (tools/faults.py and its copies). You build no Android package (the diff of this round must not touch pubspec.*, android/** or tools/**: check it; if it does, say so and stop on that point) and start no device.

1. The corrections, one by one. The fake and the fixture that plays the Android side now show nothing without the permission, and a notification that fires without it still leaves the pending list: compare each with the Java of the plugin in the pub cache (the receiver, showNotification), not with the author's words. The fixture gives a touch the payload of the notification in the shade: the fault A1 of the first review (show() without its payload) now fails a test; so does A2 (the minute dropped). show() returns whether it could show, alike on the fake and on the adapter: what does the adapter really know (does the plugin tell it, or does it ask the permission first, and can the two disagree between the question and the showing)? The time zone read at each scheduling. The importance of a channel as a value of ours, mapped by the adapter (each value against the plugin's enum; what happens on a phone where the channel already exists with another importance: Android keeps the first, so say what the interface promises). The range of the numbers and the probe number of the integration test. The test that only the adapter imports the three packages (add an import elsewhere in a copy: does it fail).
2. The fake against the adapter, behaviour by behaviour, again, since every later test of the scheduler runs on the fake: every difference that is left is a finding.
3. The thirteen faults of the first review (faults.py), again, and six more in the lines that this round changed: which test fails, or none.
4. The steps of the two-phase probe of the restart, as the correction report now gives them: read them as the device-tester that will run them tomorrow, command by command, against the code of the integration test at this commit (the defines it reads, what it prints, the number it uses, what it cancels) and against what "flutter test" does at its end on a device. Is anything in them still wrong or missing? Say which lines only a device can settle.
5. The integration test on the Linux target: not skipped, its name says what it does there, and tools/check.sh ran it.
`

phase('Review')
const [layer, edits, rules, notif] = await parallel([
  () => agent(LAYER, { label: 'reviewer: A corrected, the migration and schema version 2 closed', phase: 'Review', agentType: 'reviewer' }),
  () => agent(EDITS, { label: 'reviewer: A corrected, the edit of a level, the seeding, the cells that overlap', phase: 'Review', agentType: 'reviewer' }),
  () => agent(RULES, { label: 'reviewer: B corrected, the rules and the dates', phase: 'Review', agentType: 'reviewer' }),
  () => agent(NOTIF, { label: 'reviewer: C corrected, the notification plumbing', phase: 'Review', agentType: 'reviewer' }),
])
return { layer, edits, rules, notif }
