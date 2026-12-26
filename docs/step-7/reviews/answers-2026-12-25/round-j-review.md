# Round J of his answers of 2026-12-25: review 1

Reviewer checkout: /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_7f56b40c-9bb-3, detached at 891f566 (git rev-parse --show-toplevel = that worktree; git rev-parse --short HEAD = 891f566). Commits read: ef391df..891f566 of answers25-j-date-and-origin (ee20620, 36fa4d9, ef1b362, 891f566).

## Sentences of the brief or of the implementer report that the code proved false

None new. I checked the implementer first sentence (the brief, (b), "a change of the phone clock") and it holds: started_at is written once at the start, so a clock changed AFTER the start changes nothing in RunOrigin.ofRunInProgress; an untouched run could turn typed through the clock only together with the old dating from AppDay.today, which (a) removes. His two other remarks also hold: lib/ui/units/unit_view_model.dart (outside "YOUR FILES") needed one constructor default because the mixin RunStartWrites serves it too; and the S2 test of round E cannot have two runs in progress at once, so it closes the first and then starts and aborts the second inside the zone of the first call (my fault F7 proves the test catches the run key being ignored).

## Verdict: MERGE

## tools/check.sh (run once, first, on 891f566, nothing changed while it ran)

- git status --short before: empty.
- Formatted 550 files (0 changed); No issues found!; 07:45 +8880 ~1: All tests passed! (8880 tests, 1 skip); coverage: 20641 of 21243 lines = 97.17% (minimum 85%), 202 files under lib/, 8 excluded; integration on Linux 04:11 +10: All tests passed!; PASS; exit 0.
- No hang of sub_steps_test.dart; not rerun.
- git status --short after: empty.
- python3 -I tools/gate.py M7: "M7: 37 requirements, 0 not proven". M5: "30 requirements, 1 not proven" (CHK-32, waits for FU13, unchanged).
- python3 -I -B tools/content/sheet.py check docs/content/app-texts.md: only the known infos (check 17, Q14, Q24). The round touches no ARB file, no block of app-texts.md, no content sheet, no schema.drift, no input_data, no REQUIREMENTS.md (git diff --stat of those paths: empty). No Arnaud: or History: line touched.

## Must be corrected before the merge

None.

## Should be corrected (later)

- S1. Comments that still say the origin is decided at every save of the date (now: at every save that CHANGES the date). lib/ui/run_closing/completed_screen.dart line 149 ("the layer decides it at each save of the date"): make it "at each save that changes the date". lib/data/repositories/run_view.dart, the comment of HowEntered.typedByHand (about line 122): add "as decided when its date last changed". test/data/db/past_checklist_origin_test.dart lines 24-26, the file header ("the layer writes it in the same UPDATE as the date at every save, so the last save decides"): the same correction. The implementer listed the first two himself.
- S2. The date named in a refused start is not tested under a lagging day of the application. lib/ui/home/home_view_model.dart lines 367-371 give RunStartRefused the day of the instant (right: the cells were checked at that day). My fault F6 (that date put back to day.today) fails no test of test/ui/home/ nor test/ui/units/unit_start_test.dart. To do: one test in test/ui/home/home_run_test.dart with an AppDay lagging and a RefusedCellsAtDate outcome: the sentence runStartRefusedCells names the day of the instant.
- S3. RunsRepository.startAt with a UTC DateTime would date the run from UTC fields while ofRunInProgress reads started_at in local time (lib/data/repositories/database_runs_repository.dart lines 350-352). Not reachable in the application (the clock is DateTime.now, local; app.dart line 214 and start_up.dart give no other clock), but one line closes it: take CalendarDate and ClockTime from startedAt.toLocal(), or assert that startedAt is not UTC. My fault F2 (dating from toUtc) is caught here only because the machine runs in PST; on a machine in UTC no test would see it.
- S4 (for the record, not of this round). After a move WEST, a date moved back by one day reads as the day of the start and the run stays app (my multi-process probe W, below). This is the limit written in the comment of RunOrigin.ofRunInProgress since round B, not changed by this round. It does not need a question: it is a fact of the built rule, to keep beside FU18 (a) when that is next put to him, as the implementer says of the east limit.
- S5 (for the record). THE LIMIT after a move EAST holds also for a diver who only EDITS the date field and puts the same date back: the field saves each valid date typed on the way (round B, "a date typed digit by digit"), so a passing date changes the stored date and the final date is then judged against the day of the start as the phone reads it now (one day later): typed. The brief anticipated this limit; it is written in the comment, rules.md 2.8 and database.md. Device tester case 5 below.

