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
  name: 'm3-rules',
  description: 'Milestone M3, the rules that judge a run: a written specification with its decision tables, checked against REQUIREMENTS.md by a domain-checker before any code; then the engine built from the tables; then the closing of a run, the shipped levels test and the mechanical checks of gate 2, all in one worktree',
  phases: [
    { title: 'Specification', detail: 'one implementer writes docs/step-7/rules.md with its decision tables, no code' },
    { title: 'Domain check of the specification', detail: 'one domain-checker compares every rule and every row with REQUIREMENTS.md' },
    { title: 'Engine', detail: 'an implementer, in the same worktree, corrects the specification and builds lib/rules from its tables' },
    { title: 'Closing a run and gate 2', detail: 'an implementer, in the same worktree, wires the rules to the closing of a run and writes the three mechanical checks' },
  ],
}

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const SP = '/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/63c04285-a8f0-4056-97cf-34125324bddc/scratchpad/'

const COMMON = (scratch) => `
Milestone: M3, "Rules and shipped cell types" (docs/step-5/plan.md, "Milestones": "Limits with two sides and three levels, the most conservative of two limits, the rule between two answers, cell age rules, linearity, kinds of duration; the shipped cell-type file"; gate: "Table-driven tests where each row names its requirement. A test asserts each shipped level against its requirement (CELL-11b to CELL-18) and the default of FIELD-10. The mechanical checks of gate 2."; docs/step-7/gates.md, row M3, gives the files). Its requirements are the section "## M3: Rules and shipped cell types" of docs/step-5/requirements-coverage.md (46 rows). Milestones M0 and M2 have met their gates.

These rules decide what a diver is told about his oxygen cells before a dive: below which millivolts a cell is a warning or a critical warning, when a cell is too old, when the linearity is too low. A rule that is one step off (a "below" for an "at or below", a level too low, a month for a year, a value rounded instead of cut) is the gravest defect this project can have. REQUIREMENTS.md is the source, sentence by sentence; nothing comes from what you know about rebreathers.

Read first, beside what your instructions list: REQUIREMENTS.md whole again, and in it "### Fields", "### Linearity worksheet" and "### O2 cells" line by line; the plan's "Data model" and "Three gates" (gate 2: "No domain value in the code"); docs/HANDOFF.md, the section "Milestone M2 has met its gate" with its list "Kept for later from M2, by milestone" (the lines "Before M3 records its first warning"); docs/step-7/decisions.md, D20 to D34; docs/step-7/checklist-format.md (the format of the three checklist files: a model file, the cell types file, the application texts file; the rules READ these files, as decoded by lib/data/format); docs/content/cell-types.md and its reading copy docs/step-7/views/cell-types.view.md (the first draft of the sheet that the cell types file is generated from: 2 cell types, 9 levels, the worksheet definition, 9 general rules; a DRAFT, not validated by Arnaud; some of its values are "? (Qn)", not decided); docs/step-7/database.md, "What a closed run freezes" and the section on recorded warnings; docs/step-7/seeding.md, "Which read judges a value".

What exists that the rules use: the decoded files (lib/data/format/format_model.dart: Limit with BoundLimit and ToleranceLimit, AnswerRule, StepDuration, CellLevel, GeneralRule, WorksheetPart and Formula, Decided/Known/Undecided for a value that the sheet has not decided); exact decimals (lib/core/numbers/exact_decimal.dart: never a double for a value of the domain); dates (lib/core/dates/calendar_date.dart); a run's frozen copies decoded from its own row (decodeFrozenRun, lib/data/seeding/frozen_copies.dart), its answers, its values with the copy of the cell each is about, and the cells of its unit with their dates (lib/data/db/local_database.dart).

DECISIONS OF THE MAIN SESSION FOR THIS MILESTONE (they will be recorded as decision D35; they are not for you to reopen; if one cannot be done as written, stop and report):
A. The rules are PURE functions, in a new folder lib/rules, pure Dart: no Flutter import, no database, no clock, no file. Everything they need is passed in, the date included (the gate of M4 tests today and a run dated in the past). Every warning that REQUIREMENTS.md names for a run must be computable from: the run's decoded frozen copies (its checklist, the cell types with their levels as they applied, the general rules, the worksheet definition), its answers and values, the cells that its values are about with their type and their dates, and the date of the run. If you find a warning that cannot be computed from those, say which and why: do not add a hidden input.
B. One function judges a whole run and returns its warnings. A screen will call it at every change (milestone M5); the closing of a run writes its output inside the closing transaction. So a warning is never recorded while a value is being typed, and nothing ever has to withdraw one.
C. A limit, a level, a duration or a rule that the sheet has NOT decided (an Undecided of the format) is never judged with a default: the result says "not judged", with the question that it waits for. A value that is missing gives no warning about its range (whether a missing mandatory value stops the completion is milestone M7).
D. No domain value in lib/rules (gate 2): no limit, level, duration, percentage, divisor, number of months, day of the month, or text a diver reads. Every such number comes from the decoded files. A lint of tools/check.sh will refuse numeric literals in lib/rules (stage 4 writes it): write the code so that it needs none beyond what plain arithmetic on indexes requires, and say which literals remain and why.
E. Dates are calendar arithmetic with no clock. When a limit counted in months or years falls on a day that does not exist (18 months after the 31st of August), the limit is the LAST day of that month: the earlier of the two candidates, so the warning never comes late. When the manufacture date has no day, REQUIREMENTS.md says where the count starts: read that number from the general rule of the file, not from the code.
F. The linearity and every other computed value use exact arithmetic on decimals. REQUIREMENTS.md: "The coefficient is shown as a percentage with 2 decimals", "That value is cut, not rounded: 74.996 is shown as 74.99 and raises the critical warning", and the limit is judged on the value as shown. The number of decimals, the word cut or rounded, the divisor and the limit all come from the file.

Rules that your instructions may not hold yet:
- A new worktree has no packages, no generated code and no generated checklist files: run "flutter pub get", then tools/check.sh once (it generates everything).
- YOUR SCRATCH FOLDER, yours alone: ${scratch} (create it). Every copy, fault and log goes there. Never write or delete anything else under /tmp or under the session scratchpad, and never write in the main checkout ${ROOT}: every path you write starts with your worktree or with your scratch folder. Check the path before each write.
- You may commit on the branch of your worktree (new commits; never amend, never a merge, never a push; nothing on main).
- SCHEMA VERSION 1 OF THE DATABASE IS CLOSED (decision D30): no change of lib/data/db/schema.drift, of drift_schemas/**, of the canonical form of the hash, nor of the kept file. The checklist file format may only grow (decision D31): the decoder may come to accept more, never less. docs/content/** (the sheets) and tools/content/** are not yours.
- Arnaud, the domain expert, has asked for fewer questions (decision D20). An engineering or presentation point is yours to decide: decide it and list it under "Decisions taken" with its reason. A DIVING question that no file answers (what a rule means for a diver, which of two readings of a sentence of REQUIREMENTS.md is right) is never guessed: it goes under "Questions for Arnaud", the rule is written "not decided" in the specification, and the code returns "not judged" for it.
- A test that proves a requirement names it beside the sentence of REQUIREMENTS.md it quotes; never name a requirement of ANOTHER milestone in a test title (tools/gate.py counts it as proven wherever a test names it). A rule test uses fixture values marked as invented; only the test of the shipped levels asserts real values, each against its quoted sentence.
- For each thing you build, a test that fails without it; say in your report how you know (a deliberate fault in a copy in your scratch folder, and what the test printed).
- tools/check.sh must exit 0 in your worktree before you report.
`

