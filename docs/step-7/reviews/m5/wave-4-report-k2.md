
# Task K2, wave 4 of the trip build (the run screen): final report

The first implementer was cut by the usage limit. I continued its work and I answer for all of it. It had made 9 commits on this branch. When I took over, all 21 items were already committed. I read each commit, checked every item against the code and the tests, planted the two faults that its logs did not cover, and ran `tools/check.sh` on its last commit. **The check exits 0. I made no new commit, because nothing was left to correct.**

## tools/check.sh
I ran it on 6ddb0d3, the head of the branch, with a clean tree. The last lines:
```
== unit and widget tests, none skipped or left out without its name in tools/skipped-tests-allowed.txt
== coverage, with nothing hidden from it inside a source file
== integration tests on the Linux target
TIMER ALERT GATE: the phone will NOT alert: notificationsRefused
00:46 +6: All tests passed!
PASS
exit=0
```
The unit and widget tests ended with `14:46 +5290 ~1: All tests passed!`. The `~1` is the test listed in `tools/skipped-tests-allowed.txt`.

The first implementer's own last run (`check2.log`) never finished. It was killed by SIGTERM inside `test/ui/screens_test.dart`, at the case "the real Sidewinder run: the timers at their end, a reading half typed, es, 200%", when the limit cut it. No test failed in it. On my run, the same case passed.

## The gate lines
- **`python3 -I tools/gate.py M5`:** "M5: 27 requirements, 3 not proven". The 3 are FIELD-16, CELL-05c and CHK-32.
- **`M6`:** "M6: 11 requirements, 1 not proven". The 1 is FIELD-43.
- **`M7`:** "M7: 35 requirements, 11 not proven". They are FIELD-21, FIELD-51 to FIELD-54, CHK-28, CHK-29, CHK-30, CHK-47, PRE-22b and PRE-23.
- None of these is on the list of K2.

## Worktree, branch, commits
- **Worktree:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_e00a8304-235-2
- **Branch:** worktree-wf_e00a8304-235-2
- **Cut from:** main at 2758760
- **Commits, all by the first implementer** (`git log 2758760..HEAD`):
  - d6c5448: items 1 and 2
  - 48addc0: items 5 and 9
  - 9633f09: item 10
  - 45e1385: item 11
  - d6c6a49: item 14
  - a46e8c4: item 20
  - 6821439: item 13
  - bd9b3b8: items 3, 4, 6, 7, 12, 15, 16, 17, 18, 19 and 21. Commit as soon as each item stood was not kept here: these eleven items share one commit.
  - 6ddb0d3: items 18 and 19, a test of the words
- **Commits of mine:** none.
- **`git status --short`:** empty.

## A seam that was changed
**None in meaning or signature.**
- **`lib/ui/run/run_row_parts.dart`:** only the doc comment of `RunRowWrites` changed (item 20). Words only, as item 20 allows.
- **A fixture, added to:** `shippedSidewinderView` in `test/ui/run/run_fixtures.dart` gained an optional `state` parameter, `RunState.inProgress` by default. What it gave before is unchanged.
- **Two "run" keys got new placeholders:** `runBoxPass` gained `{text}`; `runBoxClear` gained `{text}` and `{state}`. These are keys of my prefix, used only by `lib/ui/run` and `test/ui/run`. `grep` finds no other user in `lib/`, `test/` or `integration_test/`.

## The items

