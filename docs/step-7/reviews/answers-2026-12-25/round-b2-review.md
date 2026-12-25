# Round B of his answers of 2026-12-25 (FU8 / CHK-47, FU2, FU10): review 2

What I reviewed: branch `answers25-b-past-checklist`, commits 779d542..f5b18c5 (1b60cd2, 6f343dc, 606a0aa and the correction f5b18c5). I read them in my own worktree `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_17a48362-505-8`, detached at f5b18c5 as the brief asked. The top-level path gave that worktree and the short HEAD gave f5b18c5. My scratch copy was `/home/arnaud/.claude/jobs/1e84495a/tmp/r25-b-review-2`, an archive of f5b18c5, and I deleted it at the end.

## Sentences of the brief or of the implementer report that the code proved false

1. **Implementer report, M1, point 4: "The date is settled: when the date field loses the focus. This covers ... the calendar opening"**, read with the review's M1 ("a keystroke on the way to a later or the same date" must not make the run typed). This holds for the text alone. It does not hold when the diver goes on to the calendar. Opening the calendar calls `releaseFieldFocus` (lib/ui/run/run_rows.dart:1052). That settles whatever date the text passed through last (lines 935-947), BEFORE the diver picks a date. Probe PA, on the run screen: the run is dated 2026-12-06 and 2026-12-01 is typed on the way. The diver then opens the calendar and picks 2026-12-07, a LATER day. The writes were `saveDateTime(41, 2026-12-01, 08:15)`, `saveDateTime(41, 2026-12-01, 08:15, settled from 2026-12-06)`, `saveDateTime(41, 2026-12-07, 08:15, settled from 2026-12-01)`. The run is `typed` for good although its final date is later. The class comment at lines 878-880 contradicts this: the focus node "Has the focus while the text of the date or its calendar button has it", so the calendar was meant to be part of the same date field.
2. **Implementer report, M1, point 5, and "What I did not do": a kill in the middle of a typed edit "leaves the earlier date stored and undecided"**, presented as unavoidable without a schema change. Nothing settles the date when the application goes to the background. Probe PC: an earlier day is typed and the lifecycle goes inactive, then hidden, then paused. The only write is `saveDateTime(41, 2026-12-02, 08:15)`. No write is settled. Android often ends a background process. In that case the run is stored `app` with the earlier date and shows the two lines when it is completed. A settle at `paused` needs no schema change. Only a crash or a loss of power while typing would then remain.
3. **lib/ui/run_closing/confirmation_screen.dart:350-353, comment of `_linesShown`: "as the last read of this screen says how the run was entered".** The code reads `_model.state`, which is the CURRENT state. It is not the last read that succeeded (the screen keeps that one in `_lastRead`). After a read fails, the state is `ScreenReadFailed`, `_ => true` applies, and the lines are shown for a typed run (probe PG).

Verified true: there is ONE function, `RunOrigin.afterDateChange` (lib/data/db/local_database.dart:181-187), and its comment names FU18 (a). When `settledFrom` is given, the origin is written in the same single `UPDATE` as the date, inside the transaction of `_writeOfRun` (lib/data/db/drift_local_database.dart:937-976). Without `settledFrom`, the origin is not touched. The schema did not change: the dump step of the check passed. Nothing about cells or ages reads the origin: a grep of `RunOrigin.` and `howEntered` in lib/ finds only the layer, the mapping of the head and `closingLinesShownFor`. The reminder lists stay shown, because `RemindersAfterCompletion` sits outside `if (linesShown)`. No behaviour of lib/ changed for FU2 or FU10 (comments only). S3 was corrected correctly: the comment now cites "b" at line 93 and the option at line 91. S2 was taken: my fault "howEntered out of props" was caught, as the implementer reports. No text, ARB key, block of app-texts.md, "Arnaud:" line or "History:" line was touched: the diff stat of 779d542..f5b18c5 lists none of them. The diffs of the earlier-round test files change test names, carry `howEntered` in two test copies of a head, and add ONE expected write to CHK-08 in run_screen_test. That write is correct under the new rule, and no assertion was removed.

## Verdict: do not merge yet

The reasons are M1 and M2 below: a path hides the two closing lines for a run whose final date is later, and a path shows them for a run whose date was changed to an earlier day. M3 is a third, rarer path where they are shown. Everything else stands.

## tools/check.sh (run once, first, on the clean detached checkout)

- The status of the tree (short form) before: empty.
- Run as `TMPDIR=<scratch>/tmp timeout 3000 tools/check.sh` in the background. No hang this time.
- `Formatted 546 files (0 changed)`, `No issues found!`, `07:09 +8784 ~1: All tests passed!` (8784 tests, 1 skip), `coverage: 20616 of 21221 lines = 97.15% (minimum 85%), 202 files under lib/, 8 excluded`, integration on Linux `02:53 +10: All tests passed!`, `PASS`, **exit 0**.
- The status after the check: empty. At the very end, after my probes and faults (each one reverted from the committed file or by the inverse sed): empty.
- `python3 -I tools/gate.py M7`: `M7 CHK-47: 5 test file(s): test/completion/outcomes_test.dart, test/data/db/past_checklist_origin_test.dart, test/data/repositories/past_checklist_head_test.dart ...`; `M7: 35 requirements, 0 not proven`. The tests that name CHK-47 do prove it on the paths they take, but they miss the paths of M1 to M3.
- Not run: the device part of the gate of M7 (`integration_test/outcomes_test.dart` on Android).

