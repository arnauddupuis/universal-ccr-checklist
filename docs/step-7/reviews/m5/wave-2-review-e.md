# Review of task E of wave 2 (D90): the reminder lists

## Verdict: merge

No diver sees anything wrong. Each of the five requirements the task claims (FIELD-21, 51, 52, 53, 54) has a test that proves it. Nothing is written in the code, nor in the database on my own run. Arnaud's Sidewinder screens lay out exactly as before. Three of my eight faults went unseen by every test, and there are a few smaller points. All of them are listed under "Should be corrected".

## 1. What I reviewed

- **Commit:** `d5791afa875986a5049f409ad13c86c4244f5bff`, branch `worktree-wf_7ad9bac4-8ca-1`, cut from `db205c8`. The task is `git diff db205c8 d5791af`: 34 files, +3594 / −9, in 8 commits (dfd869a, 7674adb, ccbe461, 0f14518, 48edc5e, f54e3e6, 3107f91, d5791af).
- **Checkout:** `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_7ad9bac4-8ca-2`, detached. `git rev-parse --show-toplevel` gives that path and `git rev-parse HEAD` gives d5791af.
- **My own copy:** one copy without `.git`, in `/tmp/claude-1000/s/999080772659/scratchpad/rv-wave2-e/copy`. I ran my tests and faults there and deleted the whole copy at the end, `build` and `.dart_tool` included.

## 2. Checks

**`tools/check.sh`**, run once in the checkout, first:
- `05:59 +7493 ~1: All tests passed!`
- `test report: 244 suites, 1 skipped test(s), 1 allowed`
- `coverage: 18868 of 19427 lines = 97.12% (minimum 85%)`
- Integration tests on Linux: `03:41 +10: All tests passed!`, then `PASS`
- **Exit code 0.**

**`git status --short`:** empty before and empty after. check.sh changed no tracked file.

**`python3 -I tools/gate.py M7`:**
- Before: `M7: 35 requirements, 6 not proven` (FIELD-21, FIELD-51, FIELD-52, FIELD-53, FIELD-54, CHK-47). I got this by running gate.py in my copy with `test/reminder_lists/` set aside.
- After: `M7: 35 requirements, 1 not proven` (CHK-47).
- FIELD-21 and FIELD-51 are named in 2 test files each, FIELD-52 and FIELD-53 in 3, FIELD-54 in 2.

**Not run:** no device (none started, per the task). The implementer's three device checks belong to the device-tester:
1. A Sidewinder unit shows "Cells" right after "Past checklists".
2. A completed Sidewinder checklist shows the two lines, then "Done".
3. An abort behaves as before.

## 3. My lens, point by point

### (1) Each requirement, sentence by sentence of REQUIREMENTS.md line 100

**FIELD-21:** "All the pre-entry lists (O2ptima Preflight, rEvo pre-jump check, JJ 9.2, FX CCR pre-jump drill) are shown as a reminder too, not as checklists to run just before entering the water, in the first version."
- Test: `reminder_lists_catalogue_test.dart`, "A reminder list is never offered to start". `startableLists` gives the checklists only, and a start asked on a reminder list is refused by the trigger `runs_start_on_a_checklist_of_its_model`, with the database unchanged.
- The Sidewinder test checks that no shipped list is of kind reminder.
- This proves the mechanism only, on invented content. None of the four named lists exists yet: they belong to milestone MC. The map (FIELD-21, "Within M7, a test proves the mechanism on an INVENTED reminder list") and D90 accept that.

**FIELD-51:** "A reminder list is text only in the first version: it has no ticks and nothing is recorded for it."
- Text only: `reminder_list_screens_test.dart`. No Checkbox, Switch, EditableText, button, InkWell or GestureDetector under `ReminderListContent`. In the semantics tree, the only action besides the way back is the timer's "Start".
- Nothing recorded: the catalogue test compares a dump of every table and listens to `LocalDatabase.changes()`; a control test shows that signal does see a write. The screen test compares the database file before and after opening and leaving a list.

