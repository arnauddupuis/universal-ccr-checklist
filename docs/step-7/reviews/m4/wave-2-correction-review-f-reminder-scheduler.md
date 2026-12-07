## Review of the correction round of M4 wave 2, task F (the cell reminder scheduler)

**Verdict: merge.** All eight corrections are closed, and nothing has to be corrected before the merge. Two points should be corrected later (S1, S2).

### 1. What I reviewed
- **Commit:** d2eaca7 on branch worktree-wf_44d224c3-b5c-3.
- **Checkout:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w2-f-code. `git rev-parse --show-toplevel` gives that path, and HEAD is d2eaca75694a24973149d3b6f7a1fb13eba1f15b.
- **Diff:** the corrections are ce80116..d2eaca7; the whole task is 069a647..d2eaca7.
- **Read:**
  - the two first reviews and the correction report;
  - COMMON and F of tools/workflows/m4-wave-2-corrections.js;
  - D40 (l), D43 (w)(x)(y)(ab), D45;
  - the adapter's `show` and `schedule`;
  - the plugin's `cancelNotification` (flutter_local_notifications 23.0.4, FlutterLocalNotificationsPlugin.java L2013-2025);
  - the layer's `rememberCellNotification`, which keeps the same id for the same cell, level and day.

### 2. Checks
- **`tools/check.sh` in my checkout: exit 0.**
  - Unit tests: `01:28 +2679 ~1: All tests passed!`
  - Coverage: `coverage: 7973 of 8150 lines = 97.83%`
  - Last lines: `00:29 +4: All tests passed!` / `PASS`
  - Log: /tmp/claude-1000/s/825097398976/scratchpad/rc-m4w2-f/check.out
- **`git status --short`:** empty before and empty after.
- **`python3 -I tools/gate.py M4`:** `M4: 32 requirements, 12 not proven`, exit 1. The 12 are the same as before (PLAT-21, -30, -31, CELL-05b, -06, -07b, -11c, CHK-01d, -01e, -01f, -17, -18), and none is F's.
- **Scope:** the diff from 069a647 touches only lib/reminders (3 files), test/reminders (5), docs/step-7/cell-reminders.md and test/platform/notifications/notifications_test.dart.
  - The merges of main bring nothing that differs from main.
  - No string literal that a diver reads was added. There is no `releaseUnit`, `leftToThePhone` or `LeaveToThePhone` left in lib, test or the document.
- **Not run (device, for the device-tester, wave 4):**
  - a passed reminder after a force-stop or a reboot, on API 34 and the newest version (cell-reminders.md section 4);
  - the two sequences of D45 (p);
  - the gate's "pending after start and after restart".

### 3. The corrections

**1. D45 (m), shown at once when the phone still lists it: closed.**
- The product probe, rerun whole: `CASES 1680 FAILURES 130`. Output: /tmp/claude-1000/s/825097398976/scratchpad/rc-m4w2-f/product.out
  - plain: 0.
  - deadAlarm: 0 (was 4).
  - revokeAfterFire: 0 (was 2).
  - firedWhileRevoked: 110, of which 90 are "recorded shown, never shown" and 20 are "lost".
  - grantLater: 20, "displayed again (was shown)".
- I classified the 130 one by one with a script: 0 are unexplained.
  - Every firedWhileRevoked failure concerns a row that was scheduled, listed and past before the alarm rang while the permission was off. That is sequence 2 of D45 (p).
  - Every grantLater failure concerns a row that was scheduled, unlisted and past. That is the third mode, described in section 6.5.
- Sequence 1 of D45 (p) still exists, as section 6.5 says. My probe S5 (fire, withdraw, pass, grant, pass) prints displays `{1: 1, 2: 1}`.
- **Faults:**
  - "Tc listed gives nothing" fails 4 tests.
  - "ScheduleAgain past moment, not shown" fails 2 tests.
