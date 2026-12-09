# What M4 to M7 still owe before their gates

Made by a read-only planning agent on 2026-12-09, on `main` at `a1f91e8`. Sources: REQUIREMENTS.md, `docs/step-5/plan.md`, `docs/step-5/requirements-coverage.md`, `docs/step-7/{gates,decisions,database,questions-for-arnaud,requirements-reading,trip-device-run,trip-release-package*}.md`, `docs/step-7/reviews/m5/*`, `lib/`, `test/`, `integration_test/`, git log. The coverage table is at `docs/step-5/requirements-coverage.md`, not `docs/step-7/` as the brief says. Statements that no file confirms are marked **not verified**.

Gate output today (`python3 -I tools/gate.py`):
- **M4:** 32 requirements, 0 not proven.
- **M5:** 27 requirements, 3 not proven: FIELD-16, CELL-05c, CHK-32.
- **M6:** 11 requirements, 1 not proven: FIELD-43.
- **M7:** 35 requirements, 11 not proven: FIELD-21, FIELD-51, FIELD-52, FIELD-53, FIELD-54, CHK-28, CHK-29, CHK-30, CHK-47, PRE-22b, PRE-23.

None of the 15 needs schema version 3, and none needs the checklist file format to grow (D31). The details are under each requirement.

---

## The 15 requirements

### M5

**FIELD-16** (REQUIREMENTS.md L96): "**Sub-steps:** some checklists print sub-steps under a step (the FX CCR does). They are shown under their step."
- **Case: built in part, cut in part, and no test names it.**
- What is built:
  - A row with a `parentKey` is indented 24 dp under its parent (`lib/ui/run/run_rows.dart` L190–191).
  - A sub-step is drawn as text with the note `runSubStepNotSupported`: "This version of the application cannot tick a sub-step: it is shown as text." (run_rows.dart L209–213; `lib/l10n/app_en.arb` L2698).
  - D61 (k) cut it: "What the trip build leaves out, each said on the screen where it would be: sub-steps, …".
- **A defect found while mapping.** A sub-step with its own tick has a step view (`database_runs_repository.dart` L1329–1331, `_hasTick` L1381–1388), and the completion check counts its tick (`lib/rules/completion.dart` L338–347, L395–396). The run screen sends every sub-step to `_Plain`, which has no tick. So a sub-step whose tick is mandatory would block the completion, and the diver has no way to answer it.
  - No shipped list has a sub-step (`assets/checklists/sidewinder.json` has none; trip-build-plan §5: "The Sidewinder has no `subStep` row"), so Arnaud cannot meet it today.
  - An imported or created list with a ticked sub-step could meet it.
- **What it takes: code and tests.**
  - In `run_rows.dart`, draw a sub-step that has a tick with `_StepRow`, as a step is drawn, and indent each level (today the indent is one fixed level).
  - Remove or reword `runSubStepNotSupported` in the five `.arb` files.
  - Tests on an INVENTED list with an untick sub-step and a ticked one: shown under the step, tickable, and counted by the completion.
  - Seams: only `run_rows.dart`. The view already carries `parentKey` and `step` (`run_view.dart` L387/L437).
  - No schema change. No format growth: `subStep` and its tick exist (`format_model.dart` L116–123; FORMAT.md L684, L952).
- **Size: small.**

**CELL-05c** (L137): "The user chooses 3 or 4 cells when creating the unit, and with 4 the checklist shows a fourth millivolt blank."
- **Case: built, and no test names it.**
  - The run view makes one slot per position, 1 to `unitCellCount` (`run_view.dart` L223–224, L678, L1094; `database_runs_repository.dart` L760, L785). The completion check counts the same positions (`completion.dart` L109–127, L317).
  - Four-cell units already exist in tests (`test/data/db/units_cells_settings_test.dart` L190; `test/data/repositories/runs_repository_at_least_test.dart` L53), but no test names CELL-05c on a run.
- **What it takes: a test only.** An INVENTED model that allows 3 and 4 cells, with a per-cell value, and a unit of 4 cells:
  - the run view has 4 slots and the run screen draws a fourth millivolt field;
  - the completion asks for position 4;
  - the same list on a 3-cell unit has 3 slots.
  - The O2ptima CM sheet does not exist, so the test cannot run on shipped content.
- **Size: small.**

