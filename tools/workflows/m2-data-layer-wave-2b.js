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
  name: 'm2-data-layer-wave-2b',
  description: 'Milestone M2, second wave, part b: the leftovers of the database reviews, then in the same worktree the seeding of the shipped checklists, the repositories, the database opened at start and the first visible list; beside them the leftovers of the generator',
  phases: [
    { title: 'Database leftovers', detail: 'one implementer in its own worktree' },
    { title: 'Seeding and start-up', detail: 'a second implementer, in the same worktree, after the first has finished' },
    { title: 'Generator leftovers', detail: 'one implementer in its own worktree, beside the two others' },
  ],
}

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const REVA = ROOT + '/docs/step-7/reviews/m2-wave-2a/'
const SP = '/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/63c04285-a8f0-4056-97cf-34125324bddc/scratchpad/'

const COMMON = (scratch) => `
Milestone: M2, "Data layer" (docs/step-5/plan.md, "Milestones"; its gate is the row M2 of docs/step-7/gates.md). On main: the database (lib/data/db, docs/step-7/database.md), the checklist file format (lib/data/format, docs/step-7/checklist-format.md), the generator that writes one checklist file per content sheet into assets/checklists/ (tools/content/generate.py; the files are not committed: tools/check.sh writes them), what a closed run freezes and its hash. This call is one task of PART B of the second wave, the last part of M2.

Read first, beside what your instructions list: docs/HANDOFF.md, the section on milestone M2 (what exists, what was learned); docs/step-7/decisions.md, D20 to D29 (decisions of the main session: not requirements, Arnaud can overrule them); docs/step-7/reviews/m2-wave-2a/README.md, the section "Kept for part b".

Rules that your instructions may not hold yet:
- A new worktree has no packages, no generated code and no generated checklist files: run "flutter pub get", then tools/check.sh once (it generates everything); to run single tests before that, the commands of its steps "the database" and "checklist files", and "flutter gen-l10n".
- YOUR SCRATCH FOLDER, yours alone: ${scratch} (create it). Every copy, fault, log or throwaway file goes there. Never write or delete anything else under the session scratchpad or under /tmp/claude-1000/: other agents work there at this moment.
- You may commit on the branch of your worktree (new commits; never amend, never a merge, never a push; nothing on main).
- No domain value in the code (gate 2 of the plan): no limit, level, duration or text that a diver reads. A test that needs one uses a fixture marked as invented.
- Arnaud, the domain expert, has asked for fewer questions (decision D20). An engineering or presentation point is yours to decide: decide it and list it under "Decisions taken" with its reason. Only a diving question that no file answers goes under "Questions for Arnaud", and you never guess one.
- A test that proves a requirement names it beside the sentence of REQUIREMENTS.md it quotes; never name a requirement of ANOTHER milestone in a test title (tools/gate.py counts it as proven wherever a test names it).
- For each thing you build or correct, a test that fails without it; say in your report how you know (a deliberate fault in a copy inside your scratch folder, and what the test printed). A reviewer will run such faults again.
- tools/check.sh must exit 0 in your worktree before you report.
`