## Must be corrected before the merge

**M1. An earlier date that the text only passes through is settled when the diver goes on to the calendar.** Where: lib/ui/run/run_rows.dart:1052 (`onCalendarOpening: releaseFieldFocus`), with `_dateFocusChanged` and `_settleTyped` (lines 935-947). Case (probe PA): the date is typed on the way, 2026-12-06 to 2026-12-01 (for example the day typed first, aiming at another month); the diver gives up typing and picks 2026-12-07 in the calendar. The run becomes `typed` from 2026-12-06 when the calendar opens, and the two lines are hidden although the date the diver settles on is a later day. This is the class of M1 of review 1: his "a" (questions-for-arnaud.md line 85) is "as soon as you change its date to an earlier day", and REQUIREMENTS.md line 172 reads: "They are not shown when a scanned sheet or a past checklist typed by hand is validated: it is a past sheet." What to do (engineering, decision D20): treat the opening of the calendar of the SAME field as part of the open change. Keep `_typedFrom` when the focus leaves for the calendar: for example, a callback `onCalendarOpening` of the screen sets a flag before it calls `releaseFieldFocus`, and `_dateFocusChanged` skips the settle while the flag is set. A pick then settles from `_typedFrom`, as `_dateChanged` already does (`_typedFrom ?? _stored`). A cancelled calendar must still settle the typed date. CalendarDateField gives no callback when the calendar closes, so either add an `onCalendarClosed` to the field, or settle at the completion and at the abort explicitly. When the calendar is cancelled, the focus is nowhere, so `releaseFieldFocus` changes nothing and would not settle. Add a test on the run screen: an earlier day typed, then the calendar, then a later day picked, gives no settled write; and the same with the calendar cancelled gives a settled write.

**M2. Nothing settles a typed earlier date when the application goes to the background: after Android ends the process, the run stays `app` with an earlier date and shows the two lines.** Where: `_RunDateTimeState` (lib/ui/run/run_rows.dart:866-990), which has no lifecycle observer. Probe PC: an earlier day typed, then the lifecycle inactive, hidden, paused: only the unsettled write is made. The state the database is then left in is the one `test/data/repositories/past_checklist_head_test.dart` holds ("a save without settledFrom on an earlier day leaves the run in the application"). When the diver opens the run again, `_stored` is that earlier date, and nothing will ever make the run typed. A diver who types a past paper checklist may well switch to the photo of the sheet or to another application while the date field still has the focus. What to do: make `_RunDateTimeState` a `WidgetsBindingObserver` and call `_settleTyped()` on `AppLifecycleState.paused`, or already on `hidden`. Leaving the application is leaving the field. Add a test like probe PC that expects the settled write. Write the case that remains (a crash or a loss of power while typing) in the comment of the class.

**M3. The final confirmation shows the two lines for a typed run after a read that failed.** Where: lib/ui/run_closing/confirmation_screen.dart:354-360, `_linesShown(state)` with `_ => true`, called with `_model.state` (line 288). Probe PG: the test "CHK-47 on the final confirmation" of past_sheet_test, with `runs.readFailure` set before the completion ends and one `DataChange` after the page comes back. The result is "Always perform a bubble check." found once where none was expected. The path is rare: the run is completed while another screen is on top, and then a read fails. But it is a path where the lines are shown for a run whose date was changed to an earlier day. What to do: decide from `_lastRead`, the last `ScreenReady`, which the screen already keeps (line 118). A completion is only possible after a read, so `_lastRead` is never null there. Fix the comment of lines 350-353, and add the probe as a test.

## Should be corrected (later)

