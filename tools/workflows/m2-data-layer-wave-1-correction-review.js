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
  name: 'm2-data-layer-wave-1-correction-review',
  description: 'Milestone M2, first wave: one reviewer per branch reads the correction round and runs the first reviewers\' probes again on the corrected commit',
  phases: [
    { title: 'Review the corrections', detail: 'one reviewer on the database branch, one on the checklist file format branch' },
  ],
}

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const REV = ROOT + '/docs/step-7/reviews/m2-wave-1/'

const COMMON = (commit, before, checkout, branch) => `You are called as the reviewer of this project.

Milestone: M2, "Data layer" (docs/step-5/plan.md, "Milestones"; docs/step-7/gates.md, row M2). You review the CORRECTION ROUND of one task of its first wave. The gate of M2 is not expected to be met by this wave (the generator from the content sheets, the repositories, the seeding, the hash of a run and the device timing are the second wave): do not report their absence.

Commit to review: ${commit} (branch ${branch}). The first reviewers read ${before}; the correction is "GIT_OPTIONAL_LOCKS=0 git diff ${before} ${commit}". Your checkout, a detached checkout of ${commit} made for you alone: ${checkout}. You may run tools/check.sh in it, once (it regenerates generated files, which git ignores); report its last lines, its exit code, and git status --short before and after.

Read, in the MAIN checkout (read only, never write there): ${REV}README.md (what the main session did with each finding of the first reviews: what was sent to this correction round, what was kept for later; a finding kept for later is NOT a finding of yours), the two first reviews and the author's correction report, named below. The brief of the correction round: ${ROOT}/tools/workflows/m2-data-layer-wave-1-corrections.js.

YOUR JOB, in this order:
1. For EVERY finding that was sent to the correction round, decide: closed, not closed, or closed with a new defect. A finding is closed when the probe of the first reviewer, run again on ${commit}, now fails to break the code, and a test of the repository would catch the fault if it came back. The first reviewers' probes are still on this machine, in the folders named below: copy what you need into a NEW folder of your own under /tmp/claude-1000/ and adapt it to the changed API (the correction report lists the API changes); never write in their folders nor in the checkout. Where a probe cannot be run again, say so and say what you did instead. Do not trust the author's "corrected": check each one.
2. Read the whole correction diff for NEW defects: a correction that broke something else, a new refusal that goes too far, a test that names a requirement without proving it, a domain value in the code (gate 2 of the plan), an open point presented as decided, a change to a check or to a shared file that the briefs did not allow.
3. Judge the decisions that the author took alone (its "Decisions taken"): for each, sound, or to change, with the reason.

Rules that your instructions may not hold yet:
- Arnaud, the domain expert, has asked for fewer questions (decision D20 of docs/step-7/decisions.md). A point of engineering or of presentation is a finding with the correction you recommend, never a question for him. Only a diving question that no file answers goes under "Questions for Arnaud".
- Your report starts with one table: finding (the review and its label), closed / not closed / new defect, the evidence in a few words (the command and what it printed). Then the findings in two groups only: "Blocks the merge" (a finding not closed, or a new defect in something a diver's record or safety rests on) and "Does not block the merge" (each with where it should go: the second wave, a later milestone, or nothing). Then your verdict in one line: merge, or correct first.
`

const DB = COMMON('f3c5f8d', '4f60c44', ROOT + '/.claude/worktrees/review-m2w1c-db', 'worktree-wf_99638254-8b2-1') + `
THE TASK: the database (lib/data/db, test/data, docs/step-7/database.md).
First reviews: ${REV}review-database-schema.md and ${REV}review-database-layer.md. The author's correction report: ${REV}correction-report-database.md.
The probes of the first reviewers: /tmp/claude-1000/rev-m2w1-dba (build.py builds a file from schema.drift; attack.py and a1.sql, a2.sql, a3.sql are the SQL attacks on a completed and an aborted run; dart/ holds the probes of the gate test) and /tmp/claude-1000/review-m2w1-db-b (edges_test.dart, proof_test.dart, and the mutations described in the layer review).

Points to look at hardest, because a diver's history rests on them:
- The upgrade procedure (schema review M1): lib/data/db/schema_upgrade.dart, the section "Adding a schema version" of database.md, and its tests in test/data/migration_test.dart. Does the test really rebuild the table runs through drift, on a file with closed runs, and compare every row of every run table? Take the procedure away piece by piece in a copy (foreign keys left on; the check of violated foreign keys removed; the triggers not recreated; the view not recreated) and say which test fails each time. Can upgradeSchema leave the connection with foreign keys OFF after an error (read the finally, and try an error in the middle)? Is the one exemption of the "no bypass" check really narrow: can the code of schema_upgrade.dart be called by anything but a migration, for example by a repository, to switch foreign keys off on the application's connection?
- The cascades were removed between the run tables: cancelling a run in progress now deletes its rows by statements. Can cancelRun delete anything of a completed or an aborted run (try it), and is it one transaction?
- The new triggers (a value's cell is of the unit of its run; a run starts on a checklist of the model of its unit; a run is never inserted closed; a run keeps its unit, its definition and its altered mark; the number of cells of a unit against its cells; the guard of recorded_warnings): run the SQL attacks again in the four modes (foreign keys on and off, recursive triggers on and off) and add attacks on the new triggers. Do any of them stop something legitimate that the plan needs: a run dated in the past whose cells are created on demand (REQUIREMENTS.md: "the cells are created on demand"), a scanned sheet under review (plan, P1 and P24), the import that replaces the whole file (no statement)?
- The mapping of errors (layer review M1, M2): can any failure still leave the interface as a drift or sqlite3 type, or be reported as the wrong kind?
- The vocabulary: database.md, "One vocabulary with the file format". The words must be exactly: info, warning, critical; low, high; checklist, reminder; shipped, created, imported; galvanic, solidState; printed, manual, requirements, arnaud, proposed, user; mV, V, bar, %, s, min, h, months, years.
`

