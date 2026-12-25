# The content round of R18, continued: the report of the implementer on M1, M2 and N6

2026-12-25. The same `implementer`, continued by the main session in its worktree after the review's "do not merge yet" ([r18-content-round-review.md](r18-content-round-review.md)); one commit, `6b2ff41`, on top of `8b47f97`. The main session's decision on M2: the runs repository reads GR14 from the shipped general rules of its content, once. The report as the agent gave it.

All three are corrected in one commit, 6b2ff41. tools/check.sh ends in PASS, exit 0 on that commit, with a clean tree. I did not stop on any point that needs the main session.

## What I verified about frozenCopiesOf

- lib/data/seeding/frozen_copies.dart: frozenCopiesOf starts at line 318, line 323 is `final shipped = content.cellTypes;`, and line 333 is `generalRules: shipped.generalRules,`. Only the levels go through `appliedLevels(...)`.
- lib/data/repositories/current_cell_types.dart, lines 59-68: asTheyApplyNow builds its file with frozenCopiesOf and decodes it.
- So the general rules as they apply now are the shipped ones. The new comment where GR14 is read says this, names that file and line, and says it must change the day a general rule can be edited in the database. A test holds the two equal (below).

## Design after the change

1. DatabaseRunsRepository reads GR14 once, lazily (`late final int? _largestRedoHours`), from `_content.cellTypes` through readRedoOfferLargestHours. It never reads a run's frozen file, and it no longer reads asTheyApplyNow on each read of a run.
2. When GR14 is not usable, the repository writes one warning to the new optional `log` parameter, with the reason of the reader: field `reason` = generalRuleMissing or generalRuleForm, or `waitsForQuestion` for an undecided rule. The limit is then null: no number guessed, a kept number not applied, "off" still applied.
3. The `cellTypesNow` parameter and the DatabaseCurrentCellTypes built inside the repository are gone. application_data.dart now passes `log: log` instead.
4. Start-up: the wiring moved into one named function, `startedApplicationData(...)` in lib/startup/start_up.dart, which startApplication calls. It holds the closure `(largestHours) => phoneSettings.redoOfferSetting(largestHours: largestHours)`.
5. SettingsRepository writes its "the largest delay cannot be read; the kept delay is not applied" warning once per repository instance, which is one per process for the instance the start-up gives the runs. Before this change it repeated at every read of a run when the limit was null. The pre-existing unknown-word warning (for example a kept word above the limit) still repeats at each read; I left it.
6. The settings screen keeps its own reader through asTheyApplyNow (N4 is kept for later). The value is the same, by point 1.

## Changed files

- lib/data/repositories/database_runs_repository.dart: the M2 change.
- lib/startup/start_up.dart: the new function startedApplicationData (M1).
- lib/startup/application_data.dart: passes `log` instead of `cellTypesNow`; one comment.
- lib/data/settings/settings_repository.dart: the warning is written once.
- lib/ui/settings/phone_settings_view_model.dart: N6, the comment of load() now names the read of the largest delay first.
- test/startup/redo_offer_wiring_test.dart: new, with its Apache header.
- test/data/repositories/runs_repository_redo_setting_test.dart: rewritten to the new path, details below.
- test/data/settings/phone_settings_test.dart: the once-only warning is asserted.

## New or rewritten tests, with the fault that makes each fail

(Each fault applied to the new code, tests run, file restored from HEAD.)

- New, redo_offer_wiring_test.dart, two plain tests (not testWidgets; see "What I did not do"). They build the data through startedApplicationData, with a real SettingsRepository over a store holding the kept word, then start a Sidewinder run through the application's own runs repository.
  - "3" kept: 3 h is a fixture, asserted to differ from the GR3 delay. The rows of the positive check carry 3 h.
  - The shipped limit plus one kept: the rows carry the GR3 delay.
  - Fault G (null in place of largestHours in start_up.dart): the 3 h test fails.
  - Fault G2 (the reader not given at all): the 3 h test fails.
  - A third fault, the limit plus one handed at the start-up, passes. This is expected: the repository bounds the setting again with its own limit, so this fault cannot change what a run does.
