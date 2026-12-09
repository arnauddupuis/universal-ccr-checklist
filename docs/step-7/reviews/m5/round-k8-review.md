# Round K8: review of 317c59d

**Verdict: merge.** Nothing in this round makes a diver see or record something wrong, lose what he typed, or become unable to use a screen. Five points should be corrected later (listed below). None of them blocks the package.

## 1. What I reviewed
- **Commit:** 317c59d, on branch worktree-wf_48d015a2-ad0-1, cut from main at 2723b7f. The round is `git diff 2723b7f 317c59d`: 9 commits, 24 files.
- **Checkout:** a detached checkout in /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_4744ea4a-d7c-2. `git rev-parse --show-toplevel` gives that path, and `git rev-parse HEAD` gives 317c59d718cb0a277bfbe77f0e5e8503b6e4dc9b.
- **What I read:**
  - decision D80 in the checkout, and D81 as the brief quotes it;
  - the first implementer's report (main checkout, docs/step-7/reviews/m5/round-k8-report.md) and the second implementer's report;
  - the whole diff of lib/, and the new and changed tests;
  - lib/rules/judge_run.dart and lib/rules/cell_age.dart (where each cause and reason is placed), and the CellReminders contract;
  - the four k8 pictures, and pictures 34 and 37 of pictures-d16346a.

## 2. Checks
- **`tools/check.sh`, run in my checkout:** exit 0.
  - Unit and widget tests: `05:00 +6531 ~1: All tests passed!`
  - Integration tests on the Linux target: `02:46 +10: All tests passed!`
  - Last lines: `PASS`, then `EXIT 0`. Every stage ran: format, analysis, translations, gates, coverage.
- **`git status --short`:** empty before the check and empty after it.
- **`python3 -I tools/gate.py M5`:** 27 requirements, 3 not proven: FIELD-16, CELL-05c and CHK-32.
  - The round did not cause this: it removes no test line that names a requirement. The only removed test lines are one import, one comment and one test description.
  - I did not rerun it on 2723b7f, so I cannot confirm that the base gives the same three.
- **Not run:** anything on a device (listed under "For the device tester"), and an Android build.
- **Cleanup:** my copy for the planted faults is in /tmp/claude-1000/s/999080772659/scratchpad/rv-trip-k8/copy, with its build and .dart_tool folders deleted.

## 3. The lens, point by point

### (1) and (8): each letter, and the faults I planted
I planted 11 faults in my copy, one at a time, ran the tests of the letter, and restored the copy after each (log: scratchpad/rv-trip-k8/faults.log).

