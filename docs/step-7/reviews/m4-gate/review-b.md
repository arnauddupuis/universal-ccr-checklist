# Gate review of M4, reviewer B: units, cells changed one by one, settings, the levels editor

**What I reviewed:** commit `e6d13c5`, a detached checkout in my own worktree `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_c92ad99c-8ff-2` (`git rev-parse --short HEAD` = `e6d13c5`). I wrote probes and planted faults only in one copy at `/tmp/claude-1000/s/999080772659/scratchpad/gate-m4-b/copy`. That copy is now deleted. The logs are kept in the same folder.

## Checks

| Check | Result |
|---|---|
| `tools/check.sh` (run once, first) | **exit 0**. Last lines: `02:55 +10: All tests passed!` / `PASS` / `EXIT 0`. Unit and widget tests: `+7768 ~1: All tests passed!`. Coverage: `19144 of 19702 lines = 97.17% (minimum 85%)`. Integration tests on Linux passed. Log: `gate-m4-b/check.log` |
| `git status --short` before and after check.sh | empty, both times. It was still empty after all probes. |
| `python3 -I tools/gate.py M4` | `M4: 32 requirements, 0 not proven` |
| Device line of the gate (`integration_test/cell_notification_test.dart`: the notification is pending after a start and after a restart of the device, with notifications allowed) | **not run (needs a device)**. Give it to the device-tester. |

## My 20 requirements

Every sentence below was found word for word in REQUIREMENTS.md with `grep -F`, one match each.

| Req | Sentence (REQUIREMENTS.md) | Test opened | Verdict | Why |
|---|---|---|---|---|
| PLAT-21 | L32 "On a unit that I have not validated yet, the application shows a visible notice, for example "Draft, not validated: do not use it for a dive"." | units_on_data_test (every shipped model, real database), unit_screen_test, cell_screen_test, change_and_remove_test (removal), new_unit_screen_test, home_cells_test, startup/draft_notice_test | proven (see finding 1) | The notice shows exactly when the repository says the model is not validated, on the home, unit, cell, removal and new-unit screens. The change-cell screen and the cell form also draw it, but no test holds them. |
| PLAT-11 | L37 "**Units:** a setting, Metric or Imperial." | settings_on_data_test (real database, new start), settings_screen_test, db test | proven | Metric, Imperial and Metric again are each kept after a new start of the application. |
| CELL-01 | L131 "Every cell has its own identity." | cells_on_data_test, units_cells_settings_test | proven | A change creates a new id, and the old cell keeps its own screen. |
| CELL-19 | L132 "Cells are changed one by one: we are not supposed to change all cells at the same time." | cells_on_data_test, change_and_remove_test, db test | proven | One write changes one position. The other position is untouched. |
| CELL-20 | L133 "A cell does not change position and does not move to another unit, not in the first version (technically possible but highly unlikely)." | units_cells_settings_test, cell_form_test | proven as decided | The form offers no other unit. Position and type are refused once recorded values point to the cell (D40 (f)). |
| CELL-02 | L135 "A cell records its manufacture date as well as its installation date." | cells_on_data_test, cell_form_test, db test | proven | Both dates are typed through the form and read back from the database. |
| CELL-22 | L135 "On my cells the manufacture date is just a year and a month, with no day (for example `2026-08`)." | cells_on_data_test, manufacture_date_field_test | proven | "2026-08" is stored as a month, with a null day. |
| CELL-03 | L136 "A cell does not need to record which device reads it (controller or backup)." | units_cells_settings_test | proven | The `cells` table has no column for the device. |
| CELL-04 | L137 "The number of cells is mostly defined by the model: ... rEvo *can* have 5." | new_unit_screen_test (invented models with 3 and 5 cells) | proven as far as M4 can | Only the Sidewinder ships, with 3 cells. |
| CELL-05a | L137 "The O2ptima CM exists with 3 or 4 cells: we support both, as both exist in the real world." | new_unit_screen_test (invented model with 3 or 4 cells) | proven as far as M4 can | No O2ptima sheet exists yet (README, "Kept"). |
| CELL-05b | L137 "The user chooses 3 or 4 cells when creating the unit," | new_unit_screen_test, units_on_data_test | proven | The larger count is chosen and stored. |
| CELL-06 | L138 "Some cells are galvanic, others are solid state sensors." plus the Symbios and rEvo sentences | cell_form_test, cell_screen_test, cells_on_data_test | first sentence proven; the rest is open | What the rest means for the application is question R9, still open. The behaviour today is held by tests named "present behaviour, not decided (R9)" (cell_form_test:208, units_repository_test:689). |
| CHK-01a | L165 "Settings with the user's name, ..." | settings_on_data_test, settings_screen_test | proven | The name is kept after a new start. Spaces only give no name. My probe saw the next run take it. |
| CHK-01b | L165 "its owned CCR units" | settings_on_data_test, units_on_data_test, new_unit_screen_test | proven | Units are created, listed, archived and brought back. |
| CHK-01c | L165 "default one (if only one unit is owned it is the default one)" | units_cells_settings_test, diver_settings_repository_test, home_cells_test, settings_on_data_test | proven | With one unit it is the default. With two, the one chosen is kept after a new start. |
| CHK-01d | L165 "dark/light/system mode" | settings_screen_test, app_shell_settings_test | proven | Each choice applies at once and is kept after a new start (settings store). |
| CHK-01e | L165 "the units (Metric / Imperial)" | as PLAT-11 | proven | |
| CHK-01f | L165 "and the language" | settings_screen_test, app_shell_settings_test | proven | The language applies at once and is kept after a new start. |
| CHK-17 | L179 "...tell the application that it changed the O2 cells (this sets the change date to now)." | cells_on_data_test, change_and_remove_test | proven | One touch dates the change today. The old cell gets today as its removal date. |
| CHK-18 | L179 "If no information are available, the user need to be able to input an approximate date for the last change date." | cell_form_test, change_and_remove_test, cells_on_data_test | proven | A past date is typed and stored, for a change and for a new cell. |

