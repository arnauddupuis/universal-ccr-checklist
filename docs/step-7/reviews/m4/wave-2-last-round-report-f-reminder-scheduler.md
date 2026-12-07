## Task F, last small round (D48 (f), (g)): report

All five corrections are done, in one commit. `tools/check.sh` exits 0 on that commit, and the tree is clean.

### Checks
- **Worktree:** `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_44d224c3-b5c-3`, branch `worktree-wf_44d224c3-b5c-3`.
  - Before any change, `git rev-parse --show-toplevel` gave the worktree path, and `git merge-base --is-ancestor main HEAD` exited 0.
  - **Commits:** I started from `b1dc117` and ended on `23a0e53` ("Task F, last small round (D48 (f), (g)): …"). New commit only: no amend, no merge, no push.
  - `git status --short` after the commit: empty.
- **`tools/check.sh` on `23a0e53`:** exit 0. Log: /tmp/claude-1000/s/255942815893/scratchpad/m4w2-f/check4.log
  - Unit tests: `00:32 +2745 ~1: All tests passed!`
  - Coverage: `coverage: 8073 of 8251 lines = 97.84% (minimum 85%), 85 files under lib/, 8 excluded`
  - Linux integration tests: `00:31 +4: All tests passed!`, then `PASS`, `exit 0`.
- **`python3 -I tools/gate.py M4`:** `M4: 32 requirements, 12 not proven`, exit 1.
  - The 12 are the same as in the review: PLAT-21, PLAT-30, PLAT-31, CELL-05b, CELL-06, CELL-07b, CELL-11c, CHK-01d, CHK-01e, CHK-01f, CHK-17, CHK-18. None is F's.
  - The new tests name no requirement: they prove decisions D48 (f) and (g), not a sentence of REQUIREMENTS.md.

**Files changed:**
- `lib/reminders/cell_reminders.dart`
- `test/reminders/support.dart`: a new fixture phone, `CountingNotifications`. It counts each display of a key, by the alarm or by a show, and can make chosen calls throw.
- `test/reminders/cell_reminders_test.dart`
- `docs/step-7/cell-reminders.md`

**Faults:** the faults ran in a copy of the project in my scratch folder, which is deleted. Script: /tmp/claude-1000/s/255942815893/scratchpad/m4w2-f/faults_d48.py. Output: /tmp/claude-1000/s/255942815893/scratchpad/m4w2-f/faults_d48.out

### 1. Cancel the number before forgetting the row (D48 (f), REVIEW S2): done, `23a0e53`
- **Code:** `onThePhone(id, facts, call)` now takes the number of the row. When `call` throws, it does three things in order:
  1. It tries `_notifications.cancel(NotificationKey(id))` and ignores any error of that cancel.
  2. It forgets the scheduled rows of that cell and that level only.
  3. It rethrows the first error.
- **Tests** (group "the phone fails after a reminder was remembered (D45 (n))"):
  - `schedule()` throws in ScheduleAgain.
  - `show()` throws in ScheduleAgain whose moment passed during the pass.
  - `show()` throws in ShowNow of a row still listed.
  - `schedule()` throws in ScheduleNew.
  - Each test then checks: no row and nothing pending; at 12:00 the old alarm rings, then two passes run. The reminder must be displayed once in total and recorded as shown.
  - A fifth test: the cancel after the error throws too. The row is still forgotten, and the error that comes out is identical to the first one.
- **Fault F1a** (the code before this round, without the cancel): 5 tests fail.
  - The three branches that had an alarm print `Expected: empty | Actual: [Instance of 'ScheduledNotification']` (the old alarm is still pending).
  - ScheduleNew and the cancel-throws test print `Expected: ['schedule 1', 'cancel 1'] | Actual: ['schedule 1']` or `['schedule 1', 'schedule 1']`.
  - ScheduleNew has no earlier alarm, so it fails only on the order of the calls, not on the number of displays.
- **Fault F1b** (the error of the cancel not ignored): the cancel-throws test fails, `Expected: throws satisfies function`.
- **The reviewer's probe** `zz_rc_probe_test.dart`, run again: every E branch now prints `displays={2: 1}`, one display.
  - Before, ScheduleAgain-schedule and ScheduleAgain-passed-show printed two displays.
  - It printed no VIOLATION, DOUBLE or COUNT line.
  - F3a, F3b, D1 to D4, N7, T, L and L2 print what the review reports.
  - R still prints `displays {1: 2} shade [1]`: this is the race of point 4, which is unchanged.
  - S5 still prints `{1: 1, 2: 1}`: this is the first sequence of section 6.5, which is unchanged.

