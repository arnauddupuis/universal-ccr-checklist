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
  name: 'm2-data-layer-wave-2b-corrections',
  description: 'Milestone M2, second wave, part b: one correction round per branch, by an implementer back in the existing worktree, from the findings of the four reviews; the last change of schema version 1',
  phases: [
    { title: 'Correct', detail: 'two implementers, each in the existing worktree of its branch, each runs tools/check.sh' },
  ],
}

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const REV = ROOT + '/docs/step-7/reviews/m2-wave-2b/'
const SP = '/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/63c04285-a8f0-4056-97cf-34125324bddc/scratchpad/'

const COMMON = (worktree, branch, last, scratch) => `You are called as the implementer of this project, for the CORRECTION ROUND of part b of the second wave of milestone M2 ("Data layer"; docs/step-5/plan.md, "Milestones"; docs/step-7/gates.md, row M2).

You are NOT given a new worktree. Work in the existing worktree of the branch: ${worktree} (branch ${branch}, last commit ${last}; main is at d012ff8 and is an ancestor of the branch, so your first check passes there). Run every command from that folder. Run "flutter pub get" first; tools/check.sh regenerates the generated code and the checklist files.

YOUR SCRATCH FOLDER, yours alone: ${scratch} (create it). Every copy, fault, log or throwaway file goes there. Never write or delete anything else under /tmp or under the session scratchpad (another agent works there now), and never write in the main checkout ${ROOT}: every path you write starts with your worktree or with your scratch folder. Check the path before each write.

The brief of the part as it was given: ${ROOT}/tools/workflows/m2-data-layer-wave-2b.js (a file of the MAIN checkout, read only), with the decisions A, B and C of the main session in the task of the seeding. Its rules still hold: you commit on that branch only (new commits; never amend, never a merge, never a push); no domain value in the code; tools/check.sh must exit 0 before you report; a test that proves a requirement names it beside the sentence of REQUIREMENTS.md it quotes, and never names a requirement of another milestone.

Reviewers that did not write the code read the commit. Their reports are files of the MAIN checkout, named below. The main session has sorted their findings (${REV}README.md): the list below says which ones you correct, and how where there was a choice. Read each finding whole in its review before you correct it: the review gives the evidence, the probe and the correction recommended. Where the list below and a review disagree, the list wins. Correct nothing that is not in the list.

Arnaud, the domain expert, has asked for fewer questions (decision D20 of docs/step-7/decisions.md). An engineering or presentation point is yours to decide and to list under "Decisions taken". Only a diving question that no file answers goes under "Questions for Arnaud".

For each finding you correct, add the test that would have caught it, and say in your report how you know that the test fails without the correction (a deliberate fault in a copy inside your scratch folder, and what the test printed). A reviewer will run the first reviewers' probes again on your last commit.

Final report: tools/check.sh (last lines, exit code); the commits; git status --short of your worktree AND of the main checkout (which must be what it was); one line per finding of the list (corrected: the commit and the test; or not corrected: why); "Decisions taken"; "Questions for Arnaud" or "none".
`