## Probes

Each probe ran on a real database seeded with the shipped files (the invented "trial" model where options are needed), on a 412 x 915 view. After each one I read the database again.

- **Units.**
  - I created one unit for every cell count (2 and 4) and every set of options (none, O1, O2, both) of the "trial" model, at 100% and at 200%. Each one was stored exactly as chosen.
  - A name of spaces only is refused ("Give the unit a name.") and nothing is stored.
  - Emptying the name in the correction is refused, and the old name stays.
  - A 404-character name is stored exactly, with no exception at 100% or 200%.
  - The same name on two units is accepted: two units are stored. Nothing forbids it.
- **Cells.**
  - The form refuses a future installation date, a future manufacture month, and a manufacture date after the installation date. Nothing is stored in each case.
  - A cell with no date is stored with both dates null. The unit screen then shows both blue infos (installation date missing, manufacture date missing).
  - A second cell at a filled position: the unit screen offers no entry there, and the repository refuses it (`DiverRefusedException(secondInstalledCell)`).
- **A cell changed with a typed past date (2026-06-01).** The old cell keeps its own dates (2025-12 and 2026-01-10) and gets 2026-06-01 as its removal date. The new cell, with a new id, takes the position from 2026-06-01.
- **A correction after the change.**
  - Moving the new cell's date before the removal date is refused. The diver sees "Two cells of this position would be installed on the same days.", and nothing is written.
  - A later date corrects the new cell in place (same id). The old cell is untouched.
- **Archive and default unit.**
  - With two units, touching the card of B opens B.
  - The name, the default unit (B) and Imperial are still there after a new start on the same database. The home screen shows the start rows under B.
  - Archiving A from its screen removes it from the home screen, and the default stays B. A is brought back from the archived list.
  - The next run starts on B.
- **Levels editor.** I edited the galvanic age-from-installation level from 12 to 10 months.
  - The home card and the cell screen then show "Warning: Age limit reached: 10 months (edited) from its installation." The cell screen says "(limit edited by you)", info from 2026-10-15, warning from 2026-11-15.
  - Back to the shipped value, "(edited)" goes on both screens: info from 2026-12-15, warning from 2027-01-15.
  - Not probed: an edit that the shipped sheet no longer matches. `level_editor_test.dart` covers it (D41, D44 (l)), but I did not re-run it against a fault.
- **A closed run against every M4 write (item 6).** I aborted a run with mV values, then: renamed the unit, edited every editable level, corrected a cell's dates, changed a cell, changed the diver's name, switched to Imperial, and archived the unit.
  - Unchanged: the fingerprint, the warnings, the draft flag, the diver's name, and the values per cell and position.
  - What did change, all decided or display only:
    - The head shows the current unit name (database.md line 143: not frozen, by decision).
    - Row R10, the cell ages, follows the cells of today (D65 (h), said on screen).
    - Row R24, the weight, is displayed in the current setting: 10 kg is shown as 22.05 lb. This is a display conversion; the stored value does not change.
  - Tests that hold this: `test/history/history_real_test.dart` (a cell changed and corrected after the closing) and `test/data/immutability_test.dart` (the triggers).
- **Permission notice (item 5)**, read, no fault planted. It shows only while the reminders want the permission, and not on an archived unit. "Not now" hides it until the next start, with no storage. Nothing asks for the permission at start: `reminder_permission_test.dart:240` and `:276` expect `timesAsked` 0.