**CHK-32** (L170): "A checklist dated in the past: its millivolts belong to the cells that were installed at that date. If no cell is recorded for that date, the value is recorded and the cells are created on demand (obviously the unit had cells at that time)."
- **Case: cut, and it waits for an answer from Arnaud.**
  - D61 (a): "a checklist starts, and its date changes, only when each cell position of the unit holds exactly one cell at the date of the run; the refusal says why and opens the unit".
  - The texts in place: `runStartRefusedCells` (app_en.arb L177), `runCellNone` (L2951), `worksheetNoCell` (L2073).
  - Question **R2** of `questions-for-arnaud.md` (L226, no answer: "Which installation date do they get: the date of the checklist, no date, or a date you type?").
  - D41 (a): "Cells created on demand for a checklist dated in the past are milestone M5 (question R2 is open): M5 opens what it needs in the layer, which is code and no schema version."
  - Related, also open: **R8** (L238, the cell of the day of a change; D41 (c) "present behaviour, not decided").
- **What it takes: code and tests.**
  - The layer: `lib/data/db/local_database.dart` and `drift_local_database.dart`. Cells are created inside the start and date-change transactions. Today D41 (a) refuses adding an installed cell while a run is in progress; that refusal is in the layer, not a trigger.
  - The repository: `runs_repository.dart`, `database_runs_repository.dart` (the start and `saveDateTime`), `test/support/fake_runs_repository.dart`.
  - The screens: the start refusal, the run screen positions (`run_fields.dart`, `parts/worksheet_part.dart`), and probably the cell form (`lib/ui/cells/`).
  - Tests: the second proof of M5 that gates.md asks ("the run screen maps each position to the cell of that date").
  - No schema change (D41 (a)); `cells` already holds nullable dates (database.md). No format growth.
- **Size: large.**

### M6

**FIELD-43** (L92): "**End of a timer:** the application shows it, vibrates and plays a sound; this behaviour can be modified in the settings."
- **Case: cut, not built.**
  - D61 (k) lists "the settings of the end of a timer".
  - `lib/data/settings/settings_store.dart` L15–19 reserves no key: "The settings of later milestones that belong to the phone, such as what the end of a timer does, … come here as keys of their own when their milestone designs them".
  - map-m6.md W-H: "Three switches in `shared_preferences` (D41 (e)), and one channel per combination (R6.15)".
  - D61 (h) fixed the one channel's attributes on his phone.
- **What it takes: code and tests.**
  - Files:
    - `settings_store.dart` (new keys);
    - `lib/ui/settings/settings_screen.dart` and `settings_view_model.dart`;
    - `lib/platform/notifications/notifications.dart`, `plugin_notifications.dart`, `fake_notifications.dart` (one channel per combination: the sound and the vibration of an Android channel are fixed once it is created);
    - `lib/startup/timer_alerts_wiring.dart`, which reads the setting when it schedules or shows;
    - `lib/ui/common/timer_alerts.dart` only if the choice travels with the alert.
  - Tests: settings, wiring, notifications, and the case in `test/ui/screen_cases/settings_cases.dart`.
  - No schema change: settings live in `shared_preferences` (D41 (e)). No format growth.
- **My recommendation (presentation, D20):**
  - two switches, sound and vibration;
  - the end is always drawn on the screen and the notification is always posted, silent when both switches are off;
  - the current channel stays as the "both on" channel, so Arnaud's phone keeps what it has.
  - This differs from the "three switches" of map-m6 W-H. A setting that hides the end of a timer on its own screen would leave a timer with no visible end.
- **Size: medium.**

### M7

**FIELD-21** (L100): "All the pre-entry lists (O2ptima Preflight, rEvo pre-jump check, JJ 9.2, FX CCR pre-jump drill) are shown as a reminder too, not as checklists to run just before entering the water, in the first version."
- **Case: cut. The format and the database support it; there is no screen and no shipped content.**
  - Built: `ListKind.reminder` (`format_model.dart` L99–104); seeding stores it as `DefinitionKind.reminder` (`lib/data/seeding/seeding.dart` L37–38); a run is never of a reminder (database.md L60, L72; `database_runs_repository.dart` L173 starts checklists only).
  - The home screen shows only the word for the kind, and the list row "opens nothing until milestone M5" (`lib/ui/home/home_screen.dart` L409–431).
  - Cut by D61 (k): "reminder lists". trip-build-plan §5: "The Sidewinder has no reminder list."
  - None of the four lists named exists: the only sheets are sidewinder, cell-types and app-texts.
- **What it takes: code and tests.** These are the reminder-list screens (see FIELD-51). The content of the named lists comes with their own sheets (milestone MC).
  - Within M7, a test proves the mechanism on an INVENTED reminder list: it is never offered to start, it has no tick, and it is shown as text.
- **Size: small** (on top of FIELD-51).

