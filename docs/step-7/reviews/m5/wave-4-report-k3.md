
# Task K3, wave 4 of the trip build: report of the round, continued after the cut

All 11 items of K3's list are corrected and committed, and `tools/check.sh` exits 0 on the last commit with a clean tree. I continued the cut task in its own worktree. Seven commits came from the first implementer, and nobody had reviewed them. I checked them against the code and planted each item's fault again in a scratch copy. One fault still passed every test: the start-up line of item 2. I added one test for it and committed it. Everything else was already in the seven commits.

## The state of the branch
- **Worktree:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_e00a8304-235-3
- **Branch:** worktree-wf_e00a8304-235-3, cut from main at 2758760 (still an ancestor of HEAD).
- **Commits:** the first implementer's work starts at 2758760 and ends at 37d4da4. I started from 37d4da4 and ended on **38e9ebd**.
  - 76c30e6: items 1, 4, 5 and 6
  - c152bba: items 2 and 9
  - 6517e7f: item 3
  - cd3983a: items 10 and 11, and the description of item 9
  - 9621999: item 7
  - b8b7bbb: item 8
  - 37d4da4: an analysis warning (an import listed twice in the worksheet test)
  - 38e9ebd (mine): item 2, the test at the level of `startApplication`
- **`git status --short`:** empty.
- **Scratch:** /tmp/claude-1000/s/999080772659/scratchpad/trip-k3. Before me, a second continuation (run wf_6cd88892-2dc) had started a `tools/check.sh` here. That check was killed (SIGTERM, when the old session was closed), and it left no change in the tree. I deleted its leftovers (c2/) and my own copy at the end.

### `tools/check.sh`
- **On 37d4da4, before any change:** exit 0.
- **On 38e9ebd:** exit 0. Its last lines:
```
test report: 200 suites, 1 skipped test(s), 1 allowed
coverage: 17505 of 18104 lines = 96.69% (minimum 85%), 181 files under lib/, 8 excluded
== integration tests on the Linux target
00:46 +6: .../integration_test/timer_background_test.dart: (tearDownAll)
00:46 +6: All tests passed!
PASS
EXIT=0
```
- **"This database has already been closed":** the unit-test step prints it 6 times. Each time it is a drift rollback when an isolate is abandoned (`ServerImplementation._abandonExecutor`). Because the test files run in parallel, the log cannot say which file prints it. My own files print none: `flutter test test/startup/timer_alerts_wiring_test.dart test/ui/run/parts test/timers` printed "+237: All tests passed!" and the phrase 0 times. I did not chase it further. It is for the main session or K1, K2 or K4.

### The gate lines
- **M5:** 27 requirements, 3 not proven: FIELD-16, CELL-05c, CHK-32.
- **M6:** 11 requirements, 1 not proven: FIELD-43.
- **M7:** 35 requirements, 11 not proven: FIELD-21, FIELD-51 to FIELD-54, CHK-28, CHK-29, CHK-30, CHK-47, PRE-22b, PRE-23.
- The test of item 11 deliberately does not name CHK-32: it quotes line 170 as the part that this version leaves out.

## A seam that was changed
None. Item 2 adds an optional constructor parameter `dataOpened` to `StartedTimerAlerts` (lib/startup/timer_alerts_wiring.dart). That class is the wiring, which is K3's file, not a listed seam. The parameter has a default, so every other caller behaves as before.

## The items
How the faults were checked: I planted each fault again on the code of the branch, with the first implementer's script (`faults.py`, `gate_faults.py`) and my own (`faults2.py`, `faults3.py`). The results are in faults2.log, faults3.log and gate_faults.log of the scratch folder. The first implementer's own log (faults1.log) recorded the tests of the ticker as **NOT catching** its fault, and two of its JSON faults never ran. I re-ran every fault rather than trust that log.

1. **A failed write of the end leaves no control. Corrected in 76c30e6.**
   - The part now shows "Run again" while the end could not be written (`_endFailedFor`). The end is written again at the next view of the run.
   - Fault: no "Run again" and no new write after a failed end. 2 tests failed: "a save of an end that failed leaves a control…" and "'Run again' after a save of an end that failed starts the timer again", with `Found 0 widgets with key [<'timerRunAgain'>]`.

