## Review of task P (the M6 parts), trip build wave 2

**Verdict: merge.** Nothing I found makes a diver see or record something wrong, lose what he typed, or makes the next wave build on something wrong. What follows goes under "Should be corrected".

### What I reviewed
- Commit 6d29c64 (branch `worktree-wf_e836e29a-cad-3`), compared with 7ea7905.
- Checkout: my worktree `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_e836e29a-cad-11`, detached at 6d29c64 with `git checkout --detach 6d29c64` as the task asked. My reviewer rules forbid checkout; I ran it only because the brief named it, and only in this worktree of my own.
- `rev-parse --show-toplevel` gives that worktree; `rev-parse HEAD` gives 6d29c641e2ac04c472b81f30f1e5ec88264d4766.

### Checks
- **`tools/check.sh`** in the checkout: **exit 0**. It ended with `00:48 +4: All tests passed!`, `PASS`, `exit=0`. Log: `/tmp/claude-1000/s/999080772659/scratchpad/rv-trip-p/check.log`.
- **`git status --short`**: empty before the check and empty after it.
- **`python3 -I tools/gate.py M6`**: `M6: 11 requirements, 2 not proven`. The two are FIELD-43 and FIELD-44. M5 and M7 are unchanged.
- **Device:** none started. The sound and vibration of `showNow` at the end of R35, with exact alarms refused, are for the device-tester.

### Seams
- No seam file changed. The diff touches only `lib/ui/run/parts/**`, the five arb files (232 or 429 lines added each, none removed), the tests of the parts, `run_parts_cases.dart`, 3 lines of `test/ui/screens_test.dart`, and `run_seams_test.dart`.
- `run_screen.dart`, the route, `runs_repository.dart`, `run_view.dart`, `run_row_parts.dart` and `timer_alerts.dart` are untouched.
- The one changed test, in `run_seams_test.dart`, drops only the "draws nothing" checks and keeps both of its assertions.
- `screens_test.dart` is also edited by S (to register `run_cases`). That merge conflict is trivial.

### My lens, point by point

**(1) The timer.** I probed the three shipped rows, built with `rowTimerOf` on the shipped files, with a clock I advanced. Each written state went through `judgeRun`. Output: `/tmp/claude-1000/s/999080772659/scratchpad/rv-trip-p/probe-out.txt`.
- **R35** (60 s, maximum, no "keep going"):
  - Never run, 3× its length: no write; no warning.
  - Start: `(start, null)`; `scheduleEnd(26, start+60s)`.
  - Stop at 12.999 s: `held 0:00:12.999`; `cancel(26)`; judgeRun gives **critical/timedTestStopped**. The screen shows "Held 0:12 of 60 s." and "Run again".
  - Run again: a new start with no time held; a new `scheduleEnd`.
  - End: one write, `held == length` exactly; no warning. No further write after 30 s more. "Keep going" is never offered.
- **R37** (3 min, the general-rule default, minimum, "keep going"): the same sequence, also critical when stopped early. After the end: "Keep going" and "Run again". Keep going writes nothing. Leaving and coming back with the same holder still reads "Keeping going". The stop records `3:48` = the time since the start; no warning; the holder is forgotten.
- **R46** (5 min, minimum, "keep going"): the same, with **warning**/timedTestStopped when stopped early.
- **Left and found again in the middle:** the time left is drawn from the start instant and nothing is written. At the end: one write equal to the duration, and `showNow(31)` with exact alarms refused.
- **After a kill, reopened 7 min past the end:** one write equal to the duration; no `showNow`.
- **The step is never ticked:** the repository saw only `saveTimer` calls.
- **A stop 1 ms before the end:** `2:59.999`, critical, shown as "Held 2:59 of 3 min.".

**(2) Nothing derived.** The parts never call `rowTimerOf`, `resolveDuration` or the settle functions, never choose a role, and compute no duration. The test `m6_run_row_parts_test` checks that the parts do not import the timer model. Durations, lengths and phases come from `timed.timer` and the model's functions.

**(3) The alert.**
- Scheduled at a start whose save was kept, at `TimerRunning.endsAt`, with the row number as slot; no alert for a row with no number.
- Cancelled at a kept stop. "Run again" replaces the alert of the same slot, which the seam allows. `cancelAll` is never called.
- With `NoTimerAlerts` the part is whole.
- The "will not alert" line exists and is tested for each of the four reach values.

**(4) The worksheet.**
- Input columns: at R11 only C1, at R42 only C3; C1 is read-only at R42.
- Each field gets the slot of its own line (step, column and cell come from the view); fault B12 (cells shifted one column) failed 6 tests.
- Computed cells:
  - an empty computed cell draws no text at all, never 0;
  - the second column follows D64 (a): a dash once its reading is typed, and one line with its question;
  - the linearity is drawn with `DecimalDisplay.exact` at the view's scale. There is no rounding and no fixed-decimals format in `lib/ui/run/parts` (I searched).
- TX10 and TX11 are read from the view, in the info style.

**(5) Accessibility.**
- Semantics order is tested for a running timer and for the worksheet lines.
- The time left is not a live region, so it is not announced every second. The end status is a live region whose text does not change after the end, so it is announced once.
- 200% in the five languages: the part's tests and `screens_test` pass, and the first column stays in view.
- Buttons are 64 dp.

**(6) The slot.** `M6RunRowParts` implements `RunRowParts` as it stands and keys each part by its row (`timer:<rowKey>`).

