# The content round of R18, continued: the second review

2026-12-25. The same `reviewer`, continued by the main session in its worktree, detached at `6b2ff41` (one commit on top of `8b47f97`). The report as the agent gave it. Verdict: "do not merge yet" for M3 (a misplaced doc comment); after that, merge.

M1 and M2 are closed. I found no S finding. One new M (a misplaced doc comment) should be fixed before the merge.

## tools/check.sh on 6b2ff41

- I ran it once. It printed `06:43 +8755 ~1: All tests passed!` (8755 passed, 1 skipped; 4 more than on 8b47f97), then the integration tests `02:02 +10: All tests passed!`, then `PASS`. Exit code 0.
- There was no timeout and no rerun.
- `git status --short` was empty afterwards.

## Faults I put into the code, each reverted by the reverse edit

- **F1a, the guard.** In lib/data/seeding/frozen_copies.dart line 333, `generalRules: shipped.generalRules.reversed.toList()`: THE GUARD fails. Nothing else in runs_repository_redo_setting_test fails.
- **F1b, the guard.** The same line, with GR14 filtered out of the general rules: THE GUARD fails.
- **F2, the limit read from the run's frozen file** instead of the shipped one (database_runs_repository.dart line 305): two tests fail. They are "a run started by a version before GR14 was shipped ..." and "the shipped content of the repository without GR14, or with a GR14 of a form the reader does not take ...". The test of the old run is still there and still bites.
- **F3, my fault G again.** In `startedApplicationData`, `redoOfferSetting(largestHours: null)`: test/startup/redo_offer_wiring_test.dart fails ("a delay of 3 h kept ...").
- **F4, `startApplication` builds `DatabaseApplicationData` directly**, without `startedApplicationData` and so without `redoOfferSetting`. It compiles. test/startup, test/data and test/ui/settings: `+1517: All tests passed!`; no test noticed.
  - I did not run the integration tests under this fault. None of integration_test or the test/ui/run tests mentions the redo setting or keeps a delay, so none would notice.
  - The application still starts its data with this fault. What is lost is only the diver's delay: every offer comes at GR3.

## M1: closed, with a residual gap (N1)

**The refactoring is faithful.** I read start_up.dart line by line:

- The arguments are the same (location, shippedFiles or `AssetShippedFiles(rootBundle)`, log, `now: databaseClock`) and the reader lambda is the same.
- `phoneSettings` is still built before the data. The order of everything after is unchanged, and the error handling is unchanged (the function only builds the object; opening stays lazy).

**What the wiring test covers:** the real `SettingsRepository`, the real `DatabaseApplicationData`, its runs repository and a Sidewinder run. A kept "3" gives 3 h, asserted to differ from GR3. A kept "limit + 1" gives GR3.

**What is left (N1):** `startApplication` not calling `startedApplicationData` (F4) breaks no test.

**The hang, judged:**

- **What I can establish:** the project already documents this hang and works around it in test/startup/timer_alerts_wiring_test.dart, around line 2635. The helper `_settled` carries the comment "a call that waits for the application would never end inside `runAsync`". Those tests go through `startApplication` and do data work on `started.data` (`_runInProgress(started.data)`, `started.data.open()`) through `_settled` and `settleOnData`.
- So the implementer's hang ("await started.data.runs()" awaited directly inside `testWidgets`) fits the known limit of the test setup: real asynchronous database work under the fake time of `testWidgets`. It does not point to a deadlock in the application.
- In the application, the same `data.runs()` path is what every run screen uses, and the integration tests pass through it.
- **What I cannot establish:** I did not write a probe through `startApplication` with `_settled`, so I have not proven the cause myself.
- **What to do later:** the existing `_settled` pattern should make a test through `startApplication` itself feasible. It would close N1.

## M2: closed

