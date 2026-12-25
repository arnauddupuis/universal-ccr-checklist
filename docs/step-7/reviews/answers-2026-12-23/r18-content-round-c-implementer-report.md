# The content round of R18, last continuation: the report of the implementer on M3 and the test through startApplication

2026-12-25. The same `implementer`, continued by the main session in its worktree after the second review ([r18-content-round-b-review.md](r18-content-round-b-review.md): M3 before the merge; the main session added the test that closes its N1); one commit, `ec7d763`, on top of `6b2ff41`. The report as the agent gave it. No third review: the main session read the diff of `lib/` (a move of 23 lines and nothing else: every changed line is removed once and added once) and ran the whole check on the merged tree.

M3 is fixed, and a new test now goes through startApplication itself. It fails on fault F4. Everything is in commit ec7d763 on top of 6b2ff41. tools/check.sh ends in PASS, exit 0 on ec7d763, and the tree is clean. I did not stop on anything.

## M3

I moved startedApplicationData, with its own doc comment, above the doc comment of startApplication. Each function has its own comment again, and nothing else in lib/ changed. "git diff 6b2ff41 HEAD -- lib/":

```
@@ -100,6 +100,29 @@ class StartedApplication {
   final NotificationTouchRoutes touches;
 }
 
+/// The data of the application as [startApplication] builds it, in the
+/// folders of [location], seeded from [shippedFiles], logging to [log],
+/// with the clock [now]: its runs read the delay of the offer to redo the
+/// positive check that the diver set through [phoneSettings], handed the
+/// largest delay of the shipped content (general rule GR14; decision D117
+/// (b), (c)). One function, so that a test reaches the very wiring that the
+/// application runs (test/startup/redo_offer_wiring_test.dart; the review
+/// of the R18 content round, M1).
+DatabaseApplicationData startedApplicationData({
+  required DatabaseLocation location,
+  required ShippedFileSource shippedFiles,
+  required AppLog log,
+  required SettingsRepository phoneSettings,
+  DateTime Function()? now,
+}) => DatabaseApplicationData(
+  location: location,
+  shippedFiles: shippedFiles,
+  log: log,
+  now: now,
+  redoOfferSetting: (largestHours) =>
+      phoneSettings.redoOfferSetting(largestHours: largestHours),
+);
+
 /// Starts the application: the log, the error handlers, then the
@@ -157,29 +180,6 @@
 /// the log and the handlers; tests set them.
-/// The data of the application as [startApplication] builds it, ...
-  (the same 23 lines removed)
-
 StartedApplication startApplication({
```

## The new test

- Where: test/startup/redo_offer_wiring_test.dart, a third test, a testWidgets: "the application started by startApplication ITSELF, a delay of 3 h kept ...". It calls startApplication directly, with these inputs:
  - the store from storeWithDisclaimerSkipped(), with "3" written under SettingKey.redoOfferDelay;
  - a TemporaryDatabaseLocation;
  - GivenShippedFiles(shippedFiles());
  - FakeNotifications.
- How it settles: the pattern of test/startup/timer_alerts_wiring_test.dart.
  - `await started.ready`, then settleOnData until the reminders' first report is in and no spinner is left.
  - The data work runs in the zone of the widgets through a copy of that file's `_settled`: it adds the unit and its cells, starts the run through `started.data.runs()`, and reads the run.
  - The teardown is a copy of `_stopAll`: empty the screens, stop the reminders, timer alerts and touches while settling, then close the data.
  - My first try last round hung because I did that data work inside runAsync; this pattern avoids it.
- What it asserts:
  - 3 h differs from the GR3 delay of the shipped file, and is at most the shipped GR14 limit (both read from the file);
  - the run has at least one positive-check row;
  - every such row carries a usable delay in hours, of 3 h.
- To share the code, the run part of the existing helper moved into `_delaysOfARunOn(data)`. The two earlier tests through startedApplicationData are unchanged and still pass.
- Fault F4: in start_up.dart, startApplication builds `DatabaseApplicationData(...)` directly, without the reader. The new test fails with "Expected: Duration:<3:00:00.000000> Actual: Duration:<6:00:00.000000>"; the other two tests pass. I then restored the file.

## tools/check.sh on ec7d763

- unit and widget tests: "06:42 +8756 ~1: All tests passed!"
- integration tests on the Linux target: "02:02 +10: All tests passed!"
- then "PASS" and "exit 0".
- No rerun was needed: sub_steps_test did not hang.

`GIT_OPTIONAL_LOCKS=0 git diff --stat 6b2ff41 HEAD`:

```
 lib/startup/start_up.dart                |  46 +++++++-------
 test/startup/redo_offer_wiring_test.dart | 105 +++++++++++++++++++++++++++++++
 2 files changed, 128 insertions(+), 23 deletions(-)
```

Questions for Arnaud: none.
