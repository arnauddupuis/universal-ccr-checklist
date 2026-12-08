## Review of task J (M4 wave 4): the wiring, the deletions and the touch route

**What I reviewed.** Commit 44a1086 (task J merged with main b1869aa), in the detached checkout /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-j-wiring. `git rev-parse --show-toplevel` gave that checkout and `git rev-parse HEAD` gave 44a1086e585f8772cdcf793dba061ad44449ce83. The diff is `git diff b1869aa 44a1086` (33 files). My lens is the wiring, the deletions and the touch route.

### Checks
- **`bash tools/check.sh`, the first full run on J together with main:** exit 0.
  - Unit and widget tests: `04:36 +4091 ~1: All tests passed!`
  - Integration tests on Linux (cell_notification, disclaimer, durable_saving): `02:24 +4: All tests passed!`, then `PASS`.
  - The log is at /tmp/claude-1000/s/999080772659/scratchpad/rv-j-wiring/check.log
- **`git status --short`:** empty before the run and empty after it.
- **`python3 -I tools/gate.py M4`:** `M4: 32 requirements, 2 not proven` (PLAT-30, PLAT-31: NOT PROVEN). Task J's tests do not name them; the reviewer of the gate test should say whether they belong to J.
- **Not run:** the device phases of the gate test. They go to the device-tester.

### Point by point
**1. One scheduler — holds.**
- `CellReminderScheduler` is built in one place only: `late final Future _scheduler` in `cell_reminders_wiring.dart:86`, built once by `startApplication`.
- The same object is handed over as both `deletions:` and `reminders:` (start_up.dart).
- Passes and deletions share the scheduler's `_exclusive` lock.
- No `BuildContext` is captured: the texts come from a closure on `_shown`.
- When the data cannot be opened:
  - a deletion throws `ApplicationDataException`, as the repository does;
  - a pass logs nothing more;
  - `askPermission` still asks the phone, and the status stays `unknown` (my probe P5).
- After `stop()`, no pass runs (probe P6), but `stop()` does not prove that it waits (fault F18 below).

**2. When a pass runs — holds, except two sequences that lose a change.**
- What holds, by the existing tests and my probes:
  - no pass before the settings are loaded, and none on a resume before they are loaded;
  - one pass at start;
  - a pass on a change of language, chosen or the phone's, in that language;
  - no pass on theme, text size or brightness (probe RP1);
  - the phone changes its language during the load: one pass, in the new language (RP2);
  - a resume and a language change at once: the runs are `[en, en, fr]` and the last is French (RP3);
  - a cell added, removed, archived or unarchived brings a pass; a write of the diver settings does not (P3, P4);
  - a storm of six writes, then six removals, ends with the last state on the phone (P3).
- **Change LOST, P1.** A cell is written while the first pass runs, after its reads. That pass ends and nothing follows the change: the row stays null and only 1 notification is scheduled. The cause is that `_follow()` subscribes to `database.changes()` only after the first pass has ended.
- **Change LOST, P2.** The first pass fails (a phone error, once). Log: `[…, A pass of the cell reminders failed]`. A later write brings no pass and the row stays null. The cause is that `await _follow()` sits inside the `try`, after `scheduler.run()`, so a pass that throws never starts the following.
  - This repeats for every pass while `CurrentCellTypes.asTheyApplyNow()` throws: the scheduler throws at the end of each such pass.
  - Until the next start, the next return to the foreground or the next change of language, a removed cell keeps its reminder on the phone.
  - This contradicts cell-reminders.md §5: "followed again after the next pass".

**3. The deletions — hold.**
- The fallback in production (F1) and a second wiring for the deletions (F2) both fail `the screens get the deletions and the reminders of the start-up…`.
- Cancel only once the deletion is kept: a refused deletion cancels nothing (test at line 556).
- An error of the phone after the deletion is kept is logged once as a warning and the call returns normally (F6, F20 caught).
- D45 (a): its count of 4 is asserted only in the widget test (`test/ui/disclaimer/disclaimer_test.dart:582`), which now runs on `NoCellReminders`. A start through `startApplication` with a failing store is not counted by any test. This is a remark: I saw no extra log line at start.

**4. The permission, read as task K will use it.**
- `status` is a `ValueNotifier` with value equality, so a listener is told only when the status changes. The wiring test asserts `told == [waiting, permitted]`.
- `wantsPermission` is `notPermitted && waiting > 0`.
- `askPermission` asks the phone, then runs a pass (F7 caught).
- `openSystemSettings` opens the settings; what the diver changes there is read by the pass of the next return to the foreground.
- What K cannot build without changing the interface or the frame, and what is ambiguous:
  - **(a) "Not now until the next start"** (D59 (f)) has no home. The State of a unit screen dies on back, so the dismissal has to live in the frame for the whole process. That needs a member of `CellReminders` (with `NoCellReminders` and `FakeCellReminders`) or a provider added in lib/app.dart.
  - **(b) A refusal looks the same as "never asked".** After a refusal the status stays `notPermitted, waiting>0`, so `wantsPermission` holds again and the sentence and "Allow" come back. On Android 13 and later a refused dialog may not open again, so "Allow" would do nothing. `askPermission()` returns void, so K has to compare the status before and after the call. The doc comments do not say this.
  - **(c) `askPermission` is not de-duplicated.** Two taps ask the phone twice; K must disable the button while a call runs.

