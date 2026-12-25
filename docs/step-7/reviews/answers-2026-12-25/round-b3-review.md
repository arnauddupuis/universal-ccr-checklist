# Round B of his answers of 2026-12-25 (FU8 / CHK-47, FU2, FU10): review 3 (after the second correction, decision D131 (c))

What I reviewed: branch `answers25-b-past-checklist`, the range 779d542..1520565 (1b60cd2, 6f343dc, 606a0aa, f5b18c5, and the second correction f221869 and 1520565). Read in my own worktree `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_dd45e430-132-4`, detached at 1520565 (the top-level path gave that worktree, the short head gave 1520565). Probes and faults were run in one copy of that tree in my scratch folder `/home/arnaud/.claude/jobs/1e84495a/tmp/r25-b-review-3/copy`, which is deleted now. Nothing was written in the main tree or in another worktree.

## Sentences of the brief or of the implementer report that the code proved false

1. **The brief: "A run whose date was never moved to an earlier day stays as today and shows the two lines".** Not always, under the rule D131 (c) as built. The implementer says so first in his report, and my probe PL4 confirms it on the real database. `startMoment` (lib/ui/home/home_view_model.dart:262-271, called at line 367) dates a new run with `AppDay.today` whenever `AppDay` lags by more than `AppDay.afterMidnight` (1 s) after midnight. `started_at` is written from the clock of the layer. Probe PL4: instant 2026-01-03 00:00:05, `today` still 2026-01-02. The run is dated 2026-01-02 00:00 and starts `app`. A save of the TIME ALONE then makes it `typed`, so its two lines would be hidden, although the diver never moved the date. The window is a few seconds after midnight, and only when the timer of `AppDay` fires late. A change of time zone to the east with `AppDay` stale (it does not follow a change of zone until the next resume or midnight) gives the same thing. The file is outside the round, and the implementer listed it. It goes under "Should" below (S1).
2. **Implementer report: "the code is simpler than at 606a0aa ... only one function in the layer".** True. I verified it: `lib/ui/run/` has no change against 779d542. No `settledFrom`, `_typedFrom`, `_stored`, `_settleTyped` or focus node is left (a grep of lib/, test/ and docs/step-7 finds none). There is ONE function, `RunOrigin.ofRunInProgress` (lib/data/db/local_database.dart:199). The only writer is `saveRunDateTime` (lib/data/db/drift_local_database.dart:939-980). The only reader for the screens is `closingLinesShownFor` (lib/ui/run_closing/completed_screen.dart:155-156). The head is mapped in one place (database_runs_repository.dart:840-844). `RunHead` has one constructor in lib/.

Everything else I checked in the implementer report held: the check, the count of tests, the gate output, the S-c interceptor test, the M3 correction, and the removal of `run_date_settled_test.dart`.

## Verdict: merge

The three "Must" points of review 2 are corrected, and each is held by a test (details below). I found no path where the two closing lines are hidden for a run whose stored date is NOT on an earlier day than the day of its start, or shown for one whose date is. That holds for typing digit by digit, for the calendar (later day, the day of the start, an earlier day, cancelled), for both together, after the background and a reopening, after a failed read, after a refused text, and with a completion touched at once. I probed the real database and the run screen, and the time zones UTC+14, UTC-11, Europe/Paris and the machine's America/Los_Angeles. The two edge cases of sentence 1 follow from the rule that the brief prescribes (the day of the start read in the zone of the phone at the save). The implementer documented them, and the code that causes the midnight one is outside the round. They go under "Should be corrected (later)", for the main session.

## tools/check.sh (run once, first, on the clean detached tree)

- The status of the tree (short form) before: empty.
- Run as `TMPDIR=<scratch>/tmp timeout 3000 tools/check.sh` in the background. It did not hang and was not rerun.
- `Formatted 545 files (0 changed)`, `No issues found!`, `08:38 +8791 ~1: All tests passed!` (8791 tests, 1 skip), `coverage: 20582 of 21184 lines = 97.16% (minimum 85%), 202 files under lib/, 8 excluded`, integration on Linux `03:12 +10: All tests passed!`, `PASS`, **exit 0**.
- The status after the check: empty. Probes and faults lived only in the scratch copy, which is deleted. The status at the end: empty.
- `python3 -I tools/gate.py M7`: `M7 CHK-47: 4 test file(s): test/completion/outcomes_test.dart, test/data/db/past_checklist_origin_test.dart, test/data/repositories/past_checklist_head_test.dart …` and `M7: 35 requirements, 0 not proven`. The tests that name CHK-47 prove it. Each quotes REQUIREMENTS.md line 172 ("They are not shown when a scanned sheet or a past checklist typed by hand is validated: it is a past sheet."). They complete a run through the screens on the real repository (outcomes_test), or hold the layer (origin_test, head_test).
- Not run: the device part of the gate of M7 (`integration_test/outcomes_test.dart` on Android). See "FOR THE DEVICE TESTER".

## The "Must" points of review 2, checked against the code