**FIELD-51** (L100): "A reminder list is text only in the first version: it has no ticks and nothing is recorded for it."
- **Case: cut, not built.** No screen draws a list of kind reminder. The format already forbids ticks, values and durations on such a list (FORMAT.md L372, check 24 at L949).
- **What it takes: code and tests.**
  - A new `lib/ui/reminder_lists/` with the screen and its view model. Do not use `lib/ui/reminders`: that name is the cell reminders.
  - A route file `lib/navigation/routes/reminder_list_routes.dart`, one line in `app_navigation.dart`, a route class in `route_arguments.dart`.
  - A read of the reminder lists of a model: in `catalogue_repository.dart`, or a new repository exposed by `lib/startup/application_data.dart`.
  - The rows are drawn in read-only mode.
  - Tests in a new `test/reminder_lists/`. `test/reminders/` is taken by the cell reminders (map-m7 O11); gates.md row M7 is changed in the same commit (gates.md L53 allows it).
  - No schema change: nothing is recorded. No format growth.
- **Size: medium.**

**FIELD-52** (L100): "It is shown after the checklist is completed".
- **Case: cut, not built.** The format has `shownAfter` ("For a reminder list: the lists it follows", `format_model.dart` L780).
- **What it takes: code and tests.** On `lib/ui/run_closing/completed_screen.dart`, after the closing lines (L98–103), the reminder lists whose `shownAfter` names the completed list. Which list follows which is content: question F4 (`questions-for-arnaud.md` L328) waits for the O2ptima and rEvo sheets, and does not block the code.
- **Size: small.**

**FIELD-53** (L100): "…and it can be shown at any time from the unit."
- **Case: cut, not built.**
- **What it takes: code and tests.** One row per reminder list on `lib/ui/units/unit_screen.dart`.
- **Size: small.**

**FIELD-54** (L100): "A timer is offered with the reminders, as a general tool: the diver can start it from the reminder screen, it is not tied to a step and nothing is recorded."
- **Case: cut, not built.**
- **What it takes: code and tests.**
  - A free-timer widget in `lib/ui/reminder_lists/`, built on the pure model `lib/rules/timer_model.dart` (read only), held in memory, never saved.
  - Its end alert goes through `TimerAlerts` with a slot of its own (`lib/ui/common/timer_alerts.dart`: slots map into the timer range, D41 (f)).
  - Recommendation (D20): the end behaves as a step timer's end and follows the FIELD-43 settings.
- **Size: medium.**

**CHK-28** (L169): "We can offer to redo the positive check (the negative one is going to be false, because the unit is still full of oxygen)."
- **Case: cut, not built.**
  - D61 (k) lists "the offer to redo the positive check".
  - The only "redo" in `lib/` is the comment in `settings_store.dart` L16.
- **Already present:**
  - the delay as general rule GR3 (`docs/content/cell-types.md` L172–178; `assets/checklists/cell-types.json` L378, "6 h");
  - `RunHead.lastChangedAt` (`run_view.dart` L146–147);
  - the role `positiveCheck` on the Sidewinder (`sidewinder.json` L848; R37 in `test/timers/timer_gate_test.dart` L151);
  - plan defaults P27 ("The delay before the offer to redo the positive check (6 hours) is a setting.", plan.md L251) and P29 ("The 6 hours … count from the last change made in the checklist.", L253);
  - D61 (h): "running a timer again overwrites its time held".
- **What it takes: code and tests.**
  - A pure `lib/rules/redo_offer.dart`: given `lastChangedAt`, now, GR3 (through `lib/rules/general_rules.dart`) and the rows with the role positive check.
  - A small addition to the seam: the keys of the positive-check rows on `RunView` (`run_view.dart`), filled in `database_runs_repository.dart` and in the fake `test/support/fake_runs_repository.dart`.
  - A line on opening `lib/ui/run/run_screen.dart`, with a button that brings that row into view (`run_places.dart`). The earlier ticks stay, as L169 says.
  - Texts under the prefix `redo`.
  - The setting of P27 comes in a second, small task.
  - No schema change; no format growth.
- **Size: medium.**

**CHK-29** (L169): "The offer appears after 6 hours by default (or else we might bug the cave divers, who often have a long walk to their dive site)".
- **Case: as CHK-28.** The value is in GR3; P27 makes it a setting.
- **What it takes:** a test with a controlled clock at the edge (just under 6 h, then 6 h). Then the setting key and its row in the settings screen.
- **Size: small.**

**CHK-30** (L169): "on every checklist that has a positive check."
- **Case: as CHK-28.**
- **What it takes:** a test that a list without a positive-check role gets no offer, and one with it does (an INVENTED list, and the shipped Sidewinder).
- **Size: small.**

