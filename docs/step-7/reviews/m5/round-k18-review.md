# Round K18: review

Saved by the main session on 2026-12-23 from the reviewer's final message, whole. Commit read: `2474688` (branch `trip-k18`, on `36f5c67`). Verdict: merge.

---

REVIEW OF ROUND K18 (branch trip-k18, commits 36f5c67..2474688: 9962cc3, 90c768c, f744141, 2474688)

**Did the code prove any of the implementer's sentences false?** No. I checked every sentence of (a), (b) and (c) against the code and none is false. One wording is loose: in (a), StaleTimerAlerts is said to sit "beside TimerAlerts". It is in lib/ui/run/run_join.dart:206, not in lib/ui/common/timer_alerts.dart, which is unchanged. That file placement is point S5 below.

**Verdict:**
merge

## What I reviewed
- Checkout: /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/agent-a8570f862ca64cd37, detached at 2474688.
  - `git rev-parse --show-toplevel` gave that path; `git rev-parse --short HEAD` gave 2474688.
- Probes and faults ran in one copy at /home/arnaud/.claude/jobs/1e84495a/tmp/rv-trip-k18/copy. That copy is deleted; only logs remain in the scratch folder.

## tools/check.sh
- Command: `timeout 3000 tools/check.sh`, in the foreground, run once.
- Exit code: 0. Last lines:
  - unit and widget tests: "06:23 +7990 ~1: All tests passed!"
  - integration tests on Linux: "02:48 +10: All tests passed!"
  - then "PASS"
- `git status --short` before and after: empty both times.
- `python3 -I tools/gate.py M6`: "M6: 11 requirements, 1 not proven". The one is FIELD-43, which K18 does not touch. FIELD-44 has 4 test files.

## Must be corrected before the merge
None. No probe found an end that did not alert, alerted twice, alerted at a moment that is no longer the end, or a rung alert taken out of the shade.

## Should be corrected (later)

**S1. Untested branch of keptSlots (lib/ui/run/run_join.dart:138-143).** My fault F2 makes `TimerReached(recorded: true)` not kept, and all 1327 tests of the related folders still pass.
- Effect of F2: an alert of an ENDED timer that is still pending (late), with its end already written, would be cancelled by a second join, for example a return to the front after the opening wrote the end.
- That is the late-after-force-stop case of trip-release-package-15.md, "Results to read first", 4.
- My probe P1 catches it.
- Recommended: a unit test of `RunTimersJoin.keptSlots`, one case per phase:
  - Ready;
  - Running;
  - Reached, recorded and not recorded;
  - kept going (held == length, read as Reached);
  - Stopped with held below and above the length;
  - a row whose number is null;
  - a row that is not a TimedRow.

**S2. No join-level test of a cancel when no timer runs.** My fault F6 calls cancelStale only when `settlement.running` is not empty, and no test fails.
- Every join-level K18 test has R46 running.
- Recommended: a join-level test where the stale alert of a stopped timer is cancelled while no timer runs.

**S3. Dead branch.** keptSlots calls `timerPhase` without `keptGoing`, so `TimerKeepingGoing` never occurs there.
- My fault F7 (TimerKeepingGoing gives false) changes nothing.
- Likewise `TimerStopped(held == length)` cannot occur: timerPhase returns TimerReached when held == length. So my fault F1 (`>=` changed to `>`) is equivalent too.
- Recommended: say so in the comment, or pass `keptGoing: true` so that the branch means something.

**S4. Wrappers lose the cancel silently.** Any TimerAlerts that wraps the real one drops the cancel at the join, because of `if (alerts case final StaleTimerAlerts stale)` (run_join.dart:113). The test double `_Answers` (run_join_alert_left_test.dart:41) does exactly that.
- Production is correct today: app.dart:213 provides the StartedTimerAlerts itself, and run_routes.dart:42 passes it on.
- But no test proves that a run screen built by the route of the application gets a StaleTimerAlerts.
- Recommended: an application-level test (startApplication, then the route, then a stale alert cancelled), or make cancelStale a member of TimerAlerts with a no-op in NoTimerAlerts.

**S5. Layering.** lib/startup/timer_alerts_wiring.dart:12 now imports a screen file, lib/ui/run/run_join.dart. Until now the start-up imported only the seams in lib/ui/common.
- No wall test breaks: test/data/repositories/screens_reach_the_repositories_test.dart forbids screens importing startup, not the reverse. I found no written rule against it.
- Recommended: move StaleTimerAlerts to lib/ui/common, in timer_alerts.dart or a file of its own.

