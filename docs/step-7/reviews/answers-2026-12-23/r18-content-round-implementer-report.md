# The content round of R18: the report of the implementer

2026-12-25. One `implementer`, started by the main session with the Agent tool in its own new worktree cut from `main` at `5c66e21`; it merged the drafter's branch `r18-content-round` first (`6578183`), then two commits: `b06b86d`, `8b47f97`. The report as the agent gave it.

The largest delay a diver may set for the offer to redo the positive check now comes from the shipped content (general rule GR14). No constant in the code holds it any more. tools/check.sh ends in PASS and exit 0 on my last commit, with a clean tree. I did not stop on anything.

## First tools/check.sh (after the merge, before any change): exit 1

- Results: 8724 tests passed, 1 skipped, 2 failed.
- The generator, the JSON Schema and the decoder all took GR14. assets/checklists/cell-types.json holds "cell-types.GR14" with value {"number": "24", "unit": "h"} and source {"kind": "arnaud", "reference": "GENERAL R18"}. Every Python content check passed.
- Failure 1, test/rules/data_drives_warning_test.dart, "each general rule of the shipped file cell-types.GR14: the judgement moves with it": "no probe for cell-types.GR14: write one, or say which milestone reads it in _readByNoRule".
- Failure 2, test/rules/shipped_levels_test.dart, "each level, each part of the worksheet definition and each general rule of the shipped file is claimed by exactly one group above": GR14 was expected but no group claimed it.
- Both failures are the "every general rule is claimed" checks. I fixed them by adding a claim and a probe for GR14. Nothing was weakened.

## Design

- Where the rule is read: lib/rules/redo_offer.dart has `const String redoOfferLargestDelayRule = 'cell-types.GR14';` beside redoOfferDelayRule. It also has the one reader, `RuleRead<int> readRedoOfferLargestHours(CellTypesFile file)`, built like readRedoOfferDelay on top of generalRuleById.
- Which forms are usable: only a whole number of 1 or more in the unit h that a Duration can hold ("24" and "24.0" both work). These are not usable:
  - absent: generalRuleMissing;
  - undecided: WaitsFor its question;
  - another form (no unit, minutes, seconds, months, zero, decimals, too large, a level): generalRuleForm.
  - No unit is converted and there is no default.
- Which file gives the limit: always the cell types file as it applies now (CurrentCellTypes.asTheyApplyNow), never a run's frozen file.
  - The settings screen reads it through a new `_largestRedoHours(CellRulesData)`, beside the existing `_defaultRedoDelay`, and hands it to PhoneSettingsViewModel as a new `largestHours` reader.
  - DatabaseRunsRepository takes a new `CurrentCellTypes? cellTypesNow`. When none is given it builds `DatabaseCurrentCellTypes(database, content)`; application_data passes its `currentCellTypes`.
  - At each read of a run in progress the repository reads the limit, calls the setting reader with it (its type is now `Future<RedoOfferSetting> Function(int? largestHours)`), then bounds the result again with `.within(limit)`.
  - withDiversDelay is unchanged and still takes GR3 from the run's frozen file.
- The settings side: `SettingsRepository.redoOfferSetting({required int? largestHours})`. start_up passes `(largestHours) => phoneSettings.redoOfferSetting(largestHours: largestHours)`.
- When the rule cannot be read (limit null), no number is guessed:
  - `RedoOfferAfterHours.upTo(null)` is empty, so the settings list holds only the default and "off".
  - fromStorageWord returns null for any number of hours, so a kept number reads as RedoOfferNotSet and GR3 of the run applies. The log gets a warning of its own ("The largest delay of the content cannot be read; the kept delay is not applied and its default is used"), without the word.
  - The kept word is not erased, so the diver's delay comes back once the rule can be read again.
  - "off" still applies.