**CHK-47** (L172): "They are not shown when a scanned sheet or a past checklist typed by hand is validated: it is a past sheet."
- **Case: cut, and it waits for an answer from Arnaud.**
  - Every run is written with origin `app` (`database_runs_repository.dart` L277). The closing lines are shown for every completed run (`completed_screen.dart` L98–103).
  - map-m7 O10: "Every trip run has origin `app`".
  - The schema already holds `runs.origin` (app, typed, scanned) (database.md L60, L215).
  - His answers: Q11 (`docs/content/app-texts.md` L242–249: "no (it's a past sheet …, the exception is if the manual sheet is dated from the same day)") and Q15 (L269–275: "a) the same day as the scan. b) a scanned paper list.").
  - The question still open, in `questions-for-arnaud.md` Part 3 L333: "…and how a past checklist typed by hand is told from a run whose date was edited."
- **What it takes: code and tests once answered.**
  - The origin added to `RunHead` (`run_view.dart`, `database_runs_repository.dart`, the fake).
  - The condition in `completed_screen.dart`.
  - The way a run becomes `typed`, which depends on the answer.
  - No schema change; no format growth.
- **Size: medium.**

**PRE-22b** (L223): "The version is only shown in an "About" or "Info" tab of the checklist."
- **Case: cut, not built.**
  - D61 (k) lists "the About tab"; map-m7 L59 notes that "The text for "no revision printed" is not drafted yet".
  - The data is there: `ChecklistList.version` (`format_model.dart` L774–775), `madeFrom`, and `SourceDocument {document, revision}` (L724–743).
  - The shipped Sidewinder gives `PROTEC` with `"revision": "nonePrinted"` and `KISS` with "MSL 72.161 Jetsam/Orca Spirit manual R.5".
  - No screen shows a list version today: a grep of `lib/ui` and `lib/data/repositories` for `.version` finds none.
- **What it takes: code and tests.**
  - A new `lib/ui/about/` with a screen and view model, a route file, one line in `app_navigation.dart`, a route class in `route_arguments.dart`.
  - `catalogue_repository.dart` exposes the version and the sources of each list.
  - The entry is the list row of `home_screen.dart`, which opens nothing today (L409–431). A link from the run screen menu is optional.
  - Texts under the prefix `about`, including the line for a revision that is not printed.
  - A test that the version appears only on that screen.
  - No schema change; no format growth.
- **Size: medium.**

**PRE-23** (L223): "That tab also names the manufacturer's document and revision the checklist was made from."
- **Case: as PRE-22b.**
- **What it takes:** the same screen lists each `madeFrom` document with its revision, or the "none printed" line. A test on the shipped Sidewinder and on an INVENTED file.
- **Size: small.**

**Not one of the 15, but cut by D61 (k) and still open:** the hours-and-minutes field of Sidewinder row R22 (V15, `docs/content/sidewinder.md` L550–562). `run_rows.dart` L970–980 shows `runCannotBeTyped`. No row of the requirements reading names it (searched for "hours and minutes"; **not verified** beyond that search).
- There is no `save` method in `runs_repository.dart` for a duration (L159–220 have text, date/time, step state, number, text value, choice, timer), so it needs a seam addition, or a stored form chosen by the main session.
- **Size: medium.** It is the one cut that Arnaud meets on every Sidewinder run (row R22 is optional).

---

## The gates of M4 to M7

The rule (gates.md L15): command 1 exits 0 on `main`, command 2 exits 0, each line of the row is done, and a reviewer who did not write the code has read it. D61 (l): "None of M5, M6 or M7 enters `tools/gates-done.txt` before its full gate review, after the trip."

**All the device runs were done on `f6c707e` (2026-12-08, `trip-device-run.md`).** The rounds K5 to K9 changed the code since: the run screen, the worksheet, the settings, the permission wiring (`1c33754`), the notification icon, and `integration_test/outcomes_test.dart` (`988e750`). My recommendation: run the whole device suite again on the commit each gate is reviewed at, before that milestone is added to `tools/gates-done.txt`.

### M4

The row: "`test/cells/warning_dates_test.dart`, for today and for a run in the past. Device: `integration_test/cell_notification_test.dart` finds the notification pending after a start and after a restart of the device, with notifications allowed".

| Item | Status |
|---|---|
| Requirements | 0 not proven. |
| `test/cells/warning_dates_test.dart` | Exists. |
| `integration_test/cell_notification_test.dart` | Exists. All phases passed on `f6c707e`: without-permission, start, reboot by hand, after-restart, soon, observe (`trip-device-run.md` rows 7). |
| Device run on today's code | Owed: the reminder wiring changed in K7 and K8. |
| Gate review | Not done. |

Other debts tied to the M4 gate:
- D80: "the time limit of a write (D58 (d)) waits for after the trip, with the gate review of M4".
- D58 (d), still open:
  - "a write has no time limit, and "the way back waits" … then holds the diver for ever when the database never answers";
  - "a touch on a notification while a save runs must not lose its failure";
  - a device pass with TalkBack.
