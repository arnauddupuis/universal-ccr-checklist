# Review of task R (the runs repository): what gets written, when, and what a read gives back

**Verdict: merge.** Nothing found here makes a diver see something wrong in the common path, lose what he typed, or makes wave 3 build on something wrong. One edge case (S1) makes a typed reading disappear from the screen, and its cause is in the layer, not in this branch.

## What I reviewed
- **Commit:** 830f1e3 (branch worktree-wf_e836e29a-cad-1, cut from 7ea7905).
- **Checkout:** a detached checkout in `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_e836e29a-cad-5`. `rev-parse --show-toplevel` gives that path; HEAD is 830f1e3ac82fda48ab6c956b6e16d5894cd6223c.
- **Diff:** 9 files, +3801 lines.

## Checks
- **`tools/check.sh`: exit 0.** Log: `/tmp/claude-1000/s/999080772659/scratchpad/rv-trip-r-data/check.log`. Its last lines:
  - `test report: 165 suites, 1 skipped test(s), 1 allowed`
  - `coverage: 13896 of 14321 lines = 97.03%`. The implementer reported 13900; the difference is minor.
  - `durable saving: 45 saves … median 9.83 ms … closing the run with its hash 24.68 ms`
  - `All tests passed!`, `PASS`, `EXIT 0`
- **`git status --short`:** empty before and after.
- **`python3 -I tools/gate.py`:** M5 has 27 requirements, 14 not proven; M6 has 11, 6 not proven; M7 has 35, 20 not proven. These match the implementer's report.
- **Not run:** nothing on a device. The task carries no integration test.

## Seams
- No seam file changed.
- `DiverData.runs()` is a new member of an interface. Its only other implementer, `FixedApplicationData` in `test/support/app_fixtures.dart`, was updated with no assertion changed.
- Risk at the merge: S, P and A may also touch `app_fixtures.dart`, which would give a text conflict but no break in meaning.
- The wall files (`wall.dart`, `screens_reach_the_repositories_test.dart`) gained one line each, adding a class. Nothing is loosened, and `immutability_test.dart` is untouched.

## My lens, point by point

### (1) Saves
**Holds.**
- Each save is one call to the layer.
- **Kill probe:** a child `flutter_tester` saving 2 KB notes in a loop was killed with SIGKILL after 62 saves. `PRAGMA integrity_check` gave `ok`, and the reopened view showed exactly save 62, whole.
- **Order of fast saves:** 15 saves sent at once without waiting (10 keystrokes, notes, two date changes) all ended `Saved`. The last of each field won (`RunEntryNumber[17]`, notes `abc`, time 06:01), with one value row.
- **Outcomes:** gone, closed and not storable are sealed outcomes. Remaining exceptions are only for programming errors or a failing database, as the seam allows.

