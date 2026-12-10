## Task G2 (D93): the five corrections are built and `tools/check.sh` exits 0 on the last commit

The tree is clean. No seam was changed. No schema, file format, rule, content sheet or l10n file was touched, and no text a diver reads changed. The advisor tool was not used.

### Setup checks
- **Worktree:** `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_e78c895b-7f4-2`.
- **Branch:** `worktree-wf_e78c895b-7f4-2`, started at cceed20. `git merge-base --is-ancestor cceed20 HEAD` exited 0.
- **Main has moved on:** `main` is now 69bd630, one handoff-only commit after cceed20 ("Handoff: task G runs"). So `--is-ancestor main HEAD` exits 1, but the task told me to cut from cceed20.
- **Check before any change:** `09:17 +7638 ~1: All tests passed!`, coverage 97.13%, integration tests on Linux `02:52 +10: All tests passed!`, `PASS`, **EXIT=0**.
- **Check on the last commit (c367241):** `06:33 +7655 ~1: All tests passed!`, 246 suites, coverage 97.14% (19091 of 19654 lines), integration tests `02:07 +10: All tests passed!`, `PASS`, **EXIT=0**.
- **`git status --short`:** empty.

### Commits (on my branch only)
| Commit | Content |
|---|---|
| f6b46cc | (1) test: a retired reminder list is kept out |
| a7e0732 | (2) Reset of the free timer moved away from Stop; ticker test |
| d33f066 | (3) room and a line above the reminder lists; undecided section title |
| a9a23a4 | (4) the "version only on the About tab" guard |
| 1e8740f | About tab tests (Sidewinder: no empty node, merged documents, gaps) |
| a069c48 | D62 (g): `stop()` waits for the pass in progress |
| 6320607 | (5) the device procedure of `timer_background_test` |
| c367241 | four pictures |

### Premises of the map, checked first
None was false.
- **Retired lists:** the catalogue already keeps them out. `lib/data/repositories/catalogue_repository.dart` L487 (`model.retired`) and L492–494 (`d.origin != Origin.shipped || d.retired || d.kind != DefinitionKind.reminder`). So (1) needed only the test.
- **D71 (b):** `integration_test/timer_background_test.dart` was unchanged since before the device run, and its header told the tester to `adb install -r` before "observe". `docs/step-7/trip-device-run.md` "What failed" 6 logs `notification_canceled … 2000100001` at the package replace.
- **D62 (g):** no test of `stop()` existed. `stop()` is at `lib/startup/cell_reminders_wiring.dart` L230–242.
- **Gate test of M4:** `_Run.launch` (`integration_test/cell_notification_test.dart` ~L184) returns no run when `started.ready` or `until` fails, so `finally { await run?.stop(); }` cannot stop it. The fake phone keeps its pending alarms across the three starts. Both D62 (g) items on this file are still open.

### My table of the review points

**wave-2-review-e.md, "Should be corrected"**
1. Retired reminder list → **correction (1)**, f6b46cc. The test seeds a newer version, then a file without the list, then a file without the model, all through the real seeding (`ReminderData.reseed`). It expects only the current list from `reminderListsOfUnit`, `reminderListOfUnit` and `remindersAfterCompletion`.
   - Planted fault 3 (`d.retired` check removed): fails with `Expected ['rem.L2','rem.L3','rem.L5'] Actual ['rem.L2','rem.L2','rem.L3','rem.L5']`.
   - Planted fault "model.retired check removed": no test fails. The seeding retires the lists of a retired model too, so the list check already covers it.
   - The code was already right; nothing changed in lib.
2. The ticker test did not prove its name → **test added** (a7e0732). It counts the periodic timers through a zone, across inactive / hidden / paused / inactive / resumed, a page on top, and Stop.
   - Fault 6 (`_follow` ignores `_away`/`_covered`): fails with `Expected <0> Actual <1> hidden`.
3. Undecided section title → **test added** (d33f066). The unit-screen test expects `reminderListSectionNotDecided` on `rem.S4`.
   - Fault 10 (undecided title hidden): fails with `Bad state: No element`.
4. gates.md corrected in a separate commit → process only, nothing to do.
5. Double touch on Stop loses the time → **correction (2)**, see below.
6. First list reads like a third closing line → **correction (3)**, see below.
7. The picture does not show "Past checklists" → not done. It is a picture, not code. My own pictures are listed below.
8. A reminder list opened from the home screen with no unit → **not in this task** (D93).

