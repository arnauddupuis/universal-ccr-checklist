## Domain check of commit b6e6fab: row R34 of the Sidewinder sheet now comes right after R33

Verdict: **merge.** The change does what Arnaud asked and nothing else. Two problems that do not block the merge are listed below.

### What I checked
- **Worktree:** `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_d4b0e4cd-6f9-1`. `git rev-parse --short HEAD` gave `b6e6fab`. `git status --short` was empty before and after my checks.
- **Commits in 073558d..b6e6fab:** e3d3c8e (the sheet and the reading copy), 61b276a (the tests) and b6e6fab (a lint fix in a comment).
- **Files changed** (`git diff --stat 073558d b6e6fab`):
  - `docs/content/sidewinder.md` (+19/-16)
  - `docs/step-7/views/sidewinder.view.md` (one row moved)
  - `test/rules/sidewinder_places_test.dart`
  - `REQUIREMENTS.md`, `cell-types.md` and `app-texts.md` did not change.
- **Status of the sheet:** it is a draft. It has no `## Validation` part and `docs/content/VALIDATIONS.md` does not exist. So no row is "matches (validated sheet)". Every place below rests on his chat answer, the requirements or the source documents.
- **Items checked:** 7, plus the whole row lists (48 rows of L1 on the sheet and 41 rows in the JSON).

### Must be corrected
None.

### Should be corrected
1. **The note R32 now comes after the breathing hose test, and no file shows that Arnaud was told.**
   - Decision D75 (a), in `docs/step-7/decisions.md` line 83, says: "The note R32 ... keeps its place and so now comes AFTER the breathing hose test: he is told."
   - R32 is not mentioned in `docs/step-7/questions-for-arnaud.md` (W12 included), in `docs/step-7/chat-2026-12-09-sidewinder.md` or in `docs/HANDOFF.md` (grep on the worktree and on main).
   - R32's text is the KISS sentence "This pre‐dive check should be done after your unit has been assembled, ... all fittings/hoses checked & secure, etc." (`docs/step-5/research/sidewinder/kiss-predive-checklist.md` line 365). Its "Why" line says "printed at the top of the second KISS sheet, which starts here".
   - Now the KISS item S2.2 (R34) comes before that note, and before R30 ("Install loop to towers") and R31. The sheet follows his word (Q47). The note's position is new, and he should be told, as D75 says.
2. **W12 says a little more than his words.**
   - His words: "(mushroom valve check verify gas circulation and breathing hose negative check verify that they are air tight)".
   - W12 proposes: "The breathing hose positive and negative pressure test comes right after the mouthpiece and mushroom valve check: the first verifies the gas circulation, the second that the hoses are air tight."
   - The order and what each check verifies are his. Two things are not:
     - "his negative check" becomes "the positive and negative pressure test", which is the text of the step on the sheet;
     - the colon makes what each check verifies read as the reason for the order, which his sentence does not say.
   - W12 is only a proposal waiting for his yes, so this does not block the merge.

