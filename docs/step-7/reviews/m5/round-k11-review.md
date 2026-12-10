# Review of round K11 (decision D95): verdict "merge"

## Summary
Nothing in this round makes a diver see or record something wrong, lose what he typed or timed, or leaves a screen he cannot use. Letters (a) to (d) are built as D95 says. Every fault named by the decision or the two reviews fails a test. I found three things to correct later (below). None blocks the package.

## 1. What I reviewed
- **Commit:** 864f610b9286d3cd5c2337e9050938d44c9fb639, on branch worktree-wf_b6d84c27-54c-1. The round is `git diff 6d69fef 864f610`.
- **Checkout:** detached at that commit in my worktree `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_b6d84c27-54c-2`. `git rev-parse --show-toplevel` gave that path, and `git rev-parse HEAD` gave 864f610….
- **Files changed:** 18. In `lib/`, only `lib/ui/run/parts/timed_step_part.dart` and `lib/ui/reminder_lists/free_timer.dart`. Also 7 tests, 1 integration test and 7 pictures.

## 2. Checks
- **`tools/check.sh`** in my checkout, run once, first. Exit code **0**. Its last lines:
  ```
  06:38 +7754 ~1: All tests passed!
  test report: 250 suites, 1 skipped test(s), 1 allowed
  coverage: 19143 of 19702 lines = 97.16% (minimum 85%), 194 files under lib/, 8 excluded
  02:51 +10: All tests passed!   (integration tests, Linux)
  PASS
  EXIT=0
  ```
- **`git status --short`:** empty before and after. The check wrote no tracked file.
- **`python3 -I tools/gate.py M5`** (it only reads): "27 requirements, 1 not proven", and the one is CHK-32. This round does not touch CHK-32. I did not run the gate at 6d69fef to confirm that the gap was already there.
- **Probes and planted faults:** run in one copy of the project in my scratch folder. The copy is deleted, with its build, `.dart_tool` and data folder.
- **Not run (needs a device):** see "FOR THE DEVICE TESTER".

## 3. My lens, point by point

### (1) Each letter of D95, and whether a test fails without it
I planted each fault in my copy and ran `test/ui/run/parts` with `run_join_on_data_test.dart`, unless another file is named. The counts exclude my own probe file.

| Fault | Result |
|---|---|
| (a) no wait at all | **caught**: 12 failures in timer_no_press_test. `Expected: an object with length of <2> Actual: [... has length of <3>` |
| (a) wait only for "Stop" to "Run again" | **caught**: 8. `Expected: ['saveTimer(41, sidewinder.R35, …, null)'] Actual: [ Which: at location [1]` |
| (a) wait counted from the instant of the end (the "saving" frame) | **caught**: 2 (R35 at 100% and 200%). `Which: at location [4] is [` |
| (a) wait also at the first drawing of a row | **caught**: 80 (47 in timed_step_part, 6 in the place test, 24 in no_press, 3 in run_join). `Actual: []` |
| (a) the second button ("Run again" beside "Keep going") not held | **caught**: 4 (R37 and R46 at both scales) |
| (d1) F8: "Stop" drawn under the time while keeping going | **caught**: 4. `Expected: 104.0 (±0.01) Actual: <220.0>` |
| (d2) F5: the `else if (_writing)` branch removed | **caught**: 3 |
| (b) the room dropped after "Reset" | **caught** in free_timer_test. `Expected: Rect…(16.0, 1575.0, 396.0, 1639.0) Actual: Rect…(16.0, 1503.0, 396.0, 1567.0)` and `Found 0 widgets with type "RunCompletedScreen"` (the double touch pressed "Done") |
| (b) the room kept only until the next "Start" | **caught**: `Expected: Rect…(16.0, 1516.0, 396.0, 2248.0) Actual: Rect…(16.0, 1588.0, 396.0, 2248.0)` |
| (d3) fault G, a second start that passes on an empty shade | **caught**. The integration test on Linux under xvfb-run printed `Expected: throws <Instance of 'TestFailure'> Actual: <Instance of 'Future<_Start>'> Which: emitted _Start:<_Start.observed>` |
| (d3) fault H, the mark written before the check | **caught**: `Expected: false Actual: <true>` |
| (d4) the `model.retired` check removed from `_remindersOf` | **caught**: `Expected: empty Actual: [` (reminder_lists_catalogue_test) |

- **(c), the version guard:** the unit test lists both name lists of D95 (c), name by name. It holds `versioned` as flagged and `CONVERSION` and `UNIT_CONVERSION` as not flagged.
- **(d2), the implementer's claim:** he wrote that holding the write of the END open never reaches the F5 branch. I checked it in the code and it is true. During the write of the end, `_pending` is the settled record, so `recorded` is true. The button is then the "Saving…" one, in the `if (recorded)` branch. The F5 branch is reached only when the end comes during the write of the START. The new test "the end reached while the write of the start still runs" covers that case and fails under F5.