**1. The queue can drop a stop: corrected (d6c5448).**
- Test: `test/ui/run/run_join_on_data_test.dart`, "FIELD-45 … through the REAL queue of writes …". On the real repository, Start, Stop, Run again, the end, Keep going and Stop each reach the repository.
- Fault F2 (from the first implementer's logs): the write-once key in `run_write_queue.dart` built without the time held, `(startedAt.toUtc(), null)`. CAUGHT, 2 tests failing. The first printed "Expected: TimerRecord:<TimerRecord(startedAt: 2026-12-06 08:05:30.000Z, held: 0:01:00.000000)>".

**2. A Stop still in the queue when the application goes away: corrected by a test (d6c5448).**
- The screen was already right: `await _queue.drained` was on main before the read on a return.
- New test in `run_join_on_data_test.dart`: a Stop still queued when the application goes to the background, back after the end; the held time stored is the stop.
- Fault F3 (logs): `await _queue.drained` removed. CAUGHT, with the same "Expected: TimerRecord … held: 0:01:00" message.

**3. A stale read over a field just left (P5): corrected (bd9b3b8).**
- Code: in `lib/ui/run/run_fields.dart`, `_seen` is now the entry built from what was typed, and a list `_superseded` of older entries is kept. The text field does the same.
- Tests: `test/ui/run/run_fields_round_test.dart`, "a stale read over a field just left", for a number and for a text.
- Fault P5 (logs): `_seen = widget.slot.entry`. It printed "Expected: '12'".
- The text field's version of the same fault printed "Expected: 'ab'".

**4. A double touch after the write has ended (P7): corrected (bd9b3b8).**
- Code: in `run_rows.dart`, `_StepRowState` keeps the box busy (`_awaitingRead`) until the next read of the run.
- Test: `test/ui/run/run_screen_test.dart`, "a double touch whose second touch comes after the save ended … writes ONCE".
- Fault (logs): `_awaitingRead = false`. It printed "Expected: ['saveStepState(41, fixture.R8, passed)']".

**5. The row of a pending opening is kept: corrected (48addc0).**
- Code in `lib/navigation/routes/run_routes.dart`: the pending entry is a `_Pushing` that keeps the last row asked. The post-frame callback calls `ShownRunScreens.bringBack`.
- Code in `run_screen.dart`: `_askedRow` is used when the screen has not placed itself yet.
- Tests: `test/ui/run/open_run_test.dart`, "two openings of one run in the same frame, the second asking a row: ONE screen, and that row in view", and its variant with a slow read.
- Faults (logs): the row dropped from the pending entry, and the row not placed before the first read. Each CAUGHT, 2 tests failing ("Expected: true").

**6. A double colon on the header rows: corrected (bd9b3b8).**
- Code: `labelledValue`/`withoutFinalColon` in `run_texts.dart`, used by `_HeaderRow`, `RunDateTime` read-only, the fields and the worksheet fallback.
- Test: `test/ui/run/run_read_only_rows_test.dart`. On the shipped Sidewinder labels read from the list, a closed run shows one colon per header line.
- Fault (logs): the label keeps its colon. It printed "Expected: contains 'Diver: Fixture diver'".
- K4's record header uses application labels with no colon ("Diver", "Date and time"), so it does not meet this.

**7. Too many decimals: corrected (bd9b3b8).**
- New key `runTooManyDecimals`, chosen through `parseTypedDecimal(...).refusal`.
- Tests: `run_fields_round_test.dart`, "too many decimals". There are two: one on the fixture's decimals, one on a closed run.
- Fault (logs): `runNotANumber` given for this case. CAUGHT, 2 tests failing ("exactly one matching candidate").

**8. NOT IN THIS ROUND (D68 (b)).** Nothing was done.
- The test T2 of item 12 proves an existing behaviour: a text field's judgements wait until it loses the focus. It holds nothing new back.

**9. A page over a dialog over the run screen: corrected by a test (48addc0).**
- Test: `open_run_test.dart`, "from a page over a dialog over the run screen, openRun takes both off".
- Fault F7 (logs): `bringBack` pops one route. It printed "Expected: no matching candidates".

**10. The units sentence on a closed run: corrected (9633f09).**
- Test: `run_units_setting_test.dart` now also looks with `find.textContaining`.
- Fault F9 (logs): the sentence joined to the value. It printed "Expected: no matching candidates".

**11. The alerts asked once per opening or return: corrected by a test (45e1385).**
- Test: `test/ui/run/run_join_test.dart`, "the alerts are asked ONCE per opening and once per return to the front …".
- Faults F4 (inactive counted as away) and F5 (asked at every read), from the logs. Each printed "Expected: an object with length of <1>".

**12. The text fields and the slots with no target: corrected by tests (bd9b3b8, `run_fields_round_test.dart`).** Each fault is from the logs:
- **T1:** the focus guard removed. It printed "Expected: 'Fixture typed'".
- **T2:** judgements shown while focused. It printed "Expected: <0>".
- **T3:** the `_seen` guard removed. It printed "Expected: 'ab'".
- **B2:** "not saved" left silent on a step. It printed "exactly one matching candidate".
- **W1:** a slot with no target given a field. It printed "Expected: no matching candidates".

**13. The guidelines of the run screen: corrected (6821439).**
- Tests in `test/ui/run/run_screen_guidelines_test.dart`:
  - the targets at 200% in the five languages;
  - 7:1 on what is typed (`EditableText`) in the four themes;
  - the sheet of the other answers opened (7:1 and 64 dp).
- `test/ui/screen_cases/run_cases.dart` has a new case: a warning box of each level under a number field, a text field and a worksheet cell.
- Faults (logs):
  - typed text in grey: 4 tests failing, "Contrast should follow custom guidelines";
  - box smaller at 200%: "a value greater than or equal to <64.0>";
  - sheet tiles of 48 dp: 4 tests failing.

**14. Only the route imports the parts: corrected (d6c6a49).** The test is `test/ui/run/parts_sources_test.dart`.
- **The brief was wrong here.** Main at 2758760 already had two more imports. `run_screen.dart` imports `parts/part_texts.dart show durationWords` (D65 (j)). `lib/ui/history/record_screen.dart` (K4's) imports `../run/parts/m6_run_row_parts.dart`. I followed the code: the test allows exactly those two files, each with its one file of the parts. Any other import fails, and so does another file of the parts imported by them.
- Fault (logs): one more import of the parts in `run_screen.dart`. It printed "Expected: empty".

**15. A read-only box says it can be touched: corrected (bd9b3b8).**
- Code: when `readOnly`, the label is `texts.runBoxReadOnly(number, shownState)`, as asked.
- Tests: `run_read_only_rows_test.dart`, and `run_screen_test.dart` (the closed run).
- Fault (logs): the read-only box with the label of a touch. 3 tests failing; the first printed "Expected: has semantics with label: Step 1: Failed without actions: [tap, …".

**16. The box read before its step and without its text: corrected (bd9b3b8).**
- Code:
  - The box label now holds the step text: `runBoxPass` is "Step {number}, {text}, {state}: …", and so is `runBoxClear`.
  - The state is shown with "optional step" on an optional step.
  - The state `Text` beside the box is wrapped in `ExcludeSemantics`, so it is not read twice.
- Tests: `run_semantics_test.dart` reads the order of the nodes.
- Faults (logs): "box-without-its-text", 2 tests failing ("Expected: a non-negative value"); "state-read-twice", which printed "Expected: not contains 'Not answered'".

**17. The keyboard's action key moves on: corrected (bd9b3b8).**
- Code: number fields and one-line text fields use `TextInputAction.next`. `focusNextField` moves the focus to the next text field in reading order. On the last field it unfocuses, as done does. The multiline notes use newline.
- Tests: `run_fields_round_test.dart`, "the action key of the keyboard".
- Faults (logs): done on every field ("Expected: TextInputAction:<TextInputAction.next>"), and done unfocusing every field (2 tests failing).

**18. The sentence of a position with no cell: corrected (bd9b3b8 for the text, 6ddb0d3 for the test).**
- `runCellNone` is corrected in the five languages.
- Test: `test/ui/run/run_texts_words_test.dart`.
- **Fault planted by me:** the old English back in a minimal copy. It printed "Expected: contains 'version of the application' / Actual: 'cell {position}: no cell is installed at this position …'".

**19. The Polish word for a cell, a quote and a test name: corrected (bd9b3b8, 6ddb0d3).**
- Polish "Cela" becomes "Ogniwo" in `runCellValue`, `runCellNone`, `runCellSeveral`, `runCellTakesNoValue`, `runCellAge`, `runCellAgeNotCounted`, `runCellAgeNoDate`, `runReasonNoCell` and `runDateRefused`. Gender agreement was corrected with it.
- The FIELD-32 quote now starts "a step that failed …", as on line 86.
- The CHK-27 test is renamed "… the part of the screen within the life of the process (places in memory) …".
- **Fault planted by me:** "Cela" back in Polish `runCellNone`. It printed "Expected: empty / Actual: ['runCellNone']".

**20. The comment of RunRowWrites: corrected (a46e8c4).**
- It now lists every case: Saved, SaveRefusedNotStorable, RunAlreadyClosed, RunGone and RefusedCellsAtDate (only `saveDateTime` gives the last).
- It is a doc comment, so no test applies.

**21. The age of a cell on a closed run says where it comes from: corrected (bd9b3b8).**
- Code: in `RunValue` of `run_rows.dart`, when `rows.readOnly` and the type is `cellAgeFromInstallation`, one `RunMessage(texts.runCellAgesFromToday)` follows the ages. Nothing is added on a run in progress. The history draws these rows read-only, so a record shows it too.
- Tests: `run_read_only_rows_test.dart`. The line is present on a closed run and absent in progress, and a screen reader reads it after the ages, before the next step.
- Faults (logs): the line in progress ("Expected: no matching candidates"), and the line missing when closed (2 tests failing).

The fault results above, except items 18 and 19, come from `/tmp/claude-1000/s/999080772659/scratchpad/trip-k2/faults.out` and `faultlogs/`. They were planted by `faults.py` at 10:44, after the last code commit at 10:39, on this same code.

## Existing tests corrected
Both were changed for items 15, 16 and 19, and no assertion was weakened:
- **`test/ui/run/run_screen_test.dart`:**
  - the box labels take the new placeholders;
  - the closed run expects `runBoxReadOnly`;
  - the FIELD-32 quote follows line 86;
  - the CHK-27 name says the in-memory part.
- **`test/ui/run/run_semantics_test.dart`:**
  - the box label holds the text;
  - the check "the text node contains the state" became "does not contain the state", because item 16 moves the state into the box label.

## The texts (English; the four other languages are my drafts, and the table above came from the five .arb files)

| Key | English | Kind | Source |
|---|---|---|---|
| runBoxPass (corrected) | Step {number}, {text}, {state}: touch to mark it passed | (a), semantics | item 16; wave-2-review-s-a11y.md S3 |
| runBoxClear (corrected) | Step {number}, {text}, {state}: touch to clear it | (a), semantics | item 16 |
| runBoxReadOnly (new) | Step {number}: {state} | (a), semantics | item 15; wave-3-review-h.md S1 |
| runTooManyDecimals (new, the K2 anchor) | Too many decimals: this value takes at most {count} after the decimal mark. Kept as typed, and counted as missing. | (a) | item 7; D61 (b), D21 |
| runCellAgesFromToday (new) | These installation dates and ages are computed from the cells as they are recorded today: they are not stored with this checklist. | (b) | item 21; D68 (c) |
| runCellNone (corrected) | Cell {position}: no cell is recorded at this position on the date of the checklist. This version of the application cannot record a value for it. | (b) | item 18; REQUIREMENTS.md line 170; D61 (k) |
| Polish only (corrected) | "ogniwo" in runCellValue, runCellSeveral, runCellTakesNoValue, runCellAge, runCellAgeNotCounted, runCellAgeNoDate, runReasonNoCell, runDateRefused | — | item 19 |

## FOR THE DEVICE TESTER
- **A box after a touch (item 4):** it stays busy until the next read of the run. If a read never came, it would stay busy. On the device, check that a single touch shows its new state at once, and that a quick double touch writes only once.
- **The action key (item 17):** it moves on in screen order. Try it on the real Gboard through a whole Sidewinder run at 200%: next on each field, the notes taking a new line, and the keyboard closing at the end.
- **A notification touch while the screen is being pushed (item 5):** the screen opens at the row the notification asked.
- **Save and kill, and the timer in the background:** a Stop just before leaving the app is kept as the stop (item 2). The alerts are asked once on each return (item 11).

## FOR THE DOMAIN-CHECKER OF THE WHOLE RUN
- Header lines show one colon ("Diver: …").
- A closed run and a record add one line under the cell ages, saying that they are computed from the cells as recorded today.
- A number with too many decimals says so; it is still kept as typed and counts as missing.
- A position with no cell says that this version cannot record a value.
- Screen readers hear the step text in the box. A read-only box no longer offers a touch.
- Nothing changed in what a run records.

## FOR THE CONTENT-DRAFTER (after the trip)
The six keys of the table, plus the Polish "ogniwo" corrections. All are drafts.

## Decisions taken
- **Item 14:** the source test allows the two imports of the parts that already existed on main (run_screen → part_texts `durationWords`; record_screen → m6_run_row_parts), each limited to its one file. The brief's "only the route" did not match the code.
- **Item 16:** the box label carries the text and the state, and the visible state is excluded from semantics. I chose this over an `OrdinalSortKey`.
- **Item 17:** the next field is found geometrically (top first, then from the left), skipping boxes and buttons. The notes field keeps newline.

## Changes I need in files that are not mine
None. K3 corrects `worksheetNoCell` with the same meaning as item 18, as its brief says.

## What I did not do
- Item 8, by D68 (b).
- No new commit: all items were already committed and the check passes.
- No device was started.

## Questions for Arnaud
None.
