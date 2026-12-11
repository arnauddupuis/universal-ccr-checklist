## Review of round K17: commit 2042b0d

**Verdict: merge.** I found no path where the end of a timer does not alert, alerts twice, or alerts at a moment that is no longer the end. I also found no path that keeps an old alert that should have been set again. One case becomes later than before (point 1 of "Should be corrected"). It is only late, and the implementer states it.

### 1. What I reviewed
- **Commit:** 2042b0d, on branch worktree-wf_83b25fa4-37e-1, cut from main at 46e2472. The round is `git diff 46e2472 2042b0d`: 14 files, 1300 insertions, 76 deletions, in commits 1acf5ab (c), 350adb2 (b), 742a24b (d) and 2042b0d (comment order only, 7+/6−).
- **Checkout:** my own worktree `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_83b25fa4-37e-2`, detached as the brief asked. `git rev-parse --show-toplevel` gives that path; `git rev-parse HEAD` gives 2042b0de2dd00200ab96288c33ad7aea930802a4.
- **Scratch copy:** for the probes, the faults and the refusals I used one copy under my scratch folder: a `git clone --shared` plus the generated files. It is deleted, with the whole scratch folder.

### 2. Checks
- **`tools/check.sh` on 2042b0d, in my checkout:** exit 0.
  - Unit and widget tests: `06:42 +7956 ~1: All tests passed!`
  - Integration tests on Linux: `02:51 +10: All tests passed!`
  - Then `PASS` and `EXIT 0`.
  - The new step "the script that builds a trip package" printed `Ran 9 tests … OK`.
- **`git status --short`:** empty before the check, empty after it, and empty after the real build of the script.
- **Files the script wrote, all ignored by git:** `build/app/outputs/…` and `android/local.properties`. The latter now holds `flutter.versionCode=1039`.
- **`python3 -I tools/gate.py M5`** (it only reads): exit 0, "27 requirements, 1 not proven" (CHK-32). The round does not touch CHK-32, and M5 is not in `gates-done.txt`.
- **Not run:**
  - anything on a device (see "FOR THE DEVICE TESTER");
  - a build made without the script. That it still says 1 is read in the code, not seen: `gradle_utils.dart` lines 1228–1233 write `buildInfo.buildNumber ?? project.manifest.buildNumber`.

### 3. My lens, point by point

**(1) Letter (a): is the implementer right about the start of a process? Yes, checked in the code.**
- At 46e2472, no Dart code set a child alarm before the join:
  - `PluginNotifications._prepare` only initialised the plugin, read the launch, and ran `_tidy`, which touches summaries only.
  - `startApplication` (lib/startup/start_up.dart 180–215) builds the wiring and calls `followTheForeground()`. That runs `refresh` → `start()`, and schedules nothing.
- In the plugin source (23.0.4):
  - `ScheduledNotificationBootReceiver.java` lines 16–20 call `rescheduleNotifications` (FlutterLocalNotificationsPlugin.java 239–256) on BOOT_COMPLETED, MY_PACKAGE_REPLACED or QUICKBOOT only.
  - `initialize` (1894–1913) reschedules nothing.
- So what P5e saw after a force-stop is most likely the boot receiver. The M4 probe (device-probe-of-the-restart.md, lines 72–74) logged a BOOT_COMPLETED at the launch and calls this "my reading, which the log does not prove". This is not sourced and goes to the device tester.
- **When a new process did NOT set the alarms again before K17:**
  - after a swipe (P5b): the alarms were still there;
  - after the exact-alarm switch was turned off and on (P5f): nothing was pending;
  - after a force-stop, our code never did; at most the plugin's receiver did.