### (2) Every way the button of a timed step changes
I wrote my own probes on the real shipped Sidewinder list: R35, R37 and R46, at 412 x 915, at 100% and 200%, with a controlled clock. I printed the calls of the fake repository and of `FakeTimerAlerts`.
- **A double touch on "Stop"** (two taps 80 ms apart):
  - On R35 at 100%: `saveTimer(…, null)`, then `saveTimer(…, 20800000)`, then `scheduleEnd`, then `cancel`. The second tap wrote nothing. The time held is kept, and the same holds on R37 and R46 at both scales.
  - At 980 ms a press still does nothing. At 1000 ms it runs again.
- **A slow write of the stop** (held open for 5 s):
  - A press on the "Saving…" button does nothing.
  - A press just after the write returns does nothing.
- **A touch on "Stop" 100 ms after the end, before the tick redraws:**
  - The stop is saved with held = the length: R35 `60000000`, R37 `180000000`, R46 `300000000`, then `cancel`.
  - The second touch, now on "Run again" or "Keep going", does nothing.
  - **No time held is lost.**
- **(1) to (5) and the end held open:** the implementer's chain test covers each, with calls and drawing compared. I re-checked them through the faults above.
- **Two timed steps on the screen:** "Start" of R37 pressed during R35's wait is saved. R35's "Stop" pressed during its own wait does nothing. **The wait of one step does not hold the other.**
- **The clock:**
  - Moved 2 hours forward during a wait: the press works.
  - Moved back: the wait ends (implementer's test, and my fault "back" is caught: 3 plus 2 failures).
  - **What ends the wait on a phone:** the part's clock is `systemNow`, which is `DateTime.now()` (`lib/core/time/clock.dart:15`). The wall clock always moves, and a press reads it, so no rebuild is needed. A wait cannot last more than 1 s, or longer than the moment the clock moves back.
- **The semantics action and the keyboard during the wait:** they do nothing, and what a screen reader hears is unchanged (implementer's test, read and run).
- **Back to the front after the end:** the wait applies (implementer's test). My fault "ignore `_away` in `_drawnFirst`" fails no test. That is expected, because no frame is built while the app is away, so the two versions behave the same. It is not a defect.
- **Scrolled out of view, and a run opened again:** in my probe, the drag left the part inside the list's cache, so its State was kept. The change seen on return then waited its second, which is the safe side and what the implementer reports. The fake repository does not store timer writes, so "run left and opened again" cannot be probed on it. The implementer's test of a first drawing on a stopped or reached timer covers the decision's "no wait" for that case, and its fault (wait at first drawing) is caught.
- **The deciding question:** I found no way left for a second touch or a late touch to overwrite a time held. I found no way for a button to stay without presses.

### (3) The timer records and alerts the same outside the second
- Outside the wait, the action is `onPressed()` unchanged. Nothing changed in `_start`, `_stop`, `_keepGoing`, `_save`, `_writeEnd` or the alerts.
- The place test of task G changed only by one clock advance before "Run again".
- My probes show the same sequence of save, scheduleEnd and cancel as before.

### (4) Changed lines of existing tests
Each one moves the clock past the wait. No assertion was removed.
- **"kept going, then stopped":** the expected `held` gains `+ noPressAfterChange`, because the diver now keeps going one second later. The match stays exact.
- **"stopped exactly at the end":** the clock is set back to the end before "Stop". See "Should" 3.
- **The place test and run_join_on_data_test:** advances only.
- **Integration tests:** no integration test presses a timer button (my grep of `integration_test/` finds no such button key or label). Only `timer_background_test.dart` changed, for (d3).

### (5) Letter (b), the room of "Reset"
- The implementer's tests cover 412 x 2400 and 412 x 915, at 100% and 200%. "Done" and the timer keep the same rect after "Reset", after the next "Start" and after the next "Stop".
- A double touch on "Reset" at its centre and 2 px above its lower edge leaves `RunCompletedScreen` in place, at 0:00.
- The empty room has no "Reset" text and nothing a screen reader hears. My fault "IndexedStack index 0" (a disabled "Reset" left visible) is caught: `Found 1 widget with text "Reset"`.
- The task G tests on "Stop" and "Reset" pass unchanged (only additions in free_timer_test).

### (6) Letter (c), the version guard
- Every name the decision lists behaves as listed. My fault (`caseSensitive: true`) is caught (2 failures).
- No new name of `lib/` is flagged, and `_notAListVersion` is unchanged.
- The decision's "in any case" rule has a hole, though. See "Should" 1.

### (7) Nothing else changed
- No `.arb` file, no seam, no rule, no record, no alert, no version code.
- Every hunk belongs to a letter, apart from the pictures.

### (8) Six faults of my own

| Fault | Result |
|---|---|
| The end of the wait at `isAfter` instead of `!isBefore` | **caught**: 35 |
| A clock moved back no longer ends the wait | **caught**: 5 |
| `_away` ignored | none fails; it behaves the same (above) |
| No wait after a FAILED write of the end (key null when `failedEnd`) | **none fails**: "Should" 2 |
| The room of "Reset" drawing a disabled "Reset" | **caught** |
| The other words case-sensitive | **caught** |

### The pictures
- **k11-reset-room-1-stopped, -2-after-reset, -3-started** (412 x 2400, 100%):
  - "1:23 elapsed", the place of "Stop" empty, "Reset" on the right.
  - Then "0:00" with "Start" at the place of "Stop" and an empty band where "Reset" was.
  - Then "0:07" with "Stop" and the band still empty.
  - "Done" is at the same height (about y 1143–1207) in all three.
- **k11-reset-room-200-1, -2, -3** (412 x 915, 200%): the same three states. "Done" stays at about y 811–883. A small glyph fragment under the app bar is content scrolled behind it, not this round.
- **k11-timer-wait-R37:**
  - Row 31: "Keep going" (filled) and "Run again" (outlined) side by side, with "Time reached: 3:00." under them, then the line about alerts when locked.
  - It looks normal, with no grey. The "0 / 34" counter sits over scrolled text (an earlier screen, not this round).

## Must be corrected before the merge
None.

## Should be corrected (later)
1. **The version guard misses any name where "aVersion" or "conVersion" ends a word** (`test/ui/about/version_only_on_about_test.dart`, `_otherWords`).
   - The pattern `conversions?|aversions?` with case ignored deletes the "aVersion" of `dataVersion`, `schemaVersion`, `metaVersion` and `formulaVersion`, and the "conVersion" of `iconVersion`.
   - With the same regex in Python, all of these give false. `lib/data/db` already holds `currentSchemaVersion` and `unknownSchemaVersion`, which the new guard no longer sees. They are not list versions today, but a future `…aVersion` name would slip through.
   - The implementer's claim that "verconversionsion" is flagged is also false: the greedy `s?` leaves "verion".
   - Correction: remove the other words only as words, with a lower-case "v": `[Cc]onversions?|CONVERSIONS?|[Aa]versions?|AVERSIONS?`. Then add `dataVersion`, `schemaVersion` and `iconVersion` to the flagged list of the unit test, and put any `lib/` name newly flagged into `_notAListVersion` with its reason.
2. **The wait after a FAILED write of the end has no test.** With `failedEnd` giving no key, all 196 tests pass.
   - The code is right today: "Run again" after a failed end does wait.
   - Correction: on the fake, `failures[FakeRunWrite.saveTimer]` at the end of R35. Then assert that a press on "Run again" inside the second writes nothing, and that after it the timer starts again.
3. **"stopped exactly at the end"** (`test/ui/run/parts/timed_step_part_test.dart`, about line 600) now reaches a stop at the very end only by moving the clock back, which ends the wait.
   - It still proves that the duration is saved and the choice forgotten.
   - Its comment should say that this state can no longer be reached by touches alone.

## FOR THE DEVICE TESTER
Nothing of task G or of this round has been seen on a device. The things to look at are the ones in D95 (e). Specifically for this round:
- **Double touches:**
  - A quick double touch on "Stop" of R35, R37 and R46: it stops, and the time held shown stays the one of the first touch.
  - A double touch on "Start timer" or "Run again": the timer keeps running.
  - A double touch on "Keep going" (R37, R46): it keeps going.
- **A touch on "Stop" right at the end:** on R35 (60 s) the time held is the end. On R37 and R46 the time held is the end and "Keep going" waits.
- **The look during the second:** no grey flash, the same label and the same place. Note whether the ripple or the touch sound on a refused touch confuses.
- **TalkBack:** a double tap inside the second does nothing, and what is spoken is unchanged.
- **The background:**
  - Leave the app during a timer and come back after the end: the new button waits about 1 s, then works.
  - Then open the run again, or scroll the row back into view: the first touch works at once.
- **200% text and German:** the same checks.
- **Not visible on a device:** the room of "Reset". No shipped list is a reminder list, so it is seen only in the pictures above.

## Questions for Arnaud
None.

## Verdict
**merge**