- `DatabaseRunsRepository` reads GR14 once: `late final int? _largestRedoHours = _readLargestRedoHours()`, from `_content.cellTypes` through `readRedoOfferLargestHours`.
- `asTheyApplyNow` is no longer called at each read. The parameter `cellTypesNow` and the inner `DatabaseCurrentCellTypes` are gone, and application_data.dart line 303 passes `log: log`.
- **When GR14 is not usable:** one warning, with the field `reason` (or the flag `waitsForQuestion`). The limit is null, a kept number is not applied, and "off" is still applied. The test reads three times, counts one line and checks the reason, for an absent GR14 and for a GR14 in minutes.
- With the shipped content nothing is logged (a test asserts it).
- **Can the lazy initialiser throw?** I looked for a path that throws and found none:
  - `generalRuleById` returns null when the rule is missing.
  - An undecided value is handled before `valueOrNull!`.
  - `_wholeHoursOf` only compares and converts. My probes of the first review fed it overflowing numbers and minutes, and it returned "not usable" each time without throwing.
  - So the "late final evaluated again after a throw" case cannot happen, and the line cannot be written twice by that route. The only call that could throw is `AppLog.log` itself. If it did, the read of the run would fail, and the next read would try again and log again. I did not test that.
- The comment at the read cites frozen_copies.dart line 333 and says that the read must move to the file as it applies now on the day a general rule can be edited in the database. The guard holds the two equal, and it fails on F1a and F1b.
- **SettingsRepository (claim 5):** `_largestNotReadWarned` writes the line once per instance. The phone settings test asserts one line after four reads. The warning for an unknown word still repeats, as before.
- **N6 (claim 6):** the docstring of `load` now says that the largest delay is read first. Done.
- **The rewritten test (claim 7):** the old assertions are kept (reader given null, rows equal to "nothing set", no offer at 2 h, "off" gives empty rows). The case "file cannot be built" is gone, because that path no longer exists. I found nothing weakened in the 8 files.

**Nothing of the first review is opened again.** With the shipped content the behaviour is the one before the round:

- The settings list is unchanged, the screen still reading GR14 through `asTheyApplyNow`.
- The storage word is unchanged.
- A run uses the kept delay up to 24 h, with the limit read from the shipped file. That value is the same as before, since the shipped general rules are exactly those of `asTheyApplyNow`.

## New findings

### S

None.

### M3: the doc comment of `startApplication` now belongs to another function

- **Where:** lib/startup/start_up.dart, around lines 100–181.
- **What happens:** `startedApplicationData` was inserted between the long doc comment of `startApplication` and its declaration.
  - That comment ends "... [clock], [debugMode] and [console] are given to the log and the handlers; tests set them." It runs straight into the new "/// The data of the application as [startApplication] builds it ...".
  - The whole comment is therefore attached to `startedApplicationData`, and `startApplication` (line 183) has none.
- **What to do:** move `startedApplicationData` and its own doc comment above the doc comment of `startApplication`, or below `startApplication`. It is a one-minute fix.

### N (kept for later)

- **N1.** `startApplication` not calling `startedApplicationData` is caught by no test (F4). It can be closed with the `_settled` / `settleOnData` pattern of timer_alerts_wiring_test.dart, around line 2635.
- **N2.** The two sides can now disagree on an unlikely path.
  - The settings screen still reads GR14 through `asTheyApplyNow` (settings_screen.dart, `_largestRedoHours`), which throws when the cell types file cannot be built. The runs now read the shipped rules, which cannot fail.
  - When `asTheyApplyNow` fails, which is practically unreachable (first review, M2), the screen shows only "default (not known)" and "off". Meanwhile a run applies the kept delay, say 3 h. The offer then comes earlier than the screen suggests, not later.
  - If it matters: let the screen read GR14 from the same shipped rules.
- **N3.** The warning flag of `SettingsRepository` never resets. That is harmless while GR14 comes only from the shipped content.

## Questions for Arnaud

None.

## Verdict

**Do not merge yet.** First move `startedApplicationData` off the doc comment of `startApplication` (M3); after that, merge. N1–N3 can wait.

## git status --short at the end

Empty. HEAD is still 6b2ff41. All five faults were reverted, I wrote no probe file this time, and the scratch folder is deleted.
