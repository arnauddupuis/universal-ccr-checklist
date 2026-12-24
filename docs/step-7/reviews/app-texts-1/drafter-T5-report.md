# Texts wave, drafter T5: report

Saved by the main session on 2026-12-24 from the result of the run wf_cf57fea1-b1b, whole. Branch texts-fragments-T5, last commit 7b17cf5, 47 blocks.

## Texts to look at

- TX343 ageMonths
- TX344 ageYears
- TX345 cellAgeNearingInstallation
- TX346 cellAgeNearingInstallationNoDate
- TX347 cellAgeNearingNoLimit
- TX348 cellAgeNearingLimitInstallation
- TX352 cellAgeNearingLimitNoLimit
- TX367 cellNotDecidedYet
- TX663 timerAlertChannelDescription
- TX668 timerEndTitle
- TX669 timerEndBody

---

I wrote both fragments with exactly one block per plan.json entry, in the plan's order and numbering. They are committed, the checker shows only the expected numbering failure, and my comparison script finds 0 differences.

FRAGMENTS
- /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_cf57fea1-b1b-5/docs/step-7/reviews/app-texts-1/fragments/08-cell-age-and-warning-lines.md: 31 blocks, TX338 (warningLevelInfo) to TX368 (cellAgeHeader). The Shown lines start with "Cell age lines:".
- /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_cf57fea1-b1b-5/docs/step-7/reviews/app-texts-1/fragments/15-android-notifications.md: 16 blocks, TX654 (reminderChannelName) to TX669 (timerEndBody). The Shown lines start with "Notifications of Android:".
- A script copied every Text from lib/l10n/app_en.arb; none was retyped. The same script checked each REQ quote: it stands in one line of REQUIREMENTS.md and has 15 characters or more.
- Every block has an empty "- Arnaud:" line. There is no Questions line, no History line and no question block.

CHECKER
I copied docs/content into the scratch folder and added "## Interface texts" with my 47 blocks just before "## Questions for Arnaud".
- Command: `python3 -I -B tools/content/sheet.py check <scratch>/content/app-texts.md`, exit 1.
- The only failure is the numbering, from the other drafters' blocks being absent: "app-texts.md:6: check 7.not-every-number [# Content sheet: Application texts]: TX: the numbers used and removed are [1, ..., 19, 338, ..., 368, 654, ..., 669], not every number from 1 to 19".
- The rest of the output was 6 info lines of check 17 on the answered questions Q2, Q3, Q4, Q11, Q14 and Q24, which were already on the sheet. They are not failures.
- ANSWER GENERAL R17 passed the checker.
- `sheet.py view` exited 0, and I read the plurals and origins in that view.

COMPARISON SCRIPT
For each block it compared the Text with the ARB text, and the Placeholder names with both the ICU arguments and the "@key" placeholders. It also checked the order, the TX numbers and the keys against plan.json, and that each block has one empty Arnaud line. Result: "blocks 47 differences 0", exit 0.

ORIGINS
- PROPOSED: all 47 blocks.
- A REQ origin: 32 blocks.
- His words, ANSWER GENERAL R17: 4 blocks (TX664 to TX667, the sound-only and vibration-only channels). His answer asks for that choice; it does not give the words.
- No block is non-PROPOSED.
- Where an ARB description quotes REQUIREMENTS.md, I quoted the current line of REQUIREMENTS.md instead (see the first item of "Texts to look at").

PLACE IN THE CODE
Every key was found in lib/, outside lib/l10n.
- timerEndTitle and timerEndBody are built by the Run screen and the part of a timed step, but the diver reads them only in the phone's alert. The Shown line says so.

TEXTS TO LOOK AT
- TX345, TX346, TX347 (cellAgeNearingInstallation, cellAgeNearingInstallationNoDate, cellAgeNearingNoLimit), and the split behind TX348 to TX352: their "@key" descriptions and decision D100 (c) say "end of life" only for a galvanic cell. They rest on REQUIREMENTS.md line 179 quoted as "the galvanic cells are nearing their end of life". Line 179 now reads "We need to display a warning when the cells are nearing their end of life." So the rule of which cells get "end of life" no longer has the sentence it cites.
- TX348 to TX352 (cellAgeNearingLimit*): their descriptions say the row of the age of the cells in a checklist "never knows the kind of the cell". But run_rows.dart passes kind: entry.kind to CellAgeWarnings, so the galvanic "end of life" sentences can show there too.
- TX367 cellNotDecidedYet: its description says "On the screen of a cell only". The code also shows it in the row of the age of the cells of a checklist (CellAgeMode.cell in run_rows.dart). When an entry has no question, cell_age_warnings.dart puts a reason text (cannotJudge*) in {question}.
- TX343 ageMonths and TX344 ageYears: they carry a number and a unit (=1 forms). They give the age limits and the age of a cell in the rows of a checklist.
- TX663 timerAlertChannelDescription: it promises an alert "also when the phone is locked or the application is in the background". timer_alerts_wiring.dart sets nothing when the phone refuses notifications or exact alarms. The sound-only and vibration-only descriptions were kept from claiming what the application cannot hold (D117 (b)); this one was not.
- TX668 timerEndTitle "End of a timer": these are the words of the bullet label at REQUIREMENTS.md line 92. That label names the subject; it does not give the title of the alert, so I wrote PROPOSED with the REQ sentences that ask for the alert.
- TX669 timerEndBody: carries {duration} reached, a time in words. Its number is the row number of the step.

NOT SOURCED
- No sentence about rebreathers was added; every Shown line comes from the code or from docs/step-7/cell-reminders.md.
- The level words, the warning-line forms, the "cannot be judged" texts, cellEditedLevel and cellAgeHeader have no REQUIREMENTS.md sentence that asks for them: PROPOSED only.

COMMITS (branch texts-fragments-T5)
- 7b17cf5 "Texts wave, T5: fragments 08 ... and 15 ..., drafts for Arnaud". Both files are in this one commit.
- git status --short: empty.
- The scratch folder /home/arnaud/.claude/jobs/1e84495a/tmp/texts-T5 is deleted.

QUESTIONS FOR ARNAUD
None of diving content. The REQUIREMENTS.md line 179 point above is for the main session to weigh, or to ask him: whether "end of life" should still be said only of a galvanic cell's limit from installation.
