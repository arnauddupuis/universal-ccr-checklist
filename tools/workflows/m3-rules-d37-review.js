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
  name: 'm3-rules-d37-review',
  description: 'Milestone M3: one reviewer and one domain-checker read the task on decision D37 before its merge, enumerate D37 by themselves and run the earlier probes again',
  phases: [
    { title: 'Review', detail: 'a reviewer on the code and its tests, a domain-checker on what a diver is told' },
  ],
}

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const WT = ROOT + '/.claude/worktrees/'
const REV = ROOT + '/docs/step-7/reviews/m3/'
const SP = '/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/d29a6742-d9e0-4921-9cc8-e204baf9f534/scratchpad/'
const JOURNAL = '/home/arnaud/.claude/projects/-home-arnaud-Code-universal-ccr-checklist/d29a6742-d9e0-4921-9cc8-e204baf9f534/subagents/workflows/wf_41c970f8-027/journal.jsonl'

const COMMON = (who, checkout, scratch) => `You are called as the ${who} of this project.

Milestone: M3, "Rules and shipped cell types" (docs/step-5/plan.md, "Milestones"; docs/step-7/gates.md, row M3). These rules decide what a diver is told about his oxygen cells before a dive. M3 is merged on main. You check ONE SMALL TASK made after it, before the main session merges its branch: decision D37 in the rules, and four small points of the last review.

What to check: commit 0e32a81, which is the task (commits 6f433a4..0fb6a72 of branch worktree-wf_41c970f8-027-1: "GIT_OPTIONAL_LOCKS=0 git diff 6f433a4 0fb6a72", 18 files) with main merged into it by the main session. That merge brings no code: REQUIREMENTS.md with three sentences added on 2026-12-06 from answers of Arnaud (a timed test stopped early; a solid state sensor that reads 0 mV in air; a cell without an installation date), its reading, and one line of tools/check.sh. The rules do NOT apply those three sentences yet: that is the next task, not a finding; for the same reason "python3 -I tools/gate.py M3" prints "49 requirements, 4 not proven" (FIELD-57, FIELD-58, CELL-33, CELL-34) on this commit, and printed "45 requirements, 0 not proven" on 0fb6a72.

Your checkout, a detached checkout of 0e32a81 made for you alone: ${checkout}. Run tools/check.sh in it once, first (it gets the packages and regenerates the files that git ignores); report its last lines, its exit code, and git status --short before and after.

YOUR SCRATCH FOLDER, yours alone: ${scratch} (create it). Every copy, probe and output goes there. Never write or delete anything else under /tmp/claude-1000/ (the folders of earlier agents are kept, read only, for their probes), nothing in the checkout beyond what tools/check.sh generates, nothing in the main checkout ${ROOT}.

Read first: decisions D35, D36 and D37 of docs/step-7/decisions.md in your checkout (D37 is the specification of the task; it was taken by the main session and is not for you to reopen, but say so plainly if the code does something else than it says, or if it tells a diver something that a sentence of REQUIREMENTS.md contradicts); the brief of the task, tools/workflows/m3-rules-d37.js; the two reports that the task answers, ${REV}correction-review-code.md and ${REV}correction-review-on-real-values.md; and the author's report: the "report" field of the one result line of ${JOURNAL} (read it with python3 and json).

Rules that your instructions may not hold yet: Arnaud, the domain expert, has asked for fewer questions (decision D20): an engineering point is a finding with the correction you recommend, never a question for him. Your report starts with one table (the point; closed, not closed or new defect; the evidence in a few words). Then the findings in two groups only: "Blocks the merge" and "Does not block the merge" (each with where it should go: the next small task of M3, which will touch lib/rules again; a later milestone; or nothing). Then your verdict in one line: merge, or correct first, with what to correct.
`

