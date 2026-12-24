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
  name: 'm2-data-layer-wave-2a',
  description: 'Milestone M2, second wave, part a: what a closed run freezes and its hash; the generator of the checklist files; and the first draft of the cell types sheet (drafted, checked, corrected once)',
  phases: [
    { title: 'Implement', detail: 'two implementers in parallel, each in its own git worktree, each runs tools/check.sh' },
    { title: 'Cell types sheet', detail: 'one content-drafter, then one domain-checker, then one correction by the drafter, in the main checkout' },
  ],
}

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const REV = ROOT + '/docs/step-7/reviews/m2-wave-1/'
const SCRATCH = '/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/63c04285-a8f0-4056-97cf-34125324bddc/scratchpad/cell-types'

const COMMON = `
Milestone: M2, "Data layer" (docs/step-5/plan.md, "Milestones"; its gate is the row M2 of docs/step-7/gates.md; its requirements are the section "## M2: Data layer" of docs/step-5/requirements-coverage.md). The first wave is merged on main: the database (lib/data/db, docs/step-7/database.md) and the checklist file format (lib/data/format, docs/step-7/checklist-format.md). This call is one task of the SECOND wave. Another implementer works at the same time, in another worktree, on the other task named below: do not touch its files.

Read first, beside what your instructions list: docs/HANDOFF.md, the section "Milestone M2: its first wave is merged" (what exists and what was learned); docs/step-7/decisions.md, D20 to D26 (decisions of the main session: not requirements, Arnaud can overrule them); docs/step-7/reviews/m2-wave-1/README.md, the sections "Kept for the second wave of M2" and "Kept for later milestones" (what the reviewers of the first wave left for this wave: the points of your task are named below).

Rules that your instructions may not hold yet:
- A new worktree has no packages and no generated code: run "flutter pub get", and tools/check.sh regenerates the rest (its step "the database").
- You may commit on the branch of your own worktree (CLAUDE.md, "Git"): commit your finished work there before you report. Never on main, never a merge, never a push, never an amend.
- No domain value in the code (gate 2 of the plan): no limit, level, duration or text that a diver reads. A test that needs such a value uses a fixture marked as invented.
- Arnaud, the domain expert, has asked for fewer questions (decision D20). A point of engineering or of presentation is yours to decide: decide it, and list it under "Decisions taken" with its reason. Only a diving question that no file answers goes under "Questions for Arnaud", and you still never guess one.
- Every test that proves a requirement of the milestone writes its number beside the sentence of REQUIREMENTS.md it quotes. Do not write the number of a requirement of ANOTHER milestone in a test title: tools/gate.py counts a requirement as proven wherever a test names it.
- For each thing you build, a test that would fail without it; say in your report how you know (a deliberate fault in a copy outside the worktree, and what the test printed). A reviewer will run such faults again.
- tools/check.sh must exit 0 in your worktree before you report.
`

