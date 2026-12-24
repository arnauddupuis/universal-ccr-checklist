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
  name: 'm2-gate-review',
  description: 'Milestone M2: the review of its gate on main, by two reviewers that did not write the code: one checks each line of the gate against the tests, one asks what is missing before the next milestones build on it',
  phases: [
    { title: 'Gate', detail: 'two reviewers, each in its own detached checkout of main' },
  ],
}

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const WT = ROOT + '/.claude/worktrees/'

const COMMON = (checkout, scratch) => `You are called as the reviewer of this project.

Milestone: M2, "Data layer". All its code is merged on main. The main session is about to declare that M2 has met its gate. docs/step-7/gates.md says when: "A milestone meets its gate when command 1 exits 0 on main, command 2 exits 0 for the milestone, each line of its row below is done, and a reviewer that did not write the code has read it." You are that last check. Nothing is to be merged after you: you say whether the gate is met, and what is not.

Your checkout, a detached checkout of main at a364111, made for you alone: ${checkout}. A new checkout has no packages and no generated files: tools/check.sh gets them all.
YOUR SCRATCH FOLDER, yours alone: ${scratch} (create it). Every copy, probe and output goes there. Never write or delete anything else under /tmp/claude-1000/, nothing in the checkout beyond what tools/check.sh generates, nothing in the main checkout ${ROOT}.

What M2 is: docs/step-5/plan.md, "Milestones", row M2 ("Schema, migrations, checklist file format and its validator, the seeding of shipped definitions, repositories, immutability"; gate: "Tests on a file database. A test lists every run table and fails if one has no trigger. A migration test upgrades a database holding completed and aborted runs and checks every hash. The format encodes every draft content sheet that exists. Durable saving is timed on a device."), and docs/step-7/gates.md, row M2 and the table "Requirements that two milestones must prove". Its history: docs/HANDOFF.md, the section on milestone M2; the reviews of its three parts with what was done with each finding: docs/step-7/reviews/m2-wave-1/README.md, m2-wave-2a/README.md and m2-wave-2b/README.md; the decisions of the main session, which are not requirements: docs/step-7/decisions.md, D20 to D34; the device run: docs/step-7/m2-device-run.md.

Rules that your instructions may not hold yet: Arnaud, the domain expert, has asked for fewer questions (decision D20): an engineering point is a finding with the correction you recommend, never a question for him; only a diving question that no file answers goes under "Questions for Arnaud". A finding that an earlier review already raised and that a README keeps for a later milestone is not a finding of yours, unless it stops the gate. Keep your report short.
`

const GATE = COMMON(WT + 'review-m2-gate', '/tmp/claude-1000/gate-m2-lines') + `
YOUR LENS: the gate, line by line.

1. Command 1: run tools/check.sh in your checkout. Its last lines, its exit code, git status --short before and after.
2. Command 2: "python3 -I tools/gate.py M2": its output whole. For EACH of the 16 requirements of M2 (the section "## M2: Data layer" of docs/step-5/requirements-coverage.md), open the test or the check that gate.py names, find the sentence of REQUIREMENTS.md that it quotes, and say in one line whether the test proves that sentence as far as a data layer can, or only names it. A requirement that is named and not proven means the gate is not met: say which and why. PLAT-07 is proven by a line of tools/check.sh and by the device run (decision D33): read both and judge.
3. Each line of the row M2 of docs/step-7/gates.md, with the file that carries it: (a) test/data/immutability_test.dart "lists every run table and fails if one has no trigger, for completed and aborted runs": add a run table without triggers in a copy (in your scratch folder) and run the test; drop one trigger and run it. (b) test/data/migration_test.dart "upgrades a database holding completed and aborted runs and checks every hash": does it start from the kept file test/data/db/kept/closed_runs_v1.sqlite, are the stored hashes those that the code of version 1 stored (never computed again), and does it fail when a field of a closed run is lost in a rebuild (one fault in a copy)? Only one schema version exists: say plainly what the test proves today and what it will prove only when version 2 exists. (c) test/data/format/draft_sheets_test.dart "encodes every draft content sheet that exists": the three sheets of docs/content, generated by tools/check.sh, decoded and encoded back to the same bytes; remove one sheet's file from assets/checklists in a copy and run it. (d) the device line: docs/step-7/m2-device-run.md against the result files it cites, which are in /tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/63c04285-a8f0-4056-97cf-34125324bddc/scratchpad/device-m2 (read only: durable-run-1.log, durable-run-2.log, their .json and .exit files, release-build.log): does the report say what the files say, number for number? Is anything in the report a claim that no file supports?
4. The last change merged before the gate (commit e143367, "the last small task before the gate of M2": GIT_OPTIONAL_LOCKS=0 git diff 11d27fd e143367) was read by the main session only, not by a reviewer: read it whole. It changes when the helper files of SQLite (-wal, -shm) are deleted beside a diver's database: is there any case in which it deletes a file that holds data, or leaves a refused file changed?
5. docs/step-7/decisions.md, D34: the main session decided that one durable transaction per change of a field stays, from the numbers of the device run, and that it is looked at again only if a save takes more than 50 ms at the median on a real phone. Is the decision supported by what was measured, and does the text claim anything that was not measured?

Your report: a table with one row per requirement (proven, or named only) and one row per line of the gate (done, or not, with the evidence), then the findings, then ONE line: "The gate of M2 is met" or "The gate of M2 is not met:" and what is missing.
`

