# Step 7: the gate of each milestone, as commands

The plan ([plan.md](../step-5/plan.md), "Milestones") gives each milestone a gate. Its review found that the gates of M7, M8 and M12 were described by what the tests prove, not by commands, and asked for the commands in M0. This file gives them, for every milestone.

Written by the main session on 2026-12-05. It changes no gate of the plan: it says how each one is run.

## The three commands

Run from the root of the repository.

1. **`tools/check.sh`** — the only meaning of "it passes". Project facts, the reading of REQUIREMENTS.md, the content sheets, packages, translations, format, analysis, all unit and widget tests, coverage at 85%, the integration tests on the Linux target. It takes no option. It also runs command 2 for every milestone listed in `tools/gates-done.txt`, so that a proof cannot disappear later.
2. **`python3 -I tools/gate.py <milestone>`** — lists every requirement that [requirements-coverage.md](../step-5/requirements-coverage.md) gives to the milestone, with the test or the check that proves it, and fails when one has none. A requirement is proven when its number (for example INT-09) is written in a test, beside the sentence of REQUIREMENTS.md that the test quotes; or in `tools/check.sh`, beside the command that checks a fact of the project; or in `tools/gate-exceptions.txt`, with the reason why nothing can prove it. The script does not run the tests: command 1 does.
3. **The device suite**, for the milestones whose gate names a device: the `device-tester` agent runs `flutter test integration_test/<file> -d <serial> --file-reporter json:<result file>` on Android 16 Genymotion Cloud devices, one process per device, and stops the devices. A device test names its requirement like any other test. The first device suite is written in M2; until then a device run is a list of steps given to the agent, and its report is the proof.

**A milestone meets its gate when** command 1 exits 0 on `main`, command 2 exits 0 for the milestone, each line of its row below is done, and a reviewer that did not write the code has read it. The main session then adds the milestone to `tools/gates-done.txt` and says so in [HANDOFF.md](../HANDOFF.md).

## Each milestone

"Check" means commands 1 and 2. The other lines are what the plan's gate adds; each names the test files that carry it, to be created by the milestone under that path.

| Milestone | Gate of the plan, as commands |
|---|---|
| M0 | Check. The parser and decimal tests of `test/core/numbers/` cover every case of the research (`research_cases_test.dart`). One device run of the disclaimer (a list of steps, 2026-12-05). |
| M1 | No check of application code. The report `docs/step-7/m1-import-measurement.md` with the numbers of gate 3 for the two engines, and the build that Arnaud tests on a real phone. |
| M2 | Check. `test/data/immutability_test.dart` lists every run table and fails if one has no trigger, for completed and aborted runs. `test/data/migration_test.dart` upgrades a database holding completed and aborted runs and checks every hash. `test/data/format/draft_sheets_test.dart` (second wave, with the generator) encodes every draft content sheet that exists; the other tests of the format are in `test/data/format/`. Device: `integration_test/durable_saving_test.dart` times a durable save. |
| M3 | Check. `test/rules/` holds the tables, each row with its requirement. `test/rules/shipped_levels_test.dart` asserts each shipped level against its requirement (CELL-11b to CELL-18, FIELD-10). The three mechanical checks of gate 2: the lint on numeric literals in `lib/rules/` (`tools/lint/no_numeric_literals.py`, with its tests `tools/lint/tests/`, run by `tools/check.sh`), `test/rules/data_drives_warning_test.dart`, and the test above. A critical warning recorded and the run completed (FIELD-06): `test/data/repositories/run_closer_test.dart`. The record against the rules, field by field, also for a limit that the sheet decided only in part (decision D37): `test/data/repositories/closing_record_test.dart`. |
| M4 | Check. `test/cells/warning_dates_test.dart`, for today and for a run in the past. Device: `integration_test/cell_notification_test.dart` finds the notification pending after a start and after a restart of the device, with notifications allowed on the device (without them nothing is pending and the report of the scheduler asks for the permission: decisions D43 (w) and D59). How the restart is made (decision D100 (b)): `flutter test` leaves the package force-stopped, which also cancels its alarms, so after the phase `start` the application is opened from the launcher, `dumpsys package <package>` must say `stopped=false`, and two minutes pass before `adb reboot`; after the reboot, `wm dismiss-keyguard` and `svc power stayon true` again; BEFORE any launch, `dumpsys alarm` must hold the alarm of the reminder with the same time as before the reboot (the phase `after-restart` reads the stored list of the plugin, which a lost alarm does not empty: the alarm of the system is read by hand). |
| M5 | Check, with the contrast and target-size tests at the values of P14 and P15 on the run screen (7:1 in the four themes). Device: `integration_test/save_and_kill_test.dart` types a value without leaving the field, stops the application with `adb`, starts it again and finds the value. |
| M6 | Check, with a controlled clock: `test/timers/` (a minimum, a maximum that stops, "keep going", the two defaults of A1) and `test/worksheet/confirmed_readings_test.dart` against the confirmed readings of step 2. Device: `integration_test/timer_background_test.dart` finds the alert with the application in the background; the device line is also run with another notification of the application in the shade (an earlier timer notification, then three cell reminders), by the procedure in the header of that file (decision D103 (d)). |
| M7 | Check. `test/completion/outcomes_test.dart`: completed, aborted, cancelled, the critical-warning variant, the two closing lines after a completion only. `test/history/no_change_test.dart` proves that no screen offers a change of a completed or aborted run. `test/reminder_lists/` (the reminder lists; `test/reminders/` holds the reminders of the age of the cells). Device: `integration_test/outcomes_test.dart` runs each outcome once. |
| M8 | Check. `test/sharing/round_trip_test.dart`: a checklist made in the wizard is exported, imported and run. `test/sharing/malformed_files_test.dart`: each malformed file of `test/sharing/fixtures/` is refused with its message. `test/sharing/origin_test.dart`: an imported file that claims to be shipped is marked imported. |
| M9 | Check, with `test/import/scored_sheets_test.dart` at the figures Arnaud chooses after M1. Device: `integration_test/camera_import_test.dart`, with media injection, one manual step allowed (TEST-06). |
| M10 | Check, with `test/statistics/` on a prepared history. |
| M11 | Check. Device: `integration_test/export_wipe_import_test.dart` compares every run with its hash; `integration_test/older_schema_import_test.dart`; `integration_test/shipped_limits_after_import_test.dart`. The system file picker is checked by hand, once, and the report says by whom and when. |
| M12 | Check on `main` with every milestone in `tools/gates-done.txt`. The whole device suite on Android 16 (API 36), and once on Android 14 (API 34). Every content sheet that ships is sealed (`python3 -I tools/content/sheet.py check` passes on each). The Play closed test. Then the report of step 8. |
| MC | For each sheet: `python3 -I tools/content/sheet.py check docs/content/<sheet>.md` passes (run by command 1), a `domain-checker` agent has compared it with its sources, and Arnaud has validated it: the sheet is sealed and its line is in `docs/content/VALIDATIONS.md`. |