## My probes (written in a copy of the checkout in my scratch folder, never committed, deleted)

In process, on the REAL database (RunsFixture over the shipped files, started through the real HomeViewModel.startList with the default clock of AppDay):
- P1a, the day of the application at 23:59:59, the start at 00:00:02 the next day (beyond the old 1 s margin): dated the next day 00:00, started_at = the instant, app; time alone saved twice, the database closed and opened again, time saved, time cleared: app, HowEntered.inApplication; date to a later day and back: app. PASS.
- P1b, a lag of two days: the same. PASS.
- P1c, the day of the application AHEAD of the clock (clock set back while in front): dated the day of the instant, app, the same sequence. PASS.
- P1d, no lag, 23:59:59: the same. PASS.
- P2, date moved to an earlier day: typed; reopen; time alone twice and time cleared: typed, HowEntered.typedByHand; another earlier day: typed; back to the day of the start: app (decision D131 (c), FU18 open). PASS.
- P3, a date save refused for the cells (before the installation day): origin and date unchanged. PASS.

Across processes, with a real change of time zone (TZ set per process, the same database file; each process is "the application ended and opened again"):
- E (east): started in America/Los_Angeles at 2026-12-10 23:30 through startAt: date 2026-12-10, app. In Asia/Tokyo (the start reads 2026-12-11 16:30): time alone 23:45, then time cleared: app; next process, time alone 09:00: app; next process, date to 2026-12-11: app, then back to 2026-12-10 with a time: typed (THE LIMIT, as documented).
- W (west): started in Los_Angeles at 2026-12-10 00:30. In Pacific/Honolulu (the start reads 2026-12-09 22:30): time alone: app; date to 2026-12-09: app (S4, the old limit); date to 2026-12-08: typed. Back in Los_Angeles: time alone: typed; date back to 2026-12-10: app.
- No path found where a run whose date the diver never moved becomes typed, nor where a date moved to an earlier day (beyond the documented west limit) stays app, nor where a typed run turns app on a save of the time alone.

Read in the code: one decider only (RunOrigin.ofRunInProgress; grep of lib: RunOrigin.typed appears only there; startRun is always given app by the repository); RunsRepository.start is no longer called by any screen (only startAt, from RunStartWrites); the clock of AppDay in the application is DateTime.now.

## My faults (each planted in the copy, the file restored from a copy; the copy lib equal to the checkout lib at the end)

- F1: saveRunDateTime decides again only when the new date is EARLIER than the stored one. Caught: 3 layer tests of past_checklist_origin_test.dart, 1 of past_checklist_head_test.dart, 9 of outcomes_test.dart, my P2.
- F2: startAt dates the run from startedAt.toUtc(). Caught (on this PST machine): the startAt test of past_checklist_head_test.dart, the outcomes "LAGS" test (Expected 08:15, Actual 16:15), my P1a, P1b, P1d. See S3.
- F3: UnitRunsViewModel back to the clock DateTime.now instead of day.now. Caught: 3 tests of test/ui/units/unit_start_test.dart.
- F4: the guard of a scanned run removed from saveRunDateTime. Caught: "a scanned run keeps its origin whatever its date" in past_checklist_origin_test.dart.
- F5: ofRunInProgress reads the day of the start in UTC. Caught: the unit test of the function, 2 tests of past_checklist_head_test.dart, my P1d.
- F6: the date of a refused start back to day.today. NOT CAUGHT by test/ui/home/ nor unit_start_test.dart (S2).
- F7 (the reviewer of round E F6, checked again): the run key of the zone value ignored. Caught: the new test "the guard of the zone value" of abort_stopped_timers_test.dart.

## FOR THE DEVICE TESTER

The implementer list (his report, "FOR THE DEVICE TESTER", 1 to 7) stands; a picture after each completion. Add:
- 8. From the screen of a UNIT, the home screen of the application left open across midnight (or the zone changed while in front): the run carries the new day and the time of the touch.
- 9. After a change of zone to the east (as his case 4), only EDIT the date field (delete one digit, type it back): expected as built, THE LIMIT, no lines. Note what the screen shows while typing.
- 10. After a change of zone to the WEST of a run started just after midnight: type the day before in its date, complete: expected as built (S4), the two lines. Note it.

## What I did not review

The device; the screens of round B beyond the tests named here; FU12 to FU18 (open). I did not read the sections of the map on FU1 to FU6, FU9, FU10.

## Questions for Arnaud

None.
