
# Task G, wave 3 of the trip build: the join (report of the task, after the continuation)

The first implementer was stopped by the usage limit before it could report. I continued its work in the same worktree and I answer for all of it. I did not call the advisor.

## Seams: no change
No member of a seam was changed or added: `runs_repository.dart`, `run_view.dart`, `run_row_parts.dart`, `timer_alerts.dart`, `RunRoute`, and the constructors of `CompleteButton` and `RunClosingMenu`. There is one new public type, outside every seam: `RunTimersNotSaved` in `lib/ui/run/run_join.dart`. It is the error that the future of `beforeClosing` completes with. `RunsSource` was a typedef of S's file `run_access.dart`, not a seam. It moved, unchanged, to `lib/ui/run/run_write_queue.dart`.

## tools/check.sh
- **On 90c618c (the branch as the first implementer left it): exit 1.** Every step passed up to the integration tests. Unit tests: "All tests passed!"; coverage 96.69%. Then `integration_test/save_and_kill_test.dart` failed on Linux:
  - The write phase printed `SAVE AND KILL: phase write, run 1, three changes`.
  - Then the test failed with `Failed assertion: ... '_pendingExceptionDetails != null': A test overrode FlutterError.onError but either failed to return it to its original state`, followed by `FAIL: XDG_DATA_HOME=... flutter test integration_test -d linux`.
  - The cause: the no-phase test started the application twice and never put back the error handlers of the first start.
- **On b4e19c7 (my last commit), with a clean tree: exit 0.** Last lines:
```
05:52 +4755 ~1: All tests passed!
test report: 181 suites, 1 skipped test(s), 1 allowed
coverage: 15833 of 16376 lines = 96.68% (minimum 85%), 166 files under lib/, 8 excluded
SAVE AND KILL: phase write, run 1, three changes
SAVE AND KILL: phase read, run 1, three changes kept
00:55 +6: All tests passed!
PASS
real 7m39,772s
exit=0
```
- `tools/check.sh` runs the integration tests on the Linux target, so no separate run is needed. I also ran the save-and-kill test alone after the fix, with the same command as the script: exit 0, both phases printed.

## The gate lines (`python3 -I tools/gate.py M5`, `M6`, `M7`, on b4e19c7)
- **M5:** "27 requirements, 3 not proven". The three are FIELD-16, CELL-05c and CHK-32. None is a point of the join: CELL-05c is the O2ptima CM, and CHK-32 is cells created on demand.
- **M6:** "11 requirements, 1 not proven". FIELD-43, "The behaviour at the end of a timer can be modified in the settings", is not in this task.
  - FIELD-45 is named by 6 test files, among them `test/ui/run/run_join_on_data_test.dart`.
- **M7:** "35 requirements, 20 not proven". They are FIELD-07, FIELD-20, FIELD-21, FIELD-51 to FIELD-54, CHK-24, CHK-25, CHK-28, CHK-29, CHK-30, CHK-10, CHK-11, CHK-47, CHK-34, CHK-39, CHK-13, PRE-22b and PRE-23. They belong to C and H, and to the outcomes test of X.

## Worktree, commits, status
- Worktree: `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_95838e07-72c-1`. Branch: `worktree-wf_95838e07-72c-1`.
- The task was cut from 07d0e69. My continuation started at 90c618c.
- Commits of the first implementer (`git log 07d0e69..HEAD`):
  - 67cdfc1: the join itself.
  - 3d3b043: the tests of the join on the fake.
  - 67c5213: the join on the real repository.
  - 5885b65: the real Sidewinder in the cases; worksheets take the whole width; the progress drawn under the bar.
  - b73b1b6: the screen-on-top test.
  - a6c50ff: `run_access.dart` deleted, `RunsSource` moved to the queue.
  - 90c618c: a merge of main, done by the main session's script.
- My commits:
  - be364fe: the save-and-kill fix.
  - b4e19c7: the spoken name of a part's field, and FIELD-45 kept only where it is proved.
- `git status --short`: empty.

