# Review of round K12 (decision D97)

## 1. What I reviewed

- **Commit:** `c629eea` (branch `worktree-wf_3c9ea7c8-db3-1`, cut from main at `54f7ccb`). The round is `git diff 54f7ccb c629eea`: 11 test files, +700 / -100 lines.
- **Checkout:** `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_3c9ea7c8-db3-2`. I ran `git checkout --detach c629eea` there. `git rev-parse --show-toplevel` gave that path and `git rev-parse HEAD` gave `c629eeafcecd21e572f7e57162fea08c1a461109`.
- **Planted faults:** all were planted in one copy of that checkout, kept in my scratch folder. The copy and the whole folder are deleted.

## 2. Checks

**`tools/check.sh`** (run once, in my checkout): **exit 0**.
- Unit and widget tests: `06:38 +7768 ~1: All tests passed!`
- Integration tests on Linux: `02:51 +10: All tests passed!` then `PASS`.
- The output still has 6 lines "This database has already been closed". This was there before the round, and the implementer traced it.

**`git status --short`:** empty before the check, empty after it, and empty at the end.

**Lens (1): no file of `lib/`, of the assets, of android, of pubspec or of the content sheets changed.**
- `GIT_OPTIONAL_LOCKS=0 git diff --stat 54f7ccb c629eea -- lib assets android pubspec.yaml pubspec.lock docs/content` printed nothing (exit 0).
- The full diff touches only `integration_test/cell_notification_test.dart` and ten files under `test/`.

**Not run:**
- `tools/gate.py`: it was not asked for this round.
- The implementer's two integration faults in (e): "no-reports" fails after 70 s, and "a scheduler that does not set the reminder again". Each would need a long Linux integration run. I only read that code (see lens 5).
- Nothing here needs a device.

## 3. The lens, point by point

### (2) Letter (a), the guard of the version

The new pattern is `(?<![A-Za-z])(?:conversions?|aversions?|CONVERSIONS?|AVERSIONS?)|Conversions?|Aversions?`. Without the case ignored, it matches the contract of D97 (a) word for word.

**The two lists of the brief, one pattern.** I ran the same pattern in Python (`re`, the same semantics):
- All 22 names that must be flagged are flagged.
- None of the 14 names that must not be flagged is flagged.
- So no two names of the brief conflict.

**Twenty-six names of my own**, through the same pattern in Python:
- **Flagged, as the contract wants:** `dataVersions`, `DataVersion`, `SchemaVersions`, `sheetVersion`, `sheet_version`, `SHEET_VERSIONS`, `conversionsVersion`, `Conversionversion`, `unitCONVERSION` (the safe side), `iconversion`, `ICONVERSION`, `ICONVersion`, `toConversionsOfVersion`, `versionConversion`, `ConversionVERSION`, `conversionversion`, `aversionsversion`, `formulaVersioned`, `metaVERSION`, `CONVERSIONSVERSION`.
- **Not flagged, as the contract wants:** `dataAversion`, `x2conversion`, `_conversions`, `CONVERSIONS`, `listAversions`.
- **One name that can be read both ways:** `LISTAversion` (not flagged). It reads as `LIST`+`Aversion` (correct) or as `LISTA`+`version`. The contract picks the first reading, and such a name is unlikely.

**The two faults of the brief, planted in the test file of my copy:**
- **The pattern of D95 (c)** (`conversions?|aversions?`, case ignored): the unit test fails with `Expected: true, Actual: <false>, dataVersion`.
- **The three forms taken out anywhere:** the unit test fails with `Expected: true, Actual: <false>, DATAVERSION`.
- Both match the implementer's report. The new second test also pins the exact names each wrong pattern gets wrong. Python gives the same lists: the first fault gets 9 names wrong, from `dataVersion` to `unitconversion`; the second gets `DATAVERSION`, `dataversion` and `unitconversion` wrong.

**The guard run on `lib/`.** Across every identifier of `lib/` that holds "version", the only names the new pattern flags and the old one did not are:
- `currentSchemaVersion`, `schemaVersion` and `unknownSchemaVersion`. They hold the version of the database schema in `lib/data/db`, not the version of a list.
- `grep` finds none of them anywhere in `lib/ui`.
- `_notAListVersion` is unchanged, which is correct: the source test passes in `tools/check.sh`.
- No name that is the version of a list is read outside the About screen.

**The review's claim is confirmed.** Under the old pattern, the `aVersion` of `dataVersion`, `schemaVersion`, `metaVersion` and `formulaVersion`, and the `conVersion` of `iconVersion`, were let through.