const TASK_FREEZE = `You are called as the implementer of this project, in your own git worktree.
${COMMON}
YOUR TASK: what a closed run freezes, and its hash. Files you own: lib/data/db/** and its tests (test/data/db/**, test/data/immutability_test.dart, test/data/migration_test.dart, test/data/vocabulary_test.dart if a shared word changes), drift_schemas/**, docs/step-7/database.md, and pubspec.yaml with pubspec.lock (you are the one owner of the dependency files in this wave). The schema is still version 1: no tester holds data, so change it and dump it again, as the first wave did.

The plan, "Technical choices", Immutability: "Completed and aborted runs are protected in the database itself: triggers refuse any update or delete, and each run stores a hash of its content and a frozen copy of the checklist and limits it was run with", because "A later edit of a checklist or of a cell-type level must not change what a past record shows." The gate of M2: "A migration test upgrades a database holding completed and aborted runs and checks every hash." Milestone M11 will export, wipe, import and compare every run with its hash.

1. What a past record shows must not depend on a row that can still change. Today a run freezes its definition (definition_json) and the cell-type levels (cell_types_json, taken at the start: decision D23). It does not freeze: the number of cells of its unit and the hardware options of its unit (the steps that depend on hardware and the number of millivolt blanks of a past run would change with the unit); the position and the type of the cell that a value is about; the origin of its definition (shipped, created or imported), beside the altered mark that it already copies. Freeze them in the run, at the moment each is known (at the start of the run for what belongs to the unit and to the definition; when a value is written for what belongs to its cell), by columns or by a JSON text: your choice, with the reason. A recorded warning must be able to say that its limit came from an imported or a created checklist: with the origin frozen in the run, say in database.md how a reader gets it.
2. The rules of the first wave that can be undone from the other side (review L3 and L4, in ${REV}correction-review-database.md): a cell that a value points to moved to another unit; a definition that a run points to turned into a reminder or given to another model; the model of a unit changed under its runs; "REPLACE INTO units" that gets past the trigger on the number of cells. Close them. And what a run points to (its unit, its definition, the cell of a value) can today be deleted or given another key by a connection that has not set foreign_keys (schema review M2): make the database refuse it on any connection, by triggers. One limit that you must respect: no trigger may refuse a correction that a diver must be able to make in milestone M4, which is the name of a unit, the dates of a cell (REQUIREMENTS.md: "the user need to be able to input an approximate date for the last change date"), and the type of a cell typed wrong. Whether the POSITION of a cell can be corrected once a run points to it is for M4: do not refuse it and do not rely on it; the frozen copy of point 1 is what keeps the record right.
3. The hash. One function of lib/data/db computes it, from a canonical form of everything that the run holds and freezes (the run, its answers, its values, its recorded warnings, the frozen copies), with SHA-256 (package:crypto is already in pubspec.lock as a dependency of another package: make it a direct dependency). The canonical form has its own version number, stored with the hash, and is defined by a written list of fields in a fixed order (docs/step-7/database.md, a section of its own), NOT by the columns as they stand: a later schema may rename a column or rebuild a table, and version 1 of the form must still be computable from it, so that every old hash can still be checked. Say which fields are in it and why each one that is left out is left out (for example the instant of the last change, if you leave it out). completeRun and abortRun no longer take a hash from the caller: they compute it inside the transaction that closes the run, so that no caller can hand in a wrong one. A function verifies one run, and another every closed run, and returns the runs whose hash does not match; neither changes anything. A hash is not a signature: say in database.md what it detects (a migration or an import that altered a record) and what it does not (someone who rewrites the file and the hash).
4. The hash checks of the gate: test/data/migration_test.dart checks the hash of every closed run after the upgrade from each kept version, and after the test that rebuilds the table runs. Tests that the hash changes when any field of the canonical form changes (go through the list of fields: a field that can change without changing the hash is a hole), that it does not change when the file is closed and reopened or the table rebuilt, and that the verification finds a run altered behind the triggers (drop a trigger from a second raw connection, change a value, verify).
5. From the last review (N2): the test that finds who uses schema_upgrade.dart refuses every export of it, and allows only its import by app_database.dart.

Not yours in this wave: the repositories for the screens, the seeding of shipped definitions, the opening of the database at the start of the application (all three are the next part of this wave, after your branch is merged), the checklist file format and its generator (lib/data/format, tools/content: the other task), any screen. Do not change lib/data/settings.

Final report: as your instructions say; "Decisions taken" (each with its reason); the API changes that the repositories of the next part must follow; the requirements of M2 that your tests name; "Questions for Arnaud" or "none".`

