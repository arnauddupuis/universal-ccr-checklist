## Review of task S (the run screen), trip build wave 2. Lens: state and writes

**Reviewed:** commit 3d1bb4b (branch worktree-wf_e836e29a-cad-2, cut from 7ea7905). I read it in my worktree `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_e836e29a-cad-9`, detached at 3d1bb4be3343ea5153259384ad7a92dfb8bd9eba. `git rev-parse --show-toplevel` printed that worktree path.

### Seams
**No seam changed.** The diff 7ea7905..3d1bb4b does not touch:
- runs_repository.dart, run_view.dart, run_row_parts.dart, timer_alerts.dart
- route_arguments, run_closing/*, test/support/fake_runs_repository.dart

app_navigation.dart gets 2 lines (the import and the registration). MainActivity.kt is S's own file.

### Checks
- **`tools/check.sh`** in the checkout: **exit 0**.
  - `03:07 +4511 ~1: All tests passed!`
  - `test report: 169 suites, 1 skipped test(s), 1 allowed`
  - `coverage: 14292 of 14668 lines = 97.44% (minimum 85%)`
  - integration tests: `01:07 +5: All tests passed!`, then `PASS`
  - Log: /tmp/claude-1000/s/999080772659/scratchpad/rv-trip-s-state/check.log
- **`git status --short`**: empty before and after.
- **`python3 -I tools/gate.py M5`**: `M5: 27 requirements, 6 not proven`. This matches the implementer's report.
- **Not run (needs a device or wave 3):**
  - the save-and-kill phases;
  - FLAG_KEEP_SCREEN_ON on the Pixel;
  - TalkBack.

### My lens, point by point
Probes are in /tmp/claude-1000/s/999080772659/scratchpad/rv-trip-s-state/copy/test/ui/run/zz_probe_test.dart and zz_probe2_test.dart. The log is probe.log beside them.

**(1) The queue: holds.**
- Ten fast changes with the writes held: one write at a time, 10 land in order, the last one wins, and the field shows all of it (P1).
- Two fields changed alternately: they land in order (P2).
- A write that fails in the middle: the later writes still go, and "not saved" goes away once a later write succeeds (P3).
- The last write fails: the text is kept, "not saved" is shown, and a read of the old value does not replace it (P3b).
- Leaving the screen with writes held: they all land. The queue outlives the State, and `runWrite` catches everything, so the chain never breaks (P4 for a number, P9 for the notes).
- But a failure after the screen is left is only logged. Nobody tells the diver.

**(2) Reads: hold, with two exceptions.**
- A read never replaces the focused field and does refresh the other fields (probe Q1). A focused text field is not replaced (Q2). A text that is not yet a number comes back as typed (P10, and the existing test).
- **Exception (a), a stale read replaces a field just left (P5 fails).** Type "1", then "12", leave the field, then a read carrying "1" arrives: the field shows "1". The cause is in run_fields.dart:283: `_seen` is set to the view's entry at the time of the change, not to what was typed. With the real repository, a read that started before the second save ended is followed by one more read, so the field corrects itself after one read.
- **Exception (b), a failed read removes the whole list (P8 fails).** The cause is the D44 (e) rule of `ReadingViewModel`. Text whose save had failed is then gone, and the focus with it.

**(3) The box: holds, with one exception.**
- One touch passes, a second clears, and a touch while the write runs sends nothing (existing test).
- The second control cannot mark failed or skipped by a slip: it opens a sheet.
- Skip is offered only when `maySkip` (FIELD-34 test).
- **Exception (P7 fails):** a second touch after the write ended but before the read arrives writes again (`['saveStepState(41, fixture.R8, passed)' ×2]`). It is the same value, so no harm to the data. But if the read lands between the two touches of a double tap, the step is cleared. That is visible on the row, and the completion blockers catch a mandatory step.

**(4) Warnings: hold.**
- Nothing is judged in lib/ui/run. The only import from rules is `LimitForm`, a type. Levels come from `warning.level`. `"At or above"` versus `"above"` comes from `limit.numberRaises` in the view.
- The judgements of a focused number field wait for the field to lose the focus.

**(5) Reopening: holds within the process only.**
- The screen opens at the row given by the route, else the row last changed, else the first step not answered.
- After a kill, the place is lost (`MemoryRunPlaces`). Brief item 5 said "kept in the settings store", so this departs from the brief. The implementer says so and asks for a settings key.
- Everything else is rebuilt from the repository alone.

**(6) A screen on top: holds.** The existing test covers what is typed, a held write, the focus and the screen-on flag.

**(7) Closing stubs and the parts slot: hold.**
- The closing stubs are placed and unchanged.
- The parts slot is used with `PlainRunRowParts`.
- No file of lib/ui/run imports lib/ui/run/parts.

**(8) Seams:** unchanged (see above).

### Faults (23 planted in the copy; the suites of test/ui/run were run for each)
13 were caught:

| Fault | Test that failed |
|---|---|
| Q1: writes not queued | write_queue "a slow…" |
| Q2: a failed write stops the later writes | fields, queue |
| N1: number field, focus guard removed | fields "a number typed" |
| N3: number field, `_seen` guard removed | fields |
| N5: a half-typed text not saved | fields |
| N6: number judgements while focused | fields "the judgements" |
| B1: a passed box passes again | screen "a touch on a passed box" |
| S1: the place not kept | screen "left and found again" |
| S2: the opening ignores the place | screen "left and found again" |
| S4: unplaced judgements not drawn | screen "what the view holds about the run" |
| S5: paused counts as foreground | screen "the screen kept on" |
| D1: refused date not said | screen "the header" |
| R1: closed-run number field editable | screen "a closed run" |

10 were missed:
- **N2:** the `_running>0` guard removed. No test has a read carrying a different entry while the write runs.
- **N4:** the trouble of an older write wins.
- **T1:** text field, focus guard removed.
- **T2:** text field judgements shown while focused.
- **T3:** text field, `_seen` guard removed. With T1 and T2, the guards of RunTextField (diver, location, buddy, notes, text values) have no test at all.
- **B2:** a step write that fails never says "not saved".
- **B3:** the guard in `_otherAnswers` removed. Not a real gap: the button is already disabled while a write runs.
- **S3:** `_beforeClosing` does not wait for the queue.
- **W1:** a worksheet slot with no target gets a field. That field would crash on `slot.target!` at the first character typed.
- **K1:** a new `RunKeepGoing` on each build (decision D64 (c)).

### Must be corrected before the merge
None.

### Should be corrected, can come later
1. **The worksheet fallback loses the state of its fields** (run_rows.dart:1095-1191; probes P6 and P6b). Its children are unkeyed `Padding`s. When a computed cell above a field goes between `ComputationMissing` and `ComputationNotDone` or `ShownNumber`, every field after it is built again:
   - the focused field loses its focus (P6: `Expected: true Actual: <false>`);
   - text whose save failed is silently replaced by the stored value, and "not saved" disappears (P6b: `Expected: '5' Actual: ''`).

   The real Sidewinder sheet produces exactly this change (M4: a `ComputationNotDone` appears once the reading is typed).
   - Fix: give each child a `ValueKey` (position plus columnId).
   - When: in G (wave 3) if the fallback ships, else on Thursday.
2. **Missing tests:** the text-field guards (T1, T2, T3); "not saved" on a step (B2); `beforeClosing` waits for the queue (S3), which C relies on so that the last typed value is in the record; a worksheet slot with no target (W1); one holder for the life of the screen (K1). When: Thursday, or G and C.
3. **The stale read (P5).** Fix: set `_seen` to the entry built from what was typed, not to `widget.slot.entry`. When: Thursday.
4. **A double touch after the write ends (P7).** Fix: keep the box busy until a read shows the asked state, or until the next read. When: Thursday.
5. **Reopening after a kill.**
   - The main session should add the settings key the implementer asked for, then one line in run_routes.dart. When: before the trip if possible.
   - CHK-27 is proven in the process only.
6. **A failed read removes the list (P8).** Fix: on the run screen, keep the last list with a "could not be read, try again" line, rather than removing it. When: after the trip, unless D44 (e) is revisited.
7. **A number with more decimals than allowed** (`spec.maxDecimals`, else 2) is saved as typed and said as "Not a number yet… counted as missing". That is not silent, but the reason given is wrong. Fix: a message for too many decimals. When: Thursday.

### Remarks
- `FakeScreenAwake` sits in lib/, not in test/.
- The bottom sheet and the date picker are routes on top, so the screen-on flag is released while either is open. That is harmless.
- `RunTimerFallback` follows the round-2 contract (`timed.timer`). The doc of run_row_parts.dart:18-20 is still stale, as the round-2 review said.

### FOR THE NEXT WAVE
- **C:**
  - `beforeClosing` waits only for writes ASKED before it is called, and no test proves even that. C must test it.
  - `openRun(context, runId, focusStepKey: …)` from a blocker PUSHES A SECOND run screen of the same run on top of the first, with a second queue and a second keep-going holder. Pop back to the existing screen and scroll there instead.
- **G:**
  - If the worksheet fallback can still render (a part that returns null), key its children first (Should 1).
  - When the repository joins, the no-phase integration test fails on purpose. Replace it in the same commit.
- **H:** a `RunRowsContext` with `readOnly: true` still builds `RunNumberField`s, as read-only text.

### Questions for Arnaud
none

**Verdict: merge**