**FIELD-52:** "It is shown after the checklist is completed".
- Catalogue: only the list whose `shownAfter` names the completed list; nothing after an abort, for a run in progress, or for a cancelled run.
- Screen: the list is shown in place under the closing lines, its timer under it, then "Done". Nothing after an abort, and nothing in the record.

**FIELD-53:** "and it can be shown at any time from the unit."
- One row per reminder list, in file order. Each row opens its own list.
- Also works on an archived unit and while a checklist is in progress. The rows follow the unit's hardware.

**FIELD-54:** "A timer is offered with the reminders, as a general tool: the diver can start it from the reminder screen, it is not tied to a step and nothing is recorded."
- `free_timer_test.dart` uses a controlled clock: Start, one frame a minute later shows 1:00, back from the background two minutes later shows 3:00, then Stop, then Reset.
- Left and opened again, it is back at 0:00. Its touch targets are at least `runScreenTouchTarget`, and its time line is not a live region.
- The screen test checks that Start, Stop and Reset leave the database unchanged with no change signal.

**"A reminder that is one step inside a checklist … is shown in place, without a tick"** is FIELD-55 (M5). It is not claimed by this task and is not touched.

**Removing each feature makes a test fail:** see point (8).

### (2) Nothing is recorded, nothing is ticked

- **The diff under `lib/`** has no `insert`, `update`, `delete`, `into(`, `save`, settings, TimerAlerts or notification call (grep on the diff). There is no schema change and no new table.
- **My own test** (`rv_own_test.dart`, INVENTED model `rvw`) ran on a real database file:
  - I dumped every row, opened each of the three reminder lists from the unit, checked the semantics tree, started each timer and left each screen.
  - The dump was the same before and after.
  - Under the content of each list: no tick box, no text field, and the only tap action is "Start".
- **In the code:** `_Row` in `reminder_list_content.dart` draws only `Text` and `NoticeBox`.

### (3) The two entries, on content of my own

My INVENTED model `rvw` has two checklists and three reminder lists, in file order:
- `rvw.L1`: its `shownAfter` is undecided.
- `rvw.L3`: it follows checklist L2, and its title is undecided.
- `rvw.L5`: it follows checklist L4.

Results:
- **From the unit:** exactly `[Reminder lists, "Reviewer follows nothing", "Title not decided yet", "Reviewer after two"]`. Each row opens its own list.
- **After completing L2:** exactly L3, in place, with its timer, and not L1. **After completing L4:** exactly L5.
- **In the record of each completed run:** no reminder text.
- **After an abort and after a cancel:** the catalogue gives an empty list, and the screen after a completion shows no `ReminderListContent` and no `FreeTimer`.
- **Result:** `00:09 +1: All tests passed!`

### (4) What Arnaud has today is unchanged

I printed every `Text` with its position and size:
- on the Sidewinder unit screen built from the shipped `assets/checklists`, at the top and scrolled 500 px down;
- on the completed screen of the Sidewinder-shaped run.

I did this at HEAD, then again with only the two new lines removed (`UnitReminderLists(...)` in `unit_screen.dart` and `RemindersAfterCompletion(...)` in `completed_screen.dart`). The 39 lines are identical (`diff`: same). For example, "Past checklists" is at y 430 and "Cells" at y 496 in both, and "Done" is 48 under "Always know your PO2!" in both.

### (5) The timer

- **It reads the clock.** The time is `now() - startedAt`, cut to whole seconds and never below zero. The test advances the clock by a minute and pumps one frame: it shows 1:00. Paused, then two minutes later, then resumed: it shows 3:00.
- **No writes, schedules or permissions.** No `TimerAlerts`, notification or permission appears anywhere in the diff. `timer_alerts.dart` is unchanged.
- **Gone when the screen is left.** It lives in the widget state, and its ticker is cancelled in `dispose`. Tested: opened again, it shows 0:00.
- **Touch targets:** `minimumSize` is `runScreenTouchTarget`, and it is tested.
- **Screen reader:** the time is a plain container, not a live region (tested). The buttons are heard by their name.
- **Weakness:** the claim that no ticker runs in the background is not proven by its test. See point (8), fault 6.

