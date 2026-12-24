# Texts wave, drafter T8: report

Saved by the main session on 2026-12-24 from the result of the run wf_cf57fea1-b1b, whole. Branch texts-fragments-T8, last commit 549ec11, 98 blocks.

## Texts to look at

- TX609 closingNotJudged: it says the checklist cannot be completed when the rules could not judge it. REQUIREMENTS.md line 174 says "The application still never blocks: the diver can complete the checklist." The refusal comes from decision D36 (2) of the main session, not from Arnaud.
- TX610 closingUnreadable: the same point as TX609. It says a checklist that cannot be read cannot be completed (decisions D63 (c) and D65 (b), against line 174).
- TX613 closingTimersRunningLine: it says a test stopped before its duration is "recorded as stopped". It does not say what REQUIREMENTS.md line 92 says: such a stop is a warning, and a critical warning for the positive and negative checks if their time is not reached.
- TX612 closingTimersRunningTitle and TX614 closingTimersStop: the words are singular ("A timer is running", "Stop the timer and continue"). The dialog can list several steps, and the touch stops every timer that is running.
- TX644 historyHashDiffers: the doc comment of RecordHashNotice (lib/ui/history/record_screen.dart, lines 485-489) still says the notice says the record "was changed outside the application". The text no longer says that (its @key description says it was corrected in task K4). The comment and the text disagree; the text is not wrong.
- TX584 closingCompletedOutcome and TX631 historyOutcomeCompleted: two keys with the same word "Completed" for the same outcome, one in closing and one in history. Nothing is wrong, but Arnaud validates them separately.
- TX577 closingCancelBack and TX615 closingTimersBack: the same words as TX19 ("Back to the checklist"). His answer to Q18 accepted those words for the abort confirmation only, so these two blocks are marked PROPOSED, not ANSWER Q18.

---

I wrote the three fragments of T8: 98 blocks, one per entry of plan.json, with the numbers and keys in plan order. They are committed on texts-fragments-T8. One problem with the sheet: none, apart from the expected numbering failure below.

Fragments:
- docs/step-7/reviews/app-texts-1/fragments/13-closing.md: 54 blocks, TX572 to TX625.
- docs/step-7/reviews/app-texts-1/fragments/14-history.md: 28 blocks, TX626 to TX653.
- docs/step-7/reviews/app-texts-1/fragments/16-reminder-lists.md: 16 blocks, TX670 to TX685.
- Each file holds only "### Text TX<n>" blocks. Each block has: Key; Text, copied by script from lib/l10n/app_en.arb; Origin sub-lines; Shown; one Placeholder line per ICU argument; an empty "- Arnaud:" line.
- I wrote no History, Questions or Arnaud content.

Checker:
- Set-up: I copied docs/content to the scratch folder (so cell-types.md and VALIDATIONS.md were next to the sheet). In that copy of app-texts.md I added "## Interface texts" with my 98 blocks before "## Questions for Arnaud". I ran from the repository root so REQUIREMENTS.md, the plan, questions-for-arnaud.md and app_en.arb were found. Nothing it printed came from the scratch set-up.
- Command: `python3 -I -B tools/content/sheet.py check <scratch>/content/app-texts.md`. Exit code 1.
- The only failure: `app-texts.md:6: check 7.not-every-number [# Content sheet: Application texts]: TX: the numbers used and removed are [1, ..., 19, 572, ..., 653, 670, ..., 685], not every number from 1 to 19`. That is the numbering of the other drafters' blocks being absent.
- I ran it again with "Last numbers: TX685 Q27". The same single failure came back (the holes in the numbering), and nothing else.
- It also printed six "info: check 17" lines on Q2, Q3, Q4, Q11, Q14 and Q24. These are quotes the existing answered questions keep from older text; they were there before and are not failures.
- `sheet.py view` on the scratch sheet wrote the reading copy (exit 0). I read some rows of it, including a plural (TX634).

Comparison script (python3 -I -B compare.py, in the scratch folder): "blocks compared: 98 differences: 0", exit 0. For each block it checked:
- number, key and order against plan.json;
- the Text against the ARB text, character for character;
- the Placeholder names against the ICU arguments of the text and against the placeholders the @key entry declares;
- that the only headings are the blocks;
- that each block ends with an empty Arnaud line.

Origins (counted by script):
- 97 blocks carry PROPOSED: all except TX632.
- 42 blocks carry at least one REQ origin. A script checked that each quoted sentence is in one line of REQUIREMENTS.md and is 15 characters or more. Each one asks for its text; I did not use any common word found inside a sentence by chance.
- 5 blocks carry his words:
  - TX632 historyOutcomeAborted: its text is inside REQ "A checklist can also end with an "Aborted / Do not dive" outcome.", plus ANSWER Q6 and ANSWER Q22 (his "b) yes these words." and his "a) yes"). It is not PROPOSED.
  - TX598, TX599 and TX600 (the warnings, failed and skipped headings): ANSWER Q24 and ANSWER P12.
  - TX601 closingSkippedNote: ANSWER P12.
- Where an @key description names a decision of the main session (D36, D63, D66, D73, D76, D90), I did not write it as an origin.

Shown lines:
- Every key was found in lib/ outside lib/l10n.
- Each Shown line starts with Closing:, History: or Reminder lists:, and names other texts by their key or TX number, with no quotations.
- It also says where a key appears beyond its own screen:
  - closingReadFailed, closingGone and closingAlreadyClosed also appear as a short line at the bottom of the run screen, after a touch on the menu of its bar.
  - closingReadFailed and closingTimersNotSaved also appear under the big button of the run screen.
  - closingStepLine also appears in the dialog of the running timers.
  - The reminder-list keys also appear on the screen after a completion and on the screen of a unit.
- One code path is never reached: outcomeWord gives closingNotCompleted for a checklist in progress, but its callers never pass one. I said so on TX585 and TX619.

Keys whose place in the code I could not find: none.

Texts to look at: in the field texts_to_look_at (7 entries).

What I could not source: nothing in the blocks rests on memory. Every Shown and Placeholder line comes from the code that shows the key. Seven things I wrote from Flutter's documented behaviour, not from this repository's code:
- a tooltip shows on a long press;
- for closingAbortedNotice (TX624) and closingCancelledNotice (TX625), which use a SnackBar, the words "after a few seconds";
- the "progress circle" of closingLoading, historyLoading, historyRecordLoading and reminderListLoading.

Commits on texts-fragments-T8, from eb1923e:
- a98dc76 (fragment 13)
- cb54237 (fragment 14)
- 549ec11 (fragment 16)

`git status --short` is empty. The scratch folder /home/arnaud/.claude/jobs/1e84495a/tmp/texts-T8 is deleted.

Questions for Arnaud: none on diving content. The texts to look at may become questions if the main session chooses: TX609 and TX610 (a refused completion against line 174), and TX613 (whether the line should say that stopping early is a warning).
