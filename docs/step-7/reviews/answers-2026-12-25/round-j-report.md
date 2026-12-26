# Round J of his answers of 2026-12-25: implementer report

## Sentences the code proved false (or true only in part)

1. **The brief, (b):** "So an untouched run can no longer become a past checklist by a save of its time after a move of time zone to the east or a change of the phone's clock". This is only partly true. For the time zone, the sentence holds as written. For the clock of the phone, `started_at` is the moment stored at the start, and a clock changed after the start changes nothing (the comment of `RunOrigin.ofRunInProgress` already said so). A clock change could make an untouched run `typed` only together with S1: the clock set forward while `AppDay` lagged, so the run was dated the day before its start. Since (a), a new run cannot get that date. The case is left only for a run that the version before this round started. So the "clock" tests use a run written as that version wrote it (see (b)).
2. **The brief, "YOUR FILES":** these cover `lib/ui/home/` but not `lib/ui/units/`. The mixin `RunStartWrites`, which lives in `lib/ui/home/home_view_model.dart`, is also used by `UnitRunsViewModel` (`lib/ui/units/unit_view_model.dart`). I changed one constructor default there (Decision 2), or the screen of a unit would date its starts from another clock than its day.
3. **Review of round E, S2:** "a test whose subclass of `DatabaseRunsRepository` aborts a second run from inside `abort` of the first". As written this cannot happen: two runs cannot be in progress together ("One checklist at a time"). The test closes the first run, then starts and aborts the second one, still inside the zone of the first call.

No other sentence of the brief, of the check of the readings or of the map was found false. The places the map and the reviews give were checked: `home_view_model.dart` `startMoment` and the start; `app_day.dart`; `drift_local_database.dart` `saveRunDateTime` and `_insertRun`; `database_runs_repository.dart` `_stoppedByAbortOf`; `run_closer.dart` `cellAgesAtAbort`; `confirmation_screen.dart` `_lastRead`.

## tools/check.sh

- **First run** (on ef391df, clean tree, before any edit): `Formatted 550 files (0 changed)`, `No issues found!`, `10:44 +8865 ~1: All tests passed!` (8865 tests, 1 skip), `coverage: 20634 of 21236 lines = 97.17% (minimum 85%)`, integration on Linux `02:48 +10: All tests passed!`, `PASS`, **exit 0**.
- **Last run** (on 891f566, the last commit, clean tree, no file changed while it ran): `Formatted 550 files (0 changed)`, `No issues found!`, `07:54 +8880 ~1: All tests passed!` (8880 tests, 1 skip, 15 more), `coverage: 20641 of 21243 lines = 97.17% (minimum 85%), 202 files under lib/, 8 excluded`. Integration on Linux: `02:53 +10: All tests passed!`, then `PASS` and **exit 0**.
- Neither run hung, and neither was rerun. The known hang of `sub_steps_test.dart` did not occur.
- `python3 -I tools/gate.py M7`: `M7 CHK-47: 4 test file(s): test/completion/outcomes_test.dart, test/data/db/past_checklist_origin_test.dart, test/data/repositories/past_checklist_head_test.dart …` and `M7: 37 requirements, 0 not proven`. M6: `13 requirements, 0 not proven`. M5: `30 requirements, 1 not proven` (CHK-32, unchanged; it waits for FU13).

## Where

- Worktree: `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_7f56b40c-9bb-1`
- Branch: `answers25-j-date-and-origin`, cut from ef391df.
- Commits:
  - `ee20620` Round J (a), (b): a new run is dated from the same instant as its start; a save of the time alone keeps the origin
  - `36fa4d9` Round J (c): the final confirmation follows a LATER successful read
  - `ef1b362` Round J (d): gates.md, the rows of M7 (CHK-47) and CHK-31
  - `891f566` Round J (e): review of round E, S1 to S4
- `git status --short`: empty.
- `GIT_OPTIONAL_LOCKS=0 git diff --stat ef391df HEAD`:

```
 docs/step-7/database.md                            |   4 +-
 docs/step-7/gates.md                               |   4 +-
 docs/step-7/rules.md                               |   3 +-
 lib/core/dates/app_day.dart                        |   9 +
 lib/data/db/drift_local_database.dart              |  22 ++-
 lib/data/db/local_database.dart                    |  47 +++--
 .../repositories/database_runs_repository.dart     |  27 ++-
 lib/data/repositories/run_starter.dart             |   6 +-
 lib/data/repositories/runs_repository.dart         |  21 ++-
 lib/ui/home/home_view_model.dart                   |  59 +++----
 lib/ui/units/unit_view_model.dart                  |  10 +-
 test/completion/one_at_a_time_test.dart            |  15 +-
 test/completion/outcomes_test.dart                 | 189 ++++++++++++++++++++-
 test/data/db/past_checklist_origin_test.dart       | 154 +++++++++++++++++
 .../repositories/abort_stopped_timers_test.dart    |  51 ++++++
 .../repositories/past_checklist_head_test.dart     |  60 +++++++
 test/data/repositories/r16_abort_age_test.dart     |  74 ++++++++
 test/support/fake_runs_repository.dart             |  21 +++
 test/ui/home/home_run_test.dart                    |  59 +++++--
 test/ui/run_closing/past_sheet_test.dart           |  46 +++++
 test/ui/units/unit_start_test.dart                 |  15 +-
 21 files changed, 792 insertions(+), 104 deletions(-)
```

Untouched: the schema (`schema.drift`), the checklist file format, the kept files, every content sheet, `app-texts.md`, the ARB files, REQUIREMENTS.md, `input_data/`, and every "Arnaud:" or "History:" line.

## The letters

### (a) Review of B, S1: a new run is dated on the day of the same instant as its start. DONE, ee20620

