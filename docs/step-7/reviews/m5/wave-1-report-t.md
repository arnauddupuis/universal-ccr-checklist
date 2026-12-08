## Task T, the timer model: report

The pure timer model is built, with its tests, in one commit: `604a5a5`. `tools/check.sh` exits 0 on that commit and the tree is clean. No step of the task is left open, and I stopped on nothing.

### `tools/check.sh`
- **Before any change**, as the brief asked: exit 1. Every other step passed. It failed only because I created my three test files while it was running. The output said `not run: test/timers/row_timer_test.dart is not a suite of the report` (the same for `settle_test.dart` and `timer_gate_test.dart`), then `FAIL: python3 -I tools/test_report.py build/test-report.json`.
- **On `604a5a5`**: exit 0. The Linux integration tests ran inside it. Last lines:
```
test report: 148 suites, 1 skipped test(s), 1 allowed
coverage: 12128 of 12414 lines = 97.70% (minimum 85%), 134 files under lib/, 8 excluded
== integration tests on the Linux target
durable saving: 45 saves ... median 13.53 ms, slowest 24.89 ms ...
PASS
exit=0
```
- `flutter test test/timers`: `+101: All tests passed!`
- The model's own coverage in `coverage/lcov.info` is 135 of 143 lines.

### Gate lines (`python3 -I tools/gate.py`)
- **M5**: `27 requirements, 27 not proven` (unchanged).
- **M6**: `11 requirements, 7 not proven`.
  - Now proven, each in `test/timers/timer_gate_test.dart`: FIELD-09, FIELD-41, FIELD-45 (also in `settle_test.dart`), FIELD-11.
  - Still not proven: FIELD-42, 43 and 44 (tasks A and P), and LIN-06, 07, 08 and 15 (tasks W and P).
- **M7**: `35 requirements, 34 not proven` (unchanged).
- Also named now: FIELD-10 (M3), and PRE-17b and PRE-18 (MC).

### Git
- Worktree: `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_7a297838-bd1-2`
- Branch: `worktree-wf_7a297838-bd1-2`
- Started from `b1869aa`; `git merge-base --is-ancestor` exits 0 for both `b1869aa` and `main`.
- One commit: `604a5a5`. `git status --short` prints nothing.

### What I built (all in `604a5a5`)
- **`lib/ui/run/timers/timer_model.dart`** (new). Pure Dart: it imports only `lib/data/format` and `lib/rules`, has no clock, and imports nothing from `lib/data/db`. The wall test passed inside `check.sh`.
  - The timer of a row, asked only for the row's own decided role.
  - What the timer shows at a given "now": not started, running (time elapsed and time left), ended by itself, kept going, stopped.
  - What is recorded as the time held in each case:
    - no timer run: nothing, never 0;
    - stopped before the end: the time since the start, cut to whole milliseconds;
    - automatic end: the duration exactly, never "now";
    - kept going then stopped: the time since the start, never below the duration;
    - still running at the closing: the time elapsed (D61 (h)).
  - "Keep going" is never offered on a maximum, even when the screen asks for it.
  - `settleTimers` for when the screen opens or comes back, `timersAtClosing` for completion and abort, and "run again", which overwrites.
  - A clock moved back gives a time elapsed of 0, never a negative one.
- **`test/timers/`** (new): `timer_gate_test.dart` (the M6 gate, one table over five timed rows), `settle_test.dart`, `row_timer_test.dart`, and `support/timer_fixtures.dart`.
  - They run on the real `assets/checklists/sidewinder.json` and `cell-types.json`, decoded as shipped.
  - Every expected duration is read from a quoted sentence of REQUIREMENTS.md by a pattern with no digit, or computed through the rules. Instants, invented rows and invented numbers are marked INVENTED.

