# Round B of his answers of 2026-12-25 (FU8 / CHK-47, FU2, FU10): review 1

Reviewed: branch `answers25-b-past-checklist`, commits 779d542..606a0aa (1b60cd2, 6f343dc, 606a0aa), read in my own worktree `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_17a48362-505-6`, detached at 606a0aa as the brief asked (my worktree was clean; that detach is the only write of the repository I made).

## A sentence of the brief or of the implementer report that the code proved false

1. Implementer report, "What a diver sees ... The same after as before: ... A date moved to a later day", and the brief, "a later day is NOT one": in the app as built, a date that the diver moves only to a LATER day (or leaves on the same day) can still make the run "a past checklist typed by hand" for good, and hide the two closing lines. The date field reports every valid date that the text passes through while it is edited, and the run screen saves each one (lib/ui/run/run_rows.dart:885-889, `_dateChanged` then `_save`; the write queue keeps every write, lib/ui/run/run_write_queue.dart:35-38). The field documents the contract that this round breaks: lib/widgets/date_field/date_field.dart:148-151, "It is called with every valid date the text passes through while the diver edits it ... A caller must never tie anything irreversible to one call: the next keystroke can replace the date or refuse the text." Probes P5 and P1 show it: from 2026-11-30 to 2026-12-01, day first, the field reports 2026-11-01 then 2026-12-01; the layer then holds the run `typed` with a final date later than the one it had. The implementer saw it (its "FOR THE DEVICE TESTER", 5) and called it "what FU18 (a) decides"; FU18 (a) asks about a diver who changes the date to an earlier day and then back, not about a keystroke the diver never meant as a date.
2. Comment in lib/data/repositories/runs_repository.dart:273-276 (doc of `complete`): it quotes "abort or cancel is the only way out, as today" as his answer at line 93. Line 93 of docs/step-7/questions-for-arnaud.md is "- Arnaud: b"; the quoted words are option b of the question, line 91. Minor (S3).

No other sentence was proved false. Verified true: one function decides (`RunOrigin.afterDateChange`, lib/data/db/local_database.dart:154-185, its comment names FU18 (a)); the origin is written in the same single UPDATE as the date, inside the transaction of `_writeOfRun` (lib/data/db/drift_local_database.dart:936-970; `_write` runs `_db.transaction`, lines 149-158); no schema change; the reminder lists stay shown (completed_screen.dart: `RemindersAfterCompletion` is outside `if (linesShown)`); nothing about cells or ages reads the origin (grep of `RunOrigin.` and `howEntered` in lib: only the layer, the head mapping and `closingLinesShownFor`); no lib behaviour changed for FU2 or FU10 (comments only); no text, ARB key, block of app-texts.md, "Arnaud:" or "History:" line touched; no test of an earlier round weakened (the diffs of earlier test files are test names, plus `howEntered` carried in two test copies of a head).

## Verdict: do not merge yet

Because of M1 (a path where the two closing lines are hidden for a run whose date the diver never moved to an earlier day). Everything else stands.

## tools/check.sh

- Status of the tree before: empty.
- First run (TMPDIR in my scratch): format "Formatted 545 files (0 changed)", analysis "No issues found!", then the KNOWN hang of `test/ui/run/sub_steps_test.dart` ("FIELD-16 ... the completion is stopped while the sub-step whose tick is mandatory is not answered ...": "TimeoutException after 0:10:00.000000: Test timed out after 10 minutes.", at `12:15 +8771 ~1 -1`). I stopped that check (its processes only) and ran it again on the clean tree after my probes and faults.
- Second run, on 606a0aa, clean tree: `06:52 +8776 ~1: All tests passed!` (8776 tests, 1 skip allowed), `coverage: 20575 of 21180 lines = 97.14% (minimum 85%), 202 files under lib/, 8 excluded`, integration on Linux `02:48 +10: All tests passed!`, `PASS`, **exit 0**.
- Status of the tree after: empty.
- `python3 -I tools/gate.py M7`: `M7 CHK-47: 4 test file(s): test/completion/outcomes_test.dart, test/data/db/past_checklist_origin_test.dart, test/data/repositories/past_checklist_head_test.dart ...`; last line `M7: 35 requirements, 0 not proven`. The tests that name CHK-47 do prove it on the paths they take (layer, repository, real screens after a date changed through the repository); see S5 for the path they miss.
- Not run: the device part of the gate of M7 (`integration_test/outcomes_test.dart` on Android) and the device cases below.

