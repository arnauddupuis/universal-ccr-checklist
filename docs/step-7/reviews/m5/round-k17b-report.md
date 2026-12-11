## Round K17b: the start sets an alarm again only when it is more than 10 s ahead

All three letters are done. `tools/check.sh` exits 0 on my last commit, e231f67, and the tree is clean. No question for Arnaud.

### Is any sentence of the brief false in the code?
None that I found. The brief says "the wiring does not adopt it". The wiring needed no change for that: `StartedTimerAlerts._begin` (lib/startup/timer_alerts_wiring.dart, lines 198 to 215) adopts only what `setAgainAtStart()` lists. So an entry that is not listed is not adopted, and I did not touch `lib/startup/timer_alerts_wiring.dart`.

One check of my instructions did not pass. `git merge-base --is-ancestor main HEAD` gave 1, because main has moved on with documents only, as the brief says. The four checks the brief asks for all matched: the toplevel path, the branch `worktree-wf_83b25fa4-37e-1`, `2042b0d`, and an empty status.

### tools/check.sh on e231f67
Run with Flutter's bin folder on PATH. Exit code **0**. Its last lines:
```
Ran 18 tests in 0.367s
OK
Ran 9 tests in 1.102s
OK
06:29 +7981 ~1: All tests passed!
02:04 +10: All tests passed!   (integration tests on Linux)
PASS
```
- Nothing else ran while it ran.
- `git status --short` was empty afterwards.
- `python3 -I tools/gate.py m5` printed "m5: no requirement found in docs/step-5/requirements-coverage.md". So that gate checks nothing for this milestone.

### Worktree, branch, commits
- **Worktree:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_83b25fa4-37e-1
- **Branch:** worktree-wf_83b25fa4-37e-1
- **Started from:** 2042b0d
- **Commits:**
  - 627e2dc, letters (a) and (b): the start of the notifications sets again only the exact alarms more than ten seconds ahead.
  - e231f67, letter (c): the documents.
- **`git status --short`:** empty.

`GIT_OPTIONAL_LOCKS=0 git diff --stat 2042b0d HEAD`:
```
 docs/step-7/cell-reminders.md                      |   2 +-
 docs/step-7/gates.md                               |   2 +
 lib/platform/notifications/fake_notifications.dart |  25 ++-
 lib/platform/notifications/notifications.dart      |  20 +-
 .../notifications/plugin_notifications.dart        |  17 +-
 .../platform/notifications/notifications_test.dart | 144 +++++++++++++-
 test/startup/timer_alerts_wiring_test.dart         | 216 ++++++++++++++++++++-
 tools/build-trip-package.sh                        |  11 ++
 8 files changed, 413 insertions(+), 24 deletions(-)
```

### (a) The margin at the start: done (627e2dc)
- **The constant:** `setAgainAtStartMargin = Duration(seconds: 10)` in `lib/platform/notifications/notifications.dart`. Its comment cites decision D111 (a), "twice … `min_futurity=+5s0ms`", trip-release-package-15.md "Results to read first" 1, and says that this delay is not known on his phone.
- **The code:**
  - `PluginNotifications._setExactAlarmsAgain` now skips an entry unless `at.instant.isAfter(now.add(setAgainAtStartMargin))`.
  - `FakeNotifications._setExactAlarmsAgain` uses the same rule, for the summaries and for the children.
  - A summary is judged by its own moment.
  - A skipped entry is not set again and not listed.
  - The clock is the one the layer is given.

**What reaches the phone, case by case** (proven on the fake and on the simulated Android side):

| Case | At the start | At the join |
|---|---|---|
| New process 30 s before the end | the summary, then the child, set again; listed and adopted | nothing (as in K17) |
| Swipe, phone kept the alarm, 9 s / 3 s / 0.5 s before the end, no join | NOTHING for the key or its summary; nothing adopted | no join: the alert rings once at its moment, with its summary, and no summary is cancelled |
| Same, with a join | NOTHING | `cancel` of the key. The pending summary, now without a child, has its key cancelled (pending only, nothing in the shade). Then the summary and the child are scheduled again at the same moment. A second join writes nothing. It rings once. This is the join as it was before K17. |
| Force-stop, phone lost the alarm, 3 s before the end | nothing; the alarm and the summary's alarm stay lost | `cancel` and `scheduleExact` (the summary is cancelled and set again too); the loss ends; it rings once |
| Entry whose moment has passed, after a swipe or a force-stop | not set again | the request has passed: nothing written, outcome `notScheduled` |

**Tests:**
- **test/platform/notifications/notifications_test.dart, run on the fake AND on the simulated Android side:**
  - the margin is 10 s;
  - one test for each start moment: 30 s, 10.001 s, exactly 10 s, 9 s, 3 s, 0.5 s, 0 and −1 s before the end. Only 30 s and 10.001 s are set again and listed. Each one that is not passed rings once and never before its moment;
  - "the summary follows the margin by its own moment": one group with ends 3 s and 30 s ahead. Only child 59 is set again; the summary and child 58 are untouched.