**One harmless point.** The plural `s?` in the pattern changes no result. Without it, the leftover is a lone `s`, which holds no "version", and every list still passes. This is not a defect.

### (3) Letter (b), the wait after a failed write of the end

- **Without the fault:** in my copy, the three new tests (R35, R37, R46) pass (`+3: All tests passed!`).
- **With the fault planted in `lib/` of my copy only:** in `timed_step_part.dart`, the branch `: failedEnd ? const Key('timerRunAgain') : null` was replaced by `: null`. All three tests fail. For R35 it printed `Expected: ['saveTimer(41, sidewinder.R35, 2026-12-07T17:59:59.000Z, 60000000)'] Actual: [..., 'saveTimer(41, sidewinder.R35, 2026-12-07T18:01:01.000Z, null)']`. R37 and R46 failed the same way.
- **The name of the failure is right:** `failures[FakeRunWrite.saveTimer]`.
- **What the test checks:** the failure is cleared before the press inside the second, so a press that was taken would be recorded. `unchanged()` compares the writes, the alerts and what is drawn. After `_wait`, a second press starts a new run (`endsWith(', null)')`, and the first button is `timerStop`).
- **The fixture `onlyThisRunning`.** The implementer found that on the fake, a failed end draws "Start timer", not "Run again". His explanation holds: the fake keeps no write, so the view says "not run". The fixture takes the ready run and replaces only the row of the timer with its "running" row, and it asserts that the row was replaced. This is a fixture, not a change of `lib/`.
- **Limit:** the press "inside the second" is made only at the instant of the change, never late in the window (see own fault 3).

### (4) Letters (c) and (d)

**(c) is done.** The comment at `test/ui/run/parts/timed_step_part_test.dart` (the test "stopped exactly at the end") now says the state is reached only by a clock moved back, never by touches alone. It also says why: "Keep going" is drawn at the end or later, and the "Stop" that replaces it waits a second. That reasoning agrees with `_drawnFirst` and `_noPressNow` in `lib/ui/run/parts/timed_step_part.dart`.

**(d) is done.**
- `expect(list.draft, isTrue)` is gone.
- The gap is now measured from `lines[at - 1]`, the line just above `aboutVersion` among the children of the `ListView`.
- While the list is a draft, that line must be `aboutDraftNotice`.
- **The fault of the review of G2, planted** (`aboutKind` at `top: 6`, `lib/ui/about/about_screen.dart:134`): the test still fails with `Expected: <4> Actual: <6.0>`.

### (5) Letter (e), the implementer's table, checked in the code

- **D62 (g), `stop()` waits for a pass in progress:** commit `a069c48` exists and is that test. Already done.
- **D62 (g), a failed launch stops what it started:** done. `_Run.launch` now has a try/catch that calls `run.stop()` and rethrows, so the failure of the launch is still the one reported. The main sequence sets `run = null` after each stop, so the `finally` does not stop a run twice. I did not re-run the 70 s fault.
- **D62 (g), a reminder that is not set again cannot be seen on Linux:** done. The sequence calls `phone.cancelAll()` and checks `pending()` is empty before the start that follows the restart, which is one of the two options D62 (g) names.
- **D62 (g), the stale comment about the probe:** correctly reported "not done". `lib/reminders/cell_reminder_facts.dart:70` still says "the probe of the integration test", and `integration_test/cell_notification_test.dart:4` says that test takes the place of the probe. It is a comment in `lib/`, out of this round.
- **The title of the LIN-22 test:** done. The new title and comment agree with the shipped file:
  - The only printed bound with a word of the line is `(>1.25V)` (`assets/checklists/sidewinder.json:492`).
  - The "9 to 13 mV" of R50 is a note, not a bound.
  - "maintain above 1.00" has no word of the line.
  - The body of the test is unchanged.
- **The "hidden"-alone case (K3 S1):** done. A new test cycles inactive then hidden, with no paused.
- **K3 S2, the end not asked again at a rebuild:** done. My own fault 2 below fails it.
- **K2 S1, S2, S3, S4 (M6, M5, M4, M7), K4 S1 (M3) and K1 S1:** done as new tests, each matching its row. I verified one of them by fault: **K4 S2**. With `takenOff = !mounted` in `lib/ui/run_closing/confirmation_screen.dart:208`, the new CHK-11 test "still LEAVING" fails.
- **K1 S3, K4 S3, K4 S4, X S1, and the "already closed" lines:** reported, not built, with reasons that hold: each needs `lib/`, a `.arb` file or a long integration test, or its cause is not proven.

Nothing called "done" was found undone.