**wave-1b-correction-review-d.md**
1–3. The guard's gaps → **correction (4)**, see below.
4. The gaps between lines are not pinned → **test added** (1e8740f): kind 4 px under the title, version 8 px under the draft notice, on the shipped Sidewinder at 100% and 200%.
   - Fault F1 (`top: 8` removed): `Expected <8> Actual <0.0>`.
5. The "no empty node" walk on the Sidewinder → **test added**, same test, at every scroll step to the end.
   - Fault F2 (spacer put back): `Actual ['#34 at Rect.fromLTRB(0.0, 0.0, 380.0, 8.0) in 43']`.
6. Points 3–5 of the first review → see below.

**wave-1b-review-d.md**
1. A version on `CatalogueList` → already done (D87: the structural test and the `CatalogueList.version` plant).
2. Empty nodes from the spacers → already done (671b581).
3. Nothing holds why `MergeSemantics` makes one node → **test added** (1e8740f): `MergeSemantics` is an ancestor of each document, and the node's label is name, a line break, then revision.
   - Fault (MergeSemantics replaced by KeyedSubtree): `Found 0 widgets with type "MergeSemantics"`.
4. Files shared with tasks A and B → process point, nothing to do.
5. Pictures are not a device → still true. The device run is owed.

**D62 (g)**
- Test that `stop()` waits for a pass in progress → **test added** (a069c48).
  - Fault "stop without its wait": `Expected false Actual <true>`.
  - Fault "a pass ignores stop": `Expected empty Actual […A pass of the cell reminders failed StateError]`.
- A failed launch of the gate test stops what it started → **not done**: the file is `integration_test/cell_notification_test.dart`, which is not mine. Needed change: in `_Run.launch`, wrap `await started.ready; await run.until(...)` in try/catch, and on failure await `run.stop()` before rethrowing.
- The Linux gate test cannot see an alarm not set again → **not done**, same file. Needed change: say it in the header, or clear the fake's pending list between two starts before "after-restart".
- Stale comments → already done (commit 6dc3727, per the map).

**D71 (b)** → **correction (5)**, see below.

**D69 (d):** none of these items is in my files; each is listed with its status.
- K1 "Should" 1, the unit filter and the edge of the removal date in the cell-correction refusal (`test/data/repositories/diver_refusal_test.dart`, `units_refusals_on_data_test.dart`) → not verified beyond a grep; open as far as I can tell.
- K1 "Should" 2, the title of the first LIN-22 test → **open**: `test/rules/lin22_printed_limits_test.dart` L72–74 still says "on the shipped files, every bound printed…".
- K2 "Should" 1–4, a box that waits for its read, and three more → test/ui/run, part G1, not verified.
- K3 S1, `hidden` alone on the ticker of a timed step → **open**: `timed_step_part_test.dart` L973–977 sends `hidden` only inside full cycles. Part G1. (My free timer now has its own test of `hidden` alone.)
- K3 S2, the retry of a failed end at a rebuild → part G1, not verified.
- K4 "Should" 1, "None" when only not-judged entries exist → `confirmation_screen.dart` L485 has `recorded.isEmpty`; no test seen; part G1.
- K4 "Should" 3, the translations of three texts → not mine.
- K4 "Should" 4, TX7/TX19 in disabled colours while a write runs → `lib/ui/run_closing`, part G1.
- "This database has already been closed": the baseline log traces those lines to `test/ui/run/run_duration_field_test.dart`, `run_join_on_data_test.dart` and `sub_steps_test.dart` (part G1), none to my files.

### The five corrections

**(1) A retired reminder list is kept out.** Test only, f6b46cc (above).

**(2) The Reset of the free timer is no longer where its Stop was.** `lib/ui/reminder_lists/free_timer.dart`, a7e0732.
- What the timer does and the time it shows are unchanged.
- After Stop, the place of Stop holds **nothing**: an `IndexedStack` that shows an empty box and takes the size of a Stop button that has no action. It draws nothing, takes no touch and gives nothing to a screen reader; finders skip the hidden button.
- Reset is on the line **under** that place, aligned to the other side, with the touch-target spacing between them.
- Tests in five languages × 100%/200% (10 tests): a touch on Stop, then touches at its centre and its four corners leave "2:05" on screen; the empty place equals Stop's rectangle; no "Stop" text and no "Stop" label remain; Reset is below and apart; a touch on Reset gives 0:00 and Start comes back at the place.
- Fault (Reset back at the place of Stop): all 10 fail with `Expected '2:05 elapsed' Actual '0:00 elapsed'`.
- A first try with `Visibility(maintainSize)` failed the 4.5:1 contrast check of `screens_test` (the hidden "Stop" text measured 1.00). The IndexedStack replaced it; nothing in the check was changed.

