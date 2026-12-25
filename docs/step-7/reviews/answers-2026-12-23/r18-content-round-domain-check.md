# The content round of R18: the domain check

2026-12-25. One `domain-checker`, started by the main session with the Agent tool, reading the commit `8b47f97` in the implementer's worktree (the diffs `5c66e21..8b47f97` and `a195a9a..ebbe557`). It changed no file. The report as the agent gave it.

Verdict: merge. GR14 and the code say exactly what Arnaud answered: 24 hours as the top limit, 24 included, and "off" is still possible. Whole hours from 1 are called the main session's choice everywhere, never his words. Nothing is invented when GR14 cannot be read.

Sources I opened:

- docs/step-7/questions-for-arnaud.md, line 39 (R18) and line 41: "- Arnaud: a) Yes (up to 24h). b) Yes (it's his/her responsibility)".
- REQUIREMENTS.md, line 169: "...The offer appears after 6 hours by default (or else we might bug the cave divers, who often have a long walk to their dive site), on every checklist that has a positive check."
- docs/step-7/decisions.md, D117 (whole; line 125). Part (b) says: "at most 24 hours (his words), and the offer can be turned off (his words); whole hours from 1 and the default of 6 hours are the main session's choice and the existing general rule, not his words". Part (c) says: "the 24 hours as a general rule".
- docs/step-7/reviews/answers-2026-12-23/check-of-the-readings.md, line 42 (R18 "WIDER THAN ASKED": "Narrow wording: only the top bound, 24 h, and 'off'").
- docs/step-5/plan.md, line 251 (P27) and line 253 (P29).
- docs/content/FORMAT.md, lines 77, 121–126 (the origin `ANSWER GENERAL`).

## What I checked

(a) The sheet, docs/content/cell-types.md:

- **GR14 Value "24 h":** RIGHT. Source: line 41, "up to 24h". The top limit only, read as included ("up to").
- **GR14 What** ("largest delay that a diver may set, in the settings, for the offer to redo the positive check, whose delay by default is GR3"): RIGHT, not wider.
  - "largest delay that a diver may set" is the wording of question (a) (line 39).
  - "in the settings" is the premise of the question ("the plan makes that delay a setting"; P27, plan line 251).
  - "whose delay by default is GR3" points to GR3 (6 h, sheet lines 173–178), which quotes REQUIREMENTS.md line 169 word for word.
  - It says nothing about a smallest delay, a step, or "off". It reads consistently beside GR3: 6 h is a default and 24 h is the top.
- **GR14 origin "ANSWER GENERAL R18":** RIGHT. It is the form of FORMAT.md line 124. R18 has a filled `Arnaud:` line (line 41), and `sheet.py check` accepts it.
- **Nothing else changed:** RIGHT. The diff a195a9a..ebbe557 is only the head line "Last numbers: … GR13 → GR14" and the new 6-line block. GR3, every other block, level, part and question, and every `Arnaud:` line are byte for byte the same. No block carries an ok of Arnaud. The sheet is not sealed (no Validation part, no docs/content/VALIDATIONS.md), so it is a draft. GR14's `Arnaud:` line is empty, waiting for his ok.
- **Reading copy docs/step-7/views/cell-types.view.md:** RIGHT. It has a GR14 row with "24 h". I regenerated the view into scratch: identical (diff exit 0).

