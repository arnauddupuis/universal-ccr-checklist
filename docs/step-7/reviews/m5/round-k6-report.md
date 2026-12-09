## Round K6 (decision D76, (a) to (g)): report

All seven letters are done and committed. `tools/check.sh` exits 0 on my last commit, d16346a, and the tree is clean. I did not call the advisor tool.

### Seams I changed
None.
- `runs_repository.dart`, `run_view.dart`, `run_row_parts.dart` (including `RunNumberFieldRequest`), `timer_alerts.dart`, the route arguments, and the constructors of `CompleteButton` and `RunClosingMenu` are untouched.
- No file of lib/ui imports `timer_model.dart`.
- Two changes that are not seams:
  - `requirementText` now returns `String?` and has a new named parameter `holdsValue` (default false).
  - `RunTextField.requirement` is now a `Decided<bool>?` (what the sheet decides), with a new optional `step`. It used to be a ready-made string.

### tools/check.sh
- **Before any change (eab1238, new worktree):** exit 0. Unit tests `04:44 +6406 ~1: All tests passed!`; integration tests on Linux `02:46 +10: All tests passed!`; then `PASS`.
- **On my last commit d16346a, tree clean:** exit 0. The last lines:
  ```
  04:37 +6434 ~1: All tests passed!
  02:03 +10: All tests passed!      (integration tests on Linux, outcomes_test.dart included)
  PASS
  exit=0
  ```
- **The other command, `flutter build apk --debug`:** exit 0, `✓ Built build/app/outputs/flutter-apk/app-debug.apk`.

### Worktree, branch and commits
- Worktree: /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_6445f2a3-8ce-1
- Branch: worktree-wf_6445f2a3-8ce-1, started from eab1238. The checks at the start passed: `--show-toplevel` is the worktree, and eab1238 and main are ancestors of HEAD.
- Commits, in order:
  - 69904e1 (b)
  - 9709430 (a)
  - bdf8d23 (c) and (g)
  - ec2c1c3 (e), with the texts of (d)
  - c5c5afe (d)
  - bb58f0e (f)
  - 3389601 (e): the line made plain, after looking at the picture
  - d16346a: the four pictures
- `git status --short`: empty.

### (a) A menu that closes no longer moves the list: done (9709430)
- **What I built:** a new function, `releaseFieldFocus()` in lib/ui/run/run_fields.dart. If the primary focus is in a text field, it unfocuses it. It is called before each of these opens:
  - the sheet of the other answers (`_otherAnswers`, run_rows.dart);
  - the menu of the bar and its dialogs (`RunClosingMenu._open`);
  - the big button and what it opens (`CompleteButton._touched`);
  - the date picker. That picker is in lib/widgets, which is not my file. So `RunDateTime` wraps the date field in a `Listener` with a non-focusable `Focus`: a pointer-down there releases a field elsewhere in the list, but not the date's own field.
- **Where "already saved" is true:** every field of the screen saves at each change.
  - `RunNumberField._changed` → `_save`, and `RunTextField._changed` → `widget.save` (run_fields.dart).
  - `RunDateTime._dateChanged` and `_timeChanged` save as soon as the text reads as a date or a time.
  - One exception: a date or time half typed is not saved. Losing the focus then shows its error.
- **Tests** (test/ui/run/focus_release_real_test.dart, real Sidewinder list, 412 x 915 with a 48 bar). A header field is typed and keeps the focus; the list is dragged more than two screens down. Then:
  - the sheet of a far step is closed by a touch outside;
  - the same sheet is closed by an answer;
  - the menu of the bar is closed;
  - the cancel dialog is left by "Back";
  - the free notes are focused, the list goes to the top, and the date picker is cancelled;
  - the big button is touched, then back.
  - In each case the list has not moved and no field has the focus.
  - One more test: what the field held is saved (`saveRunText`) and still shown.
- **Observed, not part of this letter:** back from the final confirmation, the end of the list moves by 24 px. It does so also when no field ever had the focus (I checked by unfocusing before the big button). That test therefore checks that the big button is whole in view and that the list did not jump a screen or more.
- **Fault F1** (no unfocus): 6 tests fail, for example `Expected: <16226.0> Actual: <12.0>` (the list back at the field).