- The second part of task K is the time limit of a write. **not verified** that nothing else is left in task K.

### M5

The row: "contrast and target-size tests at the values of P14 and P15 on the run screen (7:1 in the four themes). Device: `integration_test/save_and_kill_test.dart` …".

| Item | Status |
|---|---|
| Not proven | FIELD-16, CELL-05c, CHK-32. |
| Contrast and targets | `test/ui/run/run_screen_guidelines_test.dart` exists and names 7:1, the four themes and 64 dp (its header). |
| `save_and_kill_test.dart` | Exists. Passed on `f6c707e` (write and read phases). |
| Device run on today's code | Owed. |
| Second proofs (gates.md L42–49) | CHK-19 during the run: `test/ui/run/run_fields_test.dart` names it. CHK-31: `runs_repository_test.dart` L745. CHK-32: missing. |
| Gate review | Not done. |

### M6

The row: "`test/timers/` (a minimum, a maximum that stops, "keep going", the two defaults of A1) and `test/worksheet/confirmed_readings_test.dart` … Device: `integration_test/timer_background_test.dart` finds the alert with the application in the background."

| Item | Status |
|---|---|
| Not proven | FIELD-43. |
| `test/timers/` | Exists: `timer_gate_test.dart` with FIELD-10 on both defaults (L133–151), maximum (PRE-17b, L299), minimum (positive check), keep going (L257–274); also `keep_going_test.dart`, `settle_test.dart`. |
| `test/worksheet/confirmed_readings_test.dart` | Exists. It names LIN-19 and PRE-35, the two second proofs of M6. |
| `timer_background_test.dart` | Exists. Phases background, schedule and refused passed on `f6c707e`. The phase "observe" failed by its own procedure (D71 (b)): "installing the next build over the application makes Android 16 remove the notifications". |
| The gate's sentence | The alert in the background has been seen. The observe procedure is still to correct. |
| Device run on today's code | Owed. |
| Gate review | Not done. |
| Filed question | D65 (o) (1) is to be asked "with the gate of M6" (Questions for Arnaud, below). |

### M7

The row: "`test/completion/outcomes_test.dart`: completed, aborted, cancelled, the critical-warning variant, the two closing lines after a completion only. `test/history/no_change_test.dart` … `test/reminders/`. Device: `integration_test/outcomes_test.dart` runs each outcome once."

| Item | Status |
|---|---|
| Not proven | the 11 above. |
| `test/completion/outcomes_test.dart` | Exists. It covers CHK-10, CHK-13 and FIELD-07, CHK-12/33/34/35, CHK-22/23/24, back and done keys (L439–827). |
| `test/history/no_change_test.dart` | Exists. It names CHK-14 and CHK-37. |
| `test/reminders/` | That folder holds the cell-reminder tests. The reminder-list tests do not exist. Rename the gate's folder to `test/reminder_lists/` when they are built (map-m7 O11; gates.md L53). |
| `integration_test/outcomes_test.dart` | Exists. Passed twice on `f6c707e` at the normal text size. |
| At 200% text | It failed at R13. D72 found the cause in the test: "the test scrolling before a line appeared". The test changed after (`988e750`). **not verified** that it passes at 200% now: it was not run again. |
| Device run on today's code | Owed. |
| Gate review | Not done. Also D65 (o) (2), filed "with the gate of M7". |

---

## Kept for later: what is still open

Done means done since the decision, on `main`.

**D61 (k), the cuts of the trip build:**

| Item | Status |
|---|---|
| sub-steps | Open: FIELD-16. |
| the hours and minutes of R22 | Open (above). |
| cells for a past run | Open: CHK-32, waits for R2. |
| the redo offer | Open: CHK-28 to 30. |
| reminder lists | Open: FIELD-21, 51 to 54. |
| the About tab | Open: PRE-22b, PRE-23. |
| the settings of the end of a timer | Open: FIELD-43. |
| past sheets typed by hand | Open: CHK-47, waits for a question. |
| scanned past sheets | CHK-48/49, milestone M9: not owed by M4 to M7. |
| FIELD-08 (hardware filter, cut in trip-build-plan §5) | Built since: `rowApplies` (completion.dart L186). |

**D62 (g):**

| Item | Status |
|---|---|
| the stale comments on the high keys and on the seam of the deletions | Done: commit `6dc3727`, "round of D62 (a), (b), (g) … stale comments on the keys of 2,000,000,000 and above and on the deletions corrected". |
| "a test that `stop()` waits for a pass in progress" | **not verified.** Tests exist for a deletion or a write waiting for a pass (`test/reminders/cell_reminders_test.dart` L1123; `test/startup/cell_reminders_wiring_test.dart` L599), but none was found for `stop()`. |
| "a failed launch of the gate test stops what it started" | **not verified.** |
| the Linux gate test that cannot see an alarm not set again | **not verified.** |

