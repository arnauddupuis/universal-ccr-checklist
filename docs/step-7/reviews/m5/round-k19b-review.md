# Round K19 continued: review

Saved by the main session on 2026-12-23 from the result of the run wf_8a00ab84-a01, whole. Verdict: merge.

---

FIRST: SENTENCES OF THE BRIEF OR OF THE IMPLEMENTER'S REPORT THAT THE CODE PROVED FALSE
None. I checked each claim myself:
- The M1 mechanism was as described. At 48f6fb0, didUpdateWidget compared the text. Each of the four view models sets `_outcome = null`, then the new outcome after `await runWrite`.
- The identity design holds. `runWrite` (lib/ui/common/write_outcome.dart:66-83) builds a new WriteDone, WriteRefused, WriteGone or WriteFailed object on every call. None can be const, because each has an argument that varies or the type parameter T. The form's counting write also goes through `runWrite`. cell_screen.dart's `outcomeOf` takes the stored outcome out of the record, so the object stays the same from one rebuild to the next.
- The extra citation point is true. `getNotificationChannels` runs from line 2412 to 2429 of FlutterLocalNotificationsPlugin.java 23.0.4, and `getMappedNotificationChannel` from 2431 to 2486. So "2412 to 2480" (plugin_notifications.dart:605, and docs/step-7/cell-reminders.md:198) stops in the middle of a method. cell-reminders.md:193 still says "1382 to 1436".
- One small inaccuracy in a comment, not in the code: the new doc comment of SeenOutcomeNotice says "BROUGHT INTO VIEW at the end of every write that says something", and a write that gives an outcome is exactly that. A write that ends with WriteDone and keeps the screen open would also scroll. On the four screens a success closes the screen (probe A), so this cannot happen there.

VERDICT: merge.
- M1 is fixed on all four screens and on "Put the cell back":
  - at both window sizes and both text sizes;
  - for a write answered at once and for a held write;
  - for a refusal repeated, a refusal then a failure, and a failure then the refusal.
- No scroll hid the button: the button was whole in view in every one of the 68 measures I took.
- A data change under the box made no jump.
- Nothing of the first part is broken. No assertion is weakened: the diff only adds tests.

TOOLS/CHECK.SH
- Where: my own worktree /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_8a00ab84-a01-2, detached at f2960a0 (`git rev-parse --show-toplevel` gives that worktree, `--short HEAD` gives f2960a0). Run once, with TMPDIR in my scratch folder.
- git status --short before: empty. After: empty.
- Last lines:
  - "07:05 +8505 ~1: All tests passed!"
  - "test report: 275 suites, 1 skipped test(s), 1 allowed"
  - "coverage: 20326 of 20929 lines = 97.12% (minimum 85%), 200 files under lib/, 8 excluded"
  - content tests: "Ran 477 tests ... OK", "Ran 18 tests ... OK", "Ran 9 tests ... OK"
  - integration: "02:50 +10: All tests passed!"
  - "PASS"
  - "exit 0"
- python3 -I tools/gate.py M6: "M6: 11 requirements, 0 not proven".

MUST BE CORRECTED BEFORE THE MERGE
None.

SHOULD BE CORRECTED (LATER)
L1. No test holds "a rebuild that is not a write does not scroll".
- My fault F1 is caught by none of the repository's tests, only by my probe. In F1, cell_screen.dart passes `model.lastOutcome` (a record built again on every build) instead of `outcomeOf(...)`, so the box scrolls on every rebuild, for example when the data changes under it.
- Correction: add to refusal_in_view_test.dart, for each screen: refusal; button back at the bottom; `units.emit(DataChange({DataArea.cells, DataArea.units}, unitId: 5))`; pumpAndSettle; scroll position unchanged. This is my probe A, step 2.
L2. "Put the cell back" refused a second time is not in the new repeat tests. Only its first refusal is tested. It works: probe C, at all four sizes.
- Correction: add a putBack row to `_repeatCases`. Its confirm is 'confirmPutBack' and its fixture is fixtureRemovedCellDetail, cell 77.
L3. No test asserts that the button the diver touched stays in view after the scroll.
- I measured it in place of a test: whole in view in all 68 cases.
- My fault F4 (alignment changed to explicit) is equivalent on these layouts, because the box is the last item of the list and the list cannot scroll any further. So nothing breaks it today.
- Correction: add `buttonWhole` to the repeat test, so that a future layout with content below the box is held.
L4. Fault F3 is caught by no test. F3 drops `widget.text != null` from didUpdateWidget, so the empty box is scrolled to on each edit. On these screens it had no visible effect in my typing probe: the empty box sits right under the button.
- Correction: a typing test on a screen whose field is far above the button, at 200%.
L5. A side effect of the first part, not of this continuation. After a refusal the list ends at the box. Typing clears the outcome and the box vanishes, so the list gets shorter and its position is clamped: the content moves down by the height of the box as the first character is typed. Measured on the change screen: 360x640 at 100%, 340 to 252 px; 412x915 at 100%, 59 to 0 px. This comes from the box vanishing, not from a scroll by SeenOutcomeNotice. A device look says whether it disturbs.
L6. Citations, as the implementer listed them:
- plugin_notifications.dart:605 and cell-reminders.md:198 say "2412 to 2480". The read-back runs from 2412 to 2486, through getMappedNotificationChannel.
- cell-reminders.md:193 says "1382 to 1436"; it should be 1437.
L7. Small points:
- refusal_in_view_test.dart, in the new repeat test, keeps a stale comment ("The button back at the very bottom ... is hidden.") just before its revised version.
- cell_parts.dart has a doc comment line over 80 columns ("/// that says something: drawn under a button near the end of a list, it would otherwise").
L8. S2 to S5 and S7 of the first review stay with the main session, as the brief says.