### Remarks
- R34 was added after R33 and before R30 (Arnaud's answer Q47). That puts a step of the second KISS sheet inside the Protec assembly steps. One sentence of line 207 of REQUIREMENTS.md says these assembly steps go between the two KISS sheets (item 5 quotes it). No other sentence of line 207 covers the new place. D75 (b) records this.
- The kept copy `test/data/format/kept/sidewinder.json` still has R34 at its old place. Its role is a format test, not the shipped order. I did not check it further.
- **I did not run the tests.** The task told me not to run `tools/check.sh`, and running `flutter test` would write into the build folders. My checks of the tests are by reading; the pass and fail results quoted in item 6 are only the implementer's claims.

### The items

1. **His words: confirmed.**
   - The `Arnaud:` line of Q47 (`docs/content/sidewinder.md` line 1391): `"in the sidewinder checklist, step 25 should actually be just after step 22 (mushroom valve check verify gas circulation and breathing hose negative check verify that they are air tight)" (chat, 2026-12-09)`.
   - His message (`docs/step-7/chat-2026-12-09-sidewinder.md`, code block): `1. in the sidewinder checklist, step 25 should actually be just after step 22 (mushroom valve check verify gas circulation and breathing hose negative check verify that they are air tight)`.
   - Compared by eye: the same characters, except the list number "1. ", which is not part of the sentence.
   - The form is the one FORMAT.md line 197 asks for: "word for word, between double quotes, followed by `(chat, 2026-12-08)`".
   - No line of the sheet says more than his words:
     - the question of Q47 (line 1390) only says when he said it and how the build numbered its steps;
     - the "Why" line added to R34 (line 693), "The row is right after R33, where Arnaud put it in his answer to Q47: "step 25 should actually be just after step 22"", quotes him and gives no reason of its own.

2. **The reading of "step 22" and "step 25": confirmed** (by script, on `git show 073558d:docs/content/sidewinder.md`).
   - I counted the steps and reminders of list L1 in the order of the sheet, leaving out headers and notes:
     - 21 = R29 "Attach towers, secure with plastic clip, attach top boltsnaps to harness"
     - **22 = R33** "Inspect mouthpiece, and perform mushroom valve check"
     - 23 = R30 "Inspect and lube loop o-rings. Install loop to towers (...)"
     - 24 = R31 "Mount O2, properly route hose and 1st stage. Leave tank off."
     - then the note R32, which has no number
     - **25 = R34** "Perform breathing hose positive and negative pressure test to ensure that loop hoses are not damaged"
     - 26 = R35
     - The total is 36: steps 1 to 34 and reminders 35 to 36.
   - His own description fits both rows:
     - "mushroom valve check" is in R33's text;
     - "breathing hose negative check" fits R34, the "breathing hose positive and negative pressure test". His sentence names only the negative half.
   - The numbering matches the table of the build in the chat file.

3. **The new order: confirmed** (by script).
   - **On the sheet:**
     - the rows of L1 now run R29, R33, R34, R30, R31, R32;
     - the set of 48 identifiers is the same, and with R34 left out the order is identical;
     - across all 99 blocks of the sheet, with R34 left out the order is identical.
   - **The diff of the sheet** has two hunks:
     - at lines 685-709, the R34 block is added after R33;
     - at lines 717-736, the old R34 block between R32 and R35 is removed.
   - **The R34 block is the same line for line,** except for the lines about its place:
     - the "Why" line has an added sentence quoting Q47;
     - an added `  - Origin: ANSWER Q47` under the "Why" line;
     - an added `- Place: moved` with `  - Origin: ANSWER Q47`.
     - Text, Source, Printed, Step, Value, Limit, Duration, Hardware and the empty `Arnaud:` line are unchanged.
   - **The source of R34 is correct.** Its Printed line equals KISS S2.2 in `docs/step-5/research/sidewinder/kiss-predive-checklist.md` line 239: "I have done a breathing hose positive and negative pressure test to ensure that my loop hoses are not damaged."
   - **In the generated JSON:** `assets/checklists/sidewinder.json` is identical byte for byte (`cmp` exit 0) to `generate.py sheet` run on the current sheet into my scratch folder.
     - Compared with the JSON generated from the 073558d sheet (with the cell-types.md of 073558d beside it), the 41 rows are identical one by one, matched by id. With R34 left out the order is identical.
     - R34 is now at index 23, after R33 and before R30.

4. **The reading copy: confirmed.** `sheet.py view` into scratch and then `diff` against `docs/step-7/views/sidewinder.view.md` gave exit 0, with no difference.

5. **REQUIREMENTS.md: unchanged by the commit** (`git diff --quiet 073558d b6e6fab -- REQUIREMENTS.md` exited 0).
   - Line 207 says: "When the two documents order things differently the KISS order leads, except for the gases, where the Protec order makes more sense: the millivolts in air first, then the oxygen flush. Two more steps are at their Protec place: the positive check, right after the oxygen flush, and the mouthpiece and mushroom valve check, among the assembly steps. The Protec assembly steps go between the two sheets of the KISS checklist, whose second sheet is done on the assembled unit."
   - **No sentence of line 207 gives the new place of R34.** R34 is KISS S2.2. Under "the KISS order leads" and "The Protec assembly steps go between the two sheets of the KISS checklist", it would come after the Protec assembly steps R30 and R31, which is where it was.
   - **Two sources disagree:**
     - line 207, "The Protec assembly steps go between the two sheets of the KISS checklist";
     - Q47, "step 25 should actually be just after step 22".
   - I pick neither. The new place rests on his answer Q47 alone, as D75 (b) says.
   - W12 (`docs/step-7/questions-for-arnaud.md` line 214) proposes the sentence. Its "Arnaud:" line is empty. For whether it says more than his words, see "Should be corrected" 2.

6. **The tests that changed: confirmed by reading; not run.**
   - **The new constant `q47`:** its three parts joined give his sentence exactly (compared by eye).
   - **The new Q47 test:**
     - it reads the `- Arnaud:` line of `### Q47` on the sheet and expects it to contain `"$q47"` in quotes;
     - it expects the row after the first step whose text contains "mushroom valve" (R33) to be a step whose text contains "breathing hose positive and negative pressure test" (R34). That matches the JSON;
     - its title quotes his sentence and names no requirement. Its comment says: "No sentence of REQUIREMENTS.md says this place yet: the test names no requirement."
   - **The rewritten PRE-44 test:**
     - the quote of line 207 (`pre44`) is unchanged;
     - the step before the valve step must be at Protec place minus one: R29 is "as printed, PROTEC S1.7" (line 661);
     - the next step that has a Protec place must be at plus one: R30 is S1.9;
     - every step between them must have `- Place: moved` with an origin `ANSWER Q<n>`. R34 has `ANSWER Q47`.
     - This matches the sheet and what D75 (c) asks.
   - **Not verified by me:** the implementer's three fault runs and the run of the old order.

7. **What a diver reads now, in the order of the generated file, rows 21 to 26 (as numbered in item 2) with the notes:**
   - R29 "Attach towers, secure with plastic clip, attach top boltsnaps to harness"
   - R33 "Inspect mouthpiece, and perform mushroom valve check"
   - R34 "Perform breathing hose positive and negative pressure test to ensure that loop hoses are not damaged"
   - R30 "Inspect and lube loop o-rings. Install loop to towers (verify EXHALE goes to RIGHT tower, and bayonets are closed)"
   - R31 "Mount O2, properly route hose and 1st stage. Leave tank off."
   - the note R32 "This pre‐dive check should be done after your unit has been assembled, your scrubber canister filled, lungs attached, all fittings/hoses checked & secure, etc. It should be done prior to entering the water." It has no `parent` in the JSON: a free note of the list.
   - R35 "Perform negative check on air (should hold .18/.19)", with its timer of 60 s
   - the note R36 "(Longer is not necessary and will damage the diaphragm.)", which has `parent: sidewinder.R35`. It is unchanged and still under R35.
   - **Where R32 sits:**
     - before, it was between R31 and R34, so it came before the breathing hose test;
     - now it is between R31 and R35, so it comes before the negative check and after the breathing hose test.
     - R32 is attached to no step in either version. It stays after R31, but the step that follows it changes from R34 to R35 (see "Should be corrected" 1).

### Totals per status (this change)
- Confirmed: 7 of 7.
- The place of R34 rests on his chat answer Q47 alone. It is not "matches (requirement)": line 207 does not give it, and one of its sentences pulls the other way (item 5).
- Differs: none.
- No source: none.

### Scripts
- `python3 -I -B tools/content/sheet.py check docs/content/sidewinder.md`: exit 0. It printed 11 info lines and no failure: check 12 found M1 to M10 in claims.json, and check 17 [Q9] said its quote is not in REQUIREMENTS.md.
- `python3 -I -B tools/content/sheet.py view docs/content/sidewinder.md <scratch>/view.md`: exit 0. The `diff` with the committed view gave exit 0.
- `python3 -I -B tools/content/generate.py sheet docs/content/sidewinder.md <scratch>/gen.json`: exit 0. `cmp` with `assets/checklists/sidewinder.json` gave exit 0.
- `generate.py sheet` on the 073558d sheet:
  - alone it exited 1, because cell-types.md was not beside it;
  - with the cell-types.md of 073558d beside it, it exited 0.
- My own Python scripts, which only read, listed and counted the rows and compared the old and new lists, the JSON rows and the block order.
- I deleted my scratch folder afterwards.

### What I did not check
- I did not run `tools/check.sh` or the Dart tests (see the Remarks).
- I did not check the rows other than R34 value by value. The diff shows they did not change, and the generated rows are identical by id.
- I did not check the kept copy of the format tests.
- I did not check the translations: the JSON holds only `en`.

### Questions for Arnaud
1. On the Sidewinder list, the KISS note R32 ("This pre‐dive check should be done after your unit has been assembled, your scrubber canister filled, lungs attached, all fittings/hoses checked & secure, etc. It should be done prior to entering the water.") stayed right after "Mount O2, properly route hose and 1st stage. Leave tank off." Now that the breathing hose test comes before it, should the note stay there? D75 (a) says he is told, but no file shows it was asked.

Verdict: merge