const T_DB = `You are called as the implementer of this project, in your own git worktree.
${COMMON(SP + 'wave2b-db-leftovers')}
YOUR TASK: the leftovers of the reviews of the database. Files you own: lib/data/db/** and its tests (test/data/db/**, test/data/immutability_test.dart, test/data/migration_test.dart), drift_schemas/**, docs/step-7/database.md. ANOTHER implementer will work in this same worktree after you have reported, on the seeding and the start-up: commit everything, leave the tree clean, and say in your report what it must know.

The findings are in ${REVA}correction-review-freeze-and-hash.md (a file of the main checkout: read it there, never write it), under "Does not block the merge". Read each one whole: it gives the evidence, the probe and the correction recommended. Correct these, and nothing else of that review:
- N1: a text that starts with U+FEFF is stored but read back without it. Refuse it like half of a character, in every text that the layer writes, with an error that never holds the text; correct the sentence of database.md.
- N2: after the verification met a run that it cannot decode, a statement stays half read and the layer fails with "database is locked" once another connection writes. Read the texts of a run so that a decoding error cannot happen while SQLite is stepping, or reset the statement after the error: your choice, with the reason. Extend the test as the review says: damage the LAST run listed, verify, write from a second raw connection, then complete the run in progress and verify again.
- N3: the fixture of the closed runs and the kept file of schema version 1 hold a default value in some hashed fields. Give the closed runs other values there (an altered and created definition, a run typed from paper, a copy of the levels that is not empty, with invented content, more than one level and both sides among the warnings, a closing instant after the start), then delete the kept file and write it again as database.md says. A migration that writes defaults into those fields must then fail the migration test: show it with the mutation of the review.
- N4: a test of the branch of the verification that passes on an error of SQLite itself (the review gives the probe: a table dropped behind the triggers).
- N5: a test that the refusal of a text never holds the text (decision D7 keeps what a diver typed out of errors and logs).
- N7: the sentence of database.md that the review names goes back under its heading.

Final report: as your instructions say; one line per finding; "Decisions taken"; what the implementer who follows you in this worktree must know (the API as it stands, how the kept file is written again); "Questions for Arnaud" or "none". In the structured answer: the absolute path of your worktree, its branch, your last commit, and that report.`

