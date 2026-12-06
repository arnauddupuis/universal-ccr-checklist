# Step 7: the rules of milestone M3, a specification

Written on 2026-12-06 by the implementer of stage 1 of milestone M3, before any code of `lib/rules`. It is read by a `domain-checker` before stages 2 to 4 write code; the code and its tests follow it, and a change of a rule is a change of this file first.

**What this file decides and what it does not.** It decides how the code reads the decoded checklist files and the run, and what it returns: an engineering matter (decision D20). It decides no limit, level, duration, divisor, number of decimals, number of months, day of the month or text that a diver reads: every such number comes from the files generated from the content sheets (plan, gate 2: "Limits, levels, durations and formulas' constants exist only in data files"). Outside the sentences quoted from REQUIREMENTS.md, no number of this file is a real limit: **every number of the decision tables is invented**, chosen to be on no sheet and different from the shipped value of the same thing, so that a code that holds a shipped value fails the tables.

Where a sentence of REQUIREMENTS.md can be read two ways, or says nothing, the point is in "Open points" with both readings and what the code does meanwhile. Where the draft sheet `docs/content/cell-types.md` writes `? (Qn)`, the code returns "not judged" with that question ("What the draft sheet leaves undecided").

The decisions A to F of the main session for this milestone are applied as given. They are recorded word for word in `docs/step-7/decisions.md` as decision D38 (and summed up in D35), and cited here as "decision D38 (C)", or by their letter alone where the letter is enough (decision A, decision E).

**Corrected on 2026-12-06 by stages 2 and 3**, after a `domain-checker` compared the file with REQUIREMENTS.md rule by rule (its findings A1 to D6). What changed: a computed value other than the linearity is not judged until the main session settles which value its limit judges (A1, open point O15); a negative or positive check without a duration takes its general rule (A2, R11); the edge of an age limit is settled by L179 (B1, O13); the fixtures that equalled a real value or pattern were changed (D1, D2); rows R3.14, R4.16, R5.17, R6.7, R7.28 to R7.30, R8.19 to R8.22, R9.17 and R11.17 to R11.19 were added (the last of them so that every branch of the code has a row that fails without it), R1.13 and R8.16 rewritten so that each row has its own input and can be tested in pure Dart; the sentences L86 (a step that is not optional cannot be skipped), L93, L104, L216 and L217 are quoted where they belong. The adapter and the recording of the warnings (2.1, 2.4) are not written by these stages: they need an owner under `lib/data`.

**Corrected on 2026-12-06 after the reviews of M3** (two reviewers and a domain check, `docs/step-7/reviews/m3/`), with decision D36 of the main session: a limit, a level or a step decided in part is judged where every answer gives the same result (R5, R4, R7, R9, R10, and 2.4.4 for the record); an abort is never stopped by the rules (2.8); nothing that cannot be judged is dropped without a word (R7 rule 11, R8 rules 11 and 12, R9); a duration takes only the role of its row, and is shown when only "keep going" is open (R11); a row was added for each branch that no row held; each decision table has a column "Result", the result that its test expects, and `test/rules/table_sync_test.dart` runs every table and compares each row that ran with its line of this file, word for word; the lint of gate 2 reads the numbers in disguise (6.1). Rows R1.15, R1.16, R4.17, R4.18, R5.18, R5.19, R7.31 to R7.40, R8.23 to R8.27, R9.18 to R9.23, R10.12, R10.13 and R11.20 to R11.25 were added; R4.9, R5.4, R5.6, R5.13, R5.16, R6.5, R10.6 and R10.7 changed with decision D36.

**Completed on 2026-12-06 by stage 4**: the closing of a run with its warnings and the adapter (2.8, and database.md, "Closing a run with its warnings"), the shipped content outside a run (2.9), and the three mechanical checks of gate 2 (section 6). Sections 2.1, 2.4, 2.7, 4, 5 and 6 say where each now is.

**Corrected on 2026-12-06 with decision D37 of the main session** (the second review of M3, `docs/step-7/reviews/m3/correction-review-code.md` N2 and D36 (1) (b), `correction-review-on-real-values.md` N1 to N4): one rule for a limit, a level or a step that a sheet decided only in part (R5). Every part that can only take a few answers (the level, the side, the edge, the hardware, the cell type of a level, the tick) is judged under every answer by one enumeration, `everyAnswer` of `lib/rules/limits.dart`, and the result is what the answers share: nothing, the warning they all give, or the lowest of what they all raise with "not judged" for the rest. What a recorded row of such a limit holds, and how a reader tells it, is in 2.4.4. Rows changed: R4.19, R5.7, R5.8 and R7.38 (their result), R10.6 and R10.12 (the hint `wouldRaise` of their entry not judged), R5.19 (the words of its Expected cell only). Rows added: R4.20, R5.20 to R5.26, R6.9, R6.10, R7.44 to R7.52, R8.33, R8.34, R9.24 to R9.27, R10.14. Decision 9.29 is reversed; decisions 9.33 to 9.39 are added.

**Corrected on 2026-12-06 with decision D39 of the main session**, which applies Arnaud's answers to J1, J2 and J4 (REQUIREMENTS.md: FIELD-57, FIELD-58, CELL-33, CELL-34) and three points of the review of D37. The four levels are the general rules `GR10` to `GR13` of the cell types sheet (2.5). What changed: a timed test stopped before its duration is a warning, of the level of `GR11` for a positive or a negative check and of `GR10` otherwise, also against a maximum (R11, rule 6; the reason `heldBelowMinimum` is gone); a cell without installation date gets the warning of `GR12`, once, whatever its type, and the levels of its age from installation have nothing to judge (R7, rule 7; the reason `noInstallationDate` is gone); a solid state sensor that reads zero in air gets the warning of `GR13`, the only rule that reads the kind of a cell type (R4, rule 7); a general rule whose value is a level and that a sheet left open has the three levels for answers (R5); open points O5, O7 and O10 are settled (section 7); the record of each new cause (2.4); the review points N1 to N4 and N6 of the code review of D37, and F1 to F4 of its check on real values. Rows changed: R4.7 (its words only), R7.9, R7.34, R7.51, R8.6, R10.8, R10.13, R11.13 to R11.16. Rows added: R4.21 to R4.33, R7.53 to R7.62, R8.35, R10.15, R10.16, R11.27 to R11.42. Decisions 9.40 to 9.51 are added; 9.3 and 9.9 are rewritten.

## Contents

1. Requirements of M3, and which section answers each
2. The function that judges a run: inputs, output, and what the database records
3. The rules, each with its decision table (R1 to R12)
4. Requirements of M3 that are not a judgement
5. The test of the shipped values
6. The mechanical checks of gate 2
7. Open points
8. What the draft sheet leaves undecided
9. Decisions taken in this stage

## 1. Requirements of M3, and which section answers each

The section "## M3: Rules and shipped cell types" of `docs/step-5/requirements-coverage.md` has **49** rows since 2026-12-06 (`python3 -I tools/gate.py M3` counts 49): the 45 of the first reading (the brief of stage 1 said 46, and the domain-checker counted 45 by script; no 46th row was guessed), and FIELD-57, FIELD-58, CELL-33 and CELL-34, added with Arnaud's answers to J1, J2 and J4 (decision D39). Each row below gives the section of this file that answers it. "Judgement" means a rule of `lib/rules` with a decision table; "statement" means a requirement that `lib/rules` and the files can prove only in part (section 4).

| ID | Line | Kind | Answered in |
|---|---|---|---|
| PLAT-12 | L37 | statement | 4 |
| FIELD-35 | L86 | judgement | R10 |
| FIELD-04 | L87 | statement and judgement | R1, 4 |
| FIELD-39 | L88 | judgement | R1 |
| FIELD-40 | L88 | judgement | R1 |
| FIELD-05 | L89 | judgement | R3, 4 |
| FIELD-06 | L89 | statement | 4 |
| FIELD-10 | L91 | judgement and shipped value | R11, 5 |
| FIELD-57 | L92 | judgement and shipped value | R11, 5 |
| FIELD-58 | L92 | judgement and shipped value | R11, 5 |
| FIELD-23 | L102 | judgement | R12 |
| LIN-01 | L109 | statement | R8, 4 |
| LIN-02 | L111, L113 | judgement | R8 |
| LIN-03 | L114 | judgement and shipped value | R8, 5 |
| LIN-04 | L115 | judgement | R8 |
| LIN-05 | L116 | judgement and shipped value | R8, 5 |
| LIN-09 | L123 | statement | 4 |
| LIN-10 | L124 | judgement and shipped value | R8, 5 |
| LIN-11 | L124 | judgement and shipped value | R8, 5 |
| LIN-18 | L124 | judgement and shipped value | R8, 5 |
| LIN-19 | L124 | judgement and shipped value | R8, 5 |
| LIN-13 | L127 | statement and judgement | R9, 4 |
| LIN-14 | L127 | statement | 4 |
| LIN-20 | L127 | judgement | R9 |
| LIN-21 | L127 | judgement | R9 |
| CELL-23 | L135 | judgement and shipped value | R7, 5 |
| CELL-33 | L135 | judgement and shipped value | R7, 5 |
| CELL-07a | L139 | statement | R4, 4 |
| CELL-07c | L139-142 | statement | R4, 4 |
| CELL-08 | L143 | judgement | R3 |
| CELL-09 | L143 | judgement | R1, R3 |
| CELL-10 | L144-145 | statement and shipped value | R7, 5 |
| CELL-11a | L146 | judgement | R7 |
| CELL-11b | L146 | shipped value | 5 |
| CELL-12 | L147 | judgement and shipped value | R7, 5 |
| CELL-13 | L148 | shipped value | R3, 5 |
| CELL-14 | L148 | shipped value | 5 |
| CELL-15 | L148 | shipped value | 5 |
| CELL-16a | L149 | shipped value | 5 |
| CELL-16b | L149 | shipped value | 5 |
| CELL-17 | L150 | shipped value | R8, 5 |
| CELL-18 | L151 | shipped value | R7, 5 |
| CELL-27 | L151 | judgement and shipped value | R7, 5 |
| CELL-28 | L151 | judgement | R4, R8 |
| CELL-29 | L151 | judgement | R4 |
| CELL-30 | L151 | judgement and shipped value | R4, 5 |
| CELL-31 | L151 | judgement | R4 |
| CELL-32 | L151 | judgement and shipped value | R4, 5 |
| CELL-34 | L151 | judgement and shipped value | R4, 5 |

**Requirements of M4 that the same rules meet.** The rule of the age of a cell (R7) also computes the info of the month before a limit and the info of a missing manufacture date. Their requirements are CHK-43, CHK-44, CHK-45 (the month before) and CELL-24, CELL-25, CELL-26 (the missing date), all of milestone M4. `tools/gate.py` counts a requirement as proven wherever a test names it, so **no test of M3 names them**: the rows of R7 that pin these two warnings give "M4" in their requirement column, the tests of M3 run them under a title that names no requirement, and the test of M4 (`test/cells/warning_dates_test.dart`, `docs/step-7/gates.md`) names them.

## 2. The function that judges a run

### 2.1 Where the rules live and what they import

- **`lib/rules`, pure Dart** (decision A). No file of `lib/rules` imports `package:flutter`, `package:drift`, `dart:io`, `dart:async` for a clock, or any file of `lib/data/db`, `lib/data/seeding`, `lib/data/repositories` or `lib/ui`. A source test of stage 2 reads the imports of every file of `lib/rules` and fails on any other than `dart:core` libraries, `lib/core/numbers`, `lib/core/dates` and `lib/data/format`.
- **What that leaves transitive.** `lib/core/dates/calendar_date.dart` imports `package:flutter/foundation.dart` (line 1), for `@immutable` only, and so does `lib/data/db/local_database.dart` (line 19). So the rules take **their own plain input classes** (2.2), filled by an adapter outside `lib/rules`, and import no class of `lib/data/db`. `CalendarDate` is the one class with a Flutter import that the rules use: the rules run under `flutter test`, not under `dart test`, until that import is changed to `package:meta` (a change of a file that this stage does not own: see "Changes needed in shared files" in the report).
- **No clock, no file, no database** (decision A): the date of the run is an input; nothing reads `DateTime.now()`.
- **The adapter** is `lib/data/repositories/run_closer.dart` (stage 4; 2.8): `judgementInputOf` reads, for one run as the closing transaction reads it (`RunAtClosing`: its `RunRow`, its answers, its values, the cells of its unit), `decodeFrozenRun(run)` (`lib/data/seeding/frozen_copies.dart`), and builds the input of 2.2 with the cells that a value of the run points to; `newWarningOf` turns each warning of the output into a `NewWarning` (2.4). It is the only code that knows both sides.

### 2.2 Inputs

One value, `RunJudgementInput`. Each field is named with the class and field it is taken from today; nothing else goes in (decision A: no hidden input).

| Field | Type in `lib/rules` | Taken from |
|---|---|---|
| `list` | `ChecklistList` (`lib/data/format/format_model.dart`) | `FrozenRun.list`: the list of the run in its frozen checklist |
| `model` | `ModelFile` | `FrozenRun.model.file`: the whole frozen model file (its worksheets, and the values that a rule of the list names in another list) |
| `cellTypes` | `CellTypesFile` | `FrozenRun.cellTypes`: the cell types file **as it applied to the run**: its cell types, its levels (an edited level stands there with the one source `user`, `frozen_copies.dart`, `appliedLevels`), its worksheet definitions, its general rules |
| `date` | `CalendarDate` | `RunRow.date`: the date of the run, which the diver may edit (REQUIREMENTS.md L167); never the clock |
| `hardwareOptions` | `Set<String>` | `RunRow.unitHardwareOptions`: the option keys of the unit as the run froze them (database.md, "What a closed run freezes"). Decision A lists "the run's decoded frozen copies" with, in brackets, the files only; this copy of the run is needed for the limits and rows that depend on hardware (R6), and is named here as an input so that it is not a hidden one |
| `answers` | list of `RunAnswer` {`answerId` int, `stepKey` String, `state` one of `notAnswered`, `passed`, `failed`, `skipped`, `held` `Duration?`} | `AnswerRow.id`, `AnswerRow.stepKey`, `AnswerRow.state` (`StepState`), `AnswerRow.held` (the time a test was really held, R11) |
| `values` | list of `RunValue` {`valueId` int, `answerId` int, `stepKey`, `valueKey`, `subject` (a cell id, a battery name, or none), `number` `ExactDecimal?`, `cellTypeKey` String?} | `AnswerValueRow.id`, `.answerId`, `.stepKey`, `.valueKey`, `.subject` (`CellSubject.cellId`, `BatterySubject.name`, `NoSubject`), `.number`, `.cellAtWriting?.typeKey` |
| `cells` | map from a cell id to `RunCell` {`cellId`, `position` int, `installationDate` `CalendarDate?`, `manufacture` `MonthDate?` = {`year`, `month`, `day` int?}} | `CellRow.id`, `.position`, `.installationDate`, `.manufactureDate` (`ManufactureDate.year`, `.month`, `.day`) |

- **Which type judges a cell value:** the type that the value froze when it was written (`AnswerValueRow.cellAtWriting.typeKey`, database.md, "What a closed run freezes"), never the cell's type of today. The dates of a cell are not frozen, by decision 17 of database.md ("a corrected date is the truth about the cell"): the rules read `CellRow` dates as they are when the run is judged.
- **The kind of a cell type** (`galvanic`, `solidState`) is not an input of its own: it is in the frozen cell types file (`cellTypes`). Which levels apply to a cell is said by the file, by the cell type each level names (R4), never by the kind. The kind is read by one rule only: a solid state sensor that reads zero in air (R4, rule 7; decision D39 (3) and (5)).
- **Not an input:** The application texts file, the hash, the status of the run, its origin, the diver's name, the notes, when a timer started (`AnswerRow.timerStartedAt`), and the text of a value (`AnswerValueRow.text`: a number half typed is not a number, so it is judged as missing).
- **How a value typed in a worksheet column is stored** (no code does it yet; milestones M5 and M6 write it, and the adapter reads it so): a column filled by the diver is saved with `saveValue(runId, <the key of the row whose fills names the column>, <the column id>, subject: CellSubject(cellId), number: …)`. A computed column or part is never stored (plan, "Numbers": "A computed value such as the linearity is not stored as a rounded number: the two readings are stored."): the rules compute it (R8). This is a proposal of this stage (Decisions taken, 9.7).

### 2.3 Output

`RunJudgement judgeRun(RunJudgementInput input)`: one function for the whole run (decision B). The screen calls it at every change (milestone M5); the closing of a run records its warnings inside the transaction that closes the run (2.4). It throws nothing for any content of the files: what it cannot judge is in `notJudged`.

`RunJudgement` holds two lists, in a fixed order (the order of the rows of the list; in a row, what is about the answer itself first (a failed step, a limit without value), then the values of the row, then the columns of its `fills`; then the cells by position; then by cause in the order of the table 2.4.2): so two calls on the same input give equal results.

**`warnings`**, a list of `JudgedWarning`:

| Field | What |
|---|---|
| `level` | `WarningLevel` of the format: `info`, `warning`, `critical` |
| `cause` | one word of the closed list of 2.4.2 |
| `answerId`, `valueId` | what it is about in the run, by the identifiers of the input (2.4.1); `valueId` may be null |
| `stepKey`, `valueKey`, `cellId`, `batteryName` | the same, by keys, for the screen; any may be null |
| `limit` | `AppliedLimitSpec` (below) |

`AppliedLimitSpec`:

| Field | What |
|---|---|
| `key` | the key of the limit (2.4.3) |
| `form` | `bound`, `tolerance`, `comparison` (a rule between two answers with a side), `answerTolerance` (a rule between two answers with a distance), `none` (a failed step, a missing date) |
| `side` | `low` or `high`, for a bound and a comparison |
| `number` | `ExactDecimal`, at its own scale: the bound, the centre of a tolerance, or the recorded number of the second answer of a rule (2.4.4) |
| `numberRaises` | for a bound: whether a value equal to `number` raises the level; for a comparison: whether two equal answers raise it |
| `distance`, `distanceRaises` | for a tolerance: the distance from the centre, and whether a value exactly that far raises the level |
| `unit` | the unit, as the format writes it (`FormatUnit.wire`), or null when the answers have none |
| `source` | one word of `SourceKind` (2.4.5), or null when the limit has no source |
| `editedByUser` | whether a source of the limit is `user` |

**`notJudged`**, a list of `NotJudged`: something that the run holds and that a rule needed, which could not be judged (decision D38 (C)). It is **never recorded**: the table `recorded_warnings` has no place for it, and none is added (schema version 1 is closed, decision D30). A screen that shows a run, in progress or closed, computes it again from the run's own frozen copies.

| Field | What |
|---|---|
| `answerId`, `valueId`, `stepKey`, `valueKey`, `cellId` | what it is about, as for a warning |
| `what` | the key that the warning would have had (2.4.3): the level, limit, rule or general rule that could not be applied, also when what is undecided is another block that it needs (an age level whose day of `GR6` is undecided names the level; a time held whose duration is undecided names `GR10` or `GR11`, R11.35); null for a reason about a cell or a value as a whole (`cellTypesDiffer`, `noCell`, `cellTypeUnknown`, a value whose type is undecided) |
| `why` | a `Why`, one of two types: `WaitsFor(question)`, the identifier of the question of the sheet that it waits for, as the file writes it (`cell-types.Q2`), when the cause is an undecided part of the file; or `Because(reason)`, one word of the closed list below. So exactly one of the two is given, by its type: nothing can build an entry with both or with neither, and nothing throws. `question` and `reason` read it (one of them is null) |
| `wouldRaise` | a hint for the screen, never recorded: true when the entry is what is left of a warning recorded at the lowest level that every answer of the open parts raises (decision D37 (c); R5): every answer raises a level, the warning beside it means "at least" its level, and the entry asks whether it is higher; false otherwise |

Reasons of `notJudged`, a closed list:

| Reason | When |
|---|---|
| `noCell` | a value of a cell quantity (the two millivolt types, a column of a part holding them) is about no cell, and a level of the cell types file would judge it, or it is a reading of zero in air, which `GR13` judges only with the kind of the type of its cell (R4.33) |
| `cellTypeUnknown` | the type key that the value froze is not a cell type of the frozen cell types file, or the value froze none (also for a reading of zero in air, R4.30) |
| `cellNotInInput` | a value is about a cell that the input does not hold: its age cannot be judged (R7, rule 11) |
| `manufactureDateNotADate` | a manufacture date that is not a date of the calendar (R7, rule 11) |
| `notInDefinition` | a column names a part, or a worksheet a definition, that the frozen cell types file does not hold (R8, rule 11; R9) |
| `cellTypesDiffer` | two values of the run about one cell froze two different type keys (database.md, "Open, for milestone M4") |
| `notWholeCalendarCount` | a number of months or years that is not a whole number: the calendar cannot count it |
| `ageNotABound` | a level of an age quantity that is a tolerance |
| `zeroDivisor` | a formula divides by an answer that is zero |
| `roundingNotDefined` | a computed value whose `shown` says `rounded`, which a limit or a rule needs (open point O4) |
| `computedJudgementNotDecided` | a computed value that is not a linearity, which a limit or a rule needs: whether it is judged as shown or exact is not settled (open point O15) |
| `unitsDiffer` | a limit or a rule whose unit is not the unit of what it judges (checklist-format.md, "Accepted today, to decide") |
| `secondNotInRun` | the second value of a rule is not a value of this run (another list) |
| `cellsDoNotPair` | a rule between a value per cell and a value that is not |
| `generalRuleMissing` | a general rule that the code names (2.5) is not in the file |
| `generalRuleForm` | that general rule has a value of another form than the rule needs (a level where a number is needed, a number where a level is needed, a unit where none is allowed, a number that is not whole) |

Two reasons of the first version are gone with decision D39: `noInstallationDate` (a cell without installation date now gets the warning of `GR12`, and its age from installation has nothing to judge: R7, rule 7) and `heldBelowMinimum` (a time held below the duration of its row is now a warning: R11, rule 6). Neither was ever recorded.

### 2.4 What the database records

What follows is what the adapter (2.1) writes; `lib/rules` gives every field of it in `JudgedWarning` and `AppliedLimitSpec`, and its tests assert those fields (R1.13). The closing of a run (`RunCloser`, 2.8, through `completeRun` and `abortRun`; the screens of M7 call it) records `warnings`, and only them, as `NewWarning` rows of `recorded_warnings`, **inside the transaction that closes the run** (decision B). Nothing is recorded while a value is typed, and nothing is ever withdrawn. A warning enters the hash of the closed run (database.md, "Fields of version 1": `warning.cause`, `warning.limitKey`, ...) and stays for ever: every word below is part of the record and is changed only by a new version of this list.

#### 2.4.1 What a warning is about

| Cause | `answer_id` | `answer_value_id` |
|---|---|---|
| `valueLimit` | the answer of the value | the value |
| `computedLimit` | the answer of the value chosen below | the diver's value among the inputs of the formula whose row comes **last** in the list, at equal rows the dividend's: the step at which the result becomes known (for the linearity: the reading in oxygen) |
| `answersRule` | the answer of the first value | the first value (for a rule between columns: the value of the first column for that cell; if the first column is computed, as for `computedLimit`) |
| `failedStep` | the failed answer | none |
| `timedTestStopped` | the answer of the row whose time held is below its duration | none |
| `solidStateReadsZero` | the answer of the value | the value that reads zero in air |
| `notJudgedAtClosing` | none: the row is about the run (2.8) | none |
| `cellAge`, `cellAgeNearing`, `cellInstallationDateMissing`, `cellManufactureDateMissing` | the answer of the value chosen below | the **first** value about that cell in the order of the list (rows in order, then values, then the columns of a `fills`) |

A warning about a cell always has a value: the rules judge only the cells that a value of the run points to (decision A).

#### 2.4.2 Causes, a closed list

| `cause` | What raised it | Requirement |
|---|---|---|
| `valueLimit` | a number typed by the diver, against a limit of the checklist or a level of its cell type | R1 to R6 |
| `computedLimit` | a number computed by the application (a part or a column filled by the application), as shown, against a limit | R8 |
| `answersRule` | a rule between two answers of the run | R9 |
| `failedStep` | a step marked failed | R10 |
| `timedTestStopped` | a timed test stopped before its duration: a time held recorded for a row and below the duration that the checklist gives the row (decision D39 (1) and (2)); its level is that of `GR11` for a positive or a negative check, of `GR10` otherwise | R11 (FIELD-57, FIELD-58) |
| `solidStateReadsZero` | a cell whose type is of the kind solid state, whose reading in air is zero (decision D39 (3)); its level is that of `GR13` | R4 (CELL-34) |
| `cellAge` | a cell at or past an age level | R7 |
| `cellAgeNearing` | a cell in the time before an age level | R7 (M4) |
| `cellInstallationDateMissing` | a cell without installation date (decision D39 (4)); its level is that of `GR12` | R7 (CELL-33) |
| `cellManufactureDateMissing` | a cell without manufacture date | R7 (M4) |
| `notJudgedAtClosing` | the run could not be judged when it was aborted: the rules threw, or its frozen copies could not be read from its own row. Written by `RunCloser`, never by `judgeRun`; level `warning`, no limit (every limit column null, `limit_edited_by_user` 0), about the run (no answer, no value). Decision D36 (2) | 2.8 |

#### 2.4.3 The key of a limit (`limit_key`)

A limit of the format has no identifier (handoff, "Before M3 records its first warning"). The key names it by its place in the frozen copy of its run, which never changes:

| What applied | Key | Example (invented) |
|---|---|---|
| a level of the cell types file (bound or tolerance) | the level's identifier | `cell-types.LV24` |
| a limit of a value of the checklist | `<value id>#limits[<i>]` | `trial.V1#limits[0]` |
| a limit of a part of a worksheet definition (the linearity) | `<part id>#limits[<i>]` | `cell-types.WP24#limits[0]` |
| a limit of a column of a printed table | `<column id>#limits[<i>]` | `trial.C6#limits[0]` |
| a rule of a row | `<row id>#rules[<i>]` | `trial.R9#rules[0]` |
| a rule of a printed table | `<worksheet id>#rules[<i>]` | `trial.W2#rules[0]` |
| a decision on a printed limit that judges no typed number (`limitsWithoutValue`); only ever "not judged", never recorded | `<row id>#limitsWithoutValue[<i>]` | `trial.R7#limitsWithoutValue[0]` |
| a general rule (a failed step, a missing date of a cell, a time held below its duration, a reading of zero in air) | the general rule's identifier | `cell-types.GR9` |

`<i>` is the index, from 0, in the JSON list of the frozen copy (the same as the path of a `FormatError`). The prefix says where the limit came from: the model's identifier for the checklist, `cell-types.LV` for a level of the cell type, `cell-types.WP` for a part of the worksheet definition, `cell-types.GR` for a general rule. The characters `#`, `[` and `]` are in no identifier of the format, so a key is never read two ways. For `cellAgeNearing` the key is the key of the age level it nears; the time before it and its level are the general rules of 2.5, which the frozen copy holds.

#### 2.4.4 The limit columns, and the `CHECK`s of `recorded_warnings`

`lib/data/db/schema.drift`, lines 301 to 331, read on 2026-12-06. Each form fits the table as it is:

| Form | `limit_side` | `limit_unscaled`, `limit_scale` | `limit_number_raises_level` | `limit_distance_*` | `limit_unit` | `CHECK` that holds it |
|---|---|---|---|---|---|---|
| `bound` (a level, a limit of a value, of a part, of a column; an age level) | the side | the number | numberRaises | null | the unit | `(limit_unscaled IS NULL) = (limit_scale IS NULL)` |
| `tolerance` | null | the centre | null | the distance, distanceRaises | the unit | lines 326-328: a distance needs side and numberRaises null and a centre |
| `comparison` (a rule with a side) | the side | the **number of the second answer**, at its scale | `equalRaises` | null | the unit of the second answer, or null | as `bound` |
| `answerTolerance` (a rule with a distance) | null | the **number of the second answer**, as the centre | null | the distance, distanceRaises | the unit of the rule | as `tolerance`: the centre is never null, since a rule is judged only when both answers have a number |
| `none` (`failedStep`, `timedTestStopped`, `solidStateReadsZero`, `cellInstallationDateMissing`, `cellManufactureDateMissing`) | null | null | null | null | null | every column of the limit may be null but `limit_edited_by_user` |