- A kept delay above the limit read from the content is never applied: fromStorageWord refuses it, and the repository bounds it again.
- Kept unchanged: "whole hours from 1" (redoOfferSmallestHours = 1, still with its comment that it is the main session's choice) and the storage word. The reading regex now accepts any number of digits (`^[1-9][0-9]*$`, int.tryParse) instead of at most two, so that a later limit above 99 could still be read back. What is written ('$hours') is the same.

## Changed files

- lib/rules/redo_offer.dart: the rule id and the reader; the withDiversDelay comment now says where the bound comes from.
- lib/data/settings/redo_offer_setting.dart: constant redoOfferLargestHours removed, and with it the comment "until then it is this one constant"; `ofHours(hours, {required int largestHours})`; `upTo(int?)` replaces the `all` getter; `fromStorageWord(word, {required int? largestHours})`; new `isHoursWord`, and `within(int?)`; the library comment says the limit is GR14.
- lib/data/settings/settings_repository.dart: redoOfferSetting takes largestHours; new warning when the limit cannot be read; its comment no longer names redoOfferLargestHours.
- lib/data/repositories/database_runs_repository.dart: cellTypesNow, _largestRedoHours, the new reader type, the second bound; comments.
- lib/data/repositories/run_view.dart: comment of positiveChecks only (GR14 as it applies now, never the frozen file).
- lib/startup/application_data.dart: the reader type, `cellTypesNow: currentCellTypes`, comments.
- lib/startup/start_up.dart: the closure that passes the limit.
- lib/ui/settings/phone_settings_view_model.dart: the largestHours reader, the `redoOfferHours` getter, and load() reads the limit before the setting. The comment that named redoOfferLargestHours is corrected.
- lib/ui/settings/settings_screen.dart: _largestRedoHours, the list built from `model.redoOfferHours`. The comment of _RedoOfferSection that named redoOfferLargestHours is corrected.
- No ARB file, no app-texts.md, no sheet, no view, no schema and no kept file was changed. No ARB description named the constant or "until the content round" (I grepped the five ARB files). The description of settingsRedoLabel ("each whole hour from 1 to 24") is still true with the shipped content, so I left it, and there is no text and no new key.

## Old test lines corrected, each with its reason

- test/data/settings/phone_settings_test.dart:
  - `expect(redoOfferLargestHours, 24)` and `RedoOfferAfterHours.all` / `hasLength(redoOfferLargestHours)`: the constant is gone. They now read the limit from the shipped file the way the code does (`readRedoOfferLargestHours(shippedCellTypes())`), and they also run against a fixture limit of 3. `redoOfferSmallestHours == 1` is still asserted.
  - The words '25' and '24' became `'${largest + 1}'` and `'$largest'`.
  - Every `ofHours(n)` / `fromStorageWord(w)` / `redoOfferSetting()` call gained its limit argument. The assertions are the same.
- test/data/repositories/runs_repository_redo_setting_test.dart: `redoOfferLargestHours` became `largest` (read from the shipped file), the reader became `(largestHours) async`, and ofHours got its limit.
- test/ui/settings/phone_settings_view_model_test.dart: the kept '24' became '$largest', `ofHours(24)` and `redoOfferLargestHours` became `largest`, and the test name "1 h, 24 h" became "1 h, the largest delay".
- test/ui/settings/settings_phone_sections_test.dart: the list test and the "not kept" test now open with `_DataWithRules()`, because without cell types data no whole hour is offered any more (that is the new behaviour in (3)). So the default they show is the shipped GR3 text instead of "not known". `h <= 24` and '25' and '24' now come from `_largest`. The first test's computation of the shipped default moved into a helper `_shippedDefault()`; the assertion is identical.
- Old content (thirteen rules, GR13 as the last, a count): I found none to correct. No test held a count of general rules; the claim lists were extended, not changed.

## New tests, each with the fault that makes it fail

(I applied each fault, ran the tests, and restored the file from HEAD.)

- test/rules/redo_offer_test.dart, a group of 15 tests on readRedoOfferLargestHours: the shipped file is usable with the number of its rule; an invented file with 11 or 11.0; not usable when absent, undecided, without unit, in minutes, in seconds, in months, with decimals, zero, too large for a Duration, or a level; and the shipped file without GR14 still reads GR3 but has no largest delay.
  - F1 (the reader also takes minutes): 4 tests fail (minutes, seconds, months, no unit).
- test/rules/shipped_levels_test.dart, the tie test, which claims GR14 and holds no digit (checked in the test). It reads "- Arnaud: a) Yes (up to <n><unit>). b) Yes" on line 41 of docs/step-7/questions-for-arnaud.md, and the question R18 on line 39; the whole GR14 block of docs/content/cell-types.md ("- Value: <n> h", "Origin: ANSWER GENERAL R18"); it asserts the two numbers and units are equal, that the shipped rule is NumberRuleValue(n, h) with source arnaud "GENERAL R18", and that readRedoOfferLargestHours gives n.
  - F8 (the reader gives one more hour than the file) fails it, and also the GR14 probe and the shipped-file test of redo_offer_test.
- test/rules/data_drives_warning_test.dart, the GR14 probe (shipped value, one step up and one step down): F8 fails it.
- test/data/settings/phone_settings_test.dart:
  - "no numbered delay when the limit cannot be read; off still is": F5 (a guessed bound when the limit is null) fails it.
  - "a kept delay is NOT APPLIED while the largest delay cannot be read ... the word stays kept ... back once readable": F5 fails it, and so does F9 (the warning of its own replaced by the unknown-word warning).
  - "the form of a number of hours" and "above the largest / within": no fault was run against these two.
  - The source test (the number in no code of the five files that bound the setting; `redoOfferSmallestHours` is the only `const int` of redo_offer_setting.dart; `redoOfferLargestHours` appears in no file of lib/): F10 (the constant comes back) fails it, and so do F4 and F6, which type the number 24.
- test/data/repositories/runs_repository_redo_setting_test.dart:
  - A run started with the shipped files minus GR14 (its frozen file checked to have no GR14), a kept delay of 3 h (a fixture, checked to differ from GR3's delay), and the repository of this version: every row carries 3 h, with no offer 1 s before and the offer at 3 h. F2 (bounding by the frozen file) fails it. The first version of this test used 6 h, the same as GR3, and F2 passed it. I corrected it in commit 8b47f97.
  - The current file without GR14, or a file that cannot be built: the reader is given null, the rows equal the "nothing set" rows, and "off" still empties them. F3 and F4 fail it.
  - "a delay above the largest one is not applied, even when the reader gives it": F3 (the second bound removed) fails it.
- test/ui/settings/phone_settings_view_model_test.dart:
  - "redoOfferHours runs from 1 to the limit; it follows a fixture limit of 3": not tried against a fault.
  - "limit not known (no reader, a reader that throws, null): no hours, a kept '6' shown as nothing set and left kept, off shown, a choice still kept": F6 (`upTo(_largestHours ?? 24)`) fails it, and also the load test.
- test/ui/settings/settings_phone_sections_test.dart: two widget tests, one for the current file without GR14 and one for data that give no cell types: the list is exactly [default, off], a kept '6' is shown as the default and stays kept, and off can be chosen. F7 (the screen reads GR3 instead of GR14) fails the "without GR14" test and the list test.

## What a diver sees, before and after, with the shipped content: the same

- The list holds the default (named with the GR3 delay), each whole hour from 1 to 24, and "off". The widget test asserts that exact list of keys.
- The same storage words, the same texts, and the same offer timing in runs.
- It differs only when GR14 cannot be read, which does not happen with the shipped content: then there is no whole hour in the list and a kept number is not applied.

## Last tools/check.sh (on 8b47f97, clean tree)

- "== unit and widget tests ...": "06:46 +8751 ~1: All tests passed!" (8751 passed, 1 skipped).
- "== integration tests on the Linux target": "02:47 +10: All tests passed!"
- Then "PASS" and "exit 0".
- The known hang in sub_steps_test did not happen.

## Commits and state

`GIT_OPTIONAL_LOCKS=0 git diff --stat 5c66e21 HEAD`:

```
 docs/content/cell-types.md                         |   8 +-
 docs/step-7/views/cell-types.view.md               |   1 +
 .../repositories/database_runs_repository.dart     |  62 ++++-
 lib/data/repositories/run_view.dart                |   5 +
 lib/data/settings/redo_offer_setting.dart          |  77 ++++--
 lib/data/settings/settings_repository.dart         |  39 ++-
 lib/rules/redo_offer.dart                          |  59 ++++-
 lib/startup/application_data.dart                  |  14 +-
 lib/startup/start_up.dart                          |   3 +-
 lib/ui/settings/phone_settings_view_model.dart     |  35 ++-
 lib/ui/settings/settings_screen.dart               |  31 ++-
 .../runs_repository_redo_setting_test.dart         | 164 ++++++++++++-
 test/data/settings/phone_settings_test.dart        | 261 +++++++++++++++++----
 test/rules/data_drives_warning_test.dart           |  33 +++
 test/rules/redo_offer_test.dart                    | 122 ++++++++++
 test/rules/shipped_levels_test.dart                |  79 +++++++
 .../settings/phone_settings_view_model_test.dart   |  81 ++++++-
 test/ui/settings/settings_phone_sections_test.dart | 115 +++++++--
 18 files changed, 1039 insertions(+), 150 deletions(-)
```

## FOR THE DEVICE TESTER

- Settings, "redo the positive check" list: it should be the same as package e231f67: the default named "6 h", then 1 h to 24 h, then off, at 100% and 200% text size.
- A kept setting from the old package (for example "3" or "off") must still be shown after the upgrade, and a run in progress must still offer at the kept delay. This checks that the storage word is unchanged and that a run frozen before GR14 still works; the main case is a run started on the old package and continued on the new one.
- Pick 24 h, close and reopen the settings: 24 h is shown.

## What I did not do

- No ARB, app-texts.md, sheet, view, schema or kept file was changed (none was needed).
- No device, no build.
- No fault was run against the "form of a number of hours" test, the "above the largest / within" test, or the view-model test that the hours follow the limit.
- The import of general_rules.dart in database_runs_repository.dart is not in alphabetical order. The analyzer is silent on it; I left it.

## Questions for Arnaud: none.

## Stopped on a point that needs the main session: no.
