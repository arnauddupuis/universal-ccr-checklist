# Round B of his answers of 2026-12-25: FU8 (CHK-47), FU2, FU10. The implementer

## A sentence of the brief, of the check or of the map that the code proved FALSE

None was proved false. Two facts the brief and the map did not say, found by the tests:

- `lib/data/db/local_database.dart` cannot take a new public top-level name: the wall `test/data/repositories/screens_reach_the_repositories_test.dart` (probes cf1 and old-kept) lists every name that file exports, so a new function there fails it. The "one function" of FU18 (a) is therefore a method of the enum, `RunOrigin.afterDateChange`. The wall was not changed.
- The doc comment of `RunUnreadable` (a seam) is held word for word by `test/data/repositories/run_seams_contracts_test.dart`, in each of its sentences that contain "abort". The FU10 citation is a sentence of its own, without that word. The test was not changed.

## tools/check.sh

- **First run, on 779d542, before any edit:** exit 0. `16:00 +8756 ~1: All tests passed!`, `coverage: 20546 of 21149 lines = 97.15% (minimum 85%)`, integration on Linux `03:06 +10: All tests passed!`, `PASS`, `exit 0`.
- **Second run, on 606a0aa (my last commit):** exit 1. ONE test failed, `test/ui/run/run_join_on_data_test.dart`: "FIELD-45 ... a Stop still in the queue of writes when the application goes to the background ...". Expected `held: 0:01:00`, got `held: 0:03:00`. The test does not use the date, the origin or the head of a run (grep: no `saveDateTime`, `howEntered` or `changedAt` in it). Run alone three times on the same commit: `00:15 +5: All tests passed!` each time. Like the known `sub_steps_test.dart` hang, it is a timing test that fails on a busy machine. I ran the whole check again.
- **Third run, on 606a0aa:** stopped by me. This time `run_join_on_data_test.dart` passed. The known hang of `test/ui/run/sub_steps_test.dart` came instead: "TimeoutException after 0:10:00.000000: Test timed out after 10 minutes", at `12:15 +8771 ~1 -1` and again after. I stopped that check (its processes only) and started it again.
- **Fourth run, on 606a0aa (my last commit, clean tree):** **exit 0**. `06:45 +8776 ~1: All tests passed!` (8776 tests, 20 more than the first run), `coverage: 20575 of 21180 lines = 97.14% (minimum 85%)`, integration on Linux `02:05 +10: All tests passed!`, `PASS`, `exit 0`. No `[E]` line in its log.

## Worktree, branch, commits

- Worktree: `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_17a48362-505-2`
- Branch: `answers25-b-past-checklist`, cut from `main` at `779d542`.
- Commits, in order:
  - `1b60cd2`: FU8, CHK-47: a run whose date is changed to an earlier day is a past checklist typed by hand.
  - `6f343dc`: FU2: the age on a past checklist is judged at its date, now decided.
  - `606a0aa`: FU10: a checklist that cannot be judged or read is aborted or cancelled, as today, now his answer.
- `git status --short`: empty (clean tree).

`GIT_OPTIONAL_LOCKS=0 git diff --stat 779d542 HEAD`:

```
 docs/step-7/rules.md                               |   4 +-
 lib/data/db/drift_local_database.dart              |  41 +++-
 lib/data/db/local_database.dart                    |  39 +++-
 .../repositories/database_runs_repository.dart     |   5 +
 lib/data/repositories/run_view.dart                |  23 +++
 lib/data/repositories/runs_repository.dart         |   9 +-
 lib/ui/run_closing/completed_screen.dart           |  57 ++++--
 lib/ui/run_closing/confirmation_screen.dart        |  26 ++-
 test/cells/warning_dates_test.dart                 |  19 +-
 test/completion/outcomes_test.dart                 |  93 +++++++++
 test/data/db/past_checklist_origin_test.dart       | 181 +++++++++++++++++
 .../repositories/past_checklist_head_test.dart     | 107 ++++++++++
 test/data/repositories/r16_abort_age_test.dart     |  47 +++++
 .../repositories/runs_repository_closing_test.dart |   3 +-
 test/support/fake_runs_repository.dart             |   1 +
 test/ui/run/real_sidewinder_reads.dart             |   1 +
 test/ui/run_closing/abort_cancel_test.dart         |   4 +-
 test/ui/run_closing/confirmation_test.dart         |  11 +-
 test/ui/run_closing/past_sheet_test.dart           | 226 +++++++++++++++++++++
 19 files changed, 852 insertions(+), 45 deletions(-)
```

