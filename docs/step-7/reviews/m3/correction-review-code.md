## Review of the M3 correction round (code and checks), commit 4559478

**Verdict: merge.** Every finding sent to the round is closed. Each fault of the first reviews, made again on 4559478, now fails a test of the repository. All 15,900 cases still give the same results as before. Nothing I found blocks the merge. Six items should be done before the gate of M3, and one point about D36 is for the main session.

### Table of findings

| Finding (review, label) | State | Evidence |
|---|---|---|
| Engine 1: an undecided linearity part | closed | 4 faults (filled dropped for a typed column and for a computed part, no fallback attachment, `holds` not a linearity) fail R8.19, R8.23, R8.24, R8.32 |
| Engine 2: the table sync | closed, with a gap left (N3) | The faults of the review fail the sync: the prose of R1.4 changed, its input changed, its Result cell changed, R1.2 commented out, R1.2 moved into a list that never runs. So do mine: a "none" Result made an entry, a row run twice, a duration Result changed. An input changed in the test's setup alone still passes |
| Engine 3: a cell's age skipped silently | closed | 5 faults fail R7.31, R4.17/18, R7.32/33, R4.11 and the `judgeCellAge` unknown-type test |
| Engine 4 with values S3 and S4: durations | closed | 4 faults fail R11.20/26, R11.17/18/21, R11.22, R11.25 and the shipped-file test |
| Engine 5: four mutants that survived | closed | All 22 mutants of the review, adapted, now fail. The four survivors fail R1.15, R1.16, R7.36 and R7.35 |
| Engine 6: `NotJudged` could throw | closed by the types | A sealed `Why` (`WaitsFor` or `Because`) in `lib/rules/judgement.dart`; no fault can be made |
| Engine 7: a part outside its definition | closed | Both guards removed: R8.27 and R9.18 fail |
| Engine 9: an undecided `holds` of a column | closed | R9.19 fails |
| Engine 10: no installation date, undecided cell type | closed | R7.34 fails |
| Closing S1: the data-drives test | closed | With `data_drives_warning_test` alone: a constant level, side or edge of the percent bound fails; so do a constant side of the millivolt bounds, a constant level of LV3 or LV6, a constant side of LV4, and a constant edge, side or level of an age |
| Closing S2 (D36 (2)) | closed, with one test missing (N1) | See D36 (2) below |
| Closing S3: the wrapper | closed | `lib/data/db/zz_finish.dart` fails the test; so does a tear-off `db.completeRun` in `lib/startup` |
| Closing S4: the lint | closed for the two named forms | `DateTime.daysPerWeek * DateTime.daysPerWeek` and `WarningLevel.critical.index` give lint exit 1. Forms still passing: N5 |
| Closing R1: the record compared with the rules | closed | 8 faults in `newWarningOf` (editedByUser, numberRaises, source, distanceRaises, unit, answerValueId, side swapped, info written as warning) each fail `closing_record_test` |
| Closing R4, R5 | closed | rules.md:232 (a typed number keeps its scale) and rules.md:284 (`Duration.microsecondsPer*`) |
| Closing R6 | closed | Provider removed: `cell_rules_provider_test` fails. Day dropped in `runCellOf`: `run_closer_test` fails |
| Values S1 and S2 | closed | Faults "tick records nothing" and "tick records the higher level" fail FIELD-35 (shipped file), R10.6 and R10.12. Side defaulted to low fails the FIELD-39 shipped test |
| Values R2, and the open points | closed | rules.md:691. No test reads `computed_linearity_pct`. Section 7 keeps O3, O5, O7 and O10 open; O6, O8, O9 and O12 are written as decided |
| N1 to N7 | new, none blocks | Below |

### Checks
- **`tools/check.sh`** in `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m3c-a`: **exit 0**.
  - "test report: 81 suites, 1 skipped test(s), 1 allowed"
  - "coverage: 6463 of 6615 lines = 97.70%"
  - the lint step ran, with "Ran 18 tests … OK"
  - last lines: "00:30 +3: All tests passed!", "PASS"
  - log: `/tmp/claude-1000/rc-m3-code/check.log`