**D65 (o):** both points were filed and are still open; neither is in `questions-for-arnaud.md`. See Questions.

**D68 (b):**

| Item | Status |
|---|---|
| TX11 shown only at the row that fills the linearity | Open. It needs a word of the checklist file format (allowed by D31). |
| the level of the linearity in its own cell | Overtaken by D72 (b): the worksheet is drawn cell by cell, with boxes at the full width under the cell. |
| the check of the cells inside the transaction of the start | **not verified.** |
| the read of the history list | **not verified** which change was meant: `runSummariesOf` existed before D68 (`71d65dc`) and is used at `database_runs_repository.dart` L550. |
| one function for the rows that apply | Open. Two copies remain: `_rowApplies` in `lib/rules/judge_run.dart` L243 and `rowApplies` in `completion.dart` L186. |
| one selection of the worksheet values | **not verified.** |
| an exception in place of an empty cell | Open, kept by design. |
| "at least" in a record | **not verified.** |
| holding back judgements while a field has the focus | Overtaken by D80 (a), D83 and D84 (K8, K9). |

**D69 (d):** **not verified** item by item. No commit after `e770c08` names D69.
- The first test of LIN-22 still has the title "on the shipped files, every bound printed with ">" or …" (`test/rules/lin22_printed_limits_test.dart` L72): likely open.
- The lifecycle `hidden` is only tested inside full cycles (`test/ui/run/parts/timed_step_part_test.dart` L971–979): open.
- The other items (the unit filter and removal-date edge of the cell-correction refusal; a box that waits for its read; the retry of a failed end at a rebuild; "None" under the recorded warnings; the translations of three texts; the abort dialog colours while a write runs; the "already been closed" lines) are **not verified**.

**D70 (e):**

| Item | Status |
|---|---|
| the route of the history written twice | Open: `EntryRoutes` is still in `lib/navigation/run_openings.dart` L34–45, used at `unit_screen.dart` L696. |
| stale comments | Open: `app_navigation.dart` L35–36 still names three route files; there are six. |
| a branch of the outcomes test that can never run | **not verified.** |
| the scratch copies of the agents | Partly open: `.claude/worktrees/review-m4w2-d` still exists. The rest is **not verified**. |

**D71 (a):** settled by the decision itself ("The device tests no longer run it"). It belongs to M0, which met its gate.

**D71 (b):** open. `integration_test/timer_background_test.dart` has not changed since `6517e7f`, before the device run.

**D74 (b):** done. K6 (a): "A menu that closes no longer moves the list". K8 (a): the info of a cell stays while its field has the focus. Pictures 33–35 of `trip-release-package-6.md`.

**D74 (c):**

| Item | Status |
|---|---|
| a screen reader hears nothing for an empty cell | Done, K6 (g) (`test/ui/run/parts/worksheet_lines_real_test.dart` L13). |
| "Required" under a field that holds a value | Done, K6 (b). |
| "%: 95.55%" repeating the sign | Done, K6 (c). |
| the table of a wide screen not in the test of the room | **not verified**; likely open. |

**D77 (d):**

| Item | Status |
|---|---|
| no line after "go on" when the run was closed or gone | Done (K8 (g), `9b8a1a7`). |
| the focus released on the calendar button only | Done (K8 (c), `5225eb1`). |
| the floating line after an abort or a cancel | Done (K8 (b)). |
| the 24 px of the end of the list | Done (K8 (h), `682acce`). |
| the unused PNG files of the old icon | Open. D80: "the unused PNG files of the old icon stay too"; `android/app/src/main/res/mipmap-*dpi/ic_launcher.png` are still there. |

**D79 (e):** all done in K8 (merged `e75997b`):
- one wording for the reminders: D80 (d);
- the line "Android did not allow" not shown after a failed request, and the settings list that no longer jumps around Android's dialog: D80 (e) and D81;
- the outlined button at 200%: D80 (f);
- the test that leaves the settings while Android's settings open, the test that ties `keep.xml`, the constant and the drawable (`b86dfd9`), and the permission proven on the run screen: D80 (g).

**D82 (d):**

| Item | Status |
|---|---|
| an unknown cell type on the slot of a value | Done (K9, D83 (b)). |
| the widget test of a value warning on cell 1 in air | Done (D83 (c)). |
| the order of the boxes of a worksheet line | Done (D84). |
| the picture of the settings at 200% with the line of D81 | Done (D83 (d)). |
| the floating line over a list that ends at the bottom | Open (D85 (c)). |
| the info of a cell before its first reading | Open (D85 (c)). |