## Each letter

### (a) FU8, CHK-47: done, commit `1b60cd2`

The sources: REQUIREMENTS.md line 172, "They are not shown when a scanned sheet or a past checklist typed by hand is validated: it is a past sheet." (checked word for word by `expectQuoted` in `test/ui/run_closing/past_sheet_test.dart` and in `test/completion/outcomes_test.dart`). questions-for-arnaud.md line 83, "When is a checklist "a past checklist typed by hand": a) as soon as you change its date to an earlier day; b) something else, in your words."; his words, line 85: "a".

What is built:

- **The layer** (`lib/data/db/drift_local_database.dart`, `saveRunDateTime`). In the transaction that writes the date, it reads the date the run had and its origin (only those two columns, no frozen copy), then writes the date, the time and the origin in ONE `UPDATE`. The origin is the word `typed` that the schema already holds. No schema change, no trigger refused the write, and the kept files were not written.
- **The one function** is `RunOrigin.afterDateChange({before, after})` in `lib/data/db/local_database.dart`. An `app` run whose new day is before the day it had becomes `typed`. Anything else keeps its origin. The comment names FU18 (a): a run already typed STAYS typed when its date goes back or later, and a scanned run stays scanned. It is a method of the enum because of the wall (above).
- **The head** (`lib/data/repositories/run_view.dart`). A new enum `HowEntered { inApplication, typedByHand, scanned }` and a field `RunHead.howEntered`, in `props`, defaulting to `inApplication`. The repository maps the stored origin onto it (`database_runs_repository.dart`, `_headWith`). The field is added; no signature of the seam changed.
- **The screens** (`lib/ui/run_closing/completed_screen.dart`). One function decides: `closingLinesShownFor(head)` gives false only for `typedByHand`. `ClosingLines` takes `linesShown`. When it is false, TX5 and TX6 are not drawn, and the reminder lists (`RemindersAfterCompletion`) and "Done" are still drawn (FU18 (b): not answered, so they stay). The completed screen reads the head of its run. The final confirmation, when it gives the lines in place (`_completed`), reads the head of its last read (`_linesShown`). With no read, the lines show, as before.
- A scanned sheet: nothing is decided (M9).

Tests:

- `test/data/db/past_checklist_origin_test.dart` (new, 7 tests):
  - the function, its earlier, same and later days;
  - FU18 (a) held as built;
  - the layer: an earlier time of the same day and a later day stay `app`, an earlier day gives `typed`, and moved back or later it stays `typed`;
  - a run whose date never moves closes `app`;
  - a typed run closes typed, and its hash verifies, also after a reopen;
  - a closed run refuses a new date and keeps both its date and its origin;
  - no run gives a StateError.
- `test/data/repositories/past_checklist_head_test.dart` (new, 4 tests), on the real shipped files:
  - the head goes from in the application to typed by hand, in the view and as `inProgress()`;
  - a date that D61 (a) refuses writes neither the date nor the origin;
  - a later day, then an earlier one, then back;
  - the record of a closed typed run says typed by hand and its fingerprint matches.
- `test/ui/run_closing/past_sheet_test.dart` (new, 6 tests):
  - CHK-47 on the completed screen: no TX5, no TX6; the invented reminder list is still shown (FU18 (b)), and "Done";
  - CHK-11 control: a run made in the application shows the two lines, then the list;
  - CHK-47 on the final confirmation, in place (a screen on top while the completion is written): no lines, the list shown;
  - its control;
  - `closingLinesShownFor`.
- `test/completion/outcomes_test.dart` (the gate file of M7), 2 new tests on the real repository and the real screens:
  - CHK-47: the date changed to the day before, the run filled and completed with the two touches. No TX5, no TX6, "Done" shown, the record typed by hand, the fingerprint matches, `runs.origin = typed`.
  - CHK-11 and CHK-47, the other side (his "evening" case): the date left on its day, the time set to 21:00 (INVENTED), completed with the phone's clock at 10:00 the next day (the clock of `_run`). The two lines are shown, and the run is stored `app` with its day and time.