## Requirements that two milestones must prove

The coverage table gives each requirement to one milestone, and `tools/gate.py` counts a requirement as proven wherever a test names it. For the requirements below, a test of the earlier milestone is not enough: the later milestone needs its own. The script cannot see this, so the reviewer of the later milestone checks it. Found by the review of the tooling on 2026-12-05.

| Requirement | First proof | Second proof |
|---|---|---|
| CHK-14, CHK-37 (a completed or aborted run cannot be changed) | M2: the database refuses the change | M7: no screen offers it |
| CHK-19 (the end-of-life warning of a cell) | M4: on the home screen and as a notification | M5: during the checklist |
| CHK-31 (a run dated in the past and its cells) | M4: `test/data/repositories/runs_repository_test.dart` (CHK-31) and the group "a run dated in the past" of `test/cells/warning_dates_test.dart`, which holds present behaviour until question R4 is answered | M5: the run screen maps each position to the cell of that date |
| CHK-32 (no cell recorded for that date: the value is recorded and the cells are created on demand) | M5 (decision D41 (a); corrected on 2026-12-10 by the review of the gate of M4, decision D100: no test of M4 proves it) | M5: the reviewer of its gate finds both |
| FIELD-10 (the default durations) | M3: the rule and its two values | M6: the timers, with a controlled clock |
| LIN-19 (the value shown is cut, not rounded) | M3: the rule | M6: the result that the worksheet shows |
| PRE-35 (the linearity is computed where both readings exist) | MC: where the added fields go | M6: the computation |

Three requirements are behaviours of the application that the row of their milestone in the plan does not name; each needs a widget test when its milestone comes: PLAT-21 (the draft notice on a unit that is not validated, M4, needed sooner if a build goes to testers before M4), PLAT-35 (the notice that a translation was not checked by a human diver, M12), FIELD-55 (a reminder step shown in place without a tick, M5). Several requirements of M12 are facts that no test can prove (the Play account, where the project and its website are hosted, the privacy policy, the signing): each will need its line in `tools/gate-exceptions.txt`, with its reason.

The file names are where the milestone is expected to put the tests; a milestone may split or rename them, and then corrects this table in the same commit.