- **M1 (the calendar after a typed earlier date).** Corrected by the rule itself: the calendar pick is one more save, and the last save decides. Held by the outcomes test "probe PA" (a later day). My probes PS1 (the day of the start picked: app, lines), PS3 (the calendar cancelled: typed, no lines) and PS4 (two days earlier picked: typed) all pass.
- **M2 (the background, then the process ended).** Corrected: the earlier date is stored with `typed` in the same UPDATE, so nothing waits for a settle. Held by the outcomes test "probe PC". My PS6: typed, the screens taken down, the file reopened, then the date brought back to the day of the start. The run is `app` and `closingLinesShownFor` gives true.
- **M3 (the confirmation after a failed read).** Corrected: `linesShown: _linesShown(_lastRead)` (confirmation_screen.dart:288). `_lastRead` is set only from a `ScreenReady` (line 143). This is held by the new past_sheet test (probe PG) and by the implementer's fault F4.
- S-a: held by the outcomes test with a refused text. The stored date decides, and it is the date read back. S-b and S-f: moot (that code is gone). S-c: taken, with the interceptor test in past_checklist_origin_test. S-d: the implementer's argument holds. The origin is computed in the same UPDATE from the date written, so the stored origin always matches the stored date. A jump-back can at worst save a date the diver did not mean, which is a matter for the device, not for the origin. My PS5, a completion touched at once while the date write was in flight, found the screen and the store in agreement: stored 2026-12-04 `typed`, no lines.

## Must be corrected before the merge

None.

## Should be corrected (later)

- **S1. The midnight lag of `startMoment` now flips a run to typed** (sentence 1, probe PL4). Where: lib/ui/home/home_view_model.dart:262-271 and 367 (not a file of this round). Before D131 (c), a run dated the day before at 00:00 was only a wrong date. Now its first save of the date OR of the time makes it `typed` and hides the two lines. What to do (engineering, decision D20): date a new run on the day of the SAME instant as `started_at`. For example, `startMoment` could take the instant's day whenever it is later than `AppDay.today`, not only within 1 s. Or the layer could write `run_date` from its own clock when the screen passes the day of the application, so the two can never differ at the start. Add a test that a run started with `AppDay` lagging stays `app` after a save of the time alone. The main session decides who does it.
- **S2. A change of time zone to the east makes an untouched run `typed` at its next save of the time** (documented in the comment of `RunOrigin.ofRunInProgress`, local_database.dart:181-198, and held by its test). This follows from the brief ("its day is read in the time zone of the phone at the moment of the save"). A cheap way to narrow it without a second decider: in `saveRunDateTime`, recompute the origin only when the date written differs from the stored `run_date`, and keep the stored origin on a save of the time alone. The function stays the one decider. A save that changes the date is still decided by date and start. Decide whether it is worth it. In the same vein, `AppDay` does not follow a change of time zone while the application stays in front (lib/core/dates/app_day.dart), which feeds S1 too.
- **S3. No test holds that the confirmation follows a LATER successful read for the lines.** My fault F4 (keep only the first read in `_lastRead`) passes all the files of the round. Only an older test of the refusal reset catches it (test/ui/run_closing, "the next read of the run forgets it ... (review of task C, outcomes, Should 1)"). Add to past_sheet_test: a run read as `app`, then a DataChange whose read says `typed`, then a completion with another screen on top: neither line. And the reverse.
- **S4. docs/step-7/gates.md, row M7 (line 30), does not name CHK-47.** It says "the two closing lines after a completion only". The brief says gates.md "says what proves CHK-47". The proof is in `test/completion/outcomes_test.dart`, which the row names, so the gate holds, but the row should say "and not for a past checklist typed by hand (CHK-47)". Not the implementer's file: the main session or a documenter does it. S-e of review 2 (row CHK-31, line 46) is still open, as before.
- **S5. A reading note for the main session (not a question I ask).** check-of-the-readings.md (FU8, point 3) reads his "a" as "an earlier day than the date it had". D131 (c) replaces that reference with the day of the start. In one case the two differ and FU18 (a) does not cover it: a date moved to a later day, then to a less late day that is still after the day of the start (probe PL5). As built, that is `app` with the two lines, the safe side. If the main session wants his word on it, FU18 (a) could be widened when it is next put to him. Nothing to change in the code.

## Probes (written in the scratch copy, run, deleted; never kept)

Layer probes, on the real database (a probe file in test/data/db of the copy, clock in local time):
- **PL1, midnight**: started 23:59:59 on 2026-01-02 and dated that day. Saved at 00:00:01 the next day with the same date: `app`. With the next day as date: `app`. With the day before: `typed`. Right.
- **PL2**: started exactly at local midnight. The day before gives `typed`, the day itself `app`. Right.
- **PL3**: started 1 ms before local midnight, so the day of the start is the 1st and the fixture dates the run the 2nd. The 1st gives `app`, the 31st `typed`. Right: the day of the start, not the date at the start, is the reference.
- **PL4, the midnight lag** (S1): `startMoment(2026-01-03 00:00:05, today 2026-01-02)` gives 2026-01-02 00:00. Within the 1 s margin it gives 2026-01-03. The run started `app`, and after a save of the time alone it is `typed`.
- **PL5**: a later day, then a less late day: `app`.
- **PL6**: a completed `app` run refuses a new date, stays `app`, and its hash verifies.
- PL1 to PL6, past_checklist_origin_test, past_checklist_head_test and past_sheet_test were run again with `TZ=Pacific/Kiritimati` (UTC+14), `TZ=Pacific/Pago_Pago` (UTC-11) and `TZ=Europe/Paris`: 29 tests passed each time. I first checked that the test process honours TZ (it printed `+14 14:00:00`). The CHK-47 tests of outcomes_test (11) passed in UTC+14 and in UTC-11.

