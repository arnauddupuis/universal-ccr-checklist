## Summary

The tests now follow the new REQUIREMENTS.md and the new Sidewinder sheet, all in one commit, **4110fd1**.
- `tools/check.sh` exits 0 on that commit and the tree is clean.
- The gates of M0, M2 and M3 pass. The gate of M4 fails on PLAT-30 and PLAT-31, the same two as before my change.
- The reviewer's fault M5 (the limit of C1 also applied to C3) now makes 234 whole runs fail. Before, it made none fail.
- One place still quotes the old sentence of line 37: a comment in `lib/data`. That folder is not mine, so I left it (see "What I did not do").

I did not call the advisor.

## Worktree and git
- **Worktree:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_ce89594a-bc4-1
- **Branch:** worktree-wf_ce89594a-bc4-1
- **Start:** 5e07ac1. The tree was clean, b1869aa is an ancestor of HEAD, and `main` (b1869aa) is an ancestor of HEAD.
- **My commit:** 4110fd1, on top of 5e07ac1. I did no amend, merge or push.
- `git status --short` after the commit and after the last check printed nothing.

## tools/check.sh

**First run, before any change: exit 1.** It failed at `FAIL: "$F" test --coverage ...`, with 20 failing tests. This is the work list:
1. **R9.28 to R9.36 (9 tests),** in `test/rules/r09_answer_rules_test.dart`.
   - Expected the line to contain `the Imperial setting only changes depths to feet.`
   - Got line 37 `... the Imperial setting only changes depths to feet and weights to pounds (lb). PO2 is always in bar, ...`
   - The cause was the constant `units`.
2. **The same 9 rows again,** run through `table_sync_test.dart` ("r09_answer_rules_test.dart R9, ... R9.28 ..." to "R9.36"). Same expected text, same result.
3. **The R24 weight test** in `test/rules/shipped_sidewinder_values_test.dart`, named "Present behaviour, not decided: ... V17 ...".
   - Expected `'- Value V17: number, ? (Q9), required'`.
   - Got `'- Value V17: number, kg or lb, required'`.
4. **The V15/V1 test** in `test/rules/shipped_files_run_test.dart`.
   - Expected the line to contain `the Imperial setting only changes depths to feet.`
   - Got the new line 37. The cause was the constant `depthBySetting`.

**Last run, on 4110fd1 with a clean tree: exit 0.** It ran the unit and widget tests and the integration tests on the Linux target. Its last lines:
```
03:39 +4015 ~1: All tests passed!
...
00:22 +4: All tests passed!
PASS
```

## Gates on 4110fd1
- `python3 -I tools/gate.py M0`: "M0: 19 requirements, 0 not proven", exit 0.
- `M2`: "M2: 16 requirements, 0 not proven", exit 0.
- `M3`: "M3: 49 requirements, 0 not proven", exit 0.
- `M4`: "M4 PLAT-30: NOT PROVEN", "M4 PLAT-31: NOT PROVEN", "M4: 32 requirements, 2 not proven", exit 1.
  - This is unchanged from the documenter's run: decision D44 (ae) leaves these two to the review of the gate.
  - No test of mine names PLAT-31.
- `MC`, for information: PRE-40, PRE-41, PRE-42 and PRE-43 are each named by `test/rules/shipped_files_run_test.dart`. PRE-44 and PRE-45 are "NOT PROVEN": no test names them, and they were not in my task.

## What I did with each item of the work list
1. **The quotes of line 37 (items 1, 2 and 4).**
   - `r09_answer_rules_test.dart`: `units` is now `'L37: "the Imperial setting only changes depths to feet and weights to pounds (lb)."'`.
   - `shipped_files_run_test.dart`: `depthBySetting` gets the same text.
   - These tests check their quote against REQUIREMENTS.md with `expectQuoted`. The rows of `docs/step-7/rules.md` are unchanged.
2. **The R24 weight test (item 3).** It is rewritten. Its name no longer says "not decided". It now:
   - checks the sheet line `- Value V17: number, kg or lb, required`, and that the block of R24 cites `REQ "<the new line 37 sentence>"`;
   - reads the `kg or lb` row of the table in `docs/content/FORMAT.md` and checks that the sheet word is "<Metric> or <Imperial>", and that the sentence of line 37 names "weights to pounds (<Imperial>)";
   - checks the file: `unit` is `Known(null)`, `unitBySetting` is `UnitBySetting.weight` (wire `weight`), required as the sheet says, and no limit;
   - says in its name: "Present behaviour of lib/rules: V17 has no limit, and nothing is judged on it". An invented 7 records nothing.
   - The sentence is quoted but PLAT-31 is not named: what the setting shows is proven on a screen (M4).