**(3) Room and a line above the reminder lists after a completion.** `lib/ui/reminder_lists/reminder_list_entries.dart`, d33f066.
- 24 dp, a 1 px `Divider`, then 8 dp, above the first list, inside `RemindersAfterCompletion`. The closing lines are untouched and stay first; nothing is drawn when no list follows.
- Test: the line lies between "Always know your PO2!" and the first title, with at least 48 dp between them; after an abort there is no line.
- Fault (line removed): the finder finds no Divider.
- The completion and closing tests (248, filtered on "omplet") pass unchanged.

**(4) The guard "the version is shown only on the About tab".** `test/ui/about/version_only_on_about_test.dart`, a9a23a4.
- It now also flags members of an `ExtensionElement`, and top-level functions, getters and variables, declared under `package:universal_ccr_checklist/data/`.
- Names are matched with `namesAVersion`, regex `(?<![A-Za-z])versions?(?![a-z])|Versions?(?![a-z])|VERSION`. It is applied to the visitor and to `homeDataVersions`.
- Planted faults:
  - An extension getter and the top-level `listVersionOf`, read on the home row, are found. With the new branch removed the result is `Actual: []`.
  - A camel-case `listVersion` is found, while `unitConversion`, an extension `conversion` and `conversionOf` are not. The old `toLowerCase().contains` match also flags the three "conversion" names. A case-sensitive `contains('version')` misses `listVersion` and `listVersionOf`.
- A unit test of the word match was added.

**(5) The device procedure of the gate test of M6.** `integration_test/timer_background_test.dart`, 6320607.
- The phases "schedule" and "observe" become **one** phase, `schedule-then-observe`: one build, installed once, started twice.
- The first start schedules the alert 90 s ahead, checks that the phone alerts when locked, and writes a mark `timer_alert_gate_moment` (the moment, in epoch ms) in the data folder of the installed application.
- The second start reads the pending list and the shade **before** the application starts, fails unless the alert is in the shade, and removes the mark. The mark is kept when the alert is still pending, so the tester can start again later.
- Why it can pass: nothing is installed between the alert and the look, and nothing force-stops the application (the header says that `flutter test` and `am start -S` force-stop it, and a force-stop removes its alarms).
- On Linux, the fake run now also plays this phase as starts on one phone (a `_NextProcess` wrapper, the mark in the temporary folder): a first start, a start too early (fails, mark kept), the alert rung with no process running, then the start that sees it (mark removed). It ran at `00:06 +1: All tests passed!`.
- Fault "the mark is removed even when the alert is still pending": `Expected: true Actual: <false>`.
- **Not verified:** that `am kill` keeps the shade and the alarms on Android 16. It was not tried on a device. The header says so and tells the tester not to pass the phase if the shade is empty while `dumpsys` showed the alert.

### Gate lines (`python3 -I tools/gate.py`)
- **M7:** before "35 requirements, 1 not proven" (CHK-47); after the same.
- **M6:** before "11 requirements, 1 not proven" (FIELD-43); after the same.
- **M5:** after "27 requirements, 1 not proven" (CHK-32). I did not capture it before, and none of my changes names an M5 requirement.
- **Per requirement, after:** FIELD-21 2 files, FIELD-51 2, FIELD-52 3, FIELD-53 3, FIELD-54 2, PRE-22b 3, PRE-23 2, FIELD-44 2. No new test file names a requirement, so these counts did not change.

### Pictures
Made at 412 × 915 with the Roboto of the Flutter SDK, by a scratch test on the screen cases; I looked at each one. Material Icons was not loaded, so the back arrow is drawn as a box.
- **`docs/step-7/trip-device-run/wave2-g2-timer-stopped-100.png`:** the timer stopped. "0:00 elapsed", then an empty place, then "Reset" on its own line at the right.
- **`docs/step-7/trip-device-run/wave2-g2-timer-stopped-de-200.png`:** German at 200%. "Vergangen: 0:00" on two lines; "Zurücksetzen" whole, at the right, under the empty place.
- **`docs/step-7/trip-device-run/wave2-g2-completed-divider-100.png`:** the two closing lines, then the grey line, then the list title, its draft notice and the rows.
- **`docs/step-7/trip-device-run/wave2-g2-completed-divider-de-200.png`:** German at 200%. "Kennen Sie immer Ihren PO2!", the line, then "Invented reminders after the checklist" on two lines.
- Also looked at, not committed:
  - English and German running: Stop at the left. The German one at 200% is "Stoppen".
  - French at 200%: "Remettre à zéro" whole, at the right.
  - English at 200%: "Reset" at the right.