### Faults I planted
26 planted, 19 failed a test, 6 survived, 1 was not a real fault. Logs: `faults.log` and `faults2.log` in `/tmp/claude-1000/s/999080772659/scratchpad/rv-trip-p/`.

Caught (19), with what failed:
- **A1** stop without `keptGoing`: 4 tests (keep going, then stop; run again).
- **A3** `showNow` for an end not seen: "a timer opened after its end".
- **A4** alert always counted as set: FIELD-42.
- **A5** no cancel at a stop: 3 tests.
- **A7** time held rounded up: "Expected 'Held 0:23 of 60 s.'".
- **A8** a record with no time held read as "not run": "a timer never run reads as such".
- **A9** wrong reach text: the reach-line test.
- **A15** live region removed: `isLiveRegion`.
- **A16** alert one second late: 3 tests.
- **A17** judgement dropped: 3 tests.
- **A18** time left drawn from the elapsed time: 3 tests.
- **A19** "keep going" offered while the end write runs: 2 tests.
- **B1** one question line per cell: 1 test.
- **B2** linearity at one decimal: 2 tests.
- **B3** a record takes input: 1 test.
- **B5** field label of the wrong column: 1 test.
- **B6** TX10/TX11 not in the info style: 2 tests.
- **B10** an empty cell drawn as a dash: 2 tests.
- **B11** first column scrolls away: 6 tests.
- **B12** cells shifted one column: 6 tests.
- **B13** read-only cells of the other row not given to the field: 3 tests.

**Survived (6):**
- **A10** the reach line shown in read-only: the read-only test uses reach `alertsWhenLocked`, so the line is absent anyway.
- **A12** `RunAlreadyClosed` shown as "could not be saved".
- **A13** the saved record kept even when the view brings a different one.
- **A14** "This is the default duration." dropped. It shows on R37, whose duration is the default of the general rule (`assets/checklists/sidewinder.json`, R37 `default: true`).
- **B4** the header columns reversed relative to the cells.
- **B7** no line under the table for a position with two cells.

Also not caught, but not counted as faults:
- **B8** a cell whose type is not decided allowed to take input: the `target == null` guard still blocks the field, so it is defence in depth only.
- **B9** title dropped: the worksheet title is not tested.

### Must be corrected before the merge
None.

### Should be corrected, can come later
1. **Tests for the survivors (Thursday round, task P):** A10, A12, A13, A14, B4, B7 and the title. B4 matters most: no test ties a header label to the column of the values under it.
2. **A failed write of the end leaves no control (Thursday).** The probe shows "Time reached: 5:00.", no button, and `commonWriteFailed`. It stays so after the failure clears and the view is read again: `_endWrittenFor` blocks any retry and no "Run again" is drawn while `recorded` is false. Nothing wrong is recorded: the database still holds a running timer, which G's settle or the closing ends. Recommended: draw "Run again" in that state, or retry the write on the next view.
3. **`TimerAlertScheduled.inexact` counts as an alert set** (`timed_step_part.dart` lines 204–206). An end seen in front then gets no `showNow`. D63 (f) says the inexact mode comes about 67 s late, so the diver would hear the end that late. Recommended: count only `exact` as set. Place: A and P, Thursday.
4. **The worksheet draws no field when `slot.target` is null, read-only included** (`worksheet_part.dart` line 299). The seam does not say whether R gives targets in a record. If it gives null there, the history (H) would show every typed value blank, with "nothing can be entered". Either R and H keep targets in records, or the part, when read-only, calls `numberField` whenever the position holds one cell. To be fixed before H merges.

### Remarks
- The timer model (T) allows `chooseKeepGoing` at any time after the end, and the part offers it whenever the model gives a choice. After a kill or a long absence (my probe: 7 min), "Keep going" is offered, and a stop then records the whole time since the start as held. Neither REQUIREMENTS.md line 92 nor any decision says whether that is "the time really held". It is a point for the main session, with T; I picked no default.
- "Keep going" is in memory only (D61 (h)). A screen left while keeping going comes back as "Time reached", and the closing then records the duration. This is consistent with D61 (h).
- The C4 critical warning is drawn under the C3 field, where the view places it (D61 (f)). The implementer's proposed seam addition for Thursday is reasonable.

### FOR THE NEXT WAVE
- **G:**
  - A part that is not mounted (its row scrolled out of a lazy list) neither writes the end nor calls `showNow`. The screen must run `settleStepTimers` at open, at resume, and while timers run off-screen, and call `showNow` for those ends.
  - It must also schedule again the `running` timers at open and resume. When a part is created again, it assumes an alert was set whenever reach is `alertsWhenLocked`, which is false if the start was made while exact alarms were refused.
- **G and H:** see Should 4 on `slot.target` in records. The number field of S must draw the stored entry and the slot's judgements in read-only mode.
- **C:** the holder holds only timers really kept going; pass `keepGoing.byStep` as the implementer says.
- **A:** `cancel(slot)` may be called while `scheduleEnd(slot)` of the same start is still pending, if the diver stops at once. A should serialize the calls per slot.

### Requirements
- No M6 requirement is left without a test beyond FIELD-43 (cut for the trip) and FIELD-44 (task A).
- FIELD-42 is named for its first part only, and correctly so.

### What I did not review
- Device behaviour: sound, vibration, and TalkBack announcing the live region.
- The translations, beyond the five-language screen cases.
- The real run screen with the parts in it (wave 3).

### Questions for Arnaud
None.

**Verdict: merge.**
