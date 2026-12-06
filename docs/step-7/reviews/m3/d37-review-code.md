## Review of the D37 task of M3 (code and tests): commit 0e32a81, a merge of the task 0fb6a72 into main

**Verdict: merge.** Nothing blocks. Six non-blocking points go to the next small task of M3; the two on the age record are the most important.

| Point | Status | Evidence |
|---|---|---|
| D37 (a) to (d) for a bound, a tolerance, a comparison and a tolerance between two answers | Closed | My enumeration of 4,824 cases gives 0 differences with my own oracle. It covers level, side, edge, hardware and cell type (one type, two types, same, other, all), each value position, and several parts open at once. |
| D37 for an age level | Closed by the letter of D37; new defect in the record and the doc | 33,104 cases, 0 differences by level. In 400 cases, all where the level of the time before (GR5) is above the level of the limit, the recorded cause is one that some answer does not give (N1). |
| D37 for an open tick (GR8 and GR9 each info, warning, critical, open or missing) | Closed | 25 of 25 cases match. |
| An open number, unit, centre, distance or whole limit stays "not judged" whatever the value | Closed | 288 open bounds and 76 other forms (tolerance, rule, `UndecidedLimit`, `UndecidedRule`, an age with an open number): none is judged. A decided hardware that excludes the unit still gives "does not apply". |
| Nothing that was right moved | Closed | The 15,900 cases: bounds 596, tolerances 172, linearity 7,076, ages 7,056, 0 differences each. `git diff 6f433a4 0e32a81 -- lib/data/db drift_schemas test/data/db/kept` is empty. |
| The record (2.4.4): can a reader tell each shape, and does the hash cover null? | Closed, except N1 | A side NULL beside a number with no distance appears only for an open side. A NULL edge appears only for an open edge. An open level shows in the frozen copy. `canonicalJson` writes `null` apart from any value (run_hash.dart:481-492). No CHECK of schema.drift 301-331 is relied on that does not exist. |
| B: an abort whose judgement succeeds writes no `notJudgedAtClosing` row | Closed | My faults RB1 and RB2 fail the new test of run_closer_test.dart. |
| C: the oracle of shipped_files_run_test.dart | Closed, with limited reach | It does not see recorded warnings (N3), and no variant opens a hardware condition or the cell type of a `PartLimit` level (N4). |
| D: closing_record_test, second run | Closed | My faults RD4, RD5 and RD6, each changing only one D37 shape, fail that test. |
| E: gates.md, row M3 | Closed | No tool reads gates.md, so a fault there fails nothing; that is expected of a document. |
| Dead code after the API change | New defect | `candidates<T>` at lib/rules/limits.dart:156 has no caller left (N2). |
| A gap in the tests | New defect | The cell type of a linearity level that names another part (judge_run.dart:757) has no test (N4). |
| Quotes of D35 to D37 in rules.md | Closed | Each found with `grep -F` (count 1), including (a) to (d) and the "at least" sentence. |
| gate.py M3 | As expected | "49 requirements, 4 not proven": exactly FIELD-57, FIELD-58, CELL-33 and CELL-34. M0, M1, M2 and M4 to M11 print the same output as in the main checkout. |

### Checks
- **`tools/check.sh`** in `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-d37-a`: **exit 0**.
  - "00:40 +2147 ~1: All tests passed!"
  - "test report: 81 suites, 1 skipped test(s), 1 allowed"
  - "coverage: 6486 of 6652 lines = 97.50% (minimum 85%)"
  - gate 2 lint: "Ran 18 tests … OK"
  - Linux integration tests: "00:31 +3: All tests passed!", "PASS"
  - Log: `/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/d29a6742-d9e0-4921-9cc8-e204baf9f534/scratchpad/rv-d37-code/check.log`
- **`git status --short`:** empty before, empty after.
- **`python3 -I tools/gate.py M3`:** "M3: 49 requirements, 4 not proven", exit 1, the four as listed in the table.
- **What the merge brings:** `git diff --stat 0fb6a72 0e32a81` lists only REQUIREMENTS.md, HANDOFF, the coverage and reading files, questions-for-arnaud, a chat log, generate.py, tools/check.sh and the brief. Nothing under lib/ or test/.
- **Rows of rules.md:** 226 before, 252 now. 26 added (R4.20, R5.20 to R5.26, R6.9, R6.10, R7.44 to R7.52, R8.33, R8.34, R9.24 to R9.27, R10.14), 7 changed (R4.19, R5.7, R5.8, R5.19, R7.38, R10.6, R10.12), none removed.
  - table_sync passes inside check.sh.
  - No test line was removed apart from the old cells of those 7 rows.
  - The shipped-files oracle changed from exact pairs (key, question) to "the question named is one of the open questions of the key".
- **Not run:** nothing in this lens needs a device.

### My probes
All in `/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/d29a6742-d9e0-4921-9cc8-e204baf9f534/scratchpad/rv-d37-code/`, run in my copies `copy/` and `copy2/`.

