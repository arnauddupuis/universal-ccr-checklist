## Review of task T, the timer model: commit 604a5a5

**What I reviewed.** I reviewed commit `604a5a5` on branch `worktree-wf_7a297838-bd1-2`, cut from `b1869aa`. I read it in my own detached checkout at `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_7a297838-bd1-7`; `git rev-parse HEAD` gives `604a5a531ca27c85c19ba5c245d9590f96e7db17`. The diff adds five files and changes nothing else: `lib/ui/run/timers/timer_model.dart` and four files under `test/timers/`.

### tools/check.sh
- **Command:** `bash tools/check.sh`, run in my checkout.
- **Exit code:** 0.
- **Last lines:**
  - `test report: 148 suites, 1 skipped test(s), 1 allowed`
  - `coverage: 12128 of 12414 lines = 97.70% (minimum 85%)`
  - `durable saving: 45 saves ... median 10.85 ms` … `All tests passed!` `PASS`
- **`git status --short`:** empty before and empty after.
- **`python3 -I tools/gate.py M6`:** `11 requirements, 7 not proven`. FIELD-09, FIELD-11, FIELD-41 and FIELD-45 are now named. Still not proven: FIELD-42, 43 and 44, and LIN-06, 07, 08 and 15.
- **Device:** none is part of this task's gate. `timer_background_test` belongs to task A.

### My lens, point by point

**(1) What the model records, run through the rules.** I wrote a probe in a copy: the model's output went into `judgeRun` on the shipped `sidewinder.json` and `cell-types.json`. The log was printed to the console. The probe file is kept at `/tmp/claude-1000/s/999080772659/scratchpad/rv-trip-t/probe/probe_timer_rules_test.dart`; the copy is deleted.

What the diver is told on the three shipped rows:

| Case | R35 and R37 (negative and positive check) | R46 (pre-breathe) |
|---|---|---|
| No timer run | held null, nothing | held null, nothing |
| Stopped at once | held 0, critical, GR11 | held 0, warning, GR10 |
| Stopped 1 µs before the end | held cut to 59.999 s or 2:59.999, critical | 4:59.999, warning |
| Stopped on the end | the duration exactly, nothing | the duration exactly, nothing |
| End seen 1 hour late, settled | the duration exactly, nothing | the duration exactly, nothing |
| Clock moved back, then stopped | held 0, critical | held 0, warning |
| Still running at the closing, half way | the time elapsed, critical (D61 (h)) | the time elapsed, warning |
| Kept going, stopped 7 s past the end | R37: 3:07, nothing (R35: no keep going, nothing to stop) | 5:07, nothing |

- The same levels come out when the step is recorded as skipped. So an optional R46 left unticked whose timer was still running at the closing gets one orange warning. That follows L92 ("this includes the pre-breathe") and D61 (h).
- Invented rows give the same pattern:
  - a negative check and a positive check with no duration take 60 s and 3 min, from GR1 and GR2;
  - a row with no role and a maximum of 13.5 s gives warning GR10;
  - an open role with a duration of its own gives that duration.
- The model never writes 0 for a timer that did not run.
- The automatic end always records the duration exactly.

**(2) Time.**
- The boundaries are exact:
  - the end is reached at `elapsed >= length`;
  - one microsecond before the end, the screen shows "1 s" left, never 0.
- A start is cut to the millisecond in UTC, which matches `drift_local_database.dart` line 883.
- A clock moved back gives an elapsed time of 0 and sets `clockMovedBack`.
- When the screen comes back, a timer whose end has passed is settled with the duration, never with the time to "now".
- A clock moved forward cannot be detected from a wall clock: see the remarks.

**(3) Keep going, run again, stop, optional row.**
- "Keep going" is never offered on a maximum, also when the screen asks for it.
- "Run again" overwrites the earlier time held.
- An optional row with no timer run records nothing.
- One gap: see "Should be corrected", item 3.

**(4) Pure.** The model imports only `data/format` and `rules`. It has no Flutter import, no clock of its own and no import of the layer. A test checks this, and the wall test passed inside `check.sh`.

**(5) Gate tests.**
- Each requirement number sits beside its quote, and `quoteOf` checks the quote word for word against its line of REQUIREMENTS.md: FIELD-09 and FIELD-10 at L91, FIELD-41 at L91, FIELD-45 at L92, FIELD-11 at L93, PRE-17b and PRE-18 at L219.
- The rows of `requirements-coverage.md` agree with them.
- No duration is typed into the tests: each is read from the quoted sentence or from the generated file.

**(6) What the timer part of tomorrow needs.**
- To draw a timer every second, `timerPhase` with `shownRemaining`, `shownElapsed`, `endsAt`, `canStart` and `canStop` is enough.
- To save, `startTimer`, `stopTimer` and `settleTimer` return records that fit `saveTimer` of the seams. Their start is never null.
- But the seam does not connect: see "Should be corrected", item 1.

### Faults planted
I planted 14 faults of my own, in a copy, with `/tmp/claude-1000/s/999080772659/scratchpad/rv-trip-t/faults.py`. The log is `/tmp/claude-1000/s/999080772659/scratchpad/rv-trip-t/faults.log`. Every fault made `flutter test test/timers` exit 1.