const CODE = COMMON('reviewer', WT + 'review-d37-a', SP + 'rv-d37-code') + `
YOUR LENS: the code and its tests. A domain-checker works out what a diver is told on real and invented files: do not repeat that.

1. D37 in the code, enumerated by YOU, not taken from the author's enumeration. For a bound, a tolerance, a rule between two answers, a level of a cell type (with its cell type and its hardware), an age level and the limit of a computed part: take each combination of the parts that can be open with a few answers (the level, the side, the edge, the hardware, the cell type in a file of one type and of two types, the tick) and each position of the value (far below, just below, exactly on, just above, far above the number; for an age: before the time before, inside it, the day before the limit, the limit day, the day after). For each, work out with your own code (an oracle that shares no line with lib/rules) what every answer gives, then the result that D37 asks: (a) nothing; (b) the same warning, recorded; (c) the lowest warning recorded and "not judged" for the rest; (d) "not judged". Compare with lib/rules. Every difference is a finding: the gravest is a warning recorded that one answer would not give, or a level recorded above the lowest; then a case that says less than D37 asks. Several parts open at once must be in your enumeration. An open number, unit, centre, distance or whole limit must stay "not judged" whatever the value.
2. Nothing that was right may move. The 15,900 cases recomputed apart by the first reviewer (/tmp/claude-1000/rc-m3-code: cases.json, cmp.py, tools/, copy/test/probe/arith_probe_test.dart; read only: copy what you need) must give 0 differences on this commit: run them yourself (the author says how it adapted the probe to the changed API). "GIT_OPTIONAL_LOCKS=0 git diff 6f433a4 0e32a81 -- lib/data/db drift_schemas test/data/db/kept" must be empty: schema version 1, the canonical form of the hash and the kept file are closed.
3. The record. A row recorded under D37 (c), an open side stored as an empty side beside its number, an open edge on an age row of the time before: can a reader of the database tell each from every row of a wholly decided limit, by the row and the frozen copy of the run, as rules.md 2.4.4 and database.md now say? Does the hash cover the difference (null against a value)? Is any CHECK of schema.drift (lines 301 to 331) relied on that does not exist?
4. The new tests, by faults. For each of the five items A to E of the brief, make at least two faults of your own in a copy (not those of the author's list; for A: at least eight, among them the highest answer recorded instead of the lowest, an answer left out of the enumeration, a cell type "all" forgotten, the tie-break of an age reversed, case (a) answered "not judged", case (d) recorded) and say which test fails with which message, or that none does. The author says that rows R4.20, R5.21, R5.25 and R8.34 pass on the old code too: say whether that is a gap. The oracle of test/rules/shipped_files_run_test.dart was rewritten and uses computePart and shownForLimits of lib/rules: can a fault in the judgement of what is open pass because the oracle shares code with what it checks? The author made the oracle check only that the question named is ONE of the open questions of the limit: is anything lost?
5. The whole diff for new defects: the API changes listed in the report (LimitUnjudged.wouldRaise removed, LimitRaised.mayBeHigher, the generic everyAnswer, levelApplies removed) leave no dead code and no caller that reads a hint wrongly; judgeRun still never throws (try an input with every part open at once, an empty file of cell types, a level that names a part outside its definition); the 26 rows added and the 6 changed are in rules.md with their Result cell and run (test/rules/table_sync_test.dart); no row was removed; no test was loosened without its reason; the lint of gate 2 needs no new exception; no domain value entered lib/rules or a test without its quote; every quotation of a decision D35 to D37 in rules.md is found word for word in decisions.md (grep -F). The author notes that rules.md also quotes "Decision C" and "Decision F" of the first brief of M3 (tools/workflows/m3-rules.js), which are not in decisions.md: say whether each such quote is found word for word in that brief, and recommend where they should live.
6. "python3 -I tools/gate.py M3" on your checkout: its output must be the 49 and 4 said above, the four being exactly FIELD-57, FIELD-58, CELL-33 and CELL-34; no test of the diff names a requirement of another milestone in a way that gate.py counts.
`