const FORMAT = COMMON('12942cc', '06729ca', ROOT + '/.claude/worktrees/review-m2w1c-fmt', 'worktree-wf_99638254-8b2-2') + `
THE TASK: the checklist file format (lib/data/format, test/data/format, assets/format/universal-ccr-checklist-1.schema.json, docs/step-7/checklist-format.md).
First reviews: ${REV}review-format-says.md and ${REV}review-format-decoder.md. The author's correction report: ${REV}correction-report-format.md.
The probes of the first reviewers: /tmp/claude-1000/review-m2w1-fmt-d-probe (attack.dart, deep.dart, deep2.dart, the two fuzzers fuzz.dart and fuzz2.dart with insert.dart, holes.dart, paths.dart, rt.dart, rt2.dart, schema_diff.py with Python's jsonschema) and /tmp/claude-1000/review-fmt-c (probe.dart, probe2.dart, probe3.dart). Run with "dart --packages=<your checkout>/.dart_tool/package_config.json run <file>" after "flutter pub get" in your checkout.

The rule the main session gave the author for every NEW refusal: the shipped files are generated from the content sheets, so the decoder must accept everything that a sheet accepted by "python3 -I -B tools/content/sheet.py check" can say; a new refusal needs a check of docs/content/FORMAT.md or a line of tools/content/sheet.py behind it, except for what is not content (a file that would crash, hang or exhaust the decoder; a text that cannot be displayed safely; a model that the encoder cannot write back).

Points to look at hardest:
- Run both fuzzers again, whole, and the deep files (5000 and 100000 brackets, a decimal of a million digits, a 5 MB string in a key): nothing may throw, hang or take more than a second; every accepted file round-trips and is valid under the real JSON Schema validator (Python jsonschema).
- The author's table "THE RULE: each case, the check of the sheets, and the outcome": check every line against FORMAT.md and sheet.py. A case refused with no check behind it, and a case left accepted although a check of the sheets refuses it, are both findings. The author refuses worksheet rules that compare a column with itself or with a column of another unit although no check of the sheets does (its decision 1): can a sheet that sheet.py accepts today produce such a rule (look at docs/content/sidewinder.md, at tools/content/tests/fixtures/, and at the transcription of the FX CCR form in docs/step-1/templates/ for its two tables)? If yes it blocks the merge; if no, say so.
- Take the two draft sheets, docs/content/sidewinder.md and docs/content/app-texts.md: is there anything in them that the corrected decoder would now REFUSE once written in the format (the new refusals: characters, the length of a decimal, the depth, a header value with a limit, a formula without sources in a shipped file, a shipped file without sheet, the constructors)? Look for the real cases: a text with a character now refused, a header row with a limit.
- The state of the sheet behind a file is one of three (sealed, draft, none). Can anything but a file read as shipped with a sealed sheet come out as "sealed"? Can a file read as imported or created carry a marker of an undecided value, and what does it give?
- The kind of source "user" and the table of the specification "what a recorded warning can say": is it consistent with the plan ("Every recorded warning keeps its origin: the limit that was applied and where it came from"; "Where a checklist or a level comes from is never taken from a file")? Can an imported file make a limit look printed by a manufacturer or validated by Arnaud?
- The canonical encoding: equal models give equal bytes; a model built in Dart in any order of languages; and decode(encode(x)) == x still holds on the fuzz output.
- The test that no number of a sheet is in lib/data/format: does it hold what it says, and does it fail when it should? Is any other domain value in lib/ (grep the messages for sentences of REQUIREMENTS.md and for numbers)?
- The vocabulary table of the specification. The words must be exactly: info, warning, critical; low, high; checklist, reminder; shipped, created, imported; galvanic, solidState; printed, manual, requirements, arnaud, proposed, user; mV, V, bar, %, s, min, h, months, years.
`

phase('Review the corrections')
const [db, format] = await parallel([
  () => agent(DB, { label: 'reviewer: database, the correction round', phase: 'Review the corrections', agentType: 'reviewer' }),
  () => agent(FORMAT, { label: 'reviewer: checklist file format, the correction round', phase: 'Review the corrections', agentType: 'reviewer' }),
])
return { db, format }
