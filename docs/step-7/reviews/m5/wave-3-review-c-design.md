## Review of task C, wave 3 of the trip build: the closing screens (lens: the design of the confirmations, and a screen reader)

I did not call the advisor.

### 1. What I reviewed
- **Commit:** 3995aa3, branch worktree-wf_d2f0e282-efc-1, cut from 57640f6. I read the whole change (`git diff 57640f6 3995aa3`, 27 files) and the code around it.
- **Checkout:** a detached checkout of 3995aa3 in my own worktree, /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_d2f0e282-efc-3. `git rev-parse --show-toplevel` gives that worktree and `HEAD` gives 3995aa3d19196910503afae274cb6faff0831698.
- **Probes and faults:** run in one copy of the project at /tmp/claude-1000/s/999080772659/scratchpad/rv-trip-c-design/copy. Before deleting it I checked with `diff -r` that its `lib/` was the same as the checkout's.

### 2. Checks
- **`tools/check.sh`: exit 0.** `git status --short` was empty before and after. Last lines:
  - `09:32 +4995 ~1: All tests passed!`
  - `test report: 191 suites, 1 skipped test(s), 1 allowed`
  - `coverage: 16693 of 17280 lines = 96.60%`
  - SAVE AND KILL, both phases kept
  - `01:43 +6: All tests passed!`, `PASS`, `exit=0`
  - Log: /tmp/claude-1000/s/999080772659/scratchpad/rv-trip-c-design/check.log.gz