### (6) Every text a diver reads

- **reminderListTimerNote**, "This timer is not tied to a step, and nothing of it is recorded.", says no more than line 100: "it is not tied to a step and nothing is recorded".
- **The other texts** are screen states or headings: "Reminder list", "Reminder lists", "Timer", "Start", "Stop", "Reset", "{time} elapsed", "… not decided yet", the read and gone notices. None names a list, a model or a procedure.
- **reminderListAppliesNotDecided** follows `rowApplies`.
- **The five languages** each have all 16 keys:
  - en: "Draft, not validated by Arnaud: new wording".
  - fr: "Draft, not validated by Arnaud. French translation…", the same form as the existing fr entries.
  - de, es, pl: the draft mark plus "to be reviewed by independent agents (plan, gate 1, \"Translations\")".

### (7) Nothing else changed

- **Every hunk is in the files the brief allows.** `app_navigation.dart` has +2 lines (the import and the table entry), and the implementer said so. `route_arguments.dart` and `reminder_list_routes.dart` are pure additions.
- **`completed_screen.dart`:** one optional parameter `now` (default `systemNow`) on `RunCompletedScreen` and on `ClosingLines`, and one line placing `RemindersAfterCompletion`. `unit_screen.dart`: one import and one line.
- **Not touched:** `input_data/`, `lib/ui/run/**`, the schema, the format, the settings and the wall tests.
- **gates.md:** only the row M7 changed (`test/reminders/` becomes `test/reminder_lists/`). gates.md says: "a milestone may split or rename them, and then corrects this table in the same commit". The table was corrected in 48edc5e, not in 7674adb which created the folder (see "Should be corrected").
- **Changed lines of existing tests, with their reason. No assertion is weakened:**
  - `app_navigation_test.dart`: the eighth route file, its arguments and its `_takes` entry; "seven" became "eight".
  - `screens_test.dart`: `ReminderListRoute(2, 2)` added to the sample arguments.
  - `all_cases.dart`: the new screen cases.
  - `app_fixtures.dart`, `units_fixtures.dart`, `home_screen_test.dart`: the three new interface methods on the fakes.

### (8) Eight faults of my own

All were applied in my copy and run on `test/reminder_lists/` (24 tests, my own test included). The baseline is +24, all passing.

| # | Fault | Tests that fail |
|---|---|---|
| 1 | Rows not filtered by the unit's hardware (`rowApplies` ignored) | 3 (two catalogue tests, one screen test) |
| 2 | Reminder lists given for a run that is not completed (status check removed) | 2 (catalogue FIELD-52 abort test, my own test) |
| 3 | A retired reminder definition (an old version) also listed (`d.retired` check removed) | **none** (also none in `test/data/repositories/`: +293, all pass) |
| 4 | The timer's time made a live region | 1 (`free_timer_test`) |
| 5 | Timer buttons at 48 instead of `runScreenTouchTarget` | 1 (`free_timer_test`) |
| 6 | The ticker kept running in the background (`_away`/`_covered` ignored in `_follow`) | **none** |
| 7 | A sub-row not set in (indent 0) | 1 (screen test) |
| 8 | The draft notice dropped | 2 (screen tests) |
| 9 | The rows of the unit disabled when no write runs (`busy` inverted) | 7 |
| 10 | An undecided section title hidden instead of shown as "Section title not decided yet" | **none**, also in `screens_test` and `screens_room_test` (+2103, all pass) |

### The pictures (I looked at each one)