- **What K17 builds:** `PluginNotifications._prepare` now calls `_setExactAlarmsAgain` (plugin_notifications.dart 150–157 and 171–230). It runs only when `canScheduleExact()` is true.
  - It takes each pending entry in our key range whose payload says exact, with a moment after now.
  - It calls `zonedSchedule` again with the same id, details, title, body and payload, in `exactAllowWhileIdle`, summaries first.
  - It never cancels first.
  - A child goes into `setAgainAtStart()` only if its call did not throw.
  - The Java side throws `ExactAlarmPermissionException` when exact alarms are refused (`checkCanScheduleExactAlarms`, lines 855–859), and the Dart side throws `ArgumentError` for a moment that has passed (helpers.dart line 15). Both are caught, and the entry is not listed.
- **Afterwards:** the child and the summary are pending at the same moment as before: exact, same request code, same payload. The plugin test checks this field by field.

**(2) Letter (b), case by case.** I wrote my own probes through the real wiring on the fake, with a controlled clock.
- **Two timers, phone kept the alarms (swipe):** new process 30 s, 3 s and 0.5 s before the first end.
  - Start set again `[S2147483647, C2000100003, C2000100004]`.
  - Join writes: `[]`.
  - Nothing rang before its moment. Each rang once with its own words.
- **Two timers, force-stop (entries kept, alarms lost):** same three moments.
  - Start set again the same three. Nothing was left lost after the start.
  - Join writes: `[]`. Each rang once.
- **Two timers, both entry and alarm lost:**
  - Start set nothing.
  - Join writes `[cancel 2000100003, scheduleExact 2000100003, cancel 2000100004, scheduleExact 2000100004]`. Each rang once.
- **"Run again" in the process before, then force-stop:** the start sets the new moment; the join writes nothing; nothing rang at the old moment and one alert came at the new one.
- **"Run again" in the new process after adoption:** `cancel`, then `scheduleExact`; nothing at the old moment; one at the new.
- **A stop, or the closing of a run (`cancelAll`), in the new process before any join:** nothing rings, and no summary stays pending.
- **Exact alarms refused at the start, given back before the join** (force-stopped phone, and phone that kept the alarm): the join cancels and schedules, and it rings once.
- **Language changed between the processes:** cancel and schedule; it rings once, with the new words.
- **Notifications refused at the start, allowed before the join:** `_read` empties the memory, the join sets the alert again, and it rings once.

**The question that decides:**
- **Can an alert be left alone while the phone holds no alarm for it?** I found no such path. `_held` is filled only by:
  - what this process scheduled;
  - what this process's own start set again, which `_begin` reads once (timer_alerts_wiring.dart 198–215, filtered by `isTimerKey`).
- `_stillHeld` still asks for both permissions and for the entry with the same words.
- In a new process, an entry is no longer trusted on the word of the pending list. The implementer's fault "trusts the pending list" fails the force-stop test, and in my probes the force-stopped phone with no setting again always had the join set the alert.
- **Can an alert stay pending for a moment that is no longer the end?** Only for an entry that the previous process should have cancelled and did not: it was killed between the save of a Stop and its cancel. Before K17 that alarm already survived a swipe; K17 now also sets it again after a force-stop. This is very narrow and comes from before the round (see "Should be corrected" 3).

**(3) Letter (c).**
- **(c1)** When the lookup fails, `opens ?? held.content.opens` is used for the comparison only (line 451). If the words differ, the new alert opens `opensPrefix`, as before (line 460).
  - It can open a wrong run only if the remembered alert itself names another run while its title, text and moment all match. That needs an alert of a closed run that was never cancelled. I see no realistic path.
  - My probe after a force-stop with a slow lookup: no write, and the alert still opens run 17.
- **(c2)** `if (!alert.endsAt.isAfter(_now())) return notScheduled` comes before any cancel (line 433).
  - **Was a cancel ever needed there?** A pending alarm for a moment already past can exist: one set less than 5 s ahead and delayed. Leaving it is right, because it is the same end and it must still ring.
  - A different pending moment for the same slot can only be a later "Run again", and the round's test keeps it.
  - My probe, a request at end + 0.3 s with the alarm still pending: no write; the alert rang once; a second request after it rang changed nothing.
- The two "present behaviour (D108 (c))" tests are rewritten as tests of the new behaviour. Two cases are added.