`limit_edited_by_user` is never null: 0 or 1. `limit_key`, `limit_unit` and `limit_source` are null or not empty (lines 308, 312, 321). The scale of a number is its own (`ExactDecimal.scale`), and the format and the database already bound it to a 64-bit integer. A number typed by the diver keeps the scale it was typed with: a second answer typed 9.0 is recorded as unscaled 90, scale 1. A number of a limit is the number of the run's frozen copy, which the format encoder writes in its canonical form: a level edited to 41.30 is frozen as 41.3 and recorded as unscaled 413, scale 1, as the copy holds it (`test/data/repositories/closing_record_test.dart`). The record and the frozen copy always agree.

**A row of a limit that the sheet decided only in part** (decision D37; R5). The table holds each such row as it is, with no new column (schema version 1 is closed): the `CHECK`s of lines 317 to 328 allow an empty side, an empty edge and an empty flag of a distance beside a number; `test/data/repositories/closing_record_test.dart` writes an open edge, an open side, an open level and an age on its limit day with an open edge, closes the run, reopens the file and verifies the hash; an open tick is written as any failed step is, and a cell type open in a file of one cell type as a decided level. What the row holds is always decided: its number, its distance and its unit are those of the frozen copy, never an answer chosen by the code (an open number, unit, centre or distance is never recorded); a part left open is an empty column, or, for the level, the lowest level that every answer raises. A reader tells each shape so:

- **An open edge**: a bound or a comparison whose `limit_side` is set and whose `limit_number_raises_level` is NULL, or a tolerance whose `limit_distance_unscaled` is set and whose `limit_distance_raises_level` is NULL. For `valueLimit`, `computedLimit` and `answersRule`, every answer of the edge raises the level recorded: the value was strictly beyond the number or the distance. An age row (`cellAge` or `cellAgeNearing`) with an empty edge may be after its limit date, on it, or inside the time before it. After the limit date, `cellAge`: every answer reaches the level (R7.37). Before it, `cellAgeNearing`: every answer gives the time before (R7.39). On the limit date, one answer reaches the level and the other gives the time before, and the lower of the two is recorded with its own cause: `cellAgeNearing` when the level of the time before (`GR5`) is not above the level of the limit (R7.38, R7.44), `cellAge` when it is (R7.45). So a row on the limit date names a cause that one answer of the edge does not give; the entry not judged beside it (`wouldRaise` true) says so.
- **An open side**: a bound or a comparison whose `limit_unscaled` is set, whose `limit_side` is NULL and that has no distance (a row of the form `none` has no number). For a value, the value was exactly on the number with an edge that raises, so both sides raise the level recorded (R5.20, R9.24). An age row with an empty side may be on its limit date with an edge that raises (`cellAge`, both sides reach the level, R7.48), or inside the time before: a high side gives the time before and a low side reaches the level, and the lower of the two is recorded with its own cause, `cellAgeNearing` when the level of `GR5` is not above the level of the limit (R7.49, R7.52), `cellAge` when it is (R7.62).
- **The sentence of decision D37** "a cell on the day of its age limit, with the edge open, records what the day before recorded (the time before the limit)" holds when the level of the time before is not above the level of the limit, which is the case of every shipped file (`GR5` is an info). When a file gives the time before a higher level than the limit, the lowest level is that of the limit, recorded with its own cause (decision D39 (7): "When a file gives the time before a higher level than the limit, D37 (c) still records the lowest level, which is then the level of the limit, with its own cause."; R7.45, R7.62).
- **An open level**: no column shows it. `level` holds the lowest level that every answer raises; the frozen copy, found by `limit_key`, holds the level as undecided.
- **An open tick** (`failedStep`): the row is keyed by the general rule of the lower level (R10); the row of its answer, in the frozen copy, holds the tick as undecided. **An open role** (`timedTestStopped`, R11.34): the row is keyed by `GR10` or `GR11`, the general rule of the lower level; the row of its answer holds the role as undecided.
- **An open general rule whose value is a level** (`GR5`, `GR7` to `GR13`; decision D39 (6)): no column shows it. `level` holds the lowest level, info; the frozen copy holds the value of that general rule as undecided (R7.55, R7.59, R7.61, R10.8, R11.37, R4.31).
- **An open hardware or cell type**: nothing in the row shows it. Such a row is recorded only when every answer gives that same warning (a cell type left open in a file of one cell type, R4.19, R7.50), so it is exact.

**"At least" its level.** A row recorded under D37 (c) means "at least this level" (D37: "A row recorded under (c) means "at least this level""). A screen of a run in progress (M5), of a closed run (M7), or the home screen and the notifications of M4 (`judgeCellAge`, 2.9) must not show such a row as a decided level: it shows as "at least" its level every recorded row whose frozen limit, level or tick, found by `limit_key` (for `failedStep`, the tick of the row of its answer), holds an open part, and it tells them apart by computing the judgement again from the run's own frozen copies (2.3): an entry not judged with `wouldRaise` true about the same thing judged (the same place, the same answer or value and cell; its key is that of the limit recorded at its lowest level, which may be another limit than the one recorded for that thing, R4.20, or, for a failed step, the other general rule) asks whether it is higher. A row whose only open part is its edge, its side, its hardware or its cell type, with no such entry beside it, has the level of every answer. More generally, any entry not judged about the same value, cell or answer as a recorded warning, with `wouldRaise` true or false, means that the level of that value may be higher than the level recorded: one answer of the sheet may raise a limit that the record does not name (an open part whose answers differ, case (d)).

**The rows of the causes of decision D39**, of the form `none`, each keyed by its general rule (2.4.3) and with no other limit column: `timedTestStopped` is about the answer of the row (`answer_id`), with no value; the time held that was compared is in the answer itself (`answers.held_ms`, part of the hash of the run), and the duration it was compared with is in the frozen copy of the row, or of the general rule of its role when the row says `default` or gives no duration. `solidStateReadsZero` is about the answer and the value that read zero (its cell is the subject of the value). `cellInstallationDateMissing` is about the first value of the cell (2.4.1), as `cellManufactureDateMissing`. `closing_record_test.dart` records one of each and compares it with the rules after the file is reopened, the hash verified.

So what is true of a recorded warning is this: its level is a level that every answer of the sheet raises (the one level of the limit when it is decided, the lowest of them when it is not); its number, distance and unit are decided; its side and its edge are empty when the sheet left them open; nothing else of an open part is in the row.

**The row of a run that could not be judged** (`notJudgedAtClosing`, 2.4.2 and 2.8): level `warning`, no answer, no value, and every limit column null (`limit_edited_by_user` 0). It is the only row with no `limit_key`.

#### 2.4.5 The source (`limit_source`) and the mark "edited by the user"

The database stores one word of `SourceKind` (database.md, "One vocabulary with the file format"; `test/data/vocabulary_test.dart` pins those words). A limit has a list of sources. The word recorded is the first kind, in this order, that the list holds: `user`, `printed`, `manual`, `requirements`, `arnaud`, `proposed`. So an edited limit says `user`; a limit that a form prints says `printed` even when a sentence of REQUIREMENTS.md also backs it; a level that only REQUIREMENTS.md and an answer of Arnaud give says `requirements`. A limit with no source (a checklist of the user, or an imported one, whose sources the decoder drops: checklist-format.md, "Where a checklist comes from") gives null. The whole list, with the references, stays in the frozen copy, found by `limit_key`. Where the checklist came from (`shipped`, `created`, `imported`) and whether the user altered it are on the run (`runs.definition_origin`, `runs.altered`).

`limit_edited_by_user` is 1 when a source of the limit is `user`: a level edited by the user is frozen with the one source `user` (`frozen_copies.dart`, `_editedLimit`), and a limit of an altered checklist carries `user` on what the user changed (checklist-format.md: "a shipped checklist that the user altered keeps the sources of what he left unchanged and gives `user` on what he wrote or changed"). The rules never read the table `cell_type_levels` (seeding.md, "Which read judges a value").

### 2.5 The general rules that the code names

A general rule has no key that says what it is, except `defaultFor` (checklist-format.md, "General rules": "`id` (`cell-types.GR<n>`, the name the code uses)"). The code names ten by identifier, in one file of `lib/rules` (`general_rules.dart`), each with the sentence of REQUIREMENTS.md it stands for; the two default durations are found by `defaultFor`, never by identifier. An identifier is stable: FORMAT.md, "Identifiers": "An identifier is unique in its sheet. It is given once and never changes. It is never given again, also after its block was removed." What it does not hold: a block whose `What` is rewritten to mean something else under the same identifier. The test of the shipped values (section 5) ties each named identifier to its sentence by its value, so such a change fails there.

| Identifier | What the rule needs | Form required | Requirement |
|---|---|---|---|
| `cell-types.GR4` | how long before an age level its nearing warning starts | a whole number in `months` or `years` | M4 (CHK-43) |
| `cell-types.GR5` | the level of that warning | a level (open: its three answers, decision D39 (6)) | M4 (CHK-44) |
| `cell-types.GR6` | the day of the month from which a manufacture date without day counts | a whole number of 1 or more, without unit | CELL-23 |
| `cell-types.GR7` | the level of the warning of a missing manufacture date | a level (open: its three answers) | M4 (CELL-26) |
| `cell-types.GR8` | the level of a failed optional step | a level (open: its three answers) | FIELD-35 |
| `cell-types.GR9` | the level of a failed mandatory step | a level (open: its three answers) | FIELD-35 |
| `cell-types.GR10` | the level of a timed test stopped before its duration, the pre-breathe included (L92: "A timed test stopped before its duration is recorded and is a warning; this includes the pre-breathe.") | a level (open: its three answers) | FIELD-57 |
| `cell-types.GR11` | the level of a positive or a negative check whose time defined by the checklist is not reached, in place of `GR10` (L92: "For the positive and negative checks, if the time defined by the checklist is not reached, it is a critical warning."; decision D39 (2)) | a level (open: its three answers) | FIELD-58 |
| `cell-types.GR12` | the level of the warning that a cell has no installation date (L135: "A cell without an installation date gets a warning that says so.") | a level (open: its three answers) | CELL-33 |
| `cell-types.GR13` | the level of the warning when a solid state sensor reads zero in air (L151: "When a solid state sensor reads 0 mV in air, it is a critical warning") | a level (open: its three answers) | CELL-34 |
| the rule whose `defaultFor` is `negativeCheck` | the default duration of the negative check | a number above zero in `s` or `min`, and a kind | FIELD-10 |
| the rule whose `defaultFor` is `positiveCheck` | the default duration of the positive check | the same | FIELD-10 |

A rule that is absent gives `generalRuleMissing`; a rule of another form gives `generalRuleForm`; a rule whose value is a number or a duration, or whose kind, is undecided gives the question of its marker. A rule whose value is a level and that the sheet left open is a part with three answers (decision D39 (6): "A general rule whose value is a level and that a sheet leaves open is a part with three answers, under D37 (c): the lowest level is recorded, "is it higher?" is not judged."): the lowest level, info, is recorded, and the entry not judged beside it names the question of the general rule (R5). Each is reported where the rule is needed, never as a default. `GR13` names a kind of cell although FORMAT.md says that a general rule "belongs to no unit and to no cell type"; decision D39 (5) gives why, and amends that sentence of FORMAT.md (not a file of this milestone).

### 2.6 Other functions of `lib/rules`

`judgeRun` uses them; other milestones call them directly, with the same rules:

| Function | Returns | Used by |
|---|---|---|
| `judgeCellAge(cell, typeKey, cellTypes, date, {hardwareOptions})` | the age warnings, the warnings of a missing installation date and of a missing manufacture date, and the "not judged" of one cell at one date (R7), each about the cell only (`RunPlace(cellId: …)`); the hardware options, for a level whose limit has a hardware condition | `judgeRun`; the home screen and the notifications of M4, with the date of today |
| `computePart(id, bodies, typed)` and `shownForLimits(computed, body)` | the exact value of a part or of a column of a printed table for one cell, as one fraction, or why it has none; then the value as shown that a limit judges, or why none may judge it (R8, rules 5 and 5a) | `judgeRun`; the worksheet of M6 |
| `resolveDuration(row, role, cellTypes)` | the duration of a role of the row (the role may be null: only a row's single duration is then resolved; a role that the row does not have gives none): its number and unit as the file gives them, its kind, whether "keep going" is offered, not offered, not given, or not decided (with its question), where it came from; or the question it waits for (R11) | the timers of M6 |
| `resolveDurationAs(row, role, cellTypes)` and `ResolvedDuration.reachedBy(held)` | the duration of the row under one answer of a role that the sheet left open; whether a time held reached a duration (exact, in microseconds) | `judgeRun` (R11, rule 6); the timers of M6 |
| `judgeEvent` and `LevelRule.of` (`lib/rules/events.dart`) | the warning that the level of a general rule gives to an event (a failed step, a missing date of a cell, a time held below its duration, a reading of zero in air), judged under every answer of the open parts of the event and of the general rules it may take its level from | `judgeRun`, `judgeCellAge`, `judgeFailedStep` |
| `judgeLimit`, `boundRaises`, `toleranceRaises`, `hardwareApplies`, `judgeAnswerRule`, `judgeFailedStep`, `levelTypePart`, `everyAnswer`, `addCount` | one limit (a level of the cell types file with the answers of its cell type), one bound, one tolerance, one hardware condition, one rule between two answers, one failed step, whether a level applies to a cell under each answer of its cell type, what every answer of the open parts shares (decision D37), a date plus whole months or years | `judgeRun`; tests |

What a warning or an entry not judged is about is a `RunPlace` (answer, value, row key, value key, cell, battery), every part of which may be null.

### 2.7 Numeric literals (decision D)

The lint of stage 4 refuses numeric literals in `lib/rules`. The rules need none:

- comparisons of values use the operators of `ExactDecimal` and `CalendarDate` (`<`, `<=`, `>`, `>=`);
- the order of the levels is the order of `WarningLevel` (`index`), never a number;
- the first element of a list is `first`, an empty list `isEmpty`;
- the arithmetic that needs a number, written without a literal where Dart gives the number a name:
  - a quotient kept exact as one fraction of two `ExactDecimal`s, cut once at the end (`ExactDecimal.divideCut`); the one of a fraction is `BigInt.one` at the scale of `ExactDecimal.zero`;
  - a date plus or minus whole months or whole years, with decision E: the twelve months of a year are `DateTime.monthsPerYear`, the first month `DateTime.january`, the length of a month `CalendarDate.daysInMonth`;
  - a duration is returned in the number and the unit the file gives (R11); `ResolvedDuration.reachedBy` compares it with a time held, exactly, in microseconds, and `ResolvedDuration.asDuration` converts it into a Dart `Duration` for the timer of M6, both with `Duration.microsecondsPerSecond` and `Duration.microsecondsPerMinute` (the meaning of the units `s` and `min`, not a value of a sheet) (R11, rule 6);
  - a value that is zero is told by `ExactDecimal.isZero`, never by a literal (R4, rule 7);
  - **the literals that remain**: the results of the comparison that orders the output (`0`, `-1`, `1` in `_Order` of `judge_run.dart`) and the start of the counter that keeps two entries of one place in the order they were made (`0`): index arithmetic, which decision D allows; and **the hundred of "per cent"**, which turns the quotient of the linearity into the percentage that the file's `%` and its decimals apply to (checklist-format.md: "A part that holds a `linearity` is the quotient of its formula shown as a percentage"). It is one named constant in one file of `lib/rules`. Stage 4 replaced the `< 0` on a comparison by `isNegative`, and wrote the others, line by line with their reason, in the list `ALLOWED` of the lint (`tools/lint/no_numeric_literals.py`, section 6); the hundred stays in `lib/rules` (`lib/core/numbers` is not owned by M3).

The index in a `limit_key` is read from the position in a list (`indexed`), not written.

### 2.8 The closing of a run

Stage 4. The database layer cannot depend on `lib/rules`; the closing joins them (database.md, "Closing a run with its warnings", which gives the transaction, its failures and its tests):

- `RunCloser.complete(runId)` and `RunCloser.abort(runId, {reason})` (`lib/data/repositories/run_closer.dart`) are the one way the application closes a run: a test refuses every other name of `completeRun`, `abortRun` and `recordWarning` in `lib/`.
- They give `LocalDatabase.completeRun` and `abortRun` the function `warningsAtClosing`, which the layer calls inside the closing transaction on the run as it reads it: `decodeFrozenRun`, `judgementInputOf` (2.1), `judgeRun` at the date of the run, then `newWarningOf` for each warning. The layer writes those warnings, then computes the hash over them.
- `notJudged` is never recorded (9.2). A critical warning never stops the closing (FIELD-06), and nothing that the rules return can.
- An abort records its warnings as a completion does. A reason that cannot be stored is reported (`AbortReasonRefusedException`) with nothing written, and the abort without a reason can follow.
- **An abort is never stopped by the rules** (decision D36 (2); L173: "The diver can abort at any moment."). An abort gives the layer `warningsAtAbort`: when the run cannot be judged (its frozen copies do not decode from its own row, or the function of the rules throws, an `Error` of a bug included), the abort still closes the run, and records **one** row, cause `notJudgedAtClosing`, level `warning`, about the run, with no limit (2.4.4), so that its record never reads as "no warning". A failure of the database itself still fails the abort: nothing can be written then, and the run stays in progress. A **completion** in the same case is refused: it throws what the judgement threw and leaves the run in progress with nothing written, as before. Tests: `test/data/repositories/run_closer_test.dart` (the rules throw, through the `judge` of `RunCloser` that a test may give; the copies do not decode; the database fails).
- **The record is the output of the rules**, field by field: `test/data/repositories/closing_record_test.dart` closes a run that raises every cause and every form, with an edited level and an undecided edge, and a second run with each new shape of decision D37 (an open level recorded at the lowest level, an open side recorded empty, an age on its limit day with an open edge), and compares each recorded row with the `JudgedWarning` of `judgeRun` through a mapping written in the test, after the file is reopened, the hash verified.
- **An abort whose judgement succeeds writes no row `notJudgedAtClosing`**: a clean run aborted records no row, and a run aborted with warnings records its warnings and no such row (`test/data/repositories/run_closer_test.dart`).

### 2.9 The shipped content outside a run

Stage 4. Milestone M4 judges the age of the cells on the home screen and in the notifications, with `judgeCellAge` (2.6) and the date of today. It reads the cell types file through `CellRulesData.currentCellTypes()` (`lib/startup/application_data.dart`), which gives a `CurrentCellTypes` (`lib/data/repositories/current_cell_types.dart`): `asTheyApplyNow()` is the cell types file that a run started now would freeze, built by the same `frozenCopiesOf` as the copy of a run and decoded as a run decodes it (the user's edits of levels included, seeding.md, "Which read judges a value"). A run in progress or closed is never judged with it, but with its own frozen copy.

**What M4 calls.** `context.read<CellRulesData>()` (provided beside `ApplicationData` in `lib/app.dart` when the data gives it, as the data of the application does), then `await (await rules.currentCellTypes()).asTheyApplyNow()` for the file; for each cell of a unit, `judgeCellAge(runCellOf(cell), typeKey, file, today)`, where `runCellOf` (`lib/data/repositories/run_closer.dart`) is the one mapping from a `CellRow` to the cell of the rules, used by the closing too, and `typeKey` is the `typeKey` of the `CellTypeRow` whose `id` is the cell's `cellTypeId` (`LocalDatabase.cellTypes()`). A type key that the file does not have gives `cellTypeUnknown`, never a silent nothing. A cell without installation date gets the warning of `GR12` from `judgeCellAge`, whatever its type (R7, rule 7). **"At least"**: M4 shows a warning of `judgeCellAge` that has beside it an entry not judged with `wouldRaise` true about the same cell and level as "at least" its level, never as a decided level (2.4.4); with today's shipped file no age gives one (`GR5` is an info and every age level is decided), but a sheet may.

## 3. The rules

### The invented files of the decision tables

**Every number below is invented, a test fixture, kept under `test/rules/`, never in a shipped file.** The tests build these files with the classes of `lib/data/format` (or decode them from JSON), with the identifiers given.

**Invented cell types file "F":**

| Id | What |
|---|---|
| `cell-types.CT21` | kind `galvanic` |
| `cell-types.CT22` | kind `solidState` |
| `cell-types.LV21` | CT21, `ageFromInstallation`, critical when at or above 7 months |
| `cell-types.LV22` | CT21, `ageFromManufacture`, critical when at or above 23 months |
| `cell-types.LV23` | CT21, `millivoltsInAir`, info when below 41.3 mV |
| `cell-types.LV24` | CT21, `millivoltsInAir`, warning when below 37.7 mV |
| `cell-types.LV25` | CT21, `millivoltsInAir`, critical when below 33.1 mV |
| `cell-types.LV26` | CT21, `millivoltsInOxygen`, warning when at or below 52.25 mV |
| `cell-types.LV27` | CT22, `ageFromInstallation`, critical when at or above 3 years |
| `cell-types.LV28` | CT22, `ageFromManufacture`, warning when at or above 29 months (row R7.21 makes it undecided, as the draft's LV8 is) |
| `cell-types.LV29` | all, `linearity`, part `cell-types.WP24` |
| `cell-types.WD21` | parts WP21 (diver, `cellMillivoltsInAir`, mV, required); WP22 (application, WP21 divided by 0.37, number mV, shown undecided `cell-types.Q22`); WP23 (diver, `cellMillivoltsInOxygen`, mV, required); WP24 (application, WP23 divided by WP22, `linearity` %, shown 3 decimals cut, limit critical when below 61.5 %) |
| `cell-types.GR21` | 47 s, maximum, default for `negativeCheck` |
| `cell-types.GR22` | 4 min, minimum, default for `positiveCheck` |
| `cell-types.GR4` | 2 months |
| `cell-types.GR5` | warning |
| `cell-types.GR6` | 17 |
| `cell-types.GR7` | warning |
| `cell-types.GR8` | info |
| `cell-types.GR9` | warning |

Each level and limit has one source of kind `requirements` unless a row says otherwise. The numbers, the day, the divisor, the decimals and the levels of the general rules are chosen unlike the shipped ones, so that a code holding a shipped value fails. Two patterns are the shipped ones, because the rules they test need them: LV23 to LV25 are an info, a warning and a critical level, all "below", in that order of their numbers (R3); LV26 is a level "at or below". Row R3.14 swaps the levels of LV23 and LV25, so that a code that holds "the lowest bound is the critical one" fails. LV27 is critical, unlike the shipped solid state age level, so that a code that holds "a solid state sensor past its limit is a warning" fails R7.19 and R4.15.

**Invented model file "trial"** (one list `trial.L1`, the option `trial.O1`, the battery `trial.B1`, cells allowed 2 and 4; rows in this order):

| Row | Tick | Values and limits |
|---|---|---|
| `trial.R1` | mandatory | `trial.V1`: `cellMillivoltsInAir`, mV, required, per cell; limits `[0]` warning when below 30.55 mV, `[1]` warning when above 52.6 mV, printed "(30.55 to 52.6 mV)" |
| `trial.R2` | mandatory | `trial.V2`: `cellMillivoltsInOxygen`, mV, required, per cell; no limit |
| `trial.R3` | mandatory | `trial.V3`: battery `trial.B1`, V, optional; limit `[0]` warning when below 6.35 V, printed "(>6.35V)", source `printed` |
| `trial.R4` | mandatory | `trial.V4`: number, bar, required; limit `[0]` critical when more than 0.45 bar from 8.15 bar, sources `manual` and `requirements` |
| `trial.R5` | mandatory | `trial.V5`: number, bar, required; no limit |
| `trial.R6` | mandatory | `trial.V6`: number, bar, required; no limit; rule `[0]` warning when V6 below V5 |
| `trial.R7` | optional | no value |
| `trial.R8` | mandatory | no value; fills `trial.W1` C1 |
| `trial.R9` | mandatory | no value; fills `trial.W1` C3; fills `trial.W2` C5, C6 |
| `trial.R10` | mandatory, role `negativeCheck` | duration: default, keep going no |
| `trial.R11` | mandatory, role `positiveCheck` | duration: default, keep going yes |

Worksheets: `trial.W1`, definition WD21, columns C1 (WP21), C2 (WP22), C3 (WP23), C4 (WP24). `trial.W2`, a printed table, columns C5 (diver, number mV) and C6 (diver, number mV), rule `[0]` warning when C6 more than 1.5 mV from C5.

Cells of the unit (invented): `cell 1` of type CT21 at position 1, `cell 2` of type CT22 at position 2. Unless a row says otherwise, both are installed 2024-06-01 and manufactured 2024-05-10, and the date of the run is 2024-06-15: no age level is raised or near, so the tables of R1 to R6 and R8 to R12 give the whole result of `judgeRun`, ages included. Each value of a row is about the cell the row names; a row that names no cell is about no cell, or about a battery for V3.

In the tables, "none" means no warning and nothing "not judged"; a warning is written `level / cause / key`. A row gives the **whole** result of `judgeRun` for its input: a test asserts the lists equal, not that they contain the row. A "not judged" entry that gives no key has the key of the limit, level, rule or general rule that the row's input makes undecided or cannot apply (2.3, `what`), and is about the value, the answer or the cell of that input; one that gives no `wouldRaise` has `wouldRaise` false.

### R1. A value against a bound

**Requirements:** FIELD-04, FIELD-39, FIELD-40, CELL-09.

- L87: "**Out of range or failed item:** warn and record. The application does not block: ultimately the diver is responsible for diving its unit or not."
- L88: "**Printed limits that are not about cells:** a value outside a range printed by a checklist is a warning also for battery voltages, intermediate pressures and PO2. If the manufacturer's manual says that diving is \"prohibited\" outside the limit, it is a critical warning (red)."
- L143: "A value outside the range printed by a checklist is a warning."

**Keys of the file:** a `BoundLimit` (`level`, `side`, `numberRaises`, `number`, `unit`, `hardware`, `sources`) in `RowValue.limits` of the frozen model file, or in `CellLevel.limit`, or in the `limits` of a part or a column.

**The rule.** A bound judges a value that has a number. With `side` low, the value raises `level` when it is below `number`, or equal to it when `numberRaises`; with `side` high, above, or equal when `numberRaises`. The comparison is exact on the values, whatever their scales: 30.5, 30.50 and 30.500 are one value; a value with more decimals than the limit is compared as it is, never rounded or cut first (30.549 is below 30.55). The level and whether the number raises it are read from the file, never chosen by the code: whether a printed limit is a warning or a critical warning (L88), and whether a value exactly on a printed number raises it (question F2 of `questions-for-arnaud.md`), are decided on the sheet.

Edges:
- **Exactly on the number:** raises only when `numberRaises`.
- **More decimals than the number:** exact comparison.
- **Missing value** (no number; also a number half typed, kept as text only): nothing, neither warning nor "not judged" (decision D38 (C)). Whether a missing mandatory value stops the completion is M7.
- **Undecided part:** R5. **Hardware condition:** R6. **Several limits on one value:** R3.
- **A negative number** (the typed parser accepts a sign): compared as it is.
- **The unit of the limit is not the unit of the value** (a decoder refuses it in a decided file; a value whose unit is undecided): `unitsDiffer`, or the question of the undecided unit.

| # | Requirement | Input (invented) | Expected | Result |
|---|---|---|---|---|
| R1.1 | CELL-09 | V1 = 30.56, cell 2 (CT22: no millivolt level) | none | none |
| R1.2 | CELL-09 | V1 = 30.55, cell 2 | none: "below" is not raised by the number itself | none |
| R1.3 | CELL-09 | V1 = 30.550 (scale 3), cell 2 | none | none |
| R1.4 | CELL-09 | V1 = 30.549, cell 2 | warning / valueLimit / `trial.V1#limits[0]`, bound low 30.55 mV, numberRaises false | `warning/valueLimit/trial.V1#limits[0] @R1.V1 c2` |
| R1.5 | CELL-09 | V1 = 30.5, cell 2 | warning / valueLimit / `trial.V1#limits[0]` | `warning/valueLimit/trial.V1#limits[0] @R1.V1 c2` |
| R1.6 | CELL-09 | V1 = 52.60, cell 2 | none | none |
| R1.7 | CELL-09 | V1 = 52.61, cell 2 | warning / valueLimit / `trial.V1#limits[1]`, bound high 52.6 mV | `warning/valueLimit/trial.V1#limits[1] @R1.V1 c2` |
| R1.8 | CELL-09 | V1 empty (no number), cell 2 | none | none |
| R1.9 | CELL-09 | limit `[0]` made "at or below 30.55"; V1 = 30.55, cell 2 | warning / valueLimit / `trial.V1#limits[0]`, numberRaises true | `warning/valueLimit/trial.V1#limits[0] @R1.V1 c2` |
| R1.10 | FIELD-39 | V3 (battery) = 6.34 | warning / valueLimit / `trial.V3#limits[0]`, source `printed`, about battery `trial.B1` | `warning/valueLimit/trial.V3#limits[0] @R3.V3 B1` |
| R1.11 | FIELD-39 | V3 = 6.35 | none | none |
| R1.12 | FIELD-40 | V3's limit made critical; V3 = 6.34 | critical / valueLimit / `trial.V3#limits[0]` | `critical/valueLimit/trial.V3#limits[0] @R3.V3 B1` |
| R1.13 | FIELD-04 | V3 = 6.34; every field of the warning | level warning, cause `valueLimit`, about the answer and the value of V3 and battery `trial.B1`, no cell; limit key `trial.V3#limits[0]`, form `bound`, side low, number 6.35 (unscaled 635, scale 2), numberRaises false, no distance, unit `V`, source `printed`, editedByUser false. (That the adapter turns it into a `NewWarning` that `recordWarning` accepts is a test of the adapter, 2.1.) | `warning/valueLimit/trial.V3#limits[0] @R3.V3 B1` |
| R1.14 | FIELD-04 | V1 = -1.5 (a sign), cell 2 | warning / valueLimit / `trial.V1#limits[0]` | `warning/valueLimit/trial.V1#limits[0] @R1.V1 c2` |
| R1.15 | CELL-09 | V1's limit `[1]` made "at or above 52.6"; V1 = 52.6, cell 2 | warning / valueLimit / `trial.V1#limits[1]`, numberRaises true (a high bound raised by its number) | `warning/valueLimit/trial.V1#limits[1] @R1.V1 c2` |
| R1.16 | FIELD-04 | V3's limit with two sources, `printed` and `user`; V3 = 6.34 | warning / valueLimit / `trial.V3#limits[0]`, source `user` (first in the order of 2.4.5), editedByUser true | `warning/valueLimit/trial.V3#limits[0] @R3.V3 B1` |

### R2. A value against a tolerance

**Requirements:** FIELD-39, FIELD-40 (an intermediate pressure printed with a centre and a tolerance, FORMAT.md, "Limits": "A centre and a tolerance printed as such ("9.5 ± 0.5 bar") is one line").

- L88, as in R1.

**Keys:** a `ToleranceLimit` (`level`, `centre`, `distance`, `distanceRaises`, `unit`).

**The rule.** The value raises `level` when its distance from `centre`, `|value − centre|`, is above `distance`, or equal to it when `distanceRaises`. Exact arithmetic on decimals.

Edges: exactly at the distance raises only when `distanceRaises`; exactly at the centre never raises; the rest as R1.

| # | Requirement | Input (invented) | Expected | Result |
|---|---|---|---|---|
| R2.1 | FIELD-40 | V4 = 8.6 | none: exactly 0.45 from 8.15, and `distanceRaises` false | none |
| R2.2 | FIELD-40 | V4 = 8.61 | critical / valueLimit / `trial.V4#limits[0]`, tolerance centre 8.15, distance 0.45, distanceRaises false, unit bar, source `manual` | `critical/valueLimit/trial.V4#limits[0] @R4.V4` |
| R2.3 | FIELD-40 | V4 = 7.7 | none | none |
| R2.4 | FIELD-40 | V4 = 7.69 | critical / valueLimit / `trial.V4#limits[0]` | `critical/valueLimit/trial.V4#limits[0] @R4.V4` |
| R2.5 | FIELD-39 | V4 = 8.15 | none | none |
| R2.6 | FIELD-39 | `distanceRaises` made true; V4 = 8.6 | critical / valueLimit / `trial.V4#limits[0]`, distanceRaises true | `critical/valueLimit/trial.V4#limits[0] @R4.V4` |
| R2.7 | FIELD-39 | V4 = 8.600 (scale 3) | none | none |

### R3. Three levels, several limits on one value, and the most conservative of two

**Requirements:** FIELD-05, CELL-08, CELL-09, CELL-13 (as a rule; its shipped numbers are in section 5).

- L89: "**Warning levels:** there are three levels, info (in blue for example), warning (in orange) and critical warning (in red)."
- L143: "When a checklist gives its own range for a value and the cell type has its own levels, the most conservative of the two applies. For example the FX CCR checklist prints 8.5 to 13 mV in air: a cell at 8.8 mV is inside that range, and it still raises the level of the cell type. A value outside the range printed by a checklist is a warning."
- L103: "**Conflicting limits:** when sources give different values for the same limit, we always choose the most conservative: the higher of the low ends and the lower of the high ends."
- L104: "**A checklist against its own manual:** when a manufacturer's checklist and its manual disagree, the more conservative always wins."

L103 and L104 are applied by the content sheets, which write one limit where two sources give two (the rEvo batteries, L211; the Symbios sensor battery, L104): the rules never see the two sources, so no row tests them.

**Keys:** the limits of the value in the checklist (R1, R2), and the levels of the cell types file that apply to its cell (R4).

**The rule.**
1. Every limit that applies to the value is judged on its own: the checklist's (`RowValue.limits`, or the `limits` of the column or part), and each level that R4 gives.
2. **One warning per thing judged** at most: per typed value (for a value per cell, per cell), per computed value of a cell, per rule and cell, per failed step, per time held of a row (R11, rule 6), per reading of zero in air of a solid state sensor (R4, rule 7: its own thing judged beside the limits and levels of the value), per cell and age quantity, per missing date of a cell. It has the **highest level** that any of its limits raises, in the order `info` < `warning` < `critical`. The others are not recorded (so the record of R3.9 names the level of the cell type and not the printed range, which also raised a level: nothing is lost for the final confirmation, which shows the highest level): a value that raises the info, the warning and the critical level of a cell type is one critical warning. A typed reading and the linearity computed from it are two things judged, so one value can carry a `valueLimit` and a `computedLimit` warning (R8.18).
3. **The limit recorded** is the one that raised that highest level. When several raised it, the first in this order: the limits of the checklist on the value, in the order of the file; then the limits of the column or part; then the levels of the cell types file, in the order of the file. (Decisions taken, 9.4.)
4. This is how "the most conservative of the two applies" is read for a run: no limit is merged with another or moved; each judges with its own level, and the value takes the highest level raised. It gives the result of the example of L143. Merging the two ranges into one (L103, "the higher of the low ends") is what a sheet does when two **sources** give one limit (the rEvo batteries, L211). Another reading would merge across the two: the stricter bound with the higher level (a value between the checklist's low end and the cell type's highest low level would then raise the checklist's level, or the cell type's critical level, earlier). That reading warns more in some cases and is not what the example says; it is open point O14.
5. Undecided limits (R5) add "not judged" entries beside the warning; they never lower it. A limit recorded at the lowest level that every answer raises (decision D37 (c)) takes part in the choice of rule 2 at that level, and its entry not judged stays beside the warning (R4.20).

**The example of REQUIREMENTS.md, the FX CCR at 8.8 mV.** The FX CCR sheet does not exist yet, so the level and the edges of its printed range are not decided (questions of that sheet, and F2). Once that sheet decides its printed range, with the draft cell types file and a galvanic cell, `judgeRun` returns, for that value: **one warning**, level `critical`, cause `valueLimit`, about the value and its cell, limit key `cell-types.LV5`, a bound, side low, the number of LV5 in mV, numberRaises false, source `requirements`, editedByUser false. The printed range raises nothing (L143: "a cell at 8.8 mV is inside that range"); LV3, LV4 and LV5 are all raised ("below 10 mV is an info, below 9.5 mV is a warning and below 9 mV is a critical warning", L148), and the highest is LV5. Nothing is "not judged" once the range is decided; while a part of it is undecided, that limit adds a "not judged" entry beside the same warning (R5, rule 5 above). A cell of the solid state type gives none of this: no millivolt level applies to it (R4), so the same value gives nothing unless it is outside the printed range.

| # | Requirement | Input (invented): V1 about cell 1 (CT21) | Expected | Result |
|---|---|---|---|---|
| R3.1 | FIELD-05 | V1 = 45 | none | none |
| R3.2 | FIELD-05 | V1 = 41.3 | none | none |
| R3.3 | FIELD-05 | V1 = 41.29 | info / valueLimit / `cell-types.LV23` | `info/valueLimit/cell-types.LV23 @R1.V1 c1` |
| R3.4 | FIELD-05 | V1 = 37.7 | info / valueLimit / `cell-types.LV23` (LV24 not raised by its number) | `info/valueLimit/cell-types.LV23 @R1.V1 c1` |
| R3.5 | FIELD-05 | V1 = 37.69 | warning / valueLimit / `cell-types.LV24`; one warning, not two | `warning/valueLimit/cell-types.LV24 @R1.V1 c1` |
| R3.6 | FIELD-05 | V1 = 33.1 | warning / valueLimit / `cell-types.LV24` | `warning/valueLimit/cell-types.LV24 @R1.V1 c1` |
| R3.7 | FIELD-05 | V1 = 33.09 | critical / valueLimit / `cell-types.LV25`; one warning, not three | `critical/valueLimit/cell-types.LV25 @R1.V1 c1` |
| R3.8 | CELL-08 | V1 = 31.0: inside the printed range (30.55 to 52.6), below LV25 | critical / valueLimit / `cell-types.LV25` | `critical/valueLimit/cell-types.LV25 @R1.V1 c1` |
| R3.9 | CELL-08 | V1 = 30.54: outside the printed range (warning) and below LV25 (critical) | critical / valueLimit / `cell-types.LV25`; one warning | `critical/valueLimit/cell-types.LV25 @R1.V1 c1` |
| R3.10 | CELL-09 | V1 = 52.61: above the printed range; no level of CT21 has a high side | warning / valueLimit / `trial.V1#limits[1]` | `warning/valueLimit/trial.V1#limits[1] @R1.V1 c1` |
| R3.11 | CELL-08 | V1's limit `[0]` made critical; V1 = 30.0: two limits raise critical | critical / valueLimit / `trial.V1#limits[0]` (the checklist's comes first) | `critical/valueLimit/trial.V1#limits[0] @R1.V1 c1` |
| R3.12 | CELL-08 | V1 = 30.0, cell 2 (CT22) | warning / valueLimit / `trial.V1#limits[0]` | `warning/valueLimit/trial.V1#limits[0] @R1.V1 c2` |
| R3.13 | FIELD-05 | V1 = 33.09, and LV23 made undecided (`cell-types.Q23`) | critical / valueLimit / `cell-types.LV25`, and not judged `cell-types.LV23`, question `cell-types.Q23`, wouldRaise false | `critical/valueLimit/cell-types.LV25 @R1.V1 c1`; `nj cell-types.LV23/cell-types.Q23 @R1.V1 c1` |
| R3.14 | FIELD-05 | LV23 made critical and LV25 made info (their numbers unchanged); V1 = 33.09 | critical / valueLimit / `cell-types.LV23`: the highest level, not the lowest bound | `critical/valueLimit/cell-types.LV23 @R1.V1 c1` |

### R4. Which levels apply to a cell, and the solid state sensor

**Requirements:** CELL-07a, CELL-07c, CELL-28, CELL-29, CELL-30, CELL-31, CELL-32, CELL-34.

- L139: "The rules live in the **cell type**. They are a configuration option that the user can edit, with 3 limiting factors:"
- L140: "**age**,"
- L141: "**mV**,"
- L142: "**linearity health** (optional)."
- L151: "Solid state sensors can last many years. No manufacturer gives a lifetime (`docs/step-3/report.md`, 4.7). People are talking about 15 years, that is ridiculous: we start with a 5 year limit, counted from the date of installation. A solid state sensor past its limit is a warning. Solid state sensors can be tested with the same linearity worksheet as galvanic cells: there is no difference for the linearity check. For the millivolts I have no answer, so we use this default: if the documentation of the CCR model gives values for the galvanic cells, we use the same values for the solid state cells; if it does not, we use the 75% threshold by default. So my own millivolt levels for galvanic cells, which come from no model's documentation, do not apply to a solid state sensor; a millivolt range printed by the model's checklist or manual does; the age limit and the 75% linearity limit always apply."

**Keys:** `CellLevel.cellType` (a cell type identifier, `null` for all, or undecided), `CellLevel.quantity`; `RowValue.type`; `Holds.type` of a part or of a column of a printed table; `WorksheetColumn.part`.

**The rule.**
1. **The quantity of what is judged.** A value of type `cellMillivoltsInAir`, or a column whose part (or own body) holds `cellMillivoltsInAir`: `millivoltsInAir`. The same for oxygen: `millivoltsInOxygen`. A computed part or column holding `linearity`: `linearity` (R8). The age quantities are judged per cell (R7). A value of type `number` in mV, even per cell, is judged by its own limits only: no level judges it.
2. **The levels that apply to a value about a cell** are the levels of that quantity whose `cellType` is the type key that the value froze, or `null` (all). A level whose `cellType` is undecided (R5, decision D37): its answers are the cell types of the file and `all`, so it applies to the cell under some answer always, and does not apply under some answer only when the file has another cell type. In a file of one cell type it is judged as a decided level (R4.19); otherwise a value that does not raise it gives nothing, whatever type it names (R4.9), and a value that raises it is "not judged", with the question of its cell type (R4.8).
3. **The kind of a cell type never chooses the levels.** Which levels apply to a solid state sensor is said by the file, by the cell type each level names; a level written for the galvanic type does not judge a solid state cell because it names the galvanic type, not because the code knows what galvanic means. The kind is read by rule 7 only.
4. **A value of a cell quantity about no cell** (`NoSubject`): the levels cannot be chosen; "not judged", reason `noCell`, when a level of that quantity exists; the checklist's limits still judge it.
5. **A type key that the frozen file does not have, or a value about a cell that froze none:** `cellTypeUnknown`, once for the value when a level of its quantity exists, and once for the cell when its age cannot be judged for it (R4.11, R4.17, R4.18; never twice for one cell); the checklist's limits still judge it.
6. **The limits of the checklist on a value apply to every cell, whatever its type** (R3): the format gives no type on a limit of a value.
7. **A solid state sensor that reads zero in air** (CELL-34; decision D39 (3): "only a cell whose type is a solid state sensor, only the reading in air, only a value that is zero (written 0, 0.0 or 0.00); nothing for a reading above zero, nothing for a negative number, nothing for a galvanic cell (its own levels judge it), nothing for a reading in oxygen"). A warning of the level of `GR13`, cause `solidStateReadsZero`, key `cell-types.GR13`, form `none`, about the value, when all three hold: the frozen cell types file gives the type that the value froze the kind `solidState`; the value is **the reading in air**; the value is zero (`ExactDecimal.isZero`: 0, 0.0, 0.00 and -0 are one value). **The reading in air** is what rule 1 calls a value of quantity `millivoltsInAir`: in a checklist with a linearity worksheet, a number typed in a column whose part holds `cellMillivoltsInAir` (the shipped `WP1`, the first step of REQUIREMENTS.md, "Linearity worksheet": "Note the millivolts of the O2 sensor in the air."), or in a column of a printed table whose own body holds it; in a checklist without a worksheet, a value of a row of type `cellMillivoltsInAir` (the millivolt fields that the JJ and the Symbios get, L209). It is its own thing judged (decision D39 (5): "the event (a reading of zero) defines the rule as "a failed step" defines GR8 and GR9"), beside the limits and the levels of the value, as a failed step and its values are two (R4.21). A kind that the sheet left open is judged under both kinds (decision D37: a solid state sensor raises it, a galvanic cell does not, so "not judged" with the question of the kind, R4.27); a type key that the file does not have, or a value about no cell, gives `cellTypeUnknown` or `noCell` (R4.30, R4.33), never `GR13` by default. The linearity of that cell still cannot be computed and still says so (`zeroDivisor`, R8, rule 7; R8.6): open point O10 closes for the warning, not for the computation. Whether a millivolt field accepts a minus sign is decided with the run screen (M5, decision D39 (8)): the rules give a negative reading nothing from `GR13` (R4.24).

**The four sentences of L151 on the solid state sensor, one by one:**

| Sentence | How the file carries it | What the function does | Today's draft |
|---|---|---|---|
| "we start with a 5 year limit, counted from the date of installation. A solid state sensor past its limit is a warning." (CELL-18, CELL-27) | a level of the solid state type, quantity `ageFromInstallation`, a bound high in `years`, level `warning` | R7 | carried: LV7 |
| "Solid state sensors can be tested with the same linearity worksheet as galvanic cells: there is no difference for the linearity check." (CELL-28) | the worksheet definition is one for all types; the linearity level names `all` | R8 judges the linearity of every cell the same way | carried: LV9, `all`, part WP4 |
| "For the millivolts I have no answer, so we use this default: if the documentation of the CCR model gives values for the galvanic cells, we use the same values for the solid state cells; if it does not, we use the 75% threshold by default." (CELL-29) | the values of the model's documentation are limits of the checklist's millivolt values, written on the unit sheet with a `printed` or `manual` origin, and they apply to every cell (rule 6); "the 75% threshold" is the linearity limit, which applies to every cell (LV9). The linearity is the reading in oxygen against the theoretical value, so both readings of "75% threshold" (of the linearity, or of the theoretical value in oxygen) are the same number | rules 2, 6 and R8 | carried for a model sheet that writes the limits; no sheet of a model with solid state sensors exists yet (the Symbios) |
| "So my own millivolt levels for galvanic cells, which come from no model's documentation, do not apply to a solid state sensor; a millivolt range printed by the model's checklist or manual does; the age limit and the 75% linearity limit always apply." (CELL-30, CELL-31, CELL-32) | the millivolt levels name the galvanic type only (LV3 to LV6 name CT1); the printed range is a limit of the value; the age level names the solid state type, the linearity level names `all` | rules 2, 3, 6 | carried: CT2 has no millivolt level; LV7 and LV9 apply to it |
| "When a solid state sensor reads 0 mV in air, it is a critical warning: the potential causes are multiple (lack of power, faulty wiring, sensor failure, reversed polarity, etc.) but are all life threatening." (CELL-34) | the general rule `GR13`, a level; the event (the kind solid state, the reading in air, a value of zero) is the rule's (decision D39 (5)), not a level block of the solid state type, which would also judge a negative number and would be a millivolt level of a type that REQUIREMENTS.md gives none | rule 7 | carried: GR13, critical |

Arnaud confirmed this reading (plan, "Follow-ups answered on 2026-12-04, fourth round", A17 (d): "The reading of his default is correct: for a solid state sensor, his own millivolt levels for galvanic cells do not apply; a millivolt range printed by the model's checklist or manual does; the age limit and the 75% linearity limit always apply."). One point stays open: a millivolt limit of a checklist whose source is neither `printed` nor `manual` (open point O3). The age from manufacture of a solid state sensor is undecided (Q2 of the sheet, section 8).

| # | Requirement | Input (invented) | Expected | Result |
|---|---|---|---|---|
| R4.1 | CELL-07a | V1 = 37.69 about cell 1 (CT21) | warning / valueLimit / `cell-types.LV24` | `warning/valueLimit/cell-types.LV24 @R1.V1 c1` |
| R4.2 | CELL-30 | V1 = 37.69 about cell 2 (CT22) | none: no millivolt level names CT22 | none |
| R4.3 | CELL-31 | V1 = 30.0 about cell 2 (CT22) | warning / valueLimit / `trial.V1#limits[0]` | `warning/valueLimit/trial.V1#limits[0] @R1.V1 c2` |
| R4.4 | CELL-07a | V2 (oxygen) = 52.25 about cell 1 | warning / valueLimit / `cell-types.LV26`, numberRaises true | `warning/valueLimit/cell-types.LV26 @R2.V2 c1` |
| R4.5 | CELL-30 | V2 = 52.25 about cell 2 | none | none |
| R4.6 | CELL-07a | LV24's `cellType` made `all`; V1 = 37.69 about cell 2 | warning / valueLimit / `cell-types.LV24` | `warning/valueLimit/cell-types.LV24 @R1.V1 c2` |
| R4.7 | CELL-07a | CT21's kind made `solidState` (LV23 to LV26 still name CT21); V1 = 37.69 about cell 1 | warning / valueLimit / `cell-types.LV24`: the kind does not choose the levels (it is read only for a reading of zero in air, R4.28) | `warning/valueLimit/cell-types.LV24 @R1.V1 c1` |
| R4.8 | CELL-07c | LV24's `cellType` made undecided (`cell-types.Q24`); V1 = 37.69 about cell 2 | not judged `cell-types.LV24`, question `cell-types.Q24`, wouldRaise false (the answer CT21 raises nothing for cell 2) | `nj cell-types.LV24/cell-types.Q24 @R1.V1 c2` |
| R4.9 | CELL-07c | the same; V1 = 45 about cell 2 | none: LV24 raises nothing at 45, whatever type it names (decision D36 (1): every answer gives the same result) | none |
| R4.10 | CELL-07a | V1 = 37.69 about no cell (`NoSubject`) | one entry: not judged, `what` null, reason `noCell`, about the value, wouldRaise false; the checklist's limits judge it and raise nothing | `nj -/noCell @R1.V1` |
| R4.11 | CELL-07a | V1 = 37.69 about a cell whose frozen type key is `cell-types.CT99` (a cell 3 of the unit, default dates) | one entry: not judged, `what` null, reason `cellTypeUnknown`, about the value and cell 3, wouldRaise false; no age is judged for cell 3 | `nj -/cellTypeUnknown @R1.V1 c3` |
| R4.12 | CELL-07c | a value of type `number`, mV, per cell, = 30.0, about cell 1, no limit | none: no level judges a `number` | none |
| R4.13 | CELL-07a | column C1 (part WP21, `cellMillivoltsInAir`) = 37.69 for cell 1, filled at R8 | warning / valueLimit / `cell-types.LV24`, about the value (`trial.R8`, `trial.C1`, cell 1) | `warning/valueLimit/cell-types.LV24 @R8.C1 c1` |
| R4.14 | CELL-28 | C1 = 20.66, C3 = 34.34 for cell 2 (CT22) | critical / computedLimit / `cell-types.WP24#limits[0]` (R8) | `critical/computedLimit/cell-types.WP24#limits[0] @R9.C3 c2` |
| R4.15 | CELL-32 | V1 = 45 about cell 2; cell 2 installed 2021-06-15; run 2024-06-15 | critical / cellAge / `cell-types.LV27` (R7), attached to V1 of cell 2 | `critical/cellAge/cell-types.LV27 @R1.V1 c2` |
| R4.16 | CELL-29 | V1 = 30.0 about cell 2 (CT22), and C1 = 20.66, C3 = 34.34 for cell 2 | warning / valueLimit / `trial.V1#limits[0]` on V1 of cell 2 (the range of the model's checklist applies), and critical / computedLimit / `cell-types.WP24#limits[0]` on C3 of R9 for cell 2 (the linearity limit applies) | `warning/valueLimit/trial.V1#limits[0] @R1.V1 c2`; `critical/computedLimit/cell-types.WP24#limits[0] @R9.C3 c2` |
| R4.17 | CELL-07a | LV26 removed (no level of the oxygen); V2 = 58.3 about a cell 3 of the unit, installed 2000-01-01, whose frozen type key is `cell-types.CT99` | one entry: not judged, `what` null, reason `cellTypeUnknown`, about V2 and cell 3: its age is not judged, and says so | `nj -/cellTypeUnknown @R2.V2 c3` |
| R4.18 | CELL-07a | LV26 removed; V2 = 58.3 about cell 1, a value that froze no type | one entry: not judged, `what` null, reason `cellTypeUnknown`, about V2 and cell 1 | `nj -/cellTypeUnknown @R2.V2 c1` |
| R4.19 | CELL-07c | the file with one cell type, CT21; LV24's `cellType` made undecided (`cell-types.Q24`); V1 = 37.69 about cell 1 | warning / valueLimit / `cell-types.LV24`, as a decided level: every answer of its cell type (the one type of the file, or all) applies to cell 1 (decision D37 (b)) | `warning/valueLimit/cell-types.LV24 @R1.V1 c1` |
| R4.20 | CELL-07a | LV24's `level` made undecided (`cell-types.Q65`); V1 = 37.69 about cell 1 | info / valueLimit / `cell-types.LV23`: LV23 raises info and LV24 at least info, and at equal levels the first in the order of the file is recorded; and not judged `cell-types.LV24`, question `cell-types.Q65`, wouldRaise true (decision D37 (c)) | `info/valueLimit/cell-types.LV23 @R1.V1 c1`; `nj cell-types.LV24/cell-types.Q65 raise @R1.V1 c1` |
| R4.21 | CELL-34 | V1 = 0 about cell 2 (CT22, of the kind solid state) | warning / valueLimit / `trial.V1#limits[0]` (the range of the checklist), and warning / solidStateReadsZero / `cell-types.GR13` (the level of GR13 in F), form none, about the same value: two things judged (decision D39 (3) and (5)) | `warning/valueLimit/trial.V1#limits[0] @R1.V1 c2`; `warning/solidStateReadsZero/cell-types.GR13 @R1.V1 c2` |
| R4.22 | CELL-34 | V1 = 0.00 (scale 2) about cell 2 | the same two warnings: zero is a value, whatever its decimals | `warning/valueLimit/trial.V1#limits[0] @R1.V1 c2`; `warning/solidStateReadsZero/cell-types.GR13 @R1.V1 c2` |
| R4.23 | CELL-34 | V1 = 0.01 about cell 2 | warning / valueLimit / `trial.V1#limits[0]` only: 0.01 is not zero | `warning/valueLimit/trial.V1#limits[0] @R1.V1 c2` |
| R4.24 | CELL-34 | V1 = -0.5 about cell 2 | warning / valueLimit / `trial.V1#limits[0]` only: a negative number is not zero (decision D39 (3)) | `warning/valueLimit/trial.V1#limits[0] @R1.V1 c2` |
| R4.25 | CELL-34 | V1 = 0 about cell 1 (CT21, of the kind galvanic) | critical / valueLimit / `cell-types.LV25` only: the levels of its type judge a galvanic cell, as before, and nothing comes from GR13 | `critical/valueLimit/cell-types.LV25 @R1.V1 c1` |
| R4.26 | CELL-34 | V2 (the reading in oxygen) = 0 about cell 2 | none: GR13 judges the reading in air only | none |
| R4.27 | CELL-34 | CT22's kind made undecided (`cell-types.Q76`); V1 = 0 about cell 2 | warning / valueLimit / `trial.V1#limits[0]`, and not judged `cell-types.GR13`, question `cell-types.Q76`, wouldRaise false: a solid state sensor raises GR13, a galvanic cell does not (decision D37 (d)) | `warning/valueLimit/trial.V1#limits[0] @R1.V1 c2`; `nj cell-types.GR13/cell-types.Q76 @R1.V1 c2` |
| R4.28 | CELL-34 | CT21's kind made `solidState` (LV23 to LV26 still name CT21); V1 = 0 about cell 1 | critical / valueLimit / `cell-types.LV25` (the levels are chosen by the type each names, not by its kind), and warning / solidStateReadsZero / `cell-types.GR13`: GR13 reads the kind of the type | `critical/valueLimit/cell-types.LV25 @R1.V1 c1`; `warning/solidStateReadsZero/cell-types.GR13 @R1.V1 c1` |
| R4.29 | CELL-34 | column C1 (part WP21, the millivolts in air of the worksheet) = 0 for cell 2, filled at R8; no reading in oxygen | warning / solidStateReadsZero / `cell-types.GR13`, about the value (`trial.R8`, `trial.C1`, cell 2) | `warning/solidStateReadsZero/cell-types.GR13 @R8.C1 c2` |
| R4.30 | CELL-34 | V1 = 0 about a cell 3 of the unit (default dates) whose frozen type key is `cell-types.CT99` | warning / valueLimit / `trial.V1#limits[0]`, and one entry not judged, `what` null, reason `cellTypeUnknown`: GR13 is never applied without the kind of the type | `warning/valueLimit/trial.V1#limits[0] @R1.V1 c3`; `nj -/cellTypeUnknown @R1.V1 c3` |
| R4.31 | CELL-34 | GR13 undecided (`cell-types.Q77`); V1 = 0 about cell 2 | warning / valueLimit / `trial.V1#limits[0]`; info / solidStateReadsZero / `cell-types.GR13`, and not judged `cell-types.GR13`, question `cell-types.Q77`, wouldRaise true (decisions D39 (6) and D37 (c)) | `warning/valueLimit/trial.V1#limits[0] @R1.V1 c2`; `info/solidStateReadsZero/cell-types.GR13 @R1.V1 c2`; `nj cell-types.GR13/cell-types.Q77 raise @R1.V1 c2` |
| R4.32 | CELL-34 | GR13 absent from the file; V1 = 0 about cell 2 | warning / valueLimit / `trial.V1#limits[0]`, and not judged `cell-types.GR13`, reason `generalRuleMissing` | `warning/valueLimit/trial.V1#limits[0] @R1.V1 c2`; `nj cell-types.GR13/generalRuleMissing @R1.V1 c2` |
| R4.33 | CELL-34 | LV23, LV24 and LV25 removed (no level of the millivolts in air); V1 = 0 about no cell | warning / valueLimit / `trial.V1#limits[0]`, and not judged, `what` null, reason `noCell`: a reading of zero in air needs the kind of the type of its cell | `warning/valueLimit/trial.V1#limits[0] @R1.V1`; `nj -/noCell @R1.V1` |

### R5. What the file has not decided

**Requirements:** FIELD-04 (nothing is judged with a value the file does not give), and the requirement of the rule that meets the undecided part.

Decision D38 (C): "A limit, a level, a duration or a rule that the sheet has NOT decided (an Undecided of the format) is never judged with a default: the result says "not judged", with the question that it waits for."

**Keys:** every `Decided<…>` that a rule reads: the `level`, `side`, `numberRaises`, `number`, `unit` and `hardware` of a bound; the `level`, `centre`, `distance`, `distanceRaises`, `unit` of a tolerance; a whole `UndecidedLimit`; the `cellType` of a level; the `values` of a row (an undecided `values` holds no value to judge); the `tick` of a row (R10); the parts of a rule (R9); a part's `filled`, `holds`, `formula`, `shown`, a column's `part` (R8); a duration (R11); a general rule's `value` and `kind` (2.5).

**The rule** (decision D38 (C), decision D36 (1) of the main session, `docs/step-7/decisions.md`: "A limit or a step that a sheet has decided only in part is judged where every possible answer gives the same result, and only there", and decision D37, which "applies the general sentence of D36 (1) everywhere and adds to it"). No default is ever chosen. When the thing a limit would judge is absent (no number, no failed step, no date), nothing (decision D38 (C): "A value that is missing gives no warning about its range"). When it is present, what is open decides:

| What the sheet left open | Its answers | What is judged |
|---|---|---|
| a number or a unit of a bound; the centre, the distance or the unit of a tolerance; a whole `UndecidedLimit`; a value, the distance or the unit of a rule between two answers; a general rule whose value is a number or a duration (`GR4`, `GR6`, the two default durations) | none that the code can list (numbers, a whole limit) | not judged, with the first question of the limit, whatever the value (R5.9 to R5.11, R5.25, R7.16, R7.24, R11.7); a unit that is not the unit of the value, `unitsDiffer` (R5.26) |
| a general rule whose value is a level (`GR5`, `GR7` to `GR13`) | the three levels (decision D39 (6)) | every answer (R7.55, R7.59 to R7.61, R10.8, R10.13, R10.15, R10.16, R11.37, R11.39, R4.31) |
| the level of a bound, of a tolerance, of a rule between two answers, of a level of the cell types file (an age level included) | the three levels | every answer (R5.7, R5.8, R5.22 to R5.24, R4.20, R6.9, R6.10, R7.46, R7.47, R8.34, R9.25 to R9.27) |
| the side of a bound or of a comparison | low, high | every answer (R5.1, R5.2, R5.19 to R5.21, R9.15, R9.24, R7.48, R7.49, R7.52) |
| the edge (`numberRaises`, `distanceRaises`, `equalRaises`) | the number or the distance itself raises, or not | every answer (R5.4 to R5.6, R5.12, R5.13, R5.16, R5.18, R9.20 to R9.23, R7.37 to R7.39, R7.44, R7.45) |
| the hardware condition of a limit | it applies, or not | every answer (R6.4, R6.5, R6.8, R7.41, R7.42) |
| the cell type of a level | each cell type of the file, or all: it applies to the cell, or, only when the file has another type, not (R4, rule 2) | every answer (R4.8, R4.9, R4.19, R7.34, R7.40, R7.50, R7.51, R8.29 to R8.31, R8.33) |
| the tick of a failed step | optional or mandatory: the level of `GR8` or of `GR9` (L86: "A failed step is a warning if the step is optional and a critical warning if it is mandatory") | every answer (R10.6, R10.7, R10.12 to R10.14, R10.16) |
| the role of a row with a time held | each role of the format that the row does not already have (`preBreathe`, `negativeCheck`, `positiveCheck`): the level of `GR10` or of `GR11` (R11, rule 6) | every answer (R11.34, R11.39; the real `sidewinder.R46`) |
| the kind of a cell type, for a reading of zero in air | galvanic or solid state (R4, rule 7) | every answer (R4.27) |

Several parts open at once: every combination of their answers. Each limit is judged on its own (D37: "the rules work out the result under every answer, each limit on its own"). What every answer gives is then, in the words of D37:

- "(a) No answer raises anything: the result is nothing." (R5.6, R5.8, R5.18, R6.5, R6.10, R4.9, R8.30, R9.27)
- "(b) Every answer gives the same warning: that warning is recorded." The same warning is the same level and the same cause; the record of the limit is the same under every answer, since an open side or edge is recorded empty (2.4.4). (R5.4, R5.13, R5.20, R4.19, R7.37, R7.39, R7.46, R7.48, R7.50, R8.33, R9.20, R9.22, R9.24, R10.7)
- "(c) Every answer raises something, but not the same: the lowest of them is recorded, and what is left ("is it higher?") is "not judged" with its question." The lowest is the first in the order of the levels (`WarningLevel`); for the age of a cell, at equal levels, the time before is the lower, the weaker claim (D37: "a cell on the day of its age limit, with the edge open, records what the day before recorded (the time before the limit)"). The entry not judged has `wouldRaise` true. (R5.7, R5.23, R5.24, R4.20, R7.38, R7.44, R7.45, R7.47, R7.49, R7.52, R8.34, R9.25, R9.26, R10.6, R10.12)
- "(d) Some answers raise and others do not: nothing is recorded, the result is "not judged" with its question." (R5.1, R5.2, R5.5, R5.12, R5.16, R5.19, R5.21, R5.22, R6.4, R6.8, R6.9, R4.8, R7.40, R7.41, R8.29, R9.15, R9.21, R9.23)

Two engineering points (decisions 9.34 and 9.35). **The question named** is that of the first open part, in the order level, side, edge, hardware, cell type, whose answers change the result, the others being the same: under (d), first a part whose answers change whether anything is raised (R5.22, R6.9: an open level only changes which level), then any part; under (c), a part whose answers change the level. The open parts of an event (the tick, the role, the kind) come before the general rules whose level it takes; and under (c), beside the part named, **every open general rule whose answers may make it higher is named too**, in an entry of its own (decision 9.40; R7.60, R10.13, R10.16, R11.39), so that the question of a general rule is never hidden behind another. **An answer under which nothing can be told** (a general rule that cannot be read, such as the time before or its level, R7.24): the result is "not judged", with the question of the part whose answers differ; when every answer cannot be told for the same reason, that reason (R10.14).

The real Sidewinder battery (section 8) leaves its side **and** its edge open in one word: at every voltage the answers differ (a low side raises below 1.25 V, a high side above it, and exactly on it the edge decides), so it stays "not judged" (R5.1, R5.2, R5.19; the test on the generated file, `test/rules/shipped_files_run_test.dart`).

Decision D37 replaces "the two short sentences that the brief of the correction round of M3 gave beside D36" (D37: "they were the brief's words, not the text of D36, and rules.md quoted them as D36"): before D37, an open level and an open side were not judged also for a value that no answer raises (decision 9.29, reversed). Case (a) is "nothing" now: nothing of it was ever recorded, only what a screen shows changes. Decision D36 (1) settled open point O12, which proposed this rule; R5.4, R5.6, R5.13, R5.16, R4.9, R6.5, R10.6 and R10.7 changed with it; R5.7, R5.8, R4.19, R7.38, R10.6 and R10.12 changed with D37.

| # | Requirement | Input (invented) | Expected | Result |
|---|---|---|---|---|
| R5.1 | FIELD-04 | V3's limit with `side` and `numberRaises` undecided (`trial.Q23`, as "warning when ? (Q23) 6.35 V"); V3 = 6.0 | not judged `trial.V3#limits[0]`, question `trial.Q23`, wouldRaise false (a high side raises nothing) | `nj trial.V3#limits[0]/trial.Q23 @R3.V3 B1` |
| R5.2 | FIELD-04 | the same; V3 = 7.0 | not judged `trial.V3#limits[0]`, question `trial.Q23`, wouldRaise false | `nj trial.V3#limits[0]/trial.Q23 @R3.V3 B1` |
| R5.3 | FIELD-04 | the same; V3 empty | none | none |
| R5.4 | FIELD-04 | V3's limit with only `numberRaises` undecided (`trial.Q24`), side low; V3 = 6.0 | warning / valueLimit / `trial.V3#limits[0]`, bound low 6.35 V, numberRaises null (the edge is not decided; strictly below the number, every answer raises it: decision D36 (1)) | `warning/valueLimit/trial.V3#limits[0] @R3.V3 B1` |
| R5.5 | FIELD-04 | the same; V3 = 6.35 | not judged, question `trial.Q24`, wouldRaise false | `nj trial.V3#limits[0]/trial.Q24 @R3.V3 B1` |
| R5.6 | FIELD-04 | the same; V3 = 6.4 | none: above the number, no answer raises it | none |
| R5.7 | FIELD-04 | V3's limit with `level` undecided (`trial.Q25`); V3 = 6.0 | info / valueLimit / `trial.V3#limits[0]`, bound low 6.35 V: every answer raises a level, and info is the lowest (decision D37 (c)); and not judged, question `trial.Q25`, wouldRaise true: whether it is higher | `info/valueLimit/trial.V3#limits[0] @R3.V3 B1`; `nj trial.V3#limits[0]/trial.Q25 raise @R3.V3 B1` |
| R5.8 | FIELD-04 | the same; V3 = 6.4 | none: no answer raises anything at 6.4 (decision D37 (a)) | none |
| R5.9 | FIELD-04 | V3's limit with `number` undecided (`trial.Q26`); V3 = 6.4 | not judged, question `trial.Q26`, wouldRaise false | `nj trial.V3#limits[0]/trial.Q26 @R3.V3 B1` |
| R5.10 | FIELD-04 | V3's limit with `unit` undecided (`trial.Q27`); V3 = 6.0 | not judged, question `trial.Q27`, wouldRaise false | `nj trial.V3#limits[0]/trial.Q27 @R3.V3 B1` |
| R5.11 | FIELD-04 | V3's limit a whole `UndecidedLimit` (`trial.Q28`); V3 = 6.0 | not judged, question `trial.Q28`, wouldRaise false | `nj trial.V3#limits[0]/trial.Q28 @R3.V3 B1` |
| R5.12 | FIELD-04 | V4's tolerance with `distanceRaises` undecided (`trial.Q29`); V4 = 8.6 | not judged `trial.V4#limits[0]`, question `trial.Q29`, wouldRaise false | `nj trial.V4#limits[0]/trial.Q29 @R4.V4` |
| R5.13 | FIELD-04 | the same; V4 = 8.61 | critical / valueLimit / `trial.V4#limits[0]`, tolerance centre 8.15, distance 0.45, distanceRaises null (more than the distance away, every answer raises it) | `critical/valueLimit/trial.V4#limits[0] @R4.V4` |
| R5.14 | FIELD-04 | row R3 with `values` undecided (`trial.Q30`) | none (there is no value) | none |
| R5.15 | FIELD-04 | a `limitsWithoutValue` undecided (`trial.Q31`, printed "(should hold)") on R7 | not judged `trial.R7#limitsWithoutValue[0]`, question `trial.Q31`, wouldRaise false, about the answer of R7 | `nj trial.R7#limitsWithoutValue[0]/trial.Q31 @R7` |
| R5.16 | FIELD-04 | V3's limit with `numberRaises` undecided (`trial.Q24`), and a second limit `[1]` warning when below 6.55 V decided; V3 = 6.35 | warning / valueLimit / `trial.V3#limits[1]`, and not judged `trial.V3#limits[0]`, question `trial.Q24`, wouldRaise false | `warning/valueLimit/trial.V3#limits[1] @R3.V3 B1`; `nj trial.V3#limits[0]/trial.Q24 @R3.V3 B1` |
| R5.17 | FIELD-04 | V3's type made undecided (`trial.Q38`); V3 = 6.0 | warning / valueLimit / `trial.V3#limits[0]` (the limits of the checklist still judge it), and not judged, `what` null, question `trial.Q38`, about the value | `warning/valueLimit/trial.V3#limits[0] @R3.V3 B1`; `nj -/trial.Q38 @R3.V3 B1` |
| R5.18 | FIELD-04 | V4's tolerance with `distanceRaises` undecided (`trial.Q29`); V4 = 8.5 | none: less than the distance away, no answer raises it | none |
| R5.19 | FIELD-04 | V3's limit with `side` and `numberRaises` undecided (`trial.Q23`); V3 = 6.35 | not judged `trial.V3#limits[0]`, question `trial.Q23`: the side and the edge are open together, so the answers differ also exactly on the number, where the edge decides (decision D37 (d)) | `nj trial.V3#limits[0]/trial.Q23 @R3.V3 B1` |
| R5.20 | FIELD-04 | V3's limit with `side` alone undecided (`trial.Q62`), `numberRaises` true; V3 = 6.35 | warning / valueLimit / `trial.V3#limits[0]`, side null, number 6.35, numberRaises true: exactly on the number, both sides raise it (decision D37 (b)) | `warning/valueLimit/trial.V3#limits[0] @R3.V3 B1` |
| R5.21 | FIELD-04 | the same; V3 = 6.0 | not judged, question `trial.Q62`, wouldRaise false: a low side raises it, a high side does not (decision D37 (d)) | `nj trial.V3#limits[0]/trial.Q62 @R3.V3 B1` |
| R5.22 | FIELD-04 | V3's limit with `level` (`trial.Q25`) and `numberRaises` (`trial.Q24`) undecided; V3 = 6.35 | not judged, question `trial.Q24`: the part that decides whether anything is raised is named, not the level, which only changes which (decision D37 (d)) | `nj trial.V3#limits[0]/trial.Q24 @R3.V3 B1` |
| R5.23 | FIELD-04 | the same; V3 = 6.0 | info / valueLimit / `trial.V3#limits[0]`, numberRaises null: strictly below, every answer raises a level, and info is the lowest; and not judged, question `trial.Q25`, wouldRaise true (decision D37 (c)) | `info/valueLimit/trial.V3#limits[0] @R3.V3 B1`; `nj trial.V3#limits[0]/trial.Q25 raise @R3.V3 B1` |
| R5.24 | FIELD-04 | V4's tolerance with `level` undecided (`trial.Q64`); V4 = 8.61 | info / valueLimit / `trial.V4#limits[0]`, tolerance centre 8.15, distance 0.45, distanceRaises false; and not judged, question `trial.Q64`, wouldRaise true (decision D37 (c)) | `info/valueLimit/trial.V4#limits[0] @R4.V4`; `nj trial.V4#limits[0]/trial.Q64 raise @R4.V4` |
| R5.25 | FIELD-04 | V3's limit with `level` (`trial.Q25`) and `number` (`trial.Q26`) undecided; V3 = 6.0 | not judged, question `trial.Q25` (the first question of the limit), wouldRaise false: an open number has no list of answers, so the limit is not judged whatever the value | `nj trial.V3#limits[0]/trial.Q25 @R3.V3 B1` |
| R5.26 | FIELD-04 | V3's limit with `level` undecided (`trial.Q25`) and its unit made mV, not the unit of V3; V3 = 6.0 | not judged, reason `unitsDiffer`: no answer of the level can judge a value in another unit, so the units are compared first (decision 9.39) | `nj trial.V3#limits[0]/unitsDiffer @R3.V3 B1` |

R5.15: a printed limit that judges no typed number (FORMAT.md, "A printed limit that is not about a typed number") can never raise a warning, decided or not; when it is undecided the function says so once for its row, whatever the answer of the step, so that the screen can show it. A decided `none` gives nothing. R5.16: an undecided limit never lowers or hides the warning of a decided one. R5.19: a side and an edge left undecided in one word (the Sidewinder battery, section 8) stay not judged also exactly on the number.

### R6. Hardware conditions

**Requirement:** FIELD-04 (a limit applies only to the units it is written for). FIELD-08, the representation, is of M2.

**Keys:** `Limit.hardware` (`AlwaysHardware`, `OptionHardware(option, present)`, undecided), `RowValue.hardware`, `ChecklistRow.hardware`; the run's `hardwareOptions`.

**The rule.** A limit, a value or a row applies when its hardware is absent, `always`, an option the run froze with `present` true, or an option it did not freeze with `present` false. A row without hardware follows its parent. A value of a row or of a value that does not apply is not judged, and gives nothing (the screen does not show it; if one is in the run anyway, it is left alone); nor is a rule between two answers of which one does not apply. An undecided hardware on a limit: R5, decision D37 (not raised, nothing; raised, not judged, since where it does not apply nothing is raised). An undecided hardware on a row or on a value: its values are judged with their limits, as the screen shows such a row (the reading that warns more; open point O6).

| # | Requirement | Input (invented) | Expected | Result |
|---|---|---|---|---|
| R6.1 | FIELD-04 | V3's limit with hardware `trial.O1` present; the run has `trial.O1`; V3 = 6.0 | warning / valueLimit / `trial.V3#limits[0]` | `warning/valueLimit/trial.V3#limits[0] @R3.V3 B1` |
| R6.2 | FIELD-04 | the same; the run has no option | none | none |
| R6.3 | FIELD-04 | V3's limit with hardware not `trial.O1`; the run has `trial.O1`; V3 = 6.0 | none | none |
| R6.4 | FIELD-04 | V3's limit with hardware undecided (`trial.Q32`); V3 = 6.0 | not judged `trial.V3#limits[0]`, question `trial.Q32`, wouldRaise false (where it does not apply it raises nothing) | `nj trial.V3#limits[0]/trial.Q32 @R3.V3 B1` |
| R6.5 | FIELD-04 | the same; V3 = 6.4 | none: the limit raises nothing at 6.4, whether it applies or not (decision D36 (1)) | none |
| R6.6 | FIELD-04 | row R3 with hardware undecided (`trial.Q36`); V3 = 6.0 | warning / valueLimit / `trial.V3#limits[0]` | `warning/valueLimit/trial.V3#limits[0] @R3.V3 B1` |
| R6.7 | FIELD-04 | row R5 with hardware `trial.O1` present, and the run has no option; V5 = 184.0, V6 = 183.5 | none: the rule of R6 compares V6 with V5, which does not apply | none |
| R6.8 | FIELD-04 | V4's tolerance with hardware undecided (`trial.Q56`); V4 = 8.7 | not judged `trial.V4#limits[0]`, question `trial.Q56`: raised where it applies, nothing where it does not | `nj trial.V4#limits[0]/trial.Q56 @R4.V4` |
| R6.9 | FIELD-04 | V3's limit with `level` (`trial.Q25`) and hardware (`trial.Q32`) undecided; V3 = 6.0 | not judged, question `trial.Q32`: where the limit does not apply nothing is raised, and the open level only changes which level (decision D37 (d)) | `nj trial.V3#limits[0]/trial.Q32 @R3.V3 B1` |
| R6.10 | FIELD-04 | the same; V3 = 6.4 | none: no answer raises anything (decision D37 (a)) | none |

### R7. The age of a cell

**Requirements:** CELL-10, CELL-11a, CELL-12, CELL-23, CELL-27, CELL-33 (and CELL-18, CELL-11b by the shipped values of section 5). The month before a limit and the missing manufacture date are requirements of M4 (section 1).

- L135: "A cell records its manufacture date as well as its installation date. On my cells the manufacture date is just a year and a month, with no day (for example `2026-08`). When the date has no day, the limit counts from the 28 of that month. When a cell has no manufacture date, the warning from the manufacture date cannot be shown: a warning tells the user that the cell is missing its manufacture date, and it stays as long as the date is empty. It is an info (blue). A cell without an installation date gets a warning that says so. It is an info (blue): if the cell is too old, the linearity check will show it."
- L145: "The date of installation drives the end of life: most divers count from when the bag is opened."
- L146: "Age: we start being careful around the 12 to 18 month period. A cell past its age limit is a warning. The limit is 12 months from the date of installation by default, and it is a configurable setting."
- L147: "Age from the date of manufacture: a second warning at 18 months from the date of manufacture. It is one general setting for all models."
- L151: "we start with a 5 year limit, counted from the date of installation. A solid state sensor past its limit is a warning."
- L179: "It starts 1 month before the limit, which seems sufficient to order new cells: an info (blue) during that month, then a warning (orange) at the limit. It applies to the three age limits (installation, manufacture, solid state)."

**Keys:** the levels of quantity `ageFromInstallation` and `ageFromManufacture` that apply to the cell's type (R4, rule 2); `cell-types.GR4` (the time before), `GR5` (its level), `GR6` (the day of a manufacture date without day), `GR7` (the level of a missing manufacture date), `GR12` (the level of a missing installation date); the cell's `installationDate` and `manufacture`; the date of the run.

**The rule.** For each cell that a value of the run is about, at the date of the run (`judgeCellAge`):
1. **The start.** For `ageFromInstallation`, the installation date. For `ageFromManufacture`, the manufacture date; when it has no day, the day `GR6` of its month (CELL-23); when that month has fewer days than `GR6`, its last day (decision E: the earlier date, so the warning never comes late).
2. **The limit date.** The start plus the number of the level, in its unit (`months` or `years`), on the calendar, with no clock. When the day does not exist in the month reached (a start on the 31st plus a number of months that reaches a month of 30 days; the 29th of February plus whole years that reach a year that is not a leap year), the limit date is the **last day of that month** (decision E). Years are added as years (`year + n`), months as months.
3. **Raised.** A bound high: the level is raised when the date of the run is after the limit date, or on it when `numberRaises`. The code reads `numberRaises` from the file and chooses nothing. What the sheet writes is settled by L179, "an info (blue) during that month, then a warning (orange) at the limit", and by Arnaud's answer A16 (d) (plan: "Yes: an info during the month before a limit, a warning at the limit."): the limit date itself raises, so the draft writes "at or above" (open point O13, settled). A bound low on an age has no meaning in REQUIREMENTS.md; it is judged the same way, mirrored, and never has a time before it (R7.36). A level, a side, an edge, a hardware or a cell type of the level that the sheet has not decided: R5 (decision D37): each answer is judged with rules 3 and 4, and the result is what the answers share. An open edge: after the limit date, the warning with no edge (R7.37); before it, the time before (R7.39); on the limit date, the lower of the level reached and the time before, at equal levels the time before, with "not judged" that the limit may be reached (R7.38, R7.44, R7.45). An open level: the time before as it is, its level being that of `GR5` (R7.46); at or past the limit, the lowest level, with "not judged" (R7.47). An open side: on the limit date with an edge that raises, both sides reach the level (R7.48); before it, a high side gives the time before and a low side reaches the level, and the time before is recorded, also at equal levels (R7.49, R7.52). An open cell type: as a decided level in a file of one cell type (R7.50); in a file of two, a reached level is not judged (R7.40), and so is the time before, which the answers that name the type of the cell give and the others do not. An open hardware: a reached level is not judged (R7.41).
4. **The time before** (M4): when the level is not raised, the date of the run is on or after `limit date minus GR4` (calendar, with decision E, last day of the month when the day does not exist), and on or after the start: a warning of level `GR5`, cause `cellAgeNearing`, key of the level. Only for a bound high. `GR5` left open: its three levels are answers (decision D39 (6)), so inside the time before the lowest, info, is recorded and "is it higher?" waits for the question of `GR5` (R7.59, R7.60).
5. **One warning per cell and quantity**, the highest level (R3, rule 2): at the limit, `cellAge` replaces `cellAgeNearing`.
6. **A missing manufacture date** (M4): a warning of level `GR7`, cause `cellManufactureDateMissing`, key `cell-types.GR7`, for **every** cell without manufacture date (the sentence says "a cell"; open point O2 for the solid state sensor and question Q4 of the sheet), and no age from manufacture for that cell. `GR7` left open: info, and "is it higher?" (R7.61).
7. **A missing installation date** (CELL-33; decision D39 (4): "A cell without an installation date gets its info whatever its type, once per cell, with a cause word of its own; the level of the age from installation then has nothing to judge."): a warning of level `GR12`, cause `cellInstallationDateMissing`, key `cell-types.GR12`, form `none`, once per cell, whatever its type (R7.9, R7.53, R7.58), beside the warning of rule 6 when the manufacture date is missing too (R7.54). The levels of `ageFromInstallation` then have nothing to judge, whatever their parts left open (R7.34, R7.51): an age counts from a date, and there is none. **Nothing remains "not judged"** for them: no answer of a level can count an age from no date, so D37 has nothing to work out; the reason `noInstallationDate` of the first version is gone. What protects the diver is the sentence itself: "if the cell is too old, the linearity check will show it". `GR12` left open: info, and "is it higher?" (R7.55); absent or of another form: not judged, with its reason (R7.56, R7.57).
8. **Before the start** (a run dated before the installation, or before the manufacture): nothing for that level. This rule is applied before rule 9: a level whose start is after the run asks for no general rule.
9. **What cannot be counted:** a number of months or years that is not whole (a level edited by the user, which the format allows): `notWholeCalendarCount`. A level of an age quantity that is a tolerance: `ageNotABound`. `GR4` not a whole number in `months` or `years`, or `GR6` not a whole number of 1 or more without unit: `generalRuleForm`. An undecided `GR4` or `GR6`: the question of its marker, where it is needed (for `GR6`, only for a date without day; for `GR4`, only when the level is not raised). An undecided `GR5`, `GR7` or `GR12` is a level with three answers (rules 4, 6 and 7).
10. **The values of one cell froze two types** (`cellTypesDiffer`): no age is judged for that cell.
11. **An age is never skipped without a word** (the cell is named once, `what` null): a cell that a value is about and that the input does not hold, `cellNotInInput` (R7.31); a type key that the file does not have, or no type key at all, `cellTypeUnknown` (R4.11, R4.17, R4.18); a manufacture date that is not a date of the calendar (the 31st of February, a month 13), `manufactureDateNotADate`, when a level of the age from manufacture applies to the cell (R7.32, R7.33). `judgeCellAge` called with a type key that the file does not have gives `cellTypeUnknown` too, and nothing else.

Cells: cell 1 of type CT21 (LV21, LV22), cell 2 of type CT22 (LV27, LV28). GR4 = 2 months, GR5 = warning, GR6 = 17, GR7 = warning, GR12 = critical (all invented). **In every row of this table the run holds V1 (row R1) = 45 about cell 1 and V1 = 45 about cell 2**, which raise nothing by themselves (inside the printed range, above every millivolt level); so both cells are judged, and a cell warning is attached to the V1 of its cell. The dates a row does not give are the defaults (installed 2024-06-01, manufactured 2024-05-10, run 2024-06-15); each row was checked as a whole result, cell 2 included, with the calendar script of the scratch folder of this stage (`verify_rows.py`).

| # | Requirement | Input (invented) | Expected | Result |
|---|---|---|---|---|
| R7.1 | CELL-11a | cell 1 installed 2023-07-31, manufacture 2023-06-05; run 2024-02-29 | critical / cellAge / `cell-types.LV21`: 2023-07-31 plus 7 months is 2024-02-31, which does not exist: 2024-02-29 | `critical/cellAge/cell-types.LV21 @R1.V1 c1` |
| R7.2 | CELL-11a | the same; run 2024-02-28 | warning / cellAgeNearing / `cell-types.LV21` (M4) | `warning/cellAgeNearing/cell-types.LV21 @R1.V1 c1` |
| R7.3 | CELL-11a | the same; run 2023-12-28 | none: the time before LV21 starts 2023-12-29 | none |
| R7.4 | CELL-11a | the same; run 2023-12-29 | warning / cellAgeNearing / `cell-types.LV21` (M4) | `warning/cellAgeNearing/cell-types.LV21 @R1.V1 c1` |
| R7.5 | CELL-11a | LV21 made "above" (numberRaises false); run 2024-02-29 | warning / cellAgeNearing / `cell-types.LV21` (M4) | `warning/cellAgeNearing/cell-types.LV21 @R1.V1 c1` |
| R7.6 | CELL-11a | the same; run 2024-03-01 | critical / cellAge / `cell-types.LV21`, numberRaises false | `critical/cellAge/cell-types.LV21 @R1.V1 c1` |
| R7.7 | CELL-10 | cell 1 installed 2023-01-15, manufactured 2023-01-01; run 2023-08-15 | critical / cellAge / `cell-types.LV21`, bound high 7 months, numberRaises true | `critical/cellAge/cell-types.LV21 @R1.V1 c1` |
| R7.8 | CELL-10 | cell 1 installed 2024-07-01; run 2024-06-15 | none | none |
| R7.9 | CELL-33 | cell 1 with no installation date | critical / cellInstallationDateMissing / `cell-types.GR12` (the level of GR12 in F), form none, about V1 of cell 1; the levels of the age from installation have nothing to judge for cell 1 (decision D39 (4)) | `critical/cellInstallationDateMissing/cell-types.GR12 @R1.V1 c1` |
| R7.10 | CELL-23 | cell 1 manufactured `2022-11` (no day), installed 2024-06-01; run 2024-10-17 | critical / cellAge / `cell-types.LV22`: from 2022-11-17 (GR6), plus 23 months | `critical/cellAge/cell-types.LV22 @R1.V1 c1` |
| R7.11 | CELL-23 | the same; run 2024-10-16 | warning / cellAgeNearing / `cell-types.LV22` (M4) | `warning/cellAgeNearing/cell-types.LV22 @R1.V1 c1` |
| R7.12 | CELL-23 | GR6 made 31; cell 1 manufactured `2023-04`, installed 2024-12-01; run 2025-03-29 | warning / cellAgeNearing / `cell-types.LV22` (M4): from 2023-04-30, the last day of a month of 30 days, the limit is 2025-03-30 (a code that holds the day 28 gives 2025-03-28 and a critical warning) | `warning/cellAgeNearing/cell-types.LV22 @R1.V1 c1` |
| R7.13 | CELL-12 | cell 1 manufactured 2022-11-30, installed 2024-06-01; run 2024-10-30 | critical / cellAge / `cell-types.LV22` | `critical/cellAge/cell-types.LV22 @R1.V1 c1` |
| R7.14 | CELL-12 | the same; run 2024-10-29 | warning / cellAgeNearing / `cell-types.LV22` (M4) | `warning/cellAgeNearing/cell-types.LV22 @R1.V1 c1` |
| R7.15 | M4 | cell 1 with no manufacture date | warning / cellManufactureDateMissing / `cell-types.GR7`, form `none` | `warning/cellManufactureDateMissing/cell-types.GR7 @R1.V1 c1` |
| R7.16 | CELL-23 | GR6 undecided (`cell-types.Q25`); cell 1 manufactured `2022-11` | not judged `cell-types.LV22`, question `cell-types.Q25`, wouldRaise false | `nj cell-types.LV22/cell-types.Q25 @R1.V1 c1` |
| R7.17 | CELL-23 | the same; cell 1 manufactured 2022-11-30; run 2024-10-30 | critical / cellAge / `cell-types.LV22`, as R7.13: GR6 is not needed | `critical/cellAge/cell-types.LV22 @R1.V1 c1` |
| R7.18 | CELL-23 | GR6 made 17.5; cell 1 manufactured `2022-11` | not judged `cell-types.LV22`, reason `generalRuleForm` | `nj cell-types.LV22/generalRuleForm @R1.V1 c1` |
| R7.19 | CELL-27 | cell 2 installed 2020-02-29; run 2023-02-28 | critical / cellAge / `cell-types.LV27`: 2020-02-29 plus 3 years is 2023-02-29, which does not exist: 2023-02-28 | `critical/cellAge/cell-types.LV27 @R1.V1 c2` |
| R7.20 | CELL-27 | the same; run 2023-02-27 | warning / cellAgeNearing / `cell-types.LV27` (M4) | `warning/cellAgeNearing/cell-types.LV27 @R1.V1 c2` |
| R7.21 | CELL-27 | LV28 made undecided (`cell-types.Q21`); cell 2 manufactured 2020-01-10 | not judged `cell-types.LV28`, question `cell-types.Q21` | `nj cell-types.LV28/cell-types.Q21 @R1.V1 c2` |
| R7.22 | M4 | cell 2 with no manufacture date | warning / cellManufactureDateMissing / `cell-types.GR7` | `warning/cellManufactureDateMissing/cell-types.GR7 @R1.V1 c2` |
| R7.23 | CELL-11a | LV21 edited to 7.5 months (source `user`); cell 1 installed 2023-01-15 | not judged `cell-types.LV21`, reason `notWholeCalendarCount` | `nj cell-types.LV21/notWholeCalendarCount @R1.V1 c1` |
| R7.24 | CELL-11a | GR4 undecided (`cell-types.Q26`); cell 1 installed 2023-07-31; run 2024-02-28 | not judged `cell-types.LV21` (its time before), question `cell-types.Q26`, wouldRaise false | `nj cell-types.LV21/cell-types.Q26 @R1.V1 c1` |
| R7.25 | CELL-11a | the same; run 2024-02-29 | critical / cellAge / `cell-types.LV21` (GR4 not needed) | `critical/cellAge/cell-types.LV21 @R1.V1 c1` |
| R7.26 | CELL-11a | V1 = 45 about cell 1 froze CT21; V2 (row R2) = 58.3 about cell 1 froze CT22 | not judged, reason `cellTypesDiffer`, about cell 1, `what` null; V1 and V2 raise nothing (V2 by its own frozen type CT22, which has no oxygen level) | `nj -/cellTypesDiffer @R1.V1 c1` |
| R7.27 | CELL-11a | cell 1 installed 2023-01-15, manufactured 2023-01-01, values V1 (R1) = 45 and C1 (R8) = 45 about it; run 2023-08-15 | one critical / cellAge, attached to V1 of R1 (the first value about the cell) | `critical/cellAge/cell-types.LV21 @R1.V1 c1` |
| R7.28 | CELL-23 | as R7.12; run 2025-03-30 | critical / cellAge / `cell-types.LV22` (a code that moves the 31st of April to the 1st of May gives 2025-04-01 and no critical warning) | `critical/cellAge/cell-types.LV22 @R1.V1 c1` |
| R7.29 | CELL-11a | LV21 made a tolerance (centre 7 months, distance 1 month); cell 1 installed 2023-01-15 | not judged `cell-types.LV21`, reason `ageNotABound` | `nj cell-types.LV21/ageNotABound @R1.V1 c1` |
| R7.30 | CELL-11a | GR5 made undecided (`cell-types.Q41`); the default dates, run 2024-06-15: no cell is in the time before a level | none: the level of the time before is needed only inside that time | none |
| R7.31 | CELL-11a | cell 1 not in the cells of the input | not judged, `what` null, reason `cellNotInInput`, about V1 of cell 1 | `nj -/cellNotInInput @R1.V1 c1` |
| R7.32 | CELL-12 | cell 1 manufactured 2023-02-31 | not judged, `what` null, reason `manufactureDateNotADate`, about V1 of cell 1 | `nj -/manufactureDateNotADate @R1.V1 c1` |
| R7.33 | CELL-23 | cell 1 manufactured `2023-13` (no day) | not judged, `what` null, reason `manufactureDateNotADate`, about V1 of cell 1 | `nj -/manufactureDateNotADate @R1.V1 c1` |
| R7.34 | CELL-33 | LV21's `cellType` made undecided (`cell-types.Q46`); cell 1 with no installation date | critical / cellInstallationDateMissing / `cell-types.GR12`, and nothing not judged: whatever type LV21 names, cell 1 has no date to count its age from (before decision D39 (4): not judged, with the question of its cell type) | `critical/cellInstallationDateMissing/cell-types.GR12 @R1.V1 c1` |
| R7.35 | M4 | a level LV30 added: CT21, `ageFromInstallation`, warning when at or above 5 months; cell 1 installed 2023-07-31; run 2024-02-28 | warning / cellAge / `cell-types.LV30`: LV30 is reached and LV21 is neared, both at the level warning; at equal levels a level reached wins | `warning/cellAge/cell-types.LV30 @R1.V1 c1` |
| R7.36 | CELL-11a | LV21 made "at or below 7 months" (a bound low, the number raising); cell 1 installed 2023-07-31; run 2024-02-29 | critical / cellAge / `cell-types.LV21`: the limit date itself raises a low bound whose number raises | `critical/cellAge/cell-types.LV21 @R1.V1 c1` |
| R7.37 | CELL-11a | LV21 with `numberRaises` undecided (`cell-types.Q53`); cell 1 installed 2023-07-31; run 2024-03-01 | critical / cellAge / `cell-types.LV21`, numberRaises null: after the limit date every answer raises it (decision D36 (1)) | `critical/cellAge/cell-types.LV21 @R1.V1 c1` |
| R7.38 | CELL-11a | the same; run 2024-02-29 | warning / cellAgeNearing / `cell-types.LV21`, numberRaises null: on the limit date one answer reaches the level (critical) and the other gives the time before (GR5, a warning), and the lower is recorded (decision D37 (c)); and not judged `cell-types.LV21`, question `cell-types.Q53`, wouldRaise true: the limit may be reached | `warning/cellAgeNearing/cell-types.LV21 @R1.V1 c1`; `nj cell-types.LV21/cell-types.Q53 raise @R1.V1 c1` |
| R7.39 | M4 | the same; run 2024-02-28 | warning / cellAgeNearing / `cell-types.LV21`: before the limit date no answer raises it, and the time before has begun | `warning/cellAgeNearing/cell-types.LV21 @R1.V1 c1` |
| R7.40 | CELL-11a | LV21's `cellType` made undecided (`cell-types.Q54`); cell 1 installed 2023-07-31; run 2024-02-29 | not judged `cell-types.LV21`, question `cell-types.Q54`: the level is reached, and an answer that names CT22 would raise nothing | `nj cell-types.LV21/cell-types.Q54 @R1.V1 c1` |
| R7.41 | CELL-11a | LV21's hardware made undecided (`cell-types.Q55`); cell 1 installed 2023-07-31; run 2024-02-29 | not judged `cell-types.LV21`, question `cell-types.Q55`: reached where it applies, nothing where it does not | `nj cell-types.LV21/cell-types.Q55 @R1.V1 c1` |
| R7.42 | CELL-11a | the same; run 2023-09-01 | none: neither reached nor near, whether it applies or not | none |
| R7.43 | CELL-12 | LV28 removed (CT22 has no level of the age from manufacture); cell 2 manufactured 2023-02-31 | none: no level would read that date | none |
| R7.44 | CELL-11a | LV21 made a warning, its `numberRaises` undecided (`cell-types.Q53`); cell 1 installed 2023-07-31; run 2024-02-29 | warning / cellAgeNearing / `cell-types.LV21`: the level reached and the time before are both warnings, and at equal levels the time before, the weaker claim, is recorded (decision D37 (c)); and not judged `cell-types.LV21`, question `cell-types.Q53`, wouldRaise true | `warning/cellAgeNearing/cell-types.LV21 @R1.V1 c1`; `nj cell-types.LV21/cell-types.Q53 raise @R1.V1 c1` |
| R7.45 | CELL-11a | LV21 made an info, its `numberRaises` undecided (`cell-types.Q53`); cell 1 installed 2023-07-31; run 2024-02-29 | info / cellAge / `cell-types.LV21`, numberRaises null: the level reached is lower than the time before (a warning), so it is recorded with its own cause (decision D37 (c)); and not judged `cell-types.LV21`, question `cell-types.Q53`, wouldRaise true | `info/cellAge/cell-types.LV21 @R1.V1 c1`; `nj cell-types.LV21/cell-types.Q53 raise @R1.V1 c1` |
| R7.46 | M4 | LV21's `level` undecided (`cell-types.Q63`); cell 1 installed 2023-07-31; run 2024-02-28 | warning / cellAgeNearing / `cell-types.LV21`, and nothing not judged: the time before has the level of GR5 whatever the level of LV21 (decision D37 (b)) | `warning/cellAgeNearing/cell-types.LV21 @R1.V1 c1` |
| R7.47 | CELL-11a | the same; run 2024-03-01 | info / cellAge / `cell-types.LV21`: reached under every answer, and info is the lowest level (decision D37 (c)); and not judged `cell-types.LV21`, question `cell-types.Q63`, wouldRaise true | `info/cellAge/cell-types.LV21 @R1.V1 c1`; `nj cell-types.LV21/cell-types.Q63 raise @R1.V1 c1` |
| R7.48 | CELL-11a | LV21's `side` undecided (`cell-types.Q66`), `numberRaises` true; cell 1 installed 2023-07-31; run 2024-02-29 | critical / cellAge / `cell-types.LV21`, side null: on the limit date both sides raise it (decision D37 (b)) | `critical/cellAge/cell-types.LV21 @R1.V1 c1` |
| R7.49 | M4 | the same; run 2024-02-28 | warning / cellAgeNearing / `cell-types.LV21`: a high side gives the time before, a low side reaches the level, and the lower is recorded (decision D37 (c)); and not judged `cell-types.LV21`, question `cell-types.Q66`, wouldRaise true | `warning/cellAgeNearing/cell-types.LV21 @R1.V1 c1`; `nj cell-types.LV21/cell-types.Q66 raise @R1.V1 c1` |
| R7.50 | CELL-11a | the file with one cell type, CT21, and cell 2 of that type; LV21's `cellType` undecided (`cell-types.Q54`); cell 1 installed 2023-07-31; run 2024-02-29 | critical / cellAge / `cell-types.LV21`, as a decided level: every answer of its cell type applies to cell 1 (decision D37 (b)); cell 2, installed after the run, gets nothing | `critical/cellAge/cell-types.LV21 @R1.V1 c1` |
| R7.51 | CELL-33 | the same file; cell 1 with no installation date | critical / cellInstallationDateMissing / `cell-types.GR12`, as R7.9: the cell type is not what is missing | `critical/cellInstallationDateMissing/cell-types.GR12 @R1.V1 c1` |
| R7.52 | M4 | LV21 made a warning, its `side` undecided (`cell-types.Q66`); cell 1 installed 2023-07-31; run 2024-02-28 | warning / cellAgeNearing / `cell-types.LV21`: a low side reaches the level (a warning, the first answer worked out), a high side gives the time before (a warning); at equal levels the time before is recorded, whatever the order of the answers (decision D37 (c)); and not judged `cell-types.LV21`, question `cell-types.Q66`, wouldRaise true | `warning/cellAgeNearing/cell-types.LV21 @R1.V1 c1`; `nj cell-types.LV21/cell-types.Q66 raise @R1.V1 c1` |
| R7.53 | CELL-33 | cell 2 (CT22, of the kind solid state) with no installation date | critical / cellInstallationDateMissing / `cell-types.GR12`, about V1 of cell 2: whatever the type of the cell (decision D39 (4)) | `critical/cellInstallationDateMissing/cell-types.GR12 @R1.V1 c2` |
| R7.54 | CELL-33 | cell 1 with no installation date and no manufacture date | critical / cellInstallationDateMissing / `cell-types.GR12`, and warning / cellManufactureDateMissing / `cell-types.GR7`: both warnings that a date is missing, each at the level of its own general rule | `critical/cellInstallationDateMissing/cell-types.GR12 @R1.V1 c1`; `warning/cellManufactureDateMissing/cell-types.GR7 @R1.V1 c1` |
| R7.55 | CELL-33 | GR12 undecided (`cell-types.Q71`); cell 1 with no installation date | info / cellInstallationDateMissing / `cell-types.GR12`: every answer of GR12 is a level, and info is the lowest (decisions D39 (6) and D37 (c)); and not judged `cell-types.GR12`, question `cell-types.Q71`, wouldRaise true | `info/cellInstallationDateMissing/cell-types.GR12 @R1.V1 c1`; `nj cell-types.GR12/cell-types.Q71 raise @R1.V1 c1` |
| R7.56 | CELL-33 | GR12 absent from the file; cell 1 with no installation date | not judged `cell-types.GR12`, reason `generalRuleMissing` | `nj cell-types.GR12/generalRuleMissing @R1.V1 c1` |
| R7.57 | CELL-33 | GR12's value made 17 months; cell 1 with no installation date | not judged `cell-types.GR12`, reason `generalRuleForm`: the rule needs a level | `nj cell-types.GR12/generalRuleForm @R1.V1 c1` |
| R7.58 | CELL-33 | cell 1 with no installation date, and values V1 (R1) = 45 and C1 (R8) = 45 about it | one critical / cellInstallationDateMissing / `cell-types.GR12`, attached to V1 of R1: once per cell | `critical/cellInstallationDateMissing/cell-types.GR12 @R1.V1 c1` |
| R7.59 | M4 | GR5 undecided (`cell-types.Q41`); cell 1 installed 2023-07-31; run 2024-02-28 | info / cellAgeNearing / `cell-types.LV21`: inside the time before, every answer of GR5 is a level, and info is the lowest (decisions D39 (6) and D37 (c)); and not judged `cell-types.LV21`, question `cell-types.Q41`, wouldRaise true | `info/cellAgeNearing/cell-types.LV21 @R1.V1 c1`; `nj cell-types.LV21/cell-types.Q41 raise @R1.V1 c1` |
| R7.60 | CELL-11a | GR5 undecided (`cell-types.Q41`) and LV21's `numberRaises` undecided (`cell-types.Q53`); cell 1 installed 2023-07-31; run 2024-02-29 | info / cellAgeNearing / `cell-types.LV21`: on the limit date one answer of the edge reaches the level (critical), the other gives the time before at one of the three levels of GR5, and info is the lowest; and not judged `cell-types.LV21` twice, wouldRaise true: question `cell-types.Q53` (the part named by decision 9.34) and question `cell-types.Q41` (the general rule, decision 9.40) | `info/cellAgeNearing/cell-types.LV21 @R1.V1 c1`; `nj cell-types.LV21/cell-types.Q53 raise @R1.V1 c1`; `nj cell-types.LV21/cell-types.Q41 raise @R1.V1 c1` |
| R7.61 | M4 | GR7 undecided (`cell-types.Q72`); cell 1 with no manufacture date | info / cellManufactureDateMissing / `cell-types.GR7`, and not judged `cell-types.GR7`, question `cell-types.Q72`, wouldRaise true (decisions D39 (6) and D37 (c)) | `info/cellManufactureDateMissing/cell-types.GR7 @R1.V1 c1`; `nj cell-types.GR7/cell-types.Q72 raise @R1.V1 c1` |
| R7.62 | M4 | LV21 made an info, its `side` undecided (`cell-types.Q66`); cell 1 installed 2023-07-31; run 2024-02-28, inside the time before and before the limit date | info / cellAge / `cell-types.LV21`, side null: a low side reaches the level (info), a high side gives the time before (GR5, a warning), and the lower is recorded with its own cause, which the high side does not give (decision D39 (7)); and not judged `cell-types.LV21`, question `cell-types.Q66`, wouldRaise true | `info/cellAge/cell-types.LV21 @R1.V1 c1`; `nj cell-types.LV21/cell-types.Q66 raise @R1.V1 c1` |

### R8. Computed values and the linearity

**Requirements:** LIN-01, LIN-02, LIN-03, LIN-04, LIN-05, LIN-10, LIN-11, LIN-18, LIN-19, CELL-17, CELL-28.

- L109: "The linearity worksheet is a specific field type. It is configured with the number of sensors (usually 3, but some units like the rEvo can have 5)."
- L113: "Note the millivolts of the O2 sensor in the air."
- L114: "Divide that number by 0.21. This gives the theoretical value in O2. (Computed by the application.)"
- L115: "When doing the O2 flush, note the millivolts."
- L116: "Divide the actual millivolts by the theoretical value. This gives a coefficient that tells us how close to the theoretical value we are. (Computed by the application.)"
- L121: "The coefficient is shown as a percentage with 2 decimals (more is useless)."
- L124: "I wouldn't dive with a number below 75%: it is a critical warning."
- L124: "There is no warning level above 75% and no rule for a result above 100% (the FX CCR tables have their own printed tolerance, see below). The 75% is judged on the value shown with 2 decimals. That value is cut, not rounded: 74.996 is shown as 74.99 and raises the critical warning."
- L150: "Linearity: below 75% is a critical warning."

**Keys:** of the worksheet definition that a worksheet of the model names (`Worksheet.definition`, `WorksheetColumn.part`): each part's `filled`, `holds` (`type`, `unit`), `formula` (`dividend`, `divisorPart` or `divisorNumber`), `shown` (`decimals`, `rounding`), `limits`; for a printed table, the same keys on the column's own body. The level of quantity `linearity` that applies to the cell (`limit` `{"part": …}`, a bound or a tolerance in %).

**The rule.**
1. **Per cell.** A worksheet is computed for each cell that has values in it, pairing the columns by the **cell** they are about (the subject of the value), never by position or by order.
2. **A part filled by the diver** is the number of the value stored for its column and that cell (2.2).
3. **A part filled by the application** is the exact quotient of its formula: the dividend part, divided by the divisor part or by the divisor number of the file. When the dividend or the divisor is itself computed, its **exact** value enters, never its value as shown: the computation is one exact fraction (a numerator and a denominator), cut or rounded once, at the end (`ExactDecimal.divideCut`: "Chaining two cut divisions loses exactness: multiply first, then divide once"). So for the draft: the linearity of a cell is the reading in oxygen times the divisor of WP2, divided by the reading in air, as a fraction; the shown value of WP2 (undecided, Q3) does not enter it (open point O1).
4. **A part that holds `linearity`** is that quotient shown as a percentage (checklist-format.md: "A part that holds a `linearity` is the quotient of its formula shown as a percentage"): the quotient times one hundred, by the helper of `lib/core/numbers` (2.7).
5. **As shown.** The value as shown is the exact value at `shown.decimals` decimals, cut (`cut`: towards zero, never rounded). **A limit or a rule judges the linearity (a part or a column that holds `linearity`) as shown, never its exact value** (L124: "The 75% is judged on the value shown with 2 decimals. That value is cut, not rounded"; plan, A6 (d): "The value shown is the cut one too, so that the screen and the warning agree"). `rounded`: the rounding mode is decided nowhere, so a limit or a rule that needs it is "not judged", reason `roundingNotDefined` (open point O4); an undecided `shown` gives its question.
5a. **Any other computed value** (a part or a column filled by the application that does not hold `linearity`, such as a computed column of the FX CCR tables) that a limit or a rule needs is "not judged", reason `computedJudgementNotDecided`: two sources disagree on which value its limit judges, and none is picked (open point O15). The plan, row "Numbers": "A computed value such as the linearity is not stored as a rounded number: the two readings are stored. One exception, decided by Arnaud (A6): the 75% limit is judged on the percentage as it is shown, with two decimals, cut and not rounded."; decision D38 (F) of the main session, in a sentence about "The linearity and every other computed value": "and the limit is judged on the value as shown". No shipped sheet has such a limit today.
6. **The limits of a computed part or column** are its own `limits`, and the limits of every linearity level that applies to the cell's type (R4): a level `{"part": X}` brings the limits of part X; a level that is a bound or a tolerance in % brings itself. A limit reached twice (the part's own limit and a level that names that part) is judged once. The part's own limits apply to every cell, also of a type that no linearity level names (open point O8: this is the reading that warns more while Q1 of the sheet is open; with today's draft, LV9 names `all` and both readings give the same result).
7. **No result.** A missing input: no result, nothing (decision D38 (C)). A divisor that is zero (a reading of zero in air): no result, "not judged", reason `zeroDivisor`, whatever the type of the cell (R8.6); the reading of zero itself is judged by its own limits and levels, and, for a solid state sensor, by `GR13` (R4, rule 7) (plan, "Follow-ups answered on 2026-12-03", A4 (b): "a saved 0.0 is a recorded measurement (a critical warning, a zero on the charts, no linearity)").
8. **No upper limit unless the file gives one:** a result above one hundred per cent raises nothing unless a limit of the file says so (L124: "no rule for a result above 100%").
9. **What is not computed here:** the oxygen purity (LIN-14) and any other correction: nothing enters the computation but the readings and the numbers of the file.
10. **Every part that the application computes is judged**, for every cell that has a reading in the worksheet, also a part that no column of the model's worksheet shows: its limits and the levels that name it are on the part (the reading that warns more).
11. **A column whose part, or whose `filled` or `holds`, is undecided:** a number typed in it is "not judged", `what` null, with the question. A column that names a part its worksheet definition does not have, or a worksheet whose definition the file does not have (the decoder refuses both): `notInDefinition`, for each number typed in it (R8.27).
12. **A computed part whose `filled`, `formula`, `holds` or held type is undecided** is never dropped without a word: for each cell that has a reading in the worksheet, each limit that would judge it (its own, and those of the linearity levels that apply) is "not judged", with the question (R8.23 to R8.26). It is attached as rule 3 of 2.4.1 says; when the inputs of its formula cannot be known (its formula or its `filled` is undecided), to the cell's typed reading of the worksheet whose row comes last. A part that may hold the linearity (its `holds` undecided) brings the limits of the linearity levels too.

**For milestone M6 (the worksheet on screen), and for any test of the engine:** the column `computed_linearity_pct` of `docs/step-2/scans-reference-readings.json` is **rounded**, while the application **cuts** (L124: "That value is cut, not rounded"). Six cells of Arnaud's confirmed sheets differ by one hundredth between that column and the engine (the check on real values of M3 found 90.83 and 90.82, 90.60 and 90.59, 90.89 and 90.88, 88.27 and 88.26, 90.77 and 90.76, 90.37 and 90.36). So no test may take that column as the expected output of the engine: the readings of that file are the reference, and the expected linearity is computed from them by the rule above. Arnaud's sheets also use no single rounding mode by hand (the same check): what he wrote is evidence for Q3 and for the import (M9), not an expected output. Real linearities go above one hundred per cent (his O2ptima sheet: 107.67 to 114.37 %): no rule raises anything there (rule 8).

The worksheet W1 of "trial", definition WD21 (WP22 divides by 0.37; WP24 is shown with 3 decimals, cut; critical when below 61.5 %). Readings are columns C1 (air, at R8) and C3 (oxygen, at R9) of one cell. The exact values were computed with Python's `fractions` in the scratch folder of this stage (`lin.py`); the test computes them again with its own exact arithmetic.

| # | Requirement | Input (invented): C1, C3, cell | Expected | Result |
|---|---|---|---|---|
| R8.1 | LIN-19 | 20.66, 34.34, cell 2 | exact 61.49951…%, shown 61.499 (cut); critical / computedLimit / `cell-types.WP24#limits[0]`, bound low 61.5 %, attached to C3 of R9. Rounded at 3 decimals it would be 61.500 and raise nothing: the row tells cut from rounded | `critical/computedLimit/cell-types.WP24#limits[0] @R9.C3 c2` |
| R8.2 | LIN-18 | 20.60, 34.24, cell 2 | exact 61.49902…%, shown 61.499; critical / computedLimit / `cell-types.WP24#limits[0]` | `critical/computedLimit/cell-types.WP24#limits[0] @R9.C3 c2` |
| R8.3 | LIN-18 | 20.72, 34.44, cell 2 | exactly 61.5 %, shown 61.500; none (below is not raised by the number) | none |
| R8.4 | LIN-10 | 20.72, 34.45, cell 2 | 61.517…%, shown 61.517; none | none |
| R8.5 | LIN-11 | 20.00, 58.00, cell 2 | 107.300 %; none | none |
| R8.6 | LIN-05 | 0, 34.34, cell 2 | not judged `cell-types.WP24#limits[0]`, reason `zeroDivisor`: the linearity still cannot be computed; and warning / solidStateReadsZero / `cell-types.GR13` on C1 of R8, since cell 2 is of the kind solid state (decision D39 (3), R4.29) | `warning/solidStateReadsZero/cell-types.GR13 @R8.C1 c2`; `nj cell-types.WP24#limits[0]/zeroDivisor @R9.C3 c2` |
| R8.7 | LIN-04 | 20.66, 0, cell 2 | 0.000 %; critical / computedLimit / `cell-types.WP24#limits[0]` | `critical/computedLimit/cell-types.WP24#limits[0] @R9.C3 c2` |
| R8.8 | LIN-02 | C1 empty, C3 = 34.34, cell 2 | none | none |
| R8.9 | LIN-04 | C1 = 20.66, C3 empty, cell 2 | none | none |
| R8.10 | LIN-03 | WP22's divisor made 0.41; 20.66, 34.34, cell 2 | 41 × 34.34 / 20.66 = 68.1481…%, shown 68.148; none | none |
| R8.11 | LIN-18 | WP24's `shown` decimals made undecided (`cell-types.Q27`); 20.66, 34.34, cell 2 | not judged `cell-types.WP24#limits[0]`, question `cell-types.Q27` | `nj cell-types.WP24#limits[0]/cell-types.Q27 @R9.C3 c2` |
| R8.12 | LIN-19 | WP24's `shown` made `3 decimals, rounded`; 20.66, 34.34, cell 2 | not judged, reason `roundingNotDefined` | `nj cell-types.WP24#limits[0]/roundingNotDefined @R9.C3 c2` |
| R8.13 | CELL-28 | 20.66, 34.34, cell 2 (CT22) | critical / computedLimit / `cell-types.WP24#limits[0]` | `critical/computedLimit/cell-types.WP24#limits[0] @R9.C3 c2` |
| R8.14 | LIN-01 | a unit of four cells, cells 2, 3 and 4 of type CT22 with the default dates (cell 1 left without values); C1 and C3 of cell 3 = (20.66, 34.34), of cells 2 and 4 = (20.72, 34.45) | one warning: critical / computedLimit / `cell-types.WP24#limits[0]`, about cell 3 only | `critical/computedLimit/cell-types.WP24#limits[0] @R9.C3 c3` |
| R8.15 | LIN-05 | C1 of cell 2 = 20.66, C3 of cell 1 = 34.34 (one reading each) | warning / valueLimit / `cell-types.LV26` on C3 of cell 1 (its own oxygen level), and no linearity: the readings of two cells never pair | `warning/valueLimit/cell-types.LV26 @R9.C3 c1` |
| R8.16 | LIN-03 | WP22 (the quotient by the divisor, not a linearity) given a limit `[0]` warning when below 50 mV, and its `shown` made 1 decimal, cut; 20.66, 34.34, cell 2 | not judged `cell-types.WP22#limits[0]`, reason `computedJudgementNotDecided` (rule 5a), attached to C1 of R8, the only input of WP22; and critical / computedLimit / `cell-types.WP24#limits[0]`: the linearity is still computed and judged | `critical/computedLimit/cell-types.WP24#limits[0] @R9.C3 c2`; `nj cell-types.WP22#limits[0]/computedJudgementNotDecided @R8.C1 c2` |
| R8.17 | CELL-17 | LV29 made to name CT21 only; 20.66, 34.34, cell 2 (CT22) | critical / computedLimit / `cell-types.WP24#limits[0]`: the part's own limit applies to every cell (open point O8) | `critical/computedLimit/cell-types.WP24#limits[0] @R9.C3 c2` |
| R8.18 | CELL-17 | 20.66, 34.34, cell 1 (CT21) | three warnings: critical / valueLimit / `cell-types.LV25` on C1 (R8); warning / valueLimit / `cell-types.LV26` on C3 (R9), numberRaises true; critical / computedLimit / `cell-types.WP24#limits[0]` on C3 (R9) | `critical/valueLimit/cell-types.LV25 @R8.C1 c1`; `warning/valueLimit/cell-types.LV26 @R9.C3 c1`; `critical/computedLimit/cell-types.WP24#limits[0] @R9.C3 c1` |
| R8.19 | LIN-02 | WP21's `filled` made undecided (`cell-types.Q37`); C1 = 20.66, C3 = 34.34, cell 2 | not judged, `what` null, question `cell-types.Q37`, about C1 of R8; and not judged `cell-types.WP24#limits[0]`, question `cell-types.Q37`, attached to C3 of R9 (rule 11) | `nj -/cell-types.Q37 @R8.C1 c2`; `nj cell-types.WP24#limits[0]/cell-types.Q37 @R9.C3 c2` |
| R8.20 | LIN-05 | column C4 removed from W1, so that no column shows WP24; C1 = 20.66, C3 = 34.34, cell 2 | critical / computedLimit / `cell-types.WP24#limits[0]`, attached to C3 of R9 (rule 10) | `critical/computedLimit/cell-types.WP24#limits[0] @R9.C3 c2` |
| R8.21 | LIN-01 | the part of column C1 made undecided (`trial.Q39`); C1 = 20.66, cell 2 | not judged, `what` null, question `trial.Q39`, about C1 of R8 (rule 11) | `nj -/trial.Q39 @R8.C1 c2` |
| R8.22 | LIN-01 | the definition of W1 made undecided (`trial.Q40`); C1 = 20.66, cell 2 | not judged, `what` null, question `trial.Q40`, about C1 of R8 | `nj -/trial.Q40 @R8.C1 c2` |
| R8.23 | LIN-05 | WP24's `filled` made undecided (`cell-types.Q42`); 20.66, 34.34, cell 2 | not judged `cell-types.WP24#limits[0]`, question `cell-types.Q42`, attached to C3 of R9 (the cell's typed reading whose row comes last) | `nj cell-types.WP24#limits[0]/cell-types.Q42 @R9.C3 c2` |
| R8.24 | LIN-05 | WP24's `formula` made undecided (`cell-types.Q43`); 20.66, 34.34, cell 2 | not judged `cell-types.WP24#limits[0]`, question `cell-types.Q43`, attached to C3 of R9 | `nj cell-types.WP24#limits[0]/cell-types.Q43 @R9.C3 c2` |
| R8.25 | LIN-10 | WP24's `holds` made undecided (`cell-types.Q44`); 20.66, 34.34, cell 2 | not judged `cell-types.WP24#limits[0]`, question `cell-types.Q44`, attached to C3 of R9 | `nj cell-types.WP24#limits[0]/cell-types.Q44 @R9.C3 c2` |
| R8.26 | LIN-10 | the type that WP24 holds made undecided (`cell-types.Q45`); 20.66, 34.34, cell 2 | not judged `cell-types.WP24#limits[0]`, question `cell-types.Q45`, attached to C3 of R9 | `nj cell-types.WP24#limits[0]/cell-types.Q45 @R9.C3 c2` |
| R8.27 | LIN-01 | the part of column C1 made `cell-types.WP99`, which WD21 does not have; 20.66, 34.34, cell 2 | not judged, `what` null, reason `notInDefinition`, about C1 of R8; no linearity (its reading in air is not known) | `nj -/notInDefinition @R8.C1 c2` |
| R8.28 | LIN-01 | the definition of W1 made `cell-types.WD99`, which the file does not have; C1 = 20.66, cell 2 | not judged, `what` null, reason `notInDefinition`, about C1 of R8 | `nj -/notInDefinition @R8.C1 c2` |
| R8.29 | LIN-10 | a level LV31 added: `linearity`, warning when below 61.51 %, its `cellType` undecided (`cell-types.Q57`); 20.66, 34.34, cell 2 | critical / computedLimit / `cell-types.WP24#limits[0]`, and not judged `cell-types.LV31`, question `cell-types.Q57` (61.499 raises it, under the answers that name CT22) | `critical/computedLimit/cell-types.WP24#limits[0] @R9.C3 c2`; `nj cell-types.LV31/cell-types.Q57 @R9.C3 c2` |
| R8.30 | LIN-10 | the same; 20.72, 34.45, cell 2 | none: 61.517 raises LV31 under no answer | none |
| R8.31 | CELL-17 | LV29's `cellType` made undecided (`cell-types.Q58`); 20.66, 34.34, cell 2 | critical / computedLimit / `cell-types.WP24#limits[0]`, and nothing not judged: the part's own limit judges every cell (open point O8), whatever type LV29 names | `critical/computedLimit/cell-types.WP24#limits[0] @R9.C3 c2` |
| R8.32 | LIN-10 | WP24's `holds` made undecided (`cell-types.Q44`), and a level LV31 added for all types: `linearity`, warning when below 61.51 %; 20.66, 34.34, cell 2 | not judged `cell-types.WP24#limits[0]` and not judged `cell-types.LV31`, both question `cell-types.Q44`: a part that may hold the linearity brings the linearity levels | `nj cell-types.WP24#limits[0]/cell-types.Q44 @R9.C3 c2`; `nj cell-types.LV31/cell-types.Q44 @R9.C3 c2` |
| R8.33 | LIN-10 | the file with one cell type, CT22; a level LV31 added as in R8.29, its `cellType` undecided (`cell-types.Q57`); 20.66, 34.34, cell 2 | critical / computedLimit / `cell-types.WP24#limits[0]`, and nothing not judged: LV31 applies under every answer of its cell type and raises a warning, below the critical limit of the part (decision D37 (b)) | `critical/computedLimit/cell-types.WP24#limits[0] @R9.C3 c2` |
| R8.34 | LIN-10 | a level LV31 added for all types: `linearity`, below 61.51 %, its `level` undecided (`cell-types.Q67`); 20.66, 34.34, cell 2 | critical / computedLimit / `cell-types.WP24#limits[0]`, and not judged `cell-types.LV31`, question `cell-types.Q67`, wouldRaise true: 61.499 raises LV31 at info at least (decision D37 (c)), below the critical limit of the part | `critical/computedLimit/cell-types.WP24#limits[0] @R9.C3 c2`; `nj cell-types.LV31/cell-types.Q67 raise @R9.C3 c2` |
| R8.35 | LIN-10 | a part WP25 added, filled by the diver and shown by no column, with a limit `[0]` warning when below 61.51 %; a level LV31 added: `linearity`, part `cell-types.WP25`, its `cellType` undecided (`cell-types.Q78`), in the file of two types; 20.66, 34.34, cell 2 | critical / computedLimit / `cell-types.WP24#limits[0]`, and not judged `cell-types.WP25#limits[0]`, question `cell-types.Q78`: 61.499 raises the limit of WP25 under the answers that name CT22 or all, and nothing under CT21 (decision D37 (d)); the cell type of a level that names another part's limits is read (review of D37, N4) | `critical/computedLimit/cell-types.WP24#limits[0] @R9.C3 c2`; `nj cell-types.WP25#limits[0]/cell-types.Q78 @R9.C3 c2` |