const TASK_GENERATOR = `You are called as the implementer of this project, in your own git worktree.
${COMMON}
YOUR TASK: the generator of the checklist files. The plan, gate 1: "The shipped file is generated from the validated sheet by a script, never written by hand." The gate of M2: "The format encodes every draft content sheet that exists." Files you own: a new Python script tools/content/generate.py and its tests under tools/content/tests/ (tools/check.sh already runs "python3 -I -B -m unittest discover -s tools/content/tests"); in tools/check.sh ONLY a new step that generates the files (see 3); one line of .gitignore for the generated files; test/data/format/** ; lib/data/format/**, assets/format/** and docs/step-7/checklist-format.md, but only as point 5 allows. You do NOT own pubspec.yaml (the other task does): give in your report the exact lines it needs, the main session adds them at the merge. You do NOT change docs/content/** (the sheets are in Arnaud's hands; FORMAT.md is the main session's) nor tools/content/sheet.py beyond what point 1 says.

Read: docs/content/FORMAT.md whole; docs/step-7/checklist-format.md whole (its table "Sheet key, where it goes" is your input, and its lists "What a sheet can say and the format cannot yet", "Refused by the decoder and by no check of the sheets", "Accepted today, to decide"); tools/content/sheet.py (how a sheet is parsed and checked, how the fingerprint of a sealed sheet is computed, the ledger docs/content/VALIDATIONS.md); the two draft sheets docs/content/sidewinder.md and docs/content/app-texts.md; the fixtures of tools/content/tests/fixtures/ (invented sheets: sample-unit.md, cell-types.md, app-texts.md, sample-sealable.md).

1. tools/content/generate.py, standard library only, run as "python3 -I -B". It reads one sheet with the parser of sheet.py, never with a second grammar of its own (import it; if sheet.py does not expose what you need, the smallest change that exposes it, with the 294 tests and tools/content/mutation.py still passing, and say what you changed). A sheet that "sheet.py check" refuses is refused by the generator. From a unit sheet it writes a model file, from cell-types.md the cell types file, from app-texts.md the application texts file, exactly as checklist-format.md says: the identifiers, the texts (the sheets hold English only), the values, the limits with their sources, the durations, the rules, the hardware conditions, the worksheets, what a row shows. An undecided "? (Qn)" becomes the marker of the format, never a value; the questions that are not in a value go to the "questions" lists, as the specification says. A sheet without a recorded validation gives a file whose sheet is "draft"; a sealed sheet gives "sealed" with the fingerprint and the date of its last line of VALIDATIONS.md, and the generator fails if the fingerprint of the sheet as it stands is not that one. Where a sheet says something that the format cannot carry and the specification lists it as not carried, the generator leaves it out as the specification says. Where a sheet says something that the decoder refuses (the list "Refused by the decoder and by no check of the sheets"), the generator stops with a message that names the sheet, the line and the reason: it never writes a file that the decoder would refuse, and never changes what the sheet says to make it pass.
2. The output is the canonical text: the bytes that the Dart encoder writes for the model the file decodes to (format_encoder.dart, formatJsonText). The Dart test of point 4 holds it.
3. Where the files go, decided by the main session (to be recorded as decision D27): the generated checklist files are NOT committed, as the plan says of every generated file. A new step of tools/check.sh, placed before the Dart analysis and tests, generates one file for every sheet of docs/content into assets/checklists/ (ignored by git; choose the file names and say why), and fails when a sheet cannot be generated. A shipped file can then never differ from its sheet. The generator has an option that refuses a draft sheet, for the public release (milestone M12): build and test the option, wire it to nothing.
4. test/data/format/draft_sheets_test.dart (name it in the row M2 of docs/step-7/gates.md if you change the name: that file is yours for that row only): for every file that the step of point 3 generated from docs/content, it decodes the file with the strict decoder read as shipped, finds no error, finds the state of the sheet ("draft" today), encodes it again and finds the same bytes. A model file is decoded through the ONE entry point, with the generated cell types file and application texts file. docs/content/cell-types.md does not exist today, and another agent is drafting it at this moment in the main checkout: your test must be right in both cases. When the cell types file is absent, it decodes the model file with the function that does not check the references to it, says so in what it prints, and still checks the references to the application texts (whether the format lets you do that, or needs a small function for it, is yours to see). Never a skipped test: tools/check.sh fails on one. The same test, or a second one, generates and decodes the invented fixture sheets of tools/content/tests/fixtures/ (generated into a temporary folder by the test, or by the Python tests: your choice), which use more of the format than the two real drafts; where a fixture hits a refusal of the decoder, the test asserts the message of the generator. DATA-04 of M2 has no test yet ("The data in input_data and the scanned_checklists need to be used to determine the type of the data for each field (PO2 is in bar and bar is a floating number in that case, milliVolts and Volts are floats, etc.)"): name it beside that sentence in a test that shows, on the file generated from the Sidewinder draft, that each value that the sheet has decided carries its type and its unit, and that a decimal is read exactly; claim only what the draft decides today, and say what stays undecided.
5. If one of the two real draft sheets says something that the format cannot carry and the specification does not list, make the smallest change of lib/data/format, of the JSON Schema and of the specification that carries it, under decision D25 (the decoder refuses a piece of content only where a check of the sheets refuses it too), with its tests; list each such change in your report. Do not settle the two lists at the end of the specification beyond what a real sheet forces: they are the agenda of the main session with FORMAT.md. Known from the first Sidewinder draft, check each: "Revision: none printed"; "Duration: default" (the number is in the cell types sheet, which does not exist yet); "Shows: TX10, TX11" on the worksheet W1; two depth fields that keep a "? (Q9)" because the sheets have no unit of depth; the linearity worksheet cited as WD1 with the parts WP1 to WP4.
6. In docs/step-7/checklist-format.md: a section on the generator (the command, where the files go, what it refuses), and the three checks that the specification names as "not built yet", each marked as built or as still to build (the fingerprint against VALIDATIONS.md: built by point 1; the versions of the lists against the validation line: build it; a public release from sealed files only: the option of point 3).

Not yours in this wave: the database (lib/data/db: the other task), the seeding of the shipped definitions and the repositories (the next part of this wave), any screen, the translations.

Final report: as your instructions say; "Decisions taken"; every change of sheet.py, of lib/data/format and of the specification; the lines that pubspec.yaml needs; what the real drafts say that the generated files do not carry; the requirements of M2 that your tests name; "Questions for Arnaud" or "none".`