**D85 (c):** open. The floating line over the last button of a screen; the info of a cell that appears only with its first reading (a repository change, D83); and the five "Should be corrected" points of `round-k9-review.md` L102–107:
1. A test of the order of two critical boxes on one slot.
2. A test of value warnings of other cells while the focus is in one cell.
3. The full critical text in the test of (c).
4. An "at least" info in the mixed line.
5. A note in the comment of `RunJudgements`, `lib/ui/run/run_fields.dart` L32.

---

## A proposed cut

**Collisions.**
- Every task adds keys to the five `.arb` files. Each task uses its own prefix, and the merges resolve additions only, as the trip waves did.
- `lib/navigation/app_navigation.dart` and `route_arguments.dart` get one line per new route: one task per wave owns them.
- `lib/ui/units/unit_screen.dart`, `run_view.dart` and `database_runs_repository.dart` each have one owner per wave.

**Wave 1** (what a diver meets on the Sidewinder, and what unblocks M4 and M6):

| Task | What | Files | Size |
|---|---|---|---|
| A, rows of the run (M5) | FIELD-16 (with the fix of the ticked sub-step that cannot be answered), CELL-05c. | `lib/ui/run/run_rows.dart`; `.arb` (key `runSubStepNotSupported`); new tests `test/ui/run/sub_steps_test.dart`, `test/ui/run/four_cells_test.dart`, `test/data/repositories/runs_repository_four_cells_test.dart`. Does not touch `run_cases.dart`, `run_view.dart` or the repository. | small |
| B, the redo offer (M7) | CHK-28, 29, 30. | new `lib/rules/redo_offer.dart`; `run_view.dart`, `database_runs_repository.dart`, `test/support/fake_runs_repository.dart` (positive-check keys on the view); `lib/ui/run/run_screen.dart`, `lib/ui/run/run_places.dart`; `test/ui/screen_cases/run_cases.dart`; `.arb` prefix `redo`; tests `test/rules/redo_offer_test.dart`, `test/ui/run/redo_offer_test.dart`. | medium |
| C, the end of a timer (M6) | FIELD-43. | `lib/data/settings/settings_store.dart`; `lib/ui/settings/settings_screen.dart`, `settings_view_model.dart`; `lib/platform/notifications/{notifications,plugin_notifications,fake_notifications}.dart`; `lib/startup/timer_alerts_wiring.dart`; `test/ui/screen_cases/settings_cases.dart`; `.arb` prefix `settingsTimerEnd`; tests under `test/ui/settings/`, `test/startup/timer_alerts_wiring_test.dart`, `test/platform/notifications/`. | medium |
| D, the About tab (M7) | PRE-22b, PRE-23. | new `lib/ui/about/**`, `lib/navigation/routes/about_routes.dart`; `app_navigation.dart`, `route_arguments.dart`; `lib/data/repositories/catalogue_repository.dart`; `lib/ui/home/home_screen.dart` (the `_ListRow` tap); new `test/ui/screen_cases/about_cases.dart` plus its line in `all_cases.dart` / `screens_test.dart`; `.arb` prefix `about`; tests `test/ui/about/`. | medium |

In parallel, with no worktree: the **M4 gate review** (read only) and a **device run of `cell_notification_test.dart`** on today's `main`. If the reviewer does not insist that the time limit of a write belongs to the M4 gate (D80 ties it to "the gate review of M4"), M4 can enter `tools/gates-done.txt` after this wave.

**Wave 2** (after wave 1 is merged):

| Task | What | Files | Size |
|---|---|---|---|
| E, reminder lists (M7) | FIELD-21, 51, 52, 53, 54, and the double route of D70 (e) with its stale comment, since this task owns those files. | new `lib/ui/reminder_lists/**` (list screen and free-timer widget), `lib/navigation/routes/reminder_list_routes.dart`; `app_navigation.dart`, `route_arguments.dart`, `lib/navigation/run_openings.dart`; `catalogue_repository.dart` (the reminder lists of a model; or a new repository plus `lib/startup/application_data.dart`); `lib/ui/units/unit_screen.dart`; `lib/ui/run_closing/completed_screen.dart`; `lib/ui/common/timer_alerts.dart` (a slot for the free timer, if needed); `.arb` prefix `reminderList`; new `test/reminder_lists/**`, `test/ui/screen_cases/reminder_list_cases.dart`; `docs/step-7/gates.md` row M7 (`test/reminders/` becomes `test/reminder_lists/`). Can be split in two: E1 the list, its entries and FIELD-52; E2 the free timer, a stand-alone widget that E1 places. | large |
| F, the R22 field and the redo delay | The hours-and-minutes value of R22 (D61 (k)), and the setting of P27 for the redo delay. | `lib/ui/run/run_rows.dart`, `run_fields.dart` (with the comment of K9 review point 5); `lib/data/repositories/runs_repository.dart`, `database_runs_repository.dart`, `run_view.dart`, the fake; `lib/rules/completion.dart` (when the value counts as present); `settings_store.dart`, `settings_screen.dart`, `settings_view_model.dart`; `lib/ui/run/run_screen.dart` (reading the delay); `.arb`. It touches no file of E. | medium |
| G, tests and procedures | D69 (d) tests; K9 review points 1–4; D62 (g) 1–3; D74 (c) the wide table in `test/ui/screens_room_test.dart`; D71 (b) the observe procedure in `integration_test/timer_background_test.dart`. | Files under `test/**` and `integration_test/timer_background_test.dart` only. It must not touch `test/ui/screen_cases/*`, `test/support/fake_runs_repository.dart` or the tests of E and F. | medium |