const T_SPEC = `You are called as the implementer of this project, in your own git worktree.
${COMMON(SP + 'm3-specification')}
YOUR TASK, stage 1 of 4: the SPECIFICATION of the rules, with its decision tables. NO CODE in this stage: no file under lib/ or test/. One new document: docs/step-7/rules.md. Other implementers will work in this same worktree after you; a domain-checker reads your document before any of them writes code.

docs/step-7/rules.md holds:
1. The inputs and the output of the function that judges a run (decisions A, B, C): what goes in, named by the classes of the format and of the database layer that exist today; what comes out: for each warning its level, what it is about (the step, the value, the cell), the limit that was applied (a bound or a tolerance, its number, its unit, whether the value exactly at the number raises it) and where that limit came from (a printed limit of the checklist, a level of the cell type, a general rule; edited by the user or not), in a form that the table of recorded warnings of the database can hold as it is (docs/step-7/database.md; the handoff asks for ONE convention for the key of a limit, which has no identifier in the format, and for its source: propose it here); and the list of what was "not judged", each with its question.
2. One section per rule. For each: the requirement numbers it answers (from the section M3 of docs/step-5/requirements-coverage.md), the sentences of REQUIREMENTS.md quoted exactly with their line numbers, which keys of which file give its numbers (never the numbers themselves, outside the quoted sentences), and the rule in plain words with every edge named: the value exactly on the limit; a value with more decimals than the limit; a missing value; an undecided limit; two limits on one value. The rules, at least: a value against a bound and against a tolerance; three levels, and the highest one that a value raises; "the most conservative of the two applies" when a checklist prints its own range and the cell type has its own levels (read the example of REQUIREMENTS.md, the FX CCR at 8.8 mV, and say exactly what the function returns for it); which levels of the cell types file apply to a cell of a given type, and what applies to a solid state sensor (the four sentences of REQUIREMENTS.md on it: read them one by one and say, for each, how the FILE carries it and what the function does; if the file as generated from today's draft sheet cannot carry one of them, say so); the age of a cell from its installation and from its manufacture date, the date without a day, the last day of a month (decision E), a cell without a date; the linearity of a cell (decision F): the formula as the worksheet definition of the file gives it, the value as shown, the limit judged on the value as shown, what happens with a reading of zero or with no reading in air; a tolerance between two columns of a printed table, with the value exactly on the tolerance (REQUIREMENTS.md: "a value exactly on the tolerance is inside it"); a rule between two answers of one run; a failed step, optional or mandatory; the durations: minimum, maximum, the default of a role taken from the general rules, whether "keep going" is offered; a step with a limit to confirm and a value to record whose value is left empty.
   Requirements of the section M3 that are about a screen, a field type or a statement and not about a judgement (for example that the cells are entered in the order of the dive computer, that the worksheet is a field type, that the application does not adjust for the purity of the oxygen): say for each what M3 can prove of it in lib/rules or in the files, and what is left to which later milestone. Do not stretch a rule to cover them.
3. For each rule, a DECISION TABLE in Markdown that a test will copy row by row: the requirement, the input (with INVENTED values, marked as invented: never a real limit of a rebreather; choose numbers that are on no sheet), the expected output. Enough rows to pin every edge named in the rule, on both sides of each limit.
4. A section "Open points": every place where a sentence of REQUIREMENTS.md can be read two ways or says nothing, each with the two readings and what the rule does meanwhile ("not judged", or the reading that warns MORE, said as such). And a section "What the draft sheet leaves undecided": the "? (Qn)" of docs/content/cell-types.md that a rule meets, and what the function returns for each today.

Final report: as your instructions say; "Decisions taken"; "Questions for Arnaud" or "none". In the structured answer: the absolute path of your worktree, its branch, your last commit, and that report.`