### R9. A rule between two answers, and a tolerance between two columns

**Requirements:** LIN-13, LIN-20, LIN-21 (the FX CCR tables). The comparison of two values of a row (the FX CCR leak test, PRE-13b) is a requirement of the content (MC): its rows (R9.9 to R9.16) give "MC" in their requirement column, and the tests of M3 run them under a title that names no requirement.

- L127: "The FX CCR tables add a PO2 table, a tolerance (+/- 2 mV, +/- 0.05) instead of a percentage, and a row after calibration. If it is possible to have both in the same field type, let's do it. Otherwise we can have 2 different field types."
- L127: "On the FX CCR tables, a reading outside the printed tolerance is a warning, and a value exactly on the tolerance is inside it."

**Keys:** `CompareRule` (`level`, `first`, `side`, `equalRaises`, `second`), `ToleranceRule` (`level`, `first`, `second`, `distance`, `distanceRaises`, `unit`), `UndecidedRule`; in `ChecklistRow.rules` (first a value of the row, second a value of the file) and in `Worksheet.rules` (two columns of a printed table).

**The rule.**
1. **The pairs.** Two values of one row or of two rows: their numbers in the run. Two values that are both per cell, or two columns of a worksheet: compared cell by cell, the same cell on both sides. One per cell and one not: "not judged", reason `cellsDoNotPair`. A second value of another list: `secondNotInRun`.
2. **A comparison** raises `level` when `first` is below `second` (`side` low) or above it (`side` high), or equal when `equalRaises`.
3. **A tolerance** raises `level` when `|first − second|` is above `distance`, or equal to it when `distanceRaises` (L127: "a value exactly on the tolerance is inside it", which the FX CCR sheet will write as `distanceRaises` false; the rule reads it, never assumes it).
4. **Units.** A tolerance is judged only when its unit is the unit of both answers; otherwise `unitsDiffer` (checklist-format.md, "Accepted today, to decide": "the FX CCR "PO2" table prints no unit and "+/- 0.05" ..., while a tolerance of a sheet always has a unit"). A comparison is judged only when the two answers have the same unit, or both none; otherwise `unitsDiffer`. No unit is ever converted (PLAT-12).
5. **A computed column** enters a rule with its value as shown when it holds the linearity (R8, rule 5); any other computed column makes the rule "not judged", reason `computedJudgementNotDecided` (R8, rule 5a; open point O15).
6. **Missing:** either answer without a number: nothing. Undecided parts: R5; an undecided level, side or edge (`equalRaises`, `distanceRaises`) is judged under every answer (decision D37; R9.15, R9.20 to R9.27). A column whose `holds` is undecided gives its question, never `unitsDiffer` (R9.19); a column that names a part its definition does not have, `notInDefinition` (R9.18).
7. **What is recorded:** 2.4.4 (`comparison`, `answerTolerance`): the number of the second answer stands where a bound or a centre stands, so that the record says what the first was compared with.

