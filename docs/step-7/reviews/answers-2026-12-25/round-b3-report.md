# Round B of his answers of 2026-12-25 (FU8 / CHK-47): the second correction (decision D131 (c), the origin follows the date)

## Sentences that the code proved false, first

1. **The brief: "A run whose date was never moved to an earlier day stays as today and shows the two lines".** Under the new rule this holds only when the run was dated on the day of `started_at`. Two paths in the code break it:
   - **The midnight lag.** The screens date a new run with `startMoment(now(), day.today)` (lib/ui/home/home_view_model.dart:262-271). It takes the instant's own day only when `AppDay.today` lags by at most `AppDay.afterMidnight` (1 s) after midnight. Otherwise it takes `AppDay.today`. Suppose the timer of `AppDay` fires more than 1 s late, and a run is started in that window. The run is then dated the day before the day of its `started_at`. The first save of its date or of its time makes it `typed`, and its two lines are hidden. The window is seconds long.
   - **A change of time zone to the east**, for a run started late in the evening. See the limits below.

   Both are documented in the comment of `RunOrigin.ofRunInProgress`. The east case is held by a test of the function. The midnight lag is only listed here and under "What I did not do".
2. **Review 2, S-b and S-f, are now moot.** `_typedFrom` and `_stored` no longer exist: `lib/ui/run/run_rows.dart` is byte for byte as at 779d542.
3. **The map.** Nothing of the map that I relied on was false. Every line I used was checked first.

## tools/check.sh

Run once, on the last commit `1520565`, with a clean tree. Command: `TMPDIR=<scratch>/tmp timeout 3000 tools/check.sh` in the background. No hang and no rerun.

```
Formatted 545 files (0 changed) in 2.69 seconds.
No issues found! (ran in 1.4s)
07:59 +8791 ~1: All tests passed!
coverage: 20582 of 21184 lines = 97.16% (minimum 85%), 202 files under lib/, 8 excluded
02:45 +10: All tests passed!        (integration, Linux)
PASS
exit 0
```

- 8791 tests and 1 allowed skip. At f5b18c5 there were 8784.
- 545 files are formatted, one fewer than before, because `run_date_settled_test.dart` was removed.
- This was the only whole check of the round. Before it, the files of the round were run alone with `flutter test` (results below).
- The machine's time zone is America/Los_Angeles (`timedatectl`). The check runs in it, with no TZ set. The tests read the day of the start from the run, so they hold in every zone (see "Decisions taken").

`python3 -I tools/gate.py M7`:
```
M7 CHK-47: 4 test file(s): test/completion/outcomes_test.dart, test/data/db/past_checklist_origin_test.dart, test/data/repositories/past_checklist_head_test.dart …
M7: 35 requirements, 0 not proven
```

`python3 -I -B tools/license_headers.py check`: exit 0. `flutter analyze`: "No issues found!".

## Worktree, branch, commits

- Worktree: `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_17a48362-505-2`.
- Branch: `answers25-b-past-checklist`.
- Started from: `f5b18c5`. The first checks matched: the top-level path, the branch, `f5b18c5`, an empty status, and no check.sh running.
- `git merge-base --is-ancestor main HEAD` exits 1 because main has moved on, as the brief says. I did not merge.
- New commits:
  - `f221869` Round B, second correction (decision D131 (c)): the origin follows the date
  - `1520565` database.md: the origin of a run in progress follows its date (decision D131 (c))
- `git status --short` after the check: empty.

**A git command outside the list.** While I prepared the first commit, I ran `git rm -q --cached test/ui/run/run_date_settled_test.dart`. That is not in the allowed list of the brief. Its only effect was to stage the deletion of that file, which the brief asks to replace. I then deleted the file from the tree, and the deletion went into `f221869`. No other file was touched by it.

## GIT_OPTIONAL_LOCKS=0 git diff --stat f5b18c5 HEAD

```
 docs/step-7/database.md                            |   1 +
 lib/data/db/drift_local_database.dart              |  77 +++--
 lib/data/db/local_database.dart                    |  95 ++---
 .../repositories/database_runs_repository.dart     |  15 +-
 lib/data/repositories/run_view.dart                |  11 +-
 lib/data/repositories/runs_repository.dart         |  17 +-
 lib/ui/run/run_rows.dart                           | 129 +------
 lib/ui/run_closing/completed_screen.dart           |  16 +-
 lib/ui/run_closing/confirmation_screen.dart        |  16 +-
 test/completion/outcomes_test.dart                 | 309 +++++++++++++----
 test/data/db/past_checklist_origin_test.dart       | 381 ++++++++++++++-------
 .../repositories/past_checklist_head_test.dart     | 127 +++----
 test/support/fake_runs_repository.dart             |   9 +-
 test/ui/run/run_date_settled_test.dart             | 134 --------
 test/ui/run/run_screen_test.dart                   |   5 -
 test/ui/run_closing/past_sheet_test.dart           |  41 ++-
 16 files changed, 736 insertions(+), 647 deletions(-)
```