2. **The touch of an alert dropped at a cold launch. Corrected in c152bba and 38e9ebd.**
   - The lookup now waits for the opening of the data with no limit (`dataOpened`). The limit of two seconds counts only from then.
   - Fault "the limit back on the opening", in the wiring: the test "the touch that launched the application on a slow phone…" failed with `Expected: [RunRoute(17)] Actual: []`.
   - Fault "start_up.dart no longer gives `dataOpened`" (the place of the original defect): it passed every test, 50 of 50. I added a test on a real database whose folders are given only after twice the limit of fake time. With the fault, that test failed with `Expected: [RunRoute(1)] Actual: []`.

3. **The device phases of the M6 gate test must fail when the phone cannot alert. Corrected in 6517e7f.**
   - "background" and "schedule" now fail unless the phone alerts when locked (reach `alertsWhenLocked`) and the outcome is exact. "observe" fails unless the alert is in the shade.
   - A new phase, "refused", covers exact alarms refused. The file's header says how the device tester runs each phase.
   - The Linux phase (no phase) runs each device check on both sides: it passes in `tools/check.sh` ("+6: All tests passed!").
   - Three faults, each planted on the Linux target, each exit 1 with `Expected: throws <Instance of 'TestFailure'>`:
     - "background" and "schedule" pass on a phone that cannot alert;
     - "observe" accepts an alert still pending;
     - "refused" passes on any phone.

4. **The ticker of a running timer keeps running in the background. Corrected in 76c30e6.**
   - The ticker stops when the application is hidden, paused or detached, and while a page covers the part.
   - The part then wakes once, at the end of the timer, to write the end and show it. Back in front, the time is drawn again from the clock at once.
   - Fault "ticker in the background": `Expected: <241> Actual: <266>` (reads of the clock).
   - Fault "ticker under a page": `Expected: <247> Actual: <297>`.
   - Fault "no wake at the end": 2 tests failed, the end was not written.

5. **The six survivors A10, A12, A13, A14, B4, B7, and the title B9. Corrected in 76c30e6.**
   - A10: 3 tests failed, `Found 1 widget with key timerReach`.
   - A12: 3 tests failed (completed, aborted, cancelled), "The change could not be saved." found.
   - A13: `Expected: 'Held 0:23 of 5 min.' Actual: '4:37 left'`.
   - A14: the R37 test failed, `Found 0 widgets with text "This is the default duration."`. The R35 and R46 tests assert `findsNothing` for that line.
   - B4: `Expected: true Actual: <false>` (a heading above another column).
   - B7: `Found 0 widgets with type "NoticeBox"`.
   - B9: the title test failed.

6. **The part tests hold the words a diver reads. Corrected in 76c30e6.**
   - For R35, R37 and R46, the test reads the duration, its unit, its kind and "keep going" from the quoted lines of docs/content/sidewinder.md. For R37 it reads GR2 ("- Value: 3 min", "- Kind: minimum") from docs/content/cell-types.md.
   - Each duration is checked against REQUIREMENTS.md line 219 (R35, R37) or line 93 (R46).
   - Faults planted in assets/checklists/sidewinder.json, in the copy:
     - R46 lasting 4 min: `Expected: 'Duration: 5 min, minimum.' Actual: 'Duration: 4 min, minimum.'`
     - R35 a minimum: `Expected: 'Duration: 60 s, maximum.' Actual: '… minimum.'`
     - R46 without "keep going": 2 tests failed, `Found 0 widgets with key timerKeepGoing`.
     - R35 with "keep going": the model refuses the file at loading, so the test file fails to load.

7. **A stop at the end while keeping going. Corrected in 9621999.**
   - A note on `timerPhase` in lib/rules/timer_model.dart; the model's behaviour is unchanged.
   - A test in test/timers/keep_going_test.dart pins what the note says.
   - The part forgets the "keep going" choice and cancels the alert at a stop that was saved, also when its save ends after the part is gone (its row scrolled away).
   - Fault "no forget at a stop": 6 tests failed, `Expected: null Actual: KeepGoingChoice[…]`.
   - Fault "a save that ends after the part is gone counts as not kept": 2 tests failed.

8. **What the wiring test claims of the runner. Corrected in b8b7bbb.**
   - The false comment is corrected.
   - A new test on a real database where the runner of the application keeps the listener: one screen of the run at launch; once that screen is left, a touch opens the run again; a touch while it is on top keeps the same State.
   - A second new test: two different runs touched before the application is shown are both opened, in order.
   - Fault F4 (only the first touch opened), planted in lib/navigation/run_openings.dart in the copy only: `Expected: [41, 42] Actual: [41]`.
   - Fault "a runner that does not listen": 2 tests failed.
   - No defect of the runner was found.