| Fault | Tests failed |
|---|---|
| M1: the end reached at `>` instead of `>=` | 7 |
| M2: the time elapsed shown rounded up | 10 |
| M3: `clockMovedBack` never set | 1 |
| M4: `endsAt` computed from "now" | 1 |
| M8: "keep going" offered unless explicitly not offered | 2 |
| M9: the whole-millisecond check dropped | 1 |
| M10: an open role takes the "default" duration | 1 |
| M11: the closing ignores "keep going" | 1 |
| M14: a time held at or above the duration read as "reached" | 1 |
| M16: a negative time held accepted | 1 |
| M20: the time left wrong by 1 µs | 15 |
| M21: the running list drops a timer whose clock moved back | 1 |
| M23: settle writes an end that is already recorded | 1 |
| M24: keep going counted from the end, not from the start | 6 |

I did not rerun the implementer's 16 faults.

### Must be corrected before the merge
None.

### Should be corrected, can come later
1. **The seam does not connect. Decide it before wave 2 starts, in the briefs of R, P and G.**
   - Z's seam (branch `worktree-wf_7a297838-bd1-4`) hands P a `RunTimedView` (`role`, `DurationResolution duration`, `startedAt`, `held`), and `RunView` carries no `ChecklistRow`, no `ChecklistList` and no `CellTypesFile`.
   - T's API needs `rowTimerOf(ChecklistRow, CellTypesFile)` and `settleTimers(list:, cellTypes:, …)`. Its `TimedRow._` constructor is private.
   - So P cannot build a `TimedRow`, and G cannot call `settleTimers`, from what the seam gives them.
   - The two also disagree in meaning: `RunTimedView.role` is "the single decided role, or null", resolved through `resolveDuration`. `rowTimerOf` gives `TimerNotDecided(WaitsFor(question))` for an open role with no duration of its own, and `TimerNotSupported(severalRoles)` for a row with several roles. If P re-derives the timer from the view, the timer and the stored record can disagree.
   - Recommended correction: R builds the timer once with `rowTimerOf` on the frozen row and cell types, and `RunTimedView` carries the `RowTimer`. To avoid `lib/data/repositories` importing `lib/ui`, move the pure model to `lib/rules/` (or a `lib/core` path).
   - G then settles row by row with the public `settleTimer` and `timerPhase` (to collect `RunningTimer`), or T adds a `settleTimers` that takes `(stepKey, TimedRow, TimerRecord)` triples.
   - No shipped row differs today. This is the only point that can cost wave 2 time.
2. **The gate names FIELD-09 and FIELD-41 for model logic only. Fix in task P.**
   - The test named FIELD-09 proves that a timer phase exists and that R35, R37 and R46 have one. "shows the duration … offers a button" is a screen behaviour.
   - Because the model test names it, `gate.py` now counts FIELD-09 as proven for M6 although no screen exists yet. The same holds in part for FIELD-41: the button is not offered on the screen.
   - P's widget test must name FIELD-09 and FIELD-41 too. Whoever reviews the M6 gate after the trip must check this by hand: `gates.md` line 40 says the script cannot see it.
3. **"Keep going" chosen before the end is saved records only the duration. Fix in task P, or in T in the Thursday correction round.**
   - While `held == null` and the end has passed, `timerPhase` returns `TimerReached(recorded: false, keepGoing: true)` and ignores `keptGoing`.
   - If the diver taps "Keep going" before the screen's settle write lands, a later stop or the closing records the duration (probe: R37 3:00 and R46 5:00 instead of 3:07 and 5:07).
   - This never raises a false warning, but it is not "the time … really held" (L92).
   - Correction: either `stopTimer` treats `keptGoing` on an end not yet recorded where keep going is offered as keeping going, or the screen disables "Keep going" until `recorded` is true.
4. **Rules seam not tested together. Fix in task R, or in wave 4.** No test of T runs the model's output through `judgeRun`. My probe did, and it holds today. A test in R that does this on the shipped R35, R37 and R46 would tie the two together.

### Remarks
- **Clock moved forward.** A wall clock jumped forward while a timer runs (an NTP correction) makes the end come early, and the duration is recorded as reached although it was not held. The model cannot see this. The screen could pass `now` as `startedAt + Stopwatch elapsed` while it stays in front, and use the wall clock only after a restart.
- **Clock moved back.** The time left stays frozen at the full duration until the clock passes the start again. A stop then records 0, which gives a critical warning on R35 and R37. This is the conservative choice and is the implementer's decision 1. The screen should say why, using `clockMovedBack`.
- **Keep going after a long absence.** After a restart, "Keep going" counts from the start, including the time the application was away. That follows D61 (h), which keeps the choice in memory.
- The implementer's departures from the map (`startTimer` takes the current record; two calls instead of `timerOf`; the millisecond precision; several roles refused) are sound, and the code bears them out.

### For the next wave
- **Keep-going flag.** Reset `keptGoing` to false on every start ("run again"). Otherwise the next end goes straight into keeping going without the diver choosing it.
- **Write each end the model reports.** When `timerPhase` gives `TimerReached(recorded: false)`, write what `settleTimer` returns at once. Offer "Keep going" only once `recorded` is true, unless item 3 above is fixed in the model.
- **Before a closing.** Call `timersAtClosing` with the set of steps kept going, and wait for its writes to finish before the confirmation judges the run.
- **Alarms.** `RunningTimer.endsAt` is in UTC on the wall clock: schedule alarms from it. A timer kept going is not in `running`, so it has no alarm.
- **The step state.** The model never touches it: the end of a timer ticks nothing (map P16), and the part must not either.

### Questions for Arnaud
None.

### Verdict
merge
