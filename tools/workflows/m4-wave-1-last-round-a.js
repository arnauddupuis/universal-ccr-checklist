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
  name: 'm4-wave-1-last-round-a',
  description: 'Milestone M4, first wave, the last small round on the data layer before its merge: one implementer back in the worktree of branch A (five assertions, a few tests, one refusal, two texts)',
  phases: [
    { title: 'Correct', detail: 'one implementer in the existing worktree of branch A; it runs tools/check.sh' },
  ],
}

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const WT = ROOT + '/.claude/worktrees/wf_e397a7dc-305-1'
const REP = ROOT + '/docs/step-7/reviews/m4/'
const SCRATCH = '/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/d29a6742-d9e0-4921-9cc8-e204baf9f534/scratchpad/m4-a'
const RV = '/tmp/claude-1000/s/255942815893/scratchpad/'

const PROMPT = `You are called as the implementer of this project, for the LAST SMALL ROUND of task A (the data layer and schema version 2) of the first wave of milestone M4, "Units, cells, settings". The task and its correction round were written by other implementers and read twice by reviewers that did not write them. The second reviewers ask for one correction before the merge and name a few tests that are missing. You do what is listed below, as the main session decided it, and nothing else. This round is meant to be short.

WHERE YOU WORK. You are NOT given a new worktree. Work in the existing worktree of the task: ${WT} (branch worktree-wf_e397a7dc-305-1, at 5bed87e, a clean tree; main is an ancestor of it, so your first check passes there). Run every command from that folder. New commits only: never amend, never a merge, never a push. Commit as soon as a correction stands.

DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: it runs on another model and Arnaud has asked that sub-agents never use it. Decide by yourself and report.

YOUR SCRATCH FOLDER: ${SCRATCH} (it holds the logs and the copy of the earlier authors; you may use and change what is there). Never write or delete anything else under /tmp, and never write in the main checkout ${ROOT}. /tmp is a memory disk with a quota: keep at most one copy of the project in your scratch folder, and delete its build and .dart_tool folders when you have finished.

READ FIRST, all in the MAIN checkout (read only; your worktree does not hold them):
- the two reviews of the correction round: ${REP}correction-review-a-edits-and-overlap.md (called EDITS below) and ${REP}correction-review-a-migration-and-schema.md (called SCHEMA below);
- DECISIONS D41 AND D42 of ${ROOT}/docs/step-7/decisions.md (the last two rows of its table). D42 is what the main session decided on the findings of these two reviews: it is your specification for this round. D40, D41 and D42 are choices of the main session, not requirements, and not for you to reopen; if one cannot be done as written, stop on that point and report;
- the rules of the task still hold: the constant COMMON of ${ROOT}/tools/workflows/m4-wave-1.js (nothing from memory, a test names a requirement only beside its sentence, "present behaviour, not decided" for what rests on an open question, Arnaud is asked nothing about engineering or presentation).
The probes of the second reviewers are on this machine, read only: ${RV}rc-m4w1-a-edits (proj/test/probe/, faults/) and ${RV}rc-m4w1-a-layer.

YOUR FILES: those of task A (lib/data/db/**, lib/data/seeding/**, lib/startup/application_data.dart, their tests under test/data/**, docs/step-7/database.md, docs/step-7/seeding.md). Not yours: lib/rules/**, lib/platform/**, pubspec.*, android/**, lib/ui/**, lib/app.dart, lib/l10n/**, tools/**.

SCHEMA VERSION 2 IS CLOSED. Nothing of this round changes schema.drift, the kept schema of version 2, its fingerprint, the generated steps, or either kept file (test/data/db/kept/closed_runs_v1.sqlite and closed_runs_v2.sqlite). If one of the points below seems to need it, stop on that point and report. The only change under lib/ that changes what the code does is point 2; the others under lib/ are comments.

THE POINTS.
1. (EDITS M1; D41 (c), D42 (c)) The five assertions that fix "the new cell on the day of a change" outside the R8 test: test/data/db/units_cells_settings_test.dart, in the CELL-19 test (about line 582) and in the D41 (b) group (about lines 824, 861, 882), and test/data/schema_version_2_test.dart (about line 234). Each asserts on the day before and on the day after the change, and no longer on the day itself. Then search the tests of test/data/** for any other assertion of cellsInstalledAt, or of what follows from it, on the day of a change outside the test named "present behaviour, not decided (R8)", and treat it the same way; say in your report how you searched and what you found. Proof: in a copy in your scratch folder, make cellsInstalledAt give the OLD cell on the day of a change, and show that the only tests that fail are the ones named for R8 (list them); if another test fails, it still fixes the behaviour and you correct it.
2. (SCHEMA S2; D42 (a)) deleteUnit on a unit that has a checklist in progress refuses with the refusal of a run in progress, whatever its other checklists (today a unit with a closed checklist AND one in progress gives the refusal that advises to archive, and archiving is refused while a checklist is in progress). A test of the mixed case, which fails without the change (the reviewer's fault F7: say what it printed). The comment of deleteUnit and database.md say it.
3. (EDITS S3; D42 (b)) Present behaviour, not decided, tied to question R2: a cell without an installation date is not compared by the overlap rule and counts as installed at every date before its removal, so two cells can stand at one position on one date (the reviewer's probe O2: an undated cell removed on 2026-01-01, then addCell with an installation on 2025-01-01 is accepted, and cellsInstalledAt(2025-06-01) gives both). The table of decisions of database.md and the comment of cellsInstalledAt say it (the comment speaks today of files of version 1 only), and say that M5 settles it before it maps the positions of a past checklist to cells. One test, named "present behaviour, not decided (R2)" in the way the existing R2 test is named, holds the sequence of the probe. Change no behaviour.
4. (EDITS S4) The listener test of the change signal also covers saveRunDateTime, saveStepState, saveStepTimer and recordWarning: each announces the unit of its run. Proof: the reviewer's faults S2, S3, S4 and S6 (each made to announce without its unit) now each fail a test.
5. (EDITS S2) One test for each of the three faults that passed every test: F10 (a new edit of a level that the sheet moved is written at the shipped place and applies), F12 (diversNumber of a level the diver never edited: say what it gives and hold it), F5 (sameButTheNumbers and the edge of a tolerance: no shipped level is a tolerance today, so build the two values in the test). Each fault fails its test.
6. (SCHEMA S1) migration_test.dart: the case of the reviewer's probe, a migration that would break a row of a table that ALREADY held a row pointing to nothing before the migration must still be stopped (the reviewer's fault F6, the "already broken" set keyed by table only, passes every test today). The test fails with F6.
7. (SCHEMA remark 1) Two texts that cite drift wrongly, corrected from the source of the drift package itself as it is in the pub cache of this machine (read it; cite the file and the lines you read; nothing from memory): point 3 of "Adding a schema version" in database.md (the reviewer reads lib/internal/versioned_schema.dart, lines 110 to 118, and finds no "persistentSchemaVersion" there), and the doc comment of "migration" in lib/data/db/app_database.dart (about lines 72 to 78), which still says that drift writes the version "only after the migration, outside it".
NOT IN THIS ROUND (do not do them): anything about who may call editLevel (D42 (d), wave 2); changeCell on an archived unit (D42 (e)); a repository of units and cells; any new method of the interface.

FOR EACH POINT WITH A TEST: make the fault in the copy in your scratch folder and say what the test printed. tools/check.sh must exit 0 on your last commit, with a clean tree, before you report.

Final report: tools/check.sh (last lines, exit code); the line of "python3 -I tools/gate.py M4"; the commit you started from and the commit you ended on; git status --short; the output of "git diff --stat 5bed87e..HEAD"; then EACH NUMBERED POINT above, one by one: done (commit, test, what the fault printed), or not done and why; "Decisions taken"; what changed for the next wave; "What I did not do"; "Questions for Arnaud" (a diving question only, or "none").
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
const a = await agent(PROMPT, { label: 'implementer A (last round): five assertions, tests, one refusal', phase: 'Correct', agentType: 'implementer', schema: SCHEMA })
return { a }