- **What the correction could break:**
  - **The alarm rings between `pending()` and the cancel inside `show()`.** My probe R fires the phone inside `show`: one entry in the shade, 2 displays, the row "shown". On Android, `show()` calls `_plugin.cancel` (alarm cancelled, notification removed, entry removed) and then posts again under the same id. So the diver gets one notification and possibly two sounds. The document says this.
  - **Shown at 08:59:** no. Probe T, at 08:59 of the day, gives `scheduled: 1`, no display. `ScheduleAgain` shows only on `momentPassed` from the adapter, which compares `!moment.isAfter(now)`.
  - **Shown on or after the limit day:** no. Probe L, at 09:05 on the limit day with the alarm listed: nothing shown, `cancelled: 1`, rows retired. At 23:59 the day before the limit, it is shown once, which is right.
  - **"Shown" after "not allowed":** no. Probe N7 takes the permission away after `isPermitted`: the row is forgotten and nothing is recorded. The next pass sweeps the key and shows once. Fault N10 ("record shown whatever the outcome") fails 1 test.
  - **Still left to the phone:** only the rows of a pass that cannot build the cell types file, where no day is known. This is stated in section 2 and proven by cell_reminder_plan_test.dart L453 (`['mark 5', 'cancel 77 pending']`; row 6 is left as it is).

**2. D45 (n), the phone fails after `remember`: closed.**
- F1 and F2 rerun verbatim. Both print `shownAtOnce: 1, markedShown: 0 … displays 1 rows [c1 LV21 2024-11-01 shown]`.
- I made an error in every branch (ScheduleNew/schedule, ScheduleNew/passed/show, ShowNow M0, ShowNow listed, ScheduleAgain/schedule, ScheduleAgain/passed/show), then let the phone fire and ran two more passes. **No row was ever recorded "shown" without a display.**
- In the three branches where an alarm already existed (listed, ScheduleAgain ×2), the alarm that rang before the next pass plus the pass's own show gives 2 displays. That cost is stated in section 3 and in point 10 (see S2).
- **Faults:**
  - "onThePhone does not forget" fails 3 tests.
  - **"onThePhone forgets every level of the cell" (my fault N7) fails no test** (R1).

**3. D45 (o), deletion through the scheduler: closed.**
- F3, adapted (refused `deleteUnit` after the pass at 09:05), prints `displays 1 shade [1] rows [... shown]`.
- My probes:
  - **D1, a refused deletion:** the exception is the identical object, the phone gets no call, and the rows, shade and pending list are unchanged.
  - **D2, a deletion kept** through the real `db.deleteUnit` with `followChanges` attached: rows, pending list and shade are all empty, and `onError` is never called.
  - **D3, deleteCell of a cell with a reminder in the shade:** the shade is emptied and the other cell's pending reminder stays.
  - **D4, a pass queued inside a deletion that throws:** the order is `delete start, delete throws, pass done`, and the reminder stays scheduled.
- **Faults, each fails tests:**

| Fault | Tests that fail |
|---|---|
| cancel before the deletion | 2 |
| cancel also when refused | 1 |
| deleteCell outside the lock | 4 |
| keys read after the deletion | 1 |
| M16b (shown rows not cancelled) | 2 |

**4. D45 (p): closed, in the document only.** No code line states D43 (x) wrongly: `fired()` requires the permission, and fault M1 is caught. Section 6.5 matches what the probe shows (see 1).

**5. D45 (r): closed.**
- M2 and M23 now fail 1 test each.
- The Ta test of two rows exists.
- The R2 crash window is written in section 3.
- The shipped test compares the three named levels and has the Q2 comment. It now uses `containsAllInOrder` for pending and shade, which accepts LV8 and is acceptable.

**6. Review S2 (conditional import): closed.**
- The reviewer's line, put in lib/zz_probe.dart, fails the test: `Actual: ['lib/zz_probe.dart', 'lib/platform/notifications/plugin_notifications.dart']`. The two-line form fails it too.
- The old regex (my fault N9) fails 1 test.

**7. D45 (q): closed.** The six tests now carry `onceEach`, which reads 'CHK-46 (the part "once per cell and per limit"; the month is proven by the shipped test)'. The sentence it qualifies is REQUIREMENTS.md L179, "The notification is sent once per cell and per limit, when the month before the limit starts." CHK-19 and CELL-24 are unchanged, and the gate line is unchanged.

**8. Nothing that was right moved: closed.**
- **mutate.py:** M1 to M28 all fail tests, except M16, whose pattern is gone and is replaced by M16b. My 10 faults in the changed lines (N1 to N10) fail tests, except N7.
- **Days:** expected_days.py → `comparisons: 953, differences: 0`, and expected.json is byte-identical to the first check's.
  - probe_out.json differs from the first check's only in the report's `toString` (`leftToThePhone` removed), so no walk changed.