- **`wave2-e-reminder-list-100.png`:**
  - Bar "Reminder list" with a back arrow, then the list title and the orange draft notice.
  - A two-line section title, "1. Invented first reminder…" on two lines, then a sub-row set in, a note and an app text.
  - "Section title not decided yet", "2. Text not decided yet", "3. Invented reminder of an option" with a grey "Whether this line applies to this unit is not decided yet." box.
  - "Timer", its note, "0:00 elapsed", and a black filled "Start" pill.
  - Nothing is cut.
- **`wave2-e-reminder-list-200.png`** (German, 200%): bar "Erinnerungsliste", a large title on two lines, the draft notice wrapped on four lines, the section title on three lines, the first reminder on four lines; cut only at the bottom of the screen, where it scrolls. Nothing is clipped sideways.
- **`wave2-e-completed-with-reminder.png`:** "Checklist completed", then "Always perform a bubble check." and "Always know your PO2!". Then, with no divider and 16 dp of space, the list title, the draft notice and the rows at full width (no double inset), then "Timer" and "0:00 elapsed". "Start" and "Done" are below the fold, reached by scrolling.
- **`wave2-e-unit-rows.png`:** the unit screen scrolled to "Reminder lists": two outlined full-width buttons ("Invented reminders after the checklist", "Title not decided yet"), then "Cells" with the cell notices. "Past checklists" is scrolled out of view, so the picture does not show what comes above.

## Must be corrected before the merge

None.

## Should be corrected (later)

1. **No test keeps a retired reminder list out** (fault 3). When a new version of a reminder list is seeded, the old one would be listed beside it on the unit and after a completion, and no test fails. Add a catalogue test with a retired version of a reminder list (or a retired model) and expect only the current one.
2. **The test "While the application is in the background no ticker runs" does not prove its name** (fault 6, `free_timer_test.dart`). With the background check removed, it still passes, because a paused binding draws no frame whatever the ticker does. Assert on what runs instead, for example that the periodic timer is gone while paused.
3. **An undecided section title can be dropped silently** (fault 10). `rem.L3` has an undecided section title, but no screen test opens it and expects `reminderListSectionNotDecided`; the screen case only draws it. Add that assertion.
4. **gates.md was corrected in a separate commit.** gates.md L53 says "corrects this table in the same commit". The folder was created in 7674adb and the table corrected in 48edc5e. The merge brings both together, so this is only a process point. Also, the intermediate commit ccbe461 left `app_navigation_test` failing until 3107f91.
5. **A double touch on the timer loses its time.** Stop and Reset take the same place in turn, so with gloves a double touch stops it and at once sets it back to 0:00. Recommendation (D20): put Reset somewhere other than where Stop was, or keep it disabled for about a second after a Stop.
6. **After a completion, the first list's title can read like a third closing line.** It comes right under "Always know your PO2!" with 16 dp and no separator, at nearly the same size. Recommendation: a divider or more space above the first list.
7. **`wave2-e-unit-rows.png` does not show "Past checklists" above the reminder rows.** It does not show the placement it documents; a picture from a little higher up would.
8. **The home screen row of a reminder list still opens only its About tab.** This is not in the task's files, so it is not a defect of this branch. Opening it from the home screen with no unit chosen remains a gap for later.

## Requirements without a test, and the trace

- **M7:** only CHK-47 is still not proven. It is outside this task.
- **FIELD-21:** proven on the mechanism only. The content of the four named lists waits for milestone MC (D90; map FIELD-21).
- **Question F4** ("which list follows which", `questions-for-arnaud.md` per the map) is content. It does not block the code, and this branch decides nothing on it: a `shownAfter` that is undecided follows no completion and is never guessed.
- **Not read:** section 4 of `docs/step-5/research/requirements-trace.md`. My review followed the lens of the task.

## What I did not review

- Nothing on a device.
- The 7 screen cases at 200% in the five languages: I did not look at each picture they make. They ran inside check.sh's `screens_test` and `screens_room_test`, which pass.
- The quality of the de, es and pl translations: they are marked as drafts for independent review.

## Questions for Arnaud

None.