| Fault | What I planted | Result |
|---|---|---|
| A1 | `valueLimit` counted as about the cell | Fails, but only in the unit table of `aboutTheCell` (`Expected: <false> Actual: <true>`). The widget test on R42 did not fail ("Should" 2). |
| A2 | The info of the cell waits for the focus again | Fails: `Found 0 widgets`, at 100% and 200%. |
| A3 | The value boxes drawn before the cell box | Fails: `Expected >= 624.0, Actual 288.0`. |
| B1 | A touch on the line does nothing | Fails: `Found 1 widget with key 'closingNotice'`, twice. |
| B2 | `excludeFromSemantics: false` on the touch area of the line | **No test fails.** Minor: the text is still read once, and a screen reader would only offer one more "tap" action. |
| C1 | The calendar hook not passed | Fails: `Expected <0>, Actual <16725.0>`. |
| E1 | The flag cleared when an ask starts (the line hidden while Android's dialog is up) | Fails in the asks test (`Expected: true, Actual: <false>`) and in the settings test (`Found 0 widgets with key 'remindersRefused'`). |
| H1 | The old busy label in place of the words | Fails: `Expected <144.0>, Actual <120.0>` at 100%; `Expected <600.0>, Actual <120.0>` at 200%. |
| D1 | German without "und in der Checkliste" | Fails: `endsWith`. |
| F1 | The minimum height of the button 8 lower | Fails: `Expected >= 48, Actual 40.0`. |
| G1 | A second stroke colour in ic_notification.xml | Fails: `Set:['#FF00FF00', '#FFFFFFFF']`. |

So 10 of the 11 faults are caught. The implementers' own faults G1 to G3 (D81) and F1 to F13 are reported as failing; I re-proved the ones above.

### (2) Letter (a): nothing that judges a typed value is drawn earlier than before
The split is `aboutTheCell` in lib/ui/run/parts/worksheet_part.dart. It uses exhaustive switches with no default, so a new cause or reason forces a choice. No seam changed: the view already carries the cause and the reason.

**Drawn whether or not the field has the focus (about the cell).** Each one comes from `_judgeCells` (judge_run.dart around lines 1198 to 1256) or from `judgeMissingDates` and `judgeCellAge` (cell_age.dart). They are placed on the first value of the cell, and none reads the number typed.
- Warnings, at their level or "at least" their level, whose cause is:
  - `cellAge`
  - `cellAgeNearing`
  - `cellInstallationDateMissing`
  - `cellManufactureDateMissing`
- "Not judged" entries whose reason is:
  - `cellNotInInput`
  - `cellTypesDiffer`
  - `manufactureDateNotADate`
  - `cellTypeUnknown`, with one exception (next paragraph).

**The one exception, `cellTypeUnknown`.** It is also given by `_levelChecks` (judge_run.dart lines 553 to 577) on the slot of the value being judged. When no level exists for that quantity, it is given only if `zeroInAir`, that is only when the typed number is 0 (lines 492 and 565). In that corner the entry depends on the typed number, yet it is now drawn while typing.
- It needs a cell type that the frozen file does not have. The shipped Sidewinder list has none.
- It is a neutral "not judged" box, true whatever was typed.
- So it is "Should" 1, not a blocker.

**Still waiting while the field has the focus (about the value).**
- Every warning whose cause is `valueLimit`, `computedLimit` (the comparisons and the linearity), `answersRule`, `failedStep`, `timedTestStopped`, `solidStateReadsZero` or `notJudgedAtClosing`.
- Every `WaitsFor` entry.
- Every other reason, including the age reasons that a value limit can also give (`unitsDiffer`, `notWholeCalendarCount`, `ageNotABound`, `generalRuleForm`). These stay on the waiting side, which is the cautious choice.

That is right: what depends on the number keeps waiting (rule R3.18), and what depends only on the cell may stay.

**Probes on the real list (412 x 915).** test/ui/run/worksheet_focus_real_test.dart:
- In air, at R11, cell 1: the field takes the focus, a reading is typed, and the field loses the focus. The manufacture-date info stays, once, with the same rect, and no block of a cell moves, at 100% and 200%.
- In oxygen, at R42, cell 3 (the INVENTED reading 21.3, which the rules judge on its linearity): the boxes of the value are hidden while the field has the focus, also after typing, and come back when the focus leaves. The info never moves.
- In air, no test types a reading that a limit of the value judges, with the focus kept ("Should" 2).

**Records (read only).** In a record no field takes input, so nothing waits. But the ORDER changes there too: within a worksheet line, what is said about the cell is now drawn first. The rules order the boxes by cause (`WarningCause` lists `valueLimit` first and the cell causes after it), so a red box about a value can now sit under a blue info about the cell. Every box is still shown and nothing recorded changes ("Should" 3).

### (3) Nothing a run records or judges changed
- No file under lib/rules, lib/data or the database is touched.
- No content sheet and nothing under input_data/ is touched.
- No seam is touched: cell_reminders.dart, run_view.dart, runs_repository.dart, run_row_parts.dart and timer_alerts.dart do not appear in the diff.
- What a save sends is unchanged. The only change in lib/ui/run is which judgement boxes are drawn and in what order.
- integration_test/outcomes_test.dart is untouched, and it passed.

### (4) Letter (b): the line after an abort or a cancel
- It is now a floating SnackBar with the margin `closingNoticeMargin` = (16, 8, 16, 16).
- A `GestureDetector` around its padding takes a touch anywhere on the line and sends it away. Its touch is excluded from semantics.
- The test (closing_notices_test.dart), after an abort and after a cancel:
  - the line is floating;
  - its left and right edges sit at the margins;
  - its bottom is at most 915 − 48 − 16;
  - it is heard once (`_heardOnce`);
  - a touch near its corner removes it.
- That test runs at 100% only.
- **Picture k8-unit-after-abort-200:** the dark line, three lines of text, floats about 16 from each side and above the bottom inset. Behind it is "This unit no longer exists." (the fake data has no unit). The black edge is the test renderer drawing the shadow.
- **What the floating line cannot promise:** the screens have no bottom-pinned button (no bottomNavigationBar or footer in lib/ui). Their last button is part of the scrolling list, so when the list ends at the bottom of the screen, the floating line still lies over it for about four seconds. That is about 64 dp at 100% and about 130 dp at 200%.
  - In picture 37 (home after a cancel), the bottom of "Start Predive Checklist" lies right where the new floating line would be. I estimate a 10 to 15 px overlap at 100%.
  - The diver is never blocked: the line goes by itself, and a touch sends it away. But "covers no button" is not proven at 200% ("Should" 4, and the device tester).

### (5) Letter (c): the focus is released when the calendar opens
- The `Listener` and `_dateFocus` are gone from lib/ui/run/run_rows.dart.
- `CalendarDateField` gains only `onCalendarOpening`, called first in `_openCalendar`, which the calendar button alone calls (date_field.dart line 430).
- The test (focus_release_real_test.dart) puts the focus in the notes, then:
  - drags 300 from the date text: the list scrolls and the same focus node is kept;
  - drags from the calendar button: no picker opens and the focus is kept;
  - touches the calendar button: the picker opens and the focus is released.
- What was typed is saved through the existing loss of focus (`releaseFieldFocus`, run_fields.dart line 804). The new test does not re-check the save.
- When the date field itself has the focus, the hook now releases it too. That is no visible change: pushing the dialog moves the focus anyway.

### (6) Letters (d) to (f)

**(d) The paragraph of the settings.**
- REQUIREMENTS.md line 179: "The warning is shown on the home screen, during the checklist and as a notification."
- English now: "The application can notify you when a cell nears one of its age limits, if the phone allows its notifications. Notifications are turned on or off in the settings of Android; without them, the warnings stay on the home screen and in the checklist."
- It claims no more than line 179 and the switch of Android.
- The test checks, in all five languages, that the paragraph starts with the first clause of the notice of a unit and ends with its last clause.
- Each description keeps its "Draft, not validated by Arnaud" mark and says what changed. The de, es and pl descriptions keep their "to be reviewed" note.

**(e) The line after an ask, as D81 changed it.** `ask` sets the flag to "status after the call is not permitted". It is never cleared when an ask starts, and the condition is `notAllowed && askedNotPermitted`. The new words in the five languages are those of the second report's table. None says that Android refused, which the test checks for each language. The cases, each proven by a test with a fake CellReminders:

| Case | Line shown? | Test |
|---|---|---|
| Allowed (an ask that ends permitted) | No | "once the status says permitted…" |
| Refused, no status told during the call | Yes, under the button | `_aRefusalTellsNothing` |
| The request failed | Yes, with the D81 words | "a request that failed…" |
| A second ask while Android's dialog is up | Stays, same rect; the row under it does not move | "while Android's dialog is up…" |
| A new start | No | "a new start…" |

Fault E1 proves the second-ask case.

**(f) The outlined button at 200%.**
- It now has `minimumSize` (the whole width, `minimumTouchTarget`), as `WideButton` has.
- The test measures the drawn outline at 100% and 200%: at least 48 high, at least 8 taller than its text, 16 from each edge, and the same height as a `WideButton`.
- The screen case runs at 200% in the five languages, but it does not measure the button.

**Picture k8-settings-reminders-200 shows NO refused line.** Under the outlined "Allow notifications" button (full width, about 48 high, its text with a little room) comes "Notification settings of Android" directly. Both reports say otherwise:
- the first says the refused line sits under the button;
- the second says the picture shows the line with the old words.

Both claims are false ("Should" 5). The paragraph above the button does end with "…on the home screen and in the checklist."

**Pictures k8-worksheet-air-200 (no focus, and focus).** Both show cell 1 "MV 10.5 mV", "/ .21: —", "Actual: 47.2 mV", "%: 94.40", then the blue box "Info: Its manufacture date is missing: the warning from the manufacture date cannot be shown." on six lines, with "Cell 2" at the same place in both. The only difference is the darker border of the focused field.

### (7) Nothing else changed
- Every hunk of lib/ belongs to a letter. Under test/, every changed line of an existing test is one of these:
  - the import of `settleOnData`;
  - the comment about the 24 px, which is now false;
  - one description, "Android did not allow them" becoming "they are still not allowed";
  - three expectations put back as they are on main, for D81: `askedNotPermitted` expected true after an ask; the settings line expected again in the notice test; the round's `_aPassSaysNotPermitted` setup removed.
- No assertion is weakened against main.
- **Letter (h):** the cause is `CompleteButton._working`, which stays true until the confirmation is popped. While the confirmation is on top, `ClosingButton` shows the shorter "Working…" row, so the list's maximum scroll shrinks and its end position is cut to the new end.
  - The correction is an `IndexedStack` that keeps the larger of the two heights. The spinner is built only while busy.
  - Fault H1 proves the test.

## Must be corrected before the merge
None.

## Should be corrected (later)
1. **`cellTypeUnknown` placed by `_levelChecks` on a value slot can depend on the typed number** (judge_run.dart lines 492 and 565: only for a zero in air when no level exists for that quantity). It is now drawn while typing. Fix: only count `cellTypeUnknown` as about the cell when the slot is the cell's first value, or keep it waiting. It cannot happen with the shipped Sidewinder types.
2. **The widget test of (a) takes its expectation from `aboutTheCell` itself**, so a wrong classification is caught only by the unit table (fault A1). Add a widget test that injects a `valueLimit` judgement on the slot of cell 1 at R11 (air) and expects it hidden while the field has the focus.
3. **Records now draw the cell's box before the value boxes**, against the order the rules give (`WarningCause`: value causes first). Either restrict the new order to input lines, or record it as a decision.
4. **The floating line of (b) can still lie over the last button of a list that ends at the bottom of the screen**, at 100% slightly and at 200% for about 130 dp. Add a test at 200%, and consider adding bottom padding while the line is shown. B2 is caught by no test (minor).
5. **The k8-settings-reminders-200 picture shows no refused line, and both reports describe it wrongly.** Take a new picture with the D81 words. Also, the line comes back without a new ask if the status turns "permitted" and later "not permitted" again, because the flag is only cleared by an ask. The words stay true, but no test covers it.

## For the device tester
1. **(a)** In the worksheet in air, with cells that have no manufacture date: touch the field of cell 1 and then leave it. The blue info and "Cell 2" stay in place at 100% and 200%. Typing the first reading of a cell makes its info appear while typing, as the first report warns.
2. **(a)** At R42, type a low reading in oxygen (INVENTED): its boxes appear only after leaving the field, under the info.
3. **(b)** Abort a run, and cancel one from the home screen, at 100% and 200%, with the list scrolled to its end. Photograph what the floating line covers, then touch the line: it goes.
4. **(c)** Drag from the date field with the notes focused: the keyboard stays. Touch the calendar: the keyboard closes and the picker opens.
5. **(e)** Refuse twice in the settings: the line "Notifications are still not allowed; they are turned on in the notification settings of Android." shows, and stays in place during the second ask. Allow in Android: it goes.
6. **(f)** The button at 200% next to "Past checklists".
7. **(g)** After allowing from the notice of a unit, a timed step no longer says that notifications are refused.
8. **(h)** The end of the list is identical before and after back from the confirmation, at 100% and 200%.

## Requirements without a test, and gaps of the trace
- No requirement of this round lacks a test. CHK-19 (line 179) and CELL-25 (line 135) are quoted by the new tests.
- The M5 gate lists FIELD-16, CELL-05c and CHK-32 as not proven. The round removes no proof, so it did not cause this.
- I did not re-read section 4 of the requirements trace for this small round.

## What I did not review
- Any device or Android build.
- The translations beyond their marks and the clause test; a native speaker should review de, es and pl.
- The first implementer's probe test that made the pictures, which is not committed.

## Questions for Arnaud
None.
