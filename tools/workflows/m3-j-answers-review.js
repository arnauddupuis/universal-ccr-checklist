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
  name: 'm3-j-answers-review',
  description: 'Milestone M3: one reviewer and one domain-checker read the task that makes the rules apply Arnaud\'s answers J1, J2 and J4, before its merge',
  phases: [
    { title: 'Review', detail: 'a reviewer on the code and its tests, a domain-checker on what a diver is told' },
  ],
}

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const WT = ROOT + '/.claude/worktrees/'
const REV = 'docs/step-7/reviews/m3/'
const SP = '/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/d29a6742-d9e0-4921-9cc8-e204baf9f534/scratchpad/'
const JOURNAL = '/home/arnaud/.claude/projects/-home-arnaud-Code-universal-ccr-checklist/d29a6742-d9e0-4921-9cc8-e204baf9f534/subagents/workflows/wf_5516d01e-e1a/journal.jsonl'

const COMMON = (who, checkout, scratch) => `You are called as the ${who} of this project.

Milestone: M3, "Rules and shipped cell types" (docs/step-5/plan.md, "Milestones"; docs/step-7/gates.md, row M3). These rules decide what a diver is told about his oxygen cells before a dive. You check THE LAST TASK of the milestone before the main session merges its branch and asks for the review of the gate.

What the task is. Arnaud, the domain expert, answered three questions on 2026-12-06 (J1, J2 and J4 of docs/step-7/questions-for-arnaud.md; his chat answers are kept whole in docs/step-7/chat-2026-12-06-m3-rules.md). REQUIREMENTS.md got these sentences (requirements FIELD-57, FIELD-58, CELL-33, CELL-34 of docs/step-7/requirements-reading.md):
- "A timed test stopped before its duration is recorded and is a warning; this includes the pre-breathe. For the positive and negative checks, if the time defined by the checklist is not reached, it is a critical warning."
- "A cell without an installation date gets a warning that says so. It is an info (blue): if the cell is too old, the linearity check will show it."
- "When a solid state sensor reads 0 mV in air, it is a critical warning: the potential causes are multiple (lack of power, faulty wiring, sensor failure, reversed polarity, etc.) but are all life threatening."
He refused, in sharp words, a sentence that widened the last one: "I answered your question only and my answer only applies to solid state sensor. I did not mention galvanic cells in my answer." A rule that reaches more than its sentence names is therefore a grave finding, as grave as one that reaches less.
The four levels are general rules GR10 to GR13 of docs/content/cell-types.md (drafted by a content-drafter, checked by a domain-checker: ${REV}j-sheet-check.md), and decision D39 of docs/step-7/decisions.md says how the rules apply them; D39 also settles three points left by the reviews of the task before (decision D37). D37, D38 and D39 were taken by the main session and are not for you to reopen, but say so plainly if the code does something else than they say, or if it tells a diver something that a sentence of REQUIREMENTS.md contradicts.

What to check: commit bf4fe25 (the task: "GIT_OPTIONAL_LOCKS=0 git diff b0aab8a bf4fe25", 25 files; main is at b0aab8a). Your checkout, a detached checkout of bf4fe25 made for you alone: ${checkout}. Run tools/check.sh in it once, first (it gets the packages and regenerates the files that git ignores); report its last lines, its exit code, and git status --short before and after. "python3 -I tools/gate.py M3" must print "M3: 49 requirements, 0 not proven".

YOUR SCRATCH FOLDER, yours alone: ${scratch} (create it). Every copy, probe and output goes there. Never write or delete anything else under /tmp/claude-1000/ (the folders of earlier agents are kept, read only, for their probes), nothing in the checkout beyond what tools/check.sh generates, nothing in the main checkout ${ROOT}.

Read first, in your checkout: decisions D35 to D39; the brief of the task, ${ROOT}/tools/workflows/m3-j-answers.js (a file of the main checkout, not committed yet: read only); the author's report: the "report" field of the one result line of ${JOURNAL} (read it with python3 and json); the two reviews that the task answers, ${REV}d37-review-code.md and ${REV}d37-review-on-real-values.md.

Rules that your instructions may not hold yet: Arnaud has asked for fewer questions (decision D20): an engineering point is a finding with the correction you recommend, never a question for him. Your report starts with one table (the point; closed, not closed or new defect; the evidence in a few words). Then the findings in two groups only: "Blocks the merge" and "Does not block the merge" (each with where it should go: before the gate of M3; a later milestone, named; or nothing). Then your verdict in one line: merge, or correct first, with what to correct.
`

