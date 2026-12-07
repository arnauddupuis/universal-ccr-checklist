## Review of branch worktree-wf_3625871a-59a-2 at ae2f530 (the Sidewinder tests follow the sheet after Q41 to Q46)

**Verdict: merge.** Nothing has to be corrected before the merge. One gap in the test oracle should be fixed in the next round on these tests.

**What I reviewed:** commits 3638d4d, 0704b0c and ae2f530, cut from 0cc8de6, read in the detached checkout `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-sw3`. `rev-parse --show-toplevel` gives that path and `rev-parse HEAD` gives ae2f530c507afa9762131359f5fc52d1b36b173b. I also read the implementer's report (main checkout, not committed), the decisions D37, D46, D52, D54 and D57, the round-2 tests-review and the brief `SW`.

### Checks
- **`tools/check.sh`** in my checkout: **exit 0**. It ends with `01:09 +4: All tests passed!`, `PASS`, real time 4m59s. It printed no "stale reading copy". The test report says `145 suites, 1 skipped test(s), 1 allowed`. Coverage is 97.73%.
- **`git status --short`**: empty before the check and empty after it. It was still empty at the end, after my probes, which ran only in a copy in scratch.
- **`python3 -I tools/gate.py M3`**: `M3: 49 requirements, 0 not proven`.
- **`python3 -I tools/gate.py M4`**: `M4: 32 requirements, 2 not proven`. The two are PLAT-30 and PLAT-31, which belong to the reminders task, not to this branch.
- **Not run:** nothing on a device. None is needed for this branch.

### Point by point

**1. The first commit: holds.**
- 3638d4d touches only `docs/content/sidewinder.md` and `docs/step-7/views/sidewinder.view.md`.
- `cmp` with both given files in `/tmp/claude-1000/s/999080772659/scratchpad/sw3/give/` prints nothing for each.
- I compared every `Arnaud:` line by script: 110 at 0cc8de6, 109 now. The only one gone is R12's, and none was changed.
- R20 has `- History: 2026-12-06, row R12 removed and merged into this row (Q42), Arnaud: "…"`. The quote equals the removed R12 line character for character.
- `Removed:` now adds R12, V6 and V7.

**2. The generated file: holds.** I generated the JSON from the sheets at 0cc8de6 and at ae2f530 into scratch and compared them with a structural diff of my own (`/tmp/claude-1000/s/999080772659/scratchpad/rv-sw3/jdiff.py`).
- `cell-types.json` and `app-texts.json` are byte-identical.
- `sidewinder.json` has exactly nine differences, each matching his answer:

| What changed | Before | After | His answer |
|---|---|---|---|
| V1 required | open (Q41) | `false` | Q41: "No (it's optional)" |
| R12 with V6 and V7 | present | deleted | Q42: "a" |
| V20 required | open (Q43) | `true`; R17 tick stays `optional` | Q43: "Yes (I might come back on this later after I field test the app)" |
| R22 tick | open (Q44) | `optional` | Q44: "Yes" |
| R23 tick | open (Q44) | `optional` | Q44: "Yes" |
| C1 level | open (Q45) | `critical` | Q45: "b (I understand why they say that, it's the safe way of doing it)." |
| C1 numberRaises | open (Q46) | `false` | Q46: "No (greater than these values)" |
| C3 numberRaises | open (Q46) | `false` | Q46, same line |
| C1 and C3 sources | — | added M8, the line-88 sentence, Q45, Q46 | — |

- C1 is now `{"level":"critical","side":"high","numberRaises":false,"number":"13","unit":"mV"}`.
- C3 is `{"level":"warning","side":"high","numberRaises":false,"number":"60","unit":"mV"}`. Warning was already his "Orange" of Q31 (D52 (a)).
- R20 is unchanged: tick `mandatory`; V14 battery, V, `required:false`; its limit is warning at or below 1.25 V.
- No other row, value, limit or text changed.