3. **Column C1 and the sentences of line 207.**
   - The constant `prohibitedIsCritical` (line 88) is gone. The CELL-31 test of C1 no longer quotes line 88.
   - New constants `pre40` to `pre43`, word for word from line 207. Each is named only by its own test, which proves it on the shipped Sidewinder file:
     - **PRE-41 (air) and PRE-42 (oxygen).** The number, the unit and the level are read from the sentence. The level comes from "critical warning (red)" or "warning (orange)", whose words are quoted from lines 88 and 179.
       - The one column with limits that holds millivolts in air (or oxygen) is C1 (or C3).
       - Its sheet block cites the sentence.
       - Its limit line must be `- Limit: <level> when above <n> <unit>`.
       - The file limit matches: level, side high, number not raising, number, unit.
       - A reading above the number records one warning at that level, for a galvanic cell and for a solid state sensor, and nothing is left not judged.
     - **PRE-43.** Both numbers are read from the sentence and must equal the numbers of the limits of C1 and C3. Both columns cite the sentence. A reading of exactly 13 in C1 and exactly 60 in C3, for each of the 3 invented cells, records no warning of a millivolt limit or level about that reading, and leaves none not judged.
       - The age warnings of the invented cells are kept out of this check. They carry the value of the reading as their place, and the first version of this test failed on `warning/cellAge/cell-types.LV1`.
     - **PRE-40.** The two ranges are read from the sentence. Then:
       - the step that fills C1 (R11) has exactly one note (R50), and the step that fills C3 (R42) has exactly one note (R51);
       - each note cites the sentence;
       - its English text shows both numbers of its range and the unit;
       - the high end of each range is the number of the limit of its column.