## What was built, item by item
1. **The parts in the slot: done** (67cdfc1).
   - `RunRoutes.runScreenOf` gives `parts: M6RunRowParts(now: now, alerts: alerts)`.
   - The fallback of S stays for a part that gives null (`run_rows.dart`, `?? RunTimerFallback` and `?? RunWorksheetFallback`).
   - There is ONE `RunKeepGoing` per screen: `final RunKeepGoing _keepGoing` in `_RunScreenState`, passed in every `RunPartContext`.
   - Tests:
     - `open_run_test.dart`, "the run screen of the route reads the runs of the diver's data, and its slot holds the parts of M6…".
     - `run_join_test.dart`, "the ONE holder of the "keep going" choices lives as long as the screen…": the choice survives a new read, and a screen opened again starts with none.
2. **On open and on resume: done** (67cdfc1).
   - `RunTimersJoin.settle` (`lib/ui/run/run_join.dart`) calls `settleStepTimers(view.stepTimers, now())` and writes each time held through the queue. A timer whose end passed is written at its duration, as the model gives it.
   - It schedules `scheduleEnd` for each running timer. The slot is `RunRowView.number` of the row whose key is the timer's step key; a row with a null number gets nothing.
   - On open, it runs on the first ready read (`_settledOnOpen`).
   - On resume, it runs only after `hidden`, `paused` or `detached` followed by `resumed` (`_away`). It waits for the queue to drain, reads the run again, then settles.
   - A screen put on top and taken off settles nothing.
   - A record of a timer is written once: `RunWriteQueue.saveTimer` skips a record identical to the last one it saved for that step. So an end seen both by the join and by the part writes once.
   - ONE place calls `TimerAlerts.refresh()` on a return to the front: A's wiring (`lib/startup/timer_alerts_wiring.dart:199`, `AppLifecycleListener(onResume: …refresh())`). The screen never calls it.
   - Tests in `run_join_test.dart`:
     - "when the screen opens…": the time held written once at the duration; the alerts with the slot of the number and the texts of the part; no alert for a null number; a closed run settles nothing.
     - "when the application comes back to the front…": this test also asserts `alerts.calls` does not contain `refresh`.
     - "two returns write a time held once".
     - "a screen put on top and taken off … is not a return".