9. **One rule for the language of the two channels. Corrected in c152bba.**
   - The channel of the timer alerts is now named in the language the application shows. It is told by the title of the alert, the `timerEndTitle` of one of the five languages, because a `TimerAlert` carries no locale.
   - Fault "the channel in the phone's language": `Expected: 'Alertes des minuteurs' Actual: 'Timer alerts'`.

10. **One set of texts for the alert of a timer. Corrected in cd3983a.**
    - `timerAlertTitle` and `timerAlertBody` are removed from the five files.
    - Nothing uses them: a grep of lib/, test/, integration_test/ and docs/content finds them nowhere outside the generated localizations. The gate test now uses `timerEndTitle` and `timerEndBody`.
    - There is no fault to plant for a removal.

11. **The sentence of a position with no cell. Corrected in cd3983a.**
    - The new wording is in the table below.
    - Fault "the old English text", planted in the generated app_localizations_en.dart: `Expected: contains 'this version cannot record' Actual: '…: nothing can be entered.'`

**Existing tests I corrected:** none in files outside my list. The first implementer's commits changed only files of the task.

## The new or corrected texts
| Key | English | Kind | Source |
|---|---|---|---|
| worksheetNoCell (corrected) | "{cell}: no cell is installed at this position at the date of the checklist, and this version cannot record a value without one." | (a) | REQUIREMENTS.md line 170; D61 (k); D65 (n) |
| timerAlertChannelName (description only) | "Timer alerts", unchanged | (a) | D65 (p): now in the language the application shows |
| timerAlertTitle (removed) | — | — | D65 (j) |
| timerAlertBody (removed) | — | — | D65 (j) |

The four translations of worksheetNoCell:
- **fr:** "{cell} : aucune cellule n'est installée à cette position à la date de la liste de contrôle, et cette version ne peut pas enregistrer de valeur sans cellule."
- **es:** "{cell}: no hay ninguna célula instalada en esta posición en la fecha de la lista de comprobación, y esta versión no puede registrar un valor sin ella."
- **de:** "{cell}: An dieser Position ist am Datum der Checkliste keine Zelle eingebaut, und diese Version kann ohne Zelle keinen Wert erfassen."
- **pl:** "{cell}: w dniu listy kontrolnej w tej pozycji nie ma zainstalowanego ogniwa, a ta wersja nie może zapisać wartości bez ogniwa."

All four are drafts that no diver has checked.

## For the device tester
- Run the M6 gate phases as the new header of integration_test/timer_background_test.dart says: "background" and "schedule" need the two grants and now FAIL without them; "observe" FAILS while the alert is still pending; "refused" needs `appops ... SCHEDULE_EXACT_ALARM deny`.
- With a timer running, send the application to the background:
  - the alert should come at the end;
  - back in front, the time left should be right at once (the ticker stops in the background).
- Do the same with a page over the run.
- Launch the application cold from the touch on a timer alert, on the Pixel 8a: the run should open, not the home screen.
- Android keeps a channel's name once the channel exists. On a phone that already has the channel, its name may stay in the old language.

## For the domain-checker of the whole run
- What the diver reads changes in one sentence only: worksheetNoCell.
- After a failed write of the end of a timer, "Run again" is offered.
- What a run records does not change. The only exception is the case of a stop exactly at the end while keeping going: the closing no longer stops that timer a second time, so the time held stays the duration.

## For the content-drafter (after the trip)
- worksheetNoCell, in the five languages.
- timerAlertTitle and timerAlertBody are removed.

## Decisions taken
- **Item 9:** the language of the channel is inferred from the title of the alert. The alternatives were a new member of the `TimerAlert` seam or a change to app.dart, which is not my file. A title in none of the five languages falls back to the previous rule.
- **Item 2:** `dataOpened` is an optional parameter whose default treats the data as already open.
- **Item 1:** both of the reviewer's options are done: "Run again" at once, and the write again at the next view of the run.

## Changes I need in files that are not mine
None.

## What I did not do
- No device run, as the brief says.
- I did not find the source of the 6 "already been closed" messages.

## Questions for Arnaud
None.