**What the FX CCR sheet must write for these rules to apply** (content, MC; no row of M3 can prove it):
- L127 prints the PO2 tolerance "+/- 0.05" without a unit. By rule 4 a tolerance without the unit of its answers gives `unitsDiffer`, never a warning. L37: "PO2 is always in bar, even for people using imperial units." So the FX CCR sheet must write the PO2 table and its tolerance in `bar`.
- L216: "No source tolerates any loss (`docs/step-3/report.md`, 4.8): any drop is a warning. It is not blocking." The leak test is a comparison of two values of a row (R9.9 to R9.16 in shape), written on the FX CCR sheet.
- L217: "both intermediate pressures within 9.5 ± 0.5 bar and stable ("It is prohibited to dive the unit" otherwise)". A tolerance of a value (R2 in shape), with its level from L88, written on the FX CCR sheet.

| # | Requirement | Input (invented) | Expected | Result |
|---|---|---|---|---|
| R9.1 | LIN-21 | W2, cell 1: C5 = 40.0, C6 = 41.5 | none: exactly 1.5 from C5 | none |
| R9.2 | LIN-20 | cell 1: C5 = 40.0, C6 = 41.51 | warning / answersRule / `trial.W2#rules[0]`, answerTolerance, centre 40.0 (scale 1), distance 1.5, distanceRaises false, unit mV, attached to C6 of R9 for cell 1 | `warning/answersRule/trial.W2#rules[0] @R9.C6 c1` |
| R9.3 | LIN-21 | cell 1: C5 = 40.0, C6 = 38.5 | none | none |
| R9.4 | LIN-20 | cell 1: C5 = 40.0, C6 = 38.49 | warning / answersRule / `trial.W2#rules[0]` | `warning/answersRule/trial.W2#rules[0] @R9.C6 c1` |
| R9.5 | LIN-20 | cell 1: C5 = 40.0, C6 = 41.51; cell 2: C5 = 40.0, C6 = 40.2 | one warning, about cell 1 | `warning/answersRule/trial.W2#rules[0] @R9.C6 c1` |
| R9.6 | LIN-13 | the rule's unit made `bar`; cell 1: C5 = 40.0, C6 = 41.51 | not judged `trial.W2#rules[0]`, reason `unitsDiffer`, about cell 1 | `nj trial.W2#rules[0]/unitsDiffer @R9.C6 c1` |
| R9.7 | LIN-13 | C6 empty for cell 1 | none | none |
| R9.8 | LIN-21 | `distanceRaises` made true; C5 = 40.0, C6 = 41.5 | warning / answersRule / `trial.W2#rules[0]`, distanceRaises true | `warning/answersRule/trial.W2#rules[0] @R9.C6 c1` |
| R9.9 | MC | rule R6 `[0]`: V5 = 184.0, V6 = 183.5 | warning / answersRule / `trial.R6#rules[0]`, comparison, side low, number 184.0 (unscaled 1840, scale 1), numberRaises false, unit bar, attached to V6 | `warning/answersRule/trial.R6#rules[0] @R6.V6` |
| R9.10 | MC | V5 = 184.0, V6 = 184 | none | none |
| R9.11 | MC | V5 = 184.0, V6 = 184.5 | none | none |
| R9.12 | MC | `equalRaises` made true; V5 = 184.0, V6 = 184 | warning / answersRule / `trial.R6#rules[0]`, numberRaises true | `warning/answersRule/trial.R6#rules[0] @R6.V6` |
| R9.13 | MC | V5 empty, V6 = 183.5 | none | none |
| R9.14 | MC | the rule's `second` made a value `trial.V9` of another list `trial.L2` of the file; V6 = 183.5 | not judged `trial.R6#rules[0]`, reason `secondNotInRun`, about V6 | `nj trial.R6#rules[0]/secondNotInRun @R6.V6` |
| R9.15 | MC | the rule's `side` undecided (`trial.Q33`); V5 = 184.0, V6 = 183.5 | not judged `trial.R6#rules[0]`, question `trial.Q33`, wouldRaise false | `nj trial.R6#rules[0]/trial.Q33 @R6.V6` |
| R9.16 | MC | V6's unit made `V`; V5 = 184.0, V6 = 183.5 | not judged `trial.R6#rules[0]`, reason `unitsDiffer`, about V6 | `nj trial.R6#rules[0]/unitsDiffer @R6.V6` |
| R9.17 | MC | the rule's `second` made `trial.V1`, a value per cell; V6 = 183.5, and V1 = 45 about cell 1 | not judged `trial.R6#rules[0]`, reason `cellsDoNotPair`, about V6 | `nj trial.R6#rules[0]/cellsDoNotPair @R6.V6` |
| R9.18 | LIN-13 | W1 given a rule `[0]` warning when C3 more than 1.5 mV from C1, and the part of C1 made `cell-types.WP99`; C1 = 20.66, C3 = 34.34, cell 2 | not judged, `what` null, reason `notInDefinition`, about C1 of R8; and not judged `trial.W1#rules[0]`, reason `notInDefinition`, about C3 of R9 | `nj -/notInDefinition @R8.C1 c2`; `nj trial.W1#rules[0]/notInDefinition @R9.C3 c2` |
| R9.19 | LIN-13 | what C5 holds made undecided (`trial.Q47`); cell 1: C5 = 40.0, C6 = 41.51 | not judged, `what` null, question `trial.Q47`, about C5; and not judged `trial.W2#rules[0]`, question `trial.Q47`, about C6 (not `unitsDiffer`) | `nj -/trial.Q47 @R9.C5 c1`; `nj trial.W2#rules[0]/trial.Q47 @R9.C6 c1` |
| R9.20 | MC | the rule's `equalRaises` undecided (`trial.Q51`); V5 = 184.0, V6 = 183.5 | warning / answersRule / `trial.R6#rules[0]`, numberRaises null: below, every answer raises it (decision D36 (1)) | `warning/answersRule/trial.R6#rules[0] @R6.V6` |
| R9.21 | MC | the same; V5 = 184.0, V6 = 184 | not judged `trial.R6#rules[0]`, question `trial.Q51`: two equal answers raise it under one answer only | `nj trial.R6#rules[0]/trial.Q51 @R6.V6` |
| R9.22 | LIN-20 | W2's `distanceRaises` undecided (`trial.Q52`); cell 1: C5 = 40.0, C6 = 41.51 | warning / answersRule / `trial.W2#rules[0]`, distanceRaises null | `warning/answersRule/trial.W2#rules[0] @R9.C6 c1` |
| R9.23 | LIN-21 | the same; C5 = 40.0, C6 = 41.5 | not judged `trial.W2#rules[0]`, question `trial.Q52`: exactly on the tolerance, the answers differ | `nj trial.W2#rules[0]/trial.Q52 @R9.C6 c1` |
| R9.24 | MC | the rule's `side` undecided (`trial.Q68`), `equalRaises` true; V5 = 184.0, V6 = 184 | warning / answersRule / `trial.R6#rules[0]`, comparison, side null, number 184.0, numberRaises true: two equal answers raise it on both sides (decision D37 (b)) | `warning/answersRule/trial.R6#rules[0] @R6.V6` |
| R9.25 | MC | the rule's `level` undecided (`trial.Q69`); V5 = 184.0, V6 = 183.5 | info / answersRule / `trial.R6#rules[0]`, and not judged, question `trial.Q69`, wouldRaise true (decision D37 (c)) | `info/answersRule/trial.R6#rules[0] @R6.V6`; `nj trial.R6#rules[0]/trial.Q69 raise @R6.V6` |
| R9.26 | LIN-20 | W2's `level` undecided (`trial.Q70`); cell 1: C5 = 40.0, C6 = 41.51 | info / answersRule / `trial.W2#rules[0]`, and not judged, question `trial.Q70`, wouldRaise true (decision D37 (c)) | `info/answersRule/trial.W2#rules[0] @R9.C6 c1`; `nj trial.W2#rules[0]/trial.Q70 raise @R9.C6 c1` |
| R9.27 | LIN-21 | the same; C5 = 40.0, C6 = 41.5 | none: exactly on the tolerance, no answer raises it (decision D37 (a)) | none |

