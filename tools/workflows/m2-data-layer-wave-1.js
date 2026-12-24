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
  name: 'm2-data-layer-wave-1',
  description: 'Milestone M2, first wave: the SQLite database with its schema and immutability, and the checklist file format with its validator, each by one implementer in its own worktree',
  phases: [
    { title: 'Implement', detail: 'two implementers in parallel, each in its own git worktree, each runs tools/check.sh' },
  ],
}

const COMMON = `
Milestone: M2, "Data layer" (docs/step-5/plan.md, "Milestones": "Schema, migrations, checklist file format and its validator, the seeding of shipped definitions, repositories, immutability"; its gate is in docs/step-7/gates.md, row M2; its requirements are the section "## M2: Data layer" of docs/step-5/requirements-coverage.md). This call is one task of its first wave. Another implementer works at the same time, in another worktree, on the other task named below: do not touch its files.

Read first, beside what your instructions list: the plan's "Technical choices" and "Data model" (whole), docs/step-5/research/storage.md (the sections your task names), docs/step-7/decisions.md (decisions of the main session on tooling and presentation: they are not requirements, and Arnaud can overrule them), and docs/HANDOFF.md, the paragraphs "Wave 1 of the code, merged" and "Wave 2 of the code, merged" (what exists in lib/ and how a test starts the application).

Rules that your instructions may not hold yet:
- You may commit on the branch of your own worktree (CLAUDE.md, "Git"): commit your finished work there before you report. Never on main, never a merge, never a push.
- No domain value in the code (gate 2 of the plan): no limit, level, duration or text that a diver reads. A test that needs such a value uses a fixture marked as invented, under test/.
- Arnaud, the domain expert, has asked for fewer questions. A point of engineering or of presentation that the plan leaves open is yours to decide: decide it, and list it in your report under "Decisions taken", with the reason, so that the main session records it. Only a diving question (a limit, a procedure, what a step means) goes under "Questions for Arnaud", and you still never guess one.
- Every test that proves a requirement of the milestone writes its number beside the sentence of REQUIREMENTS.md it quotes (python3 -I tools/gate.py M2 lists the requirements that no test names; it is expected to still list the requirements of the tasks that are not yours).
- tools/check.sh must exit 0 in your worktree before you report. It includes a coverage of 85% over lib/, and a file of lib/ that no test loads fails it.
`