### 2. An error on one level forgets that level only (D48 (f), REVIEW R1): done, `23a0e53`
- **Test** "two levels of one cell: …": a cell with a manufacture date has LV21 on 2024-11-01 and LV22 on 2026-02-10, both scheduled. These are fixtures from the invented file F, and match the existing CELL-24 test.
  - `schedule` of the LV21 number throws.
  - Expected afterwards: only `c1 LV22 2026-02-10 scheduled` is remembered, and the LV22 number is still pending on the phone.
- **The reviewer's fault N7** (forget every level of the cell): the test fails, `Expected: ['c1 LV22 2026-02-10 scheduled'] | Actual: []`.

### 3. The moved day after an error, accepted for M4 (D48 (g), REVIEW S1): done, `23a0e53`
- **Behaviour:** unchanged.
- **Section 3 of the document:** the point on the error of the phone now has two sub-points.
  - "What the next pass does": the sentence "finds nothing remembered … as for a cell never seen" is now limited to the case where nothing was ever shown for that cell and limit. It then describes the other case, accepted for M4 by D48 (g): a moved day, a reminder already shown on the first day, then an error. The reminder of the moved day is not sent, because D43 (y) reads the forgotten row as never scheduled. Telling the two cases apart needs a memory that the closed schema does not have, and the home screen shows the warning.
  - "What is left of the double display", described under point 1.
- **Test:** the reviewer's probe `zz_rc_moved_test.dart` is adopted. Its name starts with "present behaviour, accepted for M4 (decision D48 (g)): …" and it asserts that the moved day is not sent: `shownAtOnce 0`, no display, only `c1 LV21 2024-11-01 shown` remains.
- **Fault G** (Tc M4 shown at once): the adopted test fails, `Expected: <0> | Actual: <1>`. Two tests of the planner fail too.
- **The reviewer's probe, run again:** `fail=false … shown 1`; `fail=true … rows [c1 LV21 2024-11-01 shown] … shown 0`. That is the same as in the review, as expected.

### 4. The race of section 4 (REVIEW R2): done, `23a0e53`
"A race of milliseconds" is replaced. The race is now described as the time from the reading of the pending list at the start of the pass to the cancel inside `show()` of the same pass, while an overdue inexact alarm can ring at any moment. It is short, but not bounded by a number of milliseconds.

**Other changes to the document, same commit:**
- The heading of section 3 now names D48 (f) and (g).
- The two sub-points of section 3 are those described under points 1 and 3. On the double display: a second display now needs the error plus a second event, either the cancel failing too, or the alarm ringing between the reading of the pending list and the cancel.
  - D48 (f) says "two failures"; the document is more exact, because the second event can be the race rather than a second failure.
- Section 6, point 10 now says the number is cancelled first.

### 5. Nothing that was right moved: done, run on `23a0e53`
- **The product probe** (`zz_review_product_test.dart`): `CASES 1680 FAILURES 130`.
  - plain: 0. deadAlarm: 0. revokeAfterFire: 0.
  - firedWhileRevoked: 110. grantLater: 20.
  - The list of failures is identical, line by line, to the review's product.out (diff empty).
- **The comparison of the days:** `comparisons: 953`, `differences: 0`.
  - expected.json is byte-identical to before, and so is probe_out.json.
  - The probe ran with `+13: All tests passed!`.

### What changed in "The API that the next waves use"
- **Nothing public:** `onThePhone` is a local function inside `_take`.
- **New test helper:** `CountingNotifications` in `test/reminders/support.dart`.

### What I did not do
- No change outside lib/reminders, test/reminders and docs/step-7/cell-reminders.md.
- No change of behaviour for D48 (g).
- I did not rerun the reviewer's earlier fault scripts (mutate2.py M1 to M28, N1 to N10). I ran only N7, inside my own fault script, plus my own faults F1a, F1b and G.
- No device, no Android build, no advisor.
- The scratch copy of the project is deleted.

### Questions for Arnaud
None.
