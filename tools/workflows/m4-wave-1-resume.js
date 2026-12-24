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
  name: 'm4-wave-1-resume',
  description: 'Milestone M4, first wave, after the crash of 2026-12-06: three implementers continue in the three existing worktrees, from the work that the interrupted ones left on disk',
  phases: [
    { title: 'Continue', detail: 'three implementers, each in the worktree of the task it continues, each runs tools/check.sh' },
  ],
}

// The first wave (tools/workflows/m4-wave-1.js, run wf_e397a7dc-305) was stopped by a crash of VS Code
// about 31 minutes after its start. Its three agents left work on disk and no report. The resume of the
// Workflow tool would start the three tasks again in NEW worktrees and ignore that work: this script
// sends an implementer back into each EXISTING worktree instead (no isolation: the persona's first
// check passes there because the main session merged main into each branch before the launch).

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const WT = ROOT + '/.claude/worktrees/'
const SP = '/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/d29a6742-d9e0-4921-9cc8-e204baf9f534/scratchpad/'
const RECORDS = '/home/arnaud/.claude/projects/-home-arnaud-Code-universal-ccr-checklist/d29a6742-d9e0-4921-9cc8-e204baf9f534/subagents/workflows/wf_e397a7dc-305/'
const SNAP = WT + 'crash-2026-12-06/'

const COMMON = (letter, constName, worktree, branch, scratch, record, left) => `You are called as the implementer of this project, to CONTINUE task ${letter} of the first wave of milestone M4, "Units, cells, settings". Another implementer started this task on 2026-12-06 and was stopped by a crash of the editor about 31 minutes later, in the middle of its work: it wrote no report. You finish its task.

YOUR TASK IS WRITTEN IN A FILE: ${ROOT}/tools/workflows/m4-wave-1.js (a file of the main checkout: read only). Read it whole: the constant COMMON holds the rules of every task of the wave, and the constant ${constName} holds task ${letter}: its files, what to read first, what to build, and the final report. Every word of them holds for you, with these differences:
- You are NOT given a new worktree. Work in the existing worktree of the task: ${worktree} (branch ${branch}; the main session has merged main into that branch, so your first check passes there). Run every command from that folder.
- Your scratch folder is the one of your predecessor: ${scratch} (it holds its logs and its copies; you may use and change what is there). Never write or delete anything else under /tmp, and never write in the main checkout.
- DO NOT CALL THE "advisor" TOOL, at any moment.

WHAT YOUR PREDECESSOR LEFT. ${left}
Its whole record is the file ${record} (one JSON object per line; large: do not read it whole). To see what it had done and what it was about to do, read with python3 the texts and the tool calls of its last sixty records, and the texts of its "TodoWrite"-like notes if any; trust the files on disk over its words.
A copy of the uncommitted work of tasks A and B, as they were just after the crash, is kept in ${SNAP} (task-1.patch and task-1-untracked.tar for A; task-2.patch and task-2-untracked.tar for B): read only, there in case a file of the worktree is damaged.

HOW TO CONTINUE. First look, change nothing: "git status --short", "git diff --stat", "git log --oneline -5". A file may have been cut in the middle of an edit: run the analysis and the tests of your files before you trust any of them ("flutter pub get" first; the generated code of the database and the checklist files may be missing or stale: tools/check.sh regenerates them, and its steps "the database" and the generator can be run alone). Then go through the task item by item: for each, say whether it is done, half done or not started, from the files; finish what is missing; do NOT rewrite what is already right. Commit as soon as a part stands (new commits only), so that a second interruption loses less. Finish with tools/check.sh at exit 0 and the full final report that the task asks for, which must also say, item by item, what you found done and what you did.
`

