# Review of task G, wave 3: the join and the run screen before the trip. Lens: state and timers

**Verdict: merge.** The code is right on every point I could check: three real-repository probes (every timer phase compared with `judgeRun`, the return to the front, a change of the units setting) and 17 faults of my own. Nothing must be fixed before the merge. Seven of my faults were not caught by any test, so the gaps in the tests go to Thursday.

## 1. What I reviewed
- Commit 2faed7a (branch `worktree-wf_95838e07-72c-1`, cut from 07d0e69). I read the change with `git diff 07d0e69 2faed7a`.
- Checkout: my own worktree `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_4f9c6366-466-4`, detached. `git rev-parse --show-toplevel` gives that path; `git rev-parse HEAD` gives 2faed7a4f9227a4d11adef7dcf2da7f5011ab1ea.
- The diff also carries docs of the merge 90c618c (the reports and reviews of E and H, `docs/HANDOFF.md`). They are not G's work.

## 2. Checks
- **`tools/check.sh` in the checkout: exit 0** (real 9m40s). Last lines:
  ```
  test report: 185 suites, 1 skipped test(s), 1 allowed
  coverage: 15907 of 16451 lines = 96.69% (minimum 85%), 166 files under lib/, 8 excluded
  SAVE AND KILL: phase write, run 1, three changes
  SAVE AND KILL: phase read, run 1, three changes kept
  01:30 +6: All tests passed!
  PASS
  ```
  - The implementer reported 15909 lines; my run gives 15907. Both pass the minimum.
- **`git status --short`:** empty before, empty after.
- **`python3 -I tools/gate.py`:** M5 "27 requirements, 3 not proven"; M6 "11 requirements, 1 not proven"; M7 "35 requirements, 20 not proven". This matches the report.
- **Shared files:**
  - In the five `lib/l10n` files the change is additions only (8 lines each), directly after `runTitle`.
  - `app_navigation.dart` and `screens_test.dart` are untouched.
  - The repository's tests are unchanged (`test/data/repositories` has no diff).
- **Not run (a device is needed), for the device tester:**
  - the alerts asked again on a real return to the front;
  - the screen kept on under a sheet or the date picker;
  - the place found again after `adb shell am force-stop`;
  - TalkBack on the worksheet fields;
  - the device phases of `integration_test/save_and_kill_test.dart`.

## 3. The seams
- One addition: `unitsSettingNotChosenKey` in `lib/data/repositories/run_view.dart`. `database_runs_repository.dart` now sets `unitsSettingQuestion = unitsSettingNotChosenKey`. The value and the behaviour are the same, and the repository's tests are unchanged.
- `RunPlaces` gains `forget` (`lib/ui/run/run_places.dart`). It is not a seam, but any other implementation of `RunPlaces` must add `forget`.
- `MemoryRunPlaces.ofProcess` is removed.
- `RunsSource` moved to `run_write_queue.dart`. `run_access.dart` is deleted, so a branch of E, H or C that imports it will not compile until it changes that import. I found no such import on this commit, but the branches of E and H were not checked.
- Nothing breaks C, E or H on this commit.

## 4. My lens, point by point
**(1) Every timer through `judgeRun`.** My probe drives the real `DatabaseRunsRepository` on a seeded file database, with the run screen and the parts of M6, and touches the screen's own buttons.
- R35, R37 and R46 each go through: never run, start, stop at a third, run again, the end reached, then "keep going" and stop.
- After each step I compared what the repository stored and what the view judges with `judgeRun(judgementInputOf(snapshot.atClosing, frozen))`.
- All of it holds:
  - never run is `TimerRecord(null, null)`, never a time held of 0;
  - a stop early stores the exact time and gives one `timedTestStopped`, in the view and in `judgeRun`;
  - the end reached stores the duration exactly (R35 1:00, R37 3:00, R46 5:00), with 7 s more on the clock;
  - "keep going" then a stop stores 3:27 and 5:27, with no warning.
- "Keep going" was not offered on R35.

**(2) On open and on resume.**
- My probe starts R35 and R46, sends the application away, moves the clock past R35's end, brings it back, then does a second away-and-back.
- R35's time held is written once, equal to the duration (saves: start, then the end).
- R46's alert is asked again at each return, with slot 34 (its row number) and its end.
- `refresh` is not called by the screen.
- The existing tests cover the rest:
  - opening the screen after an end, on the real repository;
  - a row whose number is null gets no alert;
  - a screen put on top and taken off settles nothing.
