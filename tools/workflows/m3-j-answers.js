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
  name: 'm3-j-answers',
  description: 'Milestone M3, the last task before its gate: one implementer makes the rules apply Arnaud\'s answers J1, J2 and J4 (general rules GR10 to GR13) and corrects the small points of the reviews of D37',
  phases: [
    { title: 'Implement', detail: 'one implementer in a new worktree, runs tools/check.sh' },
  ],
}

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const REV = 'docs/step-7/reviews/m3/'
const SP = '/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/d29a6742-d9e0-4921-9cc8-e204baf9f534/scratchpad/'
const SCRATCH = SP + 'm3-j'
const SHEET = SP + 'j-sheet/cell-types.md'

const TASK = `You are called as the implementer of this project, for THE LAST TASK of milestone M3, "Rules and shipped cell types" (docs/step-5/plan.md, "Milestones"; docs/step-7/gates.md, row M3), before its gate. These rules decide what a diver is told about his oxygen cells before a dive.

Milestone M3 and decision D37 are merged on main (now at b0aab8a). You work in your own new worktree, cut from main. A new worktree has no packages and no generated code: run "flutter pub get" first; tools/check.sh regenerates the generated code and the checklist files.

YOUR SCRATCH FOLDER, yours alone: ${SCRATCH} (create it). Every copy, fault and log goes there. Never write or delete anything else under /tmp, and never write in the main checkout ${ROOT}: every path you write starts with your worktree or with your scratch folder. Read only: ${SHEET} (the drafted sheet, below), and the probes of earlier agents in /tmp/claude-1000/rc-m3-code, /tmp/claude-1000/rc-m3-domain, ${SP}rv-d37-code, ${SP}rv-d37-domain, ${SP}m3-d37.

WHAT HAPPENED. Arnaud, the domain expert, answered three questions on 2026-12-06 (J1, J2 and J4 of docs/step-7/questions-for-arnaud.md; his chat answers are kept whole in docs/step-7/chat-2026-12-06-m3-rules.md). REQUIREMENTS.md follows, with these sentences, which are the source of this task:
- "### Fields", "End of a timer" (requirements FIELD-57 and FIELD-58): "A timed test stopped before its duration is recorded and is a warning; this includes the pre-breathe. For the positive and negative checks, if the time defined by the checklist is not reached, it is a critical warning."
- "### O2 cells", the dates of a cell (CELL-33): "A cell without an installation date gets a warning that says so. It is an info (blue): if the cell is too old, the linearity check will show it."
- "### O2 cells", solid state sensors (CELL-34): "When a solid state sensor reads 0 mV in air, it is a critical warning: the potential causes are multiple (lack of power, faulty wiring, sensor failure, reversed polarity, etc.) but are all life threatening."
The four requirements are given to M3, so "python3 -I tools/gate.py M3" prints "49 requirements, 4 not proven" on main today. When you report it must print "49 requirements, 0 not proven".

READ FIRST (in your worktree): docs/step-7/decisions.md, D35 to D39. D39 IS THE SPECIFICATION OF THIS TASK: read it whole, with D37 (how a part that a sheet left open is judged). Then docs/step-7/rules.md, whole; the check of the drafted sheet, ${REV}j-sheet-check.md (its section "For the implementer", F1 to F7, and its list of the five tests that fail with the new sheet); the two reviews of the task on D37, ${REV}d37-review-code.md (N1 to N6) and ${REV}d37-review-on-real-values.md (F1 to F4, and its point 4: where the three sentences start from today, and the sentences of rules.md that become false).

YOUR FILES (you are their one owner for this task): docs/content/cell-types.md, ONLY as said in item A; docs/step-7/views/cell-types.view.md (generated); docs/step-7/rules.md; lib/rules/**; test/rules/**; lib/data/repositories/run_closer.dart and test/data/repositories/**; the code of lib/data/db only where a new cause word of a recorded warning needs it (never the schema); docs/step-7/database.md and docs/step-7/checklist-format.md where they list the general rules that the code names or describe a recorded row. Nothing else.

RULES THAT STILL HOLD: you commit on the branch of your worktree only (new commits; never amend, never a merge, never a push). The rules are pure functions and hold NO domain value (gate 2): every level comes from the generated file; no zero, no "3", no "60" and no level word is written in lib/rules for these rules (a value "is zero" by a method of the exact decimal type, not by a literal); the lint tools/lint/no_numeric_literals.py is not yours to weaken. SCHEMA VERSION 1 OF THE DATABASE IS CLOSED: no change of lib/data/db/schema.drift, of drift_schemas, of the canonical form of the hash (lib/data/db/run_hash.dart), of the kept file test/data/db/kept; a new cause word of a recorded warning is a word in an existing column. The checklist file format may only grow. tools/content/** and every other file of docs/content/** are not yours. A test that proves a requirement names it beside the sentence of REQUIREMENTS.md it quotes and never names a requirement of another milestone in a way that tools/gate.py counts. Every new or changed row of a decision table has its line in rules.md with its Result cell and the same line in its test (test/rules/table_sync_test.dart). Every quotation of REQUIREMENTS.md, of an answer of Arnaud or of a decision is found word for word in its file (grep -F each one). Arnaud has asked for fewer questions (decision D20): an engineering point is a decision that you take and list under "Decisions taken", never a question for him. He refused in sharp words a sentence that widened one of his answers: apply each sentence to exactly what it names.

A. THE SHEET. A content-drafter added four general rules, GR10 to GR13, to the cell types sheet, and a domain-checker found nothing to correct in them. The drafted file is ${SHEET} (sha256 b57fa65c479e68e7e12b420668fb2fe435dbf0e954e184711c86867db3eea052). Copy it BYTE FOR BYTE over docs/content/cell-types.md of your worktree (cp, then sha256sum; change nothing in it, not a space: if you think a line of it is wrong, report it and stop on that point), regenerate its reading copy with "python3 -I -B tools/content/sheet.py view docs/content/cell-types.md docs/step-7/views/cell-types.view.md", and commit both first. From then on five tests fail until the rules read the four rules: that is your work, by reading the rules, never by skipping a test or by listing a rule as read by no rule.

B. A TIMED TEST STOPPED BEFORE ITS DURATION (D39 (1) and (2); FIELD-57, FIELD-58; general rules GR10 and GR11). Today a time held below a minimum gives "not judged, heldBelowMinimum", and a maximum gives nothing at all. After this task: a row with a time held recorded below the duration that the checklist gives it (the resolved duration of the row, of any kind, the default of a general rule included) records ONE warning: at the level of GR11 when the role of the row is the positive check or the negative check, at the level of GR10 otherwise (the pre-breathe included). No time held: nothing. A time held equal to the duration: nothing. A duration that the sheet left open: "not judged" with its question. A role that the sheet left open (the real Sidewinder row R46, question Q27): decision D37, over the answers that the format allows for a role. Give the warning a cause word of its own in the closed list (2.4.2), say in 2.4.4 what its recorded row holds, and replace the reason heldBelowMinimum wherever it is now wrong. On the REAL generated Sidewinder file (test/rules/shipped_files_run_test.dart): the negative check R35 held 40 s of its 60 s, the positive check R37 held 2 min 59 s, each critical, and nothing at 60 s and at 3 min; the pre-breathe R46 held 3 of its 5 min: what D37 gives, said in the test.

C. A CELL WITHOUT AN INSTALLATION DATE (D39 (4); CELL-33; GR12). Today "not judged, noInstallationDate". After: an info at the level of GR12, once per cell, whatever the type of the cell, with a cause word of its own, as the missing manufacture date has (GR7); the levels of the age from installation then have nothing to judge for that cell (say in rules.md what remains "not judged", if anything, and why). A cell that has neither date gets both infos.

D. A SOLID STATE SENSOR THAT READS 0 mV IN AIR (D39 (3); CELL-34; GR13). A warning at the level of GR13, with a cause word of its own, ONLY when all three hold: the type of the cell is of the kind solid state; the value is the reading in air; the value is zero (0, 0.0, 0.00). Nothing from GR13 for 0.01, for a negative number, for a galvanic cell (its levels LV3 to LV5 already judge it: they must give exactly what they gave), for a reading in oxygen. A cell whose type is not decided or not known: D37, or "not judged" with its reason, never GR13 by default. The linearity of that cell still cannot be computed and still says so ("not judged", zeroDivisor): open point O10 closes for the warning, not for the computation. Say in rules.md how the rules know that a value is "the reading in air" (the reading of a level, the part of the worksheet), for a checklist with a worksheet and for one without.

E. A GENERAL RULE WHOSE VALUE IS A LEVEL AND THAT A SHEET LEFT OPEN (D39 (6); "values" F1). It is a part with three answers under D37 (c): GR5 open inside the time before: the lowest level recorded, "is it higher?" not judged, with the question of the general rule; GR8 or GR9 open on a failed step, alone or with the tick open: the same, and the question of the general rule is named (it was not). This holds for GR10 to GR13 too. Correct the table of R5, which lists "a general rule" among the parts with no list of answers: that stays true only for a general rule whose value is a number or a duration.

F. THE SMALL POINTS OF THE TWO REVIEWS OF D37.
 - "code" N1 with D39 (7): rewrite rules.md 2.4.4 (the two sentences on a cellAge row with an empty edge or an empty side) so that a reader knows that such a row may be on the limit date or inside the time before; add the row for an open side with the level of the limit below the level of the time before; say that the sentence of D37 "records what the day before recorded" holds when the level of the time before is not above the level of the limit, and cite D39 (7).
 - "code" N2: remove the dead function "candidates" of lib/rules/limits.dart.
 - "code" N3: the oracle of shipped_files_run_test.dart also works out, for each key, whether some answer gives nothing, and asserts that no recorded warning carries such a key.
 - "code" N4: a row for the cell type of a linearity level that names another part's limits, open, in a file of two types; a variant of the oracle with a hardware condition open.
 - "code" N6: rules.md cites decisions C and F as "decision D38 (C)" and "(F)": they are now in decisions.md, D38, word for word; rewrite 9.3 without the words "never applied", which no file holds.
 - "values" F2 and F3: database.md refers to rules.md 2.4.4 for every shape of a row that means "at least"; rules.md 2.9 says that the home screen of M4 shows a warning that has a "may be higher" entry beside it as "at least" its level; one sentence in 2.4.4 says that any "not judged" entry about the same value means that the level of the value may be higher.
 - "values" F4: R7, rule 3, the sentence on an open cell type also covers the time before.

G. rules.md AND THE THREE MECHANICAL CHECKS. Open points O5, O7 and O10 become settled, each with his sentence and its requirement; every sentence that the domain check lists as becoming false (its point 4, the list at its end) is corrected; the table of 2.5 names GR10 to GR13; decision tables get their rows (a row for each case named in B to E, each with its requirement). test/rules/shipped_levels_test.dart claims GR10 to GR13, each tied to the level word in its quoted sentence of REQUIREMENTS.md (FIELD-57: warning; FIELD-58: critical; CELL-33: info; CELL-34: critical), read out of the sentence as the other levels are. test/rules/data_drives_warning_test.dart gets a probe for each of the four: the level of the general rule changed in the decoded copy, the judgement moves with it. test/data/repositories/closing_record_test.dart records a row of each new cause and compares it with the rules, after the file is reopened, hash verified.

NOT IN THIS TASK (list anything you meet under "What I did not do"): the texts a diver reads for these warnings (the sheet of the application's texts); whether a millivolt field accepts a minus sign (M5); whether a millivolt limit that no document prints applies to a solid state sensor (O3); the pre-breathe whose role is open beyond what B asks; the forms that the lint still lets through; any change of a content sheet beyond item A, of FORMAT.md, of the generator.

NOTHING THAT WAS RIGHT MAY MOVE. The 15,900 cases recomputed apart (/tmp/claude-1000/rc-m3-code: cases.json, cmp.py, tools/, copy/test/probe/arith_probe_test.dart) give 0 differences on your last commit: run them from a copy in your scratch folder. The probe on real values (${SP}rv-d37-domain/copy/test/probe/domain_probe_test.dart, with its output ${SP}rv-d37-domain/probe-output.txt; and partial_probe_test.dart, duration_probe_test.dart with their outputs there): run copies and diff; ARNAUD'S 27 CONFIRMED CELLS must be the same line for line; the only lines that may differ are those of a time held, of a cell without an installation date and of a solid state sensor at 0 mV in air (and of an open general rule in the variants), each explained by its item.

FOR EACH CHANGE, a test that fails without it: make the fault in a copy in your scratch folder and say what the test printed. For D, the faults must include: GR13 applied to a galvanic cell; to a reading in oxygen; to a negative number; to 0.01; the kind of the cell not read. For B: GR10 recorded beside GR11; a missing time held judged as zero; a time held equal to the duration judged; a maximum not judged. List every row of a decision table that you changed (old and new expected result) and every row that you added; no row may be removed without its reason. A reviewer and a domain-checker will run the first probes again on your last commit.

Final report: tools/check.sh (last lines, exit code); "python3 -I tools/gate.py M3"; your worktree path, your branch, the commit you started from and the commit you ended on; git status --short; "sha256sum docs/content/cell-types.md"; one line per item A to G (done: the commit and the test; or not done: why); the rows changed and added; the faults and what each printed; "Decisions taken"; the API changes that milestones M4, M5 and M6 must follow (the new cause words; what a screen must show for each); "What I did not do"; "Questions for Arnaud" (a diving question only, with the sentence of his that it rests on; or "none").`

const SCHEMA = {
  type: 'object',
  properties: {
    worktree_path: { type: 'string' },
    branch: { type: 'string' },
    start_commit: { type: 'string' },
    end_commit: { type: 'string' },
    check_exit_code: { type: 'integer' },
    gate_m3_line: { type: 'string' },
    sheet_sha256: { type: 'string' },
    stopped_on: { type: 'string', description: 'empty when nothing stopped the task' },
    report: { type: 'string', description: 'the whole final report, in markdown' },
  },
  required: ['worktree_path', 'branch', 'end_commit', 'check_exit_code', 'gate_m3_line', 'report'],
}

phase('Implement')
const result = await agent(TASK, { label: 'implementer: M3, the rules apply the answers J1, J2 and J4', phase: 'Implement', agentType: 'implementer', isolation: 'worktree', schema: SCHEMA })
return result
