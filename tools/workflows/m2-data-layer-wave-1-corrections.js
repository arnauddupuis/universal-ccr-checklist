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
  name: 'm2-data-layer-wave-1-corrections',
  description: 'Milestone M2, first wave: one correction round per branch, by the same implementer in its existing worktree, from the findings of the four reviews',
  phases: [
    { title: 'Correct', detail: 'two implementers, each back in its own worktree, each runs tools/check.sh' },
  ],
}

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const REV = ROOT + '/docs/step-7/reviews/m2-wave-1/'

const COMMON = (worktree, branch, last) => `You are called as the implementer of this project, for the CORRECTION ROUND of a task of milestone M2, first wave ("Data layer"; docs/step-5/plan.md, "Milestones"; docs/step-7/gates.md, row M2).

You are NOT given a new worktree. Work in the existing worktree of that task: ${worktree} (branch ${branch}, last commit ${last}; main is at 411b95f and is an ancestor of the branch, so your first check passes there). Run every command from that folder. A new session has no generated files: run "flutter pub get" first, and tools/check.sh regenerates the rest.

The brief of the task as it was given: tools/workflows/m2-data-layer-wave-1.js in that worktree (the text COMMON and the task text). Its rules still hold: you commit on that branch only (new commits, never amend, never a merge, never a push); no domain value in the code; tools/check.sh must exit 0 before you report; every test that proves a requirement names it beside the sentence of REQUIREMENTS.md it quotes.

Two reviewers that did not write the code read your commit. Their reports are files of the MAIN checkout, which you read and never write: the paths are given below. The main session has sorted their findings: the list below says which ones you correct, and how where there was a choice. Read each finding whole in its review before you correct it: the review gives the evidence, the probe and the correction recommended. Where the list below and a review disagree, the list below wins. Correct nothing that is not in the list: the rest is kept for the second wave or for a later milestone (${REV}README.md says where each one went).

Arnaud, the domain expert, has asked for fewer questions (decision D20 of docs/step-7/decisions.md). A point of engineering is yours to decide: decide it and list it under "Decisions taken". Only a diving question that no file answers goes under "Questions for Arnaud".

For each finding you correct, add the test that would have caught it, and say in your report how you know that the test fails without the correction (run it against the code before your correction, or against a deliberate fault, and give the output). A reviewer will run the original probes again on your last commit: a finding is closed when its probe fails, not when you say so.

Final report: as your instructions say; then one line per finding of the list below (corrected: the commit and the test; or not corrected: why); "Decisions taken"; what you changed in a shared file; "Questions for Arnaud" or "none".
`