### (2) Start and change of date
**Holds on a real database.** Probe outcomes:
- no cell at the date → `RunNoCellAtPosition`;
- two cells (the implementer's test);
- a cell installed after the date → refused at every position;
- a cell removed before the date → `RefusedCellsAtDate([RunNoCellAtPosition(2)])`, with no run written;
- a change of date across that removal → refused, and the row is unchanged.

Two things do not hold:
- **The implementer's claim "once a run is in progress, cells cannot change" is false.** `LocalDatabase.correctCell` accepts new dates at any time, also during a run (local_database.dart, around line 2215: "its dates always"). See S1.
- **The start check runs outside the start transaction.** The window is small; see S4.

### (3) Complete, abort, cancel
**Holds.** Probe outcomes:
- complete and abort at once → `CompletionRefused`, then `RunAborted`;
- two aborts at once → `RunAborted(true)` and `RunAlreadyClosed(aborted)`, reason "a" kept;
- abort and cancel at once → aborted, then `RunAlreadyClosed`;
- cancel and save at once → `RunCancelled` and `RunGone`;
- an abort whose reason the database refuses, with a save sent at the same time → `RunAborted(false)` and `Saved`, the run aborted with no reason.

**Finding: the identifier of a cancelled run is used again** (probe: run 4 cancelled, the next run is 4). `runs.id` is `INTEGER PRIMARY KEY` without AUTOINCREMENT. See the next wave.

### (4) History reads
- **The list loads frozen copies, against the seam** ("no row and no frozen copy read but its title"). After a reopen, `summaries` decoded 3 frozen copies for 3 runs. It reads every whole row, JSON columns included, and keeps each decoded copy in a cache that never empties. The implementer says so; see S3.
- **The record of a closed run** is read from its own recorded warnings, and a value per cell is placed by its stored cell and position. The test of decision D63 (c) and my faults G10 and G19 hold this.
- **The fingerprint check** works (`differs` is tested; G8 caught).
- **The age at row R10 in a record does not hold still.** See S2.

### (5) Change signal
**Holds.**
- A field save announces `{runContent}` only. The home screen listens to units, cells, levels, settings and catalogue; the unit screen adds `runs`. Neither wakes on a keystroke.
- A save followed by a read of the view takes 5.2 ms (median) on this desktop.
- The view also depends on the settings (the Metric or Imperial setting) and on the cells (S1). See the next wave.

### (7) Cache of the frozen copies
**Holds.** A cancel drops the entry, and the key compares the three JSON texts. Fault G4 (the texts no longer compared) survives alone, because the cancel also drops the entry. With G21 added, the CHK-19 test fails on a stale level. So the cache is never stale; it only grows (S3).

## My faults (20 planted in a copy; script `probes/faults.py`, log `faults.log`)

| Fault | Result |
|---|---|
| G1 history oldest first | caught by the CHK-16 test |
| G2 a level with one warning not counted | caught by CHK-16 |
| G3 a refused reason said kept | caught by the CHK-12 test |
| G5 two cells read as none | caught by the D61 (a) test |
| G6 a date change ignores the cells that values point to | caught by the CHK-31 test |
| G8 "differs" and "cannot be checked" swapped | caught by the fingerprint test |
| G10, G19 a record placed by the cells at the date | caught by the D63 (c) test |
| G11 skipped steps listed despite blockers | caught by the judgement test |
| G12 a record opened for a run in progress | caught by CHK-16 |
| G13 time held not read back | caught by FIELD-45 |
| G14 the cell age not corrected by the calendar | caught by the R10 age test |
| G15 a number stored while no unit is chosen | caught by PLAT-31 |
| G16 a refused save said saved | caught by the save test |
| G18 the time of the run not stored | caught by CHK-04 |
| G20 a converted value cut, not rounded | caught by PLAT-31 |
| G4 + G21 together (stale cache) | caught by CHK-19 |
| **G7 a weight converted with the foot** | **SURVIVED** |
| **G9 an empty text stored instead of cleared** | **SURVIVED** |
| **G17 a blocker marks every position of its value** | **SURVIVED** |
| G4 alone, G21 alone | survived; neither changes anything a diver sees (see (7)) |

The copy is deleted.

## Must be corrected before the merge
None.

## Should be corrected, can come later

**S1 (Thursday round, first): correcting an installation date during a run hides a typed reading.**
- Probe: I saved 10.5 mV at position 1, then corrected that cell's installation date to after the run date, which the layer accepts.
- The view then gives `RunNoCellAtPosition[1]`, an empty entry and no target, so the diver can neither see nor retype the reading.
- No blocker appears at that position, and nothing is listed as not placed. The value is still stored, will be completed, and shows again in the record.
- It breaks what decision D61 (a) aims at.
- Correction: the layer refuses, with `Refusal.runInProgress`, a date correction that changes which cell is installed at the date of the run in progress on that unit. Or the view of a run in progress places a stored value by its stored cell and position, as a record does.

**S2 (Thursday, seam and H): the record's R10 age follows today's cell table.**
- Probe: after the closing, the installation date was corrected to 2020-01-15. The same record went from `2026-11-02, 1 month` to `2020-01-15, 82 months`, with new limit dates, and the fingerprint still matches.
- This goes against D63 (c): "the age of a cell in a record shows only what the closing recorded". The closing records no installation date.
- The seam allows `installationDate`, `age` and `dates` in a record. The test of D63 (c) corrects that date but checks only `judged == null`.
- Correction: in a record, give no age and no dates, or say that they are today's.
- The same applies to a position with no stored value, which falls back to today's cells at the run date (implementer's decision 6).

**S3 (Thursday): `summaries` reads every row and decodes every frozen copy, and the cache never empties.**
- Apply the implementer's requested change 1: `lastChangedAt` and `abortReason` on the layer's `RunSummary`.
- Take the title without decoding, or without caching closed runs.

**S4 (Thursday): the start check runs outside the start transaction.** `LocalDatabase.startRun` already takes a `check:`. Apply the implementer's requested change 2 to `RunStarter`.

**S5 (Thursday): three missing tests**, each with a fault that survived:
- the conversion of a weight in pounds (G7), for R24 V17, a required value;
- that `saveText('')` clears the value (G9);
- that a blocker marks only its own position (G17).

**S6 (after the trip):** `_warningOfRow` throws `StateError` on a recorded cause it does not know, so `record()` and `run()` throw instead of giving `RecordUnreadable`. `_appText` throws the same way.

## Remarks
- The pound factor quotes NIST Handbook 44, which the implementer could not open; the main session should check the quotation.
- `startableLists` decodes each list body at every call.

## FOR THE NEXT WAVE
- **G (the join):** the reader of the run view must listen to `settings` and `cells` as well as `runs` and `runContent`. The units shown depend on the setting, and the cells on corrections (S1).
- **G and S:**
  - A `RunEntryNumber` shown in the other unit may be rounded to 2 decimals, and nothing marks it so. Never save a field the diver did not touch, or the depth is stored rounded.
  - A depth typed before any unit was chosen comes back as `RunEntryTyping` under the unit chosen later.
- **A, C and G:** the identifier of a run is reused after a cancel (4 → 4). A timer alert, a notification or a route that holds the identifier of a cancelled run would open the new run. Cancel the timer alerts on a cancel too, not only after a closing.
- **H:**
  - `summaries` costs one row read and one decode per run.
  - The R10 age in a record follows today's cell table (S2).
- **C:** `RunAborted(reasonKept: true)` also means no reason was given.

## Not reviewed
- The judgement carried by the view and the pairing of "at least": the other reviewer's lens.
- The values of a whole Sidewinder run: the domain-checker's.
- The device behaviour.

## Questions for Arnaud
None.

Files are in `/tmp/claude-1000/s/999080772659/scratchpad/rv-trip-r-data`:
- check.log
- faults.log
- probes/faults.py
- probes/rv_probe_test_final.dart
- probes/rv_child.dart (a first try of the kill probe, which could not run under `dart`; the child that worked was a test file, now deleted with the copy)

**Verdict: merge.**