const SHEET = ROOT + '/docs/content/cell-types.md'

const DRAFT = `You are called as the content-drafter of this project.

THE SHEET TO DRAFT: the cell types sheet, a NEW file at ${SHEET} ("The cell types and their levels, the definition of the linearity worksheet, and the general rules: the values the application needs and that belong to no unit", docs/content/FORMAT.md). Work in the main checkout, ${ROOT}; write nothing else than that one file; commit nothing. Your scratch folder: ${SCRATCH}.

ITS FORMAT: docs/content/FORMAT.md, version 2, whole, and in it "The cell types sheet" (the four parts: Cell types, Levels, the worksheet definitions, General rules), "Questions that concern every unit", "Drafts", and the numbered checks. tools/content/tests/fixtures/cell-types.md is an example of the FORM only: its values are invented, never copy one.

ITS SOURCES (this sheet has no manufacturer's form; its sources are sentences):
- REQUIREMENTS.md: "### O2 cells" whole (the kinds of cells, the three limiting factors, the galvanic levels in air and in oxygen, the age limits from the installation and from the manufacture date, the missing manufacture date, the solid state sensors), "### Linearity worksheet" whole (the four steps, the 0.21, the percentage with 2 decimals cut and not rounded, the 75%), in "### Fields": "Timed steps" (the two default durations and their kinds), "Conflicting limits", and in "### Checklists" the sentence on the warning that starts one month before a limit, if FORMAT.md gives the sheet a place for it.
- docs/step-5/plan.md, "Answers from Arnaud": A1, A6, A15, A16, A17 and their follow-ups, and the defaults P29 and P30 (accepted by him with the plan: cite them as defaults of the plan, not as his sentences).
- docs/step-3/report.md, 4.6 and 4.7, only where REQUIREMENTS.md cites them, and the verified claims of docs/step-3/evidence/claims.json for a sentence of a manual (a Quote block, as FORMAT.md says).
- docs/step-7/requirements-findings.md, section 4, "Cell types": S20.
- docs/step-7/questions-for-arnaud.md: the general questions F8, F11, F14 and F19 are already asked there and concern this sheet: a question of your sheet that depends on one of them waits for it, as FORMAT.md says; do not ask them again. If a question of yours concerns every unit and is not in that file, list it in your report for the main session.
- docs/step-7/decisions.md, D18: the definition of the linearity worksheet is WD1, and its parts are WP1 (the millivolts in air), WP2 (that number divided by 0.21), WP3 (the millivolts in oxygen), WP4 (the coefficient), in the order of the four steps of REQUIREMENTS.md. These are identifiers only: D18 decides no content.

WHAT THE OTHER SHEETS EXPECT OF THIS ONE. docs/content/sidewinder.md (a first draft, in Arnaud's hands: NEVER edit it) cites WD1 and WP1 to WP4, writes "Duration: default" on its positive check (so this sheet needs the general rule whose "Default for" is that role; and the one of the negative check, since REQUIREMENTS.md gives both), and prints six "not checked" lines until this sheet exists. When your sheet is written, run "python3 -I -B tools/content/sheet.py check docs/content/sidewinder.md" and "python3 -I -B tools/content/sheet.py check docs/content/app-texts.md": report their output whole. If the Sidewinder sheet now fails because of something your sheet says, correct your sheet where it is wrong; where the Sidewinder draft is the one that is wrong, change nothing there and report it.

RULES OF THIS PROJECT THAT YOUR INSTRUCTIONS MAY NOT HOLD YET:
- Arnaud has asked for fewer questions (decision D20 of docs/step-7/decisions.md). The questions of a sheet stay on the sheet until he asks for them. So: ask only what is his (a limit, a level, what a value means, a wording that a diver's safety depends on), never a point of presentation; where REQUIREMENTS.md decides, cite the sentence and ask nothing; one question for one decision, never the same doubt on three rows.
- A question must not say more than his words: quote his sentence and ask. Do not propose the answer inside the question, do not define a word he left open.
- Never write on an "Arnaud:" or a "History:" line.
- The levels of this sheet are the most safety-critical numbers of the application (below which millivolts a cell is a warning or a critical warning, after how many months a cell is too old, the 75% of the linearity). Each one is copied from its sentence of REQUIREMENTS.md by script or by exact copy, with the sentence quoted on the row, and the script check must find every quote.

Final report: as your instructions say, and the list of every number on the sheet with the sentence it comes from.`