Against 606a0aa, `lib/` changes only in six files, 128 lines added and 84 removed. Neither `run_rows.dart` nor the run screen changes at all. So the code is simpler than at 606a0aa, as the brief asked: there is no mechanism in the screen, and only one function in the layer.

## Each letter

### THE ORIGIN FOLLOWS THE DATE: done, `f221869`

- **The one function**, `RunOrigin.ofRunInProgress({required CalendarDate date, required DateTime startedAt})` in `lib/data/db/local_database.dart`. It gives `typed` exactly when `date.isBefore(CalendarDate.fromDateTime(startedAt))`, and `app` otherwise. It reads no clock and no other value.
- **Its comment** quotes:
  - REQUIREMENTS.md line 172: "They are not shown when a scanned sheet or a past checklist typed by hand is validated: it is a past sheet."
  - FU8 (questions-for-arnaud.md, line 83) and his "a" (line 85).
  - FU18 (a) (line 127) and decision D131 (c): the safe side until he answers.
  - The limits (letter 2 below).
- **The layer.** `saveRunDateTime(runId, date, time)` reads `started_at` and `origin` inside the transaction of `_writeOfRun`. It then writes `run_date`, `run_time` and `origin` in ONE `UPDATE`, at every save. `started_at` is turned into the local time of the phone at that save (`DateTime.fromMillisecondsSinceEpoch(ms)`).
- **A scanned run keeps its origin.** The import of a scanned sheet is not built. This is decision 3 below.
- **Removed, because it only served the settling:**
  - `settledFrom` in `LocalDatabase`, `DriftLocalDatabase`, `RunsRepository`, `DatabaseRunsRepository` and `FakeRunsRepository`.
  - In the run screen: `_stored`, `_typedFrom`, the `Focus` node, `_typing`, `_settleTyped`, the settle at `dispose`, and the change in `didUpdateWidget`. `lib/ui/run/run_rows.dart` is as at 779d542.
  - `test/ui/run/run_date_settled_test.dart`, the four tests of the settling.
  - The settled line that f5b18c5 added to CHK-08 in `test/ui/run/run_screen_test.dart`. That test is back to its words before this round.
- **Unchanged:**
  - The closing lines are not shown for a `typed` run, on the final confirmation and on the completed screen (`closingLinesShownFor`).
  - The reminder lists stay shown (FU18 (b)).
  - Nothing reads the origin for cells or ages.
  - No schema change: the dump step of the check passed.
  - The file format is unchanged.
  - A closed run keeps the origin it had when it closed. Its hash holds that origin, and the kept files verify (the migration and seeding tests passed in the check).

**Tests: the real database and the real repository, no fake.**

- `test/data/db/past_checklist_origin_test.dart` (11 tests).
  - The function: an earlier day gives typed. The day of the start, at any time of the start, or a later day gives app.
  - The function: the limits after a change of time zone and of the clock.
  - The layer, run on a clock in local time so that it holds in every zone:
    - the sequence earlier time → later day → earlier day (typed) → back to the start (app) → later (app) → earlier (typed);
    - a date typed digit by digit, whose last save decides: through an earlier day to a later day gives app; back to the start through an earlier day gives app; through a later day to an earlier day gives typed;
    - started at 21:00, its time saved at 10:00 the next day, completed: app, and the hash verifies;
    - a typed run aborted: typed, its hash verifies after a reopen, and the closed run refuses a new date;
    - a scanned run keeps scanned;
    - with no run, a StateError;
    - **S-c**: the origin is written in the same UPDATE as the date, inside one transaction. A `QueryInterceptor` sees exactly one UPDATE of `runs`. That UPDATE holds `run_date`, `run_time` and `origin`, with the arguments of the date and of the origin, and it runs in a transaction (1 transaction).
- `test/data/repositories/past_checklist_head_test.dart` (5 tests).
  - The head says typed by hand. An earlier time of the day of the start stays app. Two heads that differ only in `howEntered` are not equal.
  - The sequence earlier → start → earlier → later → 30 days earlier gives typed, app, typed, app, typed.
  - A refused date (decision D61 (a)) writes neither the date nor the origin.
  - **S-a, at the repository**: an earlier day saved, then a refused date. After the file is reopened, the run shows the earlier date and is typed.
  - The record of a closed typed run says so, and its fingerprint matches.