- `chk47` is added to the list of sentences that the first test of that file checks against REQUIREMENTS.md.

`python3 -I tools/gate.py M7`: last line `M7: 35 requirements, 0 not proven`, and `M7 CHK-47: 4 test file(s): test/completion/outcomes_test.dart, test/data/db/past_checklist_origin_test.dart, test/data/repositories/past_checklist_head_test.dart …`.

Existing test files corrected, each in its wrong line only:

- `test/support/fake_runs_repository.dart`: `_close` built the closed head again and dropped the new field. It now carries `howEntered: head.howEntered` (without it, a typed run read as made in the application once closed).
- `test/ui/run/real_sidewinder_reads.dart`: `changedAt` copies a head to change only `lastChangedAt` ("the copy keeps every field"). It now copies `howEntered` too. Without it, the real CHK-47 test of outcomes_test showed the lines, because its counting repository passes each read through `changedAt`.

No assertion was weakened.

### (b) FU2: done, commit `6f343dc`

His words, questions-for-arnaud.md line 61: "a" (the question, line 59: "a) the age of the cell on 2026-03-15, the date written on the checklist; b) the age of the cell on the day you type it"). Nothing of `lib/` changed.

- `test/cells/warning_dates_test.dart`:
  - the header now says that the judgement of a run dated in the past is decided by FU2, quoted with its lines;
  - the two tests named "present behaviour, not decided (R4)" are now named "decided by FU2 (his "a", questions-for-arnaud.md line 61 ...)".
  - Only their names changed, not their bodies.
- One new test in `test/data/repositories/r16_abort_age_test.dart`, "FU2 ... at an ABORT (kept by decision D118 (c) ...)". Cells installed on 2000-01-15 (INVENTED). At the day the run started, and by the rules on the real day the test runs, every cell is at its age limit (`cellAge`). The date of the run is changed to the installation day: the screen shows no age warning. The abort stores no value at R10 and records no `cellAge`, and its fingerprint matches.
- `docs/step-7/rules.md`:
  - in R7, a paragraph "The day of the judgement is decided" with his words and lines;
  - in the list of open questions shown as decided, the sentence on R4 now says it is decided by FU2 and names the two tests.

### (c) FU10: done, commit `606a0aa`

His words, line 93: "b". Nothing of `lib/` changed in behaviour. The citations added:

- `lib/data/repositories/runs_repository.dart`: the doc of `complete` (`CompletionNotJudged`), and one new sentence in the doc of `RunUnreadable`.
- `lib/ui/run_closing/confirmation_screen.dart`: two comments, at `CompletionNotJudged` and at the unreadable run in progress. These went in commit `1b60cd2`, with the rest of that file.
- Test names that now cite his answer:
  - `test/data/repositories/runs_repository_closing_test.dart` ("a run that could be completed but that the rules cannot judge ...");
  - `test/ui/run_closing/confirmation_test.dart` (the two tests of D63 (c), D65 (b), and of D36 (2));
  - `test/ui/run_closing/abort_cancel_test.dart` (D65 (b)).

No sentence for REQUIREMENTS.md was written.

### The faults tried

Each fault was applied in the worktree by a script, the tests named were run, and the file was written back from its own saved text. The tree was clean after.

| Fault | Where | What failed |
|---|---|---|
| F1: no run ever becomes typed | `local_database.dart` | 3 tests of past_checklist_origin_test, the CHK-47 test of past_checklist_head_test, and others |
| F2: any other day, a later one too, makes it typed | same | origin_test "the same day ... or a later day", the layer CHK-47 test, head_test "a later day is not an earlier day" |
| F3: a date moved back makes it app again (FU18 (a) decided wider) | same | origin_test "NOT SETTLED, FU18 (a)", the layer CHK-47 test, head_test "a later day ..." |
| F4: the layer does not write the origin | `drift_local_database.dart` | origin_test CHK-47 and "a typed run closes typed", head_test CHK-47 |
| F5: the head maps typed to in the application | `database_runs_repository.dart` | outcomes_test CHK-47, head_test CHK-47, "a later day ...", "the record ..." |
| F6: the lines shown for every run | `completed_screen.dart` | outcomes_test CHK-47, past_sheet_test CHK-47 (completed screen and confirmation) |
| F7: the reminder lists hidden with the lines | `completed_screen.dart` | past_sheet_test, both CHK-47 tests (FU18 (b) held) |
| F8: the confirmation shows the lines in place for every run | `confirmation_screen.dart` | past_sheet_test "CHK-47 on the final confirmation" |
| F9: the abort judges the age at the day of the phone, not at the date of the run | `run_closer.dart`, `ageWarnedAtRunDate` | r16_abort_age_test "FU2 ... at an ABORT" |