### Where I left the plan or the map, and why
1. **`startTimer` takes the current record and the row**, not only `now`. It returns null when the timer runs or keeps going. Without the current record a "run again that adds" could not be written in the code at all, so no test could catch it. With it, the brief's fault F6 is caught.
2. **The map's `timerOf(row, cellTypes, record, now, {keptGoing})` is two calls.** `rowTimerOf(row, cellTypes)` resolves the row once; `timerPhase(timed, record, now, {keptGoing})` is called on every tick.
3. **The layer stores milliseconds** (`drift_local_database.dart` writes `millisecondsSinceEpoch` and `inMilliseconds`). So a start is cut to the millisecond in UTC, and a duration that is not a whole number of milliseconds is refused as `TimerNotSupported`. Otherwise its automatic end would be stored shorter than the duration, and the rules would judge it "stopped before its duration".
4. **A row with several roles** gives `TimerNotSupported(severalRoles)`. The map, point O8, puts such rows later, with a test that refuses them clearly. No shipped row has several roles: I checked the generated file.

### Requirements my tests now prove
All in `timer_gate_test.dart`, each beside its quoted sentence:
- **FIELD-09**, its model part only (L91 "the application shows the duration of the test and offers a button to run a timer if the user wants to."): before a start the timer is ready and nothing is recorded. On the shipped Sidewinder, the timed rows are exactly R35, R37 and R46; the oxygen flush R42 has none.
- **FIELD-10** (L91 "...the default is 60 seconds for the negative check, as a maximum, and 3 minutes for the positive check."):
  - an invented negative check, with no duration and with "default, keep going yes", takes the negative-check default of the shipped file, as a maximum with no keep going;
  - R37 takes the positive-check default.
- **FIELD-41** (L91 "Where a duration is a maximum, the possibility to keep going is not offered."): checked per row, including when the screen asks for it.
- **FIELD-45** (L92 "The time a test was really held is recorded."): the end records the duration exactly; an end seen an hour late records the duration; a stop records the time elapsed; the settle and closing cases are in `settle_test.dart`.
- **FIELD-11** (L93 "the step and its timer are kept."): R46 has a timer for its role `preBreathe`.
- **PRE-17b** (L219 "Its timer stops at 60 seconds, with no possibility to keep going") on R35.
- **PRE-18** (L219 "...we default to 3 minutes.") on R37.

### Faults planted
They were planted in a copy under `/tmp/claude-1000/s/999080772659/scratchpad/trip-t/copy`, by `/tmp/claude-1000/s/999080772659/scratchpad/trip-t/faults.py`. Logs: `/tmp/claude-1000/s/999080772659/scratchpad/trip-t/faults.log` and `/tmp/claude-1000/s/999080772659/scratchpad/trip-t/faults2.log`. Every fault made the tests fail (exit 1):

| Fault | Failed | What it printed |
|---|---|---|
| F1: a time held of 0 when no timer ran | 5 | `Expected: null / Actual: TimerRecord(startedAt: null, held: 0:00:00.000000)` (the FIELD-09 test of each row) |
| F2: the automatic end records "now" | 6 | `Expected: 0:01:00.000000 / Actual: 1:01:00.000000` |
| F3: the time left rounded down | 10 | `Expected: 0:00:13.000000 / Actual: 0:00:12.000000` |
| F4: a maximum that keeps going | 4 | `Expected: TimerReached[true, false] / Actual: TimerKeepingGoing[0:00:26.000000]` |
| F5: a negative time after the clock moved back | 2 | `Actual: TimerRunning[-0:10:00.000000, 0:11:00.000000, ...]` |
| F6: "run again" adds instead of overwriting | 3 | `Expected startedAt 09:50:15.250Z / Actual 09:50:00.250Z` |
| F7: an undecided role asked as a negative check | 1 | |
| F8: a late end at a stop records the time to now | 7 | among them the PRE-17b test |
| F9: a stop rounds the time held up to the millisecond | 1 | |
| F10: the start kept to the microsecond | 1 | |
| F11: kept going, then the clock moved back, records less than the duration | 1 | |
| F12: the closing forgets timers that keep going | 1 | |
| F13: "run again" allowed while running | 6 | |
| F14: settle writes nothing | 1 | |
| F15: several roles accepted | 1 | |
| F16: a row asked for another role than its own | 3 | two suites failed to load: R35 has no timer any more |

### FOR THE NEXT TASKS: the API as built
All in `lib/ui/run/timers/timer_model.dart`. The step key is the row id.

