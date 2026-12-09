# Review of round K6 (decision D76, letters (a) to (g))

## 1. What I reviewed
- **Commit:** d16346a1441451ba845b3c048374bbe9d0414bed (branch worktree-wf_6445f2a3-8ce-1). The round is `git diff eab1238 d16346a`: 27 files, +1373 / −58.
- **Checkout:** my own worktree `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_6445f2a3-8ce-2`, as a detached checkout. `git rev-parse --show-toplevel` gives that path, and `git rev-parse HEAD` gives d16346a1441451ba845b3c048374bbe9d0414bed.
- **Probes and planted faults:** run in a copy made with `git archive` at `/tmp/claude-1000/s/999080772659/scratchpad/rv-trip-k6/copy`. Its build and .dart_tool folders are deleted. The logs are in `rv-trip-k6/` (`check.log`, `release.log`, `probe_a.log`, `probe_sem.log`, `faults/*.log`).
- I did not call the advisor tool.

## 2. Checks
- **`git status --short` before tools/check.sh:** empty.
- **`bash tools/check.sh`** in my worktree: **exit 0**. Last lines:
  ```
  04:59 +6434 ~1: All tests passed!
  03:01 +10: All tests passed!   (integration tests on Linux)
  PASS
  exit=0
  ```
- **`git status --short` after:** empty. Nothing tracked changed.
- **`flutter build apk --release`** in my worktree: **exit 0**, `✓ Built build/app/outputs/flutter-apk/app-release.apk (69.3MB)`. I installed it nowhere.
  - `aapt2 dump badging` gives `application: label='CCR Checklist' icon='res/BW.xml'` at every density (160 to 65534), with minSdk 34.
  - `aapt2 dump xmltree res/BW.xml`: an `adaptive-icon` with background, foreground and monochrome.
  - `color/ic_launcher_background` is `#ff131313`. `drawable/ic_launcher_foreground` and `drawable/ic_launcher_monochrome` are both in the release.
- **pubspec.yaml, pubspec.lock, AndroidManifest.xml, build.gradle.kts:** `git diff --stat eab1238 d16346a` on them is empty. The manifest lines that check.sh pins are unchanged, and there is no new package.
- **Not run:** anything on a device (see "FOR THE DEVICE TESTER").

## 3. My lens, point by point

### (1) Each letter, and a test that fails without it
I planted 12 faults in my copy and put the file back after each. I ran 9 test files (the 4 new ones, timed_step_part_test, the 3 worksheet_part tests, abort_cancel_test). With no fault, all pass (F0, exit 0).

| Fault | Letter | Result |
|---|---|---|
| F1: no release before the sheet of a row | (a) | **caught**: 2 tests of focus_release_real_test (sheet closed outside, sheet closed by an answer) |
| F2: the Listener of the date releases nothing | (a) | **caught**: the date picker test |
| F3: no release before the menu of the bar | (a) | **caught**: 2 tests (menu, cancel dialog "Back") |
| F4: a text that is not a number hides "Required" | (b) | **caught**: the plain number field test |
| F5: spaces count as a value | (b) | **caught**: the text field of a step test |
| F6: the spoken "%" value loses its unit | (c) | **caught**: worksheet_lines_real_test |
| F7: the wide table also drops "%" | (c) | **caught**: worksheet_part_test, LIN-07 computed cells |
| F8: the cancel line for a run already gone | (d) | **caught**: closing_notices_test "already gone" |
| F9: the abort line after "go on" whatever the outcome (`if (_aborted)` removed in `_goOn`) | (d) | **NOT caught**: every test passes (see "Should be corrected" 1) |
| F10: the line is a `Semantics(container: true)` again, not merged | (g) | **caught**: 2 tests of worksheet_lines_real_test |
| F11: the reach lines also in a record | (e) | **caught**: 6 tests, including the new "no line in a record" |
| F12: the header location loses "Optional" | (b) | **caught**: the header location test |