**(4) Letter (d).**
- **Real build, in my checkout:** `tools/build-trip-package.sh <scratch>/pkg`, exit 0. It printed:
  - `commit: 2042b0de2dd00200ab96288c33ad7aea930802a4`
  - `version code: 1039`
  - `version name: the one of pubspec.yaml (version: 1.0.0+1)`
  - `size: 70125575 bytes`
  - `sha256: 697253fc28f289b06a345ba9550b798a15699b135f040e2ffb1dbcd1ddfb393b`
- `aapt2 dump badging` gives `versionCode='1039' versionName='1.0.0'`. That package was in scratch and is deleted. The device tester builds the one to give.
- **Counts:** the parent 742a24b counts 1038; the base 46e2472 counts 1035. A merge into main will count more than 1039.
- **Dirty tree (an untracked file):** `REFUSED: the tree is not clean (git status --short): ?? test/startup/zz_k17_probe_test.dart`, exit 1.
- **One byte added to `assets/checklists/sidewinder.json`:** `Files …/generated/sidewinder.json and assets/checklists/sidewinder.json differ` / `REFUSED: assets/checklists/ differs from what the generator gives now (decision D70 (a))`, exit 1, nothing copied.
- **Nothing tracked changed.** `pubspec.yaml` is unchanged. The header of the script and gates.md both say a build made without the script has version code 1.
- **Why the number grows:** the argument (ancestors plus itself) holds along main.

**(5) Rounds K14 to K16 untouched.** Lines removed from tests:
- the old test "a new process … sets it again": its expectation is the behaviour K17 changes;
- the two present-behaviour tests (meant to change).

Lines changed or added to existing tests:
- `_Wired` gains `now: clock.call`;
- `notifications.setAgainAtStart` is added to the list of calls that throw before `start()`;
- the doubles of the interface forward the new method;
- the integration doubles `_NextProcess` return `[]`.

No other existing assertion changed, and all of them pass (7956 tests).

**(6) Every hunk belongs to a letter:**
- `lib/` and the tests: (b) and (c);
- cell-reminders.md section 7: (b) and (c);
- gates.md, check.sh, the script and its tests: (d);
- 2042b0d: comment order.

Nothing under `input_data/`, no content sheet, no text, no manifest, no pubspec.

**(7) Six faults of my own**, each applied in the copy, run against the wiring test, the notifications test and my probes, then put back:
1. **Fake: the moment check dropped at start** (`!n.moment.isAfter(now) ||` removed). 1 test fails, the fake contract test. `Expected: [(…key: 2106515377 … summary: true), (…key: 52…)]`.
2. **Wiring: `isTimerKey` filter removed at adoption.** 1 test fails ("only the keys of the timer alerts are taken…"). `Expected: [NotificationKey(12)] Actual: []`.
3. **Wiring: (c2) `isBefore` instead of `!isAfter`** (the end itself). 1 test fails (the c2 test). `Expected: empty Actual: ['cancel 2000100003', 'scheduleExact 2000100003']`.
4. **Wiring: `if (_adopted) return;` removed** (adopted again at each call, so an alert is left alone after exact alarms taken away and given back). 1 test fails ("a new process: Run again…, exact alarms taken away"). `Expected: ['cancel 2000100003', 'scheduleExact 2000100003'] Actual: []`.
5. **Wiring: (c1) remembered `opens` always used, even when the lookup succeeds.** 1 test fails ("another text, or another run that it opens: set again"), with the same Expected/Actual as fault 4.
6. **Plugin: the summaries not set again at start.** 2 plugin tests fail. `Expected: [2106515377, 55, 56] Actual: [55, 56]`.

The implementer's faults are consistent with what I read in the tests. I did not re-run them.

### Must be corrected before the merge
None.