**3. What the rules tell a diver.** I ran my own probe through `judgeRun` on the shipped file, with the reading typed at R11 for C1 and at R42 for C3:
- **Air, column C1:**
  - 12.99 and 13 mV: nothing, for the galvanic cell and for the solid state sensor.
  - 13.01 and 26 mV: one `critical`, cause valueLimit, key `sidewinder.C1#limits[0]`, high, n=13, edge false. Its place is step R11, value 1, column C1, cell 1.
- **Oxygen, column C3:**
  - 59.99 and 60 mV: nothing.
  - 60.01 and 120 mV: one `warning`, key `sidewinder.C3#limits[0]`, place R42 / C3 / cell 1.
- There is no "not judged", "at least" or "may be higher" entry for C1 or C3 at any reading. The only "not judged" is `cell-types.LV8` (Q2, the manufacture age of a solid state sensor), which is unrelated.
- The cell-type levels raise nothing at these readings, because the levels in mV are all low-side. So a reading above 13 mV in air is reported once, at critical, and nothing lowers it.
- This agrees with the sheet lines "critical when above 13 mV" and "warning when above 60 mV".

**4. The tests.**
- **How expected values are got.** Each value comes from a sheet line read with the FORMAT.md words (`limitWords`, `valueWords`, `tickOf`) and compared with the decoded file. The sheet lines themselves are typed as pins of the draft sheet, as in earlier rounds.
- **CELL-31.** It quotes the whole L151 sentence, which I checked word for word. Both test names say which part they prove.
- **PRE-03.** It quotes L205 word for word, and the test proves both of its parts on R20.
- **L84, L85 and L88** are quoted word for word and not named, which is correct.
- **V17.** Its test is marked "present behaviour, not decided" (Q9).
- **"Nothing outside lib/data/format reads required": confirmed.** `grep -rln '\.required\b' lib/` finds only `format_model.dart` and `format_encoder.dart`.
- **The asking for a required value is written for the next milestones:**
  - plan.md line 104: "A required value must be filled";
  - rules.md line 457: "Whether a missing mandatory value stops the completion is M7";
  - FORMAT.md line 550 and checklist-format.md line 373 (D46 (a));
  - D46 (a): "The run screen of M5 follows this".
- **D54 (b) is done.** The whole runs now compare by `key@place` and assert a warning wherever every answer raises one. `alsoHolds` keeps this from being vacuous: each reading must appear in the oracle's `nothing` set on the number, and in its `raised` set at twice the number. The oracle `_outcomes` is written apart from lib/rules; it shares only the comparison of numbers.
- **The oracle reads the decoded JSON,** so on its own it follows a fault made in the JSON. The pins against the sheet (`columnLimitOf`, `rowOf(...).tick`, `required`) catch those faults, as the JSON-only faults below show.
- **D37 is still held on invented files:**
  - an open level: R5.7, R5.23, R5.24, R9.25, R9.26, and the "its level open" variants of the cell-type parts and of the battery limits;
  - an open edge of a column limit: R14.10 to R14.12.
  - No shipped column limit is open any more.

**5. Faults.** I ran 24 faults in one copy, running `test/rules`, `test/data/format`, `test/data/seeding` and `test/startup/home_cells_test.dart`. The baseline was +1797, all passed.

My JSON-only faults also break the byte check "the same bytes once encoded again" of the draft-sheets test, because my script rewrites the JSON in another format. The list below counts only the failures that are not that check.

