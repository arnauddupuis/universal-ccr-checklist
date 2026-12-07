# Review of task H (M4, wave 3): the settings and the editor of the levels

**Verdict: merge.** Nothing has to be fixed before the merge. The findings below can come in the next small round, at the merge with task I, or in wave 4.

## 1. What I reviewed
- Commit a1a6dab (branch worktree-wf_783ee934-979-1), the work in `git diff 9a4f110...a1a6dab`.
- Checkout: /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-h. `git rev-parse --show-toplevel` and `HEAD` match.
- My lens: lib/ui/settings/**, lib/ui/levels/**, lib/navigation/routes/settings_routes.dart and their tests. I also read the map of H, D44 (l) to (t) and (ae), D45 (b) and (q), D55, the frame document and the author's report.

## 2. Checks
- **tools/check.sh** (run once, in the review checkout): exit 0. The full log is /tmp/claude-1000/s/825097398976/scratchpad/rv-h/check1.log.
  - Unit and widget tests: `04:14 +3434 ~1: All tests passed!`
  - Coverage: 9978 of 10231 lines = 97.53%.
  - Integration tests: `00:53 +4: All tests passed!`, `PASS`.
- **git status --short**: empty before and after. Nothing the script writes is tracked.
- **python3 -I tools/gate.py M4**: `M4: 32 requirements, 6 not proven`. Those are CHK-17, CHK-18, CELL-05b and CELL-06 (task I's) and PLAT-30 and PLAT-31 (D44 (ae)).
- **The wall and the layer**: `git diff 9a4f110...a1a6dab -- test/data/repositories lib/data lib/app.dart input_data` is empty. No AppBar, editLevel, resetLevel or lib/data/db appears under lib/ui/settings or lib/ui/levels.
- **Not run**: anything on a device. These go to the device-tester:
  - the whole-number keyboard of a months or years field;
  - the decimal keyboard and the decimal mark with a French-region phone;
  - the settings and the editor at 200%.
- **Probes and faults** ran in a copy in my scratch folder. The copy is deleted; the logs are in /tmp/claude-1000/s/825097398976/scratchpad/rv-h/ (faults.log, and the fault script in tools/).

## 3. My lens, point by point

### 1. The editor of the levels
**On the shipped files** (real database, shipped LV4 = 9.5 mV warning and LV1 = 12 months), what each typed text gave:

| Typed | mV level (LV4) | Months level (LV1) |
|---|---|---|
| "" | "Type a number.", nothing saved | "Type a number.", nothing saved |
| "12,5" | 12.5 saved | "Type a whole number." (the editor refuses `notWholeCount`) |
| "12.50" | 12.50 saved, shown "below 12.50 mV" | "Type a whole number." |
| "0" | saved: "Warning: below 0 mV" | saved: "at or above 0 months" |
| "-1" | "This number cannot be stored." | "This number cannot be stored." |
| " 12", "12 ", "abc", "1,234.5", "+3", an Arabic digit | "Only digits, with one comma or one point." | same |
| 30 digits | "This number cannot be stored." | same |
| 18 digits | saved | saved; a cell then gets `AgeNeverReached`, with no exception (home screen probe: no exception) |
| "9.5" or "9,50" (equal to the shipped value) | back to the shipped value, no "changed" mark | not run |
| "12.00" | 12.00 saved | not run |
| "9,123" | "At most 2 decimals." | not run |
| "9." | "Type a number." | not run |

"0" being accepted is R11 (already filed), tested as "present behaviour, not decided" in levels_screen_test L385 and levels_shipped_test L320.

**The number shown is the one that applies:**
- An edit that is set aside shows the shipped limit and the diver's number in a neutral box.
- `applyingLimit` (level_dialog.dart L308) agrees with `editApplies` (frozen_copies.dart L130), which the rules use.
- A failed save changes nothing on the list.
- A level that is gone while its dialog is open says so, with no field (tested).

**Race exceptions found by probes** (fake editor whose write is held): see findings S1 and R3 to R5.

### 2. The settings
- **Name**: saved at each change. A name of spaces shows empty once the field is left (D43 (q)). Only the last write says how it went, and a failed save reverts the field when it is left, with the message.
  - Probe: a short flash of the old name after a slow save (finding S4).
- **Default unit**:
  - one unit: a sentence and no radio;
  - two or more: radios, and "None chosen" when none is chosen or the chosen one is not current (D40 (c));
  - archived or deleted meanwhile: the refusal is said in place (tested).
- **Theme and language**: drawn from `ShellSettings` through `context.select`, never from the end of a call (D45 (b)). They stay usable while loading, when the data cannot be opened and when a read fails. "Not kept" is said (D43 (i)).
- **The line on translations (TX9)**: under es, de and pl always, each in the language of its option; under the phone option only when the phone is in one of them.
- **Metric or Imperial**: neither is selected when not chosen. The note is under it.
  - `measurement_setting_readers_test.dart` names no requirement, as D44 (ae) asks.
  - grep: PLAT-30 and PLAT-31 appear in no test.
- **Archived units**: each one is listed under its own heading and opens `openUnit`.
  - On 47e4ac9, `UnitsRoutes.openArchivedUnits` (units_routes.dart L95) is called by nothing in lib/.
  - So after the two branches are merged, task I's `ArchivedUnitsScreen` cannot be reached (finding S2).

### 3. The frame as it must be used
- `SettingsViewModel` and `LevelsViewModel` (lists) extend `ReadingViewModel`. `LevelViewModel` (one row) extends `RowReadingViewModel`.
  - It has the required test: levels_view_model_test L93, "after gone, a signal and a new level that takes the same number show nothing new".
  - Fault F16 fails it.
- Both screens use `ScreenBar` with short titles ("Settings", "Cell levels").
- Refusals go through `refusalText`, `goneText` and `commonWriteFailed`, in neutral boxes.
- The two small tests of the frame:
  - screen_bar_test, "the title of the bar … header that names the route" (`isSemantics(isHeader, namesRoute)`);
  - screens_test L262, `expect(find.byType(AppBar), findsNothing)`.
  - The author reports X4 and F19 fail them. I did not rerun these two faults.

### 4. Requirements and their tests
| Requirement (requirements-reading.md) | Test that proves it |
|---|---|
| CHK-01a "Settings hold the user's name." (REQ L165) | settings_screen_test L136, L168, L183; settings_on_data_test L79 |
| CHK-01b "Settings hold the CCR units the user owns." | settings_screen_test L205, L238, L253; settings_on_data_test L142 |
| CHK-01c "Settings hold the default unit; if only one unit is owned it is the default one." | settings_screen_test L263, L274, L294; settings_on_data_test L142 |
| CHK-01d "Settings offer dark, light or system mode." | settings_screen_test L324 (three choices × phone light and dark, kept), L350 |
| CHK-01e "Settings hold the units (Metric / Imperial)." and PLAT-11 "Units are a setting: Metric or Imperial." (REQ L37) | settings_screen_test L370; settings_on_data_test L113 (each choice kept after a new start) |
| CHK-01f "Settings hold the language." | settings_screen_test L418, L431, L452, L470 |
| CELL-07b "They are a configuration option that the user can edit." (REQ L139) | levels_shipped_test L179. See finding S3 on the part it proves. |
| CELL-11c "The limit is a configurable setting." (REQ L146) | levels_shipped_test L240: LV1 changed through the screen moves `AgeDated.limitDate` and sets `editedByUser` |

- R11 is named "present behaviour, not decided" in two tests. Q2 and F14 (a) are named in levels_shipped_test L357.
- Gaps of the requirements trace that touch these screens: F14 (a) (the linearity is not editable), Q2 (LV8), R11 (which numbers a diver may type) and F8 (no draft notice on the editor). All are filed.

### 5. Faults
**From the author's 26 (12 run by me): every one makes at least one test fail.**
- F1 "the phone" as light: CHK-01d, plus the dark themes of level_dialog_layout_test.
- F3 the TX9 line in the app's language: the TX9 test.
- F5 a failed database hides the theme: the D45 (b) test.
- F6 not chosen drawn as Metric: the CHK-01e/PLAT-11 tests, screen and on data.
- F7b "none chosen" without its line: CHK-01c, screen and on data.
- F8 a reload overwrites typing: CHK-01a.
- F9b "-1" accepted: the "cannot be read" test.
- F10 equal-to-shipped stored as an edit: the screen test and the view model test.
- F11 a set-aside edit shown as applying: the "every row" test.
- F12 the linearity or an undecided level offered for change: the actions test and the Q2/F14 (a) shipped test.
- F16 `isGone` always false: the gone test.
- F18 the decimal mark taken from the app's language: the decimal mark test.

**My own 16 (one of the original 14 was a crash, one did not compile; I rewrote both): 13 fail at least one test, 3 fail none.**
- Caught:
  - M1 the dialog closes on a refusal: the refusal test and the shipped R11 test.
  - M2 the refusal is not said: the same two tests.
  - M3 three decimals: the 200% message cases of level_dialog_layout_test.
  - M4 months get the decimal keyboard: two dialog tests.
  - M7 "Back to the shipped value" hidden for a set-aside edit: two tests.
  - M9 "above" and "at or above" swapped: the "every row" test and CELL-11c.
  - M10 a warning drawn as critical: three tests.
  - M11 the limits of the part not read: three tests.
  - M12 the field starts with the shipped number instead of the one that applies: two tests.
  - M14 the dialog stays open after a save: six tests, CELL-07b among them.
  - N6 the set-aside notice shows the shipped number: the "every row" test.
  - N8 the "Shipped value" line hidden on the row: the "every row" test and CELL-07b.
  - N16 the decimal mark always a comma: four tests.
- **Not caught:**
  - M5: Save is never disabled while a save runs.
  - M13: `LevelViewModel.read` takes a gone exception for another kind or another number as "this level is gone".
  - N15: the dialog shows the number field for a level that becomes not editable (cell type undecided) while the dialog is open. The editor would still refuse the save with `levelNotDecided`.

### 6. The author's "Changes I need in files that are not mine"
1. **Move `phoneDecimalMark` to lib/ui/common**: right. D44 (o) asks for one shared helper. Task I shows no number and has no copy of it. The main session or the next small round of H does it, before M5.
2. **A link to task I's list of archived units**: right, and needed. See S2.
3. **A dialog case in screens_test**: the reason given is plausible: its contrast check over every Text would also read the screen dimmed under the barrier. Testing the top dialog in level_dialog_layout_test is acceptable for now. Whether screens_test checks only the top route is the main session's or the accessibility reviewer's choice, at the gate.
4. **The merge with task I** (the `_takes` list and the initial routes in app_navigation_test; the AppBar assertion): right, and mechanical. The main session does it.
5. **The texts on app-texts.md**: a content-drafter (D44 (a)).

## Must be corrected before the merge
None.

## Should be corrected, can come later

**S1. The dialog can save a number after the diver cancelled or left it** (lib/ui/levels/level_dialog.dart L120-141, L174-185). Probe with a held write:
- (A) Save, then "Cancel" while the save runs: the dialog closes, then `calls=[editNumber(1, 5)]`. Cancel stays enabled during the save.
- (B) Save, then back: "Leave without saving the number you typed?" is asked. "Leave" closes the dialog, then `calls=[editNumber(1, 5)]`. The sentence is false.
- (C) A save that fails after the dialog was closed is said nowhere.
- (D) Enter pressed during a save writes twice: `[editNumber(1, 5), editNumber(1, 5)]`. `onSubmitted` does not check `_saving`.

The window is one write, about 10 ms on the device database. The list then shows "Changed by you", so the diver can see it.

Correction: while `_saving`, disable "Cancel", make `onSubmitted` do nothing, and keep the pop blocked with no question, so the diver sees the outcome. Add a test with a held write (fault M5 survives today).

Where: the next small round of H, before the gate.

**S2. After the merge with task I, the list of archived units cannot be reached.** D44 (j) with O15 and O16: I writes the list, H links to it.
- On 47e4ac9, `UnitsRoutes.openArchivedUnits` has no caller in lib/.
- What a diver gets after the merge: in the settings, each archived unit is listed and opens its unit screen. Task I's `ArchivedUnitsScreen` is never shown.
- Smallest correction: in settings_screen.dart L290-298, replace the heading and the rows with one row "Archived units ({count})" whose `onTap` calls `UnitsRoutes.openArchivedUnits(context)`. Then rewrite settings_screen_test L238 to tap it and find `ArchivedUnitsScreen`.

Where: the main session, in the round that merges I, before the gate.

**S3. CELL-07b's test does not say which part of its sentence it proves** (levels_shipped_test L41-44, L179-182). It quotes L139 down to "with 3 limiting factors:".
- It proves the edit for one millivolt level; CELL-11c proves age.
- The linearity, the third factor, cannot be edited (D40 (i), while F14 (a) is open).
- D45 (q) wants the part said beside the name. Correction: add "the number of a decided level; the linearity is not editable while F14 (a) is open (present behaviour, not decided)".

Where: the next small round of H, or the gate.

**S4. The name field flashes the old name after a slow save** (settings_screen.dart L197-216). `_follow` runs on the notify at the end of the write, before the read that this write causes.
- Probe: "New" while the save runs, then "Kept" while the read runs, then "New".
- A diver who taps the field in that window types on top of the old name.
- Correction: in `_follow`, skip while the read caused by the last name write has not come back. For example, keep the last name written and do not replace the field with an older kept value until a read has followed.

Where: the next small round of H.

## Remarks
- **R1.** A minus sign gets "This number cannot be stored." (the editor's `numberNotStorable`), while "+3" gets "Only digits, with one comma or one point.". The map wanted "No minus sign.". This is for the texts reviewer.
- **R2.** The dialog field opens with the number that applies and the cursor at the end. Typing "10" without clearing gives "1210", which is a valid number of months and is saved. Selecting the whole text when the dialog opens would remove that trap. For the device pass.
- **R3.** If the shipped number changes while the dialog is open, the field keeps the old number. "Save" with nothing typed then stores it as the diver's edit (probe E: `calls=[editNumber(1, 7)]` with the shipped value now 6). This happens only on a reseed, which runs at start-up, so it cannot happen in practice today.
- **R4.** A level that is no longer shipped (a guard, out of reach with the shipped files) is drawn with its stored limit in its level colours, although the edit is set aside and the level applies to nothing (levels_screen.dart L242, `applyingLimit` L311).
- **R5.** Faults M13 and N15 survive (see point 5). Both are guards; the editor refuses anyway.
- **R6.** The header comment of levels_shipped_test says "No limit … is typed here". The CELL-11c test and the linearity test do type 12 and 75. They do it to check REQ L146 and L150, which is right, but the comment is wrong.
- **R7.** `settingsRemindersText` ("The application sends a notification…") is true only once wave 4 wires the scheduler. Wave 4 must also run the scheduler again on `DataArea.levels`: an edit of LV1 moves the limit dates (CELL-11c).
- **R8.** `settingsMeasurementNote` says "In this version" where REQ L37 says "In the first version". This is for the texts reviewer.

## What I did not review
- Task I.
- The accessibility of the screens, beyond reading the two frame tests.
- The wording of the 77 keys and their translations.
- level_dialog_layout_test beyond the faults it caught.
- The home screen (G), except one probe after an 18-digit edit. In that probe the home screen showed "No unit yet." after I had added a unit. I did not wait for its read, so I draw no conclusion from it.
- Anything on a device.

## Questions for Arnaud
None. R11 (which numbers a diver may type, "0 mV" among them) is already filed.