- **`git status --short`:** empty before and empty after.
- **`python3 -I tools/gate.py M3`:** "M3: 45 requirements, 0 not proven", exit 0.
  - M0, M1, M2 and M4 to M11 print the same output as in the main checkout.
  - R7.15, R7.22, R7.35 and R7.39 name `M4`; R9.9 to R9.21 name `MC`; R11.13 to R11.16 name `none`. `rowTitle` leaves these out of the title, so gate.py counts none of them as a proof.
- **What must not move:**
  - `git diff d5a2d78 4559478 -- lib/data/db/schema.drift drift_schemas test/data/db/kept lib/data/db/run_hash.dart` is empty.
  - The kept-file test passes, run on its own: "CHK-37 the kept file of version 1 … upgrades to the current schema … All tests passed".
  - The 15,900 cases: 0 differences with the independent oracle, and 0 differences with the output at 18aaf0f (bounds 596, tolerances 172, linearity 7076, ages 7056).
- **Not run:** nothing in this lens needs a device.

### D36 (1), worked out
I enumerated 4272 cases of `judgeLimit` (`/tmp/claude-1000/rc-m3-code/d36.out`):
- the undecided part is any combination of level, side, edge, number, unit and hardware;
- the value is far below, just below, on, just above or far above the number;
- tolerances likewise.

Results:
- **The code never records a warning where the answers differ.**
- **It never gives "nothing" where any answer raises.**
- Rows with an undecided number are artefacts of my oracle and are left out: an undecided number can take any value, so the answers always differ.

Departures:
- **(a) Against D36's own wording (N2).** Two cases where every answer gives the same result and the code says "not judged":
  - **Side undecided, edge decided "raises", value exactly on the number.** Both sides raise the decided level. The code returns `LimitUnjudged(WaitsFor(side), wouldRaise: true)`, for a bound and for a `CompareRule`; the age path (`_judgeLevel`) does the same.
  - **A level whose cell type is undecided, in a file of one cell type.** Every answer applies. `_levelCheck` (judge_run.dart) sets `wouldRaise: everyAnswerApplies` and still does not record. The age path enumerates `typeAnswers` false and true even when the file has one type. The author declares this (R4.19, item 9.27).
  - **Reach:** none today. Only V14 is partly decided in the generated files, with side and edge both undecided, and the cell types file has two types.
  - **Correction:** route the side through `everyAnswer`; enumerate the cell types the file has. Before the gate of M3.
- **(b) By D36's letter, but the diver gets less than every answer gives:**
  - **Level undecided, value beyond the number under every side and edge:** every answer gives at least info, and nothing is recorded.
  - **Age bound with an undecided edge, on the limit date (R7.37 to R7.39):** the record reads nearing level, then nothing, then the level of the bound, over three days. On the limit day every answer gives at least the nearing level.
  - **REQUIREMENTS.md:** L87, "**Out of range or failed item:** warn and record.", says otherwise. For a printed range, L88 sets the lowest level at "a warning".
  - **Reach:** none today (no undecided level, and every age edge is decided).
  - **For the main session:** extend the failed-tick rule (record the lowest level every answer reaches; the rest is "not judged") to an undecided level and to an undecided age edge.
  - **A value that no answer raises**, with the level or side undecided: "not judged". That is more than "nothing", never less.
- **Empty edge:**
  - **Telling it apart:** a bound or comparison with `limit_side` set and `limit_number_raises_level` NULL, or a tolerance with the distance set and its flag NULL, means the edge was undecided. No form leaves that column empty by nature (`none` has no side and no number). The kept file has no such row.
  - **Hash:** `run_hash.dart` hashes the column with null distinct from 0. `closing_record_test` reopens the file and verifies the hash of a row with an empty edge; a fault that drops the flag fails it.
  - **Doc:** the sentence at rules.md:234, "The value was strictly beyond the number", is false for a `cellAgeNearing` row with an empty edge (R7.39) (N4).

### D36 (2), worked out
- **The judge throws an `Exception`, a `StackOverflowError` (deep recursion), a thrown `String`, or an `ArgumentError` named `reason`:**
  - The completion is refused, with nothing written and the run unchanged.
  - The abort is recorded with exactly one row `notJudgedAtClosing`, level warning, empty limit.
  - Its hash verifies, also after the file is reopened.
- **Copies that do not decode:** the same, by the repository's own test.
- **The judge throws and the database fails:** the abort fails, with nothing written.
- **Faults:**
  - The repository's tests catch: catch only `Exception`; completion falls back like an abort; level critical; the abort swallows a database failure; the fallback drops the given judge.
