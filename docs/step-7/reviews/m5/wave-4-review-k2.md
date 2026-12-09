## Review of K2 (wave 4, the run screen): commit 6ddb0d35d3496e9a18c07ba22400389f0dece7be

**Verdict: merge.** Every item on the list is corrected or proved, and each named fault that I re-ran makes a test fail. Four faults I planted survive. None of them makes a diver see or record something wrong today, so they go under "Should be corrected".

### What I reviewed
- **Branch:** worktree-wf_e00a8304-235-2, cut from main at 2758760.
- **Checkout:** my own worktree `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_2551a0d8-d37-5`, detached at 6ddb0d3 with `git checkout --detach` as the task asked. `git rev-parse --show-toplevel` and `git rev-parse HEAD` confirmed it.
- **Faults and probes:** run in a copy at `/tmp/claude-1000/s/999080772659/scratchpad/rv-trip-k2/copy`, now deleted. The fault logs are kept in `/tmp/claude-1000/s/999080772659/scratchpad/rv-trip-k2/faultlogs/`.

### tools/check.sh
- **Result:** it ended `01:36 +6: All tests passed!`, then `PASS`, exit 0.
- **Unit and widget tests:** `16:12 +5290 ~1: All tests passed!`.
- **git status --short:** empty before and empty after.
- **Gate lines:** M5 27 requirements, 3 not proven. M6 11, 1 not proven. M7 35, 11 not proven. These are the same numbers the implementer gives, and none of them is on K2's list.