## Must be corrected before the merge

**M1. An edit of the date by typing can make a run "typed" for good, though the date the diver settles on is not earlier.** Where: lib/ui/run/run_rows.dart:885-889 (each `Parsed` of the date field is saved), with lib/data/db/drift_local_database.dart:945-968 and lib/data/db/local_database.dart:179-185 (each save decides the origin against the date stored just before, and `typed` is never undone). The contract broken: lib/widgets/date_field/date_field.dart:148-151 (quoted above). Cases: a run started at 23:50 on 2026-11-30 and corrected after midnight to 2026-12-01 by editing the day first passes through 2026-11-01 (P5); a one-digit typo in the year or month corrected at once (2026, 2025, 2026). Result: no "Always perform a bubble check." and no "Always know your PO2!" after a checklist run today. REQUIREMENTS.md line 172 hides them only for "a past checklist typed by hand"; his "a" (questions-for-arnaud.md line 85) is "as soon as you change its date to an earlier day", which a keystroke on the way to a later or the same date is not. What to do (engineering, decision D20; the main session chooses): decide the origin on a date the diver commits (a date picked in the calendar; the field losing the focus or its action key; at the latest at the completion), compared with the date the run had when that edit began; keep saving each keystroke for durability without letting it decide the origin (for example a parameter of `saveRunDateTime`, or a separate commit write; no schema change is needed, the date at the start of the edit can be held by the screen). Mind a kill in the middle of an edit: the earlier date is then stored and nothing decided it; the completion can decide it against the date the screen read when the run was opened. Add a widget test on the real repository that types a date through the run screen field along such a path and checks the two lines on the completed screen. If the main session instead rules that a keystroke path is part of FU18 (a), that ruling must be written down (decisions.md) and device case 1 below becomes its check; I found no such ruling in D130 nor in the check of the readings (FU8, point 4, names only "a date changed to an earlier day and then back; a date changed to a later day").

## Should be corrected (later)

- **S1. No test holds that the origin is written in the transaction of the date.** My fault FX2 (the date written in one transaction, the origin in a second one right after) passed every test of the round and of the layer (117 tests). The code is right today; add a test, for example a temporary trigger in a test database that refuses the UPDATE to one sentinel date and checks that neither the date nor the origin changed, or extend the "one transaction per field change" test that docs/step-7/database.md line 372 says covers `saveRunDateTime`.
- **S2. `RunHead.props` without `howEntered` is caught by no test** (fault FX5). Harmless today (the origin changes only with the date, which is in props), but two heads that differ only by their origin would compare equal. Add an equality expectation to a head test.
- **S3. FU10 citation.** lib/data/repositories/runs_repository.dart:273-276 attributes "abort or cancel is the only way out, as today" to line 93; it is option b of line 91, his words at line 93 are "b". Write: his answer "b" (line 93) to FU10 (line 91, "b) abort or cancel is the only way out, as today").
- **S4. docs/step-7/gates.md line 46 (row CHK-31) is now false**: "the group "a run dated in the past" of `test/cells/warning_dates_test.dart`, which holds present behaviour until question R4 is answered". FU2 answered it (questions-for-arnaud.md line 61). Not a file of the implementer: the main session or a documenter corrects it (the implementer said so).
- **S5. The CHK-47 tests change the date through the repository** (`fx.runs.saveDateTime`), never through the date field of the run screen on the real repository; no test goes from the field to the hidden lines (such a test would have shown M1).
- **S6.** `closingLinesShownFor` shows the lines for `HowEntered.scanned`, while REQUIREMENTS.md line 172 hides them for "a scanned sheet" except "a scanned paper list dated the same day as the scan". Nothing makes a scanned run (M9) and FU8 does not cover scans (check of the readings, "wider" list), so deciding nothing now is right; M9 must change this function and nothing reminds it: a comment naming M9 in the test of `closingLinesShownFor` would.
- **S7.** Two test names (test/data/repositories/runs_repository_closing_test.dart:318-319, test/ui/run_closing/abort_cancel_test.dart:596, test/ui/run_closing/confirmation_test.dart:163) are string literals longer than the line width (the formatter accepts them); split them like the rest of those files.