- **Main enumeration:** `src/d37_probe_test.dart` writes `probe.json` (38,568 cases); `src/oracle.py` judges them. The oracle is Python, uses Fractions and datetime, and shares no line with lib/rules.
  - Values for a bound: 5, 9.99, 10, 10.01, 15.
  - Values for a tolerance: 5, 7.99, 8, 8.01, 10, 11.99, 12, 12.01, 15.
  - Ages, with a limit date of 2026-01-15 and a time before of one month: before the start, before the time before, its first day, inside it, the day before, the limit day, the day after, far after.
  - GR5 at info, warning or critical, or GR4 missing.
- **Tick and other open parts:** `copy2/test/probe/tick_open_probe_test.dart`.
- **judgeRun never throws:** `copy2/test/probe/robust_d37_probe_test.dart`. It does not throw with every level, side, edge, hardware, cell type, tick, rule and general rule open at once on four dates, with an empty cell types file, or with a linearity level that names a part outside its definition.
- **The 15,900 cases:** run with copies of the first reviewer's `arith_probe_test.dart` and `cmp.py` in `arith/`. Only the paths changed; the probe compiled as it was.
- **Faults:** `faults-*.json` and `faults-*.out`, applied by `src/fault.py`. The copy's lib/ is identical to the checkout's after the faults (`diff -rq`).

### Blocks the merge
None.

### Does not block the merge

**N1. An age level whose level is below GR5: the record names a cause that one answer does not give, and rules.md 2.4.4 says the contrary.** For the next small task of M3.
- **Limit day, edge open.** With LV21 info and GR5 warning, the code records info/cellAge with an empty edge (R7.45). Under the answer "the limit day does not raise", the cell gets warning/cellAgeNearing.
  - The level is right by D37 (c): info is the lowest.
  - D37's own sentence "a cell on the day of its age limit, with the edge open, records what the day before recorded (the time before the limit)" does not hold here. The day before recorded warning/cellAgeNearing.
  - rules.md:238 says that for `cellAge` with an empty edge "every answer of the edge raises the level recorded: the value was strictly beyond the number". R7.45 itself is a counter-example: the run is on the limit date.
- **Side open, inside the time before.** With the level below GR5, the code records cellAge with `limit_side` NULL. rules.md:239 says that for an age with an open side "the time before is recorded" (R7.49).
  - No row covers this case.
  - 360 of my 400 cases are this one.
- **Reach:** none today. The shipped GR5 is info, the lowest level, so no age level can be below it.
- **Correction:**
  - Rewrite rules.md 2.4.4, lines 238-239, so that a reader knows a cellAge row with an empty edge or side may be on the limit date or inside the time before.
  - Add a row for the open side with the level below GR5.
  - Say in rules.md that the "records what the day before recorded" sentence of D37 holds only when GR5 is not above the level.
  - If the main session prefers that the recorded cause also hold under every answer, that is a change to D37, not to the code.

**N2. Dead code.** For the next small task.
- `candidates<T>` at lib/rules/limits.dart:156 lost its last caller with `everyAnswer` (it had five at 6f433a4).
- Remove it.

**N3. The shipped-files oracle cannot see a recorded warning.** For the next small task, or before gate 1.
- `undecidedMet` compares only the keys of the "not judged" entries that carry a question.
- Under D37 a key in case (c) and a key in case (d) give the same entry. So "case (d) recorded at its lowest level, with the real question as `mayBeHigher`" (my RA6b) passes every whole-run oracle test of the shipped files and of the variants.
  - Only the dedicated V14 test fails: "…a printed limit whose side the sheet has not decided stays not judged, also far below and far above its number…".
  - The tables catch it as well (RA6: 421 failures in test/rules).
- What the loosening to "one of the open questions" loses: which question is named. My RC4 ("always name the first open question") passes the oracle; R5.22 and R6.9 catch it.
- Sharing `computePart` and `shownForLimits` loses nothing about what is open: `_outcomes` and `_typeAnswers` are written in the test, and my faults RC1 and RA15 fail the oracle.
- **Correction:**
  - Have the oracle also give, for each key, whether some answer gives nothing.
  - Assert that no recorded warning carries a key where it does.

**N4. Two paths with no test, and no variant for them.** For the next small task.
- The cell type of a linearity level that names another part's limits (judge_run.dart:757): my RA14 and RC5 (pass `null` instead of `type`) pass all of test/rules and the oracle.
- An open hardware condition: no variant opens one, so my RC2 passes the oracle. RA8 fails test/rules, so this is only a limit of the oracle.
- **Correction:**
  - Add a row: a linearity `PartLimit` level naming another part, with its cell type open, in a file of two types.
  - Add a variant with the hardware open.

**N5. The four rows the author says pass on the old code (R4.20, R5.21, R5.25, R8.34).**
- They pin behaviour that D37 must not change; they are not a gap.
- Each catches a fault of its own:
  - R4.20 catches RA1, RA2 and RA7.
  - R8.34 catches RA7.
  - R5.25 alone catches my RA17 (an open number with an open level recorded at the lowest level).
  - R5.21 is (d) under an open side; RA2b covers it.
- Keep them.