**S6. Stale alerts that K18 still leaves (lens 2).** Each of these is the defect as it was before K18, not worse:
- An alert of no known run (`timer/`): never cancelled. This is tested.
- A stale key that this process asked for in scheduleEnd, where the cancel inside that scheduleEnd threw: `_askedHere` keeps it, so the later join leaves the old entry. My probe P5b confirmed it: key 2000100026 still pending after the join.
  - The other case is fine: when a cancel() of this process fails, `_askedHere` is cleared in its finally block, and the next join does cancel the key (probe P5a).
- A key that is pending and also in the shade: left alone.
- A run closed (completed, aborted or cancelled) where the process was killed after the closing write but before `cancelAll`: settle returns early for a run that is not in progress, so the alarm of that closed run still rings later. Recommended: a pass at start-up or at the home screen that cancels the timer keys whose `timer/<run>` is not in progress.

**S7. Tests that will fail with the date (lens 5).** These are not K18's.
- test/startup/timer_alerts_wiring_test.dart, lines 1270-1323: six tests, "after a cancel of its slot / a show now / a cancel of every alert that leaves the entry pending ... is SET AGAIN, not left alone", each in the two variants "the phone fails it" and "it returns without reaching the phone".
  - Their StartedTimerAlerts has no `now:`, so it reads the real clock, while the fake phone runs on `_start()` = DateTime.utc(2030, 5, 10, 8, 0, 0, 250) (line 75).
  - I moved `_start()` to 2020 in my copy: exactly these six failed and the other 67 of the file passed.
  - They will fail from about 2030-05-10 08:03 UTC (the fixture plus the 3 minutes ahead).
  - Recommended: `now: clock.call`.
- Other constructors without `now:` (FakeNotifications, StartedTimerAlerts in notification_groups_test.dart:157, notifications_test.dart:1709, the startApplication tests, the integration tests): each uses the real clock throughout, or a date already past whose result cannot change. I found no other test that passes only because a fixed date is still in the future.
- I did not check every component that reads the real clock (for example RunScreen with systemNow in run_fixtures.dart:665): not established.

**S8. Narrow window.** A stale alert whose alarm fires between the `pending()` read and the cancel would be taken out of the shade. This is acceptable: only an alert judged stale can be cancelled.
- The plugin posts and then removes the entry inside one onReceive: ScheduledNotificationReceiver.java lines 49-54, and FlutterLocalNotificationsPlugin.java 23.0.4 lines 258-274, read in ~/.pub-cache.
- No change recommended.

## Probes of lens (1)
All ran on the real wiring over FakeNotifications, with a FixtureClock, through RunTimersJoin.settle. "Rings once" means `shown` of the key after `fire()` twice at `exactMomentOf(end)`.

**P1, the phases of R37.** The alert was pending from the process before, then a force-stop.

| Case | Calls to the phone | At its moment |
|---|---|---|
| At its end exactly (end not written) | none | rings once |
| Reached, end written (also the kept-going case) | none | rings once |
| Stopped after its end | none | rings once |
| Stopped 1 ms before its end | cancel 2000100031 | nothing rings |
| Never started | cancel 2000100031 | nothing rings |
| Running | none | rings once |

**P2, a Start of R37 against a view read before it.** R37 was stopped before its end with its stale alarm pending, R46 running, and the process before swiped.

| When the new start is asked | Calls to the phone | Result |
|---|---|---|
| Before the settle | [cancel, scheduleExact] | |
| During R46's scheduleEnd, before cancelStale is queued | [cancel, scheduleExact]; cancelStale cancelled nothing | |
| During cancelStale, before its reads | [cancel (stale), cancel, scheduleExact] | |
| Between its active() and pending() reads | [cancel (stale), cancel, scheduleExact] | |

In all four cases:
- only the new moment of R37 is pending;
- nothing rings at the stale end;
- R37 rings once at its new end;
- R46 rings once.

**P3, three settles at once** (views before, after and before the start) with the start between: [cancel, scheduleExact]. Nothing at the stale end; R37 rings once.

**P4, the alarm set again by the start of a new process and adopted** (setAgain lists 2000100031):
- View with R37 running: no call to the phone, and it rings once.
- View with R37 never started: it is cancelled.
  - The app cannot reach that state: timed_step_part.dart:454 sets the alarm only after the save of the start is kept.

**P5, failures** (lens 2): see S6. After a failed cancel by this process, the join cancels the key.

**P6, a rung R35 in the shade, a stale R37, R46 running:** [cancel R37]. The shade is unchanged, the shown summaries are unchanged, and summaryCancels is empty.