## Probes (written in my worktree, run, deleted; never committed)

- **P1, real layer** (test/data/db/support.dart, `startInventedRun`, dated 2026-01-02): 2026-01-31 (stays app), then 2026-01-01 (a keystroke on the way), then 2026-02-01: final date 2026-02-01, origin `RunOrigin.typed`. With P5, this is M1.
- **P2, two saves without await between** (2026-01-05, then 2026-01-02 00:00): serialized; final date 2026-01-02, origin `typed` (the second is earlier than the first). Consistent with the rule.
- **P3, midnight and time zones:** the same day with no time, 00:00 and 23:59 stay app; the day before at 23:59 gives typed. Run in the default zone (PST) and again with `TZ=Pacific/Kiritimati` (UTC+14), with `past_checklist_origin_test.dart`: same results, all pass. The comparison uses only the stored `run_date` (CalendarDate), no clock and no zone, so a change of zone cannot make an earlier day; around midnight only the field path of M1 matters.
- **P4, a typed run cancelled:** the row is gone.
- **P5, the date field alone** (CalendarDateField, value 2026-11-30, latest 2026-12-01), texts "2026-11-0", "2026-11-01", "2026-1-01", "2026-12-01": dates reported `[2026-11-01, 2026-12-01]`. The run screen saves both (the write queue does not coalesce).
- Read, not probed: the evening case (dated 2026-12-06 21:00, clock 2026-12-07 10:00) in outcomes_test passes; a date refused by D61 (a) writes neither date nor origin (past_checklist_head_test); a closed run refuses a new date and keeps date and origin; the hash of a typed closed run verifies, also after a reopen; the kept files verify in the whole check.

## Faults planted (each reverted from a saved copy; the tree was clean after)

| Fault | Where | What caught it |
|---|---|---|
| FX1: the same day counts as earlier (`!after.isAfter(before)`) | local_database.dart:182 | 5 tests: origin_test "the same day ... or a later day", both layer CHK-47 tests, head_test CHK-47, outcomes_test evening case (CHK-11 / CHK-47) |
| FX2: the origin written in a second transaction after the date | drift_local_database.dart, saveRunDateTime | NOTHING (past_checklist_origin, past_checklist_head, local_database_test, immutability_test, run_closing_test, outcomes_test, past_sheet_test: 117 passed). A first version that also announced a DataChange was caught only by run_closing_test, through the announcement, not the transaction. S1. |
| FX3: the completed screen passes `linesShown: true` | completed_screen.dart:130 | past_sheet_test CHK-47 (completed screen), outcomes_test CHK-47 |
| FX4: `before` and `after` swapped in the layer call | drift_local_database.dart:960 | 6 tests: origin_test (2), head_test (3), outcomes_test CHK-47 |
| FX5: `howEntered` taken out of `RunHead.props` | run_view.dart:203 | NOTHING (head_test, outcomes_test, test/ui/run_closing/, run_screen_test: 211 passed). S2. |

## FOR THE DEVICE TESTER

The five cases of the implementer report stand (time only changed: lines shown; yesterday picked in the calendar: no lines, "Done" only; yesterday then back: no lines, FU18 (a) as built; abort: no lines). Add, with a picture of the screen after the completion each time:
1. M1, the keystroke path: edit the date IN PLACE in the text field to a later day or back to the same date through an earlier valid date (for example select the two digits of the day of 2026-11-30 style date, type 0 then 1, then fix the month). Expected by his words: the two lines shown. As built: not shown.
2. A one-digit typo in the year corrected at once (2026, 2025, 2026), then complete. As built: no lines.
3. On a list that has a reminder list after it, a past checklist typed by hand: the reminder list is still shown (FU18 (b) as built).

## Questions for Arnaud

None. M1 is engineering (decision D20); FU18 (a) and (b) are already asked.

## What I did not review

- The device part of the gate of M7; any screen on a phone.
- The other rounds of this workflow and their files.
- The content sheets and docs/step-7/views/ beyond checking that this round changed none.
