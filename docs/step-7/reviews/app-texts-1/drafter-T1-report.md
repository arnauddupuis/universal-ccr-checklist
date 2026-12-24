# Texts wave, drafter T1: report

Saved by the main session on 2026-12-24 from the result of the run wf_cf57fea1-b1b, whole. Branch texts-fragments-T1, last commit 3dbb7d6, 63 blocks.

## Texts to look at

- TX45 runStartRefusedCells: under D61 (a), a start is refused unless every cell position holds exactly one cell on the checklist's date. REQUIREMENTS.md line 170 says that for a past-dated checklist with no cell recorded, "the value is recorded and the cells are created on demand". These two disagree on a past date.
- TX22 dataFailureText: its own @description says "Nothing was deleted." is not true of everything. Before the screen shows, seeding may already have deleted a number of cells or a hardware option of a shipped model that no unit uses.
- TX48 runStartCellOther: the code shows it under a start button. But the runs repository gives this case only when values of the checklist already point to a cell, and a new start has none. So it is probably never seen there.
- TX82 aboutApplicationLicence: it carries a number ("2.0") and an invisible no-break space (U+00A0) between "Version" and "2.0". The space is on purpose (see its description), but Arnaud cannot see it.
- TX81 aboutApplicationVersion: nobody asked for an application version line. REQUIREMENTS.md line 223 only covers list versions, which appear only on a list's About tab. The line is a pure proposal.
- TX24 homeEmpty: the text says no checklist is installed, but the code shows it when the application ships no model (the model list is empty).

---

I wrote all 63 blocks for fragments 01, 02 and 03 and committed them. The checker passes on a scratch sheet holding them, and a comparison script finds 0 differences with app_en.arb. Six texts need a look (listed below).

FRAGMENTS (keys, order and numbers as in plan.json)
- docs/step-7/reviews/app-texts-1/fragments/01-start.md: 3 blocks, TX20 to TX22.
- docs/step-7/reviews/app-texts-1/fragments/02-home.md: 45 blocks, TX23 to TX67.
- docs/step-7/reviews/app-texts-1/fragments/03-about.md: 15 blocks, TX68 to TX82.
- Each block has Key, Text, its Origin sub-lines, Shown, one Placeholder line per argument, and an empty "Arnaud:" line.
- A script wrote every Text straight from lib/l10n/app_en.arb. That includes the plural of runStartCellSeveral, the "…" and "·" characters, and the no-break space in aboutApplicationLicence.

CHECKER
- Scratch set-up: a copy of docs/content, with "## Interface texts" holding the three fragments placed before "## Questions for Arnaud". The command was `python3 -I -B tools/content/sheet.py check <scratch>/content/app-texts.md`, run from the worktree root.
- With "Last numbers: TX19 Q27" left as it is, the output was six "info: check 17" lines on the old answered questions Q2, Q3, Q4, Q11, Q14 and Q24. Those come from the existing sheet, not from my blocks.
- The one failure, exit 1, was: `check 7.not-every-number [# Content sheet: Application texts]: TX: the numbers used and removed are [1, ..., 82], not every number from 1 to 19`. It comes only from "Last numbers" not covering the new numbers, which is the allowed case.
- With "Last numbers" set to TX82 Q27 in the scratch copy only, the checker printed nothing but the same info lines, exit 0.
- So all REQ quotes are found and the ANSWER origins resolve: ANSWER Q8 and Q21 on this sheet, and ANSWER GENERAL R10 and U11 in the general list.
- `sheet.py view` also wrote a reading copy without error (exit 0).

COMPARISON SCRIPT
For each block it checks the heading, Key and order against plan.json, the Text against the ARB text, and the Placeholder names against both the "@key" placeholders and the ICU arguments. Result: "blocks 63 differences 0", exit 0.

ORIGINS
- 61 blocks carry PROPOSED. The two without it are TX20 (applicationName) and TX31 (homeTitle): their words are given word for word by REQUIREMENTS.md line 33.
- 24 blocks carry a REQ origin. Each quote is a sentence or clause that asks for the text, from lines 33, 34, 37, 100, 165, 167, 168, 169, 178 and 223.
- 4 blocks carry an origin from Arnaud's words:
  - TX66 homeCellsNotEntered: ANSWER GENERAL R10.
  - TX67 translationNoticeHide: ANSWER Q8 and ANSWER Q21.
  - TX80 aboutApplicationTitle and TX82 aboutApplicationLicence: ANSWER GENERAL U11.
- Decisions of the main session (D43, D48, D53, D61, D65, D86) appear only in the Shown lines, never as origins.

SHOWN LINES
- Every Shown line starts with the screen name of its fragment: Start, Home or About.
- Where a key is drawn on another screen, the line says so and names that screen. Examples: runStartHeader, runStartInProgressHere, runStartInProgressElsewhere, runStartShowCells, runStartNone, runStartReadFailed and runStartPastChecklists appear only on the screen of a unit; aboutOpenHint is on the home screen only.
- Other texts are named by their key, never quoted (D19).

KEYS WHOSE PLACE I COULD NOT FIND: none. Every key has a call site in lib/. One caveat: runStartCellOther (TX48) has a call site but is probably never reached under a start button (see Texts to look at).

TEXTS TO LOOK AT
- TX45 runStartRefusedCells: under D61 (a), a start is refused unless each cell position holds exactly one cell on the date of the checklist. REQUIREMENTS.md line 170 says that for a past-dated checklist with no cell recorded, "the value is recorded and the cells are created on demand". The two disagree for a past date.
- TX22 dataFailureText: its own @description admits "Nothing was deleted." is not true of everything. Before the screen shows, seeding may already have deleted a number of cells or a hardware option of a shipped model that no unit uses.
- TX48 runStartCellOther: the repository's _refusal gives this case only when values of the checklist already point to another cell. A start has no values yet, so its place under a start button is probably never reached.
- TX82 aboutApplicationLicence: it carries a number ("2.0") and an invisible no-break space before it. The space is on purpose, per its description, but Arnaud cannot see it when he reads the sheet.
- TX81 aboutApplicationVersion: an application version line that no sentence or answer asks for. Line 223 is about list versions only, so it is a pure proposal.
- TX24 homeEmpty: the words say "No checklist is installed.", but the code shows it when the application ships no model (the model list is empty).

COULD NOT SOURCE: no domain claim was added from memory. The PROPOSED texts have no source by nature, except the REQ or answer that asks for them where one exists.

COMMITS on branch texts-fragments-T1, from eb1923e:
- 70a9e0e: fragment 01
- 277efb7: fragment 02
- 3dbb7d6: fragment 03

"git status --short" is empty. The scratch folder /home/arnaud/.claude/jobs/1e84495a/tmp/texts-T1 has been deleted.

QUESTIONS FOR ARNAUD: none from my texts. TX45 against line 170 may be one: if the main session thinks so, the question is whether a checklist dated in the past should still be refused when no cell is recorded for that date.