const DOMAIN = COMMON('domain-checker', WT + 'review-d37-b', SP + 'rv-d37-domain') + `
WHAT TO CHECK: what the rules now tell a diver where a draft sheet has decided a limit only in part, against REQUIREMENTS.md ("### Fields", "### Linearity worksheet", "### O2 cells", and the answers of Arnaud in docs/step-5/plan.md), and that nothing they told him before has moved. A reviewer reads the code and its tests: do not repeat that. You run the engine lib/rules; you do not review it as code. The generated checklist files of assets/checklists/ are drafts: not a source.

1. Nothing that was right may have moved. The last domain check is ${REV}correction-review-on-real-values.md, with its probes in /tmp/claude-1000/rc-m3-domain (read only: copy/test/probe/domain_probe_test.dart, partial_probe_test.dart, duration_probe_test.dart, scripts/make_variants.py, and their outputs probe-output.txt, partial-output.txt, duration-output.txt). Copy them into your scratch folder, adapt them to the changed API (the author's report lists the changes), run them all on this commit and diff each output with the old one. The millivolts of a galvanic cell and of a solid state sensor at the real levels, the linearity at 74.99, 75.00 and 75.01 and above 100, the ages around each limit, the durations, and ARNAUD'S 27 CONFIRMED CELLS must be the same, line for line. Give the counts and explain EVERY line that differs by a case of D37.
2. D37 on the real generated Sidewinder file: its battery limit (side and edge open in one word, question Q17) must still be "not judged" at every voltage (0.5, 1.24, 1.25, 1.26, 3 V), since the answers differ; its failed steps whose tick is open (questions Q14 and Q27) must record what they recorded before. Then the invented variants of the last check (sw-A, sw-B, sw-D, F, G, H, I, J, K, L, L2, N, O, Q and any you add): for each, write FIRST what every possible answer of the open part would give under REQUIREMENTS.md, then the lowest of them, then what the engine returns and what it would record. The gravest finding is a warning, or a level, that one of the possible answers would make FALSE (a level recorded above the lowest; a warning where one answer gives none). A case that still says less than every answer gives is a finding too: the last check found three (N1: an age on its limit day with the edge open; N2: a level open, below the bound, and a level open inside the month before the limit; N3: "not judged" where no answer raises anything): say for each whether it is closed.
3. What a diver reads of a row recorded "at least" its level. D37 says that such a row means "at least this level" and that a screen must not show it as a decided level. Is that said where the milestones of the screens will read it (rules.md 2.4.4 and R10; docs/step-7/database.md)? For an open level the row holds an info: under REQUIREMENTS.md, "**Printed limits that are not about cells:** a value outside a range printed by a checklist is a warning also for battery voltages, intermediate pressures and PO2.", is there a case on a REAL draft sheet of docs/content today where an info would be recorded for something that this sentence makes at least a warning? (D37 says why the code does not read that sentence into a sheet: report the case if one exists, with its row; it is then a point for the sheet, not a defect of the rule.)
4. rules.md as changed: R5 (the table of its rule and its paragraphs), R4, R7, R9, R10, 2.4.4, section 7 (open points) and section 9 (decisions 9.33 to 9.39): does each sentence about what a diver is told match what the engine returns (pick at least fifteen sentences, run each)? Does any sentence quote REQUIREMENTS.md or an answer of Arnaud with words that are not his (grep -F each quotation of REQUIREMENTS.md that the diff adds or changes)?
5. The three sentences that REQUIREMENTS.md got on 2026-12-06 are NOT applied by the rules yet (the next task). Say only this about them: what the engine returns TODAY, on this commit, for (i) a positive check and a pre-breathe with a time held below their duration, (ii) a solid state sensor that reads 0 mV in air, (iii) a cell without an installation date; so that the next task knows its starting point. And read open points O5, O7 and O10 of rules.md: each must change with the next task; list the sentences of rules.md that will then be false.
`

phase('Review')
const [code, domain] = await parallel([
  () => agent(CODE, { label: 'reviewer: M3, decision D37 in the code', phase: 'Review', agentType: 'reviewer' }),
  () => agent(DOMAIN, { label: 'domain-checker: M3, decision D37 on real values', phase: 'Review', agentType: 'domain-checker' }),
])
return { code, domain }