How each letter is done:
- **(a):** `releaseFieldFocus()` (run_fields.dart:804) is called before the sheet (run_rows.dart:430), the menu of the bar (run_closing_menu.dart:65) and the big button (complete_button.dart:91). The date picker is covered by a `Listener` on the date field (run_rows.dart:821). This is what D76 (a) asks.
- **(b):** `requirementText` returns null when `holdsValue`. For the number field, `holdsValue` means `_parse(text).value != null`. That is the same as `isAccepted`: typed_decimal_parser.dart:74 defines `isAccepted => value != null`. So a text that is refused, as "not a number yet" or as "too many decimals", keeps both its requirement and its own line. For the text field, `holdsValue` means `trim().isNotEmpty`.
- **(c), (d), (e), (g):** each is done as D76 says.

### (2) Nothing that a run records or judges has changed
- I read every hunk under lib/. No save call changed: `_changed`, `_save`, `rows.save`, `runWrite`, and the abort and cancel writes are the same.
- No number, comparison or rounding changed:
  - (c) swaps `numberWithUnit` for `partNumber` in what is drawn only.
  - `numberWithUnit` itself calls `partNumber(number, mark)` (part_texts.dart:104), so the digits are the same.
  - The spoken label still uses `shown`, with the unit.
- No judgement changed:
  - `slot.blocksCompletion` still draws `runMissing`.
  - The line "not a number yet" (`typedNotANumber`) is untouched.
  - `RunJudgements` is untouched.
- The abort and cancel dialogs gain only a flag and a SnackBar. The switch on the outcomes is unchanged.

### (3) Letter (a), my own probe
Test file `test/rv/probe_a_test.dart` in my copy: the real shipped list, the real routes, 412 x 915 with a 48 dp bar. All 3 probes pass.
- **a1: a write still held when the sheet opens.**
  - I set `holdWrites`, typed `12.5` in the first number field (R4) and opened a step's ⋮ sheet at once, with the write still held. Then I closed the sheet by a touch outside and released the write.
  - The saves of the fake hold `saveNumber(41, sidewinder.R4, sidewinder.V1, …, 12.5, …)`, and the field still shows 12.5.
  - The list did not move, and no field has the focus afterwards.
- **a2: the list dragged far, then the menu of the bar.**
  - I typed `13.25` with the write held, then dragged the list 6 × 700 px (pixels = 4572, and the field still had the focus).
  - I opened the menu of the bar and closed it outside. The list did not move, the focus is gone, and after the release `13.25` is saved and shown.
  - My last step there, a far sheet, hit an off-screen widget: tapping it did nothing, so it proves nothing. The implementer's test covers the far sheet.
- **a3: a touch on the date field itself.** The diver name was focused and typed, then I touched the date field. The focus is in the date field (`true`), nothing is lost, and the name is still shown.
- **Date picker and big button:** covered by the implementer's tests, which I read. F2 proves that the date test needs the Listener.