- **Where the one reading is** (Decision 1). The screens read the clock ONCE (`RunStartWrites.startList`: `final startedAt = now();`). They call the new seam method `RunsRepository.startAt(unitId, definitionId, startedAt)`. `DatabaseRunsRepository` takes from that instant the date (`CalendarDate.fromDateTime`), the time (`ClockTime.fromDateTime`) and the moment of the start. It passes the moment to `RunStarter.start(startedAt:)`, then to `NewRun.startedAt` (new, optional). The layer writes it to `started_at` (`_insertRun`; without it, the layer's clock, as before). So the date, the time and `started_at` are one value and cannot differ.
- `startMoment` and its use of `AppDay.today` are gone.
- The clock of the screens: `AppDay.now()` (new) returns one reading of the clock that `AppDay` is built with. `HomeViewModel` and `UnitRunsViewModel` now default their `now` to `day.now` (before: `systemNow`). In the application both are `DateTime.now`. In tests, the start now follows the clock of the application that the test gives.
- `start` (date and time given) is unchanged. The tests and the repository's own checks still use it.
- Tests:
  - `test/completion/outcomes_test.dart`, group "CHK-47 on the run screen", "...LAGS hours behind the clock...". On the real database: `AppDay` reads the day at 23:00 of the day of the fixture. The start comes at 08:15 the next day, through the real `HomeViewModel.startList`. The row is dated the day of the instant, at its time, with `started_at` = the instant and origin `app`. The run screen holds that date. The time is then changed on the run screen. Completed: the two lines show, and the row is `app` on that date.
  - `test/data/repositories/past_checklist_head_test.dart`, group "RunsRepository.startAt": the date, the time and the moment come from the instant whatever the clock of the database reads. The run is `app`, also after a save of the time alone. The cells are checked at the day of the instant (an instant before their installation is refused, and nothing starts).
  - `test/data/db/past_checklist_origin_test.dart`: `NewRun.startedAt` is written whatever the clock of the layer; without it, the clock of the layer.
  - `test/ui/home/home_run_test.dart`: the day of the application lagging hours, on the fake. The call is dated the instant's day, and `startedAts == [instant]`.
- **Faults tried** (each restored from a copy):
  - F-a1: the view model dates from `day.today` again. Caught: the outcomes "LAGS" test (`Expected: 2026-12-07, Actual: 2026-12-06`), and three tests of `home_run_test.dart`.
  - F-a2: `startAt` passes no `startedAt`. Caught: the head test, and the outcomes "LAGS" test (`started_at`).
  - F-a3: the layer ignores `NewRun.startedAt`. Caught: the layer test and the head test.

### (b) Review of B, S2: the origin is decided again only when the date written differs from the date stored. DONE, ee20620

- `saveRunDateTime` now also reads `run_date` in its transaction. When the date written equals the date stored, it writes no `origin` (`Value.absent()`); otherwise it is decided by `RunOrigin.ofRunInProgress` as before. That function stays the one decider. A scanned run keeps its origin as before.
- What is left is said in the comment of `RunOrigin.ofRunInProgress`, in `LocalDatabase.saveRunDateTime`, in `RunsRepository.saveDateTime`, in `docs/step-7/database.md` ("The origin of a run in progress follows its date") and in a new bullet of `docs/step-7/rules.md` 2.8. What is left: after a move east, a diver who CHANGES THE DATE has the date he types compared with the day of the start as the phone reads it now. The day of the start as he knew it, typed back after another date, makes the run `typed`.
- Tests:
  - Layer, `past_checklist_origin_test.dart`, new group:
    - the move east (an untouched run stays `app` at a save of the time alone, and completes `app` with its hash verified);
    - the clock of the phone (a run written as the version before this round dated it, from a lagging day; a save of the time alone keeps it `app`);
    - a run moved to an earlier day stays `typed` when only its time changes, and the UPDATE of a time-only save holds `run_time` and no `origin`;
    - THE LIMIT (a date changed after the move east).
  - Run screen, `outcomes_test.dart`: two tests, the move east and the change of the clock. Each is a run dated the day before the day of its start as the phone reads it, never changed by the diver. Only its time is changed on the screen. Completed: the two lines, `app`, the new time stored. These two tests use the same setup on the screen: the process cannot change its time zone or its clock. One more test: an earlier day typed, then only the time changed, gives neither line and `typed`.
- **Fault tried:** the date check removed. Caught: three layer tests, and the two screen tests "move east" and "clock". The test "earlier day, then the time" stays green, as it should: it is `typed` either way.

### (c) Review of B, S3: the final confirmation follows a LATER successful read. DONE, 36fa4d9

- `test/ui/run_closing/past_sheet_test.dart`, two tests. The run is read as app, then read again as typed after a `DataChange`. It is completed while another screen is on top. Once back: neither line. The reverse (typed, then app): the two lines. The reminder list shows in both.
- **Fault tried:** the reviewer's F4 (`_lastRead ??= state`, the first read kept). Both new tests fail.

### (d) Review of B, S4, and review 2 of B, S-e: docs/step-7/gates.md. DONE, ef1b362

- Row M7: "...the two closing lines after a completion only, and not for a past checklist typed by hand (CHK-47: ...)", naming the four files that name CHK-47.
- Row CHK-31: "which holds the rule of question R4 as his answer to FU2 settles it (docs/step-7/questions-for-arnaud.md, line 61: "a", the age of a cell judged on the date written on the checklist)". Line 61 was checked: `- Arnaud: a`. The group of `warning_dates_test.dart` names FU2 at lines 713 and 735.
- Only those sentences changed.

### (e) Review of E, S1 to S4. DONE, 891f566

- S1: `r16_abort_age_test.dart`, the reviewer's probe T7. A reading of the OLD cell 1 is typed, then cleared, then the run is aborted.
  - The cell values are `R11 C1 1 null null` and `R10 V5 2 null null`.
  - At R10: only the age of cell 2, as the screen showed it.
  - Everything but R10 equals the same run aborted as before R16.
  - About the cleared row of cell 1: the causes `cellAge` and `cellManufactureDateMissing`, once each. The hash verifies.
  - **Fault tried:** the reviewer's F3 (only a value with a number counts as read). It fails the new test and the older unit test of `cellAgesAtAbort`.
- S2: `abort_stopped_timers_test.dart`, `_AbortsAnotherInside`. The abort of the first run (through `abortWithStoppedTimers` with R35) closes it, then starts a second run whose R35 the diver stopped half way, and aborts it inside the same zone. The second run keeps its `timedTestStopped` on R35. The first records none.
  - **Fault tried:** the reviewer's F6 (the run key ignored). The new test fails.
- S3: `docs/step-7/database.md`, the `RunCloser` paragraph: "its warnings are recorded as for a completion (...), but for what rules.md, 2.8, says an abort records otherwise: "An abort before any reading" (also after some readings, FU7) and "A timer that the abort stopped" (FU11)."
- S4: `docs/step-7/rules.md` 2.8, "The limit": "once that dialog is gone, for any reason ("Back to the checklist", or the application closed), ...".

### Existing tests corrected (wrong lines only; no assertion weakened)

Each of these asserted the behaviour that (a) orders changed: the date from `AppDay.today` and the time from another clock.

- `test/ui/home/home_run_test.dart`: the test "the day of the application on another day than the clock of the start (a test clock): the day of the application (decision D43 (k)), as before" called `startMoment`, which is gone. It is replaced by the lagging test above, which asserts the opposite, as S1 orders.
- `test/ui/home/home_run_test.dart`, "CHK-04: one touch starts the list on the DEFAULT unit...": the time came from `DateTime.now()` before and after the touch. It is now exactly the time of the clock of the application (`_now()`), and `startedAts == [_now()]` is added. Description updated.
- `test/ui/units/unit_start_test.dart`, "CHK-04: the starts of the unit...": the same change.
- `test/completion/one_at_a_time_test.dart`, "CHK-05, and the setting asked before the first start...": the same change (`head.time` is now exactly `ClockTime.fromDateTime(_now())`).

## Texts and blocks of the sheet

None. No text of the application, no ARB key and no block of `docs/content/app-texts.md` was touched.

## What a diver sees, before and after

- Before:
  - A run started from a home screen left open across midnight was dated the day before, at 00:00 or at the time of the start. A home screen kept in front during a change of time zone did the same.
  - Its first save of the date or of the time then made it a "past checklist typed by hand", and the two closing lines "Always perform a bubble check." and "Always know your PO2!" were not shown.
  - After a flight east, a save of the time alone of a run started late in the evening hid them too.
- After:
  - A new run always carries the date and the time of the moment the diver touched Start, as the phone reads them.
  - Changing only the time never changes whether the two lines show.
  - A run whose date the diver moved to an earlier day stays a past checklist when he then changes only its time: no lines, as before.
  - Nothing else changes on any screen.

## FOR THE DEVICE TESTER

Take a picture of the screen after the completion each time.

1. Open the home screen just before midnight and leave it in front, the screen on, until after midnight. Touch Start: the run shows the new day and the current time. Complete: the two lines.
2. Start a run, change only its time (keep the date), complete: the two lines.
3. Start a run, type yesterday in its date, then change only the time, complete: no lines, "Done".
4. If the phone allows a change of time zone by hand: start a run late in the evening, set the zone a few hours further east, change only its time, complete: the two lines.
5. As in 4, after the change of zone, type another date and then the date of the start back, complete. Expected as built (THE LIMIT): no lines. Note what the run shows.
6. Start a run from the screen of a unit (not home): its date and time are those of the touch.
7. The round B cases (its report, FOR THE DEVICE TESTER) still apply.

## Decisions taken (engineering, decision D20)

1. **The one reading crosses the seam through a new method, `RunsRepository.startAt`.** The other ways would have broken a rule:
   - an optional parameter on `start` would change the signature of an existing seam method;
   - a zone value would be hidden from the reader;
   - the layer could date the run from its own clock, but `start` dates hundreds of test runs on given days.
   - Round E added `abortWithStoppedTimers` the same way. `start` keeps its signature and meaning. Only `DatabaseRunsRepository` and the fake implement the seam; no test class overrides `start`.
2. **The clock of a start is the clock of the screens (`AppDay.now`).** `HomeViewModel` and `UnitRunsViewModel` default `now` to `day.now`. In the application it is the same clock (`DateTime.now`). In tests, the start follows the clock the test gives the application, as its day already did. This needed one constructor of `lib/ui/units/unit_view_model.dart` (outside "YOUR FILES", see the first section) and no change in `lib/app.dart` or `unit_screen.dart`.
3. **`started_at` is the instant of the screens; `last_changed_at` stays the layer's clock**, as every write.
4. **The comparison in `saveRunDateTime` is on the parsed date** (`_date(stored) != date`), not on text.
5. Of the review's two options for S1, `started_at` from the instant was chosen. "`startMoment` takes the instant's day when it is later" would still use two readings of two clocks.

## What I did not do

- `lib/ui/run_closing/completed_screen.dart`, line 149, says "the layer decides it at each save of the date". Since (b), it decides at each save that changes the date. That is not my file; the change is one word ("that changes the date").
- `lib/data/repositories/run_view.dart`, the comment of `HowEntered.typedByHand` ("a run whose date is an earlier day than the day it was started"): since (b), "as last decided when its date changed". It is a seam file and its meaning did not change, so I left it.
- From D132 (e), the points of review D (S1, S2, S3) and of review 2 of H (point 1) are not in this round's brief, so they are not done.
- No Android build and no device was started.
- I did not read the map's sections on FU1 to FU6, FU9 and FU10: they are not in this round.

## Questions for Arnaud

None. Every point of this round is engineering (decision D20), and FU12 to FU18 are already asked. The limit after a move east, written above, is a fact of the built rule, not a new question. If the main session wants it, it fits beside FU18 (a) when that question is next put to him.
