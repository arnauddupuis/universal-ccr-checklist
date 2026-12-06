**M2 gate review, from what M3, M4 and M5 will need: the merged layer**

**Verdict from this lens:** nothing found needs schema version 2, and nothing needs a change of the checklist file format that D31 forbids. Every gap below is code or documentation. One of them should be fixed before the run screen is built (point 4).

## 1. What I reviewed, and the checks
- **Commit and checkout:** `a364111` (main), in the detached checkout `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m2-gate-next`. My scratch folder is `/tmp/claude-1000/gate-m2-next`.
- **`git status --short` before:** empty.
- **`tools/check.sh`:** ends with "All tests passed!" and `PASS`, exit 0. The log is `/tmp/claude-1000/gate-m2-next/check.log`.
- **`git status --short` after:** empty.
- **Not run:** nothing on a device; the device run is `docs/step-7/m2-device-run.md`.

## Point 1: the jobs of M3, M4 and M5 against the interface

| Job | The calls | Missing? | Schema or code | Recommended |
|---|---|---|---|---|
| M3: the levels for a cell type and a quantity, with their source | In a run: `decodeFrozenRun(await db.run(id)).cellTypes.levels`, filtered on `cellType` (Known(null) or the type key) and `quantity`; the source is `limit.sources`. Outside a run: `appliedLevels(content, await db.currentLevels(), await db.cellTypes())`. Type key: `cellsOf` gives `cellTypeId`, then `cellTypes()`. | Present. But `ShippedContent` is reachable only through the concrete `DatabaseApplicationData.open().content`. The interface `ApplicationData` (lib/startup/application_data.dart:53) exposes only `catalogue()`. | code | Expose the content, or a repository of levels and rules, on `ApplicationData`. |
| M3: the general rules (two default durations, the month before a limit, day 28) | `cellTypes.generalRules` of the frozen copy or of `content`. The defaults are found by `defaultFor`; GR4 (month before) and GR6 (day 28) by id ("the name the code uses", checklist-format.md:412). | Present. | — | — |
| M3: judge a value and record the warning with its limit and where it came from | `recordWarning(NewWarning(runId, level, cause, answerId, answerValueId, limit: AppliedLimit(limitKey, side/value/unit/numberRaisesLevel or distance…, source, editedByUser)))`. The value id comes from `saveValue`. The answer id has to be found by `answersOf` + `stepKey`, because `saveStepState` returns void. | (a) **`limitKey` for a limit of a checklist value is undefined.** A limit has no `id` key in the format (`formatObjectKeys`, format_values.dart:459-480), yet `AppliedLimit.limitKey` says "the identifier of the limit in the definition". (b) **`source` is one text,** while `Limit.sources` is a list with references. | code + docs | Before the first closed run holds a warning (it enters hash form 1 and stays for ever), document one convention: for example `limitKey` = value id plus index, and which source kind is written. |
| M4: create a unit | `models()`, then `addUnit(NewUnit(modelId, name, cellCount, hardwareOptions))`. | Present. The names of the options and the localized model name are only in the body; `CatalogueModel` carries no options or `cellsAllowed`. | code | Add these to the catalogue. |
| M4: add a cell at a position with its dates | `cellTypes()`, then `addCell(NewCell(unitId, cellTypeId, position, manufactureDate, installationDate))`. | Present. | — | — |
| M4: replace a cell (the old one keeps its history) | `setCellRemovalDate(old, d)`, then `addCell(new)`. | Two transactions: a kill between them leaves the position empty, or doubled if done in the other order. Nothing (no index, no trigger) keeps one installed cell per position. | code | `replaceCell(oldId, NewCell)` in one transaction, which checks that the position is free. |
| M4: correct a cell (dates, type, position) or a unit (name, number of cells, options) | None. | **Missing.** The schema leaves these columns open on purpose (database.md:147, 156; schema.drift:551), but the interface has no method for them. | code | `updateCell…` and `updateUnit…` methods. |
| M4: edit a level and see that it is edited | `editLevel(id, BoundLevel(...))`, then `currentLevels()`, which shows `edited` true. The shipped value and its source come from `content` by `levelKey`. | Present. Going back to the shipped value (dropping an edit) is missing. | code, by my reading of `editLevel` and the CHECKs (set `edited = 0` and let the seeding write over the row); I did not read the level branch of `_writeShipped`. README 2b point 6 says it "may need schema version 2". | Add `dropLevelEdit`. |
| M4: list the units and the cells of a unit | `units()`, `cellsOf(unitId)`; a cell is installed when `removalDate == null`. | Present. | — | — |
| M5: start a run | `RunStarter(database:, content:).start(unitId:, definitionId:, date:, origin: RunOrigin.app, time:, diverName:)`. | Present, but needs `content` (same gap as the first row). | code | As the first row. |
| M5: save the state of a step, and its timer | `saveStepState`, `saveStepTimer`. | Present. | — | — |
| M5: save a value about a cell or a battery | `saveValue(runId, step, value, subject: CellSubject(cellId) or BatterySubject(name), number:, text:)`. The cell for a position on the date of the run is found from `cellsOf`. | `BatterySubject.name` ("the name of the battery on the unit", local_database.dart:1120) does not say that it must be the file id `<m>.B<n>`. Every test passes an invented display name. A localized name would split a battery's series by language. | docs | Say "the id of the battery in the model file", in the doc comment and in database.md. |
| M5: save a text | `saveRunText`, `saveRunDateTime`. | Present. | — | — |
| M5: read a run back after the application was killed | `runInProgress()`, `decodeFrozenRun(run)`, `answersOf`, `valuesOf`, `warningsOf`. | Present. | — | — |
| M5: complete, abort with a reason, cancel | `completeRun`, `abortRun(reason:)`, `cancelRun`. | Present. | — | — |
| M5: a warning that is no longer true (the value was corrected) | None. | **Missing:** there is no way to delete or replace a recorded warning of a run in progress. The schema allows it (schema.drift:786-790 refuses only closed runs; `cancelRun` already deletes them). | code | See point 4. |
| M5 (D23): refresh the frozen levels of a run in progress | None. | Missing only if M4 or M5 decide to allow it. | code | — |
| M5/M7: read a closed run for the history | `units()`, then `runsOf(unitId)` filtered on status, then `decodeFrozenRun`, `answersOf`, `valuesOf`, `warningsOf`. | Present. `runsOf` returns the three JSON copies of every run, about 50 KB today (`wc -c assets/checklists/*.json` = 49752). | code | A light list read for the history screen, when M7 needs it. |

