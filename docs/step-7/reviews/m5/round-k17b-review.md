# Review of round K17b (on top of K17)

**Verdict: merge.** The start sets an alarm again only when it is more than 10 s ahead. An entry inside the margin is not touched, not listed and not adopted, and the join then sets it as it did before K17. I found no case where an alert is left alone while the phone holds no alarm for it, set or known by this process. I found no case where the start sets again, inside the margin, an alarm that was still pending at its right moment. Every probe ends with ONE alert, or with none exactly where the code before K17 gave none and the plugin's boot receiver is relied on (see "FOR THE DEVICE TESTER", item 3). All three faults of the brief and my four own faults fail tests.

## 1. What I reviewed
- **Commit:** e231f67 (branch worktree-wf_83b25fa4-37e-1).
  - K17b is `git diff 2042b0d e231f67`: 627e2dc, letters (a) and (b), and e231f67, letter (c). 8 files, +413 / −24.
  - I also read the whole round, `git diff 46e2472 e231f67`.
- **Checkout:** my own worktree, `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_5e49f97b-e93-2`, detached at e231f67.
  - `git rev-parse --show-toplevel` gives that path.
  - `git rev-parse HEAD` gives e231f6714b7a098c5eee4c189c2ae404dbc895ad.
- **Read:**
  - D111 whole (decisions.md on main, line 119);
  - the K17 review, "Should be corrected" 1 to 6;
  - trip-release-package-15.md, "Results to read first" 1 to 6;
  - REQUIREMENTS.md line 92 (FIELD-44: "The phone also alerts when the application is in the background or the phone is locked.").
- **Probes:** in one copy under my scratch folder (rsync of the checkout after the check). Everything is deleted.

