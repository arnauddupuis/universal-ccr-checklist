## Review of K3, wave 4 of the trip build (timer and worksheet parts, timer alerts): the correction round

**Verdict: merge.** All 11 items are done as the list and the decisions they cite say. Each fault I planted on a corrected item made a repository test fail, with two exceptions that are test gaps, not defects (S1 and S2 below). Nothing in the diff makes a diver see or record something wrong.

### What I reviewed
- Commit 38e9ebd, branch worktree-wf_e00a8304-235-3. The change is `git diff 2758760 38e9ebd`: 15 files.
- Checkout: /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_2551a0d8-d37-6, detached with `git checkout --detach 38e9ebd` as the task asked. `rev-parse --show-toplevel` gives that worktree; `HEAD` gives 38e9ebd65e98….

### tools/check.sh
- Run once in the checkout: **EXIT=0**. Last lines:
  - `test report: 200 suites, 1 skipped test(s), 1 allowed`
  - `coverage: 17505 of 18104 lines = 96.69%`
  - Linux integration: `01:37 +6: All tests passed!`, then `PASS`
- "already been closed" is printed 6 times, the same count the implementer reported.
- `git status --short` was empty before and empty after.
- Gate lines (`tools/gate.py`):
  - M5: 3 not proven (FIELD-16, CELL-05c, CHK-32).
  - M6: 1 not proven (FIELD-43).
  - M7: 11 not proven.
  - These match the report. Item 11 does not name CHK-32, correctly: the test quotes line 170 as the part this version leaves out.

### Lens 1: the items
1. **The end of a timer whose write failed.** Corrected.
   - The part shows "Run again" while `_endFailedFor` holds the failed start.
   - On a new read of the run (`!identical(widget.timed, …)`) the end is written again. The phone is asked once to show it (`_endShownFor`).
   - Faults that failed tests:
     - no reset on a new view: 1 test;
     - no "Run again": 2 tests;
     - `_endFailedFor` never set: 2 tests.
2. **The touch at a cold launch.** Corrected.
   - `dataOpened` is awaited with no limit; `.timeout` covers the query only (lib/startup/timer_alerts_wiring.dart, around line 425).
   - start_up.dart passes `data.open()`.
   - Faults that failed tests:
     - limit back on the opening: 2 tests, `Expected: [RunRoute(17)] Actual: []` and `[RunRoute(1)]`;
     - start_up without `dataOpened`: the startApplication test failed, `Expected [RunRoute(1)] Actual []`.
3. **The device phases of the M6 gate test.** Corrected.
   - "background" and "schedule" require reach `alertsWhenLocked`, outcome `exact`, and the alert pending.
   - "observe" requires the alert in the shade.
   - The new phase "refused" requires `exactAlarmsRefused`.
   - The header says how the device tester runs each phase.
   - The Linux phase passes, and it asserts that each device check fails on the wrong phone.
   - Faults, each run on the Linux target, each exit 1 with `Expected: throws TestFailure`:
     - background and schedule guarded by `if (reach != …) return`;
     - observe accepts an alert still pending;
     - refused accepts any reach.
4. **The ticker in the background.** Corrected.
   - The ticker stops when the application is hidden, paused or detached, and under a page (TickerMode). The part then wakes once, at the end of the timer.
   - Faults that failed tests:
     - ticker kept in the background: `Expected <241> Actual <266>`;
     - ticker kept under a page: `<247>/<297>`;
     - no redraw on resume: `'4:32 left'` against `'4:37 left'`;
     - no wake at the end: 2 tests.
   - "hidden" alone is not held by a repository test (S1).
5. **The six survivors and the title.** Each fault now fails a test:
   - A10: 3 tests.
   - A12: 3 tests.
   - A13: `'Held 0:23 of 5 min.'` against `'4:37 left'`.
   - A14: the R37 test fails; R35 and R46 assert the line is absent.
   - B4 (header reversed): `Expected true`.
   - B7: `Found 0 NoticeBox`.
   - B9: the title test fails. My first B9 fault did not compile; the corrected version is caught.
6. **The words a diver reads.**
   - Each expected word is parsed from a sheet line that the test checks stands in docs/content/sidewinder.md, and for R37 from the lines of GR2 in docs/content/cell-types.md.
   - The duration is cross-checked against REQUIREMENTS.md line 219 for R35 and R37, and line 93 for R46. I checked that the quoted sentences are in REQUIREMENTS.md.
   - Faults planted in assets/checklists/sidewinder.json:
     - R46 lasting 4 min: `'Duration: 5 min, minimum.'` against `'4 min'`;
     - R35 as a minimum: `maximum` against `minimum`.
7. **A stop at the end while keeping going.**
   - A note on `timerPhase`; the model is unchanged, as the item allows.
   - test/timers/keep_going_test.dart holds what the note says.
   - The part forgets the choice even when its save ends after the part is gone.
   - Fault "no forget at a stop": 6 tests failed.
8. **What the wiring test claims of the runner.**
   - The false comment is corrected.
   - New test on a real database where the runner keeps the listener: one RunScreen, opened again after it is left, the same State on a touch while it is on top.
   - New test: two runs touched before the application is shown are both opened, in order.
   - Faults planted in run_openings.dart (in my copy only):
     - F4 (`if` in place of `while`): `[41,42]` against `[41]`;
     - F6 (runner does not listen): 2 tests.
   - No defect of the runner found.