const T_CHECK = (prev) => `You are called as the domain-checker of this project.

WHAT TO CHECK: the specification of the rules of milestone M3, a new document, BEFORE any code is written from it: ${prev.worktree}/docs/step-7/rules.md (in the git worktree of the implementer who wrote it, at commit ${prev.lastCommit} of branch ${prev.branch}; the implementer has finished; read the files there, write nothing there). The rules it describes will decide what a diver is told about his oxygen cells: below which millivolts a cell is a warning or a critical warning, when a cell is too old, when its linearity is too low. The code and its tests will be written from this document's rules and decision tables, row by row: a mistake that you let through becomes a tested mistake.

The source is REQUIREMENTS.md of that worktree, sentence by sentence ("### Fields", "### Linearity worksheet", "### O2 cells", and what "### Pre-configured checklists" says of limits and tolerances), with the answers of Arnaud recorded in docs/step-5/plan.md ("Answers from Arnaud": A1, A2 to A6, A15 to A17 and their follow-ups). The requirements of the milestone: the section "## M3: Rules and shipped cell types" of docs/step-5/requirements-coverage.md. The sheet of the cell types (docs/content/cell-types.md) is a DRAFT that Arnaud has not validated: it is not a source; where the specification leans on it, check the sentence of REQUIREMENTS.md behind the row.

Check ONE BY ONE, each with a status and its source:
1. Every quoted sentence: is it exactly in REQUIREMENTS.md, at the line given (check by script: every quotation of the document against the file)?
2. Every rule: does it say exactly what its sentences say, no more and no less? Look hardest at: the side of each limit (below, at or below, above, at or above: what happens to a value exactly on the number); the level of each case (info, warning, critical); "the most conservative of the two applies" and the example of the FX CCR at 8.8 mV; the four sentences on solid state sensors (which levels apply to them and which do not); the ages (12 months and 18 months, from which date each; the 5 years; the date without a day; "past its age limit" against "at the limit"); the linearity (the divisor, the percentage, two decimals cut and not rounded, the limit judged on the value as shown, "no warning level above 75% and no rule for a result above 100%"); the tolerance of the FX CCR tables ("a value exactly on the tolerance is inside it"; "a reading outside the printed tolerance is a warning"); the failed step (optional: a warning; mandatory: a critical warning); the two default durations and their kinds; what never blocks ("The application does not block").
3. Every row of every decision table: recompute the expected output yourself from the rule and from the sentence, with a script of your own for the arithmetic (the linearity, the dates): a row whose expected output is wrong is the gravest finding; give the row, the sentence, and the right output. The inputs of the tables must be INVENTED values: a real limit of a sheet or of REQUIREMENTS.md used as an input of a rule test is a finding (the rule must not be tested only where the real number sits), except in the sentences quoted.
4. The other way round: every sentence of those sections of REQUIREMENTS.md that states a rule about a value, a level, an age, a duration or a failed step: is it in the specification, as a rule, as an open point, or as left to a named later milestone? List what is missing.
5. The open points: is each one really open (no sentence of REQUIREMENTS.md and no answer of Arnaud decides it)? Does the specification decide, somewhere, a point that is open? Does a question say more than his words? Decision D20 of docs/step-7/decisions.md: only what is his to answer is a question for him.

Report: the counts (sentences checked, rules, table rows: how many right, how many wrong), then the findings sorted: a wrong expected output or a wrong rule; a missing rule; an open point presented as decided, or a decided point presented as open; other. Each with the place in the document, the sentence of REQUIREMENTS.md, and what is right. No "Questions for Arnaud" of your own unless no file answers a diving point that the specification needs.

The author's report, for what it claims (trust none of it):
---
${prev.report}
---`