3. **beforeClosing: done** (67cdfc1). `RunTimersJoin.beforeClosing` does, in this order:
   - waits for `queue.drained`;
   - reads the run again;
   - calls `stepTimersAtClosing(view.stepTimers, now(), keptGoing: keepGoing.byStep)`;
   - saves each write through the queue and waits for all of them;
   - throws `RunTimersNotSaved(stepKeys)` after all have ended when any outcome is not `WriteDone(Saved)` (D65 (c)).
   - It cancels no alert.
   - Tests in `run_join_test.dart`, group "before a closing": the time elapsed; "keep going" gives the time really held; a timer past its end gives its duration; a field typed then the big button (the field's write lands first, one read after it); three failure cases (`RunAlreadyClosed`, `RunGone`, a failed save), each completing with `RunTimersNotSaved` after both saves.
4. **The real Sidewinder in the cases: done** (5885b65).
   - How the views are made: `test/ui/run/real_sidewinder_reads.dart` builds them with the REAL `DatabaseRunsRepository` on a database file seeded from `assets/checklists/`, through the fixture of R's tests. A case cannot hold a database open across its frames, so the cases then serve those views through the fake.
   - Six cases in `test/ui/screen_cases/run_cases.dart`:
     - timers ready / no reading;
     - running / readings typed with the second column and its line;
     - reached / half typed;
     - keep going chosen;
     - stopped short / the linearity with its warning;
     - run again.
   - Each case scrolls the first timer into view.
   - **Time I measured:** `flutter test test/ui/screens_test.dart --plain-name "the real Sidewinder run"` took 54 tests, 3:33 (216.9 s wall). Every "run" case together took 100 tests, 4:00 (244 s). So the six real cases add about 3.5 minutes to that file.
5. **Save-and-kill: done.** The no-phase test runs the write and read phases on temporary folders with the real repository (67cdfc1). My fix in be364fe: `started.handlers.restore()` after each phase, plus a `tearDown` with `ErrorHandlers.installed?.restore()`. The device phases are unchanged, for Friday.
6. **A screen on top: done.**
   - Test: `run_join_test.dart`, "a screen put on top and taken off…". It checks the same `TimedStepPart` State, the timer still running, no read, no write and no alert asked again.
   - S's tests already hold the queue and the focus under a screen on top.
7. **The real repository in the route: done** (67cdfc1, a6c50ff).
   - `runs: context.read<DiverData>().runs`.
   - `RunsData`, `runsSourceOf` and `RunsNotReachable` are deleted. The whole of `run_access.dart` went: once they were gone it had no executable line, and the coverage check refused it. `RunsSource` now lives in `run_write_queue.dart`.
   - `RunCaseData` no longer implements `RunsData`.
   - The integration test that failed on purpose was replaced in the same commit.
8. **One screen per run: done** (67cdfc1).
   - `ShownRunScreens.bringBack` (`run_screen.dart`) holds the shown screens by run id. If the screen of that run is in the same navigator, it calls `popUntil` to that route and brings the asked row into view. `openRun` pushes only otherwise; its signature is unchanged.
   - A screen that finds its run gone forgets itself, so a reused run id gets a new screen (D65 (d)).
   - Tests in `open_run_test.dart`: no screen (it pushes); from an invented page (same State, row in view, only home under it); from a dialog; a touch while on top changes nothing (no read, no write); a run gone, then its id reused, pushes a new screen.
9. **The reads of the view: done.**
   - `RunViewModel.concerns` covers runs, runContent, settings and cells.
   - Tests:
     - `run_join_test.dart`, "the screen reads the run again on a change of the cells…";
     - "a number that a new read shows otherwise (the unit setting changed) is never saved";
     - S's `run_screen_test.dart` for settings.
10. **The texts of an alert: done.**
    - `_alertOf` in `run_screen.dart` uses `timerEndTitle` and `timerEndBody(number, durationWords(...))`, as the part does. Test: `expectedAlert` in `join_fixtures.dart` compared with what was scheduled.
    - The doc comment of `RunScreen`, "THE LIST IS NOT LAZY…", says what a lazy list would require of the join.

**Added in the continuation, from the review of S, accessibility, "FOR THE NEXT WAVE", G** (b4e19c7):
- The number field that a part asks for (`RunRowsContext.partOf`) is now named for a screen reader with the existing key `runStepValueSpoken` ("Step {number}, {label}"), as the fields the screen draws itself are. Before, a cell of R11 and the same cell of R42 were read the same.
- No new key.
- Test: `test/ui/run/join_semantics_test.dart`.

## Where I left the plan, a map, a report or a seam
- **Seam:** none changed.
- **Layout changes** (5885b65), presentation decisions of the first implementer:
  - A worksheet takes the whole width of the list instead of the column beside the box. `run_rows.dart` splits `_rowDetails` into before, sheets and after.
  - The progress "n / N" is drawn under the bar, not in it: at 200% it squeezed the title of the real list to a few letters per line.
- **The cases push the route themselves:** they push `RunRoutes.runScreenOf(..., now: screenCaseNow)` with `MaterialPageRoute`, not through `openRun`, to give the screen the clock of the cases. This is test code only.
- **The report of A said to "push the run screen … unless it is already on top" in `lib/navigation`.** D65 (d) and (e) give that to `openRun` (G) and to E's listener; `openRun` now does the "bring back".

## Requirements my tests prove
FIELD-45, "The time a test was really held is recorded." (REQUIREMENTS.md line 92). Three tests in `test/ui/run/run_join_on_data_test.dart`, on the real repository, read the time held back through it:
- a timer ended while the screen was away, recorded once at its duration;
- a timer running at the big button, recorded at the time elapsed;
- "keep going" then the big button, recorded at the time really held (D63 (d)).

CHK-07 (the part that Linux holds): `integration_test/save_and_kill_test.dart`, now passing.

The tests of the join on the fake no longer carry the id FIELD-45. They prove only that the screen asks for the save; the record is the repository's.

## Faults
They were planted one at a time in a copy in my scratch folder, with `/tmp/claude-1000/s/999080772659/scratchpad/trip-g/tools/faults.py`. The first implementer's logs held no result of a fault, so I planted all of them. All were caught; the copy was deleted afterwards. Each entry gives the fault, then what the tests printed.

- **G1, openRun pushes a second screen:**
  - `Expected: same instance as _RunScreenState … Actual: _RunScreenState#…`
  - in "from a page put on top…" and "from a dialog…" (open_run_test).
- **G2, the view not read again on a change of the settings:**
  - `Expected: <1> Actual: <0>`
  - in S's test "the list the screen reads again on a change of … the settings".
- **G2b, the same for the cells:**
  - `Expected: <1> Actual: <0>`
  - in "the screen reads the run again on a change of the cells".
- **G3, the slot left plain in the route:**
  - `Found 0 widgets with type "TimedStepPart"`
  - in "the route … its slot holds the parts of M6". The first planting failed at compilation; I planted it again with its import.
- **G4, a new RunKeepGoing per build:**
  - keep going then the big button gave `Expected: ['saveTimer(41, sidewinder.R37, …, 301000000)'] Actual: []`;
  - "the ONE holder…" found the `timerKeepGoing` button again.
- **G5, settleStepTimers not called on resume:**
  - `Expected: a value greater than <1> Actual: <1>` (the run was not read again).
- **G6, settled twice on resume AND the queue's write-once removed:**
  - `Which: at location [1] is …`: a second save of the same time held, in "when the screen opens…" and "comes back…".
  - G6b, the queue's write-once removed alone: the same failures.
  - Settling twice alone is absorbed by the queue by design.
- **G7, the time to now written for a timer past its end:**
  - `Expected: [... 60000000] Actual: [... 120000000]`
  - and `Expected: [... 180000000] Actual: [... 181000000]`.
- **G8, beforeClosing does not wait for the queue:**
  - `Expected: <1> Actual: <2>` (the closing read the run before the field's write landed).
- **G9, beforeClosing with keptGoing empty:**
  - on the fake, `Actual: []`;
  - on the real repository, `Expected: TimerRecord(... held: 0:05:01) Actual: TimerRecord(... held: 0:03:00)`.
- **G10, beforeClosing completes normally after a failed save:**
  - `Expected: <Instance of 'RunTimersNotSaved'> Actual: <null>` (closed meanwhile, gone).
- **G11, an alert for a row whose number is null:**
  - `Expected: empty Actual: [TimerAlert(0, …)]`.
- **G12, a slot from the index of the row:**
  - `TimerAlert(2, …) instead of` the number of the row;
  - on resume, `WhereIterable<TimerAlert>:[]`.
- **G13, the alerts not scheduled again after a resume:**
  - `at location [1] is …`: one alert only.
- **G14, an import of lib/rules/timer_model.dart in lib/ui:**
  - [E] in "no file of lib/ui or lib/navigation imports the timer model…".
- **G15, the screen of a run gone still stands for the next run:**
  - `Expected: exactly 2 matching candidates … Found 1 widget with type "RunScreen"`.
- **G16, a screen put on top and taken off settles again:**
  - `Expected: an object with length of <1> … has length of <2>`.
- **G17, the closing does not stop a running timer:**
  - `Expected: ['saveTimer(41, sidewinder.R37, …, 10000000)'] Actual: []`.
- **G18, no settlement on open:**
  - `Expected: [ … Actual: []` (no alert asked).
- **G19, a part's field named without its step:**
  - `Expected: non-empty Actual: WhereIterable<String>:[]`.
- **The integration fault (the handlers not put back between the phases):** seen on the branch as found, with `tools/check.sh` at exit 1 (above).

## New texts
None. No `runJoin` key was needed. The spoken name of a part's field reuses S's key `runStepValueSpoken`.

## FOR THE SECOND IMPLEMENTER (in this worktree, as I leave it)
1. **The place kept across a kill (D65 (k)).**
   - Where it is today:
     - the interface `RunPlaces` in `lib/ui/run/run_places.dart`;
     - the screen uses `widget.places ?? MemoryRunPlaces.ofProcess` (`_places` in `run_screen.dart`);
     - `RunRoutes.runScreenOf` (`lib/navigation/routes/run_routes.dart`) passes no `places`.
   - What to add: an implementation over the settings store, reached through `DiverData`; a screen may not import `lib/startup` except `application_data.dart` (the wall). Pass it in `runScreenOf`.
   - Forget the place when the run is gone (D65 (d): run ids are reused). `_forget()`, called from `_modelChanged` on `ScreenGone` or `RunGone`, is the hook.
2. **The sentence of the units setting (D65 (f)).**
   - A depth or a weight that waits for Metric or Imperial is drawn in `RunNumberField` (`lib/ui/run/run_fields.dart`). See the lines around `final unit = unitText(texts, widget.spec.unit)` and `unitNotDecided = widget.spec.unit is RunUnitNotDecided`, and `unitText` and `whyText` in `lib/ui/run/run_texts.dart`.
   - The view gives `RunUnitNotDecided(why)`. D65 (f) says the key of that wait becomes a constant of the seam, as an addition.
3. **The screen kept on under the sheets and dialogs of the run (D65 (g)).**
   - `_applyAwake` in `run_screen.dart` uses `_onTop = ModalRoute.isCurrentOf(context)` (set in `didChangeDependencies`). Any route above, a dialog, a bottom sheet or a date picker, makes it false and releases the screen.
   - Distinguish the routes the run opens (popup and dialog routes pushed from the run screen) from pages.
   - Keep the rule of D62 (e): released under another page.
   - Mind `ShownRunScreens.bringBack`, which pops dialogs above the run.
4. **The keys of the worksheet fallback** (review of S, state, "Should 1"): `RunWorksheetFallback` in `lib/ui/run/run_rows.dart`, the loop that builds a `RunNumberField` or a `RunNoField` per cell (around `spokenName: spoken`). Its children have no key yet.

## FOR WAVE 4
- **X (the integration test of the outcomes) and C:**
  - `beforeClosing` either completes normally or throws `RunTimersNotSaved` (`lib/ui/run/run_join.dart`), always after every save has ended. On the error, open nothing and write nothing.
  - For an unreadable or gone run it completes normally and writes nothing: no timer of such a run is known.
  - It cancels no alert: C calls `TimerAlerts.cancelAll`.
  - `openRun` brings back the existing screen (popping what is above it, dialogs included) and returns at once. It pushes only when no screen of that run is shown.
- **The correction round:**
  - Two quick `openRun` calls before the first frame of the first screen could still push two screens: the screen registers itself in `didChangeDependencies`.
  - The six real cases add about 3.5 minutes to `screens_test.dart`. Under D65 (n) they are the "real Sidewinder list at 200%".
- **The content-drafter:** no new text from G.
- **The domain-checker:**
  - A timer whose end passed while the application was away is recorded at its duration exactly, as the model gives it.
  - "Keep going" lives in memory only (D61 (h)): a screen opened again forgets it, and the closing then records the duration.
  - D65 (o), "keep going" after a long absence, is untouched.

## FOR THE DEVICE TESTER
- `integration_test/save_and_kill_test.dart`, device phases unchanged: the commands are in its header (write, `adb shell am force-stop`, read).
- What only a device shows:
  - the alerts asked again on a real return to the front;
  - TalkBack reading "Step n, Cell p, column …" on the worksheet fields;
  - the run screen at 200% on the real list.

## Decisions taken
- I fixed the integration test rather than loosening it: the handlers are put back after each phase.
- The fake-repository tests no longer name FIELD-45; only the tests on the real repository do.
- I reused `runStepValueSpoken` for a part's field rather than adding a key.
- The first implementer's choices, which I keep:
  - the queue writes an identical timer record once;
  - "resume" is `hidden`, `paused` or `detached`, then `resumed`;
  - the screen registry `ShownRunScreens`;
  - the layout changes listed above;
  - the cases served by real-repository views through the fake.

## Changes I need in files that are not mine
None.

## What I did not do
- The four items of the second implementer.
- Anything of D65 (n). The spoken-name item was not in (n): the review of S names G for it.

## Questions for Arnaud
None.