Run screen probes, on the real repository and the real screens (added to the CHK-47 group of `test/completion/outcomes_test.dart` in the copy only):
- **PS1**: an earlier day typed, then the calendar, the day of the start picked: the two lines, `app`. Pass.
- **PS2**: an earlier day typed, then the time changed to 06:07: no lines, `typed`. Pass.
- **PS3**: an earlier day typed, then the calendar cancelled: no lines, `typed` on the earlier day. Pass.
- **PS4**: an earlier day typed, then two days earlier picked in the calendar: no lines, `typed`. Pass.
- **PS5**: an earlier day typed and the completion touched at once, without waiting for the save. The store and the screen agree: stored 2026-12-04 `typed`, no lines. Pass.
- **PS6**: an earlier day typed, the screens taken down, the file reopened: `typed`. Then the date brought back to the day of the start: `app`, and `closingLinesShownFor` gives true. Pass.

## Faults planted (in the scratch copy; each restored from the pristine worktree file)

Run against past_checklist_origin_test, past_checklist_head_test, past_sheet_test and my layer probe, unless said otherwise.

| Fault | Where | What caught it |
|---|---|---|
| F1: the day of the SAVE (`_now()`) used instead of `started_at` | drift_local_database.dart:972 | origin_test "a run started one evening ... is app and closes app", the head_test sequences and the head test of CHK-47 |
| F2: the completed screen always shows the lines (`linesShown: true`) | completed_screen.dart:130 | past_sheet_test "CHK-47 ... the screen after the completion shows neither ..." |
| F3: the scanned exception removed (a scanned run gets app or typed) | drift_local_database.dart:965 | origin_test "a scanned run keeps its origin whatever its date" |
| F4: `_lastRead` kept from the FIRST read only | confirmation_screen.dart:142 | NOTHING in the files of the round. Only the older confirmation test of the refusal reset (test/ui/run_closing). This is S3 |
| F5: the day of the start read 12 h earlier (a zone-like shift) | local_database.dart:203 | the function tests (earlier day; the west limit), my PL2, and the head test |

## FOR THE DEVICE TESTER

Take a picture of the screen after the completion each time.
1. Type yesterday in the date field, leave the field, complete. Expected: no lines, "Done" only.
2. Type yesterday, then correct it back to today digit by digit, complete. Expected: the two lines.
3. Type yesterday, open the calendar, pick today, complete. Expected: the two lines. Do it again but pick the day before yesterday. Expected: no lines.
4. Type yesterday, open the calendar, Cancel, complete. Expected: no lines.
5. Type yesterday with the keyboard up, go HOME, force-stop, open the run again, complete. Expected: no lines.
6. Type yesterday, then change only the time, complete. Expected: no lines.
7. A run started today with its date untouched and its time changed: the two lines.
8. The jump-back (S-d of review 2): type a date quickly digit by digit, and watch whether the text goes back for a moment. Note the date the run shows after.
9. After a typed run, a reminder list that follows the checklist is still shown.

## Other checks

- No change to the schema (schema.drift untouched; the dump step of the check passed), to the file format, to `input_data/`, to a content sheet, to an ARB file, to app-texts.md, or to any "Arnaud:" or "History:" line. The diff stat 779d542..1520565 lists none of them. The tie test and the draft-mark test are untouched.
- Closed runs: the hash holds the origin (review 2's F5). The migration and seeding tests of the kept files passed in the check. A closed run refuses a new date and keeps its origin (origin_test, PL6).
- FU8 is not used for anything about cells or ages: a grep of `howEntered`, `HowEntered` and `RunOrigin.typed` in lib/ finds only the layer, the mapping of the head and `closingLinesShownFor`.
- FU2 and FU10: lib/ changed in comments only (runs_repository.dart, confirmation_screen.dart). FU2 has one new test at an abort (r16_abort_age_test.dart). The renamed tests of warning_dates_test, runs_repository_closing_test, abort_cancel_test and confirmation_test lost no assertion. `run_screen_test.dart` is back byte for byte to 779d542.
- The reminder lists stay outside `if (linesShown)` (completed_screen.dart:204-219). past_sheet_test holds that they stay shown for a typed run (FU18 (b)).
- docs/step-7/database.md states the new rule. rules.md had no sentence of the old rule, and its FU2 note is true.

## What I did not review

- The device part of the gate of M7, and any screen on a phone.
- The other rounds of this workflow (E, H) and their files.

## Questions for Arnaud

None. FU18 (a) and (b) are already asked. S1 to S4 are engineering (decision D20), and S5 is a note on the wording of FU18 (a) for the main session.