9. **The language of the channel.** The channel of the timer alerts now follows the language the application shows. It is told by the `timerEndTitle` of the alert; a test asserts that the five titles differ. Fault "phone language": `'Alertes des minuteurs'` against `'Timer alerts'`.
10. **One set of texts.** `timerAlertTitle` and `timerAlertBody` are removed from the five .arb files. No user is left outside the generated localizations; the only other mention is tools/workflows/trip-wave-4.js, which is text.
11. **worksheetNoCell.** It now says that this version cannot record a value there, in all five languages, matching line 170 and D61 (k). The test asserts the English wording and that each other language differs from English. The translations are drafts.

### Lens 2: my own probes
- **(a) A failed write of the end.** Probe P1: the end write fails; ten redraws ask nothing again; a new view while the write still fails gives one retry, and "Run again" and commonWriteFailed stay. The failure cleared and a new view: the end is written and shown as reached. The phone was asked once to show it. Every write asked was the start, or the end at exactly the duration. P1 passes; faults K1 and K2 make it fail.
- **(b) Data that opens slower than two seconds, launched by a touch.** The run opens: the startApplication test on a real database whose folders are given after twice the limit, and faults K4 and K5 above.
- **(c) The phases with exact alarms refused.** On Linux, "background" and "schedule" fail and "refused" passes, as the gate test asserts in its Linux phase; that phase passes in check.sh.
- **(d) The ticker.** Probe P2: inactive then hidden only gives no clock read over 5 s; on resume the time left is drawn from the clock at once. It passes, and it fails when hidden is not counted as away (`Expected <9> Actual <34>`).

### Lens 3: faults
- 31 runs in my copy, with logs in /tmp/claude-1000/s/999080772659/scratchpad/rv-trip-k3/f_*.log.
- Two did not compile and were redone (B9, the end wake).
- The implementer's faults that I ran again include: start-up without `dataOpened`, the ticker in the background, the ticker under a page, no forget at a stop, the phone language, F4, R46 at 4 min, R35 as a minimum.
- Two survived every repository test: K13 and K14 (S1 and S2).

### Lens 4: nothing else changed
- Every hunk belongs to an item of the list.
- start_up.dart: only the `dataOpened` lines.
- timer_model.dart: a comment only.
- .arb files: only `timerAlertTitle`/`timerAlertBody` removed, `worksheetNoCell` changed in five files with its descriptions kept (and extended), and the description of `timerAlertChannelName` in English.
- No file of another task is touched.

### Lens 5: no assertion weakened
- In integration_test/timer_background_test.dart, the removed lines are `expectScheduledAsPermitted` (which accepted a refusal) and the `if (outcome == exact)` guard. They are replaced by stricter checks.
- In the wiring test: one comment and one import changed.
- In parts_fixtures.dart: the clock now counts its reads, which is an addition.
- No test removed or skipped; no check of the repository loosened.

### Lens 6: the seams
- None of runs_repository, run_view, run_row_parts, timer_alerts.dart, route_arguments or the closing constructors changed.
- `StartedTimerAlerts` gains an optional `dataOpened` with a default and a public `channelFor`. Both are additions that the other four tasks do not use.

### Must be corrected before the merge
None.

### Should be corrected (after the trip, K3's tests)
- **S1.** No repository test sends the lifecycle to `hidden` alone: fault K13 (hidden not counted as away) survives every repository test, because the test passes through `paused`. Add my P2 to timed_step_part_test.dart.
- **S2.** The guard `_endFailedFor == start` in `_writeEnd` is not tested: fault K14 (a retry at each `_follow`) survives. It would retry the failed write at every rebuild of the run screen that keeps the same view. That is harmless (each retry fails once, and nothing wrong is stored), but untested. Add a test that rebuilds the parent with the same view.

### Remarks
- The 6 "This database has already been closed" lines are not traced to a file. They are not K3's to trace; they are for the main session.
- Item 9 infers the language from the title of the alert. That works only because the five `timerEndTitle` texts differ, which a test asserts.
- The report says Android keeps a channel's name once it exists. I did not verify that.

### FOR THE DEVICE TESTER
- The M6 gate phases are run as the new header of integration_test/timer_background_test.dart says.
  - "background" and "schedule" now FAIL without POST_NOTIFICATIONS and SCHEDULE_EXACT_ALARM granted. An install by `flutter test` that loses the grants gives red, not green.
  - Run "observe" only after the moment that "schedule" printed.
  - "refused" needs `appops … SCHEDULE_EXACT_ALARM deny` or a fresh install.
- Things to try on the Pixel 8a:
  - Send the app to the background with a timer running: the alert comes at the end, and back in front the time left is right at once.
  - The same with a page over the run.
  - A cold launch from the touch on a timer alert opens the run.
  - Check whether the channel shows in the app's language or keeps an earlier name; this is not verified.

### FOR THE DOMAIN-CHECKER OF THE WHOLE RUN
- The diver's words change in one sentence: `worksheetNoCell`, in five drafts.
- After a failed write of the end, "Run again" is offered, and nothing wrong is stored.
- A stop exactly at the end while keeping going is no longer stopped a second time at the closing.

### Questions for Arnaud
None.

merge