const T_SEED = (prev) => `You are called as the implementer of this project, for the SECOND task in an existing worktree.
${COMMON(SP + 'wave2b-seeding')}
You are NOT given a new worktree. Work in this one: ${prev.worktree} (branch ${prev.branch}, last commit ${prev.lastCommit}). The implementer of the database leftovers has finished there; main is an ancestor of the branch, so your first check passes. You are now the one owner of everything on that branch. Its report, for what you must know:
---
${prev.report}
---

YOUR TASK: the seeding of the shipped checklists, the repositories, the database opened when the application starts, and the first thing a diver can see of it. Files you own: lib/data/db/** with its tests, drift_schemas/**, docs/step-7/database.md; new folders of lib/data for the seeding and the repositories (choose their names); lib/startup/**, lib/main.dart, lib/app.dart, lib/navigation/**, lib/ui/home/**; the translation files lib/l10n/app_*.arb (you are their one owner in this part); test/** for all of these; integration_test/**; a new document docs/step-7/seeding.md. You do NOT own lib/data/format, tools/content, test/data/format (another implementer works on them now, in another worktree) nor tools/check.sh, pubspec.yaml (say in your report what they need; the main session changes them at the merge). Do not change lib/data/settings: the settings stay where they are in this part (decision D6 stands until milestone M4).

THREE THINGS THAT THE MAIN SESSION HAS DECIDED (they will be recorded as decision D30; they are not for you to reopen):

A. Schema version 1 is CLOSED at the end of your task. Once the application opens its database at start, real files exist (Arnaud runs the application on this machine; test devices follow), and the plan says: "From M2 on: every change of the schema is a migration with a test". So: every change of the schema that your task needs goes in now, as version 1; the kept file test/data/db/kept/closed_runs_v1.sqlite is written again ONCE, as the last thing you do to the schema, and database.md then says that version 1 is closed: the next change is version 2, with its migration and its test from the kept file.

B. A closed run must be readable from its own row. The plan: "each run stores ... a frozen copy of the checklist and limits it was run with", so that "A later edit of a checklist or of a cell-type level must not change what a past record shows." A run freezes the text of its checklist (definition_json, copied by startRun from the body of the definition) and the cell-type levels (cell_types_json, given by the caller). But a checklist file cites the cell types file (the worksheet definition, its parts, the general rules behind "Duration: default") and the application texts file (the texts shown with a row): the strict decoder of lib/data/format needs all three (its one entry point is decodeModelFile(..., origin:, cellTypes:, appTexts:)). Decide what the body of a definition and the frozen copies hold so that the run row ALONE decodes: the checklist with everything it cites, the levels as they applied when the run started with the levels that the user edited marked as edited, the worksheet definition, the general rules, and the application texts that the checklist shows. If that needs a column (a frozen copy of the application texts, for example), add it, and add it to the canonical form of the hash, which is still version 1 until you close the schema (the pinned bytes and hash of the test then change: say so). THE TEST THAT DECIDES: seed, create a unit, start a run, answer, close it; then change every shipped file (another body for the same checklist, a new version of it, other levels and general rules in the cell types file, other application texts) and seed again, and edit a level as a user; then decode the closed run from its own row, through the one entry point, and find a model equal to the one it started with, and its hash still matching.

C. How the shipped content is written into the database (docs/step-7/database.md, "What the seeding may and may not do", gives the limits of the triggers; the plan, "Upgrades" and "Data model", gives the rules: "A new version of a shipped checklist is installed beside the old one. Past runs keep their frozen copy"; "The shipped checklists and the shipped cell-type levels always come from the installed application"; "The user's edits of levels are kept, as edits"):
- The source of truth is the installed application: at every start the shipped files are read from the assets (assets/checklists/*.json, listed by the asset manifest), decoded with the strict decoder as shipped, and written over what the database holds of shipped content. A file that the decoder refuses stops the seeding with a typed failure that names the file and the first errors; nothing of the seeding is then kept.
- One model row per model file; one checklist_definitions row per list of the file (its key, its version, its kind). A NEW version of a list is a new row beside the old one. The SAME version with another body (a draft sheet changes without a new version) is updated in place; a run in progress keeps the copy it started with (default P26). Never REPLACE, an upsert or INSERT OR IGNORE on a row that a run points to. What happens to a shipped list or model that the new application no longer ships: decide, never deleting a row that a run points to, and say it in seeding.md.
- The cell types and their levels: a shipped level is written over the stored one unless the user edited it; an edited level keeps its edit. A level whose value is not decided on the sheet (in today's draft, the level of the solid state sensor from its manufacture date is "? (Q2)") gets NO number: say how it is stored or left out. A level that is a reference to a part of the worksheet (the linearity limit lives in the part WP4) is not copied as a number either. Look at what the table cell_type_levels can hold today and change it now if it cannot hold what the file says.
- The whole seeding is ONE transaction. A second start with the same files writes nothing: prove it by comparing a dump of every table before and after. Seeding over a copy of the kept file keeps every closed run matching its hash.
- Gate 2: the seeding copies values, it never holds one. No number, level or text of a sheet in lib/.

WHAT TO BUILD
1. The seeding, as C says, with docs/step-7/seeding.md: what each key of each file becomes in the database, in a table; the rules above; what is read from the assets at every start and never stored.
2. The frozen copies, as B says.
3. The repositories that the seeding, the start-up and point 5 need, and no more (no screen calls the others yet): behind interfaces of ours, in the architecture of the plan ("views, view models, repositories. The database is the state; screens listen to it. provider for wiring").
4. The start-up: after the log and the error handlers (docs/HANDOFF.md, "Wave 2 of the code, merged", says how the start-up is built and how a test starts the application), the database is opened in the application support directory, with the cache directory as the temporary folder of SQLite, then seeded. The folder comes through an interface of ours, as the log directory does, so that NO test of this machine (unit, widget, or the integration tests on the Linux target that tools/check.sh runs) ever opens the database that "flutter run" uses here: every test gives a temporary folder. The disclaimer still sits above everything and never waits for the database nor fails because of it. A database that cannot be opened, upgraded or seeded is NEVER deleted, renamed or created again: the application shows a failure screen in place of the home screen (its text is a draft of yours, in the five languages), the log gets the type of the error and never its text, and the file stays as it is. Tests: a file that is not a database; a file of a schema version that the application does not know; a shipped file that the decoder refuses; in each case the file on disk is byte for byte what it was.
5. The first visible thing: the home screen lists what the application ships, read from the database through a repository: each model, under it its lists (checklists and reminders, by their titles), and for a model whose sheet is not sealed the notice that it is a draft (REQUIREMENTS.md: "On a unit that I have not validated yet, the application shows a visible notice, for example "Draft, not validated: do not use it for a dive""). Use the words of that example of REQUIREMENTS.md for the English notice; the four other languages are your drafts. An undecided title (the Sidewinder list has "? (Q2)" today) is shown as not decided, never as an empty line. Touching a row does nothing yet. Where the notice sits and what the list looks like are yours to decide: follow lib/theme and the sizes the home screen already uses, and list the choices under "Decisions taken". Widget tests, with the contrast and target sizes that the existing home screen tests check. Do not name PLAT-21 in a test (it belongs to milestone M4, the screen of a unit).
6. integration_test/durable_saving_test.dart, the device test of the gate ("Durable saving is timed on a device"). It runs on the Linux target inside tools/check.sh and later on an Android device, by another agent. It asserts four facts on the database that the application opens (review of the first wave, R3): the version of SQLite and its compile options are those of the library that the package ships, not the system's (say how the test tells them apart, and what you observed on this machine); the STRICT schema is created; the connection is in WAL with synchronous FULL, foreign keys and recursive triggers on; the shipped content is seeded. Then it times durable saves, one transaction per field change, on the real seeded Sidewinder checklist with a history of closed runs behind it (create them through the layer, with invented values), and PRINTS the numbers (median, the slowest, how many). It asserts NO threshold: there is no figure for "fast enough" yet, and a time limit would make tools/check.sh flaky on this machine.
7. Close version 1: as A says.

NOT YOURS: the screens of a unit and of a run (milestones M4 and M5), the settings, the import, the translations of the checklists, tools/check.sh and pubspec.yaml.

Final report: as your instructions say; "Decisions taken" (each with its reason); what the main session must change in tools/check.sh and pubspec.yaml, if anything; what you observed when you ran the application on the Linux target yourself, if you did (do not open a window: the tests are the proof); the requirements of M2 that your tests name; "Questions for Arnaud" or "none".`