const SEED = COMMON(ROOT + '/.claude/worktrees/wf_de724a02-3f9-1', 'worktree-wf_de724a02-3f9-1', '634a204', SP + 'wave2b-seeding-corrections') + `
YOUR TASK: the branch of the database, the seeding, the frozen copies, the start-up and the home screen. You own everything that branch owns (lib/data/db, lib/data/seeding, lib/data/repositories, lib/startup, lib/ui/home, lib/l10n, their tests, integration_test, drift_schemas, docs/step-7/database.md and seeding.md). You do not own lib/data/format, tools/content, test/data/format (the other branch).
The reviews: ${REV}review-database.md ("database"), ${REV}review-seeding.md ("seeding"), ${REV}review-start-up.md ("start-up").

THIS IS THE LAST CHANGE OF SCHEMA VERSION 1 (decision D30: it is closed when this branch is merged). database.md already says that version 1 is closed and that the kept file is never written again: that was written one round too early. In this round the schema changes below go in as version 1, the kept file test/data/db/kept/closed_runs_v1.sqlite is deleted and written again ONCE, as the last thing you do to the schema, and database.md says again, truthfully, that version 1 is closed. The canonical form of the hash is still version 1 and changes with S5 (the pinned bytes and hash of the test change: say so).

THE SCHEMA AND THE KEPT FILE
- database M1: the kept file holds EVERY stored word of version 1, in closed runs: the answer states failed and skipped beside passed and not answered; the three warning levels; the three origins of a run and the three origins of a definition on closed runs; a value about a cell of a solid state type beside a galvanic one. And every new shape of this part that a closed run can hold: a warning with a tolerance (S5 below). expectEveryHashedFieldHolds asserts that each word is there. The fault of the review (a reader that misreads the other words) must then fail the test of the kept file: show it.
- database S4 with start-up 2: a file is ours only if it says so and has our schema. The creation writes an application identifier of ours (PRAGMA application_id, a constant; say its value and why) in the same transaction as the version; the check of the file, before anything is written to it, refuses a file that is not empty and does not carry that identifier, and a file of a known version whose schema (the tables, the indexes, the triggers and the views with their SQL) is not the kept schema of that version, each with its own kind of refusal. Say how the check gets the kept schema without a development package at run time. Tests of the review's two cases (a file of another application at version 1; our schema with one table dropped), with the bytes of the file compared before and after. The text of the failure screen says "Nothing was deleted or changed": it must be true in every case that shows that screen; prove each case or change the sentence, in the five languages.
- database S5: a recorded warning can hold a tolerance as the limit that was applied (the plan: "Recorded warning: ... the limit applied"; REQUIREMENTS.md names printed tolerances for the FX CCR tables): the distance, its scale, and whether a value exactly at the distance raises the level, nullable, with CHECKs that keep a bound and a tolerance apart; in the layer (recordWarning and the row), and in the canonical form of the hash.
- database R1: no empty text where a text is a name or a unit (CHECKs).
- database R3: the cell types are protected as the units, the cells, the models and the definitions are (no delete, no new key, no replace of a type that a cell or a value points to, on any connection), and deleting a cell type never deletes its levels in cascade (a user's edit lives in a level).
- database S3 with seeding S2: a run cannot start on a retired list, and a unit cannot be added to a retired model: held by the database (a trigger) and reported by the layer as a typed refusal. A run in progress on a list that is retired meanwhile can still be completed, aborted or cancelled.

THE LAYER AND THE SEEDING (no schema)
- database S1: the connection is opened without the cache of prepared statements, with a test of the 8 cases of the review (a damaged text, each reader, a write from a second connection, then the layer writes).
- database S2 with seeding S1: a closed run must decode from its own row. The function that builds the frozen copies decodes what it built (the cell types file with the edited levels applied, the application texts, the checklist) and throws a typed error when it does not decode; the layer offers ONE way to start a run from a unit and a list that builds the copies, checks that the run row decodes, and only then writes (startRun with copies given by the caller stays for the tests of the layer, or goes: your choice, with the reason); editLevel refuses a unit that is not a unit of the level's quantity and refuses a level that points to a part; and when the shipped quantity or form of an edited level changes, the edit is kept in its row ("The user's edits of levels are kept, as edits") but applied to the frozen copies only while it is valid for the level as shipped: say it in seeding.md. Tests of the five cases of the seeding review.
- seeding S3: a read of the levels that apply now (retired rows left out), and seeding.md says which read judges a value.
- seeding R1, R2, R4: the test that decides also removes the list, removes the model and changes the worksheet definition; seeding.md says that the question behind an undecided level is in the file and not in the table, and that an edited level whose shipped value became undecided keeps the user's number.
- database S6: one paragraph in database.md and one in seeding.md: decision D31 of the main session (read it in ${ROOT}/docs/step-7/decisions.md): within version 1 of the checklist file format the decoder may come to accept more, never less; anything else is format version 2, the reader of version 1 is kept, and a run is decoded by the reader of the version written in its own copies. Make decodeFrozenRun choose its reader from that version today (there is one reader), so that the place exists, with a test that a copy of an unknown format version is a typed failure and not a crash.

THE START-UP AND THE HOME SCREEN
- start-up 1: the draft notice is shown unless the model file, the cell types file AND the application texts file are all sealed; computed in the repository or the view model, never in a widget; a widget test of each of the three cases.
- start-up 3: a locked database and a folder that cannot be written are not reported as "not a database": only the result codes of SQLite that mean it; the others pass on as a failure of the database; the log holds the kind of the refusal (an enum, never a text).
- start-up 5: one widget test on the real shipped content (the three generated files of assets/checklists/, decoded and seeded into a temporary database): the notice is there, an undecided title reads as not decided, no text of the screen holds "? (Q" or "null", at 200% text, in the four themes.
- start-up 6: a test pins the English notice of the translation file to the text TX8 of the shipped application texts file, so that the two cannot drift apart.
- start-up R4: in the French file, the space before a colon is the one French typography wants and the apostrophes are of one kind with the older keys; in the German, Spanish and Polish files the descriptions of the new keys carry the note that the older keys carry (a draft, to be reviewed by independent agents). start-up R8: the comment of test/app_test.dart says what that test really does.

NOT yours now: start-up 4 (the screen listens to the database: milestone M4), start-up R5, R7; seeding S4's kept folder and S5; database R2.
`