const A = COMMON('A, the data layer and schema version 2', 'A', WT + 'wf_e397a7dc-305-1', 'worktree-wf_e397a7dc-305-1', SP + 'm4-a', RECORDS + 'agent-add372604ce22b001.jsonl',
  'Nothing is committed. Uncommitted: 12 files changed (lib/data/db/app_database.dart, drift_local_database.dart, local_database.dart, schema.drift; lib/data/repositories/catalogue_repository.dart; lib/startup/application_data.dart; test/data/db/local_database_test.dart, test/data/immutability_test.dart, test/data/migration_test.dart, test/data/seeding/run_starter_test.dart and seeding_test.dart; tools/check.sh) and 2 new files (drift_schemas/app_database/drift_schema_v2.json, lib/data/repositories/level_editor.dart): about 1,500 lines. Its last acts: it had written the schema, the methods and the level editor, and was correcting tests of test/data/seeding/run_starter_test.dart after the change of editLevel. The kept file of schema version 2 (test/data/db/kept) does not exist yet. Take the most care with the migration from the kept file of version 1 and with the closing of version 2: nothing of it was run to the end.')

const B = COMMON('B, the rules that M4 calls', 'B', WT + 'wf_e397a7dc-305-2', 'worktree-wf_e397a7dc-305-2', SP + 'm4-b', RECORDS + 'agent-a3f2a0b6be9171b87.jsonl',
  'Nothing is committed. Uncommitted: 9 files changed (docs/step-7/rules.md; lib/rules/calendar.dart, cell_age.dart, durations.dart, events.dart, judge_run.dart; test/rules/data_drives_warning_test.dart, r11_durations_test.dart, shipped_levels_test.dart) and 1 new file (test/rules/support/age_dates.dart, which it was writing when it stopped: it may be cut short): about 600 lines. It had written the function of the dates of the age limits (it calls it ageLimitDates, rule R13 of rules.md) and was on the points left by the review of the gate of M3. test/cells/warning_dates_test.dart, the test that the gate of M4 names, is not written. Its scratch folder holds the outputs of the probes on unchanged main (base, OUT-base, run_probes.sh, cmp.py).')

const C = COMMON('C, the notification plumbing', 'C', WT + 'wf_e397a7dc-305-3', 'worktree-wf_e397a7dc-305-3', SP + 'm4-c', RECORDS + 'agent-a03f21b7d56f99101.jsonl',
  'One commit, 281f5e2 "M4, task C: the notification plumbing" (12 files: pubspec.yaml, pubspec.lock, android/app/build.gradle.kts, the manifest, android/app/src/main/res/raw/keep.xml, lib/platform/notifications/notifications.dart, fake_notifications.dart and plugin_notifications.dart, test/platform/notifications/notifications_test.dart, integration_test/cell_notification_test.dart, and two generated files under linux/flutter), and a clean tree. It had built the release and the debug packages (its scratch folder holds build-release.log, build-debug.log, check-1.log, check-2.log, faults.py, faults.log, a folder pubdev with what it read of the packages) and was running its faults when it stopped. So the code may be complete: what is surely missing is the evidence and the report. Do NOT build the packages again if the built files and their logs are still there and match the commit (say how you checked); run "aapt2 dump permissions" on them. Check that tools/check.sh exits 0 on the commit, finish the faults, and write the full report: the facts on the three packages (item 1), the two lists of permissions with the package that brings each, the line that tools/coverage-exclusions.txt needs if any, and the exact steps of the two-phase probe of the restart for the device-tester (item 6).')

const SCHEMA = {
  type: 'object',
  properties: {
    worktree_path: { type: 'string' },
    branch: { type: 'string' },
    end_commit: { type: 'string' },
    check_exit_code: { type: 'integer' },
    gate_m4_line: { type: 'string' },
    stopped_on: { type: 'string', description: 'empty when nothing stopped the task' },
    report: { type: 'string', description: 'the whole final report, in markdown' },
  },
  required: ['worktree_path', 'branch', 'end_commit', 'check_exit_code', 'report'],
}

phase('Continue')
const [a, b, c] = await parallel([
  () => agent(A, { label: 'implementer A (continued): M4, the data layer and schema version 2', phase: 'Continue', agentType: 'implementer', schema: SCHEMA }),
  () => agent(B, { label: 'implementer B (continued): M4, the rules that M4 calls', phase: 'Continue', agentType: 'implementer', schema: SCHEMA }),
  () => agent(C, { label: 'implementer C (continued): M4, the notification plumbing', phase: 'Continue', agentType: 'implementer', schema: SCHEMA }),
])
return { a, b, c }