const CODE = COMMON('reviewer', WT + 'review-j-a', SP + 'rv-j-code') + `
YOUR LENS: the code and its tests. A domain-checker works out what a diver is told on the real files: do not repeat that.

1. Each rule, enumerated by YOU with an oracle of your own that shares no line with lib/rules.
 (a) The timed test (D39 (1) and (2)): every role (negative check, positive check, pre-breathe, none, two roles on one row, a role left open), every kind of duration (a minimum, a maximum, the default of a general rule, a duration left open, a duration whose "keep going" alone is open, no duration), a time held absent, zero, one microsecond below, equal, above; every state of the step; GR10 and GR11 at each level, open, missing. Expected: ONE warning when a recorded time is below the duration, at the level of GR11 for a check and of GR10 otherwise; nothing without a time held or at the duration; D37 where a part is open.
 (b) The cell without an installation date (D39 (4)): each kind of cell, a type known, unknown, left open; with and without a manufacture date; a run dated today and in the past; GR12 at each level, open, missing. Once per cell.
 (c) The solid state sensor at 0 mV in air (D39 (3)): the kind (solid state, galvanic, open, type unknown), the reading (air, oxygen, a value that is neither), the value (0, 0.0, 0.00, 0.01, a negative number, -0), with a worksheet and without one. Expected: the warning of GR13 ONLY for solid state AND air AND zero; the levels of a galvanic cell exactly as before; the linearity still "not judged" on a zero divisor.
 (d) A general rule whose value is a level, left open (D39 (6)): GR5, GR7, GR8 to GR13, alone and with another part open: D37 (c), with the question of the general rule named.
 Every difference between your oracle and lib/rules is a finding; the gravest is a warning that the sentence does not name, or a missing warning that it names.
2. Nothing that was right may move. The 15,900 cases recomputed apart (/tmp/claude-1000/rc-m3-code: cases.json, cmp.py, tools/, copy/test/probe/arith_probe_test.dart) give 0 differences: run them yourself. The enumeration of D37 by the last reviewer (${SP}rv-d37-code: src/d37_probe_test.dart, src/oracle.py, probe.json; read only, copy them) must still give 0 differences where no general rule is open and no cell lacks an installation date; explain every difference by an item of the task. "GIT_OPTIONAL_LOCKS=0 git diff b0aab8a bf4fe25 -- lib/data/db/schema.drift drift_schemas test/data/db/kept lib/data/db/run_hash.dart" must be empty.
3. Gate 2, no domain value in the code: no level word, no zero, no duration and no number of these rules is written in lib/rules or decided by a constant; the lint needed no new exception; "is zero" is a method of the exact decimal and "-0" and "0.00" are zero; a test that asserts a shipped level reads it out of the quoted sentence of REQUIREMENTS.md (test/rules/shipped_levels_test.dart for GR10 to GR13): change the level word of GR10, GR11, GR12 and GR13 in a copy of the sheet, one at a time, regenerate, and show that the test fails each time; change the level of each in the decoded copy and show that test/rules/data_drives_warning_test.dart moves.
4. The record: the three new cause words (timedTestStopped, solidStateReadsZero, cellInstallationDateMissing) are words in an existing column: no schema change, the hash covers them, the kept file of version 1 still verifies, test/data/vocabulary_test.dart or its like pins what must be pinned; a recorded row of each can be told from every other row by a reader (rules.md 2.4.2 and 2.4.4, database.md); test/data/repositories/closing_record_test.dart compares each with the rules after the file is reopened: make a fault for each cause in the mapping and show that it fails.
5. The tests, by faults of your own (not those of the author's list): at least twelve, among them: the comparison of the time held made with a rounded number of seconds; the default duration not used; GR11 chosen by the kind of the duration and not by the role; GR12 given twice for a cell with two values; GR13 given for a value of a worksheet column in oxygen; an open general rule recorded at the middle level; the question of the tick dropped when a general rule is open too. Say which test fails with which message, or that none does.
6. The small points of the last reviews (N1, N2, N3, N4, N6 of the code review; F1 to F4 of the domain check): each closed or not, with the evidence. The whole diff for new defects: judgeRun still never throws (an input with every part open at once, a role open with no duration, a time held on a row with no duration, a negative time held); no dead code left by the removed names (readLevelRule, candidates, the two reasons); the 45 rows added and the 11 changed are in rules.md with their Result cell and run (table_sync); no row removed; no test loosened without its reason (the author changed a test of run_closer_test.dart that used a cell without an installation date as its example: is what that test proves still proved?); every quotation of REQUIREMENTS.md, of an answer of Arnaud and of D35 to D39 that the diff adds is found word for word (grep -F each).
`

