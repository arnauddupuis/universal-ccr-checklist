# The content round of R18: the review

2026-12-25. One `reviewer`, started by the main session with the Agent tool in a worktree of its own, detached at `8b47f97` (the commits `5c66e21..8b47f97`: `ebbe557`, `b06b86d`, `8b47f97`). The report as the agent gave it. Verdict: "do not merge yet" (M1, M2).

I found no S finding. Two M findings should be fixed before the merge: M1 (no test of the start-up wiring) and M2 (a run read that cannot read GR14 drops the diver's delay without a word to him). Without these two fixes the code still does what was asked: the limit is read from the content, an old run keeps the diver's delay, nothing is guessed, and the kept setting survives the upgrade.

## tools/check.sh on 8b47f97

- I ran it once. It printed `06:57 +8751 ~1: All tests passed!` (8751 passed, 1 skipped), then the integration tests `02:47 +10: All tests passed!`, then `PASS`. Exit code 0.
- There was no timeout and no rerun.
- `git status --short` was empty afterwards: the check changed no tracked file.
- Not run: `tools/gate.py` (the milestone was not given to me), and anything that needs a device.

## Probes (my own test files, all deleted afterwards)

**P1, `RedoOfferSetting.fromStorageWord` with a limit of 24:**

- These words are refused (null) and are not hours words: "0", "007", "3\n", " 3", "3 ", "+3", and the Arabic-Indic digit U+0663.
- A word of forty digits is an hours word, `int.tryParse` returns null, so the word is refused. Same for "9223372036854775807" and for "9223372036854775808" (the first is the largest 64-bit integer, the second is one more).
- "24" reads as 24 h. "25" is refused.
- "1" with a limit of 0 is refused. `upTo(0)` and `upTo(-5)` give an empty list.
- For a setting of 1 h: `within(0)` gives nothing set, `within(1)` gives 1 h, `within(null)` gives nothing set.

**P2, `readRedoOfferLargestHours`:**

- "24 h" and "24.0 h" are usable and read as 24. "24.5 h" is not usable (wrong form).
- The format cannot hold "-1" or "-24": building the value throws "no sign" before the reader is reached.
- "1000000 h" is usable and reads as 1000000 (see N1).
- Numbers that overflow a Duration ("2562047788016" and larger) are not usable.
- "1440 min", "1 month" and "24" with no unit are not usable.

**P3, a `CurrentCellTypes` that never answers:** `run()` did not return within 3 seconds. A read of a run now waits on the cell types read, with no time limit (see N2).

**P4, cost of a read of a run:** 50 reads of a run in progress took 247 ms when the shipped file was handed in directly, and 319 ms with the default `DatabaseCurrentCellTypes`. That is about 1.4 ms more per read on this desktop; `asTheyApplyNow` alone takes about 2.6 ms.

- The extra read runs after the snapshot transaction, not inside it, just as `diverSettings` and `_cellTypes` do. It costs two database reads, an encode and a decode of the cell types file, a decode of the app texts file and the reference check.
- The run screen reads the run again at every data change, that is at every answer. The repository built 55 files for 55 reads. On a phone the cost will be several times larger.

## Faults I put into the code, then reverted with the reverse edit

- **A.** `isHoursWord` changed back to `^[1-9][0-9]?$`: caught by the test "the form of a number of hours".
- **B.** `within` made to ignore the upper bound: caught by phone_settings_test ("a delay above the largest one ... nor applied") and by runs_repository_redo_setting_test ("a delay above the largest delay as it applies now is not applied").
- **C.** `redoOfferHours` stopping one hour short: caught by the view model test "the numbered delays offered" and by the widget test of the list.
- **G.** In lib/startup/start_up.dart line 191, the reader given `largestHours: null`: NO TEST FAILED. All 319 tests of test/startup passed, and no other test goes through `startApplication` with a kept delay. See M1.

## Checks of the claims

**Construction of the repository:**

- lib/ builds `DatabaseRunsRepository` in one place only, lib/startup/application_data.dart line 299. It passes the same `currentCellTypes` instance that the settings screen reads.
- Without a `cellTypesNow` argument, the default is built over the same database and content. Test code builds the repository with that default; that is fine.

**Where GR14 comes from:**

- `frozenCopiesOf` (lib/data/seeding/frozen_copies.dart, around line 333) takes `generalRules` from the shipped content, never from the database.
- So GR14 is there from the first start after an upgrade, whether or not the seeding has run yet.
- A run in progress from the old package (its frozen file has no GR14) still gets the diver's delay. The test with a delay of 3 h, different from the 6 h of GR3, proves it.

**Closed runs:**

- `run()` returns the record before any read of the limit (database_runs_repository.dart, lines 263–272). Nothing of this round touches a record or its hash.
- The kept-file tests pass in the whole check.

**Settings screen:**

- In production, `ApplicationData` is always `CellRulesData`, and the reader awaits `open()`. "Data not open yet" therefore means "wait for it"; there is no path where the list stays empty until the screen is reopened. If the data fails to open, the reader throws and the list holds only the default and off.
- Order of the reads: the limit is read before the setting. If that read hangs, the whole phone settings section stays unloaded. The default-delay read already behaved that way before this round.
- Before the load ends, the list holds only the default and off (before this round it also held 1 to 24 during the load). A choice made then is kept: the flag `_redoOfferChosen` stops the load from overwriting it.
- The value shown in the dropdown is always one of the entries, so the dropdown cannot fall into its "value not in the list" state.

**Storage word:** unchanged ("1" to "24", "off", nothing kept when nothing is set). A setting kept before the upgrade still reads.

**Texts:** no ARB key and no text a diver reads changed. docs/content was changed only by the drafter's commit (plus the generated view file). No change to REQUIREMENTS.md, the schema, the kept files or the format.

**Tests:**

- No assertion is weakened. The literal 24 in the old tests became the number read from the shipped file. The tie to his words is a new test in test/rules/shipped_levels_test.dart: line 41 of questions-for-arnaud.md, the GR14 block of the sheet, the shipped JSON and the reader, without the number typed in the test.
- The "default not known" text is still covered, by the new case with data that give no cell types file.
- Tests that now open with rule data still assert the full list.

**Comments:** I found none that became false. "Whole hours from 1" is credited to the main session everywhere, never to Arnaud.

## Findings

### S

None.

### M1: no test of the start-up wiring

- **Where:** lib/startup/start_up.dart lines 190–191, `(largestHours) => phoneSettings.redoOfferSetting(largestHours: largestHours)`.
- **What happens:** replacing `largestHours` there with `null` breaks no test (fault G above). In the shipped application every delay a diver sets would then be ignored silently, and every offer would come at the delay of GR3.
- **What to do:** add a test that starts through `startApplication` (or through `DatabaseApplicationData` with the settings reader of the start-up), with "3" kept in the settings store and a run in progress. It should assert that the positive check rows carry 3 h. A second case with a kept value above the shipped limit should assert that the rows carry GR3.

### M2: a run read that cannot read GR14 drops the diver's delay, and nothing tells him

- **Where:** lib/data/repositories/database_runs_repository.dart lines 155–166 and 289–293.
- **What happens:**
  - `_largestRedoHours` catches every error and returns null, without a line in the log. The delay the diver set is then not applied: the rows carry GR3 of the run (6 h with the shipped content).
  - If he set 3 h, the offer comes 3 hours later than he chose, and it then names 6 h. The screen says nothing.
  - The only log line comes from `SettingsRepository.redoOfferSetting`, and only when a number of hours is kept. It is written again at every read, so at every answer.
- **How likely:** practically unreachable.
  - A database failure would already have made `diverSettings` throw, one line earlier, and the run would not be shown at all.
  - What is left is `frozenCopiesOf` throwing, for a stored level edit or shipped content that no longer encodes or decodes. In that case starting any new run fails too.
  - When it does happen, the run is still shown, with the rows of GR3. The case matches the S definition ("delay an offer"), but only on a path that is practically unreachable; that is why I file it as M.
- **What to do, the cheap fix:** read GR14 from the shipped general rules of `_content.cellTypes`. They are exactly the general rules that `asTheyApplyNow` copies (`generalRules: shipped.generalRules`), so the value is the same. That read cannot fail and adds no cost per read (see P4).
  - The brief asked for `asTheyApplyNow`, so this is a choice for the main session.
  - If `asTheyApplyNow` stays: log the error type once in the repository.

### N (kept for later)

- **N1.** `readRedoOfferLargestHours` has no ceiling short of the Duration overflow. A GR14 of 1000000 h is usable, and `upTo` would then build a dropdown of a million entries. Only the content can do this, and its test pins 24; a ceiling for building the list could be added in the code.
- **N2.** `run()` now waits on the cell types read without a time limit (P3), while the settings store has its `readTimeLimit`. Other database reads of `run()` are not timed either.
- **N3.** Cost per read of a run, about 2.6 ms on desktop at every answer (P4). M2's fix removes it.
- **N4.** The settings screen builds the cell types file twice at each load (`_defaultRedoDelay` and `_largestRedoHours`). Errors there are swallowed without a log line (phone_settings_view_model.dart, `load`).
- **N5.** The test "the largest delay is not in the code" (test/data/settings/phone_settings_test.dart around line 440) reads five files only.
  - It skips settings_screen.dart, start_up.dart and application_data.dart.
  - It would not catch the number written another way, such as `12 * 2` or `Duration(days: 1)`.
  - It would fail on an unrelated 24 written in database_runs_repository.dart, a file of over 1300 lines. A narrower check of the names would hold better.
- **N6.** The docstring of `PhoneSettingsViewModel.load` ("Reads the kept values, the default delay and the state of the channel") does not mention the read of the largest delay.

## Questions for Arnaud

None. GR14 at 24 h, and "off" as his responsibility, are his words. Whole hours from 1 stay the main session's choice and are labelled as such. Whether the values of the sheet are right is for the domain-checker.

## Verdict

**Do not merge yet.** Before the merge: M1 (a test of the start-up wiring with a kept delay), and M2 (read GR14 from the shipped general rules, or at least log in the repository; the main session decides which).

## git status --short at the end

Empty. HEAD is still 8b47f97. My two probe files were deleted, the four faults were reverted by the reverse edit and `git status` showed them gone, and the scratch folder is deleted. What remains is only what the check generates and git ignores: packages, generated code and assets/checklists/.