### (4) Letter (f), the icon
- The release build compiles: exit 0, and the APK holds the adaptive icon (details in section 2).
- The manifest is unchanged, there is no new package, and pubspec.lock is unchanged.
- **The vectors.** I rendered the path data with inkscape (`rv-trip-k6/icon.png`), with the 66 dp safe circle drawn in red.
  - It shows a light grey (#E2E2E2) rounded square outline with a check mark inside, on near-black (#131313), centred.
  - The farthest corner of the stroke is about 28.3 dp from the centre, inside the 33 dp radius.
  - The monochrome layer has the same paths in white.
  - There is no text, no diving symbol and no manufacturer mark.
- **The density PNGs are still there.** On minSdk 34 the `anydpi` XML wins at every density in the release APK, so they are dead weight, not a defect.

### (5) What a screen reader hears
`test/rv/probe_sem_test.dart` printed the whole semantics tree in traversal order, empty nodes included (`probe_sem.log`).
- **R11, state ready, empty:** cell 1 is `"Step 4, Cell 1, column MV, mV, Required"` (the text field), then `"Cell 1, column / .21: empty"`, `"Cell 1, column Actual: nothing entered"`, `"Cell 1, column %: empty"`. Each is one node, marked `merge boundary`, with a height of 24. The empty cells are heard now, so the K5 regression is fixed.
- **R11 after typing 10.5:** the field's label is `"Step 4, Cell 1, column MV, mV"` with value `"10.5"`. "Required" is dropped both while focused and after unfocus. The other lines are unchanged, once each.
- **R42, state running:**
  - `"Cell 1, column MV: 10.5 mV"`, `"… / .21: not shown"` and `"… %: 94.40%"`: one merged node each.
  - The unit is heard once.
  - "MV:" is never a node of its own.
  - The info on the manufacture date is its own node.
- **Timed step 26:** "Duration: 60 s, maximum.", the button "Start the timer of step 26", then one node "The phone will alert at the end of a timer, also when it is locked or the application is in the background.". It is once per step, and not doubled.
- **After an abort:** the unit screen, then one node with `flags: isLiveRegion`, label "The checklist is aborted and is kept in the past checklists.". It is heard once.
- Nothing is dropped and nothing is doubled.

### (6) The texts
Each English sentence says no more than the line of REQUIREMENTS.md it quotes:
- **`timerReachAlertsWhenLocked`:**
  - "The phone will alert at the end of a timer, also when it is locked or the application is in the background."
  - REQUIREMENTS.md line 92: "The phone also alerts when the application is in the background or the phone is locked."
- **`closingAbortedNotice`:**
  - "The checklist is aborted and is kept in the past checklists."
  - Line 173: "An aborted checklist is kept in the history and is immutable like a completed one."
  - "Past checklists" is `historyTitle`.
- **`closingCancelledNotice`:**
  - "The checklist is cancelled and is not recorded."
  - Line 168: "a cancelled checklist is not recorded, and so it is not in the statistics."

The five languages all have the three keys; the check of the translations in check.sh passes. Each one carries the draft mark. The de, es and pl descriptions also carry the "to be reviewed by independent agents" mark; fr follows the existing fr pattern. The verbs match each language's existing titles:
- fr: abandonner / annuler
- de: abbrechen / verwerfen
- es: abortar / cancelar
- pl: przerwać / anulować

### (7) Nothing else changed
- Every hunk belongs to a letter. The removed `texts` variable in `_HeaderRow` is part of (b).
- `integration_test/` is unchanged, and the integration test of the outcomes passed inside check.sh.
- **The one existing test changed**, timed_step_part_test.dart (the D63 (f) loop):
  - `alertsWhenLocked => null` becomes `=> en.timerReachAlertsWhenLocked`.
  - The early `findsNothing` return is removed: it is now replaced by `find.text(said), findsOneWidget`.
  - A `return` is added before the switch to alertsWhenLocked, which would be a no-op switch.
  - A new assertion, `findsOneWidget` for the will-alert line, is added after the switch.
  - Reason: D76 (e) reverses the old expectation. No assertion is weakened.

### (8) My faults
See the table under (1): 12 faults, 11 caught, F9 not caught.

### The pictures (I opened each with Read)
- **k6-worksheet-typed.png:** "Linearity Worksheet".
  - Each of cells 1 to 3 shows a field "MV" holding "10.5 mV" with no "Required" under it.
  - Then the lines "/ .21: —", "Actual: 47.2 mV" and "%: 94.40", with no second %.
  - Each cell has the blue info "Its manufacture date is missing…".
  - Nothing is cut except the list end at the bottom edge.
- **k6-timer-will-alert.png:** step 26, "Perform negative check on air (should hold .18/.19)", "Not answered", "Duration: 60 s, maximum.", a black "Start timer" button, then a plain three-line text "The phone will alert at the end of a timer, also when it is locked or the application is in the background." with no box and no icon. Steps 27 and 28 follow.
- **k6-unit-after-abort.png:** the unit screen of the fixture ("Fixture unit 1", its cells and buttons). A dark SnackBar at the bottom reads "The checklist is aborted and is kept in the past checklists." It covers the lower half of "Delete the unit", and its padding reaches into the 48 dp bar area.
- **k6-home-after-cancel.png:** the home screen of the fixture data, with a dark SnackBar "The checklist is cancelled and is not recorded." at the bottom.
- These are renders of the test framework, not device photographs.

## Must be corrected before the merge
None. Nothing found makes a diver see or record something wrong, lose what he typed, or be unable to use a screen.

## Should be corrected (later)
1. **(d) The abort line after "go on" is not tested** (F9 passes every test).
   - Today `_goOn` shows the line only when `_aborted` is true, which is correct (abort_dialog.dart:551).
   - But removing that guard, so that "aborted" would be said after a run that was closed or gone meanwhile, breaks no test.
   - **Correction:** add a test in closing_notices_test.dart where the abort outcome is `RunAlreadyClosed` or `RunGone`, the diver touches "go on", and the screen that follows has no `closingNotice`.
2. **(f) The small icon of the notifications.**
   - `plugin_notifications.dart:35` still names `@mipmap/ic_launcher`, which now resolves to the adaptive icon with its opaque #131313 background. Android draws a small icon from its alpha only, so it will probably show as a filled shape.
   - **Correction (after the device picture):** give the notifications a vector of their own (`@drawable/ic_notification`, the monochrome paths). Change the constant, `res/raw/keep.xml`, and test/platform/notifications/notifications_test.dart:1326.
3. **(a) A drag that starts on the date field closes the keyboard of another field.**
   - The `Listener` releases the focus at any pointer-down on the date area (run_rows.dart:821), so a scroll that begins there also drops the focus.
   - Nothing is lost: the field saves at each change.
   - **Correction:** release on the tap of the calendar button only, for example a `GestureDetector`/`TapRegion` on that button. That needs the lib/widgets field to expose a hook.
4. **(d) The SnackBar covers the bottom of the unit screen for about 4 s** (the "Delete the unit" button in the picture). The SnackBar has no action, so a touch there does nothing until it goes.
   - **Correction:** show it as `SnackBarBehavior.floating` with a margin, or let a touch dismiss it.
5. **The densities' PNGs** under mipmap-*dpi are unused on minSdk 34.
   - **Correction:** remove them in a later round. The release build now exists to prove that the icon still resolves.
6. **The 24 px shift at the end of the list** after "back" from the final confirmation. The implementer saw it also with no focus, and the big-button test tolerates it. Look at it in a later round.

## FOR THE DEVICE TESTER (Pixel-8a-width device, phone-width; I started no device)
1. **First, before the package goes to Arnaud: a timer notification still posts and alerts.**
   - With notifications and Alarms & reminders allowed, start a timer (step 26), lock the phone, and wait for the end.
   - Photograph the notification and its small icon in the status bar and in the shade. Do the same for a cell reminder.
   - The resource of their small icon changed to an adaptive icon.
2. **(f)** Photograph:
   - the launcher icon;
   - the themed icon (Wallpaper and style → themed icons);
   - the app switcher;
   - the app info screen.
3. **(a)** With the real keyboard up:
   - Type the diver name, scroll past step 33, then open and close a step's ⋮ sheet, the ⋮ menu of the bar, Cancel → "Back to the checklist", and the big button → back. The list must not move, and the keyboard must close.
   - Type a free note, scroll to the top, open the calendar and cancel it.
   - Start a drag on the date field while another field has the keyboard, and say what happens.
   - Photograph before and after each.
4. **(b)**
   - Step 4: "Required" goes under a typed reading and comes back when it is emptied.
   - Type "12.5." and leave the field: "Required" and "Not a number yet" both show.
   - Header Location: "Optional" behaves the same way.
   - With TalkBack, a filled field's name has no "Required".
5. **(c)** Fill steps 4 and 30/33:
   - the "%" lines read "%: 94.40", with a single % sign;
   - the "MV:" lines keep "mV";
   - in landscape or on a wide screen, the table cells keep "94.40%".
6. **(d)**
   - Abort from ⋮: the unit screen shows the line, which goes away by itself.
   - Cancel a new run: the home screen shows the cancel line.
   - Complete a run: no line.
   - With TalkBack, each line is announced once.
7. **(e)**
   - Steps 26, 28 and 37 show "The phone will alert…" under Start timer when both permissions are allowed.
   - Refuse exact alarms: the grey box replaces it.
   - It is absent in a record.
8. **(g)** TalkBack on step 4 before any reading: "Cell 1, column / .21: empty", "… Actual: nothing entered" and "… %: empty", each one stop, once.

## Questions for Arnaud
None.

## What I did not review
- Anything on a device: notifications, the real keyboard, TalkBack, and the launcher icon.
- The requirements trace and the coverage rows: this round is not a milestone. check.sh's "gates already met still hold" passed.

## Verdict
**merge.** All seven letters are done as D76 says, and nothing that a run records or judges has changed. Eleven of my twelve faults are caught; the twelfth (F9) is a missing test, not a defect. The device check of the notification icon (item 1 for the device tester) should be done before Arnaud installs it.