**The record**
- `TimerRecord({DateTime? startedAt, Duration? held})`: fill it from `AnswerRow.timerStartedAt` and `AnswerRow.held`; write it back with `saveStepTimer(runId, stepKey, startedAt:, held:)`.
  - It throws `ArgumentError` for a negative `held`.
  - `TimerRecord.none` means no timer was run.

**The timer of a row**
- `RowTimer rowTimerOf(ChecklistRow row, CellTypesFile cellTypes)` gives one of:
  - `NoTimer`: show nothing;
  - `TimerNotDecided(Why why)`: show "duration not decided yet" with `why.question`, and no Start button;
  - `TimerNotSupported(TimerUnsupported severalRoles | notWholeMilliseconds | tooLong)`;
  - `TimedRow`: has `duration` (a `ResolvedDuration`: number, unit, kind, keepGoing, keepGoingQuestion, generalRule), `length` (a `Duration`, exact) and `keepGoingOffered`.
- It asks only the row's own decided role. When the role is open, only a duration given without a role is used; anything else waits for the role's question.

**What the timer shows**
- `TimerPhase timerPhase(TimedRow, TimerRecord, DateTime now, {bool keptGoing = false})` gives one of:
  - `TimerReady`;
  - `TimerRunning(elapsed, remaining, endsAt (UTC), clockMovedBack)`, with `shownRemaining` (whole seconds, rounded up, never 0 while time remains) and `shownElapsed` (rounded down);
  - `TimerReached(recorded, keepGoing)`: when `recorded` is false, write what `settleTimer` returns;
  - `TimerKeepingGoing(elapsed)`, with `shownElapsed`;
  - `TimerStopped(held, reached)`.
- `bool canStart(phase)` and `bool canStop(phase)`.

**The writes**
- `TimerRecord? startTimer(TimedRow, TimerRecord current, DateTime now, {keptGoing})`: returns `(now cut to the millisecond, UTC; held null)`. It is also "run again", and it overwrites. Null while the timer runs or keeps going.
- `TimerRecord? stopTimer(TimedRow, TimerRecord, DateTime now, {keptGoing})`:
  - before the end: the time elapsed, cut to the millisecond, at least 0;
  - at or after an end that is not recorded yet: `length` exactly;
  - keeping going: the time elapsed, never below `length`;
  - otherwise null.
- `TimerRecord? settleTimer(TimedRow, TimerRecord, DateTime now)`: held = `length` when the end has passed and is not recorded; null otherwise.
- `TimerSettlement settleTimers({ChecklistList list, CellTypesFile cellTypes, Map<String, TimerRecord> records, DateTime now})` gives:
  - `writes`: a list of `TimerWrite(stepKey, record)`;
  - `running`: a list of `RunningTimer(stepKey, endsAt)`, for rescheduling alarms.
  - Call it on open and on resume.
- `List<TimerWrite> timersAtClosing({list, cellTypes, records, now, Set<String> keptGoing})`: call it before the confirmation opens and before an abort (D61 (h)).

**For the screen**
- "Keep going" lives in memory: pass `keptGoing` yourself.
- The timer never touches the step state: a timer's end does not tick the step.

### Decisions taken
1. **A clock moved back.** While running, the time elapsed shows 0 and the phase carries `clockMovedBack: true`. A stop then records 0, which the rules judge as "stopped before its duration": the shortest time, never a guess of a longer one, and never negative. After keeping going, the time held is never below the duration already reached.
2. **Whole milliseconds.** The start and the time held are cut to whole milliseconds, never rounded up. A duration that is not a whole number of milliseconds is not timed.
3. **One role only.** A row with several roles has no timer in this version, and a row whose only role is open does not take a default.
4. **`stopTimer` past the end, not yet recorded,** returns the duration. The closing therefore never records "now" for a timer that had already ended.

### Changes needed in files that are not mine
None. Nothing for `docs/step-7/database.md`: the layer is unchanged and no schema change is needed.

### What I did not do
- No screen, no text, no alerts.
- I did not test the round trip through the real database. It is reproduced at millisecond precision from `drift_local_database.dart` (`saveStepTimer` and the reading of an answer); task R can add it against the real layer.
- Changes to existing tests: none.

### Questions for Arnaud
None.