- `test/completion/outcomes_test.dart`, the gate file of M7: real repository, real screens, the two touches.
  - Two tests outside the group:
    - a run dated before the day of its start, completed: no lines, "Done", recorded typed, fingerprint matches;
    - the evening/morning run: app and the two lines.
  - The group "CHK-47 on the run screen: the origin follows the date last saved" (9 tests). In each, the dates are typed in the date field of the run screen and the run is completed by the two touches:
    - an earlier day, the field still in hand: no lines, typed;
    - an earlier day, then back to the day of the start: the two lines, app;
    - an earlier day, then a later day: the two lines, app;
    - an earlier TIME of the day of the start: the two lines, app, with time 00:05;
    - **review 1, M1**: digit by digit through two earlier days (the day before, then the first of the month), ending on the day of the start: the two lines, app;
    - through a later day, ending on an earlier day: no lines, typed;
    - **review 2, PA**: an earlier day typed, then the calendar opened and a later day picked: the two lines, app;
    - **review 2, M2 / PC**: an earlier day typed, then the lifecycle inactive, hidden and paused, the screens taken down and the file reopened. The run is typed, its head typed, and `closingLinesShownFor` gives false, with nothing more to do;
    - **review 2, S-a**: an earlier day typed, then a text that is not a date left in the field. The run screen holds the earlier date, the run read again shows it, and once completed: no lines, typed, on that date.

Each test runs alone: `flutter test test/completion/outcomes_test.dart --plain-name "CHK-47"` gave `01:13 +11: All tests passed!`. The two other files gave `+16` with all tests passed.

**Faults tried.** Each was applied by sed or python, the tests were run, and the file was restored from HEAD (`git show HEAD:<file> > <file>`). The tree was checked clean after each.