### R10. A failed step

**Requirement:** FIELD-35 (and FIELD-04, "failed item: warn and record").

- L86: "A failed step is a warning if the step is optional and a critical warning if it is mandatory, which means every step that is not optional."

**Keys:** `ChecklistRow.tick` (`mandatory`, `optional`, undecided; `none` has no answer state); `cell-types.GR8` (optional) and `cell-types.GR9` (mandatory); the answer's `state`.

**The rule.** An answer whose state is `failed`, on a row with a tick: a warning of level `GR9` when the tick is `mandatory`, `GR8` when it is `optional`, cause `failedStep`, key the general rule, form `none`, about the answer. A tick that is undecided (decision D36 (1); R5): a failed step has a tick, so it is optional or mandatory (a tick `none` has no answer state), and both answers give at least the lower of the levels of `GR8` and `GR9`: that level is recorded, keyed by its general rule (`GR8` when the two are equal), and whether it is the higher one is "not judged" with the question of the tick, keyed by the other general rule. This is case (c) of decision D37 (R5): the entry not judged has `wouldRaise` true. When `GR8` or `GR9` cannot be read (absent, or of another form), "not judged" with the question of the tick, `what` the key of `GR8`; when neither can be read for the same reason, that reason (R10.14). When `GR8` or `GR9` is left open, its three levels are answers (decision D39 (6)): with a decided tick, info is recorded and "is it higher?" waits for the question of the general rule (R10.8, R10.15); with the tick open too, the question of the tick and that of the general rule are both named (R10.13, R10.16; decision 9.40). **The record of a failed step whose tick is open** is the row of the general rule of the lower level, `GR8` or `GR9`, whose own text (its `What` in the cell types file, "level of a failed step that is optional" for `GR8`) may describe an optional step while the answer of the tick may be mandatory: the row means "at least this level", and the frozen copy, by the tick of the row of its answer, shows that the tick was open. A screen (M5, M7) shows it as "at least" its level, and does not present the `What` of that general rule as what the step is (2.4.4). A `passed`, `skipped` or `notAnswered` answer: nothing (whether an unanswered step stops the completion, and that an optional one left unanswered is recorded as skipped, is M7). A failed step and its values are judged separately: a failed step with a value outside its limit gives two warnings. A sub-step with its own tick is a row with a tick. Every value of the run is judged whatever the state of its step, also a skipped one (open point O9).

Two sentences of L86 and one of L93 are about the states, not about a warning, and the rules judge none of them:
- L86: "A step that is not optional cannot be skipped." The screen (M5) and the import (M9) never write `skipped` on such a step; if an input holds one anyway, the rules give nothing for it (R10.4 is about an optional step).
- L86: "An optional step left unanswered when the checklist is completed is recorded as skipped." and L93: "A pre-breathe left unticked appears in the record as skipped: we have no way of knowing if it has been done or not." Both are written by the closing of a run (M7).

| # | Requirement | Input (invented) | Expected | Result |
|---|---|---|---|---|
| R10.1 | FIELD-35 | R1 (mandatory) failed | warning / failedStep / `cell-types.GR9`, form none, about the answer of R1 | `warning/failedStep/cell-types.GR9 @R1` |
| R10.2 | FIELD-35 | R7 (optional) failed | info / failedStep / `cell-types.GR8` | `info/failedStep/cell-types.GR8 @R7` |
| R10.3 | FIELD-35 | R1 passed | none | none |
| R10.4 | FIELD-35 | R7 skipped | none | none |
| R10.5 | FIELD-35 | R1 not answered | none | none |
| R10.6 | FIELD-35 | R7's tick undecided (`trial.Q34`), failed | info / failedStep / `cell-types.GR8` (the lower of GR8 and GR9: every answer gives at least that level), and not judged `cell-types.GR9`, question `trial.Q34`, wouldRaise true (whether it is the higher one; decision D37 (c)) | `info/failedStep/cell-types.GR8 @R7`; `nj cell-types.GR9/trial.Q34 raise @R7` |
| R10.7 | FIELD-35 | the same, GR8 made warning (equal to GR9) | warning / failedStep / `cell-types.GR8`, and nothing not judged: both answers give the same level | `warning/failedStep/cell-types.GR8 @R7` |
| R10.8 | FIELD-35 | GR9 undecided (`cell-types.Q28`); R1 failed | info / failedStep / `cell-types.GR9`: every answer of GR9 is a level, and info is the lowest (decisions D39 (6) and D37 (c)); and not judged `cell-types.GR9`, question `cell-types.Q28`, wouldRaise true | `info/failedStep/cell-types.GR9 @R1`; `nj cell-types.GR9/cell-types.Q28 raise @R1` |
| R10.9 | FIELD-35 | GR9 absent from the file; R1 failed | not judged `cell-types.GR9`, reason `generalRuleMissing` | `nj cell-types.GR9/generalRuleMissing @R1` |
| R10.10 | FIELD-35 | GR9's value made a number; R1 failed | not judged `cell-types.GR9`, reason `generalRuleForm` | `nj cell-types.GR9/generalRuleForm @R1` |
| R10.11 | FIELD-35 | R3 failed, V3 = 6.0 | two warnings: warning / failedStep / `cell-types.GR9` on the answer, and warning / valueLimit / `trial.V3#limits[0]` on the value | `warning/failedStep/cell-types.GR9 @R3`; `warning/valueLimit/trial.V3#limits[0] @R3.V3 B1` |
| R10.12 | FIELD-35 | R7's tick undecided (`trial.Q34`), GR8 made critical (above GR9, a warning); R7 failed | warning / failedStep / `cell-types.GR9`: the lower of the two levels, not the optional one; and not judged `cell-types.GR8`, question `trial.Q34`, wouldRaise true | `warning/failedStep/cell-types.GR9 @R7`; `nj cell-types.GR8/trial.Q34 raise @R7` |
| R10.13 | FIELD-35 | R7's tick undecided (`trial.Q34`), GR9 undecided (`cell-types.Q28`); R7 failed | info / failedStep / `cell-types.GR8`: optional gives GR8 (info), mandatory gives GR9 at one of the three levels, and info is the lowest, the optional rule at equal levels; and not judged `cell-types.GR9`, question `trial.Q34` (decision 9.34), and not judged `cell-types.GR9`, question `cell-types.Q28` (the general rule is named, decision 9.40), both wouldRaise true | `info/failedStep/cell-types.GR8 @R7`; `nj cell-types.GR9/trial.Q34 raise @R7`; `nj cell-types.GR9/cell-types.Q28 raise @R7` |
| R10.14 | FIELD-35 | R7's tick undecided (`trial.Q34`), GR8 and GR9 both absent; R7 failed | not judged `cell-types.GR8`, reason `generalRuleMissing`: under every answer of the tick the level cannot be read, for that one reason | `nj cell-types.GR8/generalRuleMissing @R7` |
| R10.15 | FIELD-35 | GR8 undecided (`cell-types.Q73`); R7 (optional) failed | info / failedStep / `cell-types.GR8`, and not judged `cell-types.GR8`, question `cell-types.Q73`, wouldRaise true (decisions D39 (6) and D37 (c)) | `info/failedStep/cell-types.GR8 @R7`; `nj cell-types.GR8/cell-types.Q73 raise @R7` |
| R10.16 | FIELD-35 | R7's tick undecided (`trial.Q34`), GR8 undecided (`cell-types.Q73`); R7 failed | info / failedStep / `cell-types.GR8`: optional gives GR8 at one of the three levels, mandatory gives GR9 (a warning), and info is the lowest; and not judged `cell-types.GR9`, question `trial.Q34`, and not judged `cell-types.GR8`, question `cell-types.Q73`, both wouldRaise true (decisions 9.34 and 9.40) | `info/failedStep/cell-types.GR8 @R7`; `nj cell-types.GR9/trial.Q34 raise @R7`; `nj cell-types.GR8/cell-types.Q73 raise @R7` |

### R11. Durations

**Requirements:** FIELD-10, FIELD-57, FIELD-58 (and FIELD-41, FIELD-09 and FIELD-45 of M6, which the timers prove).

- L91: "When neither the checklist nor the manufacturer's manual gives a duration for the negative or the positive check, the default is 60 seconds for the negative check, as a maximum, and 3 minutes for the positive check. Where a duration is a maximum, the possibility to keep going is not offered."
- L103: "It applies everywhere, also to durations. When a duration is a maximum, there is no general rule for which one is the conservative one: it can depend on the actual value, so it is decided case by case."
- L92: "The time a test was really held is recorded. A timed test stopped before its duration is recorded and is a warning; this includes the pre-breathe. For the positive and negative checks, if the time defined by the checklist is not reached, it is a critical warning."

