## Review of M4 wave 2, task F: the cell reminder scheduler

## 1. What I reviewed
- **Commit:** ce80116 (5 commits on top of main 018d102).
- **Checkout:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w2-f-code, detached.
- **Files read:**
  - the whole diff;
  - D40 to D43 in decisions.md;
  - the map of task F (section 2);
  - the author's report;
  - the device probe of the restart;
  - the source of flutter_local_notifications 23.0.4 in the pub cache;
  - AlarmManager.java of android-36;
  - the layer's cell notification methods;
  - the adapter and the fake;
  - the merge of F with E's branch (d52f3a5), done in memory with `git merge-tree`: it has no conflict.

## 2. Checks
- **`tools/check.sh` in the checkout:** exit 0.
  - Last lines: `00:55 +4: All tests passed!` / `PASS`.
  - Unit tests: `02:03 +2666 ~1: All tests passed!`.
  - Log: /tmp/claude-1000/s/255942815893/scratchpad/rv-m4w2-f-code/check.log
- **`git status --short`:** empty before and empty after.
- **`python3 -I tools/gate.py M4`:** `M4: 32 requirements, 12 not proven`.
  - F's tests name CHK-19, CHK-43, CHK-45, CHK-46 and CELL-24. That matches map section 2 with D41 (m) and D43 (af).
  - The 12 not proven are none of F's: PLAT-21, PLAT-30, PLAT-31, CELL-05b, CELL-06, CELL-07b, CELL-11c, CHK-01d, CHK-01e, CHK-01f, CHK-17, CHK-18.