const T_ENGINE = (prev, check) => `You are called as the implementer of this project, for the NEXT task in an existing worktree.
${COMMON(SP + 'm3-engine')}
You are NOT given a new worktree. Work in this one: ${prev.worktree} (branch ${prev.branch}, last commit ${prev.lastCommit}). The implementer of stage 1 wrote the specification docs/step-7/rules.md there and has finished; main is an ancestor of the branch, so your first check passes. You are now the one owner of that branch.

YOUR TASK, stages 2 and 3 of 4: correct the specification, then build the rules from it. Files you own: docs/step-7/rules.md, a new folder lib/rules/** (pure Dart), test/rules/**. Nothing under lib/data, lib/startup, lib/ui, tools, docs/content.

FIRST, the specification. A domain-checker that did not write it compared it with REQUIREMENTS.md, rule by rule and row by row. Its report is below. For each finding: correct docs/step-7/rules.md where the checker is right (a wrong expected output, a wrong side or level, a missing rule, an open point presented as decided); where you think the checker is wrong, change nothing and say why, with the sentence of REQUIREMENTS.md. A diving point that stays open after that is written "not decided" in the document, goes under "Questions for Arnaud" in your report, and the code returns "not judged" for it. Commit the corrected specification before you write code.

THEN, the engine, in lib/rules (decisions A to F above): the function that judges a run, and the smaller pure functions that it is made of (a value against a bound and a tolerance; the levels that apply to a cell; the age of a cell at a date; the linearity; a rule between two answers; a failed step; the duration of a step), each with its types (immutable, value equality; exact decimals and calendar dates only). The output is what the specification describes: the warnings, each with the limit applied and where it came from, and what was not judged.
The tests, in test/rules/: ONE table-driven test per decision table of the specification, each row of the table a row of the test with its requirement and its quoted sentence (the gate: "Table-driven tests where each row names its requirement"); the rows of the test and of the document must be the same rows: write a test that reads docs/step-7/rules.md and fails when a row of a table of the document is not a row of a test, or the reverse (so that the document cannot drift from what is tested). Then a test of the whole function on a run built from the invented fixtures of test/data/format/fixtures.dart (a checklist with limits, a worksheet, cells of two types and of several ages), and one on the REAL generated files of assets/checklists/ decoded as shipped, which asserts no real value: only that the function runs on them, returns "not judged" for exactly the limits and levels that the draft leaves undecided, and never throws.
Every requirement of the section M3 that a rule answers is named by a row, beside its sentence. For a requirement of the section that the specification leaves to a later milestone or that no rule can prove, name no test: list it in your report with what is missing, so that the main session gives it a test, a later milestone or a line of tools/gate-exceptions.txt.

NOT yours: the closing of a run in the database layer, the test of the shipped levels against REQUIREMENTS.md, the lint and the other mechanical checks of gate 2 (the next implementer in this worktree), any screen.

Final report: as your instructions say; one line per finding of the checker (corrected, or not and why); the public functions of lib/rules with their signatures; the numeric literals that remain in lib/rules and why; "Decisions taken"; the requirements of M3 named by your tests and those that are not; "Questions for Arnaud" or "none". In the structured answer: the absolute path of the worktree, its branch, your last commit, and that report.

The domain-checker's report on the specification:
---
${check}
---`