### (6) Every changed line of an existing test

| File | Change | Weakened? |
|---|---|---|
| `version_only_on_about_test.dart` | Both old name lists are moved into `flagged` and `notFlagged`. Every old name is kept (checked one by one) and the D97 names are added. The comments now give the D97 contract. | No, the test is stronger. |
| `about_screen_test.dart` | The draft assertion is removed, as D97 (d) asks. The gap is measured from the line above the version, and it must be the draft notice while the list is a draft. | No: the G2 fault and my own fault 1 still fail it. |
| `timed_step_part_test.dart` | `open()` is factored into `_host()` with the same widget tree, and a comment changed. | No. |
| `timer_no_press_test.dart` | `_open` gains `onlyThisRunning`, false by default (old path unchanged), and the header now names the invented failure. | No. |
| `lin22_printed_limits_test.dart` | The title, now narrower and accurate, and a comment. The body is unchanged. | No. |
| `cell_notification_test.dart` | The try/catch in `launch` with rethrow, `run = null` after each stop, the emptying of the fake, and the header. | No: the after-restart check is stronger. |
| `run_screen_test.dart` | One import added. | No. |

### (7) Four faults of my own (each planted in my copy only)

1. **The draft notice moved under the version** (`about_screen.dart`): the S6 test fails with `Expected: ValueKey 'aboutDraftNotice' Actual: ValueKey 'aboutKind'`. A second About test also fails (`Expected: a value greater than <13> Actual: <11>`).
2. **`_endFailedFor` cleared at every `didUpdateWidget`,** not only on a new view (`timed_step_part.dart:234`): the new test "the save of an end that failed is not asked again when the part is built again with the SAME view" fails.
3. **The wait shortened to half a second** (`_noPressNow` uses `Duration(milliseconds: 500)` in place of `noPressAfterChange`): **no test fails**. All of `test/ui/run/parts/` passed (`+170: All tests passed!`), and so did every test that names a timer button (`+173`; the one failure there was `run_cases.dart`, which is not a test file). Every no-press test presses at the instant of the change and then after the full `_wait`. None presses late inside the second.
4. **The capital form of the other words allowed only after a non-letter:** the unit test of (a) fails on `unitConversion` (`Expected: false Actual: <true>`), as Python predicted. Python also showed that the lookbehind kept only for small letters fails on `DATAVERSION`, and the lookbehind kept only for capitals fails on `dataversion` and `unitconversion`.

## 4. Must be corrected before the merge

None. No file of `lib/` changed, no test is weakened, and `tools/check.sh` exits 0.

## 5. Should be corrected (later)

1. **The length of the wait of D95 (a) is not proven** (own fault 3: a wait of 0.5 s passes every test).
   - Where: `test/ui/run/parts/timer_no_press_test.dart`, the D97 (b) test included, and `timed_step_part_test.dart`.
   - Fix: in at least one no-press test, press at `_wait - TimedStepPart.redrawEvery` (still inside the second) and assert `unchanged`; then press at `_wait` and assert that the press is taken. The best place is the new D97 (b) test, which already holds the right fixture.
2. **A stale comment remains in `lib/`:** `lib/reminders/cell_reminder_facts.dart:70` still says "the probe of the integration test" (D62 (g)). Correct it in the next round that may touch `lib/`.
3. **A gap the implementer found and reported:** the About test does not catch a change of the bottom margin of the draft notice (8 to 12), because the box of the notice includes its margin. Fix: measure from the bottom of the notice's visible text or box, without the margin, or assert the margin of the `DraftNotice` widget directly.
4. **The 6 lines "This database has already been closed"** (5 in `run_join_on_data_test.dart`, 1 in `sub_steps_test.dart`) are still unexplained. Find their cause and remove them, or name them as expected.
5. **The open items D69 (d) still holds:** K1 S3, K4 S3 (it needs the content-drafter), K4 S4 (it needs `lib/`), and X S1 in the long integration test.

## 6. What I did not review

- I did not re-run the two integration faults of (e) (70 s each, Linux).
- I verified by planted fault only these new tests of (e): K3 S2 (own fault 2) and K4 S2. For M6, M5, M4, M7, M3, K1 S1 and K3 S1 I read the tests but did not plant their faults.
- I did not run `tools/gate.py`.
- Nothing here needs a device.

## 7. Questions for Arnaud

None.

## Verdict

**merge.** Only tests and test comments changed, nothing is weakened, `tools/check.sh` exits 0, and the faults of letters (a), (b) and (d) are caught as claimed. The points under "Should be corrected" are for a later round.