- Rewritten, runs_repository_redo_setting_test.dart, the test "the cell types file as it applies now without GR14, or that cannot be built". It is now "the shipped content of the repository without GR14, or with GR14 in minutes".
  - Why rewritten: the CurrentCellTypes path is gone, and "cannot be built" no longer exists on that path. The "minutes" form takes its place as the unusable rule.
  - Its old assertions are all kept: the reader is given null, the rows equal the "nothing set" rows, no offer at 2 h, and "off" empties the rows.
  - Added: after three reads, exactly one warning, carrying the right reason field.
  - Fault F3 (the second bound removed) fails it. Fault M2a (no log line) fails it. Fault M2b (GR14 read again at every read, so logged each time) fails it.
- Also in runs_repository_redo_setting_test.dart:
  - New, "with the shipped content, nothing is logged on the largest delay".
  - New, "THE GUARD": the general rules of DatabaseCurrentCellTypes.asTheyApplyNow equal `content.cellTypes.generalRules`, and GR14 reads the same, usable. I did not try a fault against this guard.
  - Unchanged: "a run started before GR14 was shipped (frozen file without GR14) ... rows carry 3 h". It still passes, and fault F2 (bounding by the frozen file) still fails it.
  - "a delay above the largest one is not applied even when the reader gives it": fault F3 fails it.
- Changed, phone_settings_test.dart, "a kept delay is NOT APPLIED while the largest delay cannot be read": three more reads with a null limit leave one log entry. Fault M2c (the warning at every read) fails it.
- Removed: the `_Now` fixture and the `cellTypesNow:` argument of the test helper, because the parameter is gone. No assertion was weakened.

## What a diver sees, before and after, with the shipped content: the same

- The settings list is the default, 1 to 24 h, and off.
- A kept delay applies to runs, a run frozen before GR14 keeps the diver's delay, and the storage words are unchanged.
- No text changed. The settings screen is not touched by this round.

## tools/check.sh on 6b2ff41 (clean tree)

- Unit and widget tests: "06:40 +8755 ~1: All tests passed!"
- Integration tests on the Linux target: "02:02 +10: All tests passed!"
- Then "PASS" and "exit 0".
- The known hang in sub_steps_test did not happen.

`GIT_OPTIONAL_LOCKS=0 git diff --stat 8b47f97 HEAD`:

```
 .../repositories/database_runs_repository.dart     |  78 ++++++-----
 lib/data/settings/settings_repository.dart         |  14 +-
 lib/startup/application_data.dart                  |   4 +-
 lib/startup/start_up.dart                          |  28 +++-
 lib/ui/settings/phone_settings_view_model.dart     |   8 +-
 .../runs_repository_redo_setting_test.dart         | 137 ++++++++++++------
 test/data/settings/phone_settings_test.dart        |   9 ++
 test/startup/redo_offer_wiring_test.dart           | 153 +++++++++++++++++++++
 8 files changed, 348 insertions(+), 83 deletions(-)
```

## What I did not do

- The wiring test does not go through startApplication itself. My first version did (testWidgets, startApplication, a FakeNotifications phone), and it hung inside the test: the last debug print came just before `await started.data.runs()`, after the unit and cells had been written. I did not find the cause.
  - Instead, the wiring moved into startedApplicationData, which the test calls directly.
  - A fault that made startApplication stop calling startedApplicationData would not be caught by this test.
- No fault was tried against the GR14 guard test.
- The per-read unknown-word warning of SettingsRepository (a kept word above the limit, or a word this version does not know) still repeats at each read of a run. It is pre-existing and I left it.
- Not touched: N1, N2, N4, N5, docs/, and the settings screen's own reader.

## Questions for Arnaud: none.

## Stopped on a point that needs the main session: no.
