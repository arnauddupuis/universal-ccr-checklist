## Stopped: the new place of R34 breaks the test of a sentence of REQUIREMENTS.md line 207 (PRE-44)

I stopped at step 2, as the task asks. One test fails, `test/rules/sidewinder_places_test.dart`, and it proves a sentence of line 207 that the new place contradicts. I did not change any test, file of `lib/`, the sheet or REQUIREMENTS.md, and I made no commit. Step 3 (the new test that holds the place) is not done either: with this failure open, `tools/check.sh` could not exit 0 anyway.

### Worktree and git
- Worktree: `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_d4b0e4cd-6f9-1`, branch `worktree-wf_d4b0e4cd-6f9-1`.
- Started from e3d3c8e2c3631749e00b2fe7c489bb359e2ecc83, the drafter's commit. I ended on the same commit.
- `git status --short` is empty.
- **A first check did not pass:** `git merge-base --is-ancestor main HEAD` printed exit 1.
  - `main` is now bd06f30, one commit after 073558d. That commit changes only `docs/HANDOFF.md` and `tools/workflows/sidewinder-r34-after-r33.js` (`git diff --stat 073558d main`).
  - `git merge-base --is-ancestor 073558d HEAD` exits 0, so the branch sits on 073558d as the task says. I went on and ran only the checks; I changed no file.

### `tools/check.sh` (exit 1)
I ran it after `flutter pub get`. It fails with one failing test:
```
Failing tests:
  .../test/rules/sidewinder_places_test.dart: PRE-44 L207: "Two more steps are at their Protec place: the positive check, right after the oxygen flush, and the mouthpiece and mushroom valve check, among the assembly steps." (the mouthpiece and mushroom valve check, among the assembly steps): its step stands between the Protec steps that come before and after it on the Protec sheet
FAIL: "$F" test --coverage --file-reporter json:build/test-report.json
```
Its first lines:
```
  Expected: <9>
    Actual: <null>
  test/rules/sidewinder_places_test.dart 122:5        main.<fn>
```

### Why this is the stop case and not an old order typed in a test
The test types no order and no step number. It reads the `PROTEC S1.n` place of each row from the `Source:` lines of the sheet, then checks on the shipped `assets/checklists/sidewinder.json` that:
- the mushroom valve step comes right after the Protec step before it (place − 1);
- the next step is the Protec step after it (place + 1).

The sheet now says:
- R33 "Inspect mouthpiece, and perform mushroom valve check": `Source: as printed, PROTEC S1.8` (and `merged, KISS S2.1`)
- R34 "Perform breathing hose positive and negative pressure test…": `Source: changed, KISS S2.2`. It has no Protec place, so the check at line 122 finds null instead of 9.
- R30 "Inspect and lube loop o-rings. Install loop to towers…": `Source: as printed, PROTEC S1.9`

So the failure is real. R33 is no longer at its Protec place, between S1.7 and S1.9, because a KISS step now stands between S1.8 and S1.9. The test proves the sentence of REQUIREMENTS.md line 207, PRE-44 in `docs/step-5/requirements-coverage.md` line 392: "Two more steps are at their Protec place: the positive check, right after the oxygen flush, and the mouthpiece and mushroom valve check, among the assembly steps."

The same line 207 also says:
- "When the two documents order things differently the KISS order leads"
- "The Protec assembly steps go between the two sheets of the KISS checklist, whose second sheet is done on the assembled unit."

R34 comes from KISS sheet 2 (S2.2). It now sits among the Protec assembly steps, before R30 (S1.9, "Install loop to towers") and R31 (S1.10, "Mount O2…"). On the sheet, the KISS note R32 says "This pre-dive check should be done after your unit has been assembled". After the move, R32 comes after R34, as the drafter also reported.

The old test cannot be made to pass by fixing its expected order without weakening what it checks for PRE-44. The sentence for the new place is still only a proposal (W12 of `docs/step-7/questions-for-arnaud.md`). Changing the test is therefore a decision for the main session.

### Gates
`python3 -I tools/gate.py` gives exit 1 for M5, M6 and M7, and does so independently of this change. I did not run them on main to compare.
- **M5:** "27 requirements, 3 not proven" (FIELD-16, CELL-05c, CHK-32).
- **M6:** "11 requirements, 1 not proven" (FIELD-43).
- **M7:** "35 requirements, 11 not proven". The last lines name PRE-22b and PRE-23 as not proven.

### Test lines changed
None.

### Test that holds the new place
I did not write it, because I stopped first. Once a decision is taken, the test the task describes goes in `test/rules/sidewinder_places_test.dart`. It would check on the shipped file that the breathing hose step comes right after the mushroom valve step, and quote Q47.

### Questions for Arnaud
1. REQUIREMENTS.md line 207 says the mouthpiece and mushroom valve check is "at their Protec place … among the assembly steps". It also says "The Protec assembly steps go between the two sheets of the KISS checklist, whose second sheet is done on the assembled unit." Your answer to Q47 is: "step 25 should actually be just after step 22 (mushroom valve check verify gas circulation and breathing hose negative check verify that they are air tight)".
   - With the move, the breathing hose test (KISS sheet 2, S2.2) comes before Protec steps S1.9 "Install loop to towers" and S1.10 "Mount O2…".
   - The KISS note R32 ("This pre-dive check should be done after your unit has been assembled") then comes after it.

   Is the breathing hose test meant to come before the loop is installed on the towers? If so, line 207 needs the sentence proposed as W12, and the PRE-44 test must be rewritten to match it. Which does he confirm?