const T_GEN = `You are called as the implementer of this project, in your own git worktree.
${COMMON(SP + 'wave2b-generator-leftovers')}
YOUR TASK: the leftovers of the review of the generator. Files you own: tools/content/generate.py and tools/content/tests/**, test/data/format/**, lib/data/format/** and assets/format/** only if a point below needs them, docs/step-7/checklist-format.md. Another implementer works at the same time in another worktree on lib/data/db, the seeding, the start-up and lib/l10n: do not touch those.

The findings are in ${REVA}correction-review-generator.md (a file of the main checkout: read it there, never write it), under "Does not block the merge", points 1 to 4. Read each one whole. Correct these four, and nothing else:
- 1: a whole number written with leading zeros still reaches int() and fails without the line and the reason. Refuse or read it as the review says, with a test for each key that reads a whole number.
- 2: the guard against a question named twice on a worksheet part has no test.
- 3: the title of the DATA-04 test says more than the test asserts: make the test read every number of a limit that the three generated files hold (the bounds of the values of rows, the tolerances, the limits of columns and of parts, the levels of the cell types file) and find each one read exactly, or narrow the title to what it reads.
- 4: "questions" outside a draft has a malformed case on two of its six places: one case for each.

Final report: as your instructions say; one line per point; "Decisions taken"; "Questions for Arnaud" or "none".`

const PREV_SCHEMA = {
  type: 'object',
  properties: {
    worktree: { type: 'string', description: 'absolute path of the git worktree you worked in' },
    branch: { type: 'string', description: 'the branch of that worktree' },
    lastCommit: { type: 'string', description: 'the short hash of your last commit on that branch' },
    report: { type: 'string', description: 'your whole final report, as your instructions describe it' },
  },
  required: ['worktree', 'branch', 'lastCommit', 'report'],
}

const [db, generator] = await parallel([
  async () => {
    const leftovers = await agent(T_DB, { label: 'implementer: database leftovers', phase: 'Database leftovers', agentType: 'implementer', isolation: 'worktree', schema: PREV_SCHEMA })
    if (!leftovers) return { leftovers: null, seeding: null }
    log(`database leftovers done on ${leftovers.branch} at ${leftovers.lastCommit}; the seeding starts in ${leftovers.worktree}`)
    const seeding = await agent(T_SEED(leftovers), { label: 'implementer: seeding, repositories, start-up, the first list', phase: 'Seeding and start-up', agentType: 'implementer' })
    return { leftovers, seeding }
  },
  () => agent(T_GEN, { label: 'implementer: generator leftovers', phase: 'Generator leftovers', agentType: 'implementer', isolation: 'worktree' }),
])
return { db, generator }