### Lens (1): each item
1. **Queue can drop a stop.** Corrected. F2 (the write-once key without the time held) fails 2 tests in `test/ui/run/run_join_on_data_test.dart`. The new test checks the exact list of the 5 timer records that reach the store: Start, Stop, Run again, the end, Stop after Keep going. Keep going writes nothing itself.
2. **Stop still queued when the app goes away.** The screen was already right on main (`_settleAgain` waits for `_queue.drained` before it reads). The item is proved by the new test. F3 (`await _queue.drained` removed) fails 1 test.
3. **Stale read over a field just left (P5).** Corrected. `_seen` is now the typed entry, and a list of older entries (`_superseded`) is ignored. P5 fails. My M10 (text field without the older-entry list) fails 2 tests. My M11 (number field without it) fails 4.
4. **Double touch after the write (P7).** Corrected. P7 fails `run_screen_test.dart`. My M5 and M6 survive (see "Should").
5. **Row of a pending opening kept.** Corrected. My M8 (no `bringBack` in the post-frame callback of `lib/navigation/routes/run_routes.dart`) fails 2 tests of `open_run_test.dart`.
6. **Double colon.** Corrected through `labelledValue` / `withoutFinalColon` in `lib/ui/run/run_texts.dart`. The colon fault fails `run_read_only_rows_test.dart`. My M1 (only the date line back to the old call) fails: "Expected: contains 'Date: 2026-12-06 08:15'". The record uses the same `RunRow`, so it gets the fix too.
7. **Too many decimals.** Corrected with `runTooManyDecimals`. My M12 (the default count of decimals in place of the file's) fails "the decimals of the file count".
8. Not done, as D68 (b) says. T2 only proves the behaviour that existed.
9. **Page over a dialog over the run screen.** Test added. F7 (`pop()` in place of `popUntil`) fails 1 test.
10. **Units sentence on a closed run.** `textContaining` was added. I did not re-run F9.
11. **Alerts asked once.** Test added. F4 (inactive counted as away) fails "an object with length of <1>".
12. **T1, T2, T3, B2, W1.** Tests added. Their guards are hit by my M10 and M11 (T3 fails under M10). I did not re-run each of their faults.
13. **Guidelines.**
    - 200% in five languages: added.
    - Contrast of typed values with an `EditableText` finder: added.
    - The sheet of the other answers opened: added.
    - The case with warning boxes in `run_cases.dart`: added.
    - Not re-run; I accept these from the code I read.
14. **Only the route imports the parts.** Test added. The IMPORT fault fails it. The implementer is right that main at 2758760 already had two more imports: `run_screen.dart` imports `parts/part_texts.dart`, and `record_screen.dart` imports `parts/m6_run_row_parts.dart`. I checked with `git grep`. Allowing exactly those two is following the code, as the brief permits.
15. **Read-only box.** Corrected with `runBoxReadOnly`, tested. My M4 survives (see "Should").
16. **Box read with its text.** Corrected: the label carries the text, and the visible state is wrapped in `ExcludeSemantics`. My M3 (the "optional step" wording dropped from the box label) fails 2 tests.
17. **Action key.** Corrected: next, then focus to the next field. The DONE fault fails. My M9 (the notes field set to next) fails. My M13 (the last field keeps the focus) fails. My M7 survives (see "Should").
18. **runCellNone.** Corrected in all five files. "Cannot record a value for it" agrees with REQUIREMENTS.md line 170 ("If no cell is recorded for that date, the value is recorded and the cells are created on demand") and with D61 (k). It is tested by `run_texts_words_test.dart`.
19. **Polish word, quote, test name.** Done. A grep finds no "Cela", "Celi" or "Celę" left in Polish "run" keys. The FIELD-32 quote is lower case. The CHK-27 test name says it covers only the life of the process.
20. **Comment of RunRowWrites.** It now lists all five outcomes. The change is words only.
21. **Ages line on a closed run.** Corrected. My M2 (the line on any read-only value, not only cell ages) fails 2 tests. The line follows D68 (c).

### Lens (2): my own probes
- **(a) Start, Stop, Run again, end, Keep going, Stop.** The new test counts the five records that reach the real repository; F2 fails it.
- **(b) Stop held in the queue across background and return.** The new test holds it; F3 fails it.
- **(c) Type "1", "12", leave, stale read.** The field keeps "12"; P5 and M11 fail the test.
- **(d) Double tap with the read between the touches.** One write; P7 fails the test. Gap: M5 and M6.
- **(e) Two openings in one frame, the second with a row.** One screen, and the row is in view, also with a slow read. M8 fails both tests.
- **(f) Header lines.** I copied `run_read_only_rows_test.dart` onto `shippedSidewinderView(state: completed)` and `inProgress`: the header lines show one colon and there is no "::" anywhere.
- **(g) Too many decimals.** Covered by the item 7 tests (M12).
- **(h) The line under the ages.** On the shipped Sidewinder closed run, the line is inside row `sidewinder.R10` exactly once; in progress it is absent. My reading-order probe could not run on the shipped fixture, because that fixture's cell ages are null. The fixture-based order test exists.

### Lens (3): faults
**Theirs, re-run (9), all caught:**

| Fault | Test that fails |
|---|---|
| F2 | 2 tests of `run_join_on_data_test.dart` |
| F3 | 1 test of `run_join_on_data_test.dart` |
| F4 | `run_join_test.dart` |
| F7 | `open_run_test.dart` |
| P5 | `run_fields_round_test.dart` |
| P7 | `run_screen_test.dart` |
| COLON | `run_read_only_rows_test.dart` |
| IMPORT | `parts_sources_test.dart` |
| DONE | `run_fields_round_test.dart` |

**Mine (13):** caught: M1, M2, M3, M8, M9, M10, M11, M12, M13. Survived:
- **M4:** the read-only box label uses the bare state, without "optional step". Nothing fails in `test/ui/run` or `test/history`.
- **M5:** the box is freed on ANY rebuild, not only on a new read. Nothing fails in `test/ui/run`.
- **M6:** the box waits for a read even when the last read already shows the asked state. Nothing fails in `test/ui/run`.
- **M7:** fields on one line ordered right to left. Nothing fails in `test/ui/run`.

### Lens (4): nothing else changed
- **Code:** the diff touches only K2's files: `lib/ui/run/*` (not `parts/`), `run_routes.dart`, `test/ui/run/*` (not `parts/`) and `run_cases.dart`.
- **Texts:** all five .arb files change the same keys: `runBoxPass`, `runBoxClear`, `runCellNone`, plus the new `runTooManyDecimals` (which carries the anchor), `runBoxReadOnly` and `runCellAgesFromToday`. Polish also corrects the eight Ogniwo keys. The descriptions are kept and added to.
- **Fixture:** `shippedSidewinderView` gained a `state` parameter that defaults to in progress, so what it gave before is unchanged.
- **Additions the list does not name:**
  - `didUpdateWidget` clears the older-entry list when `spec` changes (a change of the Metric / Imperial setting).
  - `labelledValue` is also used in the fields and the worksheet fallback.

  Both are part of items 3 and 6. There is no refactoring and no renaming.

### Lens (5): no assertion weakened
- **`run_semantics_test.dart`:** "the text node contains the state" became "does not contain the state". This is justified by item 16: the state is now in the box label, which the test also checks.
- **`run_screen_test.dart`:**
  - The box labels take the new placeholders.
  - The closed-run box expects `runBoxReadOnly` (item 15).
  - The FIELD-32 and CHK-27 test names changed (item 19).
- No test was removed or skipped. The wall and the gate lines are untouched.

### Lens (6): the seams
Only the doc comment of `lib/ui/run/run_row_parts.dart` changed. The `_Pushing` class in `run_routes.dart` is private. `runBoxPass` and `runBoxClear` gained placeholders; a grep finds them used only in `lib/ui/run` and `test/ui/run`. Effect on K1, K3, K4 and X:
- **K4:** `record_screen.dart` draws `RunRow` read-only, so its records gain the R10 line, the single colon and the read-only box label. Its tests still pass in this check. K4's own branch may assert the old box label or a "Diver::" text, so the merged check must be run.

### Must be corrected before the merge
None.

### Should be corrected
1. **After the trip:** add a test for M6. With the real repository, a read can land before the save's future returns. Without the `_step.state != state` guard in `_StepRowState._answer` (`lib/ui/run/run_rows.dart` ~405), the box would stay dead until some later read. The code is right today; nothing holds it.
2. **After the trip:** add a test for M5, where the parent rebuilds with the same view (for example a timer tick, or another field saved) between the two touches. Without it, nothing holds the `identical(old.rows.view, ...)` check at ~387.
3. **After the trip:** add a test for M4, an optional step on a closed run. The visible state is now `ExcludeSemantics`, so with M4 a screen reader would lose "optional step".
4. **After the trip:** add a test with two fields on one line for the order of the action key in `focusNextField` / `_before` (`run_fields.dart` ~664-702) (M7).
5. **Remark, main session if it wants:** the item asked for "done on the last" field. The code shows "next" on every one-line field and closes the keyboard on the last. On the real screen the notes field (newline) comes last, so this never shows; it is a choice the report does not state.
6. **Remark:** a box waiting for its read is still labelled "touch to mark it passed" while it has no tap action. This is minor.

### FOR THE DEVICE TESTER
- **Item 4:** after a single touch, the box must show the new state at once and take a second touch after that. A box that stays dead would mean no read came after the save (the case of M6).
- **Item 17:** on Gboard, "next" goes through the worksheet cells in visual order, the notes field takes a new line, and no field is skipped at 200%.
- **Item 5:** touch a timer notification while the app is starting: the screen opens at the asked row.
- **Item 2:** Stop, then leave the app at once, and come back after the timer's end: the record must keep the stop.

### FOR THE DOMAIN-CHECKER OF THE WHOLE RUN
- Header lines on a closed run and on a record read "Diver: …", "Date: …", "Dive Location: …", "Dive Buddy: …".
- Row R10 of a closed run or record carries the new line saying the ages are computed from the cells as recorded today (D68 (c)). That line is a draft text.
- `runCellNone` now says this version cannot record a value; it no longer says that no cell is installed.
- `runTooManyDecimals` gives the most decimals the field takes. The value is kept as typed and counts as missing.
- Nothing changed in what a run records.

### What I did not review
- I did not re-run F5, F9, T1, T2, B2, W1 or the item 13 faults.
- I did not run my faults through `screens_test.dart`.
- The four non-English drafts were not read for meaning beyond the cell words.
- Devices: not run.

### Questions for Arnaud
None.

Verdict: merge