- A second guard in `RunTimersJoin.settle` (`row.number == null`) cannot fail alone: `_alertOf` already returns null for a null number.

**(3) `beforeClosing`.** It holds:
- the queue is drained first (G8);
- the time elapsed is saved, and "keep going" saves the time really held (on the real repository, `held > length`);
- `RunAlreadyClosed`, `RunGone` and a failed save each complete with `RunTimersNotSaved` after all the saves (my F1 is caught);
- it cancels no alert.

**(4) One holder.**
- The list is not lazy, and `RunKeepGoing` is a field of `_RunScreenState`. A screen opened again starts with none (tested).
- The lazy-list probe of the review of the seams does not apply to this screen.
- On an alert touch, `openRun` brings back the same State (tested). E's listener is not on this branch.

**(5) No file of `lib/ui` imports the timer model.**
- My search finds no import of it, and no duration or role computed in `lib/ui/run` or `run_routes.dart`.
- An import planted in `lib/ui/run/parts/part_texts.dart` makes `timer_model_sources_test` fail (F13).

**(6) The cases.**
- The six real Sidewinder cases cover the three timers in each phase and the worksheets at R11 and R42. They passed in the check, at 200% in the five languages.
- `screens_test` scrolls every scrollable to its end and checks for cut text at each step, so rows that are not scrolled into view are still checked.
- A case removed from the list would fail no test: nothing lists the expected cases. I found this by search; I did not run that fault.

**(7) Accessibility.** I printed the semantics tree in traversal order, with its empty nodes, on the real list.
- Timed row (R37 is step 31): box, text, "Other answers", "Duration: 3 min, minimum.", "This is the default duration.", "2:50 left", an empty node (the bar), "Stop the timer of step 31".
- The time left is not a live region, so it is not announced every second.
- Targets: box 64×64, Stop 104×64, Start 203×64.
- Worksheet at step 30: "Cell n", the read-only MV cell, "/ .21", the field "Step 30, Cell n, column Actual, mV, Required", then "%". This follows the drawing. The empty nodes are containers.

**(8) Save and kill.** It passes on Linux in the check, and both phases print. The device phases are unchanged.

**(9) What the second implementer added.**
- One screen per run: tested from a page, from a dialog, while on top, with no screen, and after a run is gone. My F6 is caught.
- The place across a new State and a new places object: tested. A cancel followed by a new start with the same id opens at the first step not answered (F36 is caught).
- The units sentence shows on a depth field and not on a sheet question. Its button's 64 dp target is held (F10 is caught).
- The screen is kept on under a sheet, the date picker and a dialog: tested.
- A change of the units setting during a run, with a depth typed and left: zero writes, on the real repository (my probe).

## 5. My faults (17)
Caught (10):

| Fault | Failed test and output |
|---|---|
| F1: `RunAlreadyClosed` counted as saved in `beforeClosing` | `run_join_test`, "run closed meanwhile" / "run gone": `Expected: <Instance of 'RunTimersNotSaved'> Actual: <null>` |
| F6: `bringBack` does not scroll to the row asked | `open_run_test`, "from a page…": `Expected: true Actual: <false>` |
| F10: the settings button below 64 dp | `run_units_setting_test`: `Expected: >= <64.0> Actual: <24.0>` |
| F11: the join's alert one second late | two `run_join_test` alert tests |
| F12: `beforeClosing` settles instead of stopping | `timer_model_sources_test` and four `run_join_test` tests |
| F13: a part imports the timer model | `timer_model_sources_test`: `Actual: ['lib/ui/run/parts/part_texts.dart']` |
| F17: a closed run is settled | "a closed run settles nothing" |
| F19: the place writes not chained | `run_places_test`: `Expected: <2> Actual: <3>` |
| F36: a read of the run gone does not forget the place | "cancelled, then a new run takes its identifier" |

**Survived (7)**, with what the test suite misses:
- **F2: the write-once of the queue keyed without the time held.** `run_write_queue.dart`, `final record = (startedAt.toUtc(), null)`. With it, every stop and every end after a start is swallowed as "saved", so nothing is written. All 206 tests of `test/ui/run` pass.
  - No test drives Start, then Stop or an end, through the screen's queue.
  - My PROBE1 shows the code as written is right.
- **F3: on a return to the front, the run is read before the queue drains.** No test fails.
  - Without the drain: a Stop still queued as the app goes away could be overwritten by the settle with the duration.
