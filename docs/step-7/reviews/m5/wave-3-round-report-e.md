## Task E, small round after the merge with G

**Result:** `tools/check.sh` now exits 0 on my last commit `f6cbdd3`, with a clean tree. Both timeouts were the tests waiting wrongly, kind (b). The run screen does come to rest. Removing the guard (point 3) showed one real application defect: two openings of the same run in the same frame gave two run screens. I fixed it in `RunRoutes.openRun`.

**I changed one file of another task (G):** `lib/navigation/routes/run_routes.dart`. Without the guard, the opening at start and the touch that launched the app pushed two run screens before the first one was built. Details in point 3.

### tools/check.sh
- **Before** (on `d5ee00f`, after generating): exit 1. Last lines:
  - `07:46 +4938 ~1 -2: Some tests failed.`
  - The failing tests were `one_at_a_time_test.dart` "CHK-05 … Metric or Imperial" and `timer_alerts_wiring_test.dart` "the touch on a timer alert that launched the application …".
  - `FAIL: "$F" test --coverage …`
  - The integration tests did not run, because the script stops at the first failure.
- **Run on my first commit `f6c61ca`:** exit 1. All 4945 unit tests passed (`+4945 ~1: All tests passed!`). Then a third failure showed up, in the Linux integration tests: `integration_test/save_and_kill_test.dart` (G's test), hidden until then. Last line: `14:48 +5 -2: Some tests failed.` The cause and the fix are in point 2.
- **Last commit `f6cbdd3`:** exit 0. Last lines:
  - `11:06 +4945 ~1: All tests passed!` (unit and widget tests)
  - `00:55 +6: All tests passed!` (integration tests on the Linux target)
  - `PASS`

### Commits and tree
- `f6c61ca` — the tests wait for the run screen to read its run; `openRun` keeps one screen per run also before the screen is built; `openRunUnlessOnTop` removed.
- `f6cbdd3` — the save-and-kill test of the Linux target expects the run in progress to be opened at the start of the process.
- Branch `worktree-wf_95838e07-72c-2`, started from `d5ee00f`. `git status --short` is empty.

### Point 1: the cause of each failure is (b), the test waits wrongly
I ran a probe in a copy of the project in my scratch folder. It counted reads, writes, builds and change signals, and gave the database real time with `runAsync`.

**`one_at_a_time_test` "CHK-05":**
- The wait condition was "a `RunScreen` exists". It held at once, with 0 builds and 0 reads.
- `pumpAndSettle` then met the loading spinner of `ReadingBody`. The read of the real database needs real time, which fake time never gives, so the spinner turned for ever.
- With real time: `ready after 45 real 10 ms steps: reads=1 writes=0 builds=3`.
- Over 2 s of real time at rest: `reads +0 writes +0 builds +0 places +0`.
- A frame stays scheduled only for the page transition: `transient=3`, then 1, then 0 after about 400 ms of fake time. `pumpAndSettle` then printed `SETTLED`.
- So there is no loop: 1 read and 0 writes once ready.

**`timer_alerts_wiring_test`:**
- The probe printed `until held after 50 steps; RunScreen=0`. The run touched is opened in a post-frame callback, after the condition was checked, so `pumpAndSettle` met the new screen's spinner.
- Once read: `ready after 14 steps: reads=1 writes=0`; at rest `reads +0 writes +0`; then `SETTLED`.

**`save_and_kill_test` (G's integration test):**
- In its read phase the home screen now opens the run in progress at startup (E). `_start` waited 100 × 100 ms for a *drawn* `HomeScreen` and then expected one.
- The expectation failed outside the `try`, while the application's error handlers were installed. That is why the log shows only "A test overrode FlutterError.onError …" and why the run hung until the 900 s timeout.
- Proof: the new check in the read phase, "the `RunScreen` is already there before `openRun`", passes.

**The "This database has already been closed" lines:**
- A run screen that is taken off reads its run once more (`_forgetPlaceIfClosed`). The teardown closed the database while that read was still running.
- Giving real time before the close removes the message: probe output `[T] teardown: reads=1`, no message.

### Point 2: what I corrected, file by file
Everything here is in tests, except `run_routes.dart` (point 3).
- **`test/startup/start_up_data_test.dart`:** new helper `runScreenRead()`, true when a `RunScreen` is present and no `CircularProgressIndicator` is drawn.
- **`test/completion/one_at_a_time_test.dart`:**
  - The wait at line 255 now uses `until: runScreenRead`. The old condition "RunScreen exists" was true before the read ended.
  - The teardown has `await settleOnData(tester)` between taking the screens off and the close.
- **`test/startup/timer_alerts_wiring_test.dart`:**
  - In the wait condition, the line `find.byType(CircularProgressIndicator)…isEmpty` is replaced by `runScreenRead()`. The old line held before the run screen was pushed.
  - `_stopAll` waits with `settleOnData(tester)` after taking the screens off, for the same reason as above.
  - One assertion added: one `RunScreen` on the real database (the opening at start plus the touch).
- **`integration_test/save_and_kill_test.dart`:**
  - `_start` now waits until the home screen or the run screen is drawn, and expects `HomeScreen` with `skipOffstage: false`. The old lines assumed the home screen is on top, which is wrong now that E opens the run at start.
  - `_openRun` takes the home context with `skipOffstage: false`.
  - `_read` gains a check that the run screen is already open.
  - A first attempt with `skipOffstage: false` in the wait loop failed: the navigator exists offstage under the disclaimer. The current version waits for a drawn screen.
- No assertion was weakened.

### Point 3: done
- I removed `openRunUnlessOnTop`. The touch runner (`lib/navigation/run_openings.dart`) and the opening at start (`lib/ui/home/home_screen.dart`) call `RunRoutes.openRun` directly. The dead import is gone and the doc comments are updated.
- On the merged code, without the guard, "NEVER TWO SCREENS" failed with `Expected: <1> Actual: <2>`. A screen that has been pushed is known to `ShownRunScreens` only once it is built.
- **The fix, in `lib/navigation/routes/run_routes.dart`:** `openRun` keeps a map `_pushing` of the screens it pushed. A second opening of the same run, on the same navigator, before the end of the next frame pushes nothing and returns the same future. The entry is removed after that frame, or when the screen closes. After that frame, a run that is gone gets a new screen again, as D65 (d) requires.
- **Tests in `test/navigation/run_openings_test.dart`:**
  - "two openings of one run in the same frame … give one screen". With the fix switched off it fails with `Actual: <2>`, and so does "NEVER TWO SCREENS".
  - For a dialog and for a date picker above the run screen, two cases each:
    - a touch takes them off and brings back the same screen state;
    - the run opened at start, then the dialog or picker, then the touch: still one screen.
  - Corrected line: "a touch of the run already on top" used run 41, which the fake does not hold. That run is gone, and a gone run's screen is never brought back, so the test now puts run 41 in the fake (`shown: _run41()`). It also asserts the same screen state.
- On the real database: the wiring test asserts one `RunScreen`, and save-and-kill checks the screen opened at start.
- Runs:
  - `flutter test test/ui/home test/ui/units test/navigation test/completion test/startup test/ui/run`: `+647: All tests passed!` (run before the save-and-kill fix; those suites were not touched after it, and the final `tools/check.sh` run passes all 4945 unit tests).
  - `test/navigation/run_openings_test.dart`: `+11: All tests passed!`
  - `flutter test integration_test/save_and_kill_test.dart -d linux`: exit 0.

### FOR TASK C AND FOR WAVE 4
- A test that opens the run screen on a real database must wait with `settleOnData(tester, until: runScreenRead)` (from `test/startup/start_up_data_test.dart`) before any `pumpAndSettle`. The first read takes about 140 to 450 ms of real time.
- A teardown that takes a run screen off must call `settleOnData(tester)` before closing the database.
- With a run in progress at startup, the home screen is under the run screen: look for it with `skipOffstage: false`.

### Decisions taken
1. The race of two openings is closed in `RunRoutes.openRun`, for every caller, rather than kept as a guard in E.
2. A pending push lasts one frame after the push: after that, `ShownRunScreens` knows the screen, or the screen found its run gone.
3. The waits in the teardowns are fixed frames of real time, because the read of a screen taken off cannot be observed.

### What I did not do
- Nothing of the "Should" lists of the reviews.
- No change to the seams or to the schema.
- I did not call the advisor.
- My scratch copy of the project, the probe and the XDG folder are deleted. Only logs are left in `/tmp/claude-1000/s/999080772659/scratchpad/trip-e2`.

### Questions for Arnaud
None.