const NEXT = COMMON(WT + 'review-m2-gate-next', '/tmp/claude-1000/gate-m2-next') + `
YOUR LENS: what the next milestones will find. Another reviewer checks the gate line by line: do not repeat that. You read the data layer as the implementer of milestone M3 (the rules and the shipped cell types), M4 (units, cells, settings) and M5 (running a checklist) will have to use it, and you look for what would stop them or mislead them. Schema version 1 is closed: a change of the schema now costs a migration; a change of the checklist file format may only make the decoder accept more (decision D31).

Run tools/check.sh in your checkout first (you need the generated code to read the layer in context); report its exit code.

1. The interface. Read lib/data/db/local_database.dart (the interface LocalDatabase and its value types), lib/data/repositories/**, lib/data/seeding/** and lib/data/format/format_model.dart as their only documentation plus docs/step-7/database.md, seeding.md and checklist-format.md. For each of these jobs of the next milestones, taken from the plan's rows M3, M4 and M5, write the calls that the implementer would make, and say where the layer has no way to do it, or only a way that the documents do not tell: (M3) read the levels that apply to a cell of a given type for a given quantity, with their source, and the general rules (the two default durations, the month before a limit, the day 28); judge a value against a limit and record the warning with the limit that was applied and where it came from; (M4) create a unit of a model with its number of cells and its hardware options; add a cell at a position with its dates; replace a cell (the old one keeps its history); edit a level and see that it is edited; list the units and the cells of a unit; (M5) start a run on a unit and a list, save the state of a step, save a value about a cell or a battery, save a text, read a run back after the application was killed, complete it, abort it with a reason, cancel it; read a closed run for the history. Give the list of what is missing, each with the milestone that needs it and whether it needs the schema (a migration) or only code.
2. The documents against the code. docs/step-7/database.md, seeding.md and checklist-format.md are what the next implementers will read first. Take twenty statements of each at random (a sentence that says what the code does, a name of a method, a table, a column, a rule) and check each against the code of main: list every one that is false or stale. A document that says "version 1 may still change" or names a method that no longer exists is a finding.
3. docs/HANDOFF.md, the section on milestone M2, and the three READMEs of docs/step-7/reviews/: is everything that was "kept for later" findable from the handoff by the session that will write the brief of M3, M4 or M5 (each item says which milestone it waits for)? Name the items that a later session would likely miss, and where a line should be added.
4. One question only, at the end: is there anything in the data layer as merged that you would not build the run screen on? Say what, with the evidence, or say "nothing".

Your report: for point 1 a table (the job, the calls, missing or not, schema or code); for point 2 the false statements only, with file and line; for point 3 the list; then your answer to point 4.
`

phase('Gate')
const [gate, next] = await parallel([
  () => agent(GATE, { label: 'reviewer: the gate of M2, line by line', phase: 'Gate', agentType: 'reviewer' }),
  () => agent(NEXT, { label: 'reviewer: what the next milestones will find', phase: 'Gate', agentType: 'reviewer' }),
])
return { gate, next }