- **The fake alone:** `forceStopped()` then a start 3 s before the end: nothing set again, everything stays lost, and a schedule ends the loss.
- **test/startup/timer_alerts_wiring_test.dart (the real wiring, a controlled clock):**
  - swipe at 9 s, 3 s and 0.5 s, without and with a join;
  - force-stop at 3 s;
  - start after the end, after a swipe and after a force-stop.

**Existing tests corrected, each wrong line with its reason (decision D111):**
- **wiring_test, the K17 loop:** its list `[30 s, 3 s, 0.5 s]` becomes `[30 s]`. At 3 s and 0.5 s the start no longer sets the alarm again, so that test asserted the very cost that D111 removes; those cases moved to the new margin tests. Its name now adds "at its moment on this fake (which knows no minimum delay of Android)", for letter (b).
- **notifications_test, the K17 contract test name:** "still pending in the future" becomes "further ahead than the margin". Its fixtures (3 min) are unchanged.
- **The fake test `forceStopped()`, its name:** "the exact ones in the future" becomes "further ahead than the margin". Its fixtures (1 min) are unchanged.
- **One import:** `NotificationGroup` is added to the `show` list of wiring_test.

**Faults.** Each was put in a copy, never committed, and each made tests fail:
- **No margin (K17's code):** `+260 -18: Some tests failed.` The first failures print `Expected: empty / Actual: [` (postings at the start).
- **The margin applied to the adoption only:** `+260 -18`. In the wiring tests the start's postings print `Expected: empty / Actual: [FakePosting(2147483647, ccr-group:timer-end, summary, GroupMoment(2030-05-10T08:03:01.000Z, exact: true)), FakePosting(2000100003, …, child, …)]`.
- **The near entry adopted without being set:** `+260 -18`. It prints `Expected: empty / Actual: [ExactAlarmSetAgain(2000100003, 2030-05-10T08:03:01.000Z)]`, and in the join test `Expected: ['cancel 2000100003', 'scheduleExact 2000100003'] / Actual: []`.

### (b) The test names say what the fake cannot model: done (627e2dc)
- Every test that says an alert rings "at its moment" after a near setting now adds "on this fake / on this side of the phone, which knows no minimum delay of Android". That covers the K17 wiring test and all the new tests.
- The doc comment of `FakeNotifications` has a paragraph "THE LIMIT OF THE FAKE". It cites trip-release-package-15.md.

### (c) The documents: done (e231f67)
- **docs/step-7/cell-reminders.md, the K17 section:**
  - "a moment after now" becomes "further ahead than a margin";
  - the device result of K17 (3.4 s late);
  - the margin of 10 s and its reason;
  - what the join does for a near entry;
  - the known limit: an alert up to about 5 s late in the last seconds, and about 10 s after the end following a force-stop. It is not missing, and the application posting the alert itself is kept for after the trip;
  - the limit of the fake.
- **Header of tools/build-trip-package.sh:**
  - `android/local.properties` keeps the last version code. A build made with Gradle directly reads it (FlutterPlugin.kt, lines 146 to 154, in the Flutter of this machine), so it would carry that version code whatever its commit. Review point 6.
  - Build only from main, or from the tip of a round that is then merged. Review point 5.
  - `bash -n` passes, and the script's 9 tests ran inside check.sh.
- **docs/step-7/gates.md, "The packages for a phone":** the same two rules in bold, with their reasons.
- **Links:** trip-release-package-15.md is not on this branch, so the documents name it in backticks rather than linking it.

### NOT SOURCED
- Whether Arnaud's phone has the same minimum delay as the cloud device (`min_futurity`). D111 says it is not known, hence twice it.
- Whether Android posts twice when an alarm fires between the Dart check and the Java setting. That is the review's point 4, and this round does not change it.

### FOR THE DEVICE TESTER (decision D111: the three cases that decide)
1. **Swiped from the recents, opened 2 s before the end, left on the disclaimer.** Expect it ON TIME. `dumpsys alarm` should show the SAME alarm ids before and after the opening, and no setting again at the start.
2. **Opened 20 s before the end, "Accept" touched 2 s before.** Expect it ON TIME. The start sets the alarm again (new ids at the opening) and the join cancels nothing.
3. **Force-stopped, opened 2 s before the end.** Expect it late but present, the known limit. The plugin's boot receiver sets it; with Accept, the join cancels it and schedules it again.

Also check that the version code is still greater than 1039 when built from the tip of this round.

### Decisions taken
- The constant lives in `notifications.dart`, shared by the adapter and the fake.
- "Further ahead" is strict: an entry exactly 10 s ahead is not set again.
- In the wiring tests, "before the end" is measured from the end of the timer, not from the moment of the alarm rounded up to the whole second, as the K17 tests did.

### What I did not do
- The application posting the alert itself, the review's points 3 and 4, any text, any permission.
- No change to `lib/startup/timer_alerts_wiring.dart` (not needed).
- Changes needed in shared files: none.
- The scratch copy and the folder are deleted.

### Questions for Arnaud
none
