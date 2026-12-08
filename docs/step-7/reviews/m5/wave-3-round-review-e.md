## Review of task E, small round after the merge with G: commit f6cbdd3

**Reviewed:** commit f6cbdd3 on branch worktree-wf_95838e07-72c-2. The round is `d5ee00f..f6cbdd3`, two commits (f6c61ca, f6cbdd3) and 8 files. I read it in my own worktree `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_df01bc8c-28b-2`, checked out detached. `git rev-parse --show-toplevel` gave that path and `git rev-parse HEAD` gave f6cbdd35480e2fdeb24d6bc059cdfbbb60b44c62. I did not call the advisor.

### tools/check.sh (in my checkout, first)
- `git status --short` was empty before the run and empty after it. At the end I deleted the ignored folders `build` and `.dart_tool`; the status is still empty.
- Exit code 0. Last lines:
  - `07:33 +4945 ~1: All tests passed!`
  - `01:41 +6: All tests passed!` (save_and_kill on the Linux target)
  - `PASS`
- The log shows "This database has already been closed" 3 times. The tests run in parallel, so it cannot say which test wrote it. The nearest tests are in `test/ui/cells/cells_on_data_test.dart` and `test/ui/run/run_join_on_data_test.dart`, none of them changed by this round.
- Full log: `/tmp/claude-1000/s/999080772659/scratchpad/rv-trip-e2/check.log`

### 1. The cause
My own probe opens the screen through the opening at start, on a real seeded database with a Sidewinder run in progress. Reads and writes are counted on a wrapper around the real RunsRepository and the settings store; rebuilds are counted with `debugOnRebuildDirtyWidget`. Measured windows were 3 s of real time plus fake time.

| Moment | Reads | Writes | Settings writes | Frames and rebuilds |
|---|---|---|---|---|
| Screen ready | 2 (inProgress, run) | 0 | 0 | none scheduled, transient 0 |
| At rest, 3 s | +0 | +0 | +0 | 26 text fields rebuilt once, then 0 |
| Timer running, 1.5 s | +0 | +0 | — | rebuilds every 200 ms only (`TimedStepPart.redrawEvery`, `Timer.periodic`), as designed |
| Across the end of the timer | +1 run | +1 (`saveTimer sidewinder.R35 held=0:01:00`) | — | — |
| After the end, 3 s | +0 | +0 | — | 0 rebuilds, nothing scheduled |
| In the background, 1 s | +0 | +0 | +0 | — |
| Back in front | +1 run (the settle on return, once) | 0 | — | — |
| Then 3 s | +0 | +0 | +0 | 0 rebuilds; `pumpAndSettle` settles; one RunScreen |

- The application comes to rest. Both time-outs were tests waiting wrongly, as the implementer said.
- I made the new helper `runScreenRead` weak again (no condition on the spinner): CHK-05 and the wiring test time out again with "pumpAndSettle timed out". So the test change is needed.

### 2. The correction
- **Application:** `lib/navigation/routes/run_routes.dart` now has `_pushing`, a map that holds a pushed run screen until the end of the next frame. `run_openings.dart` and `home_screen.dart` call `openRun` directly. This is at the cause.
- **Tests:** no assertion is weaker except one, which is legitimate. save_and_kill `_start` now expects `HomeScreen` with `skipOffstage: false`, because the run now opens over home; it adds a check that a RunScreen is there. The other waits are stronger (`runScreenRead` also requires a RunScreen), and the teardowns gain a wait.
- **Planted faults the tests guard:**
  - The touch given twice: the wiring test fails with `Expected: [RunRoute(1, null)] Actual: [.., ..]`.
  - The setting not asked: CHK-05 fails ("Found 0 widgets with key startSystem:metric").
- **Effect on the join:** without faults, `test/navigation test/ui/run test/startup test/completion test/ui/home` gives `+531: All tests passed!`.

### 3. One screen per run
On the merged code, on the fake repository, run 41 was opened at start, then touched with row R46 asked:

| Case | Screens | Same State | Row R46 in view |
|---|---|---|---|
| Launching touch + opening at start | 1 | — | yes |
| Touch while the run is on top | 1 | yes | yes |
| Under a dialog | 1 | yes, run on top again | yes |
| Under a date picker | 1 | yes, run on top again | yes |
| Under an invented page | 1 | yes, run on top again | yes |
| Two `openRun` in the same frame, the second asking R46 | 1 | — | **no** (Should 1) |
| Control: one opening asking R46 | 1 | — | yes |

### 4. Faults planted in what the round changed

| # | Fault | Tests that fail |
|---|---|---|
| F1 | Drop the check of `_pushing` | run_openings "NEVER TWO SCREENS…" and "two openings of one run in the same frame…" |
| F2 | Never remove the entry after the frame | open_run_test "the screen of a run that is gone never stands for the next run…" |
| F3 | Drop the `pushing.navigator == navigator` check | none |
| F4 | The runner opens only the first queued touch (`if` in place of `while`) | none |
| F5 | The opening at start pushes the route directly, not through `openRun` | run_openings "NEVER TWO SCREENS…" only. The real-database wiring test does not fail (Should 2). |
| F6 | No opening at start | 9 tests, including the wiring test at line 949: "Found 0 widgets with type RunScreen". This proves Should 2. |

### Must be corrected before the merge
None.

### Should be corrected, can come later
1. `lib/navigation/routes/run_routes.dart`, lines 85-88: a second `openRun` of the same run before the first screen is built returns the pending future and **drops its `focusStepKey`**. My probe P3d confirms it: the row is not in view. Today no caller hits it, because a touch carries no row (`lib/startup/timer_alerts_wiring.dart:405`, `RunRoute(run)`). Fix: keep the last row asked in the pending entry and bring it into view once the screen is shown (for example through `ShownRunScreens.bringBack` in the post-frame `done`). Add a test.
2. `test/startup/timer_alerts_wiring_test.dart`, lines 946-949: the new assertion and its comment ("the opening at the start of the process, and the touch of its alert give ONE screen") are false. The test listens to `runsTouched` itself after the runner, and the single listener takes the touch, so the runner never receives it. The only screen comes from the opening at start (F6 shows it). The implementer's claim "on the real database the wiring test asserts one RunScreen (the opening at start plus the touch)" is wrong. Fix: correct the comment, or write a real-database test where the runner keeps the listener and the touch reaches it, asserting one RunScreen and the same State.
3. F3 and F4 survive. Add a test with two different runs touched before the application is shown, checking both openings happen in order; a test for a second navigator is optional.
4. For G and wave 4: `lib/ui/run/parts/timed_step_part.dart`, lines 170-181. While a timer runs, the 200 ms `Timer.periodic` is never stopped when the application goes to the background or a page covers the screen. Nothing is read or written, but the isolate wakes 5 times a second until the timer ends. I read this in the code; I could not measure it in the background in a test. Stop the ticker on hidden or paused, and start it again on resume.
5. The "This database has already been closed" lines from other tests on the real database (see the check above), to clean up in wave 4.

### FOR TASK C AND FOR WAVE 4
- A test that opens the run screen on a real database waits with `settleOnData(tester, until: runScreenRead)`. A teardown waits with `settleOnData(tester)` before closing the database.
- With a run in progress at start, home is under the run screen: find it with `skipOffstage: false`.
- A test that listens to `runsTouched` takes the touches away from the runner (one listener at a time). Never use such a test to prove what the runner opens.
- A closing screen pushed over the run, then a touch: `openRun` takes it off. Task C must decide whether a touch may take off its confirmation or abort dialogs.

### Not reviewed
- Device behaviour (not run).
- The whole of G and H beyond the files this round touched.
- `tools/gate.py` run alone (`tools/check.sh` runs the gates, and they held).

### Questions for Arnaud
None.

Scratch logs, kept: `/tmp/claude-1000/s/999080772659/scratchpad/rv-trip-e2/` (check.log, F1.log to F6.log, base.log, probe/). The copy of the project there is deleted, and `build` and `.dart_tool` are deleted from my checkout.

**Verdict: merge**