## Planted faults (each restored after its run)

| # | Fault | Where | Tests run | Result |
|---|---|---|---|---|
| 1 | The save drops the manufacture date | cell_form_view_model.dart:331 (`manufactureDate: null`) | test/ui/cells, test/ui/units | **4 fail**: cell_form_test CELL-02/22, cells_on_data_test CELL-02/22/CHK-18/CELL-06, and 2 in cell_view_models_test |
| 2 | A setting read from the wrong place: the default unit taken from the "chosen" field rather than the effective default | diver_settings_repository.dart:110 | settings, repository, startup, home | **fails**: diver_settings_repository_test "the default unit: with one unit, that one" (Expected 1, Actual null). settings_on_data_test also times out under this fault but passes in 12 s on clean code. |
| 2' | (dropped) Default taken as the first unit on the home screen | home_screen.dart:173,178 | | No change of behaviour, because the repository already lists the default first. Only screen-reader tests failed. |
| 3 | A cell change overwrites the old cell (corrects it in place) | units_repository.dart changeCell | test/ui/cells, units_repository tests | **4 fail**, including cells_on_data_test CHK-17/CELL-19/CELL-01 |
| 4 | A refusal not shown to the diver | cell_form_screen.dart:280 (`text: null`) | test/ui/cells | **2 fail**: cell_form_test "a refusal is said under the button…" and "a position correction refused…" |
| 5 | The unit screen reads once and does not follow the database | unit_view_model.dart:77 (`concerns` → false) | test/ui/units, test/ui/cells | **7 fail**, including unit_screen_test "reads again on a change of its cells" and cells_on_data_test |
| 6 | The home screen opens the wrong unit | home_screen.dart:293 (opens id − 1) | home, startup, units, cells, settings, app | **1 fails**: home_screen_test "a touch on a card opens the screen of its unit" |
| 7a | Draft notice dropped from the change-cell screen | change_cell_screen.dart:131 | test/ui and test/startup (4206 tests) | **NONE**: `+4206: All tests passed!` |
| 7b | Draft notice dropped from the cell form (new or corrected cell) | cell_form_screen.dart:180 | test/ui and test/startup (4206 tests) | **NONE**: `+4206: All tests passed!` |

## Findings

### Stops the gate
None.

### Does not stop the gate
1. **No test holds the draft notice on two M4 screens** (faults 7a and 7b; `lib/ui/cells/change_cell_screen.dart:131`, `lib/ui/cells/cell_form_screen.dart:180`). Today both screens draw the notice, so nothing wrong is shown. But a change could remove it silently, and a diver would then change or enter a cell of a draft unit with no notice on that screen. PLAT-21 is proven on the unit's main screens (home, unit, cell, removal, new unit).
   - **Correction:** add one widget test per screen with keys `changeDraftNotice` and `cellFormDraftNotice`, a sealed unit against a draft unit, naming PLAT-21, as `change_and_remove_test.dart:296` does for the removal.
2. **CELL-06 beyond its first sentence:** the tests that hold the behaviour today ("present behaviour, not decided (R9)", cell_form_test:208 and units_repository_test:689) do not name CELL-06.
   - **Correction:** name CELL-06 in those two tests, or add a `tools/gate-exceptions.txt` line saying the rest waits on R9. That way the coverage says where the rest of the sentence stands.
3. **No test says that editing a level after a run is closed leaves its record unchanged.** It holds by construction, because the record is judged from its frozen copy, and my probe confirmed it.
   - **Correction:** add that case to `history_real_test.dart`, next to the cell change and correction it already makes after the closing.
4. **Not run:** the device line of the gate (`integration_test/cell_notification_test.dart`, pending after a start and after a restart of the device). It goes to the device-tester.

## Requirements without a test, and gaps of the trace
- None of my 20 lacks a test.
- Gaps of section 4 of requirements-trace.md that touch my part are answered: G20 and G21 by REQUIREMENTS.md lines 132 and 135; G25 by the frozen copies; G31 by line 37. Still open and kept as decided: R9 (CELL-06) and F8 (no draft notice in the levels editor, D44 (s)).

## Not reviewed
- The age-warning dates, the scheduler and the notifications (CHK-19, CHK-43 to CHK-46, CELL-24 to CELL-26, CELL-07b, CELL-11c, PLAT-30, PLAT-31): the other part of this review.
- TalkBack, and screens drawn with the real font: device work.
- Changing the theme or language and checking the next start against shared_preferences on a real phone.
- Item 6 has no planted fault.

## Questions for Arnaud
None.

**The gate of M4 is met for my part.** The device line of the gate still has to be run by the device-tester.