const DOMAIN = COMMON('domain-checker', WT + 'review-j-b', SP + 'rv-j-domain') + `
WHAT TO CHECK: what the rules now tell a diver, on the real generated files and on Arnaud's own values, against REQUIREMENTS.md and his answers, word for word; and that nothing they told him before has moved. A reviewer reads the code and its tests: do not repeat that. You run the engine lib/rules; you do not review it as code. The generated checklist files of assets/checklists/ are drafts: not a source.

1. The sheet: "sha256sum docs/content/cell-types.md" must print b57fa65c479e68e7e12b420668fb2fe435dbf0e954e184711c86867db3eea052 (the file that the last domain check read: ${REV}j-sheet-check.md); "GIT_OPTIONAL_LOCKS=0 git diff b0aab8a bf4fe25 -- docs/content" shows only the four general rules and the line of the last numbers; the reading copy docs/step-7/views/cell-types.view.md is the one the sheet gives; the three sheets pass "python3 -I -B tools/content/sheet.py check"; the generated cell types file holds GR10 to GR13 with the level of each sentence.
2. Each of the three sentences on the REAL generated Sidewinder file and cell types file, case by case, with a probe test of your own in a COPY of the checkout under your scratch folder. Write FIRST what the sentence gives, then what the engine returns and what it would record.
 (a) The negative check (its timer "stops at 60 seconds", a maximum), the positive check (3 minutes by default) and the pre-breathe (5 minutes; its role and its tick are left open by the draft, questions Q27 and Q28): a time held of 1 s, one second below the duration, exactly the duration, above it, and no time held at all; with the step passed, failed, skipped. Expected from his sentences: critical for the two checks below their time, a warning for the pre-breathe below its time, nothing at or above, nothing without a time held (D39 (1): the timer is offered, not imposed; REQUIREMENTS.md: "offers a button to run a timer if the user wants to"). For the pre-breathe whose role is open, say what a diver is told and whether any possible answer of Q27 makes it false.
 (b) A cell without an installation date: galvanic and solid state, with and without a manufacture date, at the date of the run and in a run dated in the past: an info, once per cell; what else the diver is told about the age of that cell; whether anything recorded before for such a cell is now missing.
 (c) A solid state sensor: 0, 0.0, 0.01, 0.1 mV in air; 0 mV in oxygen; a negative number in air; with and without a reading in oxygen; and a GALVANIC cell at 0 mV in air and in oxygen: its warnings must be exactly those of before the task (compare with the output of the last check). The warning of GR13 for a solid state sensor that reads 0 mV in air and for nothing else.
3. Nothing that was right may have moved. The probes of the last domain check are in ${SP}rv-d37-domain (read only: copy/test/probe/domain_probe_test.dart, partial_probe_test.dart, duration_probe_test.dart, d37_probe_test.dart, scripts/, and their outputs probe-output.txt, partial-output.txt, duration-output.txt, d37-output.txt). Copy them, adapt them to the changed API (the author's report lists the changes), run them on this commit and diff each output with the old one. ARNAUD'S 27 CONFIRMED CELLS, the millivolt levels, the linearity at 74.99, 75.00 and 75.01, the ages around each limit and the durations must be the same, line for line. Give the counts and explain EVERY line that differs by one of the three sentences or by D39 (6) (a general rule left open).
4. rules.md as changed: open points O5, O7 and O10 are settled with his sentences and nothing more; every sentence that the last check listed as becoming false (its point 4) is corrected; R4 (rule 7 and its rows), R7 (rule 7), R11 (rule 6 and its rows), 2.3, 2.4.2, 2.4.4, 2.5 and decisions 9.40 to 9.51: pick at least twenty sentences about what a diver is told and run each against the engine. grep -F every quotation of REQUIREMENTS.md, of an answer of Arnaud (questions-for-arnaud.md, the chat file, the plan) and of a decision that the diff adds: each must be found word for word; a sentence of ours written in quotation marks as if it were his is a finding.
5. Decisions of the author that touch what a diver is told (rules.md 9.40 to 9.51): for each, is there a sentence of REQUIREMENTS.md or an answer that it contradicts, or that it widens? In particular: 9.44 (the state of the step does not matter for a time held: a FAILED positive check held 2 minutes records what?), 9.43 (two roles on one row), 9.46 (the info of the missing installation date is given only when the type of the cell is known: what does a diver see for a cell whose type is not known?), 9.42 (the answers of an open role).
6. What is still open after this task, for the gate of M3: list every "not judged" that the real Sidewinder draft still gives a diver on a run with ordinary values, with its question, so that the main session knows what the sheets must decide; and every text that a screen will need for the three new warnings (none exists on docs/content/app-texts.md: say so; it is for a later milestone).
`

phase('Review')
const [code, domain] = await parallel([
  () => agent(CODE, { label: 'reviewer: M3, the rules of J1, J2 and J4', phase: 'Review', agentType: 'reviewer' }),
  () => agent(DOMAIN, { label: 'domain-checker: M3, the three sentences on real values', phase: 'Review', agentType: 'domain-checker' }),
])
return { code, domain }