const T_WIRE = (prev) => `You are called as the implementer of this project, for the LAST task in an existing worktree.
${COMMON(SP + 'm3-closing-and-gate-2')}
You are NOT given a new worktree. Work in this one: ${prev.worktree} (branch ${prev.branch}, last commit ${prev.lastCommit}). Two implementers worked there before you and have finished: the first wrote the specification docs/step-7/rules.md, the second corrected it and built lib/rules with its table-driven tests. main is an ancestor of the branch. You are now the one owner of that branch. The report of the second implementer, for what you must know (the public functions of lib/rules, the literals that remain, the requirements that no test names yet):
---
${prev.report}
---

YOUR TASK, stage 4 of 4: the closing of a run with its warnings, and the mechanical checks of gate 2. Files you own: lib/data/db/** (code only: NO change of schema.drift, of drift_schemas, of the canonical form of the hash, of the kept file; tools/check.sh fails on a changed schema), lib/data/repositories/**, lib/data/seeding/** , lib/startup/** , their tests, test/rules/** for the two tests named below, tools/check.sh ONLY for the lint of point 3, docs/step-7/database.md, docs/step-7/rules.md (a section on the closing), docs/step-7/gates.md (the row M3, if a file name changes). lib/rules is yours only for what the lint or the closing needs.

1. A run is closed WITH its warnings, in one transaction (decision B; the handoff, "Before M3 records its first warning"). The database layer cannot depend on lib/rules. So: completeRun and abortRun take the warnings to record and write them inside the transaction that closes the run, before its hash is computed (the warnings are part of the hash); a failure leaves the run in progress with no warning written. A repository of lib/data/repositories (the counterpart of RunStarter) is the ONE way the application closes a run: it reads the run, decodes its frozen copies, calls the function of lib/rules with the date of the run, turns its output into the rows of the database with the ONE convention of docs/step-7/rules.md for the key and the source of a limit, and closes. A source test refuses any other caller of completeRun and abortRun in lib/ (as one does for startRun). Whether recordWarning stays as a method of the layer for its own tests or goes is yours to decide, with the reason: no code of lib/ outside the layer may record a warning on a run in progress. A warning of level "critical" never stops the closing (REQUIREMENTS.md: "A critical warning is recorded but does not prevent the checklist from finishing"), and neither does a "not judged". An abort is never stopped by its warnings nor by its reason (the handoff, "M5 and M7"). Tests: a run with values on both sides of its limits is closed, and its recorded warnings are exactly the output of the rules, read back from the database and from a reopened file; the hash matches; a closing that fails in the middle (a fault injected in the transaction) leaves no warning; closing twice records nothing twice; an aborted run records its warnings too (REQUIREMENTS.md: "Its values count in the statistics").
   The kept file of schema version 1 holds closed runs with warnings written by the old methods: it must still verify, unchanged. If your change of the layer makes its test fail, the change is wrong: the stored rows and the hash form are closed.
2. The shipped content reaches the rules through an interface: today ApplicationData exposes only the catalogue, and the decoded shipped files (the levels as they apply now, the general rules) are reachable only through the concrete class (the handoff). Expose what the rules need for a judgement OUTSIDE a run (milestone M4 will judge the age of the cells on the home screen): the smallest interface that does it, with a test.
3. The three mechanical checks of gate 2 (plan, "Gate 2: no domain value in the code"): (a) "a lint that forbids numeric literals in the folder that holds the rules": a step of tools/check.sh (a small script under tools/, with its own tests if it is more than a few lines) that fails on a numeric literal in lib/rules/**, with an allow-list that is explicit, short and justified line by line (an index, the base of the decimal system...), written in the script and not as comments in the code. Try a fault against it: add "75" to a file of lib/rules in a copy and see tools/check.sh fail, and say what it printed (a check that cannot fail is worse than none: the main session wrote one such line in M2). (b) test/rules/data_drives_warning_test.dart: "a test that changes one value in a data file and expects the warning to move with it": for EACH level of the generated cell types file and each general rule that a rule reads, change its number in a decoded copy (by a fixed step, in both directions), and assert that the judgement of a value placed just on each side of the old and of the new number moves with it; a rule that kept the old number somewhere fails. (c) test/rules/shipped_levels_test.dart: "a test that asserts each shipped value against the requirement that gives it" (the gate: "CELL-11b to CELL-18, and the default of FIELD-10"): for each shipped level and general rule, the test holds the requirement number and the sentence of REQUIREMENTS.md, quoted; it fails unless (i) the sentence is verbatim in REQUIREMENTS.md, (ii) the number, the unit and the words of level and side that the shipped file holds are the ones that the SENTENCE states: the expected number is read out of the quoted sentence by the test (the digits must be found in the sentence), never typed a second time beside it and never read from the sheet; (iii) the source that the file gives for that level names the same sentence. A level that the draft sheet leaves undecided is asserted as undecided, with its question. Today nothing mechanical ties a number of a sheet to its sentence: a reviewer changed a level from 10 to 11 on a copy of the cell types sheet and every check passed. This test is what closes that: prove it by doing the same (a copy of docs/content/cell-types.md with one level changed, generated into a copy of the assets, the test run on the copy) and by a fault on a side ("below" into "at or below"), on a level word and on a unit; say what each printed.
4. Every requirement of the section M3 that the report above lists as named by no test: give each a test that proves it, or say why none can and propose its line for tools/gate-exceptions.txt (that file is the main session's: propose the text, do not write it). "python3 -I tools/gate.py M3" must list every requirement of M3 as proven or as proposed for an exception; give its output.

NOT yours: any screen; the notifications and the home screen warnings of the cells (milestone M4); docs/content, tools/content.

Final report: as your instructions say; "Decisions taken"; the API changes of the database layer that milestones M4 and M5 must follow; the output of "python3 -I tools/gate.py M3"; the lines proposed for tools/gate-exceptions.txt; "Questions for Arnaud" or "none".`