## 2. Checks
- **`git status --short` before `tools/check.sh`:** empty.
- **`tools/check.sh`** (Flutter's bin folder on PATH): **exit 0**. Its last lines:
  - `Ran 441 tests … OK`, `Ran 18 tests … OK`, `Ran 9 tests … OK` (the script that builds a trip package)
  - `06:37 +7981 ~1: All tests passed!`
  - `02:52 +10: All tests passed!` (integration tests on Linux)
  - `PASS`
- **`git status --short` after it:** empty. It was still empty at the end of the review.
- **`python3 -I tools/gate.py M5`** (it only reads): exit 1, "M5: 27 requirements, 1 not proven" (CHK-32). This is the same as in the K17 review, and the round does not touch CHK-32.
  - The implementer ran `gate.py m5` in lower case, which prints "no requirement found". So his statement that "that gate checks nothing for this milestone" is wrong: the milestone is named `M5`.
- **Not run:** anything on a device (see "FOR THE DEVICE TESTER").

## 3. My lens, point by point

### (1) Letter (a), every case, through the real wiring

**My probes on the fake.**
- The real `StartedTimerAlerts` over `RecordingNotifications(FakeNotifications)`, with a controlled clock.
- One alert, slot 3. The end is either on a whole second, or at +250 ms (the alarm then rounds up to the next second).
- Start moments, measured from the alarm's moment: 30 s, 11 s, 10 s, 9 s, 3 s and 0.5 s before, at the moment, and 1 s after.
- Three phone states:
  - **kept:** `restarted()`, the case after a swipe;
  - **lost alarm:** `forceStopped()`;
  - **lost both:** a new phone with nothing pending.
- With no join, and with a join 0.3 s after the start.
- 96 cases. What reached the phone at the start and at the join, then the end:

| State | Start moment | At the start | At the join | At the end |
|---|---|---|---|---|
| kept | 30 s or 11 s before | summary, then child, set again; listed; adopted | nothing (`joinWrites=[]`) | 1 alert, not early, its summary |
| kept | 10 s exactly, 9 s, 3 s | **nothing** (`startPost=[]`), nothing listed | none: nothing. With a join: `cancel`, then `scheduleExact` (summary and child), as before K17 | 1 alert at its moment |
| kept | 0.5 s before | nothing | if the end of the timer has passed (end at +250 ms): `notScheduled` and no write. Otherwise `cancel` and `scheduleExact` | 1 alert |
| kept | at the moment or after | nothing | `notScheduled`, no write | 1 alert (the alarm that was kept) |
| lost alarm | more than 10 s before | summary and child set again; listed | nothing | 1 alert |
| lost alarm | 10 s or less before | nothing; `alarmsLost=[key]` | none: still lost, **no alert on the fake**. With a join: `cancel` and `scheduleExact`, the loss ends | none: 0. With a join: 1 |
| lost alarm | at the moment or after | nothing | `notScheduled` | 0 on the fake |
| lost both | any moment | nothing | none: 0. With a join before the end: `cancel` and `scheduleExact` | 1 with a join, 0 without |

- **Not set again, not adopted.** Every entry 10 s or less ahead was neither set again nor adopted. "Further ahead" is strict, as the implementer says: exactly 10 s is not set again.
- **No double alert.** No case gave two alerts.
- **No early alert.** No alert came before its moment.
- **Nothing left alone.** No case left an alert remembered by the wiring without an alarm on the phone.
- **The cases with no alert on the fake.** They are "lost alarm, 10 s or less, no join" and "lost alarm, after the end".
  - The fake does not play the plugin's boot receiver (`forceStopped`, fake_notifications.dart lines 152 to 161: "the worst case").
  - The code before K17 behaved the same.
  - On the device, trip-release-package-15.md, "Results to read first" 1 and 4, saw the boot receiver set the pair again at each opening after a force-stop, before Dart started.
  - D111 decides that the join does for such an entry what it did before K17. That is why this is a point for the device tester, not a finding.

**My probes on the simulated Android side.**
- The real wiring over `PluginNotifications`, with `_AndroidSide` and the method channel mocked.
- States kept and lost both; the same 8 moments; with and without a join. 32 cases.
- **kept, 30 s or 11 s before:** the start sends `zonedSchedule` for the summary (2147483647), then for the child (2000100003). The child is listed. The join writes nothing. The moments are unchanged, and one alert comes with its summary.
- **kept, 10 s, 9 s or 3 s before:**
  - the start writes **nothing**;
  - with a join: `cancel 2000100003, cancel 2147483647, zonedSchedule 2147483647, zonedSchedule 2000100003`, as before K17. The summary cancelled there is only pending, not shown.
  - One alert at its moment.
- **kept, 0.5 s before, at the moment, after:** the start writes nothing. The join returns `notScheduled` and writes nothing (the end of the timer had passed). One alert.
- **lost both:** the start writes nothing. The join sets the alert when it comes before the end. One alert with a join, none without.

**Two timers, one near (3 s) and one far (40 s), on the fake.**
- **Start:** only the far child is set again and listed (`startPost=[2000100004]`). The summary is pending at the near moment and is left alone, because it is judged by its own moment.
- **kept, no join:** the near alert rings with its summary, then the far one. Two alerts.
- **kept, with a join:** only the near one is cancelled and set again. The far one, adopted, is left alone. Two alerts.
- **lost alarm, no join:** only the far alert comes on the fake. The near one is the boot-receiver case above. The summary's alarm stays lost, so on the fake the far child is posted without a summary being set again. On the device the boot receiver sets the summary again. This changes the grouping, not whether the alert comes.

**A cell reminder pending months ahead (inexact).** It is never set again at the start, kept or after a force-stop (`startPost` holds only the timer entries). It is unchanged by K17b.

**The question that decides.**
- An alert is never left alone (remembered without an alarm). `StartedTimerAlerts._begin` (lib/startup/timer_alerts_wiring.dart 198–215, unchanged) adopts only what `setAgainAtStart()` lists, and both implementations list only what they really set again.
- An alarm still pending at its right moment is never set again at the start inside the margin.
- It can still be set again inside the margin **by the join**. That is the behaviour before K17, which D111 chose ("the join does for it what it did before this round").

### (2) The three faults of the brief, planted (in the copy, plugin and fake together)

Two test files were run: notifications_test and timer_alerts_wiring_test. The baseline was `+278: All tests passed!`.

- **No margin (K17's code):** `+260 -18: Some tests failed.` It printed `Expected: empty / Actual: [ (group: ccr-group:fixture-other, key: 2106515377, scheduled: true, summary: true), …`
- **The margin applied to the adoption only** (still set again after now, listed only beyond 10 s): `+260 -18`, with the same `Expected: empty / Actual: [ …summary: true… ]`.
- **The near entry adopted without being set** (listed, no `zonedSchedule`):
  - `+260 -18`;
  - `Expected: empty / Actual: [ExactAlarmSetAgain:ExactAlarmSetAgain(57, …)]`;
  - in the wiring: `Expected: ['cancel 2000100003', 'scheduleExact 2000100003'] / Actual: []`.

### (3) Nothing of K17 (c) and (d) moved; K14 to K16 hold
- `lib/startup/timer_alerts_wiring.dart`, the build script's code, `tools/check.sh` and the script's tests are not in the K17b diff. Only the header comment of `build-trip-package.sh` changed.
- **Lines removed from the tests:**
  - two test names;
  - the K17 loop `[30 s, 3 s, 0.5 s]` → `[30 s]`, with its reason in a comment (D111 (a)); the near cases moved to the new margin tests;
  - the import `show GroupMoment` → `show GroupMoment, NotificationGroup`.
- No test of K14 to K16 changed. They all pass.
- **My fault "pastcancel"** (the K17 (c) rule "a request whose end has passed cancels nothing" removed): `+275 -3`, `Expected: empty / Actual: ['cancel 2000100003', 'scheduleExact 2000100003']`. K17 (c) is still guarded.

### (4) Letters (b) and (c)
- **(b) Done.**
  - Each new test that says an alert rings "at its moment" adds "on this fake / on this side of the phone, which knows no minimum delay of Android". So does the K17 loop test.
  - The doc comment of `FakeNotifications` has the paragraph "THE LIMIT OF THE FAKE".
- **(c) Done, and true.**
  - **cell-reminders.md:**
    - gives the margin of 10 s with its reason;
    - gives the device result of K17 (3.4 s late; trip-release-package-15.md, "Results to read first" 1, the row "Swipe, left on the disclaimer", +3.367 s);
    - says what the join does for a near entry;
    - gives the known limit, and that the application posting the alert itself is kept for after the trip (D111).
  - **The header of `build-trip-package.sh`:**
    - says that a build made with Gradle directly reads `flutter.versionCode` from `android/local.properties`;
    - I checked the citation: `FlutterPlugin.kt` of Flutter 3.50.1, lines 146–154, `getProperty("flutter.versionCode", "1")`. It is right;
    - says "build only from main or from the tip of a round that is then merged".
  - **gates.md:** says both rules, in bold, with their reasons.

### (5) Nothing else changed
Every hunk of the 8 files belongs to (a), (b) or (c). There is no other code change.

### (6) Four faults of my own
- **The margin at 5 s:** `+270 -8`. The constant test fails, and so do the 9 s cases.
- **The plugin reading `DateTime.now()` instead of its clock:** `+270 -8`. The Android-side tests set a near entry again.
- **Summaries exempt from the margin in the plugin** (a summary set again whenever it is after now): `+273 -5`. That includes "the summary follows the margin by its own moment" on the simulated Android side.
- **The boundary not strict** (`isBefore` instead of `!isAfter`, so exactly 10 s is set again): `+276 -2`. It prints `Expected: empty / Actual: [(… key: 57, scheduled: true, summary: false)]`.

## Must be corrected before the merge
None.

## Should be corrected (later)
1. **The cost of the 10 s margin with a join.** Take the application swiped away, opened between about 5 and 10 s before an end, with "Accept" touched less than about 5 s before it. The start no longer sets the alarm again, so the join cancels it and sets it again less than 5 s ahead, and the alert can come up to about 5 s late.
   - Before K17 it was the same.
   - Under K17 (start setting it again 5–10 s ahead, then adopted) it would have been on time on the cloud device.
   - This is the price of D111's choice of twice the measured delay.
   - **Recommended:** measure `min_futurity` on Arnaud's phone and set the margin from that measure.
2. **Force-stop + opening inside the margin + no "Accept":** the application itself now sets nothing, and the alert depends on the plugin's boot receiver. On the fake (worst case) no alert comes.
   - The device saw the receiver at each opening after a force-stop (trip-release-package-15.md, "Results to read first", 1 and 4).
   - The code before K17 behaved the same.
   - **Recommended:** the device tester confirms it (below). The lasting fix is the one D111 keeps for after the trip: the application posts the alert itself.
3. **One sentence of cell-reminders.md.** It says "opened after the end following a force-stop, about ten seconds late". That generalises a single run: opened 5 s after the end, the alert came 10.1 s after it, which is about 5 s after the opening ("Results to read first", 4). **Recommended:** "about five seconds after the opening".
4. **The implementer's report says that `gate.py m5` "checks nothing".** The milestone is `M5` (upper case). It reports 27 requirements, 1 not proven (CHK-32).
5. **Points 3 and 4 of the K17 review still stand.** They are a cancel that never reached the phone, and the race at the start. They come from before the round and are out of its brief.

## FOR THE DEVICE TESTER
Build the package with `tools/build-trip-package.sh`, from the tip e231f67 (or from main after the merge). Check that the version code is greater than 1039.

1. **Swiped from the recents, opened 2 s before the end, left on the disclaimer.** Expect it ON TIME. `dumpsys alarm` must show the SAME alarm ids before and after the opening: no setting again at the start.
2. **Opened 20 s before the end, "Accept" touched 2 s before.** Expect it ON TIME. There are new ids at the opening (set again at the start), and no `alarm_cancelled` at Accept.
3. **Force-stopped, opened 2 s before the end:**
   - **(a) left on the disclaimer, no Accept:** the alert MUST come, late at worst. Since K17b nothing in the application sets it: only the plugin's boot receiver does. Record the BOOT_COMPLETED and the pending pair.
   - **(b) with Accept 1 s later:** it comes, late at worst, and only ONE post.
4. **(The cost of the margin) Swiped, opened 8 s before the end, Accept touched 2 s before.** Record how late it comes. The join cancels and sets again, as before K17.
5. **Swiped, opened 12 s before the end, no Accept.** It is set again at the start, 12 s ahead. Expect it on time.
6. **Two timers running, one ending about 3 s and one about 40 s after an opening following a swipe.** Each alerts once, at its moment.
7. **If possible, read `min_futurity` on Arnaud's phone** (`dumpsys alarm`). It is the value the margin depends on.

## Requirements without a test; gaps of the trace
- FIELD-44 (REQUIREMENTS.md line 92) has tests for every case of letter (a), on both sides. The device part is "not run" (see above).
- `gate.py M5`: CHK-32 is not proven. The round does not touch it.
- Section 4 of the requirements trace: no gap touches this round. G11 (timers, the behaviour when the application is left) was answered in the plan.

## What I did not review
- Anything on a device.
- A Gradle build made without the script.
- The integration tests beyond their passing run in `tools/check.sh`.

## Questions for Arnaud
None.
