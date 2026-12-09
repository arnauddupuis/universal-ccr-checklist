# Audit after wave 4: what was decided and never done

**Verdict: clean for the code.** Every promise of decisions D61 to D69 is in the code with a test, or a later decision moved it to after the trip. Every item of the wave 4 lists is done. I planted 23 faults in a copy, one per diver-facing item, and every one was caught. What is still owed is device work, the release package and things to tell Arnaud (section 5). Three points are worth correcting before the build (section 7).

- **Checkout:** `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_dd7b22ab-ce2-3`, detached at `e770c083e330cfc770dc1478320ed4ce52e02210`.
- **Scratch:** `/tmp/claude-1000/s/999080772659/scratchpad/au-missing`. It holds the check log, the fault logs, the extracted hand-over sections and the fault scripts. The copy of the project is deleted.

## 1. tools/check.sh
- `git status --short` was empty before and after.
- Last lines:
  - unit and widget tests: `12:35 +5390 ~1: All tests passed!`
  - coverage: `17700 of 18243 lines = 97.02%`
  - integration tests on Linux: `03:01 +10: All tests passed!`, then `PASS`
- **Exit code: 0.**
- The log still prints "This database has already been closed" 5 times. D69 (d) puts that after the trip.

## 2. The decisions, letter by letter

| Decision | What it promises | Status on e770c08 |
|---|---|---|
| D61 (a) | A start needs exactly one cell per position; the refusal says why | Kept: 6 test files cite it. K4 item 20 corrected the wording. |
| D61 (b) | A half-typed number is stored as text and judged missing | Kept: 5 test files. K1 item 27 corrected the doc comment. |
| D61 (c) | No minus sign in a mV field; depths in metres, converted exactly | Kept (2 files). The weight "Unit not decided yet (Q9)" part was replaced by W9: weight follows the setting, K1 item 5. |
| D61 (e) | The seams | Kept (wave 1, task Z) |
| D61 (f) | A value draws every warning placed on it; R10 shows the cell ages | Kept: `run_fields_test`, `run_read_only_rows_test` |
| D61 (g) | Closing rules | Corrected by D63 (a) and D65 (b). Kept: 5 files. |
| D61 (h) | Keep going lives in memory; alert channel high importance and alarm usage; a running timer is recorded at closing; run again overwrites | Kept: `plugin_notifications.dart:154-180`; 7 test files |
| D61 (i) | Worksheet column 2 shows a dash | Kept, as D64 (a) reads it |
| D61 (k) | Each cut is said on the screen where it would be | **Partly:** see section 7, point 1 |
| D61 (l) | M5, M6 and M7 stay out of `gates-done.txt` | Kept: the file holds M0, M2, M3 |
| D61 (m) | A sideloaded package signed on this machine; Arnaud told first | Not built yet (section 5). Release is signed with the debug key (`build.gradle.kts:40`). |
| D62 (e) | One notification instance; timer keys ≥ 2000000000; nobody calls `cancelAll` | Kept: `notifications.dart:69`. The only caller of the plugin's `cancelAll` path is `TimerAlerts.cancelAll` via `closing_texts.dart:41`. |
| D62 (g) | Items kept for a correction round | Moved after the trip by D67 (e) |
| D63 (a), (b) | A failed mandatory step still asks its values; an undecided kind stops completion | Kept. Fault k1-17 caught (CP.57/58). |
| D63 (c), (d), (e) | Contracts; the timer is built once by the repository; the fake follows the contract | Kept. The timer model is in `lib/rules`; the wall test holds. |
| D63 (f) | Exact alarms; ask on screen with a link; say when the phone will not alert | Kept: `timed_step_part.dart:743,752`, `timerReach*` texts. Manifest has `SCHEDULE_EXACT_ALARM` (checked by check.sh). |
| D64 (a)-(d) | Column 2; comments; keep going passed to phase, start and stop; the wall | Kept; (d) done by G and by K1 items 10 and 11 |
| D65 (a) | Foot and pound factors from NIST | Kept: `database_runs_repository.dart:60,67`. Fault k1-5 caught. |
| D65 (b) | An unreadable run in progress offers abort and cancel | Kept: 4 test files |
| D65 (c) | `beforeClosing` fails loudly | Kept (`RunTimersNotSaved`) |
| D65 (d) | One screen per run; nothing under a run id reaches the next run | Kept: `run_places.dart` forgets the place; `cancel_dialog` calls `cancelAll` |
| D65 (e) | A timer alert touch opens the run | Kept: `run_openings.dart`. Fault k4-11-F10 caught. |
| D65 (f) | Metric or Imperial asked before the first start; the field says so and leads to the settings | Kept: `RunOpenSettings` (`run_fields.dart:708`); K4 item 13 moved the helper to `lib/ui/settings` |
| D65 (g), (k), (l) | Screen kept on; the place survives a kill; the closed-run sentence | Kept |
| D65 (h) | Record ages | Corrected by D68 (c). K1 item 2 and K2 item 21 done; fault k2-21 caught. |
| D65 (i) | A worksheet warning counted once | Kept |
| D65 (j) | Remove `timerAlertTitle` and `timerAlertBody` | Kept: neither is in `lib` or `test` |
| D65 (n) | The correction-round list | Done by K1 to K4, minus what D68 (b) withdraws |
| D65 (o) | Filed questions | Filed, after the trip |
| D65 (p) | Alert moment rounded up; device phases; slow start; one channel language | Kept: `notifications.dart:408`; K3 items 2, 3, 9; faults k3-2 caught |
| D66 (a) | A completion with a running timer asks first | Kept (K4 item 8) |
| D66 (b), (d) | Accepted as they are | — |
| D66 (c) | The setting check returns to folders | Done (K4 item 13) |
| D66 (e) | Items for the round | Done (K2, K4) |
| D67 (a), (b) | The merge rule; "at least" critical | Kept |
| D67 (c) | One French word for an aborted checklist | Kept. Fault k4-6 caught. |
| D67 (d) | Wave 4 | Done |
| D67 (e) | Items after the trip | After the trip |
| D68 (b) | Items taken out | Withdrawn, as written |
| D68 (c) | The age line and the doc comments | Kept |
| D68 (d) | A date correction that changes the installed cell is refused | Kept. Fault k1-1 caught. Telling Arnaud is still owed (section 5). |
| D69 (c) | Rules for the device tests | Owed on a device |
| D69 (d) | Items after the trip | After the trip |