**N6. Quotes in rules.md.**
- "never applied" (9.3, which says D36 "replaced "never applied" (decision C as first written)") is found neither in decisions.md nor in tools/workflows/m3-rules.js. It predates this task.
- The quotes of "Decision C" ("A limit, a level, a duration or a rule that the sheet has NOT decided …" and "A value that is missing gives no warning about its range") are found word for word in m3-rules.js, line 28.
- The quotes of "Decision F" are found there too, line 30: each half of "The linearity and every other computed value use exact arithmetic on decimals. [...] and the limit is judged on the value as shown." Also "and the limit is judged on the value as shown".
- None of these is in decisions.md: D35 records only part of the decisions A to F of that brief.
- **Recommendation:**
  - The main session completes D35, or adds a D-row, with the full text of C and F.
  - Until then, rules.md should cite them as "the brief of M3, tools/workflows/m3-rules.js, decision C/F", not as recorded decisions.
  - Rewrite 9.3 without "never applied".

### Faults, by item
No fault from the author's list was reused.

**Item A:** 17 faults (RA1 to RA17) on test/rules. All fail except RA14:

| Fault | What failed |
|---|---|
| RA1, the highest answer recorded | R4.20, R5.7, R5.23, R5.24, R7.38, R7.44, R7.45, R7.47, R7.49, R7.52, R9.25, R9.26, R10.6, R10.12 |
| RA2, info left out of the answers of an open level | R4.20, R5.7, R5.23 |
| RA2b, the last answer left out of every open part | 414 tests |
| RA3, a decided cell type "all" forgotten | R4.6, R8.32 |
| RA3b, an open cell type without "all" | 80 tests |
| RA4, the age tie-break reversed | R7.44, R7.52 |
| RA5, case (a) answered "not judged" | 46 tests |
| RA6, case (d) recorded | 421 tests |
| RA7, the "may be higher" entry dropped | R4.20, R5.7, R5.23, R5.24, R8.34, R9.25, R9.26, variants |
| RA8, an open hardware taken as "applies" | 2 tests |
| RA9, the cell type part of an age ignored | 18 tests |
| RA10, "the same" for an age ignores the cause | R7.44, R7.52 |
| RA11, a level open on a tolerance between two answers taken as warning | R9.26 |
| RA12, an open equal-raises recorded as true | R9.20 |
| RA13, the tick entry names the lower rule | R10.6, R10.12 |
| RA14, the cell type of a level naming another part dropped | **passes every test** (N4) |
| RA15, the level of an age taken as warning | R7.47, LV1/LV2/LV7 variants |
| RA16, the cell type of a linearity level's own limit dropped | R8.29 |
| RA17, an open number with an open level judged | R5.25 only |

**Item B:**
- RB1, an abort always appends the row: fails "an abort whose judgement succeeds writes no row "notJudgedAtClosing"…" and two other tests.
- RB2, the row replaces the warnings: fails the same tests.

**Item C:** faults run against shipped_files_run_test.dart alone.

| Fault | What failed |
|---|---|
| RC1, an open cell type in a two-type file treated as one type | 64 tests |
| RC2, an open hardware taken as "applies" | passes (N4) |
| RC3, the highest answer recorded | only the tick test of that file |
| RC4, (d) always names the first open question | passes the oracle (N3); fails R5.22 and R6.9 in test/rules |
| RC5, same as RA14 | passes (N4) |
| RA5 | fails 24 tests of that file |
| RA6 | fails 381 tests of that file |
| RA6b | only the V14 test (N3) |

**Item D:**
- RD4, an open side of a bound written as high: fails only the new D37 run of closing_record_test.
- RD5, the open edge of an age row written as false: same.
- RD6, a (c) row written one level higher: same.
- The broader RD1, RD2 and RD3 fail 8 to 10 tests each.

**Item E:**
- Misnaming the file in gates.md, or dropping the sentence: gate.py still prints "49, 4 not proven".
- Nothing reads gates.md (grep of tools/ and test/).

### API changes
- `LimitUnjudged.wouldRaise` is gone. `wouldRaise` is now read only in lib/rules (judge_run.dart:230, cell_age.dart:105, answer_rules.dart:203) and in the summaries of the tests: no caller reads it wrongly.
- `levelApplies` is gone, with no reference left.
- No new exception was needed for the lint. tools/, docs/content, input_data, assets and lib/data are unchanged by the task.

### Requirements without a test, and gaps of the trace
- FIELD-57, FIELD-58, CELL-33 and CELL-34 are not proven. They come from the merge of REQUIREMENTS.md (2026-12-06) and are the next task, not a finding of this one.
- Section 4 of docs/step-5/research/requirements-trace.md: not re-read (see below).

### What I did not review
- Line by line: the rewritten prose of R5, decisions 9.33 to 9.39, the diffs of r04 and r06 to r10, run_closer_test.dart, and the age half of the oracle (shipped_files_run_test.dart from line 839). I covered them only through faults and table_sync.
- Section 4 of the requirements trace.
- Arnaud's 27 cells and the domain probe: that is the domain-checker's lens.

### Questions for Arnaud
None.