const TASK_DB = `You are called as the implementer of this project, in your own git worktree.
${COMMON}
YOUR TASK: the database. Files you own: pubspec.yaml and pubspec.lock (you are the one owner of the dependency files in this wave), build.yaml or other build configuration if the code generator needs one, tools/check.sh ONLY for the step that regenerates the generated database code before the analysis and the tests (the plan, "How step 7 is run": "tools/check.sh regenerates the generated files"; generated files are not committed: add them to .gitignore), tools/coverage-exclusions.txt only for generated files, lib/data/db/** and test/data/db/**, test/data/immutability_test.dart, test/data/migration_test.dart, and a short document docs/step-7/database.md.

What to build, from the plan ("Technical choices": Database, Saving, Immutability; "Data model", whole) and storage.md sections 1, 2, 3 and "First sketch of the entities":
1. One plain SQLite file through drift, on the SQLite library shipped with the application, opened in the durable write mode that storage.md section 2 recommends. Behind an interface of ours, so that tests run on a file database of this machine with no device, and so that nothing outside lib/data/db imports drift.
2. The schema, version 1, for every entity of the plan's "Data model" that is stored: models, units with their hardware options and number of cells, cell types with their levels (each level remembers whether it is the shipped value or was edited), cells (type, manufacture date as a month with or without a day, installation date, position, removal date; the manufacture date can be empty, REQUIREMENTS.md: "When a cell has no manufacture date", and the installation date can be empty too: which installation date a cell created on demand for a past checklist gets is an open question, R2 of docs/step-7/questions-for-arnaud.md, already on Arnaud's list, so do not ask it again and do not fill that date by a rule of yours), checklist definitions (origin, the altered mark, our version, kind, the definition itself as the JSON text of the checklist file format, which the other task of this wave defines: store it as text and do not parse it here), runs (status, the optional reason of an abort, date and time, diver, origin, notes, location, buddy, the frozen copy of the definition, a hash), answers (the four states, a value as an exact decimal stored as a scaled integer with its scale, the cell or the battery it is about, the instant a timer started and the time held), recorded warnings (level, the limit applied, where it came from), and the series of battery values of a unit (a battery is a name, not an entity). Dates are YYYY-MM-DD texts (lib/core/dates). Use the exact decimal type of lib/core/numbers; never a floating point column for a typed value.
3. Immutability in the database itself: triggers that refuse any update or delete of a completed or an aborted run and of everything that belongs to it (answers, warnings), with the one exception that the plan and REQUIREMENTS.md give (an import replaces everything). The plan has already settled how, in "Upgrades", "How an import replaces everything": the whole database file is replaced after it was checked, no row of a completed or aborted run is ever deleted by a statement, "so the triggers need no bypass". So build NO bypass: no flag, table, pragma or method of the database layer that turns the triggers off. Say so in database.md, and test that the interface of the layer offers no such switch and that the triggers hold after the database is closed and reopened. The import itself is milestone M11. test/data/immutability_test.dart lists every run table from the schema itself and fails if one has no trigger, for completed and for aborted runs (requirements CHK-14 and CHK-37: quote their sentences). Your tests also name, as far as the schema carries them and each beside its sentence of REQUIREMENTS.md: DATA-05, MOD-01a, MOD-01b, MOD-02a, MOD-02b and CELL-21.
4. Migrations: the scaffold that drift recommends (the schema of each version kept in the repository, a test that upgrades from each kept version), and test/data/migration_test.dart, which today creates a version 1 database holding a completed and an aborted run and reopens it; say in database.md how the next schema version is added. The hash of a run is the next wave: keep the column, and leave the test of the hashes to it.
5. Saving: one transaction per field change. Give the write of one answer as a function of the database layer and a test that it is durable after the database is closed and reopened. The timing on a device is the next wave.
6. docs/step-7/database.md: the tables and their columns in a table, each with the entity of the plan it stores and the requirement it serves; the triggers; how to add a schema version; the decisions you took.

Not yours in this wave: repositories for the screens, the seeding of shipped definitions, the checklist file format and its validator (lib/data/format: the other task), any screen. Do not change lib/data/settings.

Final report: as your instructions say, and "Decisions taken" (each with its reason), the requirements of M2 that your tests name, and what the next wave needs from you.`