const DB = COMMON(ROOT + '/.claude/worktrees/wf_99638254-8b2-1', 'worktree-wf_99638254-8b2-1', '4f60c44') + `
YOUR TASK: the database (lib/data/db, its tests, docs/step-7/database.md, and the shared files the first brief gave you).
The reviews: ${REV}review-database-schema.md (called "schema" below) and ${REV}review-database-layer.md (called "layer" below).

The schema of version 1 may still be changed and dumped again: no tester holds data yet. Keep it version 1.

FROM THE SCHEMA REVIEW
- M1, a rebuild of the table runs wipes the closed runs. Two things.
  (a) Try this first and report the result: with foreign keys on, does "DROP TABLE runs" fail loudly once the children of a run (answers, answer_values, recorded_warnings) no longer have ON DELETE CASCADE towards it? If it does, remove those cascades, so that the mistake cannot happen silently, and make the one legitimate deletion of a run and its rows (cancelling a run in progress: REQUIREMENTS.md, "a cancelled checklist is not recorded") delete the children explicitly, in one transaction, with a test. If it does not, keep the cascades and say what you observed.
  (b) Write in docs/step-7/database.md, "Adding a schema version", the procedure for a migration that must rebuild a run table, taken from drift's own documentation (read it in the pub cache: the package's doc, its migration API and code comments; quote the file and the lines you rely on): how foreign keys are handled around the rebuild, the check that no foreign key is violated before they are set on again, the triggers and the view battery_values dropped and recreated. Then PROVE the procedure now, with a test that really rebuilds the table runs through drift, as a migration would, on a file that holds a completed and an aborted run with answers, values and warnings, and compares EVERY row of every run table before and after, and finds every trigger and the view again. The source check of the test "no bypass" then needs one narrow exemption for the place where a migration handles foreign keys: name that one place, and make the test fail on any other.
- M2: lines 51 and 92 of database.md claim more than the schema does. Correct the two sentences so that they are true: the run tables are protected on any connection; what a run points to is protected by foreign keys, so only on a connection that has set them, which the application's connection always does. Add NO trigger for this now: what a closed run freezes is one item of the second wave.
- M3: a completed or aborted run must hold the frozen copy of the cell-type levels: a CHECK that refuses to close a run without cell_types_json (an empty JSON array where a checklist has no cell level, never NULL). The fixtures set it; a test that a closed run without it is refused.
- S2: a value may only point to a cell of the unit of its run: a trigger on insert and on update, and a test (it is what MOD-02b says).
- S3: the mark "altered" of a run is copied from its definition when the run starts, never taken from the caller. Test it with an altered definition.
- S4: the test of the gate also takes as a run table every table that has a column run_id or answer_id, declared as a foreign key or not, and fails on such a column that is not a foreign key. Make the check of the triggers look at the WHEN clause, not only at two words in the text.
- S5: a run cannot start on a definition of kind reminder, nor on a definition of another model than the model of its unit. A trigger or a check, and tests.
- S6: a run is never inserted as completed or aborted: it starts in progress and is closed by an update.
- R1: the CHECKs of dates and of times refuse a date or a time that does not exist.
- R2: the number of cells of a unit cannot go below a position that one of its cells holds.
- R3: recorded_warnings gets the guard that answer_values got in 4f60c44.
- R5: the view battery_values reads completed and aborted runs only (a run in progress can still be cancelled, and "a cancelled checklist is not recorded, and so it is not in the statistics"). Say it in database.md.
- R6: one folder for the generated test helpers in build.yaml, tools/check.sh and .gitignore.
- NOT yours now: S1, R4, R7.

FROM THE LAYER REVIEW
- M1: a refusal is classified as "closed run" from the SQLite error itself (its result code and the start of its message), never from the whole text of a drift error, which holds the values of the statement. Test the case of the review.
- M2: no drift type leaves the interface. Errors are mapped to exceptions of local_database.dart (a run is already in progress; a closed run; a constraint, with its kind; anything else as a database failure that keeps the type and the stack of its cause but not a drift type in its API), each method says what it throws, and the tests name the type instead of throwsA(anything).
- M3: a test that a write that fails in the middle leaves nothing behind (the test of the review), for saveValue and for recordWarning.
- M4: the readers that the plan's "Data model" implies and that the repositories of the next wave need: a model with its numbers of cells and its options, the list of models, the units, the definitions of a model, the runs of a unit, the cell types with their levels. MOD-01a and MOD-02b are then proven with two units and two models: what belongs to one is not returned for the other. Update the pinned list of methods of the immutability test.
- M5: CELL-21 with a second unit that has a battery of the same name, and runs of different dates entered out of order.
- M6: migration_test.dart quotes the sentences of REQUIREMENTS.md beside CHK-14 and CHK-37.
- S1: every write method is tested for last_changed_at. S2: the durability test reads the value from a second, independent connection before the first one is closed. S3: the opener reads back the journal mode and the synchronous level and throws when they are not the durable ones. S4: the "no bypass" test reads every execute and every custom statement, whatever its quotes, and a test forbids any file outside lib/data/db to import a file of lib/data/db other than the interface, the opener and the value types. S5: the test of the temporary folder asserts the folder, and the comment says what the parameter really does. S6: the value types are deeply immutable and have value equality. S7 is R6 above.
- R2: the coverage exclusion is as narrow as the line of .gitignore. R4: the decision "no drift_flutter" in database.md gives the true reason (what the review found in that package).

ONE VOCABULARY WITH THE FILE FORMAT. The other task of this wave defines the checklist file format (lib/data/format, not in your worktree). Where the database stores a word that comes from a checklist file or from the cell types file, it stores the word of the format, exactly: the level (info, warning, critical), the side (low, high), the kind of a list (checklist, reminder), the origin of a checklist (shipped, created, imported), the kind of a cell (galvanic, solidState: your schema says solid_state today, change it), the kind of the source of a limit (printed, manual, requirements, arnaud, proposed, user), and the unit (mV, V, bar, %, s, min, h, months, years). Say so in database.md, with the list. The words that are only the database's own stay as they are (the status of a run, the state of an answer, the origin of a run). Whether a CHECK lists the kinds of source and the units, or the column stays free text, is yours to decide; a test that pins the two vocabularies together is written by the main session after the merge.
`