- **F4: `inactive` (the notification shade) counted as "away".** No test fails; it would only settle again.
- **F5: the timers settled at every read, not only on open.** No test fails. The writes are absorbed by the write-once; the alerts would be asked again at every read.
- **F7: `bringBack` pops one route instead of `popUntil`.** No test fails. A page over a dialog over the run would leave the dialog on top while `openRun` reports success.
- **F9: the units sentence also shown on a closed run's value.** "a closed run shows the value as typed…" looks for the exact text, so it cannot see the sentence joined to the value.
- **F16: the join on open writes nothing and only asks the alerts.** No test fails: the mounted timer part writes the end itself. So the join's write of the end is a second copy that no test can tell apart.
- **F24:** `SettingsRunPlaces.lastChanged` does not wait for the writes already asked. Minor.

## Must be corrected before the merge
None.

## Should be corrected, can come later (the correction round of Thursday)
1. **A test on the joined screen through the real queue:** Start → Stop → Run again → the end → Keep going → Stop, with each write reaching the repository. It closes F2. My probe is that test: `/tmp/claude-1000/s/999080772659/scratchpad/rv-trip-g-state/probes/zz_probe_g_test.dart`, PROBE1. First in the round: the write-once of the queue can drop a stop, and nothing holds it.
2. **A test where a Stop is still in the queue when the app goes away and comes back after the end:** the stored time held must be the stop, not the duration. It closes F3.
3. **A test with a page over a dialog over the run screen, then `openRun`.** It closes F7.
4. **`run_units_setting_test`, the closed-run case:** look for the sentence with `textContaining`. It closes F9.
5. **Optional:** a test that the alerts are asked once per open or return, not at every read (F5, F4).
6. **For C, and decide on Thursday** (both follow D61 (h), D65 (c) and the type `BeforeClosing`):
   - `beforeClosing` runs at the FIRST touch of the big button, and it stops running timers and saves the time elapsed. If the diver then backs out of the confirmation, the timer stays stopped short. On R35, R37 or R46 the view then shows `timedTestStopped`; on the positive and negative checks that is a critical warning (REQUIREMENTS.md line 92).
   - Their alerts stay pending, because only C's `cancelAll` takes them off. A stopped timer would then still alert.
   - Either cancel the alert of each timer that `beforeClosing` stops (by its slot), or have C cancel them when the diver backs out.
7. **`openRun` pops every route above the run screen, also C's confirmation page and C's abort dialog.** A reason typed in the abort dialog is lost on a timer-alert touch. C must expect this.

## Remarks
- The first implementer moved the progress "n / N" under the bar and gave the worksheets the whole width. These are presentation decisions, and they hold in the cases.
- Nothing kept under a run id reaches the next run when the id is reused:
  - the screen registry forgets a run once it is gone;
  - the place is forgotten on a read of the run closed or gone, and again on dispose.
- The remaining race needs a new start within milliseconds of a cancel, which the implementer notes.
- D65 (n) points met: the six real cases (the real Sidewinder list at 200%) add about 3.5 minutes to `screens_test`, as the implementer reports.

## FOR WAVE 4
- **C and X:**
  - `beforeClosing` stops and saves timers on the first touch, whether the closing then goes on or not (Should 6).
  - It completes normally for an unreadable or gone run.
  - It throws `RunTimersNotSaved` only after every save has ended; then open nothing and write nothing.
  - Cancel and abort also go through it, so a failed timer save also blocks a cancel.
  - `openRun` pops what is above the run screen, C's pages and dialogs included.
- **The device tester:**
  - the list in point 2;
  - CHK-27 is proven only across a new State and a new places object over the same store; a real `force-stop` is the device check;
  - on a real return to the front, watch that R46's alert stays at its end and is not duplicated.
- **The domain-checker:** the R35, R37 and R46 time-held values in point 4 (1) are the ones to check.
  - On the shipped list R35 offers no "keep going".
  - The rows are numbered steps 26, 31 and 34: R35 is 26 by order, R37 is 31 and R46 is 34 by the probes. These are the numbers the alerts and the spoken names use.
  - A timer that ends while the app is away is recorded at exactly its duration.

## Questions for Arnaud
None.

## Scratch
`/tmp/claude-1000/s/999080772659/scratchpad/rv-trip-g-state` (244K): `probes/zz_probe_g_test.dart`, `probes/zz_probe_sem_test.dart`, `fault.py`, `faults/*.txt`, `faults.log`, `sem.log`, `check-tail.log`. The copy of the project is deleted.

**Verdict: merge.**