- **`python3 -I tools/gate.py M7`:** "35 requirements, 12 not proven", as the implementer says.
- **The seams:** the constructors of `CompleteButton` and `RunClosingMenu` are unchanged, and so is `BeforeClosing`; only its doc comment is extended. The only addition is the public `enum RunClosingChoice`. It breaks no other task.
- **The shared files:** these are additions only.
  - The five .arb files add 59 keys after `@runNotesLabel` and remove no line.
  - `app_navigation.dart` and `screens_test.dart` each gain 2 lines (an import and an entry), not 1. Both are needed.
  - `test/navigation/app_navigation_test.dart` gains 4 lines. It is not in C's list of files, but the new routes make it necessary.
  - Main now carries H, which adds its import and entry next to C's lines in `app_navigation.dart`. Expect a conflict of a few lines when merging.
  - TX7 is held twice: main already has `historyOutcomeAborted` = "Aborted / Do not dive" (H's), beside C's `closingAbortedOutcome`.
- **Not run, needs the device tester:**
  - the screen kept on while the confirmation is open;
  - the done key of a real keyboard in the reason field;
  - TalkBack on the confirmation, the abort dialog and the screen after a completion;
  - the real Sidewinder confirmation at 200% on the Pixel 8a.

### 3. My lens, point by point

**(1) The big button and the final confirmation: hold.**
- The big button is full width, at least 120 dp, filled, with TX4.
- Normal variant: TX4 (120 dp, filled), then TX7 (outlined) on its own row 24 dp away.
- Critical variant: the line "Critical warning: This checklist has a critical warning." first, as a NoticeBox with the word, icon and colour of the level; then TX7 filled; then TX4 outlined.
- The probe dumps confirm the drawn order in both variants.
- R4.6 asks for a different label on the completion button in the critical variant. Arnaud's yes to Q24 ("the same big button under it") overrides that rule, so it is not a finding.
- Not held by any test:
  - **D3:** the critical line drawn neutral, with no red and no icon. No test fails.
  - **D12:** the 24 dp above the big button removed. No test fails.
  - **D10:** TX5 and TX6 drawn small instead of large. No test fails.

**(2) What can close by mistake: holds, with one gap.**
- Every dialog is opened with `barrierDismissible: false`.
- The done key of the reason field calls an empty handler. D9 fails 2 tests.
- Back is blocked while a write runs (D16 fails 1 test).
- TX18 and TX19 are on separate rows 24 dp apart (D6 fails 1 test).
- In the menu, abort and cancel have a 24 dp divider between them (D18 fails 1 test).
- A touch outside the cancel dialog is tested (D7 fails 1 test).
- **The gap (D8):** a touch outside the "a timer is running" dialog is not tested. Making that dialog dismissible fails no test.

**(3) The semantics probe (the whole tree, empty nodes included): mostly holds.**
- Order read:
  - **Normal:** title, unit, warnings heading, "Step 1: …", then each warning box (Info, Warning, "Warning, or higher: not decided yet (question …)", the neutral "Not decided yet …"), failed steps, skipped steps with the line of line 86, "Once completed …", TX4, TX7.
  - **Critical:** the critical line right after the unit, before everything else, and TX7 before TX4.
  - **Blockers:** each blocker is ONE button node, for example "Step 4: Fixture step that fills the first half of the worksheet / Missing: cell 2, Fixture typed one.", followed by the sentence and TX7.
  - **Completed screen:** "Checklist completed", TX5, TX6, "Done".
- Nothing is read twice, apart from the remark below.
- **Two defects:**
  - **The abort reason field is read with NO name.** `runFieldDecoration` wraps its label in `ExcludeSemantics`, because the run screen names its own fields with an outer `Semantics`. AbortDialog (abort_dialog.dart:245) uses that decoration on a bare TextField. TX17 "Reason (optional)" is therefore drawn but never read: the node holds only `isTextField` and the value typed, whether the field is empty or not.
  - **A blocker does not say what a touch does.** It is read as "button" with its place, but nothing says that a touch opens that step in the checklist.
- **No test reads the blockers at all:**
  - **D1:** the MergeSemantics of a blocker removed. No test fails.
  - **D22:** the blockers drawn but taken out of the semantics. No test fails.
  - The tests of the reading order use views with no blocker.

**(4) 200% on 360x640 in the five languages: holds for the cases there are.**
- screens_test passes on all 13 closing cases, including the real Sidewinder run with every blocker.
- Removing one case would fail no test, because only "one case per screen type" is checked.
- States with no case at all:
  - the refusal (`closingRefused`) and the not-judged box (`closingNotJudged`);
  - the line "could not be saved" and the line "timers not saved" under the big button;
  - the end states of the abort dialog ("reason could not be saved", with "Go to the unit") and of the cancel dialog;
  - the busy buttons.

**(5) Contrast 7:1: holds at rest, fails while a write runs.**
- At rest, my probe passes 7:1 in all four themes for the blockers, normal, critical, unreadable and closed states.
- The repository's own 7:1 test covers only the normal and critical confirmation, the closing lines and the three dialogs. screens_test checks 4.5:1 only.
- **While a completion runs, 7:1 fails:**
  - the disabled filled button "Saving…" and the disabled TX7: 2.25 and 2.34 in light and dark;
  - 1.03 to 1.08 in both high-contrast themes, which is practically invisible.
  - For that short moment only the spinner shows the write.

**(6) While a write runs: partly holds.**
- The control that started the write says "Saving…", and the others get null handlers.
- Not tested:
  - **D15:** TX19 left enabled while the abort runs. No test fails.
  - **D14:** a completion that ends while a screen is on top no longer draws the closing lines in place. No test fails. Only the abort's on-top case is tested.
- While `beforeClosing` runs from the big button, the rows and the menu of the run screen stay live. That is G's screen, not C's.

**(7) No draft notice on the confirmation; the closing lines only after a completion: hold.**
- The test for the draft notice key exists.
- D13 (TX5 drawn on the confirmation) fails 1 test.
- **D23:** the completed screen shows TX5 and TX6 for an ABORTED run. No test fails, although that guard is the implementer's decision 2 for line 173.

### 4. My faults (25 written; D11 and D20 were invalid, redone as D11b and D20b)
Each fault ran against test/ui/run_closing, outcomes_test, test/ui/run, and screens_test filtered to the closing cases.

**Caught:**

| Fault | Tests failed | Where |
|---|---|---|
| D5: 8 dp between TX4 and TX7 | 4 | closing_guidelines_test |
| D6: 4 dp between TX18 and TX19 | 1 | abort_cancel_test |
| D7: cancel dialog dismissible | 1 | abort_cancel_test |
| D16: back allowed during a completion | 1 | confirmation_test |
| D18: no divider in the menu | 1 | abort_cancel_test |
| D21: TX4 filled in the critical variant | 2 | confirmation_test, outcomes_test |
| D4: critical line not read | 1 | closing_guidelines_test |
| D9: done key aborts | 2 | abort_cancel_test, outcomes_test |
| D13: TX5 on the confirmation | 1 | outcomes_test |
| D11b: big button not full width | 1 | complete_button_test |

**Not caught (no test fails):**
- D1: blocker semantics not merged
- D2: blocker target below 64 dp
- D3: critical line neutral
- D8: timers dialog dismissible
- D10: closing lines small
- D12: no 24 dp above the big button
- D14: closing lines not given back after a screen on top
- D15: TX19 enabled while the abort runs
- D19: trouble line in red
- D20b: "Done" goes home instead of the unit
- D22: blockers never read
- D23: TX5 and TX6 for an aborted run
- D25: a not-judged item drawn in the orange of a warning

Logs: /tmp/claude-1000/s/999080772659/scratchpad/rv-trip-c-design/faults-run.log, faults-run2.log and fault-*.log.

### Must be corrected before the merge
None. Nothing here makes a diver see or record something wrong, or lose what he typed.

### Should be corrected, can come later (Thursday's correction round)
1. **Name the reason field** (abort_dialog.dart:234). Wrap it in `Semantics(label: texts.closingAbortReason, textField: true)`, as RunTextField does, and add a test that reads the label.
2. **Make the blockers readable and tested.** Add a hint to each blocker target that says a touch opens the step. Add a test of the reading order with blockers (this catches D1 and D22) and a 64 dp check on a blocker (D2).
3. **Keep "Saving…" at 7:1 while a write runs.** Draw the busy button in its normal colours with its handler set to a no-op, instead of the disabled colours. Add the busy state to the 7:1 test.
4. **Add the missing tests:**
   - the critical line's style, checked as the NoticeBox `style` or its icon (D3);
   - the not-judged box drawn neutral (D25);
   - the completed screen showing no line for an aborted run (D23);
   - "Done" going to the unit (D20b);
   - TX19 disabled while the abort runs (D15);
   - the timers dialog refusing a touch outside (D8);
   - the closing lines given back in place after a screen on top (D14);
   - the 24 dp above the big button (D12);
   - TX5 and TX6 large (D10).
5. **Add screen cases** for the refusal, not judged, could not be saved, timers not saved, the end states of the abort and cancel dialogs, and the busy states, so that they are checked at 200%, 7:1 and in the five languages.

### Remarks
- The critical line reads "Critical warning: This checklist has a critical warning." It says "critical warning" twice. The texts sheet can reword it.
- The skipped list reads a step text with its blank, "…in hours and minutes: ____", so TalkBack spells out the underscores. The text comes from `rowText` of the run screen, which is G's and S's.
- While the completion runs, the bar's Back is still read as enabled, but PopScope blocks it.
- Two tests prove nothing:
  - closing_guidelines_test.dart:251 expects `AppThemes.light` and `RecordingLog()` to be non-null;
  - complete_button_test.dart:231 expects a `FakeRunsRepository()` to be a `RunsRepository`.
- I did not review whether the outcomes are recorded correctly (another reviewer's lens), the domain values, or the four translations.

### FOR WAVE 4
- **For the device tester:**
  - check with TalkBack that the reason field says nothing about what it is: that confirms Should 1;
  - watch the big button while "Saving…" shows, in a high-contrast theme;
  - on the Pixel 8a at 200%, check the real confirmation with every blocker, and TX4 at its full length on the big button.
- **For the content-drafter:** TX7 is now under two keys (H's `historyOutcomeAborted` and C's `closingAbortedOutcome`). One line of the sheet should cover both.
- **For whoever merges:** `app_navigation.dart`, `app_navigation_test.dart` and `screens_test.dart` meet H's lines at the same place.

### Questions for Arnaud
None.

**Verdict: merge**