**5. The touch — holds on all the real screens I probed.**
- Covered by the implementers' 12 tests: on top of home, of settings, of another unit, of a form with typed text (no leave question), of a creation form, and of the level dialog whose save fails after the touch (D58 (d)); a gone unit; a touch during the disclaimer; the launch touch after the first frame; two touches in a row.
- My probes:
  - the same unit deeper in the stack is pushed again on top (2 UnitScreens, no exception), and back returns to settings (TP1);
  - an archived unit opens its screen with `archivedNotice` (TP2);
  - two touches while the disclaimer is shown give a stack of 5 then 6 after "Accept" (TP3);
  - a touch while the "leave?" question of a form is open pushes the unit; after back the question is still there, the text is kept and nothing is saved (TP4).
- A touch whose text is not `unit/<id>` is dropped (F19 caught).

**6. Tomorrow's tasks.** See the section "For task K and for tomorrow's tasks".

### Faults (20, all mine, made in a scratch copy, now deleted)
Caught:
- F1, the fallback deletions handed over in production;
- F2, a second wiring for the deletions;
- F3, a scheduler built for each call: the test at line 455 (one lock) fails;
- F4, the data never followed: 5 tests fail;
- F5, `deleteCell` bypasses the scheduler: 4 tests fail;
- F6, `runDeletion` rethrows after the deletion is kept;
- F7, `askPermission` runs no pass;
- F8, the status always permitted;
- F10, no pass on resume;
- F12, the runner does not wait for the settings: 4 tests fail;
- F14, another unit on top is replaced with `pushReplacement`: 5 tests fail;
- F15, the texts always in English;
- F16, a data failure logged as a pass failure;
- F17, the runner under the gate;
- F19, touches of other kinds given as unit 0;
- F20, a cell deletion logged with the unit's sentence.

Survived:
- **F18: `stop()` does not wait for the passes in progress.** No test fails. The integration tests rely on that wait before they close the data.
- F11: a pass on every `didChangeDependencies`, without comparing the locales. Harmless: a change of theme does not call it, so the guard is unproven but unused.
- F9: `wantsPermission` as `waiting > 0` alone. Equivalent today: the scheduler reports `waiting` 0 while it is permitted.
- F13: the top route compared by its arguments only. Harmless: no other route carries a `UnitRoute`.

The implementers' own faults (their report) cover the touch route; I did not run them again.

### Must be corrected before the merge
None.

### Should be corrected, can come later
1. **The lost changes P1 and P2.**
   - Correction: start `_follow()` before `scheduler.run()`, or in a `finally` of `_pass` (cell_reminders_wiring.dart, `_pass` and `_follow`).
   - Tests: a write held during the first pass, and a first pass that fails, each followed by a pass.
   - Correct cell-reminders.md §5, which says the following starts "after its first pass that ends".
   - When: task K or Thursday's correction round. It is one line, and the integration test of the gate sees no change.
   - Why not a merge blocker: P1 needs a write within the few milliseconds of the first pass. P2 needs a failure of the phone or of the cell types file. Both are repaired at the next start or the next return to the foreground.
2. **F18:** add a test that `stop()` waits for a held pass (Thursday).
3. **The interface gaps 4 (a) to (c):** K should decide where "Not now" lives (the frame, not a screen) and document refusal and double taps in `CellReminders` (task K).
4. **A stale doc comment** in `lib/ui/common/diver_deletions.dart`: it still says "Today the implementation calls the repository… Wave 4 gives in its place" (Thursday).

### Remarks
- `openUnitFromNotification` reads the top route with a no-op `popUntil`. It works, but it relies on how Navigator behaves inside; a `NavigatorObserver` would be cleaner.
- `_scheduler` caches a failure to open, like `DatabaseApplicationData.open()` does, so a failed open is final for the process. That is consistent with the data.
- `startApplication` gives the scheduler no clock, so it uses `DateTime.now`; the database gets `databaseClock`.

### For task K and for tomorrow's tasks
- **The touches are owned by `StartedCellReminders`.**
  - `Notifications.touches` is single-subscription, and the wiring listens to it, only from its first pass whose data opened.
  - It drops every touch whose text is not `unit/<id>`.
  - A second kind of notification (timer alerts) cannot listen to it (StateError) and gets none of its touches today.
  - Recommendation: one touch dispatcher in the start-up that routes by the prefix of `opens`, and listens from the start, not from the first pass.
- **One `Notifications` instance for the process.** `notifications ?? notificationsOfThisPlatform()` is evaluated inline inside `startApplication`. A second user must share that one instance: two `PluginNotifications` would each `initialize` the plugin, and the launch touch would be read twice. Hoist it into a local.
- **Keys of other kinds** must be in `NotificationKey.othersMinimum` and above. The sweep of a pass never touches that range (cell_reminder_plan.dart:335-339); a key below it with no row is cancelled by the next pass.
- **The permission status counts only the cell reminders.** Timer alerts need their own way to say they wait for the permission. `askPermission()` runs a cell-reminders pass after asking.
- **A run screen:** add its provider in lib/app.dart the way `reminders`/`CellReminders` are added (optional parameter plus a fallback for the widget tests). The runner is `MaterialApp.builder`, above the gate.
  - A touch pushes the unit ON TOP of any route, so also on top of a run in progress. The run-screen task should check that this is acceptable on a run (D59 (e) says "on top of what is shown").
- **Do not copy:**
  - following the data only after a pass that succeeded (P2);
  - reading the top route with a no-op `popUntil`;
  - `unitsTouched` handing its unheard touches to the first listener only: one listener per process.

### What I did not review
The integration test of the gate, the wall fixtures, the notification interface and plugin, the documents in detail, the texts and the days (the other reviewer and the domain-checker). I also did not review the device phases or the content changes that main gained.

### Questions for Arnaud
None.

**Verdict: merge**