4. **The whole runs (the review's "Should be corrected", 1).**
   - `wholeRuns` now asserts that every recorded warning of a limit or a level, by key AND place, is in the oracle's `raised`.
   - The oracle did not put age levels in `raised`. I added that: when every answer of an age level gives the age or its time before, it is put in `raised` with the lowest level given. Without it, the real age warnings would have failed the new assertion.
5. **The note under Metric or Imperial (`settingsMeasurementNote`).** The five texts are changed (all drafts; see below), and so is the English description, which quotes line 37.
   - The test in `test/ui/settings/settings_screen_test.dart` ("under Metric or Imperial, always, ...") now quotes `L37: "the Imperial setting only changes depths to feet and weights to pounds (lb)."` and checks it against REQUIREMENTS.md.
   - It then checks that the English note holds that sentence word for word, and that the note in each of the five languages contains "(lb)".
   - That is a test file only; nothing of `lib/ui/settings` was touched.
6. **Search again:** `grep` for the old sentence in lib, test, integration_test and tools, outside the workflow scripts, finds only `lib/data/format/format_model.dart:241-242`.

## The five texts of the note, before and after
- **en**
  - Before: "In this version every pressure is typed and shown in bar, also in Imperial: the Imperial setting only changes depths to feet. PO2 is always in bar."
  - After: "In this version every pressure is typed and shown in bar, also in Imperial: the Imperial setting only changes depths to feet and weights to pounds (lb). PO2 is always in bar."
- **fr**
  - Before: "Dans cette version, toute pression est saisie et affichée en bar, aussi en impérial : le réglage impérial ne change que les profondeurs en pieds. La PO2 est toujours en bar."
  - After: "... ne change que les profondeurs en pieds et les poids en livres (lb). La PO2 est toujours en bar."
- **es**
  - Before: "... el ajuste imperial solo cambia las profundidades a pies. La PO2 siempre está en bar."
  - After: "... solo cambia las profundidades a pies y los pesos a libras (lb). La PO2 siempre está en bar."
- **de**
  - Before: "... Die Einstellung imperial ändert nur Tiefen in Fuß. Der PO2 ist immer in bar."
  - After: "... ändert nur Tiefen in Fuß und Gewichte in Pfund (lb). Der PO2 ist immer in bar."
- **pl**
  - Before: "... ustawienie imperialne zmienia tylko głębokości na stopy. PO2 jest zawsze w barach."
  - After: "... zmienia tylko głębokości na stopy i wagi na funty (lb). PO2 jest zawsze w barach."

The beginnings shown as "..." are unchanged. The descriptions of fr, es, de and pl are unchanged: they still say "Draft, not validated", and es, de and pl still say "to be reviewed by independent agents". The Polish "wagi" is a draft word choice and needs that review.

## Faults (each in a copy in the scratch folder; harness `/tmp/claude-1000/s/999080772659/scratchpad/w9/tests/faults.py`)
| Fault | Result |
|---|---|
| F1: V17 back to `? (Q9)` on the sheet, regenerated | `generate.py` refuses the sheet ("check 17.req [Q9]: the REQ text is not in one line of REQUIREMENTS.md"), so no sidewinder.json is written. 5 failures: the files test "Expected: [...'sidewinder.json'] Actual: ['app-texts.json', 'cell-types.json']", and two test files fail to load. |
| F1j: the same in the JSON only (`unitBySetting` removed, unit `{"undecided": "sidewinder.Q9"}`) | 3 failures. The R24 test: "Expected: Known<FormatUnit?>[null] Actual: Undecided<FormatUnit?>[sidewinder.Q9]"; plus the two tests that compare the bytes of the file. |
| F2: V17 given the unit of a depth (JSON) | 3 failures. The R24 test: "Expected: UnitBySetting.weight Actual: UnitBySetting.depth"; plus the two byte tests. |
| F3: C1 lowered to `warning` in the JSON only | 4 failures. CELL-31 C1 and PRE-41: "Expected: Known<WarningLevel>[WarningLevel.critical] Actual: ...[WarningLevel.warning]"; plus the two byte tests. |
| F4: the limit of C1 also applied to C3 in lib/rules (the reviewer's M5) | 239 failures, **234 of them whole runs**, for example "Expected: contains 'sidewinder.C3#limits[1]@v19' Actual: [... 'sidewinder.C3#limits[0]@v19', ...]". Also CELL-31 C3, PRE-42 ("Actual: (critical, sidewinder.C3#limits[1])"), PRE-43 ("'critical/valueLimit/sidewinder.C3#limits[1] @... c1' ... sidewinder.C3, cell 1, 60") and the "far under" test. |
| F5: the English note saying depths only | 1 failure: "Expected: contains 'the Imperial setting only changes depths to feet and weights to pounds (lb).' Actual: 'In this version ...'". |
| F5b: the French note saying depths only | 1 failure: "Expected: contains '(lb)' Actual: 'Dans cette version ...' ... fr". |
| F6: a PRE-41 test changed to raise at exactly 13 mV (`at or above`, edge true) | 1 failure, PRE-41: "Expected: '- Limit: critical when at or above 13 mV' Actual: '- Limit: critical when above 13 mV'". |
| F6j: the file raising at exactly 13 mV (C1 `numberRaises` true, JSON) | 12 failures: CELL-31, PRE-41 ("Expected: Known<bool>[false] Actual: Known<bool>[true]"), PRE-43 ("'critical/valueLimit/sidewinder.C1#limits[0] @... c1' ... sidewinder.C1, cell 1, 13"), the column guard test, the two byte tests and 6 whole runs. |

Every copy is restored after its fault. The copy of the project is deleted. The logs (check1/2/3.log, faults*.log, gate_*.txt) are in /tmp/claude-1000/s/999080772659/scratchpad/w9/tests.

## Decisions taken
- **Whole runs:** I put the ages in the oracle's `raised` rather than leaving them out of the new assertion, so that every warning of a limit or a level is covered.
- **PRE-43:** "raises nothing" is checked on the millivolt limits and levels about that reading. The age of the cell is judged apart (rules.md, R13).
- **The settings test:** I took the note test in `test/ui/settings/settings_screen_test.dart` to be "the test that holds them". Another implementer works on lib/ui/settings, so its tests may meet this file at the merge.
- **PLAT-31:** not named anywhere. Line 37 is quoted beside the weight and the note, without its number.
- **Head comments:** I updated the head comments of the two shipped test files.

## What I did not do
- **`lib/data/format/format_model.dart` lines 241-242.** The doc comment of `UnitBySetting.depth` still quotes `"the Imperial setting only changes depths to feet"`. lib/data is not mine. The change it needs is to quote `"the Imperial setting only changes depths to feet and weights to pounds (lb)"` and add the same source to `weight`.
- **Documents and the workflow scripts** that still have the old sentence, listed by the documenter: FORMAT.md lines 570-571, checklist-format.md, D44 (ae), plan A19 (c), and tools/workflows.
- **PRE-44 and PRE-45:** no test, not in my task.
- Nothing in lib/rules, the sheets, the reading copies, REQUIREMENTS.md or the reading. No device and no Android build.

## Questions for Arnaud
None.