const TASK_FORMAT = `You are called as the implementer of this project, in your own git worktree.
${COMMON}
YOUR TASK: the checklist file format. Files you own: lib/data/format/** and test/data/format/**, the JSON Schema of the format as a file that ships with the application and is published (choose its place and say why), and the specification docs/step-7/checklist-format.md. You do NOT own pubspec.yaml: the other task does. Use only packages that pubspec.lock already holds (dart:convert is enough for JSON); if you believe a new package is needed, do not add it: say so in your report. The same for the line of pubspec.yaml that ships the JSON Schema file as an asset: give the exact line in your report, the main session adds it at the merge; your tests read the file from its path.

What to build, from the plan ("Technical choices": Checklist format, Numbers, Languages; "Data model", whole; "Three gates", gates 1 and 2), storage.md section 4, and docs/content/FORMAT.md, whole: FORMAT.md is the format of the content sheets in which Arnaud validates what a diver reads, and the shipped checklist files will be GENERATED from those sheets by a script (written in the next wave). So the file format must be able to say everything a sheet says. Read the two sheets that exist as drafts, docs/content/sidewinder.md and docs/content/app-texts.md, as the real cases.
1. The format, version 1, not frozen (the plan: "The file format of M2 is not frozen before the content sheets of every unit exist at least as drafts"): our own versioned JSON. A model file holds the model (id, name, the numbers of cells allowed and the default, hardware options, batteries), its worksheets and their columns, its lists (checklist or reminder, our version, the source documents and their revisions), sections, rows in order with their kinds (step, sub-step, note, reminder, header, worksheet), texts with one entry per language and their placeholders, the tick (mandatory or optional), roles, values (type, unit, required or optional, per cell, label, options of a choice), limits (level, side, whether the number itself raises the level, number as a decimal string, unit, source), rules between two answers, durations (number, minimum or maximum, keep going, or the general default), hardware conditions, which worksheet columns a row fills, the texts of the application shown with a row. Stable identifiers as FORMAT.md gives them ("sidewinder.R12"). Also the two other files that FORMAT.md names: the cell types with their levels, the worksheet definitions and the general rules; and the application texts.
2. A draft: FORMAT.md, "Drafts", leaves two things to this specification, decide them: what a file holds where the sheet has an undecided "? (Qn)" (an explicit marker, never a guessed value, so that the application can show the row as not decided), and how a shipped file is tied to the fingerprint of the sealed sheet it was generated from (a draft file carries no fingerprint and says that it is a draft; REQUIREMENTS.md: on a unit that is not validated the application shows a visible notice).
3. In Dart, pure (no Flutter import): the immutable model classes, a strict decoder that validates and returns either the model or a list of errors, each with the JSON path and a message that a person who writes a checklist file can act on (unknown key, wrong type, a decimal that is not exact, an identifier used twice, a reference to a value, a column, an option or a text that does not exist, a maximum duration that offers "keep going", a limit whose unit is not the unit of its value...), and an encoder such that decode(encode(x)) equals x. Numbers of the domain are decimal strings read with the strict parser of lib/core/numbers, never doubles. How many decimals a typed value accepts (decision D21 of docs/step-7/decisions.md): a value may carry an optional largest number of decimals; where it carries none, the application accepts up to two, whatever the unit. The format only carries that key: no count per unit is written in the code.
4. Where a checklist comes from is never taken from the file (plan, "Data model": "A checklist read from an imported file is always marked "imported", whatever the file says"): the format has no field that a file could use to claim that it is shipped; say in the specification how the origin is given by the caller.
5. The JSON Schema of the format, and a test that every fixture accepted by the decoder is accepted by the schema's own rules as far as you can check them without a new package (if you cannot check the schema without one, say so and test what you can: that the schema file is valid JSON, names every key the decoder knows, and no other).
6. Tests under test/data/format/, with fixtures marked as invented (no real limit of a rebreather; you may use the structure of the Sidewinder sheet and invented numbers): a full model file that uses every feature; one malformed fixture per error message; the round trip. Requirements of M2 that your tests name: FIELD-01, FIELD-02, FIELD-03, FIELD-08, MOD-03, MOD-04, MOD-05 as far as the format carries them (quote the sentences of REQUIREMENTS.md).
7. docs/step-7/checklist-format.md: the specification, key by key, with one complete example file (invented values), what version 1 leaves open, and a table "sheet key of FORMAT.md, where it goes in the file" that covers every key of FORMAT.md's tables of keys, so that the generator of the next wave can be written from it. List every thing that a sheet can say and the format cannot yet.

Not yours in this wave: the generator from the sheets (a Python script, next wave), the database (lib/data/db: the other task), any screen.

Final report: as your instructions say, and "Decisions taken" (each with its reason), the requirements of M2 that your tests name, what a sheet can say that the format cannot yet, and what the next wave needs from you.`

phase('Implement')
const [db, format] = await parallel([
  () => agent(TASK_DB, { label: 'implementer: database schema and immutability', phase: 'Implement', agentType: 'implementer', isolation: 'worktree' }),
  () => agent(TASK_FORMAT, { label: 'implementer: checklist file format and validator', phase: 'Implement', agentType: 'implementer', isolation: 'worktree' }),
])
return { db, format }