## 3. The wave 4 lists
- **Every item done:** K1 has 25 done (18 corrected, 3 already done, 4 with a corrected half and an already-done half); 7 are out. K2 has 20 (item 8 out). K3 has 11, K4 has 22 and X has 8. Each item was checked against its test file and commit.
- **First-group faults I planted myself (each test file failed):**
  - K1: items 1, 5 and 17.
  - K2: items 1 (F2), 2 (F3), 3 (P5), 4 (P7), 5, 6, 7 and 21.
  - K3: items 1 and 2 (`dataOpened` removed in `start_up.dart`, the fault that survived the first implementer).
  - K4: items 1 to 7.
- **Around the hand-overs:**
  - K4's last item before the cut (10, D14) and its first after (11, F3 and F10): all caught.
  - X's two commits after 15:14 (8ef5f33, 46ce887) were read. The REQUIREMENTS.md quote check runs on Linux only, and the location label is read from the view. Both are sound.
  - K2: the second implementer made no commits. Its 11-item commit bd9b3b8 (10:38) is the riskiest; all its first-group faults were caught.
- **Not covered by tests:**
  - K4 item 16, fault D1: survives, and the report says so. It cannot be observed.
  - K1 item 1: no test holds the unit filter or the edge where the removal date equals the run date. That is a "should" of review K1, put after the trip by D69 (d).
- **K4's request for K1** (the doc comment of `RunHashCheck.differs`) is done: `run_view.dart:1303`.

## 4. The hand-over sections ("for the next tasks", "for wave 4", "changes I need")
Every sentence is done or withdrawn:
- R's two "changes" are withdrawn by D68 (b).
- S's settings key is done (`settings_store.dart:57`).
- The `digitMissing` comment is done (K1 item 27).
- P's seam addition is withdrawn by D68 (b); its timer-model note is K3 item 7.
- `openRunUnlessOnTop` is removed.
- Two openings in one frame are handled in `openRun`.
- Alert calls per slot are serialised (`_serial`).
- A field saves only what is typed (test at `run_join_test:510`).
- The spoken names of part fields carry the step (`run_rows.dart:82`).
- H's two "changes" are K2 items 15 and 6, both caught.
- H's "R10 back into `_placed`" stays undone, correctly, under D68 (c).
- E's M4 texts are K4 item 21.

The "FOR THE DEVICE TESTER" items are owed on a device, not missing. They are in the reports and reviews of waves 2 to 4: k2, k3, k4, x, c-design and c-outcomes, e, g, h, and the r/s/p/a reports. The device tester's brief should merge them.