const WT_SCHEMA = {
  type: 'object',
  properties: {
    worktree: { type: 'string', description: 'absolute path of the git worktree you worked in' },
    branch: { type: 'string', description: 'the branch of that worktree' },
    lastCommit: { type: 'string', description: 'the short hash of your last commit on that branch' },
    report: { type: 'string', description: 'your whole final report, as your instructions describe it' },
  },
  required: ['worktree', 'branch', 'lastCommit', 'report'],
}

phase('Specification')
const spec = await agent(T_SPEC, { label: 'implementer: the specification of the rules and its decision tables', phase: 'Specification', agentType: 'implementer', isolation: 'worktree', schema: WT_SCHEMA })
if (!spec) return { spec: null }
log(`specification written on ${spec.branch} at ${spec.lastCommit}, in ${spec.worktree}`)

phase('Domain check of the specification')
const check = await agent(T_CHECK(spec), { label: 'domain-checker: the specification against REQUIREMENTS.md', phase: 'Domain check of the specification', agentType: 'domain-checker' })
if (!check) return { spec, check: null }

phase('Engine')
const engine = await agent(T_ENGINE(spec, check), { label: 'implementer: the specification corrected, the engine and its tables', phase: 'Engine', agentType: 'implementer', schema: WT_SCHEMA })
if (!engine) return { spec, check, engine: null }
log(`engine built on ${engine.branch} at ${engine.lastCommit}`)

phase('Closing a run and gate 2')
const wiring = await agent(T_WIRE(engine), { label: 'implementer: the closing of a run with its warnings, and the checks of gate 2', phase: 'Closing a run and gate 2', agentType: 'implementer' })
return { spec, check, engine, wiring }