**Keys:** `ChecklistRow.durations` (`TimedDuration`: `number`, `unit`, `kind`, `keepGoing`, `forRole`; `DefaultDuration`: `keepGoing`, `forRole`; `UndecidedDuration`), `ChecklistRow.roles`; the general rule whose `defaultFor` is the role (`value` a number in `s` or `min`, `kind`).

**The rule** (`resolveDuration(row, role, cellTypes)`; no warning):
1. **Which duration.** The role asked is a role of the row: asked for a role that the row does not have, no duration (R11.20); when a role of the row is undecided, the role asked may be the row's: its one duration given without `for` is returned whatever the answer (R11.25), and a default gives the question of the role (R11.26); never the duration or the default of another role. A row with one duration and no `for`: that one. A row with several: the one whose `forRole` is the role asked. **None, on a row whose role is the negative or the positive check, and asked for that role:** the general rule of that role, as for `default` (rule 3), because L91 gives the default "When neither the checklist nor the manufacturer's manual gives a duration for the negative or the positive check"; the file says nothing of "keep going" then, so it is not offered on a maximum (L91) and "not given" otherwise, never a default; a file without that general rule, `generalRuleMissing` (R11.21). Asked for no role: only a single duration without `for`; none otherwise.
2. **A `TimedDuration`:** its number and unit as the file gives them (no conversion: 2.7), its kind, and "keep going" offered when `keepGoing` is true **and** the kind is not `maximum` (the decoder refuses a maximum that keeps going; the function never offers it on a maximum either).
3. **A `DefaultDuration`:** the general rule whose `defaultFor` is the role of the row (for a row with several roles, its `forRole`); its number and unit, its `kind`; "keep going" from the row's `keepGoing`, never on a maximum. Where it came from: the identifier of that general rule.
4. **Not decided:** an undecided duration, number, unit or kind, a row role that is undecided, or the general rule's value or kind undecided: the question. No general rule for the role: `generalRuleMissing`; its value not a number above zero in `s` or `min`: `generalRuleForm`. **Only "keep going" undecided:** the number, the unit and the kind are returned as the file gives them, with "keep going" `notDecided` and its question (R11.22, R11.24): L91 says the application "shows the duration of the test", and decision D36 confirms it ("a decided duration is shown even when only its "keep going" is open"). On a maximum, "keep going" is not offered whatever the answer (R11.23).
5. **The most conservative of two durations** (L103) is decided on the sheet, which writes one duration per role; the function never compares two durations.
6. **A timed test stopped before its duration** (FIELD-57, FIELD-58; decision D39 (1): "A timed test is "stopped before its duration" only when a time held is recorded for it and that time is below the duration that the checklist gives the row, whatever the kind of that duration (a minimum, or a maximum such as the 60 seconds of the Sidewinder negative check) and also when the duration is the default of a general rule."; (2): "One warning for one test: a positive or a negative check takes the level of its own general rule (critical) in place of the level of the other timed tests (warning), not beside it."). A step whose answer holds a time held (`held`) gives **one** warning, cause `timedTestStopped`, key the general rule of its level, form `none`, about the answer, when the time held is below a duration of one of its roles, resolved as above (rules 1 to 4), whatever its kind: the level of `GR11` when that role is `negativeCheck` or `positiveCheck`, of `GR10` otherwise (the pre-breathe, a row with no role). Exact: the time held in microseconds against the number of the file in its unit (`reachedBy`). No time held: nothing (the timer is offered, not imposed: L91, "offers a button to run a timer if the user wants to"; R11.16). A time held equal to the duration has reached it (R11.14, R11.27); longer, nothing from this rule (R11.29, R11.30). A duration that the sheet left open: "not judged", with its question, `what` the key of the general rule the warning would have had (R11.35, R11.40); no time held, nothing (R11.36). A role that the sheet left open: decision D37, its answers being the roles of the format that the row does not already have, `preBreathe` first (R11.34: the pre-breathe gives `GR10`, a check `GR11`, the lower is recorded, and "is it higher?" waits for the question of the role); the real `sidewinder.R46` is that case (`shipped_files_run_test.dart`). A row with several roles and one time held (R11.41): the highest level among the roles whose duration it does not reach, one warning. `GR10` or `GR11` left open: three answers (R11.37, R11.39); absent: `generalRuleMissing` (R11.38). The state of the step does not matter (R11.33, R11.42): a time held is judged whatever the answer, as every value is (open point O9); a failed check with a short time held gives two warnings, the failed step and the time, two things judged.

| # | Requirement | Input (invented) | Expected | Result |
|---|---|---|---|---|
| R11.1 | FIELD-10 | R10 (negative check), `default, keep going no` | 47 s, maximum, keep going not offered, from `cell-types.GR21` | `47 s maximum notOffered cell-types.GR21` |
| R11.2 | FIELD-10 | R11 (positive check), `default, keep going yes` | 4 min, minimum, keep going offered, from `cell-types.GR22` | `4 min minimum offered cell-types.GR22` |
| R11.3 | FIELD-10 | R10's general rule GR21's kind made minimum, row `keep going yes` | 47 s, minimum, keep going offered | `47 s minimum offered cell-types.GR21` |
| R11.4 | FIELD-10 | a row with `13 s, minimum, keep going yes` | 13 s, minimum, offered, from the row | `13 s minimum offered row` |
| R11.5 | FIELD-10 | a row with `13 s, maximum, keep going no` | 13 s, maximum, not offered | `13 s maximum notOffered row` |
| R11.6 | FIELD-10 | the general rule of `positiveCheck` absent; R11 default | not decided, reason `generalRuleMissing` | `not decided generalRuleMissing` |
| R11.7 | FIELD-10 | GR22's value undecided (`cell-types.Q29`); R11 default | not decided, question `cell-types.Q29` | `not decided cell-types.Q29` |
| R11.8 | FIELD-10 | GR21's kind undecided (`cell-types.Q30`); R10 default | not decided, question `cell-types.Q30` | `not decided cell-types.Q30` |
| R11.9 | FIELD-10 | a row whose duration is undecided (`trial.Q35`) | not decided, question `trial.Q35` | `not decided trial.Q35` |
| R11.10 | FIELD-10 | a row with roles negative and positive, `default, keep going no, for negative check` and `13 s, minimum, keep going yes, for positive check`; asked for the positive check | 13 s, minimum, offered | `13 s minimum offered row` |
| R11.11 | FIELD-10 | the same, asked for the negative check | 47 s, maximum, not offered, from `cell-types.GR21` | `47 s maximum notOffered cell-types.GR21` |
| R11.12 | FIELD-10 | GR22's value made `4` without unit | not decided, reason `generalRuleForm` | `not decided generalRuleForm` |
| R11.17 | FIELD-10 | R10 (role negative check) with no duration; asked for the negative check | 47 s, maximum, keep going not offered, from `cell-types.GR21` | `47 s maximum notOffered cell-types.GR21` |
| R11.18 | FIELD-10 | R11 (role positive check) with no duration; asked for the positive check | 4 min, minimum, keep going not given, from `cell-types.GR22` | `4 min minimum notGiven cell-types.GR22` |
| R11.19 | FIELD-10 | R10 with `default, keep going yes` (GR21 stays a maximum) | 47 s, maximum, keep going not offered, from `cell-types.GR21`: never offered on a maximum (L91) | `47 s maximum notOffered cell-types.GR21` |
| R11.20 | FIELD-10 | R10 (role negative check), asked for the positive check | no duration: the role asked is not a role of the row, and the general rule of another role is never given | `none` |
| R11.21 | FIELD-10 | R10 with no duration, the general rule of `negativeCheck` (GR21) absent; asked for the negative check | not decided, reason `generalRuleMissing` | `not decided generalRuleMissing` |
| R11.22 | FIELD-10 | a row with `13 s, minimum`, keep going undecided (`trial.Q48`) | 13 s, minimum, keep going not decided (question `trial.Q48`), from the row: the number, the unit and the kind are returned | `13 s minimum notDecided(trial.Q48) row` |
| R11.23 | FIELD-10 | a row with `13 s, maximum`, keep going undecided (`trial.Q48`) | 13 s, maximum, keep going not offered: never offered on a maximum (L91), whatever the answer | `13 s maximum notOffered row` |
| R11.24 | FIELD-10 | R11 with `default`, keep going undecided (`trial.Q49`) | 4 min, minimum, keep going not decided (question `trial.Q49`), from `cell-types.GR22` | `4 min minimum notDecided(trial.Q49) cell-types.GR22` |
| R11.25 | FIELD-10 | a row whose one role is undecided (`trial.Q50`), with `13 s, minimum, keep going yes`; asked for the positive check | 13 s, minimum, offered, from the row: the role asked may be the row's, and the row's one duration given without a role is its duration whatever the answer | `13 s minimum offered row` |
| R11.26 | FIELD-10 | the same row with `default, keep going yes`; asked for the positive check | not decided, question `trial.Q50`: a default needs the role | `not decided trial.Q50` |

The next rows are results of `judgeRun` (rule 6): a timed test stopped before its duration (FIELD-57, FIELD-58; decision D39 (1) and (2)). The time held itself is recorded by the timers of M6 (FIELD-45).

| # | Requirement | Input (invented) | Expected | Result |
|---|---|---|---|---|
| R11.13 | FIELD-58 | R11 (positive check, default 4 min minimum) passed, held 3 min 59 s | warning / timedTestStopped / `cell-types.GR11` (the level of GR11 in F), form none, about the answer of R11 | `warning/timedTestStopped/cell-types.GR11 @R11` |
| R11.14 | FIELD-58 | R11 passed, held 4 min | none: a time held equal to the duration has reached it | none |
| R11.15 | FIELD-58 | R10 (negative check, default 47 s maximum) passed, held 29 s | warning / timedTestStopped / `cell-types.GR11`: the duration is a maximum, and it is not reached (decision D39 (1)) | `warning/timedTestStopped/cell-types.GR11 @R10` |
| R11.16 | FIELD-57 | R11 passed, no time held | none: the timer is offered, not imposed (decision D39 (1)) | none |
| R11.27 | FIELD-58 | R10 passed, held 47 s | none: held exactly its duration | none |
| R11.28 | FIELD-58 | R10 passed, held 46.999 s | warning / timedTestStopped / `cell-types.GR11`: compared exactly | `warning/timedTestStopped/cell-types.GR11 @R10` |
| R11.29 | FIELD-58 | R10 passed, held 50 s | none: longer than its duration, it was not stopped before it | none |
| R11.30 | FIELD-58 | R11 passed, held 6 min | none | none |
| R11.31 | FIELD-57 | a row R12 with no role and `13 s, minimum, keep going yes`, passed, held 12 s | info / timedTestStopped / `cell-types.GR10` (the level of GR10 in F): a timed test that is neither check | `info/timedTestStopped/cell-types.GR10 @R12` |
| R11.32 | FIELD-57 | the row R12 with the role `preBreathe`, its tick optional, `13 s, minimum`, passed, held 12 s | info / timedTestStopped / `cell-types.GR10`: the pre-breathe takes the level of the other timed tests | `info/timedTestStopped/cell-types.GR10 @R12` |
| R11.33 | FIELD-58 | R11 failed, held 3 min | two warnings: warning / failedStep / `cell-types.GR9` and warning / timedTestStopped / `cell-types.GR11`: a failed step and its time held are judged apart, as a failed step and its values | `warning/failedStep/cell-types.GR9 @R11`; `warning/timedTestStopped/cell-types.GR11 @R11` |
| R11.34 | FIELD-58 | the row R12 with its one role undecided (`trial.Q50`), `13 s, minimum`, passed, held 12 s | info / timedTestStopped / `cell-types.GR10`: a pre-breathe gives GR10 (info), a negative or positive check GR11 (a warning), and the lower is recorded (decision D37 (c)); and not judged `cell-types.GR11`, question `trial.Q50`, wouldRaise true | `info/timedTestStopped/cell-types.GR10 @R12`; `nj cell-types.GR11/trial.Q50 raise @R12` |
| R11.35 | FIELD-58 | the row R12 with the role `negativeCheck` and its duration undecided (`trial.Q35`), passed, held 5 s | not judged `cell-types.GR11`, question `trial.Q35`: the duration it would be compared with is not decided | `nj cell-types.GR11/trial.Q35 @R12` |
| R11.36 | FIELD-58 | the same row, passed, no time held | none | none |
| R11.37 | FIELD-58 | GR11 undecided (`cell-types.Q74`); R10 passed, held 29 s | info / timedTestStopped / `cell-types.GR11`, and not judged `cell-types.GR11`, question `cell-types.Q74`, wouldRaise true (decisions D39 (6) and D37 (c)) | `info/timedTestStopped/cell-types.GR11 @R10`; `nj cell-types.GR11/cell-types.Q74 raise @R10` |
| R11.38 | FIELD-58 | GR11 absent from the file; R10 passed, held 29 s | not judged `cell-types.GR11`, reason `generalRuleMissing` | `nj cell-types.GR11/generalRuleMissing @R10` |
| R11.39 | FIELD-57 | GR10 undecided (`cell-types.Q75`); the row R12 with its one role undecided (`trial.Q50`), `13 s, minimum`, passed, held 12 s | info / timedTestStopped / `cell-types.GR10`; not judged `cell-types.GR11`, question `trial.Q50`, and not judged `cell-types.GR10`, question `cell-types.Q75`, both wouldRaise true (decisions 9.34 and 9.40) | `info/timedTestStopped/cell-types.GR10 @R12`; `nj cell-types.GR11/trial.Q50 raise @R12`; `nj cell-types.GR10/cell-types.Q75 raise @R12` |
| R11.40 | FIELD-58 | GR21's kind undecided (`cell-types.Q30`); R10 passed, held 29 s | not judged `cell-types.GR11`, question `cell-types.Q30`: the default duration of the role is not decided | `nj cell-types.GR11/cell-types.Q30 @R10` |
| R11.41 | FIELD-58 | a row R12 with the roles negative and positive, `default, keep going no, for negative check` and `13 s, minimum, keep going yes, for positive check`; passed, held 20 s | one warning / timedTestStopped / `cell-types.GR11`: 20 s does not reach the 47 s of the negative check, and reaches the 13 s of the positive one | `warning/timedTestStopped/cell-types.GR11 @R12` |
| R11.42 | FIELD-58 | R11 skipped, held 1 min | warning / timedTestStopped / `cell-types.GR11`: a time held is judged whatever the state of the step | `warning/timedTestStopped/cell-types.GR11 @R11` |

### R12. A limit to confirm and a value to record

**Requirement:** FIELD-23.

- L102: "**A limit to confirm and a value to record:** when a step has a limit to confirm and a value to record (the Sidewinder battery voltage, the Symbios \"GF O2 Sensor\" cell with its \">2.6v\"), ticking is mandatory and writing the value is optional."

**Keys:** `ChecklistRow.tick` (`mandatory`), `RowValue.required` (`false`), the value's limits.

**The rule.** The file says it (tick mandatory, value not required); the rules judge the value when it is written, with R1, and give nothing when it is not (decision D38 (C)). The tick is judged by R10: a failed step is the warning that the diver did not confirm the limit. Nothing else: an empty optional value never raises a warning, and a passed step with an empty value is not a failure.

| # | Requirement | Input (invented) | Expected | Result |
|---|---|---|---|---|
| R12.1 | FIELD-23 | R3 passed, V3 empty | none | none |
| R12.2 | FIELD-23 | R3 passed, V3 = 6.3 | warning / valueLimit / `trial.V3#limits[0]` | `warning/valueLimit/trial.V3#limits[0] @R3.V3 B1` |
| R12.3 | FIELD-23 | R3 passed, V3 = 6.4 | none | none |
| R12.4 | FIELD-23 | R3 failed, V3 empty | warning / failedStep / `cell-types.GR9` | `warning/failedStep/cell-types.GR9 @R3` |
| R12.5 | FIELD-23 | R3 failed, V3 = 6.3 | two warnings, as R10.11 | `warning/failedStep/cell-types.GR9 @R3`; `warning/valueLimit/trial.V3#limits[0] @R3.V3 B1` |
| R12.6 | FIELD-23 | R3 not answered, V3 = 6.3 | warning / valueLimit / `trial.V3#limits[0]` | `warning/valueLimit/trial.V3#limits[0] @R3.V3 B1` |

## 4. Requirements of M3 that are not a judgement

What M3 can prove of each in `lib/rules` or in the files, and what is left to which milestone. No rule is stretched to cover them. **PLAT-12, LIN-09 and LIN-14 are each one test of `test/rules/statements_test.dart`**, naming its requirement beside its sentence: no row of section 3 names them. The others of this table are named by rows of section 3; FIELD-06 is named by no test of `lib/rules` (see its line).

| ID | Sentence | What M3 proves | Left to |
|---|---|---|---|
| PLAT-12 | L37: "PO2 is always in bar, even for people using imperial units." | The rules take no Metric or Imperial setting as input (2.2) and convert no unit: a value in bar is judged against a limit in bar, and a limit or a rule in another unit than its value is `unitsDiffer` (R1, R9.16). The test: a PO2 value in bar against a bound in bar, with no setting anywhere in the input. | M4 (the setting), M5 (bar shown in Imperial) |
| FIELD-04 | L87, R1 | Out of range and failed items give warnings (R1 to R10) with every field that a record needs (R1.13); the output has nothing that blocks. The closing records them (2.8; `test/data/repositories/run_closer_test.dart`). | M7: the screens that close a run |
| FIELD-05 | L89 | The three levels are the three of `WarningLevel`; R3 orders them. | M5: the colours |
| FIELD-06 | L89: "A critical warning is recorded but does not prevent the checklist from finishing." | `judgeRun` returns its warnings and nothing that stops a run; it has no "block" in its output. Stage 4: a run with critical warnings is completed through `RunCloser` on a file database, its critical warnings recorded and its hash matching (`test/data/repositories/run_closer_test.dart`, which names FIELD-06). | M7: the final confirmation that says so |
| LIN-01 | L109 | The computation runs per cell for any number of cells (R8.14); the worksheet definition and its parts are in the cell types file. | M6: the field type on screen, filled over several steps (LIN-06) |
| LIN-02, LIN-04 | L113, L115 | The parts filled by the diver are inputs of the formula (R8.8, R8.9); the shipped WP1 and WP3 are filled by the diver and hold the millivolts in air and in oxygen (section 5). | M6 |
| LIN-09 | L123: "The cells are entered in the order of the dive computer." | The rules pair readings by cell, never by position (R8.15), and order their output by position. | M5: the order of the blanks |
| LIN-13 | L127 | The rules of a printed table (R9) judge a tolerance between two columns, in the same worksheet type as the linearity (`printedTable`, checklist-format.md). A tolerance printed without a unit is never judged (`unitsDiffer`): the FX CCR sheet must write the PO2 tolerance in bar (R9, "What the FX CCR sheet must write"). | MC: the FX CCR sheet; M6: the table on screen |
| LIN-14 | L127: "the application does not ask for the oxygen purity and does not adjust, the diver needs to know that." | The input of the rules has no purity (2.2), and the computation uses only the readings and the numbers of the file (R8, rule 9): a test compares the result with the formula of the file, exactly. | M6: the warning text (LIN-15) |
| CELL-07a | L139: "The rules live in the **cell type**." | The levels are read from the cell types file, per cell type (R4). | M4: the editor (CELL-07b) |
| CELL-07c | L139 to L142 | The quantities of the format are the three factors (age from installation and from manufacture, millivolts in air and in oxygen, linearity); a type without a level of a quantity is not judged on it (R4.2), except the part's own linearity limit (open point O8). | M4 |
| CELL-10 | L145 | The age from installation counts from the installation date (R7); the shipped LV1 is of quantity `ageFromInstallation` (section 5). The bag: no quantity and no rule exist for it ("we cannot make a rule out of it"). | none |

## 5. The test of the shipped values

Written by stage 4, not by stages 2 and 3. `test/rules/shipped_levels_test.dart` (`docs/step-7/gates.md`, M3) decodes the generated `assets/checklists/cell-types.json` as shipped (`decodeCellTypesFileText`) and asserts each shipped value against the sentence of REQUIREMENTS.md that gives it. Each level, each part of the worksheet definition and each general rule is claimed by exactly one group of the test, which fails otherwise; a pattern of the test holds no number of its own (a digit after a letter, as in "O2", is a name); and a `requirements` source of the value must name the sentence (its reference holds the whole quote). The general rule of the offer to redo the positive check (`GR3`, L169: "The offer appears after 6 hours by default") is asserted too, under a title that names no requirement. **The number is read from the quoted sentence of REQUIREMENTS.md at test time, never from the sheet** (handoff, "Before M3 records its first warning": "nothing mechanical ties the two today"): the test reads `REQUIREMENTS.md`, finds the quoted sentence whole (it fails if the sentence is not there), takes the number out of it with a pattern written for that sentence, and compares it with the file. The test finds a level by its place, not by its identifier: the cell type of kind `galvanic` or `solidState` (the one place where a test reads the kind), and the quantity. It names, beside each sentence, the requirement it proves.

