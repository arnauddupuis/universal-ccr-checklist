# M3, stages 2 and 3: the specification corrected, then the rules built from it

The rules are built in `lib/rules` and the specification is corrected and committed. `tools/check.sh` exits 0. `python3 -I tools/gate.py M3` still fails on 8 requirements: 7 of them wait for the shipped-levels test of stage 4, and one (FIELD-06) needs the database.

## For the main session first

1. **A1 conflict, which value a limit on a computed value judges.** Two of our documents disagree; I picked neither.
   - Plan, row "Numbers": "One exception, decided by Arnaud (A6): the 75% limit is judged on the percentage as it is shown".
   - Decision F: "The linearity and every other computed value use exact arithmetic on decimals. [...] and the limit is judged on the value as shown."
   - The linearity is judged as shown, as L124 says. Any other computed value under a limit or a rule returns "not judged", reason `computedJudgementNotDecided`. This is open point O15, rule R8 5a, row R8.16. No shipped sheet reaches this case today.
2. **`hardwareOptions` is an input beyond decision A's list.** It is the run's frozen copy `RunRow.unitHardwareOptions`, and is needed for the hardware conditions of R6.
3. **The adapter and FIELD-06 need an owner.** Building `NewWarning` / `recordWarning`, and the proof that `completeRun` succeeds after a critical warning, both need `lib/data`. That is not my folder.
   - R1.13 now asserts every field of the warning in pure Dart.
   - No test names FIELD-06.
4. **46 or 45 requirements.** The brief says 46; `docs/step-5/requirements-coverage.md` has 45, and `gate.py` prints "45 requirements".
5. **Literals left in `lib/rules`:**
   - `ExactDecimal.fromInt(100)`, the hundred of "per cent", in `lib/rules/computed.dart`.
   - In `judge_run.dart`, `_Order`: the comparison results `0`, `-1`, `1`, one `< 0`, and the counter start `int _seq = 0`.
   - Everything else uses names: `DateTime.monthsPerYear`, `DateTime.january`, `BigInt.one`, `ExactDecimal.zero.scale`, `Duration.microsecondsPerSecond` / `microsecondsPerMinute`, `singleOrNull`.
   - The stage-4 lint must either allow these or move the hundred to `lib/core/numbers`, which I do not own.
6. **B3 is kept against the checker's suggestion.** A test held less than its minimum still returns "not judged", reason `heldBelowMinimum`, and is never recorded. Returning nothing would silently choose "no warning".
   - L91 ("offers a button to run a timer if the user wants to") and L92 ("The time a test was really held is recorded.") do not decide it.
   - Only the wording changed: whether a screen shows the entry is left to M6 and to the answer to O7.
7. **Decision 9.17 changes which warnings exist.** Every part that the application computes is judged, also one that no column of the model's worksheet shows (R8 rule 10, row R8.20). It is the reading that warns more; you may overrule it.
8. **The rules run under `flutter test` only.** `CalendarDate` imports `package:flutter/foundation.dart` for `@immutable`. Changing that to `package:meta` is a change in a shared file.

## Evidence

- **`tools/check.sh`** on cb45bbf: exit 0. Last lines: "00:18 +3: All tests passed!" then "PASS". Coverage: "6212 of 6371 lines = 97.50% (minimum 85%)". The run includes the integration tests on the Linux target.
- **`python3 -I tools/gate.py M3`**: exit 1, "M3: 45 requirements, 8 not proven".
  - Not proven: CELL-11b, CELL-13, CELL-14, CELL-15, CELL-16a, CELL-16b, CELL-18 (stage 4, `test/rules/shipped_levels_test.dart`), and FIELD-06 (needs an owner).
- **`flutter test test/rules`**: 207 tests pass.
- **Grep of `test/rules`**: no requirement ID of another milestone appears in any `*_test.dart`.
- **Git:**
  - Worktree `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_ae789bdb-c8d-1`, branch `worktree-wf_ae789bdb-c8d-1`.
  - Started from 6543242.
  - Commits: 8c13e99 (corrected specification, before any code), ce4bac0, 428fe89, 49bbd21, cb45bbf.
  - `git status --short` is empty.