## Texts and blocks of the sheet

None touched. No new text, no ARB key changed, `docs/content/app-texts.md` unchanged.

## What a diver sees, before and after

- **Before:** after every completion, the screen "Completed" (and, in place, the final confirmation) showed "Always perform a bubble check." and "Always know your PO2!", whatever the date of the checklist.
- **After:** the date of a checklist in progress is changed (in its date field or with its calendar) to an earlier day than the one it showed. The checklist is then a past checklist typed by hand, for good, even if the date is changed back. When it is completed, the screen shows neither line: only the reminder lists that follow the checklist (if any) and "Done".
- **The same after as before:** a checklist whose date was never moved to an earlier day, also when started one evening and completed the next morning. A time changed within the same day. A date moved to a later day. An abort.

## FOR THE DEVICE TESTER

1. Start a checklist on a unit whose cells were installed before yesterday. Change only its TIME to an earlier hour. Complete it (big button, then the second touch). Photograph the screen after the completion: the two lines must be there.
2. Start another checklist. Open the calendar of its date and pick YESTERDAY. Fill it and complete it. Photograph the screen after the completion: no "Always perform a bubble check.", no "Always know your PO2!", only "Done" (the Sidewinder list has no reminder list after it). Open its record in the history: the record is unchanged in look (nothing on a screen says "typed").
3. Start another checklist. Change its date to yesterday, then back to today, and complete it. The two lines must NOT be shown (FU18 (a), not answered: it stays a past checklist typed by hand).
4. Start a checklist and abort it: no lines, as before.
5. A thing to look at with care. The date field saves each complete date typed. Typing a date by hand can pass through an earlier day on the way (for example from 2026-11-30 to 2026-12-01, the day typed first: 2026-11-01). That makes the checklist typed for good, even if the final date is later. Try typing a date that way and report what the screen after the completion shows. This is what FU18 (a) decides.

## Decisions taken (engineering and presentation, decision D20)

1. The rule lives in the layer, as an enum method `RunOrigin.afterDateChange`. The wall refuses a new top-level name in `local_database.dart`.
2. "The day as the diver reads it" is the stored `run_date`, the calendar date the field shows and saves. The time plays no part.
3. The comparison is with the day the run had just before each saved change, as the brief says.
4. `RunHead.howEntered`, a new repository enum `HowEntered`. The name avoids the existing `RunEntry` (the entries of a cell age). Its default is `inApplication`, so the fixtures that build a head are unchanged. Every copy of an existing head must carry it; the two test copies that did not are corrected.
5. When the lines are not shown, nothing replaces them: no new text. The reminder lists keep their place and "Done" keeps its own.
6. On the final confirmation in place, with no read of the run, the lines are shown as before. That case cannot arise after a completion, which needs a read.
7. A scanned run: the lines are shown as before. Nothing is decided for scanned sheets (M9, with the exception of line 172).
8. `docs/step-7/database.md` is unchanged: no sentence of it became false. Its tables say the origin is `app`, `typed` or `scanned` and is in the hash, which stays true.

## What I did not do

- Nothing about scanned sheets. Nothing about cells, ages or the creation of cells (FU1, CHK-32, line 170). No change of the schema or of the checklist file format. No new text.
- I did not edit the wall test, the seam contract test, the kept files or any content sheet.
- **Changes needed in shared files (not mine):** `docs/step-7/gates.md`, the row CHK-31 of "Requirements that two milestones must prove". It says the group "a run dated in the past" of `test/cells/warning_dates_test.dart` "holds present behaviour until question R4 is answered". FU2 has answered it: that group now names FU2. The main session or a documenter should correct that sentence.
- No device was started and no package was built.

## Questions for Arnaud

None. The open points of this round are FU18 (a) and (b), already asked.
