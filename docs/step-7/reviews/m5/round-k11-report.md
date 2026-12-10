## Round K11 (decision D95): the implementer's report

All four letters, (a) to (d), are built. `tools/check.sh` exits 0 on my last commit and the tree is clean. Each fault I planted made a test fail, except F5 when it is tested the way the brief says; the tests now catch it another way (first section below).

### Seams changed
None. Every change to `lib/` is in my two files, `lib/ui/run/parts/timed_step_part.dart` and `lib/ui/reminder_lists/free_timer.dart`. One public static constant was added: `TimedStepPart.noPressAfterChange`. No other file of `lib/` was needed.

### Sentences of the brief that the code proved false
1. **(d2) "the write of the end held open: the button is at its place, disabled, with the text timerSaving (fault F5 must now fail)".** Holding the write of the end open never reaches the branch that F5 removes (`else if (_writing) buttons([again])`).
   - While the end is being written, `_save` has already set `_pending` to the settled record. So `timerPhase` returns `TimerReached(recorded: true)`, and the button drawn is the "saving" one, from the `if (recorded)` branch.
   - The branch F5 removes is reached only when the end comes while the write of the START is still running, and only if something else makes the screen draw again (while its write runs, the part does not tick).
   - Proof: I planted F5 and ran my first version of the test, which only held the write of the end open. It printed `00:11 +25: All tests passed!`.
   - I kept the test the brief asks for (the end's write held open: the button at its place, disabled, "Saving…"). I added a test that covers F5: the start's write is held open, the clock passes the end, and a new read of the run draws the part again. With F5 planted, that test fails (3 failures; see (d)).
2. **"Existing tests will break … and the integration tests … `integration_test/outcomes_test.dart` and `integration_test/timer_background_test.dart`".** None of the integration tests touches a button of a timer: `grep` for timerStop, timerRunAgain, timerStart, timerKeepGoing, "Run again" or "Stop" in `integration_test/` finds nothing. So no integration test broke because of the wait, and none was changed for it. `timer_background_test.dart` was changed only for (d3).

The five changes of (a) are as the brief says; I checked each in `_live`, `_start`, `_stop` and `_keepGoing`.

### tools/check.sh
- **Before any change** (at 6d69fef): `06:38 +7716 ~1: All tests passed!`, `test report: 249 suites, 1 skipped test(s), 1 allowed`, coverage 97.15%, integration tests on Linux `02:48 +10: All tests passed!`, `PASS`, **EXIT=0**.
- **On my last commit, 864f610:**
  ```
  06:25 +7754 ~1: All tests passed!
  test report: 250 suites, 1 skipped test(s), 1 allowed
  coverage: 19143 of 19702 lines = 97.16% (minimum 85%), 194 files under lib/, 8 excluded
  02:05 +10: All tests passed!
  PASS
  EXIT=0
  ```
- I also ran `integration_test/timer_background_test.dart` alone on Linux under `xvfb-run`, after the (d3) change: `00:06 +1: All tests passed!`, EXIT=0.

### Worktree, branch, commits
- Worktree: `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_b6d84c27-54c-1`
- Branch: `worktree-wf_b6d84c27-54c-1`
- Started from 6d69fef. `git rev-parse --show-toplevel` gave the worktree, and 6d69fef is an ancestor of HEAD.
- Commits, in order:
  - 034333a (c)
  - 3401216 (b)
  - 40166a9 (d3), (d4)
  - b25154e (a): the code, and the corrections to existing tests
  - 327e5b3 (a), (d1), (d2): the new tests
  - f88e168: imports of that test
  - 1288b39 (d2): the F5 case
  - 864f610: the pictures
- `git status --short`: empty.

### (a) Buttons take no press for one second — done (b25154e, 327e5b3, f88e168, 1288b39)

**How the wait is built** (`lib/ui/run/parts/timed_step_part.dart`):
- **The length:** `static const Duration noPressAfterChange = Duration(seconds: 1)`, next to `redrawEvery`, with a comment that cites D95 (a).
- **Where the moment is kept:** two fields of the State.
  - `_firstShown`: the key of the button last drawn at the first place while it could take a press with the screen in front.
  - `_noPressFrom`: the clock instant the wait started.
- **What starts it:** `_drawnFirst(key, pressable:)`, called in each case of `_live` with the key of the first button. The keys are timerStart, timerStop, timerKeepGoing and timerRunAgain; at an end not recorded and not failed, there is none.
  - It does nothing while a write runs (`pressable` is false), while the app is away (hidden, paused or detached), or while a page covers the part.
  - Otherwise, if `_firstShown` is set and differs from the new key, `_noPressFrom = widget.now()`.
  - So the second counts from the first frame that draws the new button able to take a press. That is after "saving" and the read, so a slow write cannot eat it.
  - A new State has no wait: a run opened, a row scrolled into view, or a timer that had already ended or been stopped.
  - Back in front after a change made in the background, the first frame in front starts the wait.
- **What ends it:** `_noPressNow()` reads `widget.now()` when the button is pressed. The wait is over when `now >= from + 1 s` or `now < from` (a clock moved back). Either case clears it.
- **How a press is refused:** the `onPressed` of each button of the part becomes `() { if (_noPressNow()) return; onPressed(); }`. This covers a touch, the tap action of a screen reader, and the keyboard (they all call `onPressed`).
  - Within the second nothing is written, no alert is scheduled or cancelled, no "keep going" is chosen, and nothing is redrawn.
  - The button stays enabled, so it looks the same and a screen reader hears the same.
- **What a test pumps:** nothing more. No timer and no frame are needed at the end of the wait, because a press reads the clock. A test moves the clock it gave the part past `TimedStepPart.noPressAfterChange`; where the clock is real, it waits one second.

**New tests:** `test/ui/run/parts/timer_no_press_test.dart`, 25 tests. They use the real shipped list through `real_sidewinder_reads.dart` and the route, on 412 x 915 with a bar of 48 and a controlled clock.
- **The chain, for R35, R37 and R46 at 100% and 200%:**
  - "Start timer" works at once.
  - (5) Start timer → Stop: a press within the second leaves the calls of the fake repository and of `FakeTimerAlerts`, and the drawing (key, label, place, size, pressable of each button, and the status line), exactly as before. After the second it stops, with a cancel.
  - (1) Stop → Run again: within the second, nothing, and the time held is kept. After it, a new start.
  - (5) Run again → Stop: within the second, nothing.
  - At the end, with the write of the end held open, (d2): the button is at its place, disabled, "Saving…", and a press does nothing. The clock then moves 3 s before the write returns.
  - (2), R35: right after the write, nothing, and the last save is still the end. One second later, a new run.
  - (3), R37 and R46: right after the write, nothing, both at "Keep going" and at "Run again" beside it. One second later, "Keep going" is chosen with no write.
  - (d1): "Stop" is at the same top and left as the first place.
  - (4) Keep going → Stop: within the second, nothing. After it, a stop and a cancel.
- **Other tests, per row:**
  - Through the semantics action and the keyboard (Enter, Space), a press within the second does nothing. What a screen reader is told (label, button, enabled, tap) is the same within the second and after it. After the second, the keyboard runs the timer again and the semantics action stops it.
  - A first drawing on a timer already stopped, or already ended, takes a press at once.
  - A clock set back 2 s during the wait: the button takes the press.
  - Back to the front after the end was reached in the background: within the second, nothing; after it, the press works.
  - (d2, F5): the end reached while the start's write runs, drawn by a new read of the run (`emit`). The status line reads "Time reached", and the button is at its place, disabled, "Saving…".

**Faults**, each planted in a scratch copy and run with `flutter test test/ui/run/parts/timer_no_press_test.dart`:

| Fault | Tests failed | What it printed |
|---|---|---|
| No wait at all | 12 | `Expected: ['saveTimer(41, sidewinder.R35, 2026-12-07T18:00:00.000Z, null)']  Actual: [ … Which: at location [1] is [` |
| Wait only for Stop → Run again | 8 | the same kind of message, on R35, R37 and R46 at both scales |
| Wait counted from the saving frame (the instant of the end), not the end of the write | 2 (R35 at 100% and 200%) | `Which: at location [4] is [` |
| Wait also at the first drawing | 24 | `Expected: an object with length of <1>  Actual: []` |
| Second button (Run again beside Keep going) not held | 4 (R37 and R46 at both scales) | `Which: at location [4] is [` |

**Existing test lines changed because of the wait.** Each one moves the clock past the wait; no assertion was weakened.
- **`test/ui/run/parts/timed_step_part_test.dart`**
  - "run again overwrites": two `await row.advance(tester, TimedStepPart.noPressAfterChange);` lines, before "Keep going" and before "Stop". Each was pressed in the frame its button appeared.
  - "kept going, then stopped":
    - One advance before "Keep going", which was pressed at the end.
    - The expected `held` gains `TimedStepPart.noPressAfterChange +`. The diver now keeps going one second later, so the time really held is one second longer. The equality stays exact.
  - "stopped exactly at the end":
    - One advance before "Keep going".
    - Then `row.clock.at = row.started.add(row.timer.length);` before "Stop". A stop exactly at the end can only happen through the screen if the clock moves back, and a clock moved back ends the wait.
    - The assertion `held: row.timer.length` is unchanged.
  - "a stop whose save ends after the part is gone": two advances, before "Keep going" and before "Stop".
- **`test/ui/run/parts/timer_button_place_test.dart`**: `clock = clock.add(TimedStepPart.noPressAfterChange); await frames();` before the press on "Run again" after the end. Its comment was rewritten.
- **`test/ui/run/run_join_on_data_test.dart`**: `clock.advance(TimedStepPart.noPressAfterChange); await _settle(tester);` before "Run again", which was pressed right after "Stop", and before "Keep going", which was pressed right after the end was written. Their comments were rewritten. The expected values are computed from the clock afterwards, so those lines are unchanged.

### (b) The room of "Reset" stays — done (3401216)
- `free_timer.dart`: `_resetShown` is set at the first "Stop". From then on, the line of "Reset" is always laid out. When there is nothing to reset, it holds an `IndexedStack` (key `freeTimerResetPlace`) that shows an empty box the size of a disabled "Reset": nothing drawn, nothing to touch, nothing heard. Before the first "Stop" the timer is drawn as before.
- **New tests** in `test/reminder_lists/free_timer_test.dart`:
  - The screen after a completion with the invented reminder list, at 412 x 2400 and 412 x 915, at 100% and 200%. The rects of "Done" and of the timer are the same after the first Stop, after Reset, after the next Start and after the next Stop. The room is empty and not heard. "Reset" comes back to the same rect.
  - A double touch on "Reset", at its centre and at points 2 px above its lowest edge: the screen stays (`RunCompletedScreen` is found, `UnitScreen` is not) and the time is 0:00.
  - The screen of a reminder list at 100% and 200%. Nothing is drawn under the timer there, so the test checks that the timer's box and the title above it do not move.
  - The task G tests on Stop and Reset pass unchanged.
- **Faults:**
  - Room dropped after Reset: 7 failures, e.g. `Expected: Rect…(16.0, 1575.0, 396.0, 1639.0)  Actual: Rect…(16.0, 1503.0, 396.0, 1567.0)` and `Found 0 widgets with type "RunCompletedScreen"` (the double touch pressed "Done").
  - Room kept only until the next Start: 6 failures, e.g. `Expected: Rect…(16.0, 1516.0, 396.0, 2248.0)  Actual: Rect…(16.0, 1588.0, 396.0, 2248.0)`.

### (c) The version guard — done (034333a)
- `namesAVersion(name)` is now `name.replaceAll(_otherWords, '').toLowerCase().contains('version')`.
- `_otherWords` is `RegExp(r'conversions?|aversions?', caseSensitive: false)`: one pass from the start of the name, the words simply removed. Its comment states the contract.
- The unit test lists both lists of D95 (c) name by name, plus a few more: `VERSION`, `CONVERSION_VERSION` and `aversionVersions` are flagged; `unitConversion`, `conversionOf`, `Conversions`, `AVERSION` and `Aversions` are not.
- Changed existing lines:
  - `'versioned'` moved from the "not flagged" list to the "flagged" one, because the contract changed.
  - The test's name and the file's header comment now say the new contract.
- The guard flags no new name in `lib/`: all 583 tests of the file pass. So `_notAListVersion` is unchanged.
- **Fault:** with the old pattern, the unit test fails with `Expected: true  Actual: <false>  versioned`.

### (d) The tests the reviews name — done
- **(d1)** In the chain of (a): after "Keep going", "Stop" is at the same top and left, at 100% and 200%. Fault F8 (Stop drawn under the time while keeping going) gives 4 failures: `Expected: 104.0 (±0.01)  Actual: <220.0>`.
- **(d2)** See (a) and the first section above. F5 gives 3 failures in "the end reached while the write of the start still runs".
- **(d3)** (40166a9) In the fake run of `integration_test/timer_background_test.dart`:
  - A first start with the exact alarms refused must throw and must leave no mark.
  - A second start after `cancelAll()` (pending empty, shade empty) must throw. That start removes the mark, so a new first start follows.
  - The phase on a device is unchanged, and the header lists the two new checks.
  - Faults, run on Linux: G (the shade checked only while still pending) prints `Expected: throws <Instance of 'TestFailure'>  Actual: <Instance of 'Future<_Start>'>  Which: emitted _Start:<_Start.observed>`. H (the mark written before the check) prints `Expected: false  Actual: <true>`.
- **(d4)** (40166a9)
  - `reminder_lists_catalogue_test.dart`: a run completed under version 1, then version 2 seeded → `remindersAfterCompletion` gives the newer definition with its new title.
  - `reminder_list_screens_test.dart`: the same on the real screen after the completion, on a real database. It shows "Invented reminders after, second version" and not the v1 title. REQUIREMENTS.md line 100: "A reminder list is text only in the first version: it has no ticks and nothing is recorded for it."
  - The model.retired check of `_remindersOf`: the seeding always retires the lists of a model it retires, so I built the state by hand: `UPDATE models SET retired = 1` on the raw file, with the lists left unretired, and the test asserts that state first.
  - Fault (the check removed): `Expected: empty  Actual: [ReminderList:ReminderList[2, rem.L2, …`.

### The pictures, and what I saw
They were made by a test in my scratch folder (`k11_pictures_test.dart`) that pumps the real screens in the Roboto and Material Icons of the Flutter SDK, then copied into `docs/step-7/trip-device-run/`.
- **k11-reset-room-1-stopped, -2-after-reset, -3-started** (412 x 2400, 100%):
  - "1:23 elapsed", an empty place where "Stop" was, "Reset" on the right.
  - After Reset: "0:00", "Start" at Stop's place, and an empty band where Reset was.
  - After Start: "Stop" at the same place, the band still empty.
  - "Done" is at y 1143–1207 in all three; the test printed the same rect three times.
- **k11-reset-room-200-1, -2, -3** (412 x 915, 200%): the same three states. "Done" stays at y 811–883, and nothing under the timer moves.
  - Under the bar at 200% there is a small fragment of a glyph. It is the end of a line scrolled behind the bar, not a K11 change.
- **k11-timer-wait-R37** (100%): row 31, the positive check, inside the second after its end. "Keep going" (black) and "Run again" (outlined) are drawn as usual, with "Time reached: 3:00." under them. A touch on "Keep going" had just been made and nothing changed. There is no grey and no difference from the normal look.

### FOR THE DEVICE TESTER
- After any change of the button of a timed step, every button of that step ignores touches for one second, counted on the phone's clock from the moment the new button can be pressed. The changes are: Start timer → Stop, Stop → Run again, at the end → Keep going or Run again, Keep going → Stop.
  - A script that touches the next button must wait more than one second after the new label appears. During "Saving…" the wait has not started yet.
  - A touch made inside that second leaves the screen and the record as they were. Material's ripple, and Android's touch sound or haptic if they are on, still happen; see "Decisions taken".
- What to try on the phone:
  - A quick double touch on "Stop": it stops, and "Run again" does nothing.
  - A touch on "Stop" just as R35 reaches 1:00: the time held is the end.
  - A quick double touch on "Keep going": it keeps going.
  - "Start timer" double-touched: it starts and keeps running.
  - The same with TalkBack (a double tap inside the second does nothing).
- An opened run, or a row scrolled into view, has no wait: its first touch works at once. After the phone comes back from the background with a timer that ended meanwhile, the new button waits one second.

### Decisions taken
- **The ripple and the touch feedback.** During the wait, the buttons keep Material's ripple and the system's touch sound or haptic for a refused press. Removing them would change the button's style during the wait and need a frame at its end. Everything else is drawn as usual.
- **A covered page is treated like the background.** A button that changed while a page covered the part waits its second when it is shown again.
- **A row just outside the screen.** A row still built just outside the screen (inside the list's cache area) keeps its State. A change made there and seen when scrolled into view waits too; this errs on the safe side.
- **Words taken out in one pass.** The guard removes the other words in one pass, with nothing put in their place. So a name like "verconversionsion" is flagged, which errs toward flagging too much.
- **What is under the timer on the reminder list screen.** That screen has nothing under the timer, so "the next entry" is measured as the timer's own box and the title above it.

### What I did not do
- Nothing of D95 (f): no version code, no change to the button order, no doc text of D94 (c), no S3 or S6, no rule, no .arb text, no seam, nothing a run records, nothing of the alerts.
- I started no device, made no Android build, and did not run `python3 -I tools/gate.py`. `tools/check.sh` passed.
- I need no change in a shared file.
- The scratch copy is deleted. The logs, the pictures and the picture test remain in `/tmp/claude-1000/s/999080772659/scratchpad/trip-k11`.

### Questions for Arnaud
None.