| Requirement | Sentence (exact quote) | Asserted on the shipped file |
|---|---|---|
| CELL-11b | L146: "The limit is 12 months from the date of installation by default" | one level of the galvanic type, `ageFromInstallation`: a bound, side high, number and unit from the sentence |
| CELL-11a | L146: "A cell past its age limit is a warning." | that level's level is `warning`; `numberRaises` true, from L179: "then a warning (orange) at the limit" and L179: "It applies to the three age limits (installation, manufacture, solid state)." (quoted beside it, its requirement number left to M4; open point O13, settled by L179 and A16 (d)) |
| CELL-10 | L145: "The date of installation drives the end of life" | the quantity of that level is the age from installation |
| CELL-12 | L147: "Age from the date of manufacture: a second warning at 18 months from the date of manufacture." | one level of the galvanic type, `ageFromManufacture`, warning, side high, `numberRaises` true (L179, as for CELL-11a), the number and unit of the sentence |
| CELL-23 | L135: "When the date has no day, the limit counts from the 28 of that month." | `cell-types.GR6` is the number of the sentence, without unit |
| CELL-13 | L148: "mV in air: below 10 mV is an info, below 9.5 mV is a warning and below 9 mV is a critical warning." | exactly three levels of the galvanic type in air, each a bound low with `numberRaises` false ("below"), with the levels and numbers of the sentence |
| CELL-14 | L148: "The cell type has no upper limit in air." | no level of the galvanic type in air has a high side or a tolerance |
| CELL-15 | L148: "Some makers publish ranges that start below 9 mV (Analytical Industries 8.5 to 14 mV, Dive Rite 8 to 14 mV), so a cell inside those ranges can be critical" | `judgeRun` with the shipped file, a galvanic cell, a reading in air at the lower end of each range of the sentence: critical |
| CELL-16a | L149: "mV in O2: we don't want to dive with cells below 35 mV. This is a critical warning." | one level of the galvanic type in oxygen, critical, bound low, `numberRaises` false, the number of the sentence |
| CELL-16b | L149: "The cell type has no upper limit in O2." | no level of the galvanic type in oxygen has a high side or a tolerance |
| CELL-17, LIN-10 | L150: "Linearity: below 75% is a critical warning."; L124: "I wouldn't dive with a number below 75%: it is a critical warning." | a linearity level applies to the galvanic type; its limit (the part it names) is critical, bound low, `numberRaises` false, the number of the sentence in % |
| LIN-11 | L124: "There is no warning level above 75% and no rule for a result above 100%" | no other limit on the linearity of either type, and none with a high side |
| LIN-03 | L114: "Divide that number by 0.21." | the part filled by the application whose dividend is the part of the millivolts in air divides by the number of the sentence |
| LIN-05 | L116: "Divide the actual millivolts by the theoretical value." | the linearity part divides the part of the millivolts in oxygen by that part |
| LIN-02, LIN-04 | L113: "Note the millivolts of the O2 sensor in the air."; L115: "When doing the O2 flush, note the millivolts." | the two parts filled by the diver hold `cellMillivoltsInAir` and `cellMillivoltsInOxygen` |
| LIN-18, LIN-19 | L121: "The coefficient is shown as a percentage with 2 decimals (more is useless)."; L124: "That value is cut, not rounded: 74.996 is shown as 74.99 and raises the critical warning." | the linearity part is shown with the decimals of the sentence, `cut`; `judgeRun` with the shipped file, a galvanic cell with readings that give exactly 74.996 % (a fixture: in air 21, in oxygen 74.996, chosen from the sentence's own number and the divisor of L114), gives the value shown 74.99 and a critical warning |
| CELL-18, CELL-27 | L151: "we start with a 5 year limit, counted from the date of installation. A solid state sensor past its limit is a warning." | one level of the solid state type, `ageFromInstallation`, warning, side high, `numberRaises` true (L179, as for CELL-11a), the number and unit of the sentence |
| CELL-30 | L151: "So my own millivolt levels for galvanic cells, which come from no model's documentation, do not apply to a solid state sensor" | no level of quantity `millivoltsInAir` or `millivoltsInOxygen` names the solid state type or `all` |
| CELL-32 | L151: "the age limit and the 75% linearity limit always apply." | for the solid state type: an `ageFromInstallation` level, and a linearity level (naming it or `all`) whose limit is that of CELL-17 |
| FIELD-10 | L91: "the default is 60 seconds for the negative check, as a maximum, and 3 minutes for the positive check." | the general rule of `negativeCheck`: the number and unit of the sentence, kind `maximum`; of `positiveCheck`: the number and unit of the sentence, kind not `maximum` (default P30: "since it is not a maximum") |
| FIELD-35 | L86: "A failed step is a warning if the step is optional and a critical warning if it is mandatory" | `cell-types.GR8` is `warning`, `cell-types.GR9` is `critical` |
| FIELD-57 | L92: "A timed test stopped before its duration is recorded and is a warning; this includes the pre-breathe." | `cell-types.GR10` is the level of the sentence (`warning`), with a source naming it |
| FIELD-58 | L92: "For the positive and negative checks, if the time defined by the checklist is not reached, it is a critical warning." | `cell-types.GR11` is the level of the sentence (`critical`) |
| CELL-33 | L135: "A cell without an installation date gets a warning that says so. It is an info (blue): if the cell is too old, the linearity check will show it." | `cell-types.GR12` is the level of the sentence (`info`) |
| CELL-34 | L151: "When a solid state sensor reads 0 mV in air, it is a critical warning: the potential causes are multiple (lack of power, faulty wiring, sensor failure, reversed polarity, etc.) but are all life threatening." | `cell-types.GR13` is the level of the sentence (`critical`) |

The general rules of M4 (`GR4`, `GR5`, `GR7`) are asserted in the same test against their sentences (L179, L135), under titles that name no requirement; M4 names CHK-43, CHK-44 and CELL-26 in its own test.

## 6. The mechanical checks of gate 2

Plan, gate 2: "a lint that forbids numeric literals in the folder that holds the rules; a test that changes one value in a data file and expects the warning to move with it; a test that asserts each shipped value against the requirement that gives it."

1. **The lint** (stage 4, a step of `tools/check.sh`): `tools/lint/no_numeric_literals.py lib/rules`, with its tests `tools/lint/tests/`. It reads the Dart code without its comments and refuses a number of the code (`75`, `7_5`, `0x4B`, `.75`, `7.5e1`, also inside an interpolation) and a text that is a number and nothing else (`'75'`, which `ExactDecimal.parse` would read). Its exceptions are the list `ALLOWED` of the script, each with its file, its whole line, its literal and its reason; an exception that no line holds any more fails, and so does a folder with no Dart file. It was tried against a copy with `75` added to `lib/rules/computed.dart`: `tools/check.sh` failed at its step.
   **The numbers in disguise** (closing review S4), refused too: a text whose escapes give a number (`'0x4B'`, `'\x37\x35'`); a name of `DateTime` or `Duration` that the list `ALLOWED_NAMES` of the script does not give (today `DateTime.monthsPerYear`, `DateTime.january`, `Duration.microsecondsPerSecond`, `Duration.microsecondsPerMinute`, each with its reason); the index of an enum value written by its name (`WarningLevel.critical.index`) and the number of values of an enum (the order of the output now compares two `WarningCause` values, not their indexes); a public constant whose value holds a number, declared in a folder that `lib/rules` may import (`IMPORTABLE`: `lib/core/numbers`, `lib/core/dates`, `lib/data/format`, the folders that `test/rules/pure_rules_test.dart` allows), that the list `ALLOWED_CONSTANTS` does not give (today `ExactDecimal.zero`, `CalendarDate.minimum`, `CalendarDate.maximum`, each with its reason); and an import of a file of the application outside those folders. An allowed name or constant that the code no longer uses fails. `DateTime.daysPerWeek * DateTime.daysPerWeek` and `WarningLevel.critical.index` added to `lib/rules/limits.dart` each make `tools/check.sh` fail at this step. **Still out of its reach**, left to the reviewers and to the test of point 2: the length of a text (`'aaaaaaaaaaaa'.length`), digits inside a longer text cut out by the code (`'75%'.split('%').first`), the code of a character (`'K'.codeUnits.first`), and arithmetic on allowed names (`DateTime.monthsPerYear * DateTime.monthsPerYear`).
2. **`test/rules/data_drives_warning_test.dart`**: takes the shipped cell types file as decoded and, for each of its levels, general rules, limits of a part and numbers of a formula, changes one number (or level, or kind) **in a copy in memory** (never the generated file), by one unit of its last decimal place (one day, month or level for a date or a level), in both directions, and expects the judgement of values placed just on each side of the old and of the new number to move with it; each level and each limit of a part is also changed into every other level, into the other side, and into the other answer of whether its number itself raises it, and the warning must take the level, the side and the edge of the copy, a value exactly on the number following the edge (closing review S1: a constant level, a constant side or a constant edge for the linearity, the millivolts or the age, made in a copy of `lib/rules`, each fails this test): a millivolt level judged alone on a reading of the invented model "trial"; an age level and the time before it (`GR4`), its level (`GR5`) and the day of a month without day (`GR6`) with `judgeCellAge`; the limit of the linearity, the divisor of the theoretical value and the decimals of the linearity; the level of a missing manufacture date (`GR7`); the levels of a failed step (`GR8`, `GR9`); the levels of a timed test stopped before its duration (`GR10` on an invented row with no role, `GR11` on the invented negative check with the default duration of the file), of a missing installation date (`GR12`, with `judgeCellAge`) and of a solid state sensor that reads zero in air (`GR13`); the number and the kind of the two default durations with `resolveDuration`. Each case first asserts the result with the file as shipped. A level or a rule with no probe fails; `GR3`, which no function of `lib/rules` reads (milestone M7 reads it), is listed with that reason, and the test holds that no file of `lib/rules` names it and that changing it changes nothing. A level that the sheet leaves undecided (`LV8`) is asserted as "not judged" with its question.
3. **`test/rules/shipped_levels_test.dart`**: section 5.

## 7. Open points

Each is a place where a sentence can be read two ways, or says nothing. What the code does meanwhile is said, and named as "not judged" or as "the reading that warns more".

| | The point | Reading 1 | Reading 2 | What the code does meanwhile |
|---|---|---|---|---|
| O1 | The linearity from the theoretical value as shown or exact. L116: "Divide the actual millivolts by the theoretical value." The draft leaves the display of the theoretical value open (Q3 of the sheet). | The exact theoretical value enters; one cut at the end (plan, "Numbers": "the two readings are stored"; `ExactDecimal.divideCut`: "multiply first, then divide once"). | The theoretical value as shown enters, as on paper. | Reading 1. For a low limit of the linearity it is the reading that warns at least as much as a theoretical value shown cut: a cut divisor is never above the exact one, so the quotient from it is never below the exact quotient. With a theoretical value shown rounded, which of the two warns more depends on the readings (F19). The draft's linearity limit is low (WP4). |
| O2 | The missing manufacture date of a solid state sensor (Q4 of the sheet). L135: "When a cell has no manufacture date, the warning from the manufacture date cannot be shown: a warning tells the user that the cell is missing its manufacture date". | Every cell ("a cell"). | Only a cell whose type has a warning from its manufacture date (L147 is under "Galvanic cells"). | Reading 1, which warns more (an info in the draft). |
| O3 | A millivolt limit of a checklist that comes from neither the form nor the manual (a source `requirements`, `arnaud`, `proposed` or `user`), for a solid state sensor. L151: "a millivolt range printed by the model's checklist or manual does". | It applies: the format gives no cell type on a limit of a value. | It does not apply to a solid state sensor, as Arnaud's own levels do not. | **Open, a question for Arnaud, not asked yet**: no sheet has such a limit today; it waits until a sheet of a model with solid state sensors (the Symbios) writes one (decision D20: few questions). Meanwhile the code applies it, reading 1, which warns more. |
| O4 | `shown: rounded`. No sentence gives a rounding mode (half up, half even). | | | "Not judged", `roundingNotDefined`, for a limit or a rule that needs it. No part of the draft is rounded. Question F19 of the general list covers the computed values other than the linearity. |
| O5 | A cell without installation date (cells created on demand for a past checklist; L170). | No warning. | An info, as for the manufacture date. | **Settled** by Arnaud's answer to J2, now REQUIREMENTS.md L135: "A cell without an installation date gets a warning that says so. It is an info (blue): if the cell is too old, the linearity check will show it." (CELL-33). The level is `GR12` of the sheet; R7, rule 7; decision D39 (4). |
| O6 | A row or a value whose hardware is undecided. L90: "**Optional or configuration-dependent items:** some items only apply when the unit is equipped with specific hardware (the `**` and square brackets of the rEvo checklist). We need to be able to represent them." | Shown and judged. | Not shown, so not judged. | **Decided, an engineering point (decision D20)**: its values are judged with their limits (R6.6), so that no value typed by the diver goes unjudged while the sheet is open; a limit whose own hardware is undecided follows R5. What the screen shows is presentation (F9), not a question for Arnaud. |
| O7 | A timed test held for less than its duration (`AnswerRow.held`). | No warning. | A warning. | **Settled** by Arnaud's answer to J1, now REQUIREMENTS.md L92: "A timed test stopped before its duration is recorded and is a warning; this includes the pre-breathe. For the positive and negative checks, if the time defined by the checklist is not reached, it is a critical warning." (FIELD-57, FIELD-58). It covers a maximum too (decision D39 (1)). The levels are `GR10` and `GR11` of the sheet; R11, rule 6. |
| O8 | Whether the linearity limit applies to a type that no linearity level names (Q1 of the sheet, F14 (a)). L142: "**linearity health** (optional)." | The part's own limit applies to every cell. | Only the types that a linearity level names. | **Decided by REQUIREMENTS.md for the shipped file**, L151: "the age limit and the 75% linearity limit always apply." The shipped LV9 names `all`, and section 5 asserts it (CELL-32); the code applies the part's own limit to every cell (R8, rule 6; R8.17), which is what that sentence says. Not a question for Arnaud. |
| O9 | A value typed on a step that is then skipped. L86: "A step can also be "skipped / not applicable", a state of its own, distinct from done."; L87: "**Out of range or failed item:** warn and record." | Judged. | Not judged, the step being "not applicable". | **Decided, an engineering point (decision D20)**: every value of the run is judged whatever the state of its step (R10), so that a value out of range is never left unwarned; whether such a value is kept when the step is skipped is the screen's (M5). Not a question for Arnaud. |
| O10 | A reading of zero in air: the linearity cannot be computed. For a galvanic cell it is decided: plan, A4 (b): "a saved 0.0 is a recorded measurement (a critical warning, a zero on the charts, no linearity)": no linearity, and the critical warning of its millivolt level. For a solid state sensor, which has no millivolt level of the cell type, it was open. | No warning beyond the millivolt limits. | A critical warning, as a linearity below the limit. | **Settled for the warning** by Arnaud's answer to J4, now REQUIREMENTS.md L151: "When a solid state sensor reads 0 mV in air, it is a critical warning: the potential causes are multiple (lack of power, faulty wiring, sensor failure, reversed polarity, etc.) but are all life threatening." (CELL-34). The level is `GR13` of the sheet; R4, rule 7; decision D39 (3). **Not for the computation**: the linearity of that cell still cannot be computed, and still says so (`zeroDivisor`, R8.6). |
| O11 | The level of a value that two limits raise at the same highest level: which limit the record names. | | | An engineering choice (Decisions taken, 9.4): the checklist's first. The level is the same either way. |
| O12 | A limit with an undecided part, when every answer of that part gives the same outcome (a value far below a low bound whose edge alone is undecided). | "Not judged", as decision D38 (C) is written. | Judged: the outcome does not depend on the answer, so no default is chosen. | **Settled by decision D36 (1)** of the main session: judged where every possible answer gives the same result, and only there (R5, the table of its rule); a recorded warning then holds no edge (2.4.4). Extended by decision D37 to every part with a few answers, with the lowest level recorded when every answer raises something (R5). |
| O13 | The edge of an age limit. L146: "A cell past its age limit is a warning."; L151: "A solid state sensor past its limit is a warning."; L179: "an info (blue) during that month, then a warning (orange) at the limit." | On the limit date (L179, "at the limit"). | After the limit date ("past"). | **Settled, reading 1**, by L179, "then a warning (orange) at the limit", and by Arnaud's answer A16 (d) (plan: "Yes: an info during the month before a limit, a warning at the limit."). The rule reads `numberRaises` from the file; the draft writes "at or above" for LV1, LV2 and LV7, and section 5 asserts it against L179. Not a question. |
| O14 | "The most conservative of the two applies" (L143) between a checklist's range and a cell type's levels. | Each limit judges with its own level; the value takes the highest level raised (R3). | The two are merged: the stricter bound with the higher level. | Reading 1. L148 rules reading 2 out: L148: "The same levels apply to galvanic cells on all models: different levels per model make no sense." A merge would give a cell type's level another bound on each model whose checklist prints a range. Reading 1 also gives the result of the example of L143. Settled by these two sentences; not a question. |
| O15 | Which value a limit or a rule judges for a computed value that is not the linearity (a computed column of the FX CCR tables, a limit on the theoretical value). Plan, row "Numbers": "A computed value such as the linearity is not stored as a rounded number: the two readings are stored. One exception, decided by Arnaud (A6): the 75% limit is judged on the percentage as it is shown". Decision D38 (F) of the main session: "The linearity and every other computed value use exact arithmetic on decimals. [...] and the limit is judged on the value as shown." | Its exact value (the plan names one exception). | Its value as shown (decision D38 (F), if its last clause covers every computed value). | "Not judged", reason `computedJudgementNotDecided` (R8, rule 5a; R8.16). No shipped sheet has such a limit. For the main session, not for Arnaud: it is a disagreement between two of our own documents. |

## 8. What the draft sheet leaves undecided

The `? (Qn)` of `docs/content/cell-types.md` (draft, not validated; reading copy `docs/step-7/views/cell-types.view.md`) that a rule meets, and what the function returns for each today:

| Marker or question | Where | Rule | What the function returns today |
|---|---|---|---|
| `? (Q2)` | LV8, the solid state type, `ageFromManufacture`: the whole limit | R7 | for a solid state cell with a manufacture date: "not judged" `cell-types.LV8`, question `cell-types.Q2`; nothing more for it. Two sentences may answer Q2 and are not decisive, so none is picked: L179, "It applies to the three age limits (installation, manufacture, solid state).", counts one limit for the solid state sensor; L151, "the age limit and the 75% linearity limit always apply", is singular |
| `? (Q3)` | WP2, `Shown` of the theoretical value | R8 | nothing: no limit or rule judges WP2, and the linearity uses its exact value (O1); the worksheet of M6 shows WP2 as not decided (F9) |
| Q1 (a question of LV9 and WP4, not a marker) | whether the linearity limit is one value for the application or a level per type | R8, R4 | judged: the value is decided, and LV9 names `all` (O8) |
| Q4 (a question of GR7, not a marker) | whether a solid state sensor without manufacture date gets the info | R7 | the info for every cell (O2) |

The general rules GR1 to GR13 are all decided in the draft; the levels LV1 to LV7 and the limit of WP4 are decided. No other `? (Qn)` of the draft is met by a rule. The Sidewinder draft has undecided limits and ticks too; they follow R5 (decisions D36 (1) and D37), and are questions of that sheet, not of this milestone:

- **Its failed steps whose tick is undecided** (R15, R16, R17 with `? (Q14)`, R46 with `? (Q27)`) now record a warning at the lower of the levels of `GR8` and `GR9` (the level of a failed optional step in the draft), and "not judged" for the rest, with the question and `wouldRaise` true (decision D37 (c); the row means "at least" its level, R10) (`test/rules/shipped_files_run_test.dart`, on the generated file).
- **Its pre-breathe R46**, whose role is `? (Q27)`, with a time held below its 5 minutes (a minimum printed by the KISS manual), records the level of `GR10` (a warning in the draft), the lowest that every answer of the role gives, and "not judged" `GR11` with Q27 and `wouldRaise` true: if Arnaud answers that R46 is not the pre-breathe, it may be a check (decision D37 (c); R11, rule 6). Its negative check R35 (60 s, a maximum) and its positive check R37 (the default of `GR2`) record the level of `GR11` (critical in the draft) for a time held below their duration (`test/rules/shipped_files_run_test.dart`).
- **Its battery limit** (V14 of R20, `sidewinder.md` line 475: "Limit V14: warning when ? (Q17) 1.25 V") leaves the side **and** the edge undecided in one word, because a sheet writes both in one word of its limit line (`docs/content/FORMAT.md`, "Limits": "Each part of the line may be `? (Qn)`: the level, the word, the number, the unit."). Its question Q17 asks only about the edge: "Is a voltage of exactly 1.25 V a warning?" (it waits for F2), and the printed "(>1.25V)" gives the side. With the side undecided, the answers differ for every value, so the limit stays "not judged", also at 0.5 V (the same test). **For the main session and the sheet:** the sheet must be able to decide the side alone (for example "warning when below ? (Q17) 1.25 V", or the word split in FORMAT.md); then decision D37 judges every voltage but exactly 1.25 V (R5.4 to R5.6 in shape). Until then only the mandatory tick of the step protects the diver. The same holds for any limit written that way. The limits of its negative and positive checks (`? (Q22)`, `? (Q34)`) are whole undecided limits: "not judged".

## 9. Decisions taken in this stage

Engineering decisions under decision D20, each with its reason; Arnaud or the main session may overrule any.

| # | Decision | Why |
|---|---|---|
| 9.1 | `lib/rules` takes its own plain input classes, filled by an adapter outside `lib/rules` (its owner to be named), and imports nothing of `lib/data/db`. | `local_database.dart` and `manufacture_date.dart` import Flutter; decision A asks for pure Dart; the adapter is the one place that knows both. |
| 9.2 | "Not judged" is computed, never recorded. | The table `recorded_warnings` has no place for it, schema version 1 is closed (D30), and the frozen copies give the same result again. |
| 9.3 | A limit with an undecided part is judged under every answer of the parts that can only take a few answers, and the result is what the answers share (R5); `wouldRaise` marks what is left of a warning recorded at the lowest level that every answer raises. | Decision D36 (1) of the main session, which changed decision D38 (C) for a limit decided in part (D38: "where C says "never judged with a default", that still holds; where an open part has a few answers, D37 says what is judged."), and decision D37, which extended it. |
| 9.4 | One warning per thing judged (R3, rule 2), at the highest level raised; at equal levels the limit recorded is the checklist's, then the part's or the column's, then the cell type's, each in file order. | REQUIREMENTS.md, L143: the most conservative applies; one warning per thing judged keeps the final confirmation readable. The order is for a deterministic record only. |
| 9.5 | `limit_key`: the identifier of a level or a general rule, or `<owner id>#limits[i]`, `<owner id>#rules[i]`, `<row id>#limitsWithoutValue[i]`. | The handoff asks for one convention; the frozen copy never changes, so an index in it is stable; `#` and `[` are in no identifier. |
| 9.6 | `limit_source`: one word of `SourceKind`, the first that the sources hold in the order `user`, `printed`, `manual`, `requirements`, `arnaud`, `proposed`; null without sources. | The database keeps one word of the shared vocabulary (D26); the list with its references stays in the frozen copy. `user` first, because an edit is what the diver must see; `printed` before the rest, because it is what the form shows. |
| 9.7 | A typed worksheet column is stored as a value of the row that fills it, keyed by the column id, about the cell; computed columns are not stored. | No code stores them yet; the plan stores the readings, not the computed value; the key names the column without a new table. |
| 9.8 | A cell warning is attached to the first value about the cell in the order of the list; a computed value's warning to the diver's input that comes last. | The table has no cell column; a value carries the cell; the last input is where the result appears on the screen. |
| 9.9 | Causes: `valueLimit`, `computedLimit`, `answersRule`, `failedStep`, `timedTestStopped`, `solidStateReadsZero`, `cellAge`, `cellAgeNearing`, `cellInstallationDateMissing`, `cellManufactureDateMissing` (and `notJudgedAtClosing`, written by the closing, 9.28). The three of decision D39 are words of the closed list, in the column `cause` that already exists: no change of the schema. | `cause` must not be empty and enters the hash; a closed list. A word of its own for each warning of D39 lets a screen tell them apart and say what each is. |
| 9.10 | A comparison or a tolerance between two answers records the number of the second answer where a bound or a centre stands. | It fits the `CHECK`s of the table as they are (a distance needs a centre) and says what the first answer was compared with. |
| 9.11 | The general rules of 2.5 are found by identifier; the two defaults by `defaultFor`. A rule absent or of another form gives "not judged", never a default. | The format: "`id` ... the name the code uses". |
| 9.12 | Ages are counted on the calendar by whole months or whole years; a level in another count is "not judged". | Decision E; the calendar cannot count half a month, and the editor of M4 can refuse such a number. |
| 9.13 | Arithmetic with a number of its own uses the names Dart gives it (`DateTime.monthsPerYear`, `BigInt.one`); the hundred of a percentage is the one named constant left in `lib/rules`; durations are returned in their own unit. | Decision D: no literal in `lib/rules`; these stages do not own `lib/core`, so the constant stays in `lib/rules` until the main session moves it or names it in the lint. |
| 9.15 | A computed value that is not the linearity is not judged until O15 is settled. | Two of our documents disagree (plan, row "Numbers"; decision D38 (F)); none is picked. |
| 9.16 | A negative or positive check without a duration takes its general rule; "keep going" is then "not given" unless the kind is a maximum. | L91 gives the default when no duration is given; the format allows `Duration: none` on such a row; no sentence gives "keep going" for that case. |
| 9.17 | Every part of a worksheet definition that the application computes is judged, for every cell with a reading in the worksheet, also when no column of the model's worksheet shows it (R8, rule 10; R8.20). | The limit and the level that names it are on the part; judging it warns more. It changes which warnings exist for a model whose worksheet omits a column: the main session may overrule it. |
| 9.18 | A rule between two answers is not judged when one of its values, or the row of that value, does not apply to the unit (R6.7). | A value that does not apply is not shown and gives nothing (R6); a rule that compares with it would judge a number the diver was not asked for. |
| 9.19 | `KeepGoing` has four values: offered, not offered, not given, not decided. "Not given" is returned for a negative or positive check that takes its general rule without a duration of its own, when the kind is not a maximum (R11.18); "not decided", with its question, when the file leaves only "keep going" open and the kind is not a maximum (R11.22, R11.24). | No sentence and no key of the file gives it then; the timer of M6 decides what "not given" and "not decided" show. |
| 9.20 | `LimitCheck`, `RuleRead`, `DurationResolution`, `Computation`, `CalendarCount` and the input and output classes extend `FormatValue`: immutable, with value equality. | Decision A and the task: types with value equality. |
| 9.14 | The output is ordered: rows of the list, values, columns, cells by position, then cause. | Two calls on one run give equal results; the screen shows them in the order of the checklist. |
| 9.21 | Stage 4. The rules judge a run inside the transaction that closes it (`ClosingWarnings` of the layer, database.md decision 47), not before it. | What is recorded is exactly what is closed and hashed. |
| 9.22 | Stage 4, changed by decision D36 (2). A run that cannot be read from its own row is not completed: the completion throws `FrozenRunException` and writes nothing. It is aborted, with the one warning `notJudgedAtClosing` (2.8). | A completion would record "no warning" for ever; an abort is never stopped ("The diver can abort at any moment."). `RunStarter` never starts such a run. |
| 9.23 | Stage 4. The cell types file as it applies now is reached through `CellRulesData`, a second interface beside `ApplicationData`, and `CurrentCellTypes`; it is the decoded copy that a run started now would freeze. | The smallest interface that M4 needs (2.9); a second interface leaves the fakes of `ApplicationData` in the tests of the screens unchanged; one builder for the copy of a run and for the file outside a run. |
| 9.25 | Correction round. "A question or a reason" is the sealed type `Why` (`WaitsFor`, `Because`) in every result that is not judged (`NotJudged`, `LimitUnjudged`, `RuleNotUsable`, `ComputationNotDone`, `DurationNotDecided`); nothing checks it at run time, so nothing throws. | Engine review, remark 6: `judgeRun` must never throw. |
| 9.26 | Correction round. Three reasons are added: `cellNotInInput`, `manufactureDateNotADate`, `notInDefinition`; `cellTypeUnknown` also covers a value that froze no type, said once per cell. | An age, a column or a part is never skipped without a word (engine review, findings 3 and 7). |
| 9.27 | Correction round. The words of an undecided edge: the record holds no flag (2.4.4); `KeepGoing.notDecided` with its question for a duration whose only open part is "keep going". | The table holds an empty flag as it is; L91 asks to show the duration. |
| 9.28 | Correction round. The cause `notJudgedAtClosing` (2.4.2) is a word of the closed list, written by `RunCloser`; `RunCloser` takes the function of the rules as a parameter (`judge`, `judgeRun` by default) so that a test can make it fail. | Decision D36 (2); the abort must be proved with the rules throwing, and `judgeRun` itself never throws. |
| 9.29 | Correction round, **reversed by decision D37**. It read two sentences as the words of decision D36: a level and a side that are not decided were not judged also for a value that no answer raises (R5.8, R5.19). Those sentences were the brief's, not D36's; under D37 a value that no answer raises gives nothing (R5.8), and R5.19 stays not judged because its side and edge are open together. | Decision D37 of the main session. |
| 9.30 | Correction round. The order of the output compares two `WarningCause` values, never their index written by name. | The lint of gate 2 now refuses `WarningCause.valueLimit.index` and the like (6.1). |
| 9.31 | Correction round. A linearity level that names the part it judges (`{"part": …}`) and whose cell type is undecided adds nothing: the part's own limits judge every cell, whatever type the level names (R8.31). Before, it added a "not judged" entry. | Decision D36 (1): every answer gives the same result, since the part's limit applies to every cell (open point O8, decided by L151 for the shipped file). |
| 9.32 | Correction round. A row whose role is undecided, asked for a role, gives its one duration given without `for` (R11.25); a default gives the question of the role (R11.26). | The duration given without a role is the row's whatever its role; a default needs the role. The real Sidewinder pre-breathe (R46, role `? (Q27)`, "for at least 5 minutes") keeps its 5 minutes. |
| 9.24 | Stage 4. The lint is a Python script with its own tests, run by `tools/check.sh`; its exceptions are keyed by file and whole line. | A tokenizer is needed to tell comments and texts from code; a line number would move with every edit above it, a whole line does not, and an edit of an allowed line is read again. |
| 9.33 | D37. One enumeration, `everyAnswer` of `lib/rules/limits.dart`, works out every combination of the answers of the open parts for every form: a bound, a tolerance, a rule between two answers, a level of the cell types file with its cell type and hardware, an age level, a limit of a computed part, the tick of a failed step. Each caller gives the parts in the order level, side, edge, hardware, cell type, and what one answer gives. | One rule in one place: a form cannot drift from the others. |
| 9.34 | D37. The question named under (d) is that of the first part whose answers change whether anything is raised, then of any part whose answers change the result; under (c), of the first part whose answers change the level. | The question that the diver can act on: an open level does not say why nothing may be raised (R5.22, R6.9). |
| 9.35 | D37. An answer under which nothing can be told (a general rule that cannot be read) makes the result "not judged": with the question of the part whose answers differ, or, when every answer cannot be told for the same reason, that reason (R10.14; before, the question of the tick). | Nothing is recorded that one answer cannot back; the reason that no answer can fix is the one to show. |
| 9.36 | D37. `wouldRaise` stays on `NotJudged`, with a new meaning: true on the entry that is left of a warning recorded at the lowest level (case (c)), false otherwise. `LimitUnjudged` loses its `wouldRaise`, which could no longer be true, and `LimitRaised` gains `mayBeHigher`, the question of case (c). | Every answer raising is now recorded, so the old meaning held for no entry; the new one tells a screen which recorded warning is "at least" its level (2.4.4). |
| 9.37 | D37. "The same warning" is the same level and the same cause; the record of a limit is built once from its decided parts, with an open side or edge empty, so it is the same under every answer. | An open side exactly on the number would otherwise never give "the same warning" (R5.20). |
| 9.38 | D37. Two orders that stay apart: within one age level, across the answers of its open parts, the time before is lower than the level reached at the same level (the weaker claim, R7.44, R7.52, whatever the order in which the answers are worked out); across the levels of one cell, the highest wins and, at equal levels, a level reached before one neared (R7.35). | D37 asks for "the lowest" of what the answers raise; R3 asks for the highest of what the limits raise. |
| 9.39 | D37. The unit of the value is compared with the unit of the limit before the answers are worked out: a limit whose level or side is open and whose unit is not that of its value is `unitsDiffer` (before, the question of the open part). | No answer of the level or the side can judge a value in another unit (R5.26). |
| 9.40 | D39. Under case (c), beside the part named by decision 9.34, every open general rule whose value is a level and whose answers may make the warning higher is named in an entry not judged of its own (`EveryAnswer.alsoHigher`), with `what` the general rule (or, for an age, the level). The parts of an event come first, then its general rules. | The task of D39 asks that the question of the general rule be named, which the first version did not do. One entry for one question keeps both the question of the tick, of the role or of the edge and that of the general rule; the rows with no open general rule are unchanged. |
| 9.41 | D39. The warning of a time held below its duration, of a reading of zero in air and of a missing installation date is of the form `none`, keyed by its general rule, like a failed step and a missing manufacture date. A time held is about the answer of its row, a reading of zero about its value. | The time held is in the answer (part of the hash) and the duration in the frozen copy; a number in the row would name a limit that the key does not. No new column (schema version 1 is closed). |
| 9.42 | D39. The answers of a role left open are the roles of the format that the row does not already have, in the order `preBreathe`, `negativeCheck`, `positiveCheck`; at equal levels the first is recorded, so `GR10`. | The task of D39 asks for the answers that the format allows for a role; the format gives `negativeCheck`, `positiveCheck`, `preBreathe`, "none twice" (checklist-format.md). `GR10` is the weaker claim. Whether "no role" is an answer changes nothing: a row with no role takes `GR10` too. |
| 9.43 | D39. A row with several roles and one time held gives one warning: the highest level among its roles whose duration the time held does not reach; nothing when it reaches all. A duration not decided and no role raised: not judged. | "One warning for one test"; the row has one tick and one time held. No sheet has such a row today. |
| 9.44 | D39. A time held is judged whatever the state of the step (passed, failed, skipped, not answered). | As every value (open point O9): a time recorded is never left unwarned; a failed check and its short time are two things judged, as a failed step and its values. |
| 9.45 | D39. The warning of `GR13` is its own thing judged, beside the limits and levels of the value (a printed range may raise a warning on the same value). | Decision D39 (5): the event defines the rule, as a failed step defines GR8 and GR9; merged into the highest level of the value, its cause would be lost at equal levels. |
| 9.46 | D39. The warning of `GR12`, like that of `GR7`, is given by `judgeCellAge`, so only for a cell whose type is a type of the file; a cell whose type is unknown, whose values froze two types, or that is not in the input gets the one entry that says why (R7, rule 11). | One place for the warnings of a cell; such a cell is never left without a word. |
| 9.47 | D39. The reasons `noInstallationDate` and `heldBelowMinimum` are removed from the closed list of the reasons not judged. | Neither can be given any more (R7, rule 7; R11, rule 6), and neither was ever recorded. |
| 9.48 | D39. A time held whose duration the sheet left open is not judged with the question of the duration, `what` the general rule the warning would have had (`GR10` or `GR11`). | The task of D39 asks for "not judged" with its question for a duration that the sheet left open. |
| 9.49 | D39. One function, `judgeEvent`, judges every warning whose level is a general rule (a failed step, a missing date, a time held, a reading of zero), under every answer of the open parts of the event and of the general rules. | One rule in one place, as `everyAnswer` (9.33): the failed step, which had its own enumeration, now shares it. |
| 9.50 | D39. A kind of cell type left open has two answers, galvanic and solid state; at a reading of zero in air they differ, so not judged with the question of the kind. | Decision D37, for a part with a few answers; never GR13 by default. |
| 9.51 | D39. A time held is compared with a duration exactly, in microseconds, as `ExactDecimal`s. | No rounding, and no `Duration` too large to hold (the former comparison went through `asDuration`, which can be null). |