After wave 2: the **M6 gate**, as a device run of `timer_background_test.dart` (with the corrected observe phase) and a gate review.

**Wave 3:**

| Task | What | Files | Size |
|---|---|---|---|
| H, the time limit of a write (M4 debt, D58 (d), D80) | The time limit, and a touch on a notification during a save. | `lib/ui/common/write_outcome.dart` and every screen that uses it (`lib/ui/units/*`, `lib/ui/cells/*`, `lib/ui/levels/*`, `lib/ui/settings/*`, `lib/ui/home/home_view_model.dart`, `lib/ui/common/diver_deletions.dart`, and on the run side `run_rows.dart`, `run_fields.dart`, `run_row_parts.dart`, `run_write_queue.dart`, `confirmation_screen.dart` if the outcome type changes). This is why it runs **alone**. | medium |
| I, after H | D68 (b): one `rowApplies` for the rules and the completion; D85 (c): the info of a cell before its first reading, and the floating line over the last button. | `lib/rules/judge_run.dart`, `completion.dart`, `database_runs_repository.dart`, `run_view.dart`, the floating-line widget (**not verified** which file). | medium |

Then: the **device suite on the gate commit** (save_and_kill, timer_background, outcomes at 100% and at 200%, cell_notification) and the **gate reviews of M5 and M7**.

**What waits for Arnaud, and must not hold the rest:**
- **CHK-32** (M5) waits for R2 and for the new question on the cell type below. M5 cannot enter `tools/gates-done.txt` before it: `tools/gate-exceptions.txt` is for what nothing can prove, not for what waits. Once answered, one task: the layer (`local_database.dart`, `drift_local_database.dart`), `runs_repository.dart`, `database_runs_repository.dart`, the fake, the start refusals, `run_fields.dart` / `worksheet_part.dart`, the cell form. Size: large.
- **CHK-47** (M7) waits for the question of Part 3 L333. Then one task: the origin on `RunHead`, the condition in `completed_screen.dart`, and how a run is marked as typed. Size: medium.
- M7 cannot enter `tools/gates-done.txt` before CHK-47 is answered and built.
- M4 and M6 are not held by any question. M6's filed point D65 (o) (1) should be asked now; it does not block the code.

---

## Questions for Arnaud

1. **R2** (`questions-for-arnaud.md` L226, open, needed for CHK-32): "Which installation date do they get: the date of the checklist, no date, or a date you type?"
2. **New, with R2.** A cell created for a past checklist (REQUIREMENTS.md L170: "the cells are created on demand"): which cell type does it get, and which manufacture date? The levels of its type judge the millivolts of that checklist. No file says it; R2 asks only the installation date. Possible answers: you type the type and the dates, or it takes those of the cell installed now at that position.
3. **Part 3, after Q15 of the app-texts sheet** (`questions-for-arnaud.md` L333, open, needed for CHK-47): "how a past checklist typed by hand is told from a run whose date was edited."
4. **D65 (o), filed "with the gate of M6".** When "keep going" is chosen after a long absence, the whole time since the start is recorded as the time held. Is that "the time a test was really held" (REQUIREMENTS.md L92)?
5. **D65 (o), filed "with the gate of M7".** A checklist aborted before any reading records no warning for the age of a cell, though the screen showed that warning at row R10. Should the record of such an abort carry it?

### Critical Files for Implementation
- /home/arnaud/Code/universal-ccr-checklist/lib/ui/run/run_rows.dart
- /home/arnaud/Code/universal-ccr-checklist/lib/data/repositories/database_runs_repository.dart
- /home/arnaud/Code/universal-ccr-checklist/lib/data/repositories/run_view.dart
- /home/arnaud/Code/universal-ccr-checklist/lib/ui/run_closing/completed_screen.dart
- /home/arnaud/Code/universal-ccr-checklist/lib/data/settings/settings_store.dart
- /home/arnaud/Code/universal-ccr-checklist/docs/step-7/gates.md