const FORMAT = COMMON(ROOT + '/.claude/worktrees/wf_99638254-8b2-2', 'worktree-wf_99638254-8b2-2', '06729ca') + `
YOUR TASK: the checklist file format (lib/data/format, test/data/format, the JSON Schema, docs/step-7/checklist-format.md).
The reviews: ${REV}review-format-says.md (called "says" below) and ${REV}review-format-decoder.md (called "decoder" below).

THE RULE THAT DECIDES EVERY NEW REFUSAL. The shipped files are generated from the content sheets, so the format must accept everything that a sheet accepted by "python3 -I -B tools/content/sheet.py check" can say. Before you make the decoder refuse something that it accepts today, find the check of docs/content/FORMAT.md (its numbered checks) or the line of tools/content/sheet.py that refuses the same thing on a sheet, and cite it in a comment beside the refusal and in the specification. If no check of the sheets refuses it, do NOT refuse it: leave it accepted and add it to a list "Accepted today, to decide" in the specification, with the case. This rule does not apply to what is not content: a file that would crash, hang or exhaust the decoder, a text that cannot be displayed safely, a model that the encoder cannot write back. Those are refused.

FROM THE "SAYS" REVIEW
- M1, the draft notice fails open. The state of the sheet behind a loaded file is one of THREE cases, never a boolean: sealed, draft, or none. A file read as shipped must carry a sheet: without one it is refused. A created or an imported file has none by design. Replace isDraft by that state; nothing in lib/data/format decides what the application shows for each case, and the specification says that only "sealed" may ever count as validated by Arnaud. Tests of each case.
- M2: a kind of source "user", allowed whatever the origin of the checklist, for a limit, a rule, a duration or a formula that the user wrote or changed. A file read as created keeps its sources. A file read as imported still loses them, as today. The specification gets a table: for each origin of a checklist, what a recorded warning can say about where its limit came from.
- M3: the test of the hard rows says exactly what it keeps and what it changes; no invented rule on a row that has none; the part WP5 as the sample sheet has it; row R37 added.
- M4: no number of a sheet in a message of lib/ ("1.25" is a printed limit of the Sidewinder sheet): use numbers that are on no sheet, and add a test that greps lib/data/format for the numbers of the limits and durations of the sheets of docs/content if you can do it simply.
- M5, S2, S5, S7: add to "What a sheet can say and the format cannot yet" and to "What version 1 leaves open": Holds as a choice or a battery; a unit of depth that follows the Metric or Imperial setting (REQUIREMENTS.md: "the Imperial setting only changes depths to feet"); that no key of a sheet feeds maxDecimals; a number of cells that depends on an option; a hardware condition on two options.
- M6: the fixture has two lists of kind checklist, so that MOD-03 is proven. M7: the test of MOD-05 claims only what it proves, "as far as the format carries it".
- S1, the questions that are not in a value: an optional key "questions" (a list of question identifiers) on the model, a list, a section and a row, allowed in a draft only, so that the application can show that a row, its place or its existence is not decided. In the specification, say what the generator puts there (the Questions line, and the "? (Qn)" of Source, Place and Kept).
- S3: when the sheet of an imported or created file is dropped, the notice says which state was dropped.
- S4 and S6: sentences of the specification only. The three checks that tools/check.sh must run once the generator exists (the fingerprint against docs/content/VALIDATIONS.md, a public release built from sealed files only, the versions of the lists against the validation line), named as not built yet. And what an imported file can still say about a manufacturer's document, named as a point of milestone M8.

FROM THE "DECODER" REVIEW
- M1: no value of the file is ever written whole into a message: describe its type, cut a scalar to a few dozen characters. A test at a depth of 10000.
- M2: the scanner of duplicate keys builds a path only when it finds a duplicate, and a file nested deeper than a bound is refused before any other work, with its own kind of error. The bound is an engineering number of the format, not a domain value: choose it well above what the format nests, name it as a constant, say it in the specification. A test that a 200 KB file of brackets is refused quickly.
- M3: a decimal that is too long, or that does not fit the scaled 64-bit integer the database stores (lib/core/numbers), is refused before it is parsed, with a message.
- M4: an error always points to the element of the file it is about, also after a bad element in the same list; no false error follows a bad element. A test with two bad elements in one list, for limits, durations, parts and definitions.
- M5: the rules of a worksheet are checked like the rules of a row: units, a column compared with itself, a column of printed text.
- M6: one malformed case per MESSAGE, not per kind of error: every line of the list of the review, and a test that fails when a message of the decoder is produced by no case (if the messages can be listed; otherwise say how you made sure).
- M7: a model that the classes allow can always be encoded and decoded back to an equal model: the constructors refuse what the format cannot write (one divisor exactly, no negative number, a fingerprint exactly when sealed, part or own and never both), with tests.
- S1: equal models are encoded to the same bytes: one canonical order for the languages and for every unordered list. The hash of a run and the comparison of generated files in the next wave rest on it. A test.
- S2: the model is deeply immutable.
- S8: ONE entry point that decodes a model file and checks its references to the cell types file and to the application texts file; the function that decodes alone is not public, or says in its first line that it does not check them.
- S10: the validator of the test follows JSON Schema on "integer", and the test that every keyword is known walks the whole schema.
- R1, R4, R6, R9: the messages (no internal prefix, no empty list printed, a byte order mark named); the scanner is private or never throws; the specification says which parser reads the numbers and why not the parser of typed numbers; whether a formula needs a source in a shipped file, decided from FORMAT.md.
- S3 (characters): refuse in any text the C0 and C1 control characters other than the line feed, a lone surrogate, and the characters that override or isolate the direction of the text (U+202A to U+202E, U+2066 to U+2069); a text made only of characters that show nothing is empty. Do not refuse a zero-width joiner, a zero-width space or a direction mark inside a text: a user's own checklist can be in any language.
- S4, S5, S6, S7, S9, S13 and R3 (a rule that names itself or a value of another list; a formula that divides itself or a text column; twice the same item in a list; a header value with a limit; whole numbers without an upper bound; a low limit above a high limit of the same level, and two identical limits; an unmatched brace in a text): apply THE RULE above to each, one by one. In your report, a table: the case, the check of FORMAT.md or the line of sheet.py, refused or left accepted.
- S11 and S12: sentences of the specification (the differences between the schema and the decoder that are by design; that a column filled by two rows is allowed by check 33 of FORMAT.md and that what the worksheet shows then is left to milestone M6).

ONE VOCABULARY WITH THE DATABASE. The other task of this wave stores, for what comes from a file, the words of your format exactly as the file writes them: the level, the side, the kind of a list, the origin of a checklist (shipped, created, imported), the kind of a cell, the kind of a source (with "user"), the unit. Give in the specification one table of these words, so that a test written by the main session after the merge can pin the two together. Do not rename a word that the file already writes.
`

phase('Correct')
const [db, format] = await parallel([
  () => agent(DB, { label: 'implementer: database, correction round', phase: 'Correct', agentType: 'implementer' }),
  () => agent(FORMAT, { label: 'implementer: checklist file format, correction round', phase: 'Correct', agentType: 'implementer' }),
])
return { db, format }