- **faults.sh:** all 13 faults fail at least one test. Log: /tmp/claude-1000/s/825097398976/scratchpad/rc-m4w2-f/days/faults.log

**Document (sections 2, 3, 4, 5, 6.1, 6.5) and the report's API:** both checked sentence by sentence against the code.
- The API section matches the signatures: the constructor, `run`, `askPermissionAndRun`, `deleteUnit`, `deleteCell`, `followChanges(Stream, {required onError})`, the export of the facts file, and the facts API.
- One sentence of section 3 is wrong (S1).

### 4. Findings

**Must be corrected before the merge:** none.

**Should be corrected, can come later** (a small pass on cell-reminders.md, or wave 4):

- **S1. After a phone error, the reminder of a moved day is lost, and section 3 says the opposite.**
  - Where: cell-reminders.md L98: "The next pass then finds nothing remembered and schedules the reminder, or shows it at once, as for a cell never seen."
  - **Proved by my probe:**
    1. Day 11-01 shown.
    2. The installation date is corrected, which moves the day to 11-10, scheduled.
    3. On 11-05 a new phone's `schedule()` throws in `ScheduleAgain`, and the row is forgotten.
    4. The pass on 11-10 at 12:00 prints `shownAtOnce: 0, markedShown: 0, shown 0, rows [c1 LV21 2024-11-01 shown]`.
    5. The control run without the error shows it once.
  - **Why:** with the row gone, D43 (y) applies, because something was shown for that limit. The same holds for an error in the ShowNow of "Tc, listed" or of ScheduleAgain/passed when an earlier day was shown.
  - **How it compares:** this is no worse than before the round (then it was recorded "shown, never shown"), and it does not contradict the letter of D45 (n). But D40 (l) says the moved day "is a new notification if the new day is not past", and it was not past.
  - **Correction:** at least, write this case in section 3 beside the two crash windows. Better, the main session decides whether a pass that loses a row to a phone error should keep it in a way D43 (y) can tell apart; the schema cannot change, so this needs a decision.
- **S2. The double display after an error of `schedule()` in ScheduleAgain is not "a window of a few awaits".**
  - Where: cell_reminders.dart L308-321 (`onThePhone`); document point 10 and section 3.
  - **What happens:** the old alarm stays set with no row until the next opening of the application, which can be weeks later. If it rings first, the next pass shows the reminder again (my branches ScheduleAgain/schedule and ScheduleAgain/passed/show: displays `{1: 1, 2: 1}`).
  - **Correction:** in `onThePhone`, before forgetting, try `_notifications.cancel(NotificationKey(id))` and ignore its own error. A double then needs two failures. Or the document says the window lasts until the next pass.

**Remarks:**
- **R1.** No test pins the `levelKey:` argument of the forget in `onThePhone`. My fault N7 (forget every level of the cell) passes every test. With it, an error on one level forgets the scheduled rows of the other levels, whose alarms can then ring and be shown again. Add a test with two levels of one cell.
- **R2.** Section 4 calls the remaining race "of milliseconds". It is the time from `pending()` to the cancel inside `show()` of the same pass, while an inexact alarm that is already overdue can ring at any moment. It is still short; the wording could say so.
- **R3.** The new import regex is anchored at the start of a line (`^\s*(?:import|export)`). A directive placed after other code on the same line is no longer seen. `dart format` makes that impossible in lib, so it is harmless.
- **R4.** The "kept" deleteCell test plays the deletion with a function that returns, because this branch's layer has no deleteCell. The real composition with E's `deleteCell` is untested until the branches meet (wave 4 wiring test).

### 5. Requirements without a test, and trace gaps
- None new: the gate line is unchanged.
- Whether CHK-19 and CELL-24 are proven by both a screen test and the scheduler test (D45 (q)) is for the gate review of wave 3 and 4.
- I did not read section 4 of requirements-trace.md.

### 6. What I did not review
- Device behaviour.
- E's and D's branches.
- The days and levels against the content sheets, beyond rerunning the domain check's probe and faults.

### 7. Questions for Arnaud
None.

**Scratch:** /tmp/claude-1000/s/825097398976/scratchpad/rc-m4w2-f holds product.out, mutate.out, mutate2.py, zz_rc_probe_test.dart, zz_rc_moved_test.dart and days/. The project copy is deleted.

Verdict: merge