**On the simulated Android side** (_AndroidSide, PluginNotifications), with a probe added to notifications_test.dart in my copy:
- slot 26 rung and in the shade, 31 stale, 33 kept;
- cancelStale for run 17 with {26, 33} kept cancelled 31 only. 26 stayed in the shade, 33 stayed pending, and summaryCancels was empty.
- cancelStale for run 18 touched nothing.
- At 31's moment nothing rang; at 33's moment it rang.

Cases covered by reasoning plus P2 rather than a dedicated probe:
- A return to the front while a write is queued: `_settleAgain` waits for `queue.drained`, and the start's scheduleEnd is protected by `_askedHere`.
- Two runs in progress: the implementer's test (another run's alert untouched) and my Android probe for run 18.

## Lens (3): K14 to K17b still hold
`git diff 36f5c67 2474688 -- test` removes no line, so no test was removed and no assertion weakened. The only change to tests that already existed is the two added `now: clock.now,` lines in run_join_alert_left_test.dart (lines 151 and 232).

## Lens (5), point (c)
Confirmed: with those two lines removed, the two tests fail today ("+0 -2"), and with them all pass. `now: clock.now` is the right correction: the wiring and the fake must read one clock, as every other K15 to K17 test does. K18 added no date-dependent test. The list of such tests is S7.

## Lens (6), letter (b)
The changed sentence matches trip-release-package-15.md, "Results to read first", 4 word for word ("came 10.120 s after the end, 5.1 s after the opening"), and says no more. The word diff also changes "about ten seconds late" to "about five seconds after the opening", which is the point that D112 (d) kept.

## Lens (8)
Every hunk belongs to (a), (b) or (c). lib/platform and lib/ui/common/timer_alerts.dart are unchanged.

## My faults and what caught them
Each fault was run against test/ui/run, test/startup, test/platform, test/timers, test/navigation, test/completion and test/ui/run_closing (1327 tests).

| Fault | What it does | Caught by |
|---|---|---|
| F1 | Stopped with held == length not kept | none; equivalent, that state cannot occur (S3) |
| F2 | Reached with end written not kept | none, a real gap (S1) |
| F3 | cancelAll does not clear `_askedHere` | none; equivalent in practice (keys cancelled at the closing are re-asked or cancelled again) |
| F4 | cancel() does not remove the key from `_askedHere` | timer_alerts_wiring_test.dart, "an alert that THIS process asked for … once cancelled by this process, a stale entry under its key is" |
| F5 | An alert of no known run (`timer/`) treated as this run | timer_alerts_wiring_test.dart, "only the PENDING timer alerts of THAT run …" |
| F6 | cancelStale only when a timer runs | none, a gap (S2) |
| F7 | TimerKeepingGoing not kept | none; dead branch (S3) |

## Requirements without a test, and trace gaps
- FIELD-44 (REQUIREMENTS.md line 92: "The phone also alerts when the application is in the background or the phone is locked.") is named by the K18 tests, and they prove what the fake shows.
- FIELD-43 is NOT PROVEN in M6, independently of K18.
- I did not read section 4 of docs/step-5/research/requirements-trace.md for this round.

## NOT SOURCED
- Whether Android keeps the main thread busy so that pending() and the receiver never interleave: inferred from BroadcastReceiver.onReceive and the method channel both running on the main thread. No file of the repository says it.
- How late Arnaud's phone delivers an alarm (already "not known" in D112 (c)).

## FOR THE DEVICE TESTER
Install over e231f67. Before a package carries K18, a device must show:
1. Start a timer, Stop it before its end, then force-stop the app before the cancel (or swipe it from the recents). Reopen more than 10 s before the old end: nothing rings at the old end. `dumpsys alarm` shows no alarm left for the key after "Accept".
2. A timer running with its alarm adopted after a force-stop, reopened more than 10 s before its end: the same alarm ids before and after the opening, no alarm_cancelled, and it rings once on time.
3. Force-stopped during a timer, reopened 5 s after its end (the late case of package 15, point 4): the alert still comes, and the join does not cancel it. Also come back to the front once after the end is written: still not cancelled.
4. A rung alert in the shade with a stale one pending: the rung one stays in the shade with its group summary.
5. Two timers, one stopped (stale) and one running: only the stale one is cancelled.

## What I did not review
- The device behaviour.
- The whole test suite against my faults: only the seven folders listed above.
- Every component that reads the real clock, for lens 5.

## Questions for Arnaud
None.
