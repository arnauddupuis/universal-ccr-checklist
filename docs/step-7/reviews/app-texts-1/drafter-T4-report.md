# Texts wave, drafter T4: report

Saved by the main session on 2026-12-24 from the result of the run wf_cf57fea1-b1b, whole. Branch texts-fragments-T4, last commit 35a44f3, 80 blocks.

## Texts to look at

- TX337 cellSolidStateNotSupported: it states a diving fact, which model officially supports solid state sensors. Its source is REQUIREMENTS.md line 138, with a lower-case 'the' after the colon. It keeps the words 'on our list' from REQUIREMENTS.md, and a diver has no way to know which list is meant.
- TX269 cellKindSolidState: map section 4 lists 'Solid state sensor' as copied word for word from REQUIREMENTS.md. The only exact match is the start of 'Solid state sensors can last many years.', which does not give this label, so I marked it PROPOSED with line 138 as the sentence that asks for it.
- TX312 cellDateErrorMonth: the text holds the numbers '01 to 12'. They are calendar numbers, not a diving value.
- TX320 cellRecordedBefore: a plural text whose =1 form holds the digit 1. It is a count of recorded checklists, not a diving value.
- TX306 cellDateHint: the @key description says it is 'the label and hint' of a date field. In the code it is the line under the heading and the second part of what a screen reader reads; the label and hint inside the field are cellDateFieldLabel (TX307). The description and the code disagree; the English text itself is fine.
- TX298 cellPositionLine / TX299 cellPositionLabel: correcting a cell offers a choice of position (decision D40 (f)), while REQUIREMENTS.md line 133 says 'A cell does not change position'. The texts are not wrong. This only notes the link for the domain-checker.

---

Fragment 07 is written: 80 blocks, TX258 to TX337, one per key in the order of plan.json. The checker shows only the numbering failure you allowed, and my comparison script finds 0 differences with app_en.arb. Nothing is left open for Arnaud.

FRAGMENT
- File: /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_cf57fea1-b1b-4/docs/step-7/reviews/app-texts-1/fragments/07-cells.md
- 80 blocks, first TX258 (cellChange), last TX337 (cellSolidStateNotSupported). The file holds only the "### Text TX<n>" blocks.
- A script copied each Text from lib/l10n/app_en.arb; the plural text of TX320 is copied whole. No text holds a double quote.
- Every block ends with an empty "- Arnaud:" line. I wrote no Questions or History line.

WHAT THE CHECKER PRINTED
I copied docs/content to my scratch folder and inserted "## Interface texts" with my blocks just before "## Questions for Arnaud" in the copy of app-texts.md. I ran `python3 -I -B tools/content/sheet.py check <scratch>/content/app-texts.md` from the worktree root. Exit code 1. It printed:
- six "info: check 17" lines on Q2, Q3, Q4, Q11, Q14 and Q24. These are answered questions already in the sheet ("a sentence that this answered question quotes is not in REQUIREMENTS.md; the quote is kept as the record of what he was asked"). They are not failures and none comes from my blocks.
- one failure, the allowed one: "app-texts.md:6: check 7.not-every-number [# Content sheet: Application texts]: TX: the numbers used and removed are [1, ..., 19, 258, ..., 337], not every number from 1 to 19". This is the hole left by the other drafters' numbers plus the unchanged "Last numbers: TX19" line.
- Nothing else: every REQ origin was found in REQUIREMENTS.md, "ANSWER GENERAL R9" resolved, the messages parsed as ICU, and every placeholder line matched.
- `sheet.py view` on the scratch sheet also ran ("written", exit 0); in it the plural of TX320 shows one form per line.

COMPARISON SCRIPT
For each block, the script checks the TX number and key against plan.json, the Text against the ARB text, and the Placeholder names against the arguments read from the ARB message. Output: "blocks 80 differences 0", exit 0.

ORIGINS
- PROPOSED: 79 blocks.
- REQ: 26 blocks carry at least one (41 REQ lines). Each sentence is a whole sentence from one line of REQUIREMENTS.md: lines 39, 123, 132, 135, 138, 139, 145, 147, 151 and 179. I checked the line numbers named in the @key descriptions against the current file and they are correct.
- His own words: 1 block. TX337 has "ANSWER GENERAL R9" (questions-for-arnaud.md, R9: "a) yes. b) a warning.").
- One block has no PROPOSED: TX306 cellDateHint, "YYYY-MM-DD", whose only origin is REQ "**Dates:** YYYY-MM-DD.".
- Decisions of the main session that the descriptions cite (D40, D44, D45, D56, D117) are not written as origins; those texts are PROPOSED.

SHOWN LINES
Every Shown line starts with "Cells:". It names, from the code, the screen, the condition and the other screens where the text also appears (Units: the screen of a unit; Home: the card of a unit, for TX337). Other texts are named by key, never quoted (D19). I read these files: lib/ui/cells/cell_screen.dart, cell_form_screen.dart, change_cell_screen.dart, remove_cell_screen.dart, cell_parts.dart, their view models, lib/ui/units/unit_screen.dart, lib/ui/units/units_parts.dart, lib/widgets/cell_age/unit_cell_notices.dart and unit_positions.dart, and lib/rules/cell_age.dart.

KEYS I COULD NOT PLACE IN THE CODE
None. Every key has at least one use in lib/ outside lib/l10n. TX281 cellDatesUntil and TX282 cellDatesEveryDay are only shown for an age limit on the low side; the description of TX281 says that no shipped file has one.

TEXTS TO LOOK AT
- TX337 cellSolidStateNotSupported: it states a diving fact, sourced from REQUIREMENTS.md line 138, and keeps the words "on our list", which a diver cannot place.
- TX269 cellKindSolidState: map section 4 called it a word-for-word text; the only exact match is the start of the line 151 sentence "Solid state sensors can last many years.", which does not give this label, so I wrote PROPOSED with line 138.
- TX312 cellDateErrorMonth: holds the numbers 01 and 12 (calendar, not domain).
- TX320 cellRecordedBefore: its =1 form holds the digit 1 (a count of checklists).
- TX306 cellDateHint: its @description says "label and hint", but the code uses it as the line under the heading and in the spoken label; the English and the code agree.
- TX298 and TX299: the correction of a position (D40 (f)) beside REQUIREMENTS.md line 133, "A cell does not change position". The texts are not wrong; this is a pointer for the domain-checker.

WHAT I COULD NOT SOURCE
Nothing in the texts: I changed no wording. The PROPOSED texts that carry no REQ or answer are interface words, titles, buttons, date errors and the lines of the age-limit dates; no sentence of REQUIREMENTS.md or answer of his asks for their words.

COMMITS
35a44f3 on branch texts-fragments-T4: "Texts wave T4: fragment 07 (cells), 80 blocks TX258 to TX337, texts copied by script from app_en.arb". Nothing was merged or pushed. I deleted the scratch folder.

git status --short: empty.

QUESTIONS FOR ARNAUD
None.