### Should be corrected (later)
1. **The start sets again an alarm that may still be set, also less than 5 s before its end.**
   - **The swipe case:** the application is opened less than 5 s before an end and left on the disclaimer until the end. Before K17 that alert rang on time. Now it is set again at the start, and by `min_futurity=+5s0ms` (read on the cloud device only) it can come up to about 5 s late. The implementer states this cost.
   - **The cases that improve:** opened 5 s or more before the end with "Accept" touched just before it, and P5f.
   - **Recommended:** at the start, set again only the entries whose moment is more than a margin ahead. That margin must be measured on his phone. The entries left out are then not adopted and the join sets them as before. That gives back the swipe case and loses nothing, because the rule "never left alone unless set by this process" still holds.
2. **Test names that claim more than the device will do.**
   - The new tests at 3 s and 0.5 s say the alert "rings once, at its moment". The fake models no `min_futurity`, but on the device a setting again 0.5 s ahead is late.
   - Recommended: name the limit of the fake in those tests, as cell-reminders.md does.
3. **A timer alert whose cancel never reached the phone stays pending.** This is a Stop saved, then the process killed before its cancel. Since K17 it is also set again after a force-stop. The join asks only the running timers and never cancels a timer key that no running timer asks for. It is narrow and comes from before the round. Recommended: in `settle`, cancel the timer keys pending that no running timer of the run asks for.
4. **A race at the start, as narrow as the one the join already had.** If an alarm fires between the Dart check of the moment and the Java `setupAlarm` of the same id, the new alarm is set at a moment just past. Whether Android then posts a second time is not sourced. It is a window of milliseconds, and the old cancel-then-schedule join had the same window.
5. **A version code that can go back.** A package built from a side branch with more commits than a later main commit would make that main package refused. Recommended: say in gates.md that a package is built only from main, or from the tip of a round that is then merged.
6. **`android/local.properties` keeps the last version code.** A build made with Gradle directly, not through `flutter build`, would take the last version code the script wrote (1039 here). Recommended: say this in the header of the script.

### FOR THE DEVICE TESTER
1. **The package and its version:**
   - Build it with `tools/build-trip-package.sh <folder>` after `tools/check.sh`.
   - `aapt2` should show versionCode equal to the count and versionName 1.0.0.
   - Installing it over `6c70fbd` (versionCode 1) should be accepted.
   - Installing a versionCode 1 package over it should be REFUSED.
   - Note what Android does with an equal version code.
2. **After a swipe from the recents:** open the application 20 s, 8 s and 2 s before an end.
   - At the start, the pair should be set once, at the same moment, with no `alarm_cancelled`.
   - At Accept, there should be no `alarm_cancelled`.
   - Note how late each post is. When opened 2 s before and left on the disclaimer, this is the cost of K17: measure it.
3. **The same after `am force-stop`, and after the exact-alarm switch off then on (P5f):**
   - The pair should be pending while the disclaimer is shown.
   - The join should cancel nothing.
   - Check whether the boot receiver also sets it (one or two `set` lines). The source does not say.
4. **Is an alarm delayed when it is set again with the same PendingIntent and moment?** Read `min_futurity` on his API level, and whether a replacing set less than 5 s ahead delays an alarm that was already set. Not sourced.
5. **"Run again" and a language change in a new process:** the alarm moves; the words are the new ones; nothing comes at the old moment.
6. **A force-stop with a timer pending, then the application opened after its end** (from before the round, not K17): does an old "End of a timer" post at launch? The boot receiver reschedules stored entries whose moment has passed.
7. **Any end left in the shade:** check that it stays there and that its sound is not cut (letter c2).

### Requirements without a test; gaps of the trace
- FIELD-44 (REQUIREMENTS.md line 92: "The phone also alerts when the application is in the background or the phone is locked.") is named and proven on the fake by the new tests. On the phone it is proven only by the device run above.
- `gate.py M5` lists CHK-32 as not proven. That is not this round.
- I did not re-read section 4 of requirements-trace.md for this round. Its scope is the alert of the timer only.

### What I did not review
- Anything on a device or in an emulator, and the sound itself.
- The 7956 tests other than those of the notifications and the wiring, beyond their passing.
- The implementer's own fault runs, which I did not re-run.

### Questions for Arnaud
None.