- **Deliberate faults**, one per function, applied to a copy in `/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/63c04285-a8f0-4056-97cf-34125324bddc/scratchpad/m3-engine/copy`. Logs: `faults.log`, `faults2.log` and `faults3.log`, all in `/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/63c04285-a8f0-4056-97cf-34125324bddc/scratchpad/m3-engine/`.
  - The first run had one survivor: "keep going offered on a maximum" exited 0. Row R11.19 closed it.
  - The second run caught all 19 faults with exit 1, for example: below became at-or-below (R3 rows failed); time before counted after the limit (R7.2); day of a dateless month ignored (R7.11, R7.12); one more decimal shown (R8 rows); computed divisor entering as shown (R8, LIN-09, LIN-14); lowest level kept instead of highest (R3); undecided limits judged with a default (whole run); computed non-linearity judged as shown (R8.16); `dart:io` import (`pure_rules_test`); a row renamed in a test, or removed from the document (`table_sync_test`).
  - The third run caught all 9 faults on the late branches: R6.7, R8.19, R8.20, R9.17, R7.29, R5.17, R7.30, R8.21, R8.22.

## The checker's findings, one line each

- **A1:** corrected. R8 rule 5 now covers the linearity only; rule 5a, O15, R9 rule 5 and row R8.16 were added. See point 1 above.
- **A2:** corrected. A row with the negative or positive check role and no duration takes the general rule (R11 rule 1, rows R11.17 and R11.18). "Keep going" is never offered on a maximum and is "not given" otherwise.
- **B1:** corrected. O13 is settled by L179 and A16 (d) and removed from the questions; section 5 keeps L179 as its source.
- **B2:** corrected. The FX CCR example now says "once that sheet decides its printed range", and that undecided edges add "not judged" beside the warning.
- **B3:** wording only, see point 6.
- **B4:** corrected. O10 is open for the solid state sensor only; A4 (b) is quoted for the galvanic cell.
- **B5:** corrected. O3 waits until a sheet of a model with solid state sensors writes such a limit (D20).
- **B6:** both sentences (L179, L151) added to the Q2 row of section 8; Q2 stays open.
- **C1:** "A step that is not optional cannot be skipped." quoted under R10; the rules give nothing for it, and the screen (M5) and the import (M9) enforce it.
- **C2:** L104 quoted in R3, as applied by the sheets.
- **C3:** L216 and L217 quoted under R9, "What the FX CCR sheet must write".
- **C4:** L93 quoted under R10, for M7.
- **C5:** added. The FX CCR sheet must write the PO2 tolerance in bar (L37); this is also in section 4, LIN-13.
- **D1:** corrected. R8.5 is now 58.00 (107.300 %); R11.15 is 29 s; R7.12 uses a 30-day month (`2023-04`), and R7.28 was added.
- **D2:** corrected. LV27 is now critical. R3.14 swaps the levels of LV23 and LV25. The false sentence was rewritten to name the two patterns kept.
- **D3:** corrected. `what` is null for `noCell`, `cellTypeUnknown` and an undecided value type (2.3, R4.10, R4.11).
- **D4:** corrected. R7 rule 8 is applied before rule 9.
- **D5:** corrected. R8.16 has its own input.
- **D6:** noted in R3 rule 2; no change.

## Public functions of `lib/rules`

- `RunJudgement judgeRun(RunJudgementInput input)`
- `RunJudgement judgeCellAge(RunCell cell, String typeKey, CellTypesFile cellTypes, CalendarDate date, {Set<String> hardwareOptions})`
- `LimitCheck judgeLimit(Limit limit, ExactDecimal value, {required String key, required Decided<FormatUnit?> valueUnit, required Set<String> options})`
- `bool boundRaises(ExactDecimal value, LimitSide side, ExactDecimal number, bool numberRaises)`
- `bool toleranceRaises(ExactDecimal value, ExactDecimal centre, ExactDecimal distance, bool distanceRaises)`
- `bool? hardwareApplies(Decided<Hardware>? hardware, Set<String> options)`
- `LimitCheck judgeAnswerRule(AnswerRule rule, {required String key, required ExactDecimal first, required ExactDecimal second, required Decided<FormatUnit?> firstUnit, required Decided<FormatUnit?> secondUnit})`
- `RunJudgement judgeFailedStep(ChecklistRow row, RunAnswer answer, CellTypesFile cellTypes)`
- `DurationResolution resolveDuration(ChecklistRow row, StepRole? role, CellTypesFile cellTypes)`
- `Computation computePart(String id, Map<String, PartBody> bodies, Map<String, RunValue> typed)` and `Computation shownForLimits(Computed computed, PartBody body)`
- `bool? levelApplies(CellLevel level, String typeKey)`
- `CalendarDate? addCount(CalendarDate start, CalendarCount count)` and `CalendarDate lastDayAtMost(int year, int month, BigInt day)`
- `readLevelRule`, `readCountRule`, `readWholeRule`, `generalRuleById`, `wholeNumber`, `recordedSource`, `editedByUser`, `quantityOfValue`, `quantityOfPart`

