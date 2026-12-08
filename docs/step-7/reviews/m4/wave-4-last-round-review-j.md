## Review of the D62 round on task J (M4, wave 4)

**Verdict: merge.** All four points are closed and nothing needs fixing before the merge. One stale comment from point (d) is left in `lib/data/db/schema.drift`.

**What I read:** commit 400a290cffdeb1185e615b0c85174309bcb40194, as a detached checkout in my own worktree `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_49abd057-490-2`. `git rev-parse --show-toplevel` gives that worktree and `git rev-parse HEAD` gives 400a290…. The round is `git diff 44a1086 400a290` (13 files).

### Checks
- **`tools/check.sh` (run once, in my worktree): exit 0.** Log: `/tmp/claude-1000/s/999080772659/scratchpad/rl-j/check.log`.
  - Unit and widget tests: `02:43 +4099 ~1: All tests passed!`, `test report: 149 suites, 1 skipped test(s), 1 allowed`.
  - Coverage: `12231 of 12516 lines = 97.72%`. The implementer reported 12232; I did not trace the one-line difference.
  - Linux integration tests: `01:14 +4: All tests passed!`, then `PASS`.
  - `git status --short`: empty before and empty after.
- **`python3 -I tools/gate.py M4`:** `M4: 32 requirements, 2 not proven`. They are PLAT-30 and PLAT-31, as before; the round does not touch them.
- **Not run:** the integration tests in any zone other than the default one, and the device phases. Nothing needed a device.
- **My probes** ran in a copy at `/tmp/claude-1000/s/999080772659/scratchpad/rl-j/copy`, now deleted. The probe sources and the logs stay in `/tmp/claude-1000/s/999080772659/scratchpad/rl-j/`.

### Point (a), the day of a reminder: closed
- **The test.** The "shown" cell of the `deleteCell` test now gets its installation date from `ageLimitDates`, through `installedWhenNearingStarts` (the ±4-day search is marked as a test fixture). No `.inDays` and no `Duration` remain in the lines the round changed.
- **The zones.** `flutter test --no-pub test/startup test/reminders test/ui/common test/platform/notifications`, with my probes included:

| TZ | exit | tests | my day cases that passed |
|---|---|---|---|
| UTC | 0 | 455 | 7 |
| Europe/Paris | 0 | 479 | 18 |
| America/Los_Angeles | 0 | 479 | 19 |
| Pacific/Kiritimati (UTC+14) | 0 | 455 | 7 |
| Asia/Kolkata (+05:30) | 0 | 455 | 7 |
| Australia/Sydney (south) | 0 | 479 | 19 |
| Pacific/Auckland (south, +12/+13) | 0 | 479 | 19 |
| America/Santiago (south, changes at midnight) | 0 | 479 | 19 |
| Australia/Lord_Howe (half-hour summer time) | 0 | 479 | 19 |

- **The question behind the test: the day is right in all nine zones.** My probe goes through the real wiring, the real database and the shipped files.
  - Days tried: the last day of months of 30 and 31 days, 2027-02-28, 2028-02-28, 2028-02-29, 2027-03-01, 2028-03-01, and every day of a summer-time change in 2027–2028 with the day before and the day after.
  - For each day: clock at 23:59:59 the evening before, then 00:00:01 and 08:59:59 on the day, then 09:00.
  - Result every time: the row and the pending notification carry the day the rules give, at 09:00 local time. Nothing is shown before 09:00; at 09:00 it is shown and recorded as shown. A cell first seen at 23:59:59 on its day is shown at once.
- **Days no installation date can give.** 2027-05-31 and, in Paris, 2027-10-31 come from no installation date. That is expected, because the rules count calendar months back from the limit. Hand check: installed 2027-01-31 gives 2027-12-31; installed 2026-03-28 gives 2027-02-28; installed 2027-03-29 gives 2028-02-29 (installation + 12 months − 1 month, the values the domain review cites from REQUIREMENTS.md lines 146 and 179).

### Point (b), following the change signal: closed
- `_follow()` now runs before `scheduler.run()`, whether the pass then succeeds or fails.
- The two sequences of the wiring review each have a test.
  - Moving the follow back after a pass that succeeded (F1) fails both tests.
  - Following after every pass, in a `finally` (F2), fails the held-pass test.
- **Nothing is followed twice.** In my probe, three concurrent first passes, one failed pass, one more pass and `askPermission` give **1 pass for 1 write**.
- **`stop()` still ends the following.** A write after `stop()` brings 0 passes and no row.
- `cell-reminders.md` §5, `database.md` and the comments say what the code does, including that a closed signal is not logged.

