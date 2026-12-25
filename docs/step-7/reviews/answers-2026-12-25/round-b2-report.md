# Round B of his answers of 2026-12-25 (FU8 / CHK-47, FU2, FU10): the correction after review 1

Worktree: `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_17a48362-505-2`, branch `answers25-b-past-checklist`.
Started from `606a0aa`. I checked first: the top-level path, the branch, `606a0aa` and an empty `git status --short` all matched, and no `tools/check.sh` was running. `git merge-base --is-ancestor main HEAD` exits 1 because main has moved on, as the brief says. I did not merge.
Ended on `f5b18c5`, ONE new commit:

- `f5b18c5` "Round B correction (review 1, M1): only a date the diver settles on can make a run a past checklist typed by hand". It holds M1, and S2, S3, S6 and S7 of the review.

`git status --short` after the check: empty.

## Each point of the review

### M1 (must): corrected, `f5b18c5`

**Checked in the code first.** At 606a0aa:
- `lib/ui/run/run_rows.dart` `_dateChanged` saved every `Parsed` date.
- The layer decided the origin at each save, against the date stored just before. That was `drift_local_database.dart`, `saveRunDateTime`.
- `lib/widgets/date_field/date_field.dart:148-151` says "A caller must never tie anything irreversible to one call".
- My own probe, before the fix: on the real repository, one keystroke on an earlier day made the run `typed`.

The review is right.

**What changed (engineering, decision D20; no schema change, no change of the checklist file format, no text):**

1. **The layer.** `LocalDatabase.saveRunDateTime(runId, date, time, {CalendarDate? settledFrom})`.
   - Without `settledFrom`, it writes the date and the time and leaves the origin.
   - With `settledFrom`, it reads the origin and writes the date, the time and the origin `RunOrigin.afterDateChange(before: settledFrom, after: date)` in ONE `UPDATE`, inside the same `_writeOfRun` transaction as before.
   - `RunOrigin.afterDateChange` is unchanged and is still the one function. Its FU18 (a) comment is still there; only the first lines of its doc changed, to say that the date compared is the one the change began from.
2. **The repository.** `RunsRepository.saveDateTime(..., {CalendarDate? settledFrom})` passes it through. `DatabaseRunsRepository` does too, after the same D61 (a) check, so a refused date writes neither the date nor the origin.
3. **The fake.** `test/support/fake_runs_repository.dart` records `saveDateTime(id, date, time)` as before. When the date was settled, it records `..., settled from <date>`.
4. **The run screen** (`_RunDateTimeState`, `lib/ui/run/run_rows.dart`).
   - Each valid date that the text passes through while the diver types in it is still saved (decision D34), with no `settledFrom`.
   - "Typing" means that the primary focus is a text field inside a `Focus` that wraps the date field.
   - The date the change began from is the date the run holds when the typing starts. The screen holds it as the date of the last save that answered `Saved`, or the date of the last read.
   - **The date is settled:**
     - when the date field loses the focus. This covers another field, the calendar opening, and the completion and the abort, which call `releaseFieldFocus()` first (`complete_button.dart:117`, `run_closing_menu.dart:79`). It also covers a route put on top.
     - when a date is picked in the calendar: one write with `settledFrom`.
     - when the screen goes while a typed date is still open (`dispose`, straight into the write queue).
   - A settled date that is not an earlier day sends no write, since it cannot change the origin.