Every type extends `FormatValue`: immutable, with value equality. The input types are `RunJudgementInput`, `RunAnswer`, `RunValue`, `RunCell` and `MonthDate`. The output types are `RunJudgement`, `JudgedWarning`, `AppliedLimitSpec`, `RunPlace` and `NotJudged`. The closed enums are `WarningCause`, `LimitForm`, `NotJudgedReason` and `KeepGoing`.

## Tests in `test/rules`

- One table-driven test per decision table, `r01_bound_test.dart` to `r12_confirm_and_record_test.dart`. Each row names its requirement beside its sentence, checks the quote against REQUIREMENTS.md at its line, and asserts the whole result twice.
- `table_sync_test.dart` fails when a row of the document and a row of a test differ, in either direction or in their requirement.
- `statements_test.dart` covers PLAT-12, LIN-09 and LIN-14.
- `pure_rules_test.dart` checks the imports and that nothing reads `DateTime.now`.
- `whole_run_test.dart` judges a whole run on the invented files of `test/data/format/fixtures.dart`.
- `shipped_files_run_test.dart` judges the real files of `assets/checklists/`, decoded as shipped, at three dates with every step failed and then passed. It asserts no real value.
  - It checks that the set of (limit or level key, question) not judged equals the undecided limits and levels that the test finds by walking the files itself.
  - Today that set is 9 entries: `sidewinder.V14#limits[0]`/Q17, 7 `limitsWithoutValue`/Q22 and Q34, and `cell-types.LV8`/Q2.

## Decisions taken

All are written in section 9 of `docs/step-7/rules.md`.
- 9.15: a computed value other than the linearity is not judged.
- 9.16: a negative or positive check without a duration takes its general rule.
- 9.17: every computed part is judged.
- 9.18: a rule is not judged when one of its values does not apply.
- 9.19: `KeepGoing.notGiven`.
- 9.20: value equality on every type.
- The level of the time before an age limit (GR5) is read only inside that time (row R7.30).
- The arithmetic helpers stay in `lib/rules` (section 2.7), because I do not own `lib/core`.

## Not done

- The adapter and the recording of warnings (point 3).
- The shipped-levels test (section 5), the lint and `data_drives_warning_test.dart`: these are stage 4.
- No device was started, and no file in `lib/data`, `tools` or `docs/content` was touched.

**Changes needed in shared files:**
- `lib/core/dates/calendar_date.dart`: use `package:meta` instead of Flutter (point 8).
- Optionally, a percent helper in `lib/core/numbers` (point 5).
- `tools/gate-exceptions.txt` or a new owner for FIELD-06.

## Questions for Arnaud

These are diving points no file decides. The code returns "not judged", or applies the reading noted, until he answers.
1. **O7:** is a timed test held for less than its minimum a warning? Today: "not judged", never recorded. This can wait for the next batch (D20).
2. **O10:** a solid state sensor reading 0 mV in air has no linearity and no millivolt level. Is that a critical warning? Today: "not judged", `zeroDivisor`.
3. **Q2 and Q4 of the cell-types sheet:** does a solid state sensor have an age limit from its manufacture date, and the info for a missing manufacture date? Today: Q2 is "not judged"; for Q4 the info is shown for every cell (O2), the reading that warns more.
4. **Readings that stage 1 chose as "the one that warns more", which Arnaud may overrule:**
   - **O3:** a millivolt limit of a checklist whose source is neither the form nor the manual still applies to a solid state sensor. Deferred until a sheet has one.
   - **O5:** a cell without installation date gets no warning; it is "not judged".
   - **O6:** a row whose hardware is undecided is judged.
   - **O8:** the part's own linearity limit applies to every cell type (Q1 of the sheet).
   - **O9:** a value typed on a skipped step is judged.