(b) The shipped file, assets/checklists/cell-types.json (generated, not committed; the file the authors' last whole check wrote, 03:14):

- **cell-types.GR14:** RIGHT. `value {"number":"24","unit":"h"}`, `sources [{"kind":"arnaud","reference":"GENERAL R18"}]`, and the "what" equals the sheet word for word.
- **cell-types.GR3:** UNCHANGED. It is equal, field for field, to GR3 in main's assets/checklists/cell-types.json. So are GR1, GR2 and GR4–GR13, cellTypes and levels. The only rule added is GR14.
- **One caveat:** main's generated file dates from Dec 6, so `worksheetDefinitions` differs (most likely the earlier F19 round of D118 (e), not this round). I could not compare against a fresh main generator run, because I generate nothing.

(c) The code:

- **The reader, lib/rules/redo_offer.dart lines 151–180 (`readRedoOfferLargestHours`):** RIGHT. It reads GR14, is usable only as a whole number ≥ 1 with the unit "h", converts no unit, and gives "not usable" when the rule is absent, undecided or of another form. It has no default. With the shipped file it gives 24.
- **The range of hours, lib/data/settings/redo_offer_setting.dart:** RIGHT. `upTo` lists `h = 1; h <= largestHours` (lines 150–154), so 1..24 with 24 INCLUDED. `ofHours` refuses `hours > largestHours` (lines 142–145). `fromStorageWord` and `within` give "nothing set" above the limit, or for any number when the limit is null (lines 57–85).
- **Off:** RIGHT. `RedoOfferOff` is accepted before any limit test (line 61), and `within` leaves it unchanged. The settings screen always lists off (settings_screen.dart, `[NotSet, ...model.redoOfferHours, Off]`).
- **Where the limit is applied, database_runs_repository.dart:** RIGHT. It reads GR14 from the cell types file as it applies now (`_largestRedoHours`, null on any failure), passes it to the reader and bounds again with `.within(largestRedoHours)`. phone_settings_view_model.dart and settings_screen.dart read the same rule.
- **When GR14 cannot be read:** RIGHT, no number is invented. No hours are listed and a kept number is not applied, so the run uses GR3 from its own frozen file (6 h, REQUIREMENTS.md line 169). Off still works.
- **The write path:** `setRedoOfferSetting` does not bound the value itself. It can only receive entries of the bounded list, and every read is bounded twice. This is not a domain fault.

(d) Comments, test names and ARB descriptions:

- **redo_offer.dart lines 15–37, 52–57, 136–150, 227–243:** RIGHT. The quote of line 169 is exact. The P29 quote is exact (plan line 253). "Yes (up to 24h)" is an exact substring of line 41. "whole hours: decision D117 (b)" is right.
- **redo_offer_setting.dart lines 15–46:** RIGHT. The R18 question and answer quotes are exact. The P27 quote is exact (part of plan line 251). The smallest delay and the whole-hour step are explicitly "a CHOICE OF THE MAIN SESSION (decision D117 (b), T1), not Arnaud's words", and the readings check of line 42 is quoted rightly.
- **Other comments (settings_repository.dart, run_view.dart, application_data.dart, start_up.dart, phone_settings_view_model.dart, settings_screen.dart lines 994–1002):** RIGHT. settings_screen.dart says "the smallest delay and the whole hours are a choice of the main session; the largest is on the sheet, from his answer". No comment gives whole hours to him.
- **Test names and labels:** RIGHT. `_r18` in phone_settings_test.dart line 58, settings_phone_sections_test.dart line 67 and runs_repository_redo_setting_test.dart line 59, and the group in redo_offer_test.dart, all quote line 41 exactly, either in full or as the fragment "Yes (up to 24h)". phone_settings_test.dart line 218: "from the smallest, 1 hour (a choice of the main session, decision D117 (b))". Invented numbers are labelled "TEST FIXTURE, INVENTED": fixtureLargest = 3; 11 and 11.0; a run delay of 3 h.
- **The five ARB files, keys settingsRedo* and redoHours*:** unchanged in this round (empty diff for lib/l10n and docs/content/app-texts.md). Nothing in them became false.
  - No description names the removed constant: grep for `redoOfferLargestHours` in lib, docs/content and lib/l10n finds only a test that asserts its absence.
  - @settingsRedoLabel says "each whole hour from 1 to 24 … The largest delay, 24 hours, is his; the smallest one, 1 hour, and the whole hours are a choice of the main session (decision D117 (b)), not his words". This is still true with the shipped GR14.
  - Origins on app-texts.md TX blocks (lines 1076–1083, 1101–1106): `ANSWER GENERAL R18`, unchanged.

(e) The tie test, test/rules/shipped_levels_test.dart (+917–990): RIGHT, it ties as it claims.

- It asserts that line 39 starts with "**R18. …" and contains question (a).
- It matches line 41 with `^- Arnaud: a\) Yes \(up to (?<n>\d+)(?<unit>h)\)\. b\) Yes`, which the real line satisfies.
- It matches the whole GR14 block of the sheet, What and origin included.
- It requires the same number and unit on both sides.
- It requires the shipped rule to equal Known(NumberRuleValue(n, h)), with source arnaud "GENERAL R18".
- It requires the reader to give that same int.
- Neither regex holds a number of its own, and this is asserted.
- GR14 is added to `claimedRules`, so the "claimed by exactly one group" test covers it.
- Note: the test is tied to the line numbers 39 and 41. If the questions file moves, the test fails; it does not pass wrongly.

(f) Anything else a diver reads or is judged by: NONE. No ARB or app-texts change. No change to the checklist sheets. No change to GR3 or any other level. The only change to a value a diver is judged by is the bound of the setting: 24 before, from a constant; 24 now, from GR14. I looked at the whole diff stat and every lib/ and test/ diff listed in it.

## Script

- `python3 -I -B tools/content/sheet.py check docs/content/cell-types.md` printed one line, exit 0: `docs/content/cell-types.md:272: info: check 36 [Q2]: F14 is answered: write its answer in place of "? (Q2)" with the origin "ANSWER GENERAL F14"`. The same info line comes on main (at line 266), so it does not come from this round.
- `sheet.py view` into scratch gave output identical to the committed view.

## Not checked

- The code mechanics beyond the values (that is another agent's review).
- Whether the tests pass: I ran no flutter and no tools/check.sh.
- A fresh generation of main's JSON.

Wrong or wider than the source: none.

Not sourced: none. The smallest delay of 1 h and the whole-hour step are not from a source, but they are recorded everywhere as the main session's choice (D117 (b)), as required.

Questions for Arnaud: none.

Verdict: merge.