- **Scope of the diff:** it touches only lib/reminders/**, test/reminders/**, docs/step-7/cell-reminders.md and notifications_test.dart.
  - Nothing under lib/l10n, lib/navigation or lib/ui.
  - No word that a diver reads: the only literals are `cell-age`, `unit/`, an ArgumentError message and toString.
- **Probes**, all in /tmp/claude-1000/s/255942815893/scratchpad/rv-m4w2-f-code/probes/. To run the two test probes, copy them into `test/reminders/` of a copy of the project that has had `flutter pub get` and its generated files, then run `flutter test test/reminders/<file>`.
  - `zz_review_product_test.dart` drives the real scheduler, on a real database with FakeNotifications, over 1680 cases. The product is:
    - today: Ta, d 08:00, d 12:00, Tc, Td;
    - the row of day d × a row of another day e (none, scheduled and listed, scheduled and not listed, shown);
    - e at d-20 or d+10;
    - the permission;
    - whether the phone fires before the first pass;
    - 5 modes: plain, grantLater, revokeAfterFire, firedWhileRevoked, deadAlarm.

    It runs pass, fire, pass, fire, pass, and checks five invariants: no second display, nothing shown after "shown", no alarm without the permission, no "shown" for what was never displayed, no lost reminder, plus a fixpoint.
    - **Mode plain: 0 failures.** The planner is consistent where its premises hold.
    - Failures appear only in the other modes (output in `product.out`): grantLater 20, revokeAfterFire 2, firedWhileRevoked 110, deadAlarm 4.
  - `zz_review_faults_test.dart` holds probes F1, F2 and F3. **All three fail on ce80116**: each one shows a defect.
  - `mutate.py`: run `python3 -I mutate.py <copy of the project> <flutter path> [M1 ...]`. It makes 28 one-line faults and runs test/reminders and test/platform/notifications for each. Output in `mutate.out`.
    - 26 faults are caught.
    - **2 pass every test:** M2 and M23 (see S3 and R3).
- **Not run:**
  - **Device tests (for the device-tester, wave 4):** whether a stored entry whose moment has passed is shown at the first launch after a force-stop on Android 14 (API 34, the minSdk), on Android 15, and after a restore from backup.
  - The M4 gate's "pending after start and after restart".

## 3. Findings

### Must be corrected before the merge

**M1. "Tc, M1, still listed" is left to the phone. This contradicts D40 (l) and can lose the reminder.**
- **Where:** cell_reminder_plan.dart L469-473; cell-reminders.md section 2 row "Tc M1 still listed", section 4 and section 6.1.
- **The departure:**
  - D40 (l) says: "When … the application is opened while the time before has already started and the limit is not reached, and nothing was shown for it, the notification is shown at once."
  - The author marks this row "taken here", but a decision fixes it.
- **The plugin claims of section 4: each one holds.** I read them myself:
  - pendingNotificationRequests L1775-1789;
  - ScheduledNotificationReceiver L56-63, then scheduleNextNotification L258-274 with removeNotificationFromCache at L268;
  - cancelNotification L2013-2025;
  - rescheduleNotifications L239-256, then zonedScheduleNotification L667-690 with no comparison with now, then setupAlarm L808, setupAllowWhileIdleAlarm L837-852;
  - initialize L1894-1913 sets no alarm;
  - the boot receiver's actions L13-21;
  - AlarmManager.java L421-422 ("If the stated trigger time is in the past, the alarm will be triggered immediately") and L1194.
- **The conclusion drawn from them does not follow.** The row relies on something setting the alarm again for an entry that is stored but has no alarm:
  - After a force-stop, the probe saw the alarm come back at launch on Android 16 only. Its own reading of why ("BOOT_COMPLETED delivered at launch") is "not proven" by the log.
  - For API 34 and 35 (minSdk 34, REQUIREMENTS.md L31) nothing is known.
  - After a restore from backup, nothing re-arms the entry until a reboot. The manifest has no `allowBackup`.
- **Consequence, proved on the fake (mode deadAlarm, 4 cases):** "lost (nothing displayed)". The report says `leftToThePhone: 1` at every pass until the limit, then Td retires the row.
- **Your question on the first launch after a force-stop, with the moment passed:**
  - If the launch re-arms the alarm, the phone shows it once. The pass sees it either as listed (LeaveToThePhone, then MarkShown at the next pass) or as gone (MarkShown). The pass and the phone cannot both show it.
  - If the launch does not re-arm it, neither shows it.
- **Correction:** go back to D40 (l): show it at once under the same key (`ShowNow`).
  - `remember` returns the same row id.
  - PluginNotifications.show cancels the stored entry and its alarm first (plugin_notifications.dart L196-201).
  - The only remaining double is a race of milliseconds between `pending()` and that cancel, and it replaces the notification under the same id.
  - If the main session prefers the author's side, D40 (l) must be amended by a decision, and the device test must cover API 34.

**M2. An error after `remember` makes the next pass record "shown" for a reminder never shown.**
- **Where:** cell_reminders.dart L278-291 and L335-354.
- **Proved by probes F1 and F2:**
  - F1: `show` throws once. The next pass reports `markedShown: 1`, displays 0, row `shown`.
  - F2: `schedule` throws at 08:00 on the day. The next pass at 12:00 gives the same result.
- **Section 3 is wrong for this case.** It says "a crash after `remember` leaves a scheduled row with no alarm (scheduled again by the next pass)". That holds only while the moment is still to come. Otherwise D43 (x) reads the row as fired.
- **Correction:** in ScheduleNew and ShowNow, catch an error of `schedule` or `show`, call `forgetScheduledCellNotifications(cell, levelKey)`, then rethrow. Also correct section 3. A true crash in that window stays as documented.

**M3. `releaseUnit` followed by a refused or never-called `deleteUnit` loses a reminder and records it "shown".**
- **Where:** cell_reminders.dart L161-168; section 5 of the document.
- **Why it happens:** `releaseUnit` cancels the keys but leaves the rows `scheduled`. A deletion can be refused: a checklist in progress (D42 (a)), recorded checklists (D40 (d)). The next pass then reads the row as fired.
- **Proved by probe F3:** at d 09:05 the row is listed (left to the phone), then `releaseUnit`, then no deletion. The next pass reports `markedShown: 1`, shade empty, row `shown`.
- **Correction, one of:**
  - (a) `releaseUnit` also forgets the scheduled rows of the unit's cells. The next pass then reschedules them, or shows them at once.
  - (b) Better: `deleteUnit(unitId, Future<void> Function() delete)` under the lock. It reads the keys, runs `delete`, and cancels only once the deletion is kept.

  E's units_repository leaves that cancel to "the caller". The wiring in wave 3 or 4 must go through this method.

### Should be corrected, can come later

**S1. D43 (x)'s premise cannot hold, and section 6.5 states only one of its two failures.** The premise is "(x) rests on (w)… an alarm that fired did so while the permission was on". The diver can withdraw the permission after the alarm was set.
- **revokeAfterFire (2 cases):** the reminder was shown, then the permission was withdrawn, then granted again. It is shown twice. Section 6.5 says this.
- **firedWhileRevoked (110 cases):** the alarm fired while the permission was off, so Android posted nothing. The permission is granted before the next pass, which then records "shown" for something never shown. The reminder is lost. The document does not say this.
- **grantLater (20 cases):** a passed row that is no longer listed, seen without the permission, is forgotten. It is displayed after the grant, although D43 (x) presumes it was shown. This is the same ambiguity.
- **Judgement:** applying (x) "only while permitted" is the right side when the alarm fired while not permitted, and the wrong side in the other cases. No choice is right in every case without reading the shade. The plugin has `getActiveNotifications` (FlutterLocalNotificationsPlugin.java L1791).
- **Correction:** the main session restates D43 (x) and (w) (permission withdrawn). Section 6.5 documents both directions. Wave 4 or M5 can consider the active notifications.

**S2. The imports test (notifications_test.dart L1102-) misses a conditional import.**
- **Proved:** a file in lib/ holding `import 'dart:core' if (dart.library.io) 'package:timezone/timezone.dart';` passes the test.
- A real `export` file is caught (proved).
- **Correction:** match `package:(…)/` anywhere in an import or export directive, not only right after the keyword.

**S3. "Two scheduled rows of one level" in Ta is untested.**
- **Proved by fault M2:** `sameDay.isNotEmpty && scheduled.length == 1` changed to `sameDay.isNotEmpty` passes every test. With it, the other row's alarm stays set.
- **Correction:** add a planner test of Ta with rows for d and for e.

**S4. The document's table cites the wrong decision.** The row "Tc M1 still listed" is fixed by D40 (l), not "taken here" (see M1).

**S5. The report's API example is wrong.**
- It reads `s.followChanges(database.changes, (e, st) => log(e, st))`. The real signature is `followChanges(Stream, {required onError})`, `changes` is a method, and logging `e` and `st` breaks D7.
- Section 5 of the document is right. This is in the author's report only.

**S6. For wave 4:**
- one scheduler per process, since two objects make overlapping passes;
- `texts` must not capture a `BuildContext`;
- deleting a unit must go through M3 (b);
- no test composes the scheduler with the real `CurrentCellTypes`, including an edit set aside (D41 (d)). A wiring test is needed;
- M11 must handle imported "scheduled" rows. This is noted in section 5.

### Remarks
- **R1.** Every pass cancels again every key of every shown row of removed cells and archived units, forever. Each cancel writes the plugin's shared preferences once (removeNotificationFromCache). It is cheap today and grows with every cell change.
- **R2.** A crash between CancelKey and ForgetScheduled, followed by a pass after the old row's moment, records the old day as "shown". That suppresses the ShowNow of a moved day that is already past (D43 (y)). This is from reading the code only; the window is two awaits. Section 3 should list it next to the window it already lists.
- **R3.** Fault M23 passes every test: texts asked at every reminder. "Asked once per pass" (section 3.4) is not tested. It is harmless.
- **R4.** When the cell types file cannot be built, the pass throws after its steps, so the report (`wantsPermission`) is lost for that pass.
- **R5.** The author's 8 decisions:
  - 2, 3, 4, 6, 7 and 8 are on the side that never notifies twice and never records "shown" for what was not shown. The product probe in mode plain found no violation.
  - 1 is M1. 5 is S1.

**Correct as built:**
- The order of a pass: MarkShown, cancel, forget, again, new. Fault M10 is caught by 21 tests.
- Not permitted: no alarm is set. Fault M26 is caught.
- The upper range is never touched. Fault M19 is caught.
- No loop on the scheduler's own writes. Fault M11 is caught.
- A burst of changes shares one queued pass. Fault M24 is caught.
- The channel `cell-age` with the default importance (D41 (j)), the 09:00 time (D40 (l)), the zone read at each scheduling (adapter, D41 (k)), the payload `unit/<id>` (D43 (ae)).
- Archived, brought back, removed, put back, deleted with and without releaseUnit: each is tested on a real database and behaves as the table says.

## 4. Requirements without a test, and trace gaps
- Gate line: `M4: 32 requirements, 12 not proven`. None of the 12 is task F's.
- Whether the named tests prove their sentences (CHK-19, CHK-43, CHK-45, CHK-46, CELL-24) is for the domain-checker.
- I did not read section 4 of requirements-trace.md.

## 5. What I did not review
- The days and levels against REQUIREMENTS.md and the shipped cell types file. That is the domain-checker's.
- Any device behaviour.
- Android's behaviour for `notify` without the permission, which I did not read.
- E's and D's branches, beyond the merge check and E's note on deletion.

## 6. Questions for Arnaud
None.

Verdict: do not merge yet (M1 departs from D40 (l) and can lose a reminder; M2 and M3 record "shown" for reminders never shown, proved by probes F1 to F3)