### (b) "Required" is said only while the value is missing: done (69904e1)
- `requirementText(..., holdsValue:)` is still the one place. It returns null when the field holds a value.
  - **Number field (plain and bare):** a value is a non-empty text that parses as a number. A text that is not yet a number keeps "Required" and its line "not a number yet".
  - **Text field:** a value is a non-blank text. Blank counts as missing, as in lib/rules/completion.dart (`_hasText`).
  - When null, nothing is drawn and the spoken name drops the words.
  - The header's location and buddy now pass `Known(false)`, so "Optional" follows the same rule.
- **Tests** (test/ui/run/run_requirement_filled_test.dart): the function itself, then each kind of field, empty, filled and emptied again, drawn and heard (from the label of the field's node in the semantics tree):
  - the plain number field, including a text that is not a number;
  - the number field and the text field of an optional step not answered;
  - the text field of a step, including spaces only;
  - the header location ("Optional");
  - the bare field of the worksheet drawn cell by cell.
- **Fault F2** ("Required" under a filled field): 6 tests fail, for example `Expected: null Actual: 'Required'` and `Expected: <0> Actual: <1>`.

### (c) A line of the worksheet does not repeat the sign of its unit: done (bdf8d23)
- **The rule:** in a line "heading: value" of the worksheet drawn cell by cell, a computed value whose column heading, trimmed, equals `unitSymbol` of its unit is drawn with `partNumber` and no symbol. What a screen reader hears keeps `numberWithUnit`, so the unit is said once.
- **Where it applies:** on the shipped list only "%" (C4) is its own unit. "MV" and "Actual" are not "mV", so "MV: 10.5 mV" stays.
- **A limit:** a typed read-only value is drawn by the shared field through the seam `RunNumberFieldRequest`, so it keeps its unit. No typed column of the shipped list has its unit as its heading.
- **The wide-screen table:** unchanged, as the brief allows. Its heading row shows "%" once (`_heading` skips the unit line when it equals the label), and its cells show "94.40%".
- **Tests** (test/ui/run/parts/worksheet_lines_real_test.dart, real list, state `running`):
  - the % line draws "94.40" and the tree has one node "Cell n, column %: 94.40%";
  - the readings in air in the oxygen row end with " mV".
- **Fault F3** (sign repeated): `Expected: '94.40' Actual: '94.40%'`.

### (d) A word after an abort and after a cancel: done (texts in ec2c1c3, code in c5c5afe)
- **How the line is shown:** the M4 screens have no notice of their own after a save; they say nothing. So I wrote `showClosingNotice` in closing_texts.dart. It shows a SnackBar on the application's shared ScaffoldMessenger. It goes away by itself, and the SnackBar is a live region.
- **Where it is called:**
  - **Abort:** the dialog calls it when it goes to the unit, also through the "go on" button after a reason that could not be kept. Only when this dialog aborted the run (`RunAborted`).
  - **Cancel:** the dialog calls it when it goes home, only for `RunCancelled`.
  - Nothing after a completion, nor for a run already gone.
- **No change in lib/ui/home or unit_screen.dart.**
- **Tests** (test/ui/run_closing/closing_notices_test.dart):
  - after an abort, the line is on the UnitScreen, heard once, gone after 10 s, and the cancel line and the bubble-check line are absent;
  - an abort whose reason was not kept gives the line after "go on";
  - after a cancel, the line is on the HomeScreen, heard once, gone after 10 s;
  - a run already gone at the cancel gives no line;
  - a completion gives no line.
- **The integration test of the outcomes passes** inside check.sh. I changed no line of it.
- **Fault F4** (no line after an abort): `Found 0 widgets with key [<'closingNotice'>]`.
- **Fault F5** (the cancel line after an abort): `Found 0 widgets with text "The checklist is aborted and is kept…"`.

### (e) A line that says the phone will alert: done (ec2c1c3, then 3389601)
- **What it does:** `_ReachLine` now shows, for `alertsWhenLocked`, the line `timerReachAlertsWhenLocked`, with key `timerReach`, in the same place.
- **A change after the picture:** first I used the neutral NoticeBox. The picture showed its "?" icon, which `neutralIcon` reserves for what cannot be judged. So it became a plain line in bodyLarge, the style of the part's text.
- **Where it is not shown:** in a record (readOnly), and for a timer that the application cannot run. `_ReachLine` is drawn only in `_timed`, for a `TimedRow` that is not read-only.
- **Tests** (timed_step_part_test.dart, new group "decision D76 (e)"):
  - the four states: always one line; the will-alert line only for `alertsWhenLocked`, as a plain Text, heard once (semantics tree); the three other states keep their neutral NoticeBox;
  - no line in a record;
  - no line for `TimerNotDecided`.
- **Fault F6** (the will-alert line when exact alarms are refused): 2 tests fail, `Found 1 widget with text "The phone will alert at the end of a timer,…" Which: means one was found but none were expected`.

### (f) The icon of the application: done (bb58f0e)
- **Files added:**
  - `res/mipmap-anydpi-v26/ic_launcher.xml`: an adaptive icon with background `@color/ic_launcher_background`, foreground `@drawable/ic_launcher_foreground` and monochrome `@drawable/ic_launcher_monochrome`;
  - `res/values/ic_launcher_colors.xml`;
  - `res/drawable/ic_launcher_foreground.xml` and `res/drawable/ic_launcher_monochrome.xml`: two vectors of 108 dp, a rounded square box with a tick, inside the 66 dp safe circle.
- **The colours:** I printed them from `AppThemes.dark.colorScheme` with a temporary test, deleted afterwards. surface is 0xFF131313 (the background); onSurface is 0xFFE2E2E2 (the stroke). The monochrome layer is white.
- **What did not change:** no package, pubspec.lock untouched, and the manifest untouched (it keeps `android:icon="@mipmap/ic_launcher"`).
- **The density PNGs are kept.** Removing them needs a release build to prove it, and my task allowed only the debug build. On minSdk 34 they are never used: `aapt2 dump badging` on the debug APK gives `application: label='CCR Checklist' icon='res/mipmap-anydpi-v26/ic_launcher.xml'` at every density (160 to 640 and 65534).
- **How I looked at it:** I rendered an SVG with the same path data using inkscape (/tmp/claude-1000/s/999080772659/scratchpad/trip-k6/icon/icon.png) and looked at it with Read. A light box with a tick, centred on #131313, whole inside the safe circle and inside a round mask.
- **The notifications:** they still name `@mipmap/ic_launcher` (lib/platform/notifications/plugin_notifications.dart:35; res/raw/keep.xml). That name now resolves to the adaptive icon, so their small icon is drawn from the new icon. I did not check how Android draws an adaptive icon as a small icon; the device tester must photograph it. See "Changes needed in shared files".

### (g) A screen reader hears an empty cell of the worksheet: done (bdf8d23)
- **The change:** `_columnLine` is now a `MergeSemantics` (it was a container with explicit child nodes). The excluded heading stays out. The value's label already names the cell, the column and the value ("…: empty", "…: nothing entered", "…: 94.40%").
- **Why it fixes the empty cell:** an empty value's box has no height, and Flutter drops such a node only when it is not merged (`isInvisible => !isMergedIntoParent && rect.isEmpty`).
- **Tests:** they walk the semantics tree from the root and keep only nodes reachable from it, inside the part of the row.
  - State `ready`, row R11: for every cell, "/ .21: empty", "Actual: nothing entered" and "%: empty" are each one node.
  - State `running`, row R42: each "MV" line is one node, with `mergeAllDescendantsIntoThisNode` true, and "MV:" is never a node of its own.
- **Fault F7** (the K5 semantics back): `Expected: an object with length of <1> Actual: WhereIterable<SemanticsNode>:[]`, and `Expected: true Actual: <false>`.

### Faults, all caught
Each fault was planted in my scratch copy and the file put back afterwards. The script and the full output are /tmp/claude-1000/s/999080772659/scratchpad/trip-k6/faults.py and faults.log; each fault and what it printed is under its letter above.

### The pictures, and what I saw
- **How they were made:** a test in my scratch copy pumped the real routes on the real shipped list, at 412 x 915 with a bottom bar of 48, in the Roboto and Material Icons of the SDK. I looked at each with Read.
- **The four committed**, in docs/step-7/trip-device-run/:
  - `k6-worksheet-typed.png`: R11 with readings typed. Each cell shows "MV 10.5 mV" with no "Required" under it, then "/ .21: —", "Actual: 47.2 mV", "%: 94.40", and the info of the missing manufacture date.
  - `k6-timer-will-alert.png`: step 26 (negative check). "Duration: 60 s, maximum.", the Start timer button, then a plain line "The phone will alert at the end of a timer, also when it is locked or the application is in the background."
  - `k6-unit-after-abort.png`: the unit screen ("Fixture unit 1", its cells and buttons) with a dark bar at the bottom: "The checklist is aborted and is kept in the past checklists."
  - `k6-home-after-cancel.png`: the home screen with "The checklist is cancelled and is not recorded."
- **Also looked at, not committed:** in R42 cell 3, "Actual 47.2 mV" has no Required, and "MV: 10.5 mV" keeps its unit. The worksheet end still shows the grey box for "/ .21" and the two blue infos.
- **Nothing cut or squeezed.** The SnackBar reaches into the 48 px bar area, which is its own padding.

### Existing tests corrected
test/ui/run/parts/timed_step_part_test.dart, the test "the line that says when the phone will NOT alert, always, for $reach (decision D63 (f))". Reason: D76 (e) now says something for `alertsWhenLocked`.
- `TimerAlertReach.alertsWhenLocked => null` became `=> en.timerReachAlertsWhenLocked`.
- The block `if (said == null) { expect(timerReach findsNothing); return; }` is removed.
- Before the switch to `alertsWhenLocked` at the end, `if (reach == alertsWhenLocked) return;` is added.
- After that switch, the new line is expected in place of the old one.
- No assertion was weakened.

No other existing test changed. integration_test/outcomes_test.dart is unchanged.

### New texts (drafts, five languages)
Each new key comes after the last key of its prefix and carries the draft mark. In de, es and pl the description says the translation is to be reviewed by independent agents. The English descriptions quote REQUIREMENTS.md.
- **`timerReachAlertsWhenLocked`** (line 92):
  - en: "The phone will alert at the end of a timer, also when it is locked or the application is in the background."
  - fr: "Le téléphone alertera à la fin d'un minuteur, même s'il est verrouillé ou si l'application est en arrière-plan."
  - de: "Das Telefon wird am Ende eines Timers alarmieren, auch wenn es gesperrt ist oder die Anwendung im Hintergrund läuft."
  - es: "El teléfono avisará al final de un temporizador, también si está bloqueado o la aplicación está en segundo plano."
  - pl: "Telefon zaalarmuje na końcu minutnika, także gdy jest zablokowany lub aplikacja działa w tle."
- **`closingAbortedNotice`** (line 173; "past checklists" is the application's name of the history, `historyTitle`):
  - en: "The checklist is aborted and is kept in the past checklists."
  - fr: "La checklist est abandonnée et est conservée dans les checklists passées."
  - de: "Die Checkliste ist abgebrochen und wird in den früheren Checklisten aufbewahrt."
  - es: "La lista de comprobación está abortada y se conserva en las listas anteriores."
  - pl: "Lista kontrolna została przerwana i jest przechowywana w poprzednich listach."
- **`closingCancelledNotice`** (line 168):
  - en: "The checklist is cancelled and is not recorded."
  - fr: "La checklist est annulée et n'est pas enregistrée."
  - de: "Die Checkliste ist verworfen und wird nicht gespeichert."
  - es: "La lista de comprobación está cancelada y no se registra."
  - pl: "Lista kontrolna została anulowana i nie jest zapisywana."

No existing text was changed.

### FOR THE DEVICE TESTER
1. **(a)**
   - Type in the diver name at the top and keep the keyboard up. Scroll far down, to step 33 or later.
   - Open and close a step's ⋮ sheet: the list must not move, and the keyboard closes. Do the same with the ⋮ menu of the bar (close it outside), and with Cancel → "Back to the checklist".
   - Type a free note, scroll to the top, open the calendar of the date and cancel it: the list stays at the top.
   - Photograph before and after each.
2. **(b)**
   - On the worksheet of step 4 (R11), type a reading in cell 1: "Required" goes, and comes back when emptied.
   - Type "12.5." (not a number) and leave the field: "Required" and "Not a number yet…" both show.
   - Do the same with a text value and the header Location ("Optional").
   - With TalkBack, the filled field's name has no "Required".
3. **(c)** Fill all the air readings (step 4) and the oxygen readings (step 33). The "%" lines read "%: 94.40", with no second %. The "MV:" lines keep "mV".
4. **(d)**
   - Abort from the ⋮ menu: the unit screen shows the dark line "The checklist is aborted…", and it goes away by itself.
   - Start a new run and cancel it: the home screen shows "The checklist is cancelled and is not recorded."
   - Complete a run: no line.
   - Photograph each.
5. **(e)**
   - With notifications and Alarms & reminders allowed, steps 26, 28 and 37 show the line "The phone will alert…" under Start timer.
   - Refuse exact alarms: the grey box "will not alert" replaces it.
   - Not shown in a record.
6. **(f)**
   - Photograph the launcher (box with a tick on near-black), the themed icon (Settings → Wallpaper → themed icons), the app switcher, and a timer notification and a cell reminder notification. Those two use the same resource name.
   - Say how the small icon of the notifications looks.
7. **(g)** With TalkBack on the step 4 worksheet before any reading, swipe through cell 1. You should hear "Cell 1, column / .21: empty", "Cell 1, column Actual: nothing entered" and "Cell 1, column %: empty", each once, as one stop per line.

### Decisions taken (presentation, D20)
- **The date picker:** it is in lib/widgets, not mine. The release happens at the pointer-down on the date field's area, unless the date field itself has the focus.
- **The notice:** the application has no short notice of its own, so it is a SnackBar of the shared messenger with the default duration. It goes away by itself; I added no dismissal at the next touch.
- **When the notice is shown:**
  - only when this dialog aborted (`RunAborted`) or cancelled (`RunCancelled`) the run, not for a run already gone or closed;
  - also after "go on", when the reason could not be kept.
- **The wording:** "past checklists", the application's name of the history (`historyTitle`), says where the run is kept.
- **The will-alert line:** a plain text line, not the neutral NoticeBox, whose "?" icon means "cannot be judged".
- **"Holds a value":** a text field holding only spaces is missing, as the rules count it.
- **The icon:** a stroke of 5 and 5.5 on a 108 viewport; the box is 40 dp with a corner radius of 6; the monochrome layer copies the shapes.
- **The icon PNGs:** kept, not removed.

### What I did not do
- No release build, so the density PNGs were not removed.
- No device.
- No change to plugin_notifications.dart (not my file).
- (c) for a typed read-only value whose heading is its unit symbol: it would need the `RunNumberFieldRequest` seam. No such column exists on the shipped list.
- The SnackBar does not go away at a touch elsewhere.
- I did not look at the 24 px shift at the end of the list after back from the confirmation, which happens also with no focus.

**Scratch:** /tmp/claude-1000/s/999080772659/scratchpad/trip-k6 holds:
- the copy, without build or .dart_tool, with the picture test test/k6_pictures_test.dart;
- the pictures and the icon render;
- the faults script and its log, and the two check logs.

### Changes needed in shared files
- **lib/platform/notifications/plugin_notifications.dart:35** (`icon = '@mipmap/ic_launcher'`), together with **res/raw/keep.xml**. If the device shows a filled shape as the small icon of the notifications, give them a monochrome vector of their own, for example `@drawable/ic_notification`, the same paths as ic_launcher_monochrome.xml. Change the constant and the keep line, and correct test/platform/notifications/notifications_test.dart:1326 (`'defaultIcon': '@mipmap/ic_launcher'`).
- I did not make this change; it waits for the device picture.

### Questions for Arnaud
None.