- **S-a. A refused text left in the field settles the last valid date it passed through.** Probe PE: 2026-12-01 typed, then the text made `2026-12-0` (refused, with its error shown), then the field left. The result is `settled from 2026-12-06` on 2026-12-01, a date the field no longer shows. Settle only when the text of the field reads as a date. The screen can remember the last `Refused` from `_dateChanged`.
- **S-b. No test holds that `_typedFrom` is the date at the START of a typed change** (my fault F1, `??=` changed to `=`, passed all 226 tests of the round's files). Under F1, 12-06 to 12-01 to 12-03 settles nothing and the run stays `app` with 12-03 (probe PH on F1). On the real code PH gives `settled from 2026-12-06`, which is right. Add PH as a test in run_date_settled_test.
- **S-c. S1 of review 1 is still open**: no test holds that the origin is written in the transaction of the date (implementer: "not taken"). The code is right today.
- **S-d. The jump-back of the date field** that the implementer found: lib/ui/run/run_rows.dart gives the field `value: head.date` while a save has answered and the read has not. The field puts the old date back in its text without calling `onChanged`, so the text can differ from `_date` for a moment. A field left in that window settles a date that the text does not show. The window lasts as long as a read on a phone. Give the field `_date` (the date the screen holds) instead of `head.date`, or check on the device first (below).
- **S-e. docs/step-7/gates.md line 46 (row CHK-31) is still false** ("holds present behaviour until question R4 is answered"). This is not the implementer's file: the main session or a documenter corrects it.
- **S-f.** `didUpdateWidget` setting `_stored = head.date` is caught by no test (my fault F2). It has no effect today, because each kept save already sets `_stored`. Either remove it or test it.

## Probes (each written in my scratch copy or my worktree, run, deleted; never committed)

All of them use the fake runs repository and the run screen with the INVENTED view of test/ui/run/run_fixtures.dart (run dated 2026-12-06 08:15, phone's day 2026-12-07), unless said otherwise.
- **PA**: 12-01 typed, then the calendar, then 7 picked. The run is settled typed from 12-06, then the pick is settled from 12-01. This is M1.
- **PB**: 12-01 typed, then the calendar, then Cancel: settled typed from 12-06. This is consistent with "the text left on an earlier day".
- **PC**: 12-02 typed, then the lifecycle inactive, hidden, paused: no settled write. This is M2.
- **PD**: 12-02 typed, then the keyboard action "done": settled from 12-06. Right: the default editing-complete unfocuses.
- **PE**: 12-01, then `2026-12-0` (refused), then the field left: settled on 12-01. This is S-a.
- **PF**: only the time typed, then the same date typed again, then the field left: one write of the time, nothing settled. Right.
- **PG**: the CHK-47 confirmation test of past_sheet_test with a read failure after the completion: the lines are shown. This is M3.
- **PH**: 12-01, then 12-03, then the field left: `settled from 2026-12-06`. Right on the real code, missed under F1 (S-b).
- **Time zones and midnight**: past_checklist_origin_test, past_checklist_head_test, run_date_settled_test, outcomes_test, past_sheet_test and PH were run again with `TZ=Pacific/Kiritimati` (UTC+14) and `TZ=Pacific/Pago_Pago` (UTC-11): 45 tests passed each time, with the same writes. The comparison uses only `CalendarDate` values: the date the run holds and the date typed, with no clock and no zone. A change of zone or the passing of midnight cannot make "an earlier day". The evening case (21:00, completed with the clock at 10:00 the next day) passes in outcomes_test. Read, not probed further: when `AppDay` changes at midnight while the field has the focus, only `latest` moves, and the field reports nothing new (date_field.dart, `didUpdateWidget`).
- **Closed runs, hash, kept files**: the whole check passed, including the migration tests of the kept files of versions 1 and 2 and the seeding over the kept file. My fault F5 below shows that the hash holds the origin.

## Faults planted (each reverted; tree clean after)

| Fault | Where | What caught it |
|---|---|---|
| F1: `_typedFrom ??= _stored` changed to `_typedFrom = _stored` | run_rows.dart:977 | NOTHING (226 tests of run_date_settled, run_screen, outcomes, past_checklist_origin, past_checklist_head, test/ui/run_closing/). S-b |
| F2: `_stored = head.date` taken out of `didUpdateWidget` | run_rows.dart | NOTHING (the same 226). No effect today. S-f |
| F3: `_linesShown` true for every `RunOpened` | confirmation_screen.dart:355 | past_sheet_test "CHK-47 on the final confirmation" |
| F4: the reminder lists inside `if (linesShown)` | completed_screen.dart:219 | past_sheet_test, 2 tests (completed screen; confirmation) |
| F5: the hash takes `'app'` instead of `run.origin` | run_hash.dart:449 | 7 tests: run_hash_test, run_hash_storage_test, schema_version_2_test (2), migration_test (2), seeding_test |
| F6: the settle at `dispose` from `_stored` instead of the date at the start | run_rows.dart, dispose | run_date_settled_test "while the screen goes" |

## FOR THE DEVICE TESTER

Take a picture of the screen after the completion each time.
1. M1: in the date field, type a date on an earlier day on the way to another date (for example change the day first), then open the calendar and pick a LATER day or the same day, then complete. By his words, the two lines should be shown. As built at f5b18c5, they are not.
2. M2: type yesterday in the date field and leave the keyboard up. Go HOME, kill the process (am kill or force-stop), open the run again and complete. By his words, neither line should be shown. As built, both are shown.
3. The jump-back (S-d): type a date quickly, digit by digit, and watch whether the text goes back for a moment to the date the run had.
4. The cases of the implementer report still stand: a typo corrected at once shows the lines; yesterday typed and completed without leaving the field shows no lines; yesterday picked in the calendar shows no lines; a reminder list after a typed run is still shown.

## Questions for Arnaud

None. M1 to M3 and S-a to S-f are engineering (decision D20). FU18 (a) and (b) are already asked.

## What I did not review

- The device part of the gate of M7, and any screen on a phone.
- The other rounds of this workflow (A, D, E) and their files.
- The content sheets and docs/step-7/views/: I only checked that this round changed none of them.