| Fault | What failed |
|---|---|
| I1: C1 back to warning (sheet) | CELL-31 C1 |
| I2: C1 at or above 13 (sheet) | 8: CELL-31, the column guard, 6 whole runs |
| I3: C3 at or above 60 (sheet) | 8, the same way |
| I4: C3 critical (sheet) | CELL-31 C3 |
| I6: V1 required (sheet) | the V1/V15 test |
| I7: V20 optional (sheet) | 2 R17 tests |
| I8: R22 tick mandatory (sheet) | FIELD-35 R22/R23 |
| I9: solid state skipped on every column limit | 8, both CELL-31 and 6 whole runs |
| I10: "may be higher" dropped in `_emit` | 80: R4, R5, R9 rows and 66 whole runs |
| M1: C1 numberRaises true (JSON only) | 8: CELL-31, the guard, 6 whole runs |
| M2 / M2b: C1 level warning / info (JSON only) | CELL-31 C1 |
| M3: lib/rules treats "above" as "at or above" for a column limit | 19: rows R14.2, .10, .21, .22, .23 and 6 whole runs |
| M4: a column's critical recorded as warning in `_emit` | 7: CELL-31 C1 and 6 whole runs |
| M5: C1's limit also applied to C3 | 3: CELL-31 C3, the "far under the levels" test, one R14 test. **No whole run failed.** |
| M6: solid state exempted from C1 only | 7: CELL-31 C1 and 6 whole runs |
| M7: V20 `required` flipped in the decoder | the R17 test |
| M8: a skipped optional step with a required value made to raise | 2 "Follows decision D46 (a)" tests (R15, R17) |
| M9: C3 critical (JSON only) | CELL-31 C3 |
| M10: C3 numberRaises true (JSON only) | 8 |
| M11: V1 required (JSON only) | the V1 test |
| M12: R23 tick mandatory (JSON only) | FIELD-35 |
| M13: V20 required false (JSON only) | the R17 test |
| M14: C1 number 14 (JSON only) | CELL-31 C1 only (the whole runs read the number from the JSON) |

I did not repeat I5 (R12 back on the sheet): the implementer's log shows the generator refuses that sheet.

**6. Time.** On their own, `shipped_files_run_test.dart` takes 4.3 s and `shipped_sidewinder_values_test.dart` 2.4 s, out of about 5 minutes for the whole check. Neither uses `DateTime.now`, a clock or random numbers; every date is fixed. Both read `assets/checklists/`, which git ignores, so run alone they need the generator step of check.sh first. That is by design.

### Must be corrected before the merge
None.

### Should be corrected, can come later
In `test/rules/shipped_files_run_test.dart`, in the next round on these tests:
1. **The whole runs do not catch a spurious warning whose key the oracle does not evaluate.** Fault M5 (C1's limit also judged on C3, recorded as `C3#limits[1]`) puts a critical on a C3 reading of exactly 60 mV, and every whole run passes. Only the CELL-31 C3 test and the "far under" test catch it.
   - Cause: the `nothing` check looks only at warnings whose key the oracle knows at that place, and the `raised` check accepts any warning at the place with a level at or above the lowest.
   - Recommendation: in `wholeRuns`, assert that every recorded limit warning at a place carries a key that the oracle puts in `raised` for that place.

### Remarks
- **Safety, outside this branch, already known.** A solid state sensor on the Sidewinder raises nothing at 8.9 mV in air or at 34.9 mV in oxygen; the probe confirms it. The sheet writes only the high ends, and the galvanic levels do not apply to solid state (L151). decisions.md line 55 records this as "Not decided here … filed as R12 and not sent". It should be answered before a screen shows readings (M5).
- **The origin of the critical level.** The sheet gives the line-88 sentence, whose heading is "Printed limits that are not about cells", as the origin of C1's critical level. D57 (d) knows this and keeps it until his yes to W10. The test quotes L88 and does not name its requirement, which is correct.
- **Q46** still carries `Waits for: F2` beside his answer. This matches D57 (b): F2 stays open.

### What I did not review
- The cell reminders task (J) and its folders.
- The wording of the reading copy beyond the `cmp` and the "stale reading copy" check of check.sh.
- Anything on a device.

### Questions for Arnaud
None new. The solid-state low end is already filed (decisions.md line 55).

Everything I left is in `/tmp/claude-1000/s/999080772659/scratchpad/rv-sw3` (about 2 MB): the fault log `faults.log`, the probe output `probe.out` and the check log `check.log`. I deleted the copy of the project and the generated JSON.

**Verdict: merge.**