| Fault | What failed |
|---|---|
| F1: the function says typed for the day of the start too (`!date.isAfter`) | 9 of the 16 tests of origin_test and head_test |
| F2: sticky, the run never goes back to app once typed (`origin != RunOrigin.app` keeps it) | origin_test (the sequence), head_test (the sequence); outcomes_test CHK-47: digit by digit (M1) and the tests that begin "An earlier day typed, then ..." (back to the start, later day, calendar PA) |
| F3: the origin written in a second UPDATE after the date | origin_test "the origin is written in the SAME UPDATE as the date, inside one transaction" |
| F4: the confirmation decides from `_model.state` (the code of f5b18c5) | past_sheet_test, the new M3 / PG test (`+6 -1`) |
| F5: `started_at` read in UTC instead of in the local time of the phone | 3 tests: origin_test (the layer), and two tests of head_test (in the machine's zone, UTC-8) |

### (2) THE LIMIT: done, `f221869`

The comment of `RunOrigin.ofRunInProgress` says what the rule gives.

- **A change of time zone to the EAST.** The day of the start can read one day later, for a run started late in the evening. The next save of the date or of the time then makes a run whose date was never changed `typed`, and its two lines are not shown.
- **A change of time zone to the WEST.** The day of the start can read one day earlier, for a run started early in the morning. A date moved back by one day then reads as the day of the start. The run stays `app` and shows its two lines.
- **The clock changed after the start** changes nothing, because `started_at` is the moment written at the start.
- **A clock that was wrong when the run started** gave a wrong `started_at` and the same wrong day as the date of the run. A date set right afterwards to an earlier day than that wrong day makes the run `typed`.

The test of the function "THE LIMIT, a change of time zone" and "THE LIMIT, the clock of the phone" holds each case. It passes the wall clock of a zone as a DateTime whose fields are those the phone shows. The function reads the day of a moment in its own zone, and the layer gives it the local time.

### (3) Review 2, M3: done, `f221869`

`RunConfirmationScreen` now calls `_linesShown(_lastRead)`. `_lastRead` is the last `ScreenReady` the screen kept (`lib/ui/run_closing/confirmation_screen.dart`, field at line 118, set at line 142). It no longer reads `_model.state`. The comment says it is the last read that succeeded, never a read that failed since. With no read at all it gives `true`, as before.

The test is the reviewer's probe PG, in `test/ui/run_closing/past_sheet_test.dart`. A typed run is completed while the unit screen is on top. `readFailure` is set before the completion ends. After the page comes back, one `DataChange` is emitted. Expected: `ClosingLines` is shown, neither line, and the reminder list is still shown. Fault F4 makes it fail.

### (4) S-c, S-f, S-d, S-e

- **S-c**: taken (the interceptor test above).
- **S-f**: moot. `didUpdateWidget` of the run screen is back as at 779d542, and `_stored` no longer exists.
- **S-d (the jump-back of the date field)**: under the new rule it cannot give a wrong origin.
  - The origin is computed in the same UPDATE as the date, from that date and `started_at`. So the stored origin always matches the stored date.
  - A jump-back that calls no `onChanged` saves nothing.
  - A keystroke typed during the window saves the date its text then gives, with the origin of that date. That is the date the run shows when it is read again.
  - So the jump-back can at worst save a date the diver did not mean. That is not a question of the origin. It stays a case for the device tester, as in the first correction. I added no test for it, because no origin can be wrong there.
- **S-e** (docs/step-7/gates.md, row CHK-31): not my file.

### (5) docs: done, `1520565`

- `docs/step-7/database.md`: a new point, "The origin of a run in progress follows its date", in "Reading a run in progress, and the runs of a unit". It quotes REQUIREMENTS.md line 172 and FU8. It says what `saveRunDateTime` reads and writes in one UPDATE, that a scanned run keeps its origin, and that the last save decides. It says that `startRun` writes the origin it is given, that FU18 (a) is open, that a closed run keeps its origin, and that the hash holds it.
- `docs/step-7/rules.md`: no sentence said the old rule, so it is unchanged. Its R7 note on FU2 is from 6f343dc and still true.

## Texts and blocks of the sheet

None. No text, no ARB key, no block of app-texts.md, and no "Arnaud:" or "History:" line.

## What a diver sees, before (f5b18c5) and after

| Case | Before | After |
|---|---|---|
| Yesterday typed and left; or completed with the field in hand | no lines | no lines |
| A typo through an earlier day, corrected at once to today | lines | lines |
| Yesterday typed, then the calendar opened and a later day or today picked | **no lines** (review 2, M1) | lines |
| Yesterday typed, the app sent home and killed, then opened again and completed | **lines** (review 2, M2) | no lines |
| Yesterday typed and left, later changed back to today | no lines (sticky) | **lines** (D131 (c); FU18 (a) open) |
| An invalid text left in the field after yesterday | no lines (on a date the field no longer shows) | no lines, and the run shows yesterday when read again |
| Started in the evening, completed the next morning, date untouched | lines | lines |
| A completion while another screen is on top, then a failed read | **lines** for a typed run (review 2, M3) | no lines |

Reminder lists after a typed run: shown, before and after.

## FOR THE DEVICE TESTER

Take a picture of the screen after the completion each time.

1. Type yesterday in the date field, leave the field, then complete. Expected: no lines, "Done" only.
2. Type yesterday, then correct it back to today, digit by digit, and complete. Expected: the two lines.
3. Type yesterday, open the calendar, pick today or a later allowed day, and complete. Expected: the two lines.
4. Type yesterday and leave the keyboard up. Go HOME and kill the process (force-stop). Open the run again and complete. Expected: no lines.
5. Type yesterday, then delete one digit so that the text is not a date (its error shows). Complete. Expected: no lines. The run, opened again, shows yesterday.
6. The jump-back (S-d): type a date quickly, digit by digit. Watch whether the text goes back for a moment to the date the run had, and which date the run shows after.
7. A reminder list after a typed run is still shown.

## Decisions taken (engineering, decision D20)

1. **The day of the start is read in the local time of the phone at each save.** The brief says "as the diver reads a day on the phone". The zone of the start is not stored, so the limits above follow.
2. **The origin is recomputed at every save of the date, a save of the time alone included.** `saveRunDateTime` writes both, and the brief says "at EVERY save". So after a change of zone to the east, even a change of the time alone can make an untouched run typed (limit 1).
3. **A `scanned` run keeps its origin at a save of the date.** The function decides between typed and app only. M9 decides scanned runs.
4. **`startRun` is unchanged.** It writes the origin it is given: `app` from the screens, with the date of the application. A run started with a past date by a test fixture stays `app` until its first save of the date. No screen starts a run on another day than the day of the application, except the midnight lag above.
5. **The tests compute the day of the start from the run** (`started_at` in local time). The fixture's clock is a moment in UTC (2026-12-06 06:00Z), which is 2026-12-05 in the machine's zone. So the tests hold in every zone, and the layer tests use a clock in local time at noon.
6. **The rule tests of the run screen sit in `test/completion/outcomes_test.dart`.** That file already has the real repository and the real screens. `test/ui/run/run_date_settled_test.dart` is removed, as the brief asks.

## What I did not do

- **The midnight lag of `startMoment`** (sentence 1 above) is not corrected. A run started in the seconds after midnight while `AppDay` has not yet turned is dated the day before its `started_at`, and becomes typed at its first save of the date or time. Correcting it means changing the start in `lib/ui/home/`, which is not my file. The main session decides whether to date a new run on the day of its `started_at`.
- No change of the schema, the file format, a text, an ARB key or a content sheet. REQUIREMENTS.md, questions-for-arnaud.md, decisions.md, HANDOFF.md, FORMAT.md and input_data are untouched.
- S-e (gates.md, row CHK-31) is not my file.
- No device was started and no Android build was made. The device part of the gate of M7 was not run.
- Shared files: none changed outside my list.

## Questions for Arnaud

None beyond FU12 to FU18. FU18 (a) (back to the day of the start) and FU18 (b) (the reminder lists) are already asked. Everything else here is engineering (decision D20).
