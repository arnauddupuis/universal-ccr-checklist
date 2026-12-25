# The content round of R18: the report of the content-drafter

2026-12-25. One `content-drafter`, started by the main session with the Agent tool in a new worktree cut from `main` at `a195a9a`; branch `r18-content-round`, one commit, `ebbe557`. The report as the agent gave it.

I added the general rule GR14 (24 h, from his answer to R18) to docs/content/cell-types.md and committed it. The checker passes on all three sheets with exit 0. I did not stop on any point.

**The block as it stands on the sheet** (lines 246 to 250, the last block of "## General rules", just before "## Questions for Arnaud"):

```
### General rule GR14
- What: largest delay that a diver may set, in the settings, for the offer to redo the positive check, whose delay by default is GR3
- Value: 24 h
  - Origin: ANSWER GENERAL R18
- Arnaud:
```

- It has no Kind and no "Default for" line.
- It says nothing about a smallest delay, a step or "off".
- The `Arnaud:` line is empty, like the other blocks.
- Nothing else on the sheet changed: GR3, every other block, level, worksheet part and question are as they were.

**The origin form and where FORMAT.md gives it:**

- Line 124, table of origins: `ANSWER GENERAL F2` is "His answer to a question of docs/step-7/questions-for-arnaud.md".
- Line 77: the label passes when the file has a line starting `**F2.` or `- **F2.**`, and the first `- Arnaud:` line after it holds his answer.
- Line 1046: LABEL is a capital letter and a number. Line 1058: ORIGIN includes `ANSWER GENERAL LABEL`.
- In questions-for-arnaud.md, line 39 starts `**R18.` and line 41 is `- Arnaud: a) Yes (up to 24h). b) Yes (it's his/her responsibility)`.
- Line 441 also starts `- **R18.**` (the "Moved on 2026-12-23" bullet). The checker's `read_general` keeps the first match, so it reads line 39 and his answer.
- I proved the checker really looks at the label. Copies of the sheet named cell-types.md in my scratch folder gave:
  - R18: exit 0.
  - R999: exit 1, "check 17.general [GR14]: R999 is not a question of docs/step-7/questions-for-arnaud.md".
  - R32: exit 1, the same message.
- The rules for the block itself: FORMAT.md lines 804 to 826 ("General rules") and line 1266 (the table of the General rule block). Line 822 says "a delay or a limit of another general rule has no kind".
- The form of a general rule asks for nothing that his words do not give.

**Version and Last numbers:**

- **Last numbers:** `GR13` became `GR14`. FORMAT.md line 187: the head records the last number given of each kind.
- **Version:** left at 1. FORMAT.md line 239 says Version "goes up by one each time the sealed sheet changes", and line 922 says the same. cell-types.md has no "## Validation" part, so it is not sealed. The precedent 97dd0b1 (F19 onto WP2) also left the head's Version at 1 and changed only the WP2 lines.

**What `python3 -I -B tools/content/sheet.py check` prints** (run from the worktree root):

- **docs/content/cell-types.md:** exit 0. One info line: `docs/content/cell-types.md:272: info: check 36 [Q2]: F14 is answered: write its answer in place of "? (Q2)" with the origin "ANSWER GENERAL F14"`. This line was there before my change (at line 266); Q2 waits for the follow-up FU6, as the content round of D118 (e) left it.
- **docs/content/sidewinder.md:** exit 0. 11 info lines: ten "check 12 [M1]" to "[M10]" lines ("found in claims of sidewinder: …") and one `docs/content/sidewinder.md:1101: info: check 17 [Q9]: a sentence that this answered question quotes is not in REQUIREMENTS.md; the quote is kept as the record of what he was asked`.
- **docs/content/app-texts.md:** exit 0. 6 info lines, all "check 17 … a sentence that this answered question quotes is not in REQUIREMENTS.md; the quote is kept as the record of what he was asked", for Q2 (5420), Q3 (5428), Q4 (5434), Q11 (5487), Q14 (5508) and Q24 (5579).
- **Reading copy:** `python3 -I -B tools/content/sheet.py view docs/content/cell-types.md docs/step-7/views/cell-types.view.md` printed "docs/step-7/views/cell-types.view.md: written", exit 0. Its only change is one table row for GR14, and it is in the same commit.

**`git diff --stat a195a9a HEAD`:**

```
 docs/content/cell-types.md           | 8 +++++++-
 docs/step-7/views/cell-types.view.md | 1 +
 2 files changed, 8 insertions(+), 1 deletion(-)
```

**Commit:** ebbe557, one new commit on branch r18-content-round. I added the two files by name and did not amend, merge or push.

**For the next agent:** I ran neither tools/check.sh nor flutter. In the code, the 24 is still the constant `redoOfferLargestHours` in lib/data/settings/redo_offer_setting.dart, and its comment ("until then it is this one constant") is now out of date. Tying the code to cell-types.GR14 is code work, which I did not touch.

**Lines only the main session writes:** none.

**Questions for Arnaud:** none.

**Stopped on a point that needs the main session:** no.