### Point (c), the texts: closed
- No reminder key holds "end of life" (or the fr, es, de, pl words for it) in the five files. The home screen's `cellAgeNearing*` keys still do, but those are not reminders.
- The placeholders are the same in all five languages, checked by script: title {position, unit}, the dated texts {date}, the edited line {text}, the others none. All 40 descriptions still start "Draft, not validated by Arnaud".
- **Printed cases** (installation, manufacture, no day, no day from manufacture, "at least", edited, edited from manufacture, edited + "at least" + no day). Two examples:
  - en: "My JJ: cell 2 nears an age limit" / "Info: On 2027-12-07 it reaches its age limit from its installation. (limit edited by you)"
  - fr: "Information : Le 2027-12-07, elle atteindra sa limite d'âge depuis son installation. (limite modifiée par vous)"
  - The title is the same for both kinds of limit in all five languages, and the edited mark is the screens' words in each language.
- **On a locked phone:** each text says the unit, the cell, which limit and when. I judge en and fr true and clear. For es, de and pl I can only check that the statement matches the English; I cannot judge their style.

### Point (d), the comments: closed for what changed, one stale line left
- `notifications.dart` L31–34 and `diver_deletions.dart` are comment-only changes, and they are true.
  - Only `lib/app.dart` builds `RepositoryDeletions`.
  - The test `startApplication … never the fallbacks` exists (wiring test L872–899).
  - No notification uses a number of 2,000,000,000 or above. The sweep only reads that range to stay out of it.
- **Still stale:**
  - `lib/data/db/schema.drift` L204–210 still names "the probe of the integration test" as a user of the high numbers. That is exactly the comment D62 (g) describes.
  - `lib/reminders/cell_reminder_facts.dart` L70 still names the probe as a source of touch texts.

### Ten faults of my own, in the lines the round changed

| Fault | Result |
|---|---|
| F1: follow after a pass that succeeded (the old code) | caught: the 2 new tests fail |
| F2: follow in a `finally` after the run | caught: the held-pass test fails |
| F3: the second `_following != null` check in `_follow` removed | **only my probe catches it** (3 passes for 1 write); no test of the repository fails |
| F4: `onDone` does not reset the subscription | **survives** |
| F5: `onError` does not reset the subscription | **survives** |
| F6: `_follow` ignores `_stopped` | **survives** (the test that `stop()` waits is in D62 (g)) |
| F7: German mark back to "(geändert)" | caught |
| F8: English title back to "nears its end of life" | **survives**: no test can hold the wording without typing it; acceptable for a draft |
| F9: Polish dated text without {date} | caught |
| F10: `localMoment` built as midnight + a `Duration` | caught under Europe/Paris (the new test, plus my probe on 3 change days); **passes under UTC and Asia/Kolkata** |

### Must be corrected before the merge
None.

### Should be corrected, can come later (Thursday round, D62 (g))
1. **A test that counts passes per write after concurrent first passes** (`test/startup/cell_reminders_wiring_test.dart`). Nothing in the repository holds "one subscription" (F3). My probe in `/tmp/claude-1000/s/999080772659/scratchpad/rl-j/probes/m1.txt` (decode with `decode.sed`) can serve as the model.
2. **A test of a change signal that fails, and one that closes:** each is followed again from the next pass (F4, F5). Today only the documents say so.
3. **The comment of `schema.drift` L204–210 and `cell_reminder_facts.dart` L70.** Check first whether a comment in `schema.drift` touches a recorded schema fingerprint.
4. **A second time zone in `tools/check.sh`.** Under UTC the moment fault (F10) passes, so add one line, for example `TZ=Europe/Paris flutter test --no-pub test/startup test/reminders test/ui/common test/platform/notifications`.
5. **Content-drafter:** the home screen's `cellAgeNearing*` still says "Nearing its end of life" for the limit from the manufacture date, which is the reason D62 (c) gave for changing the reminder title. Also, Polish says "instalacji" in the reminders but "montażu" on the screens of the dates of a cell.

### Remarks
- `_follow()` now sits inside the `try`, before the run. If `database.changes()` ever threw, the whole pass would be skipped and logged as "pass failed". Today it does not throw.
- One comment line in `diver_deletions.dart` (the one ending "a screen deletes") is longer than 80 characters; `dart format` keeps it.
- **Files of tomorrow's tasks:** the round touches only `lib/platform/notifications/notifications.dart` L31–34 (comment only). It also adds a test to `test/platform/notifications/notifications_test.dart` (end of the fake's group, about L697–720). It touches nothing in `lib/app.dart`, `lib/startup/start_up.dart` or `lib/navigation`. `lib/startup/cell_reminders_wiring.dart` changes in `_pass` and `_follow` (L238–255 and L279–286); the touch dispatcher of D62 (e) will be built on top of it.
- My worktree is left detached at 400a290 with the files `tools/check.sh` generated (all ignored by git). The copy is deleted; logs and probes stay in `/tmp/claude-1000/s/999080772659/scratchpad/rl-j/`.

### What I did not review
The parts of the task outside the round, the device phases, and the integration tests in zones other than the default.

### Questions for Arnaud
None.

**Verdict: merge**