- **Can the row be written on a run whose judgement did not fail?**
  - In the code: no. It is written only when `warningsAtClosing` throws. My probe of a clean abort and of an abort with 10 warnings showed no such row.
  - In the tests: nothing pins it. The fault "write `notJudgedAtClosing` when the judgement returns no warning" passes the whole `flutter test` (+1696) (N1).
- **A judged row that the database refuses:** not reachable from a file that decodes. The format already bounds every decimal to a 64-bit scaled integer (`checkedDecimal`, `format_reader.dart:434`), and the decoder restricts identifiers.

### Blocks the merge
None.

### Does not block the merge
- **N1, before the gate of M3.** No test proves that the abort of a run whose judgement succeeds writes no `notJudgedAtClosing` row (fault F2b passes every test). Add: abort a clean run and expect zero rows.
- **N2, before the gate of M3.** The two departures from D36's wording in (a): side undecided at the number with a raising edge, and the cell type in a one-type file. Correct them as said in (a), each with a row.
- **N3, nothing or later.** The table sync ties the document's text and the expected result, not the input that runs.
  - Changing R1.4's setup to 30.548 passes.
  - Emptying R1.2's setup ("none" kept) passes.
- **N4, before the gate of M3.** Correct rules.md:234 for nearing rows.
- **N5, later.** Lint survivors (lint exit 0; `check.sh` not rerun on them):
  - `LimitSide.values.last.index`
  - `WarningLevel.values.last.index`
  - `WarningLevel.values.indexOf(WarningLevel.critical)`
  - `WarningLevel.critical.wire.length`
  - `BigInt.two.toInt()`
  - `CalendarDate.maximum.year ~/ CalendarDate.maximum.year`
  - `[for (final _ in WarningLevel.values) _].length`
  - plus the author's own list
  - Most likely for an honest author: `BigInt.two` and `.values.last.index`. Refuse `.index` after `.values.first/last`, and list the allowed `BigInt` names.
  - `ALLOWED` is unchanged (7 entries, all arithmetic).
- **N6, before gate 1.** The oracle `undecidedMet` in `shipped_files_run_test.dart` still encodes the rule from before D36 (engine 11, not sent to the round; the author says so).
- **N7, later (domain-checker).** Failed R46, a pre-breathe with its tick open (Q27), records GR8 and also "not judged GR9 / Q27". checklist-format.md:327 says "A pre-breathe never has a `mandatory` tick".
- **gates.md, before the gate of M3.** Row M3 should list `test/data/repositories/closing_record_test.dart` (noted by the author).

### Tests removed or loosened, with their reasons
- **Rows of the document:** 180 at 18aaf0f, now 226 (46 added, none removed).
  - All 226 run: the sync test passes. The "215" of the brief was the count at 3a5b090.
  - Only 8 old rows changed their input or expected cells, all for D36 (1): R4.9, R5.4, R5.6, R5.13, R5.16, R6.5, R10.6, R10.7.
  - R5.16 moved its value from 6.0 to 6.35. Two limits both raised at 6.0 with an undecided edge is no longer a row; R5.4 covers one limit at 6.0.
- **`run_closer_test`:** "what the judgement throws stops the closing…" is replaced. Its abort expectation is reversed by D36 (2); its completion part is kept.
- **`table_sync_test`:** two old tests are replaced by the comparison of the rows that ran.
- No other expectation is loosened.
- No domain value without a quote in the new tests: the shipped-file tests read their numbers from the generated files; `0.5` and `2` are multipliers.

### Requirements without a test, and gaps of the trace
- gate.py: 0 of 45 not proven.
- Gaps of the trace in this lens: none new.

### Not reviewed
- The domain values on real files (the domain-checker's).
- `statements_test`, `whole_run_test`, `shipped_levels_test` beyond running them.
- `tools/lint/tests` beyond running them.
- The integration tests beyond `check.sh`.
- REQUIREMENTS.md: only the lines cited (L86 to L89, L103, L173, L179), not read whole.
- The plan, the coverage file and the trace: only as they concern D36 and the gate.

### Questions for Arnaud
None.

All probes, fault scripts and outputs are in `/tmp/claude-1000/rc-m3-code` (the copy is in `copy/`).