- Nothing is cut or squeezed, and the targets are whole and apart.

### Existing tests corrected
- `test/reminder_lists/free_timer_test.dart`, helper `_touch`: it now scrolls the button into view before touching it. Reason: Reset is now one line lower and below the fold, so touches missed. No assertion changed.
- `_open` in the same file gained optional `locale` and `textScale` parameters (the defaults keep the old behaviour).

### Texts
None new or changed.

### FOR THE DEVICE TESTER
P = `io.github.arnauddupuis.universalccrchecklist`. Use an Android 16 Genymotion device.

**Gate of M6, phase `schedule-then-observe`** (header of `integration_test/timer_background_test.dart`):
1. `flutter build apk --debug -t integration_test/timer_background_test.dart --dart-define=TIMER_ALERT_PHASE=schedule-then-observe`
2. `adb uninstall $P`, then `adb install build/app/outputs/flutter-apk/app-debug.apk`, then `adb shell pm grant $P android.permission.POST_NOTIFICATIONS` and `adb shell appops set $P SCHEDULE_EXACT_ALARM allow`.
3. `adb shell am start -n $P/.MainActivity`. In `adb logcat -v epoch -s flutter`, expect "phase schedule-then-observe, first start: the alert is pending for epoch ms …" and "All tests passed!".
4. `adb shell input keyevent KEYCODE_HOME`, then `adb shell am kill $P`. `adb shell pidof $P` must print nothing. Then `adb shell input keyevent KEYCODE_SLEEP`.
5. Wait until after that moment. Optional cross-check: `adb shell dumpsys notification --noredact | grep 2000100001`.
6. `adb shell input keyevent KEYCODE_WAKEUP`, `adb shell wm dismiss-keyguard`, then `adb shell am start -n $P/.MainActivity` with **no install before it**. Expect "second start: … in the shade true … mark removed" and "All tests passed!".
7. If the shade is empty after `am kill` while step 5 showed the alert, report it: the procedure rests on `am kill` keeping the shade.

**On the phone with the next package (each item a picture):**
- A reminder list's timer: Start, Stop, then two quick touches where Stop was. The time stays, and "Reset" sits on the line below at the right. Look at 200% text too.
- The screen after a completion followed by a reminder list: a grey line and room above the first list. No shipped list is a reminder list today, so this cannot be seen with the Sidewinder.
- A completed Sidewinder checklist shows exactly what it showed before (no line).

### Decisions taken (D20)
- After Stop, the place of Stop is left **empty**: the same size, nothing drawn, nothing touched, nothing heard. Reset goes on the line below at the other side, so it can never overlap Stop's place at 200% in a long language. "Remettre à zéro" plus "Arrêter" would not fit on one 412 dp line.
- The line above the reminder lists: 24 dp, a 1 px Divider, then 8 dp, before the first list's own 16 dp heading padding.
- The two device phases are merged into one, `schedule-then-observe`, which tells first and second start apart with a mark file. `am kill` (not force-stop) ends the process.
- Picture names: `wave2-g2-*.png` (the task gave none).

### Points that need a decision
- None of my corrections needed one.
- From D69 (d), still open and outside my files: the LIN-22 title, `hidden` alone in `timed_step_part_test`, and the two D62 (g) items in `integration_test/cell_notification_test.dart`. My recommendation is a short round on the test files only, for the owner of those files.

### What I did not do
- The two D62 (g) items in `integration_test/cell_notification_test.dart` (not my file; the changes needed are above).
- Every D69 (d) item: all are in files that are not mine (G1 or others).
- Point 8 of review E (the home-screen entry), as D93 asked.
- No device was started and no Android build was run.
- I changed no file of lib/startup, lib/reminders, lib/ui/run, lib/ui/run_closing or lib/l10n.
- The scratch copy was deleted; only the logs are left in `/tmp/claude-1000/s/999080772659/scratchpad/wave2-g2`.

### Changes needed in shared files
None.

### Questions for Arnaud
None.