MY PROBES (in a scratch copy made with git archive, now deleted)
- Probe A: the four screens, at 360x640 and 412x915, each at 100% and 200%, 16 cases. All pass. Each case runs this sequence:
  1. first refusal: in view and a live region;
  2. button at the bottom, then two data changes (4 or 6 re-reads seen): scroll position unchanged in all 16;
  3. a failure answered at once: "could not be saved" in view;
  4. button at the bottom, the same refusal at once: in view;
  5. button at the bottom, the same refusal with a write held 2 s: in view;
  6. a third time at once, with no scroll between: in view;
  7. a success: the screen closes on all four screens, so "refusal, success, same refusal" cannot happen within one screen. A screen opened again starts with no outcome.
  In every case and at every step, the button the diver touched stayed whole inside the visible list.
- This repeats the first review's probe (delete confirmed a second time, answered at once): it now passes at all sizes.
- Probe C: "Put the cell back" refused twice, answered at once, at all four sizes. In view and announced; the button whole.
- Probe B (typing after a refusal): only the clamp of L5. No scroll comes from the notice.
- S1 checked by fault: the new test is the only one that fails (1 of 36) when `_chosen == null` is dropped from `_keptChannelsStay` (timer_alerts_wiring.dart:320-321).
- S6 checked against FlutterLocalNotificationsPlugin.java 23.0.4: `private static void setupNotificationChannel(` is at line 1382 and its closing brace at 1437.
- Hunk by hunk, `git diff 48f6fb0 f2960a0`, every hunk belongs to a letter:
  - plugin_notifications.dart:367: (c);
  - cell_parts.dart, cell_screen.dart, remove_cell_screen.dart, change_cell_screen.dart, cell_form_screen.dart and refusal_in_view_test.dart: (a);
  - timer_end_choice_failed_read_test.dart: (b), a new group only.
  No existing test line is changed, and integration_test is untouched.

MY FAULTS (planted in the scratch copy, restored, checked with cmp)
- F1: cell_screen.dart passes `outcome: model.lastOutcome` (a new record on every build). Caught by NO repository test; only my data-change probe catches it, at all 4 sizes. See L1.
- F2: remove_cell_screen.dart passes `outcome: model.outcome == null ? null : 0` (a constant, which brings back the text-only behaviour). Caught by 3 new tests: the removal answered at once, at 360x640 100% and 200% and at 412x915 200%. At 412x915 100% the list is shorter than the view, so the box never leaves it.
- F3: `widget.text != null` dropped from didUpdateWidget. Caught by none. See L4.
- F4: `ScrollPositionAlignmentPolicy.explicit` instead of keepVisibleAtEnd. Caught by none, and the button still stayed whole: equivalent on these layouts. See L3.
- F4b, replacing F4: the putBack notice passes `outcome: null`. Caught by 3 existing first-refusal tests of putBack: 360x640 100% and 200%, and 412x915 200%.
- F5, the implementer's S1 fault redone: caught by the new S1 test only.
- Tests of the copy that read the shipped assets (`*_on_data_test`, and some tests in test/startup) failed in the copy because the assets are generated only by check.sh. They were not caused by the faults and are not counted.

FOR THE DEVICE TESTER
1. A cell that recorded checklists point to: "Delete the cell", confirm. The refusal must be in view, above the navigation bar, at 100% and at the largest font. Then:
   - scroll until the box is hidden and the button sits at the bottom;
   - delete and confirm again: the refusal must come into view again, with the button still visible;
   - with TalkBack on, check whether the same text is announced a second time (NOT SOURCED).
   Do the same for a refused removal, change, new-cell save and "Put the cell back".
2. A refusal, then a failure, then the refusal again, if a failure can be produced on the device.
3. After a refusal, type in a field just above the button. Look at whether the content moving down by the box's height (L5) disturbs.
4. With the box shown, let the data change, for example a reminder pass, or come back from another screen: no jump.
5. Whether a write of the cells ever ends inside one frame on a device stays NOT SOURCED. The fix covers both cases.

WHAT I DID NOT REVIEW
- The first part of the round beyond what this continuation touches: its letters (b), (c) and (d) were reviewed by the first review, and their files are untouched here except one comment line in plugin_notifications.dart. So I did not rerun that review's probes of (c) and (d); the S1 test adds to (d)'s test file without changing it.
- No device run.

Questions for Arnaud: none.