## 5. Plan and gate
- **Gate lines:**
  - M5: 27 requirements, 3 not proven: FIELD-16, CELL-05c, CHK-32.
  - M6: 11 requirements, 1 not proven: FIELD-43.
  - M7: 35 requirements, 11 not proven: FIELD-21, FIELD-51 to FIELD-54, CHK-28 to CHK-30, CHK-47, PRE-22b, PRE-23.
  - Every one is in plan §5 and §7 and D61 (k). **No requirement is unproven without being cut.**
- **Plan §1:**
  - Lines 1 to 8 are on the tree: start and resume after a kill, rows, warnings, timers and alerts, worksheet, two-touch completion, abort and cancel, history.
  - Line 10, "V17 shows Unit not decided yet (Q9)", is out of date: W9 closed Q9, and V17 follows the setting. This is a document only.
- **Plan §3, wave 4:** the content-drafter is moved after the trip by D67 (e). The domain-checker of a whole run is done by this audit.

**What remains before a package can go on his phone, in order (for the main session):**
1. Triage this audit and the other three.
2. Run the device tests on a Genymotion Android 16 device, in the order of plan §7:
   - `save_and_kill` (`--no-uninstall` on every phase but the last, D62 (f));
   - `timer_background`: grant both permissions by adb first, because "background" and "schedule" now fail without them (D69 (c)), then run "refused" and "observe" as its header says;
   - `outcomes`: the no-phase run, and the installed phase on Genymotion only, never on Arnaud's phone, with no run in progress (D69 (c));
   - `cell_notification` as an M4 regression, with the restart checked by `dumpsys alarm` before the next `flutter test`;
   - a whole Sidewinder run by hand at 200%, then cancel;
   - the device checks listed in section 4.
   - Stop the instance afterwards.
3. Build the release package and read its merged manifest:
   - no `INTERNET`;
   - `RECEIVE_BOOT_COMPLETED` and `SCHEDULE_EXACT_ALARM`, plus the plugin's `POST_NOTIFICATIONS` and `VIBRATE`.
4. Tell Arnaud, before he records real checklists:
   - a later build signed with the release key cannot update this one without removing the app and its data;
   - enter his cells WITH THEIR RIGHT DATES before the first checklist (D61 (a), D68 (d)). The handoff's point 7 says "enter his cells" but does not mention the dates;
   - allow notifications and "Alarms & reminders" once;
   - the real sound and vibration of an alert are checked on his phone;
   - the paper checklist stays his reference.
5. Saturday on his phone, see section 7, point 2.

## 6. MUST BE CORRECTED BEFORE THE BUILD GOES ON HIS PHONE
None in the code.

## 7. Should be corrected
1. **D61 (k) is met only in part (before the build; texts only, cheap).** It says each cut is "said on the screen where it would be". Four cuts have a line:
   - sub-steps (`runSubStepNotSupported`);
   - R22 hours and minutes (`runCannotBeTyped`);
   - cells for a past-dated run (`runCellNone`, `worksheetNoCell`, the date refusal);
   - timers that cannot be timed.

   Four have none in `app_en.arb`: the offer to redo the positive check, the About tab, the timer-end settings, and typed or scanned past sheets. Plan §5 says these have "nothing to show".
   - **Recommendation:** the main session either records that §5's reading holds, or adds one line each on the settings screen and the history list.
2. **Plan §7, Saturday, "`durable_saving_test` if adb reaches the phone" (before Saturday; procedure).** `flutter test -d <phone>` installs a debug build with the same application id, and by default uninstalls it at the end. The project knows this: D62 (f) and D69 (c) use `--no-uninstall`. Run after the install, this would take the app off his phone with its grants and anything typed.
   - **Recommendation:** drop it, or run it before the final install with `--no-uninstall`, then install the release package again.
3. **After the trip:** the "should" items of the five wave 4 reviews (D69 (d)), and the five "already closed" log lines.

## 8. Checked and found right
- The 23 planted faults, all caught. Logs are `fault-*.log` in the scratch folder; the summary is `batch1.out`.
- The gate lines, the notification and permission code, the place store, `cancelAll` at a cancel, the way to the settings, the screen kept on under the confirmation, the alert moment rounded up, and `gates-done.txt`.

## 9. What I could not check
- Everything that needs a device: alerts, sound and vibration, TalkBack, 200% on a real screen, the merged release manifest.
- X's integration test: I planted no fault in the app against it, because each run takes about 3 minutes under the virtual display.
- The installed phases.
- Domain values: that is the domain-checker's lens.

## 10. Questions for Arnaud
None.

clean