const CHECK = (draftReport) => `You are called as the domain-checker of this project.

WHAT TO CHECK: the first draft of the cell types sheet, ${SHEET}, in the main checkout ${ROOT} (not committed yet: read the file as it stands). It is a draft: Arnaud has validated nothing of it. No generated file exists for it. Its format is docs/content/FORMAT.md ("The cell types sheet"). Its sources are sentences of REQUIREMENTS.md ("### O2 cells", "### Linearity worksheet", in "### Fields" the items "Timed steps" and "Conflicting limits"), the answers A1, A6, A15, A16, A17 of docs/step-5/plan.md with their follow-ups, and the defaults P29 and P30 of the plan.

Check ONE BY ONE, each with a status and its source:
1. Every number, unit, level (info, warning, critical), side (below, above, at or), kind of a duration (minimum, maximum), kind of a cell and formula constant of the sheet against the sentence of REQUIREMENTS.md that its row quotes: is the quote exact, is it the right sentence, does the row say exactly what the sentence says and no more? These are the most safety-critical values of the application: a level one step off, a "below" for an "at or below", a month for a year must not pass.
2. The other way round: every value that those sections of REQUIREMENTS.md give and that belongs to no unit, is it on the sheet, as a row or as a question? List what is missing.
3. Every question of the sheet: does REQUIREMENTS.md or an answer of Arnaud already decide it (then it is not a question)? Does it say more than his words, propose its answer, or ask a point of presentation (decision D20 of docs/step-7/decisions.md: he is asked only what is his)? Is it asked twice, or already asked in docs/step-7/questions-for-arnaud.md (F8, F11, F14, F19 are there)?
4. Run "python3 -I -B tools/content/sheet.py check" on the sheet, on docs/content/sidewinder.md and on docs/content/app-texts.md, and report the output whole.

Report: one table (the row, the value, the sentence, the status), then the findings sorted: wrong value or wrong quote; missing; a question that should not be one; other. No "Questions for Arnaud" of your own unless a file answers nothing on a diving point.

The drafter's report, for what it claims (trust none of it):
${draftReport}`

const CORRECT = (checkReport) => `You are called as the content-drafter of this project, for the ONE correction round of the sheet you drafted: ${SHEET}, in the main checkout ${ROOT}. Write nothing else than that file; commit nothing; never edit docs/content/sidewinder.md; never write on an "Arnaud:" or a "History:" line. Your scratch folder: ${SCRATCH}. Its format is docs/content/FORMAT.md, and its sources are the sentences of REQUIREMENTS.md and the answers of the plan that its rows quote.

A domain-checker that did not write the sheet compared it with its sources, value by value. Its report is below. For each finding: correct the sheet where the checker is right (a wrong value, a wrong or inexact quote, a missing value, a question that REQUIREMENTS.md already decides, a question that says more than Arnaud's words or asks a point of presentation); where you think the checker is wrong, change nothing and say why, with the sentence. Decision D20 of docs/step-7/decisions.md: keep only the questions that are Arnaud's to answer. Then run "python3 -I -B tools/content/sheet.py check" on your sheet, on docs/content/sidewinder.md and on docs/content/app-texts.md, and report the outputs whole.

Final report: one line per finding of the checker (corrected, or not and why); the outputs of the checks; the final list of the questions of the sheet, numbered as on the sheet; the list of every number on the sheet with the sentence it comes from; what you could not settle.

The checker's report:
${checkReport}`

const [freeze, generator, sheet] = await parallel([
  () => agent(TASK_FREEZE, { label: 'implementer: what a closed run freezes, and its hash', phase: 'Implement', agentType: 'implementer', isolation: 'worktree' }),
  () => agent(TASK_GENERATOR, { label: 'implementer: the generator of the checklist files', phase: 'Implement', agentType: 'implementer', isolation: 'worktree' }),
  async () => {
    const draft = await agent(DRAFT, { label: 'content-drafter: the cell types sheet', phase: 'Cell types sheet', agentType: 'content-drafter' })
    if (!draft) return { draft: null }
    const check = await agent(CHECK(draft), { label: 'domain-checker: the cell types sheet', phase: 'Cell types sheet', agentType: 'domain-checker' })
    if (!check) return { draft, check: null }
    const correction = await agent(CORRECT(check), { label: 'content-drafter: one correction of the cell types sheet', phase: 'Cell types sheet', agentType: 'content-drafter' })
    return { draft, check, correction }
  },
])
return { freeze, generator, sheet }
