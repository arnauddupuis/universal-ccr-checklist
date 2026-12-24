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
  name: 'm3-rules-d37',
  description: 'Milestone M3, the small task before its gate: one implementer applies decision D37 (a partly decided limit is judged by what every answer shares) and the last points of the second review',
  phases: [
    { title: 'Implement', detail: 'one implementer in a new worktree, runs tools/check.sh' },
  ],
}

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const REV = ROOT + '/docs/step-7/reviews/m3/'
const SCRATCH = '/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/d29a6742-d9e0-4921-9cc8-e204baf9f534/scratchpad/m3-d37'

const TASK = `You are called as the implementer of this project, for ONE SMALL TASK of milestone M3, "Rules and shipped cell types" (docs/step-5/plan.md, "Milestones"; docs/step-7/gates.md, row M3), before its gate. These rules decide what a diver is told about his oxygen cells before a dive.

Milestone M3 is merged on main (commit 19bcdd3; main is now at 6f433a4, which adds decision D37 and nothing of code). You work in your own new worktree, cut from main. A new worktree has no packages and no generated code: run "flutter pub get" first; tools/check.sh regenerates the generated code and the checklist files.

YOUR SCRATCH FOLDER, yours alone: ${SCRATCH} (create it). Every copy, fault and log goes there. Never write or delete anything else under /tmp, and never write in the main checkout ${ROOT}: every path you write starts with your worktree or with your scratch folder. The folders /tmp/claude-1000/rc-m3-code and /tmp/claude-1000/rc-m3-domain hold the probes of the last reviewers: read only.

YOUR FILES (you are their one owner for this task): docs/step-7/rules.md; lib/rules/**; test/rules/**; lib/data/repositories/run_closer.dart and test/data/repositories/**; the code of the closing in lib/data/db only where a recorded row needs it (never the schema); docs/step-7/database.md where it describes a recorded row; the row M3 of docs/step-7/gates.md. Nothing else.

RULES THAT STILL HOLD: you commit on the branch of your worktree only (new commits; never amend, never a merge, never a push). The rules are pure functions and hold no domain value (gate 2; the lint tools/lint/no_numeric_literals.py is not yours to weaken). SCHEMA VERSION 1 OF THE DATABASE IS CLOSED: no change of lib/data/db/schema.drift, of drift_schemas, of the canonical form of the hash (lib/data/db/run_hash.dart), of the kept file test/data/db/kept. The checklist file format may only grow. docs/content/** and tools/content/** are not yours. A test that proves a requirement names it beside the sentence of REQUIREMENTS.md it quotes and never names a requirement of another milestone in a way that tools/gate.py counts. Every new or changed row of a decision table has its line in rules.md with its Result cell and the same line in its test (test/rules/table_sync_test.dart ties them). tools/check.sh must exit 0 before you report, and "python3 -I tools/gate.py M3" must still print "45 requirements, 0 not proven". Arnaud has asked for fewer questions (decision D20): an engineering point is a decision that you take and list under "Decisions taken", never a question for him.

READ FIRST (in your worktree): docs/step-7/decisions.md, D35, D36 and D37 (D37 is the decision of this task); docs/step-7/rules.md, whole; the two reports of the second review, ${REV}correction-review-code.md (called "code" below) and ${REV}correction-review-on-real-values.md (called "values" below).

A. DECISION D37 IN THE ENGINE AND IN rules.md. Read D37 whole: it is the specification. In short: when the open part of a limit, a level or a step can only take a few answers (the level: one of the three; the side; whether the number or the distance itself raises; whether a hardware condition applies; the cell type of a level, among the cell types of the file, or all; the tick), work out the result under EVERY answer, each limit on its own, and: (a) no answer raises anything: nothing; (b) every answer gives the same warning: that warning is recorded; (c) every answer raises something but not the same: the lowest is recorded and what is left is "not judged" with its question; (d) some answers raise and others do not: "not judged", nothing recorded. An open number, unit, centre, distance or whole limit: "not judged" whatever the value, as today. Several parts open at once: every combination of their answers. Prefer ONE enumeration that every form of limit goes through (a bound, a tolerance, a rule between two answers, a level of a cell type with its cell type and hardware, an age level, a computed part's limit) over one special case per form: lib/rules/limits.dart already has "everyAnswer". The cases that the second review names, each of which must change and have a row:
 - a side that is open with the edge decided "raises" and the value exactly on the number: both sides raise the same level: recorded ("code" N2, first case; for a bound, for a rule between two answers, for an age);
 - a level whose cell type is open in a file that has one cell type: every answer applies: recorded as a decided level would be ("code" N2, second case; today R4.19 and the age path say "not judged"); with two cell types the answers still differ where the level is raised;
 - a level that is open and a value beyond the number under every side and edge: an info is recorded (the lowest of the three levels: take "lowest" from the order of the levels that the code already has, never from a literal), and "not judged" says that it may be higher, with the question ("code" D36 (1) (b); "values" N2);
 - an age level whose LEVEL is open, inside the time before its limit: every answer gives exactly the same warning of the time before (its level comes from the general rule, not from the open level): recorded as it would be with the level decided ("values" N2, variants L and L2);
 - an age level whose EDGE is open, on the limit day: one answer gives the warning of the limit, the other the warning of the time before: the lower of the two levels is recorded with its own cause, and "not judged" says that the limit may be reached; at equal levels record the time before, the weaker claim ("values" N1; today R7.38 says "not judged");
 - case (a): a value that no answer raises, with the level or the side open: nothing, no longer "not judged" (today R5.8 and the cases that "values" N3 lists; decision 9.29 of rules.md is reversed by D37);
 - a failed step with an open tick is unchanged (it is already case (c)).
 What stays "not judged" must still be so: a side AND an edge open in one word (the real Sidewinder battery V14, question Q17: at every voltage the answers differ; the test on the generated file must keep saying so), a hardware condition or a cell type (two types) open where the level is raised, an open number.
 The record. A row recorded under (c) means "at least this level". The table of recorded warnings is not changed: an open edge is an empty flag as today; an open side is an empty limit_side beside a number (the CHECKs of schema.drift, lines 301 to 331, allow it: confirm it by writing such a row, closing the run, reopening the file and verifying the hash); the level column is never empty, so a row whose level was open holds the lowest level and the frozen copy of the run, found by limit_key, shows that the level was open. If a case cannot be stored as the table is, that case stays "not judged": say which, and do not change the schema. Say in rules.md 2.4.4 how a reader tells each such row, and that a screen (M5, M7) must show a row whose frozen limit, level or tick is open as "at least" its level; correct there the sentence "The value was strictly beyond the number", which is false for a row of the time before with an empty edge ("code" N4). The sentence of rules.md that "a recorded warning holds no undecided part but its edge" is no longer true: say what is true.
 "wouldRaise": under D37, what every answer raises is recorded, so say in rules.md what the hint still means, or remove it everywhere if it can no longer be true (the screens of M4 and M5 do not exist yet; an API change is free now, and must be listed in your report).
 rules.md, R5: rewrite the table of the rule and its paragraphs for D37; the sentences that quote as words of decision D36 "A bound whose side is not decided is "not judged" (the answers differ)" and "A level that is not decided is "not judged"" (lines 526, 537 and decision 9.29) quote the brief of the correction round, not D36 ("values" N3): remove them, and cite D37 for what the code now does. Every quotation of a decision in rules.md must be found word for word in docs/step-7/decisions.md: check each with grep -F.
 R10: add the sentence that a failed step whose tick is open is recorded under the general rule of the lower level, whose own text may describe an optional step, and that the row means "at least this level" ("values" N4).

B. A TEST THAT IS MISSING ("code" N1). The abort of a run whose judgement SUCCEEDS writes no row "notJudgedAtClosing": a clean run aborted gives zero such rows, and a run aborted with warnings gives its warnings and no such row. The fault of the reviewer (write that row when the judgement returns no warning) passes every test today: it must fail yours.

C. THE ORACLE OF A TEST ("code" N6). The function "undecidedMet" of test/rules/shipped_files_run_test.dart still encodes the rule from before D36: bring it to D37, so that it stays right when a sheet decides a side alone.

D. THE RECORD AGAINST THE RULES. test/data/repositories/closing_record_test.dart compares each recorded row with the output of the rules: add to its run (or to a second run) a row of each new shape of D37 (an open level recorded at the lowest level; an open side recorded with an empty side; an age on its limit day with an open edge), read back after the file is reopened, hash verified.

E. docs/step-7/gates.md, row M3: name test/data/repositories/closing_record_test.dart beside run_closer_test.dart, as the test of the record against the rules.

NOT IN THIS TASK (do not touch them; list anything you meet under "What I did not do"): whether a millivolt limit that no document prints applies to a solid state sensor (open point O3; it waits for the Symbios sheet); the pre-breathe whose role is open ("code" N7, "values" N5 and N6); the forms that the lint still lets through ("code" N5); the texts a diver reads; any change of a content sheet or of FORMAT.md.

NOTHING THAT WAS RIGHT MAY MOVE. A limit that is wholly decided must give exactly what it gave: the 15,900 cases that the reviewer recomputed apart (/tmp/claude-1000/rc-m3-code: cases.json, cmp.py, tools/) must give the same results on your last commit; run them from a copy in your scratch folder if you can, and say what you ran. The three generated files of assets/checklists/ give the same judgements on Arnaud's 27 confirmed cells as before (the probe of /tmp/claude-1000/rc-m3-domain/copy/test/probe/domain_probe_test.dart and its output probe-output.txt: run a copy of it and diff; the only lines that may differ are those of a partly decided limit, each explained by D37).

FOR EACH CHANGE, a test that fails without it: make the fault in a copy in your scratch folder and say what the test printed. List every row of a decision table that you changed (old and new expected result) and every row that you added; no row may be removed without its reason. A reviewer and a domain-checker will run the first probes again on your last commit and enumerate D37 by themselves.

Final report: tools/check.sh (last lines, exit code); "python3 -I tools/gate.py M3"; your worktree path, your branch, the commit you started from and the commit you ended on; git status --short; one line per item A to E (done: the commit and the test; or not done: why); the rows changed and added; the faults and what each printed; "Decisions taken"; the API changes that milestones M4, M5 and M6 must follow; "What I did not do"; "Questions for Arnaud" (a diving question only, with the sentence of his that it rests on; or "none").`

const SCHEMA = {
  type: 'object',
  properties: {
    worktree_path: { type: 'string' },
    branch: { type: 'string' },
    start_commit: { type: 'string' },
    end_commit: { type: 'string' },
    check_exit_code: { type: 'integer' },
    gate_m3_line: { type: 'string' },
    stopped_on: { type: 'string', description: 'empty when nothing stopped the task' },
    report: { type: 'string', description: 'the whole final report, in markdown' },
  },
  required: ['worktree_path', 'branch', 'end_commit', 'check_exit_code', 'report'],
}

phase('Implement')
const result = await agent(TASK, { label: 'implementer: M3, decision D37 and the last points before the gate', phase: 'Implement', agentType: 'implementer', isolation: 'worktree', schema: SCHEMA })
return result