const GEN = COMMON(ROOT + '/.claude/worktrees/wf_de724a02-3f9-2', 'worktree-wf_de724a02-3f9-2', '272f7b6', SP + 'wave2b-generator-corrections') + `
YOUR TASK: the branch of the generator. You own tools/content/generate.py and tools/content/tests/**, test/data/format/**, docs/step-7/checklist-format.md, and lib/data/format/** with assets/format/** only if a point below needs them. tools/content/sheet.py and docs/content/** are NOT yours in this round.
The review: ${REV}review-generator-leftovers.md.

- 1: the number of a question is kept as written everywhere. A sheet in which "Q1" and "Q01" are two questions (the checker of the sheets reads them as two) gives a file that names each as the sheet does, in a marker and in a list of questions alike; repeats are removed by the text of the identifier. A test with both in one sheet, on a copy of a fixture made by the test.
- 2: one sentence in checklist-format.md, beside the one that says "007 is the number 7": check 35 of the sheets compares the numbers of cells as they are written, so a sheet that writes "007" in one line and "7" in the other is refused by the checker before the generator reads it. A test of the two cases of the review. Do not change sheet.py.
- 3, the one that matters: today nothing ties a number of a real sheet to the generated file. The reviewer made a copy of the generator that writes the level "12" of the cell types sheet as "13": every test of the repository still passed, and tools/check.sh would have shipped that threshold. Add a test, run by tools/check.sh (among the tests of tools/content or as a Dart test: your choice, with the reason), that reads each REAL sheet of docs/content line by line with a small reader of its own, written apart from generate.py and from the patterns it imports (it only needs to find, for each identifier, the numbers and the words of level, side, unit and kind written on its Limit, Level, Duration, Value of a general rule, Formula and Shown lines), and compares each with what the generated file holds at the place of that identifier, in both directions: every number of the sheet is in the file at its place, and the file holds no number that the sheet does not write. Undecided markers are compared too: a "? (Qn)" of the sheet is a marker in the file, never a number. The fault of the review (12 written as 13 for one level) must fail it, and so must a fault on a side ("below" written as "at or below"), on a level word, on a unit and on a duration: show each. This test is the permanent form of the check that a domain-checker did once by hand (${ROOT}/docs/step-7/reviews/m2-wave-2a/check-generated-files.md says what it compared and how).
- Also, one paragraph in checklist-format.md, in the rules for every file: decision D31 of the main session (read it in ${ROOT}/docs/step-7/decisions.md): within version 1 of the format the decoder may come to accept more, never less; anything else is format version 2, and the reader of version 1 is kept, because every run of the database freezes text of the format of its day.
`

phase('Correct')
const [seeding, generator] = await parallel([
  () => agent(SEED, { label: 'implementer: database, seeding and start-up, correction round', phase: 'Correct', agentType: 'implementer' }),
  () => agent(GEN, { label: 'implementer: generator, correction round', phase: 'Correct', agentType: 'implementer' }),
])
return { seeding, generator }
