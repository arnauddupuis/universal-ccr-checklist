## Row R34 now comes right after R33 on the Sidewinder sheet

I applied Arnaud's answer Q47 to `docs/content/sidewinder.md`. Row R34 (the breathing hose test) now sits right after R33 (the mushroom valve check) and before R30. No other row moved or changed. The sheet check passes with exit 0, and the generated checklist differs from main's only in the place of R34.

- **Worktree:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_d4b0e4cd-6f9-1
- **Branch:** `worktree-wf_d4b0e4cd-6f9-1`. 073558d is an ancestor of HEAD; I checked with `git merge-base --is-ancestor`.
- **Commit:** e3d3c8e2c3631749e00b2fe7c489bb359e2ecc83, one commit with the sheet and its reading copy. Nothing was amended, merged or pushed.

`git diff --stat 073558d HEAD`:
```
 docs/content/sidewinder.md           | 35 +++++++++++++++++++----------------
 docs/step-7/views/sidewinder.view.md |  2 +-
 2 files changed, 20 insertions(+), 17 deletions(-)
```

### The block of R34, whole, as it is now
```
#### R34
- Kind: step
- Text: "Perform breathing hose positive and negative pressure test to ensure that loop hoses are not damaged"
- Source: changed, KISS S2.2
- Printed: KISS S2.2 "I have done a breathing hose positive and negative pressure test to ensure that my loop hoses are not damaged."
- Why: Protec style: an instruction, not a statement in the first person. No final full stop. The row is right after R33, where Arnaud put it in his answer to Q47: "step 25 should actually be just after step 22".
  - Origin: REQ "The style is that of Protec, and when both documents have the same step the Protec words are kept."
  - Origin: ANSWER A27 a
  - Origin: ANSWER Q47
  - Origin: PROPOSED
- Place: moved
  - Origin: ANSWER Q47
- Step: mandatory
- Value: none
- Limit: none
- Duration: none
- Hardware: always
- Arnaud:
```
- Its text, tick, values and limits are unchanged.
- Its `Arnaud:` line was empty and stays empty.
- The quote on the `Why` line is copied word for word from Arnaud's sentence on Q47.

### Order of list L1 from R29 to R38
The sheet and the generated `sidewinder.json` give the same order: R29, R33, **R34**, R30, R31, R32, R35, R36, R38. R37 is elsewhere in the list, as on main.

### Sheet check
Command: `python3 -I -B tools/content/sheet.py check docs/content/sidewinder.md`. Exit code 0. The output has only `info` lines and no failure:
```
docs/content/sidewinder.md:35: info: check 12 [M1]: found in claims of sidewinder: source_id kiss-manual-r5, locator Page 24 (PDF page 24), 'POSITIVE / NEGATIVE TESTING:'
docs/content/sidewinder.md:41: info: check 12 [M2]: ... Page 24 ...
docs/content/sidewinder.md:47: info: check 12 [M3]: ... Page 65 ...
docs/content/sidewinder.md:53: info: check 12 [M4]: ... Page 67 ...
docs/content/sidewinder.md:59: info: check 12 [M5]: ... Cover, PDF page 1 ...
docs/content/sidewinder.md:65: info: check 12 [M6]: ... Page 27 ...
docs/content/sidewinder.md:71: info: check 12 [M7]: ... Page 33 ...
docs/content/sidewinder.md:77: info: check 12 [M8]: ... Page 27 ...
docs/content/sidewinder.md:83: info: check 12 [M9]: ... Page 24 ...
docs/content/sidewinder.md:89: info: check 12 [M10]: ... Page 68 ...
docs/content/sidewinder.md:1097: info: check 17 [Q9]: a sentence that this answered question quotes is not in REQUIREMENTS.md; the quote is kept as the record of what he was asked
```

### Other commands
- **Reading copy:** `python3 -I -B tools/content/sheet.py view docs/content/sidewinder.md docs/step-7/views/sidewinder.view.md` printed "written", exit 0. Its diff is one table line: R34 leaves its place after R32 and comes after R33, marked "place moved", with the new sentence on its "why".
- **Content tool tests**, run as `tools/check.sh` runs them: `python3 -I -B -m unittest discover -s tools/content/tests` gave "Ran 441 tests", "OK", exit 0. The tests write their own temporary files under `/tmp/tmp*`; I did not choose those paths.
- **Generator:** I ran `python3 -I -B tools/content/generate.py folder` on this sheet and on main's sheets at 073558d, taken with `git archive`. Each run went into its own folder in the scratch folder and exited 0.
  - `app-texts.json` and `cell-types.json` are byte-identical in both runs.
  - The `diff` of `gen-main/sidewinder.json` and `gen/sidewinder.json` is one hunk of 10 lines and nothing else: the object `"id": "sidewinder.R34"` with its text, `"tick": "mandatory"`, `"values": []` and `"hardware": "always"` is added after R33 (line 645) and removed from its old place after R32 (line 670). Nothing else differs.

### Where I was unsure of the format, and the line of FORMAT.md I followed
1. **Whether R34 gets a `Questions: Q47` line.** I added none. FORMAT.md, line 693, says: "`Questions: Q3, Q7` lists the questions about the row that no `? (Qn)` of the row shows ... Every block with an `Arnaud:` line may have this key." It is a "may", not a "must". R33 follows the same pattern: it is moved by Q36 and merged by Q20, and has no `Questions` line. Q47 already names R34 in its `About` and is answered. The rest of the sheet is mixed, though: R6 lists Q8 and R7 lists Q5, which are also answered. If the main session prefers the line, it is one line, `- Questions: Q47`, before `- Arnaud:`.
2. **Where the `Place` line goes, and which origins it gets.** I put `Place: moved` with `Origin: ANSWER Q47` after the `Why` line, as in R33 and as the table (line 1152) and check 34 (`moved-origin`) require. I followed line 477: "When it is not, it says so with `Place: moved` and the origin of the move". On the `Why` line I added `Origin: ANSWER Q47` beside the existing ones and before `PROPOSED`, as R33 cites ANSWER Q36 on both its `Why` and its `Place`. The `PROPOSED` origin stays because it belongs to the reworded text, which is still a proposal.
3. **List L1 and the head of the sheet.** Line 209 says the list's `Arnaud:` line "is emptied when a row of the list is added, removed or moved". It was already empty, so I changed nothing. `Last numbers` already says Q47 and no identifier was added, so the head is unchanged.
4. **Side effect of the move.** The KISS note R32 ("This pre‐dive check should be done after your unit has been assembled, …") was the line just before R34. It now comes after R34 and before R35. This follows from Arnaud's instruction; I mention it so the main session sees it.

I removed the copy of main's sheets from the scratch folder. The generated folders `gen` and `gen-main` remain in /tmp/claude-1000/s/999080772659/scratchpad/sw4-draft.

### Questions for Arnaud
none