## Point 2: statements of the documents that are false or stale

**False against the code:**
- **database.md:24:** "`drift_local_database.dart` imports one name of the checklist file format, `Quantity`". It also imports `isFormatDecimal` and `maxDecimalCharacters` (drift_local_database.dart:16-18).
- **checklist-format.md:146:** "The database stores, with each recorded warning, the origin of its checklist and the sources the format kept". The warning holds one free-text `limit_source`, with no reference; the origin is on the run.

**Stale:**
- **database.md:80:** "A test that pins the two vocabularies together is written by the main session after the merge." It exists: `test/data/vocabulary_test.dart` (D26).
- **checklist-format.md:789:** "a test of the main session can pin the schema of the database to it." Same test, already done.
- **database.md:273:** "The timing of a durable write on a phone is the next wave". It was done: m2-device-run.md and D34.
- **checklist-format.md:752:** "The format is not frozen until every unit has a draft sheet". Since D31 it "may only grow"; line 29 reinterprets only the words at the top (line 3).
- **HANDOFF.md:44-50:** still says the device run "is running" and tells the next session to stop `m2-device-run-01` and remove `device-m2`. That is over: m2-device-run.md, D34, and `git worktree list` shows no such worktree.

**Stale history that reads as current:**
- HANDOFF.md:19 ("schema version 1 (it may still be changed…)") and :20 ("version 1, not frozen"). Lines 40-41 correct them.
- database.md:349 (decision 30): "while version 1 may still change".

**Not sampled:** checklist-format.md lines 425-720 (the example and the sheet-key tables).

**seeding.md:** about 25 statements checked (names, files, stages, `keptErrors` = 5, TX8, the assets); none is false.

## Point 3: "kept for later" items a later session would likely miss
HANDOFF.md asks for the "kept for later" lists of wave-1 (line 21, framed as the brief of wave 2) and of 2b (line 43: "before M3, M4 and M5"). Line 31 links the 2a README without that instruction. Items at risk:

1. **2a README, "Kept for later milestones" (not pointed to):**
   - M5/M7: an abort is never stopped by its reason (N6).
   - M4: which rule holds the copies of the cells of one run together (also in database.md:108).
   - M4: a corrected installation date can leave millivolts on a cell installed after the date of the run (R1).
   - M4: a unit's number of cells cannot go below a position that any cell ever held, removed cells included (trigger schema.drift:367 uses `max(position)` over all cells).
   - M4/M5: D23.
2. **wave-1 README, "Kept for later milestones":**
   - M4: correcting a cell once a closed run points to it.
   - M5: where the default of D21 lives, and what the screen keeps of a half-typed number.
   - M8: five points.

   A brief for M5 or M8 would not open this file from line 21.
3. **Items tied to no milestone:**
   - 2b: "Before the first build goes to a tester" (a kept folder of generated files; a check that a list never changes kind without a new version). The first tester build is at the end of M1 (HANDOFF.md:150).
   - 2a: "a build needs the generator": `.claude/agents/device-tester.md` does not mention it.
   - 2a: the busy timeout for a second connection. There is none in `lib/`, and the opener now has a read-only connection before the main one.
   - wave-1: the comment of `sampleUnitRulesJson` (test/data/format/real_cases_test.dart:453-455) still gives the reason the review called wrong.

**Recommendation:** add one list, "Kept for later from M2, by milestone", after HANDOFF.md:44, with lines for M3, M4, M5/M7, M8, M11, "first tester build" and FORMAT.md. Fold in the items of points 1 and 4 of this review.

## Point 4: anything I would not build the run screen on?
One thing: **recorded warnings cannot be withdrawn in a run in progress.**
- REQUIREMENTS.md:87: "**Out of range or failed item:** warn and record."
- Values are saved at every change (CHK-07), so a typed value passes through out-of-range states ("9." on the way to "9.5").
- Recorded live, warnings for values the diver has since corrected stay, and are hashed into the closed record for ever.
- Recorded only at closing, they are separate transactions from `completeRun`. A kill between them leaves warnings on a run in progress, and the next attempt records them again: duplicates that are then hashed.
- `LocalDatabase` has `recordWarning` and nothing that deletes or replaces one (local_database.dart:1880). The triggers already allow it (schema.drift:786-790).

**Fix, code only:** `replaceWarnings(runId, List<NewWarning>)` in one transaction, or `completeRun` and `abortRun` taking the warnings and writing them inside their closing transaction. Settle it together with the `limitKey`/source convention of point 1 before M5 records its first warning. Everything else, I would build on.

## Not reviewed
- REQUIREMENTS.md whole, `shipped_content.dart`, the rest of `format_model.dart`, and the level branch of `_writeShipped`.
- The tests themselves.
- The gate line by line (the other reviewer's lens).

## Questions for Arnaud
None.
