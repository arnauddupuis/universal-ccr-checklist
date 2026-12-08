# Domain check of commit 894d549 (W11 / F25)

**Verdict: merge.** Nothing is wrong in the commit. There are two "Should be corrected" items, both in tool or format text, not in REQUIREMENTS.md.

## What I checked
- Worktree /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_deebfbc5-7af-1. `git rev-parse --short HEAD` gives 894d549. `git status --short` is empty.
- The change is `GIT_OPTIONAL_LOCKS=0 git diff 93665ae 894d549`. It touches 7 files.
- Sources I read:
  - REQUIREMENTS.md, the lines of interest: 37, 86-104, 123-127, 141-151, 205-221.
  - docs/step-7/questions-for-arnaud.md: F2 (l.96), F25 (l.100), W9 (l.187-195), W11 (l.206-208).
  - docs/step-7/chat-2026-12-07-sidewinder.md, "The third and the fourth exchange" (l.82-123).
  - docs/content/sidewinder.md: M6, M7, R20/V14 (l.507-527), Q17 (l.1154-1159), Q46 (l.1376-1383).
  - All 8 files of docs/step-1/templates/*.md and docs/step-5/research/sidewinder/kiss-predive-checklist.md.
- Items checked: 4 points of the task, 20 sentences of REQUIREMENTS.md and 33 printed forms.
- My scratch folder /tmp/claude-1000/s/999080772659/scratchpad/w11-check was used and then deleted.

## 1. REQUIREMENTS.md

All four checks below were done by a Python script on `git show 93665ae:REQUIREMENTS.md` and on the current file.

| Item | Status | Evidence |
|---|---|---|
| One line changed, same number of lines | confirmed | Changed lines: [127]. `wc -l` gives 257 before and 257 after. |
| The inserted sentence is byte for byte the W11 sentence | confirmed | The one backtick span of the `**W11.` line equals the inserted text. It also equals the `> ` quote in the chat record (l.112). It holds no non-ASCII character. It occurs once in the file. |
| It stands right after the FX CCR sentence | confirmed | The text before it ends with "a value exactly on the tolerance is inside it." followed by one space. The text after it starts with " A general formula editor is not wanted". |
| The rest of the line is unchanged | confirmed | Line 127 with " " + the sentence removed equals old line 127. |
| Arnaud said yes to it | confirmed | questions-for-arnaud.md l.208: `- Arnaud: "yes" (chat, 2026-12-07)`. Chat l.116: "yes". F25 l.102 and chat l.104: "Rule a". |

**Can it be misread?** Its subject is general ("A printed limit"), and it names neither the FX CCR tables nor tolerances. But it sits in section "Linearity worksheet", inside the paragraph on calculations, between two FX CCR or calculation sentences. The general printed-limit sentences are elsewhere: l.88 ("Printed limits that are not about cells") and l.143. A reader could take it as scoped to calculation tables. This is a remark, not an error: Arnaud was told this exact place (W11: "added right after the sentence on the FX CCR tables") and said yes. "Tolerances only" is unlikely, because the sentence names no tolerance form, and "+/-" in particular is absent.

**The sentences of REQUIREMENTS.md that state a limit with its edge, or that a printed limit could meet** (P = printed limit, O = Arnaud's own level or default, not printed):

| Line | Sentence | Kind | Against the rule |
|---|---|---|---|
| 88 | "a value outside a range printed by a checklist is a warning also for battery voltages, intermediate pressures and PO2" | P, general | agrees: the rule tells what "outside" means |
| 91 | "60 seconds for the negative check, as a maximum" | O, a default | not concerned |
| 102 | "the Symbios "GF O2 Sensor" cell with its ">2.6v"" | P | agrees: exactly 2.6 V is outside |
| 104 | "Symbios sensor battery it is 2.6 V (checklist), not 2.5 V" | P, choice of number | agrees: it states no edge |
| 103 | "the higher of the low ends and the lower of the high ends" | rule on conflicting sources | Not contradicted. Not answered either: two sources with the same number but a different edge (">" in one, "min" in the other) are not covered. See Questions. |
| 124 | "below 75% is a critical warning" | O | not concerned |
| 127 | "a value exactly on the tolerance is inside it" (FX "+/- 2 mV, +/- 0.05") | P | Agrees. The rule does not name "+/-", so this sentence alone decides the edge of the FX tolerances. No contradiction. |
| 143 | "the FX CCR checklist prints 8.5 to 13 mV in air ... A value outside the range printed by a checklist is a warning." | P | Agrees through "x to y". The form itself prints "8.5 - 13" (fx-ccr.md l.80), a dash, which the rule does not name literally. |
| 148 | "below 10 mV is an info, below 9.5 mV is a warning and below 9 mV is a critical warning" | O, cell type | not a printed limit, so the rule does not apply; "below" already excludes 9 itself |
| 148 | KISS "safe to dive if the millivolt reading is between 9 and 13" | P, manual | agrees: 9 and 13 are inside |
| 148 | "Analytical Industries 8.5 to 14 mV, Dive Rite 8 to 14 mV" | P, makers' ranges | agrees ("x to y") |
| 149 / 150 | "below 35 mV" / "below 75%" | O | not concerned |
| 151 | "a millivolt range printed by the model's checklist or manual does" | P, general | agrees |
| 207 | "9 to 13 mV in air, 35 to 60 mV in oxygen ... A reading above 13 mV in air is a critical warning ... above 60 mV in oxygen is a warning ... A reading of exactly 13 mV or exactly 60 mV raises nothing." | P | Agrees. Manual M6 says "between 9 and 13", so 13 is inside. Manual M7 says "35‐ 60 mV" (U+2010 hyphen, a form the rule does not name literally); line 207 rewords it "35 to 60" and decides exactly 60 explicitly. Q46: "No (greater than these values)". |
| 210 | "3 minimum for a mCCR, 4 minimum for a hCCR" | a count of sensors, taken from a website | not a value judged; "minimum" is spelled out where the rule says "min" |
| 211 | ">1.25V/3.30V" and "INT > 1.4V or 3.4V" give 1.4 V and 3.4 V | P | Agrees: exactly 1.4 V or 3.4 V is now outside, a warning. The line states no edge. |
| 216 | "within 9.5 ± 0.5 bar ... "It is prohibited to dive the unit" otherwise" | P, iQsub manual | Not contradicted. "±" and "within" are not covered by the new rule, and the FX sentence of l.127 covers the tables only. |
| 218 | "The checklist prints "1 minute min"" | P, duration | agrees ("min"); the 3 minutes are Arnaud's |
| Sidewinder battery | "(>1.25V)"; Q17 "Yes a warning (orange)"; sheet V14 "warning when at or below 1.25 V" | P | agrees: ">" leaves 1.25 outside |

None of these sentences contradicts the rule.

## 2. Every printed form of a limit in the transcriptions

| # | Form | Example (file:line) | Does W11 tell how to read it? |
|---|---|---|---|
| 1 | ">" | "(>1.25V)" sidewinder.md:44; "EXT Voltage > 6.5V" revo-v04.md:83; "PPO2 > 0.7" revo-v04.md:559 | yes |
| 2 | ">" glued to a duration | "RCT>0:45" revo-v04.md:581 | ">" yes; whether a time is a "limit" is not said |
| 3 | ">" with alternatives joined by "/" | "(>1.25V/3.30V, >6.5V**)" revo-v04.md:267 | the edge yes; which number goes with which battery, no |
| 4 | "> x or y" | "INT > 1.4V or 3.4V on SAFT" revo-web.md:50 | the edge yes; "or", no |
| 5 | ">" inside a table cell | ">2.6v" symbios-cm.md:118 | yes |
| 6 | "<" | "youngest sensor is < 7 months old?" revo-v04.md:93; "Youngest < 7 months?" revo-web.md:56 | yes ("<"), on an age |
| 7 | "min" after a number | "(min 7.6V)" o2ptima-cm.md:84 | yes |
| 8 | "min" with no number | "(min depends on type of battery used)" o2ptima-cm.md:85 | no number to read |
| 9 | "N unit min" on a duration | "(1 minute min)" fx-ccr.md:142; "(30 seconds min)" fx-ccr.md:159 | "min" is named; whether it covers durations is not said |
| 10 | "(minimum)" spelled out | "one minute (minimum)" fx-ccr.md:143 | not literally ("min" only) |
| 11 | "for a minimum of" | "for a minimum of 30 seconds" o2ptima-cm.md:300 | not literally |
| 12 | "min" meaning minutes | "Pre-breath 5 min" revo-v04.md:582; "Overpressure test 1 min" revo-web.md:275; "4 mins" symbios-cm.md:673 | Not covered. The word "min" here is a unit, and "min" in the rule could be misapplied to it. |
| 13 | "max" | "Inflate wing to max" revo-v04.md:322 | not a numeric limit |
| 14 | "between x and y" | "Readings should be between 10 and 14 mV" o2ptima-cm.md:69; "between 50 and 62 mV" o2ptima-cm.md:202 | yes |
| 15 | "x to y" | "9.0 to 10.0 bar" jj-ccr.md:114 | yes |
| 16 | "x - y" (hyphen) | "8.5 - 13" fx-ccr.md:80; "3-4 times" revo-v04.md:193 | not literally (only "x to y") |
| 17 | "x – y" (en dash) | "7.0 – 7.5 bar" jj-ccr.md:115; "PPO2 0.21 – 0.22 ?" revo-v04.md:337 | not literally |
| 18 | "x‐ y" (U+2010), in the manual | "35‐ 60 mV" sidewinder sheet M7 | not literally; decided for 60 by REQUIREMENTS l.207 |
| 19 | "x-y" on a duration | "2-3 minutes" jj-ccr.md:241 | not literally; durations not said |
| 20 | "at least x-y" | "breathe for at least 2-3 minutes" jj-ccr.md:355 | no |
| 21 | "at least" | "for at least 5 minutes" kiss-predive-checklist.md:327 | no |
| 22 | "+/-" relative to another value | "(should be +/- 2mV of expected values above)", "+/- 0.05" fx-ccr.md:81-82 | no; the edge is decided by l.127 (the FX tables) |
| 23 | "±" | "9.5 ± 0.5 bar" (iQsub manual, REQUIREMENTS l.216; not in a transcription) | no |
| 24 | "should hold x/y" | "(should hold .18/.19)" sidewinder.md:134 | no |
| 25 | "maintain above x" | "Check that cells maintain above 1.00" sidewinder.md:154 | no ("above" is not named) |
| 26 | "If less than x" | "If less than 3.9v (~62%), change/recharge" fx-ccr.md:210 | no ("less than" is words, not "<") |
| 27 | "~x" | "Recent IP check (~7 bar)" symbios-cm.md:58; "(~62%)" fx-ccr.md:210 | no |
| 28 | "within" | "within the first 6 metres of descending" jj-ccr.md:368 | no (an in-water reminder) |
| 29 | "about x" | "Start negative test for about 5 minutes" revo-web.md:300 | no |
| 30 | bare number | "SP 0.5" symbios-cm.md:672; "0.19" revo-v04.md:227; "3 X" revo-v04.md:237; "(5 minutes)" fx-ccr.md:244; "10 seconds" revo-v04.md:84 | no |
| 31 | a state, no number | "it maintains full vacuum pressure" kiss-predive-checklist.md:254; "the cylinder is full" kiss:285 | no |
| 32 | colour words | "Yellow- battery must be be changed/charged. Red- ... immediately." fx-ccr.md:211 | no |
| 33 | page-script bounds, not printed text | `min=8.0;max=12.9`, shown as "8.0 to 12.9" revo-web.md:35, 337 | Not said whether a script bound is a "printed limit". The transcriber's rendering is "x to y". |

## 3. The reading

| Item | Status | Evidence |
|---|---|---|
| The quote is found character for character at its line | confirmed | By script: the quote of LIN-22 is in line [127] only. |
| The row says what its quote says, no more | confirmed | `text` == `quotes[0]`, exactly the W11 sentence. |
| Its number follows the last of its family | confirmed | LIN numbers run 1..22. LIN-22 is placed after LIN-21, before CELL-01. No LIN is withdrawn, and grep finds LIN-22 only in the 3 generated or reading files. |
| Its milestone is not in gates-done | confirmed | tools/gates-done.txt holds M0, M2, M3. The coverage file lists LIN-22 under MC (the MC count goes from 83 to 84). |
| No older row changed | confirmed | By script on the old and new JSON: 368 rows identical, `withdrawn` and `not_requirements` equal. Only `requirements_sha256` changed, to bb2cdd39…, which equals `sha256sum REQUIREMENTS.md`. |
| The family | confirmed | LIN is the family of section "Linearity worksheet", where l.127 sits, as for LIN-20 and LIN-21. |

`python3 -I -B tools/requirements-reading/reading.py check docs/step-7/requirements-reading.json` gives "369 rows {'same': 202, 'reworded': 4, 'corrected': 12, 'changed': 3, 'new': 148}, 0 withdrawn, 4 pieces declared not requirements / result: OK", exit 0.

## 4. FORMAT.md and checklist-format.md

| Item | Status | Evidence |
|---|---|---|
| FORMAT.md hunks | confirmed | Only two hunks: +l.77 (a new paragraph) and l.572-573. |
| checklist-format.md hunks | confirmed | Only two hunks: l.385 and l.793. |
| The quote of line 37 | confirmed | "the Imperial setting only changes depths to feet and weights to pounds (lb)" is a substring of REQUIREMENTS.md l.37 (by script). No quote of the old wording is left in either file. |
| "his yes to W9 (a) ... on 2026-12-07" | confirmed | questions-for-arnaud.md l.195: `"W9. Yes to the 3 of them." "W9 a. Yes" (chat, 2026-12-07)`. |
| F2 decided by F25 and by the sentence of line 127 | confirmed | Chat l.122 reads "Rule a" as the rule of F2 (the main session's reading, recorded as such). The quoted sentence is a substring of FORMAT.md, and it is at REQUIREMENTS l.127. |
| "a limit that waited for F2 is written by reading its printed words as they are written" | Confirmed as a paraphrase. It says slightly more than the rule: see "Should be corrected" 1. | |

Sheet checks, `python3 -I -B tools/content/sheet.py check <sheet>`:
- docs/content/app-texts.md: exit 0. 5 info lines, all "check 17" (Q2, Q3, Q4, Q11, Q14).
- docs/content/cell-types.md: exit 0. No output.
- docs/content/sidewinder.md: exit 0. 11 info lines: check 12 for M1-M10, and check 17 for Q9.
- No line names F2 or F25 (grep count 0 in each output).
- I did not compare with the output before the commit, because I had no read-only way to run the checker on 93665ae.

## Must be corrected
None.

## Should be corrected
1. FORMAT.md l.77 says that "a limit that waited for F2 is written by reading its printed words as they are written". The sentence of l.127 names only ">", "<", "between", "min", "max" and "x to y". The other forms in the table above (rows 10-12, 16-33, among them "should hold .18/.19", "above 1.00", "at least", "If less than", "x - y", "+/-") are not decided by it. As written, l.77 could lead a sheet author to read those forms by guesswork. It should say that only the named forms are decided.
2. FORMAT.md is not consistent with itself and with the tool, on which origin to write:
   - The general bullet of FORMAT.md (l.~72) says such a row gets the origin `ANSWER GENERAL F2`.
   - The new l.77 says `ANSWER GENERAL F25` or the `REQ` quote.
   - The info line of check 36 in tools/content/sheet.py (l.2193-2194) says `ANSWER GENERAL {w}`, that is F2.
   - All of them pass the checker. This is a tool or format choice, not a domain error.

## Remarks
- The place of the sentence (section "Linearity worksheet") may lead a reader to scope it to calculation tables. Arnaud accepted this place. The reading row is also in the LIN family. A cross-reference from l.88 or l.143 would need his yes.
- F25 option a) says "outside", where W11 says "outside the limit". W11 is the later sentence and is the one he said yes to.
- "min" means minutes in several forms ("5 min", "1 min", "4 mins"). Applying the rule's "min" there would be a misreading.
- The documenter's report matched everything I checked: the counts, the hashes and the absence of any change to older rows.

## Not checked
- tools/check.sh and tools/gate.py: not run, as the task asked.
- The sheet checker on 93665ae: not run, see above.
- The application code and tests: no test names LIN-22, as the documenter says.
- The scans themselves: the transcriptions were taken as given.

## Questions for Arnaud
1. When two sources print the same number with a different edge (">x" in one, "min x" in the other), which one does the conservative rule of l.103 pick? No case of this is found today, so this is for later.
2. The printed forms that the sentence of l.127 does not cover: rows 9-12 and 16-33 of the table above. The list is for the main session to batch; I propose no reading of them.

**Verdict: merge.**