5. **A kill in the middle of a typed edit** (the review's "Mind a kill"). The earlier date is stored and nothing has settled it. When the run is opened again, the screen starts from the stored date. So a run completed after that kill stays `app` with that earlier date. Without a schema change, nothing records the date the edit began from. I list this under "What I did not do"; it is not a question for Arnaud (decision D20).

**Tests (CHK-47 is named with the sentence of line 172 in each):**

- `test/ui/run/run_date_settled_test.dart` (new, 4 tests, fake repository, the run screen):
  - a typed path to a LATER day through an earlier one (2026-12-01 on the way to 2026-12-07): each date saved, nothing settled.
  - an earlier day typed, then the field left: one settled write from the date the run had. The next change is compared with the date then held, so a later day settles nothing.
  - an earlier day typed, then the screen goes: settled.
  - a date picked in the calendar: one write, settled.
- `test/completion/outcomes_test.dart` (the gate file of M7), group "CHK-47, the date typed in the field of the run screen". Real repository, real screens, two touches:
  - a typo corrected at once (the day before, then the day of the run): the two lines are shown, and the run is stored `app` on its day.
  - the day before typed and the run completed with the field still focused: neither line, the run stored `typed` on that day. This test also covers S5.
- `test/data/db/past_checklist_origin_test.dart`, new test: the dates the text passes through leave the origin, and a settled date is compared with `settledFrom`, not with the date stored just before.
- `test/data/repositories/past_checklist_head_test.dart`, new test: a save without `settledFrom` on an earlier day leaves the run in the application.

**Faults tried** (each applied, the tests run, the file restored from a saved copy, the tree checked):

| Fault | What failed |
|---|---|
| Fa: every keystroke settles (the screen passes `settledFrom` on each typed date) | 5 tests: run_date_settled (later path; earlier then left; screen goes), outcomes (the typo path), run_screen_test CHK-08 |
| Fb: no settle when the field loses the focus | 3 tests: run_date_settled (earlier then left), outcomes ("field still focused"), run_screen_test CHK-08 |
| Fc: no settle when the screen goes | run_date_settled "while the screen goes" |
| Fd: a calendar pick treated as typing | run_date_settled "a date picked in the calendar" |
| Fg: the screen does not take the saved date as the date held | run_date_settled "... the next change is compared with the date then held" |
| Fe: the layer compares a settled date with the date stored just before | origin_test "... not with the date stored just before" |
| Fh: the layer decides at every save, against the date stored before (the behaviour of 606a0aa) | origin_test (the same test), head_test "A date saved without the date it was settled from ..." |
| Ff: the repository drops `settledFrom` | 5 tests: outcomes CHK-47 (both: the one through the repository and "field still focused"), head_test CHK-47, "a later day ...", "the record ..." |

**Existing tests corrected:**
- `test/ui/run/run_screen_test.dart`, CHK-08 (an earlier round). Its expected list of writes gains ONE line: the settled write `'saveDateTime(41, 2026-12-05, 08:15, settled from 2026-12-06)'`, made when the date is left for the time. The reason is a comment beside it. No assertion was removed or weakened.
- The tests of this round (`past_checklist_origin_test.dart`, `past_checklist_head_test.dart`, the first CHK-47 test of `outcomes_test.dart`) now pass `settledFrom` where they meant a settled change. Their assertions are unchanged.

### S1 (should): not taken

It needs a new test with a trigger, which is more than one line. The code still writes the date and the origin in one `UPDATE` inside one transaction.

### S2 (should): taken

`past_checklist_head_test.dart` (CHK-47 test) now has one expectation: a head equal in every field but `howEntered` is not equal. Fault FX5 of the review (`howEntered` out of `props`) was tried after the check: it makes this test fail (`+4 -1`, the CHK-47 test of head_test). The file was restored and the tree is clean.

### S3 (should): taken

`lib/data/repositories/runs_repository.dart`, doc of `complete`. It now reads: his answer "b" (line 93) to FU10 of docs/step-7/questions-for-arnaud.md (line 91, "b) abort or cancel is the only way out, as today").

### S4 (should): not mine

`docs/step-7/gates.md` row CHK-31 is still false. The main session or a documenter corrects it.

### S5 (should): covered by the M1 tests

The outcomes_test group goes from the field to the hidden lines.

### S6 (should): taken

`test/ui/run_closing/past_sheet_test.dart`, test of `closingLinesShownFor`: a comment says that M9 must decide `HowEntered.scanned` there. It quotes line 172 ("a scanned sheet"; "The exception is a scanned paper list dated the same day as the scan.").

### S7 (should): taken

The four long test names are split into strings that fit the line width:
- runs_repository_closing_test
- abort_cancel_test
- confirmation_test (two names, lines 163 and 743)

## tools/check.sh on f5b18c5 (clean tree): exit 0

Run as `TMPDIR=<scratch>/tmp timeout 3000 tools/check.sh`, once, with no hang:

```
Formatted 546 files (0 changed) in 2.61 seconds.
No issues found! (ran in 1.7s)
06:48 +8784 ~1: All tests passed!
coverage: 20616 of 21221 lines = 97.15% (minimum 85%), 202 files under lib/, 8 excluded
02:04 +10: All tests passed!   (integration, Linux)
PASS
exit 0
```

There are 8784 tests and 1 allowed skip, 8 more than at 606a0aa.

`python3 -I tools/gate.py M7`:
- `M7 CHK-47: 5 test file(s): test/completion/outcomes_test.dart, test/data/db/past_checklist_origin_test.dart, test/data/repositories/past_checklist_head_test.dart …`
- `M7: 35 requirements, 0 not proven`

`python3 -I -B tools/license_headers.py check`: exit 0.

## GIT_OPTIONAL_LOCKS=0 git diff --stat 606a0aa HEAD

```
 lib/data/db/drift_local_database.dart              |  43 ++++---
 lib/data/db/local_database.dart                    |  34 ++++--
 .../repositories/database_runs_repository.dart     |  15 ++-
 lib/data/repositories/runs_repository.dart         |  19 ++-
 lib/ui/run/run_rows.dart                           | 129 +++++++++++++++++---
 test/completion/outcomes_test.dart                 | 109 ++++++++++++++++-
 test/data/db/past_checklist_origin_test.dart       |  83 +++++++++++--
 .../repositories/past_checklist_head_test.dart     |  93 ++++++++++++--
 .../repositories/runs_repository_closing_test.dart |   3 +-
 test/support/fake_runs_repository.dart             |   9 +-
 test/ui/run/run_date_settled_test.dart             | 134 +++++++++++++++++++++
 test/ui/run/run_screen_test.dart                   |   5 +
 test/ui/run_closing/abort_cancel_test.dart         |   3 +-
 test/ui/run_closing/confirmation_test.dart         |   3 +-
 test/ui/run_closing/past_sheet_test.dart           |   4 +
 15 files changed, 613 insertions(+), 73 deletions(-)
```

## Found on the way, not corrected (outside the review; for the main session)

**The date field of the run screen jumps back for a moment (behaviour already there at 606a0aa and before).**
- `RunDateTime` gives the field `value: head.date`, the date of the last read.
- When a save answers before the screen has read the run again, `_save` calls `setState`. The field is then rebuilt with the old date. `CalendarDateField.didUpdateWidget` (`date_field.dart`, the branch "the caller ... keeps its own date instead of the one of the text") puts the old date back in the text. The next read puts the typed date back.
- I saw it in outcomes_test: right after a keystroke, the field showed 2026-12-06 again, then 2026-12-05 once the read came. A keystroke typed during that window is compared with the old date and can be lost.
- My real-repository tests wait until the screen has read each typed date back before the next keystroke, so they do not depend on this window.
- On a phone the window lasts as long as the read after a save. I did not change it: it is outside the review and outside FU8. I list it for a device test or a later round.

## FOR THE DEVICE TESTER (the review's cases 1 and 2 now expect the lines)

1. Edit the date IN PLACE in the text, through an earlier valid date, to a later day or back to the same date, and complete. Expected: the two lines are shown.
2. Make a one-digit typo in the year and correct it at once, then complete. Expected: the two lines are shown.
3. Type yesterday and complete without leaving the field. Expected: no lines, "Done" only.
4. Pick yesterday in the calendar and complete. Expected: no lines.

## What I did not do

- S1 and S4 (see above).
- I did not fix the jump-back of the date field (above).
- A kill in the middle of a typed edit leaves the earlier date stored and undecided (M1, point 5).
- No schema change, no change of the file format, no text, no ARB key, no block of app-texts.md, no "Arnaud:" or "History:" line. REQUIREMENTS.md, questions-for-arnaud.md, decisions.md, HANDOFF.md, FORMAT.md and input_data are untouched.
- docs/step-7/database.md and docs/step-7/rules.md are unchanged: no sentence of them became false. database.md describes `origin` (app, typed, scanned) and that it is in the hash, which still holds.
- No device started, no Android build.
- Changes needed in shared files: `docs/step-7/gates.md`, row CHK-31 (S4 of the review).

## Questions for Arnaud

None. M1 is engineering (decision D20). FU18 (a) and (b) are already asked.
