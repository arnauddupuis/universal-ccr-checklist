## Review of task H, M4 wave 3, correction round: f92c035 (the merge of H 060508b and I 0048374)

**What I reviewed.** Checkout /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-hic-h. `git rev-parse --show-toplevel` gives that path and HEAD is f92c0351b3f52e9f5b7f7972989f5816e79f1a40. I read the brief (COMMON, H, corrections 1 to 10), D56 with D40 (h), the review of H, the domain check, the correction report, `git diff 9ce482c 060508b` (H's part), and the merge.

### tools/check.sh (first run on the two branches together)
- Ran once. **Exit 0.** There was no stale reading copy: de70a39 is in both branches, so I did not need a second run.
  - Unit and widget tests: `03:33 +3985 ~1: All tests passed!`
  - Coverage: `11980 of 12258 lines = 97.73%`
  - Integration: `00:46 +4: All tests passed!`, `PASS`.
  - Log: /tmp/claude-1000/s/999080772659/scratchpad/rc-h/check1.log
- `git status --short` was empty before and after. It was still empty at the end, on the same HEAD.
- `python3 -I tools/gate.py M4` gives `M4: 32 requirements, 2 not proven`. The two are PLAT-30 and PLAT-31, which D44 (ae) keeps out of the tests.

### Each correction
- **1, 2, 5 (accessibility):** not my lens. Their faults all still fail a test: C1a, C1b, C2a, C2b, C5a to C5f, FH1 to FH11.
- **3: closed.** My probe with a held write (`rc_h_dialog_probe_test.dart`, log `p-dialog.log`):
  - (A) Save and Cancel are disabled during the save; a Cancel tap leaves the dialog open; it closes after the save; one write `[editNumber(1, 5)]`.
  - (B) Back and a touch outside: no question, the dialog waits, one write.
  - (C) A failure after back: the dialog stays and shows "The change could not be saved."; the diver's "15" is still in the field; Save and Cancel work again; back then asks the question.
  - (D) The done key and Save during the save, and the done key with Save in the same frame: `started=1`.
  - (E) The "back to shipped" path (8.25 typed on level 2): one `backToShipped(2)`, Cancel disabled, no question.
  - A second dialog on another level during the save: two separate writes, no exception.
  - Faults that fail tests: M5 (5 tests), C3a to C3d, FH4, and my X4 (`_saving` never reset after a failure: 2 tests).
- **4: closed.** Probe on a real database seeded from assets/checklists, through the screens (`p-archived.log`):
  - The row does not show with none archived. It reads "Archived units (1)", then "(2)", and its touch opens ArchivedUnitsScreen with 2 units.
  - Bring one back: the list has 1, and back at the settings the row reads "(1)". Bring the last back: the list is empty, and the settings have no row.
  - The number follows without leaving the settings. C4a, C4b and C4c fail tests.
  - A test gap remains: see S3.
- **6: closed.**
  - **The introduction:** it says the same thing in all five languages: only the number changes, and whether the level warns below or above stays as shipped. A change applies at once to the warnings of the cells and to the next checklist; a checklist in progress keeps its levels. This follows D40 (h) and D56 (h). No language says more or less.
  - **Plurals** (`p-plural.log`, every number 0 to 101 that you listed, sentence and suffix): the intl 0.20.3 rules give the expected forms.
    - Polish (`_pl_rule`): 1 takes =1 (miesiąc, rok); 2, 3, 4 and 22 take few (miesiące, lata); 0, 5, 11, 12, 21, 25 and 101 take many (miesięcy, lat).
    - French uses one for 0 and 1 ("0 an"); de, en and es use =1 and other.
    - The words are drafts that a translator validates.
  - **The levels probe on the shipped files, in five languages** (my scratch, files probe-levels-*.txt):
    - Against the domain reviewer's de, es, fr and pl files, the only differences are the corrected introduction and LV1, LV2 and LV7 losing "bei", "en" and "przy".
    - The number, unit, side, edge, level word and change button are identical.
    - The English matches the domain check's table for LV1 to LV9 word for word.
  - **The table of typed texts** (`typed_probe_test`, `p-typed.log`): identical, line for line, to the implementer's run, and it matches H point 1.
  - C6a, C6b, my X6, X8 and X9 fail tests.
- **7: closed.** The test name says the part it proves: "the number of a decided level … the linearity, the third limiting factor, is not editable while question F14 (a) is open (present behaviour, not decided)".
  - Its quote of REQUIREMENTS.md line 139 is word for word ("…They are a configuration option that the user can edit, with 3 limiting factors:"). CELL-07b in the reading is that sentence.
  - It now asserts that the linearity offers no change. F12 fails it.
- **8: closed.** Probe with a held write and a held read (`p-settings.log`):
  - The reviewer's sequence gives the field "New" at every frame (12 samples).
  - Two saves in a row, the second while the first one's read is held: A, A, AB, AB, AB, AB. The old name never shows.
  - A second save that fails falls back to the kept name, with its message, as designed.
  - C8a, C8b, F8, my X2 and X12 fail tests.
- **9: closed.** There is one helper, lib/ui/common/decimal_mark.dart, with no copy left in lib/ui/levels; only the two level screens call it. No other screen shows a decimal today; the mV entries of M5 must use it. F18, N16 and my X11 fail decimal_mark_test.
- **10: closed.** All 66 earlier faults (h_faults, A11Y, D-FH1 to D-FH4, C*) fail at least one test on f92c035 (`faults-final.out`). M13 and N15 now each fail a test.

### What the merge did
- In the five ARB files no key appears twice. H changed 40 keys in English and 37 in each translation; I changed 22 and 21. No key was changed by both, and every merged value equals its own branch's value.
- H's round did not touch test/navigation, test/ui/screens_test.dart or test/support. The two rounds share only the five ARB files and docs.

### My faults (13, run in a copy)
- **Fail a test (9):** X2, X4, X6, X8, X9, X10, X11, X12, plus the ones listed above.
- **Pass every test (4):**
  - X1 (the name counter raised on a failed save) and X3 (a read stamps the counter after its awaits): no defect. The newer read always wins, so the stamp has no visible effect.
  - X5 and X7: see S3.
  - X13 (the done key not wired at all): see R1.

### Must be corrected before the merge
None.

### Should be corrected, can come later
- **S1 (wave 4, before the device pass). A save that never ends traps the diver in the dialog with nothing on screen.** Probe F: after 90 s of a held write, back, a touch outside and Cancel all do nothing. Save and Cancel stay disabled, with no spinner and no text that says a save runs. The dialog is level_dialog.dart L199-209 and L346-349.
  - This comes from D56 (e) ("the way back waits"), so it is a consequence of the decision, not a slip.
  - Recommended: show the running save on "Save", as task I's WideButton does with `runningLabel`.
  - The main session should also decide whether a write may wait without limit. runWrite (lib/ui/common/write_outcome.dart) has no time limit.
- **S2 (wave 4, when notifications are wired). A route change during a save still loses a failure, as S1 (C) of the first review did.**
  - `AppNavigator.openUnitFromNotification` (app_navigation.dart L178) uses `pushNamedAndRemoveUntil`, which removes the dialog regardless of PopScope.
  - Probe G: the dialog is gone, `_save` returns on `!mounted`, and "The change could not be saved." appears nowhere. No exception is raised.
  - Recommended: the levels row says the outcome of a save whose dialog was closed, or the opening from a notification waits for a running save. The same check applies to task I's forms.
- **S3 (gate of M4). Two behaviours of this round hold, but no test fails when they break.**
  - X7: the archived row shown only with two or more units passes every test. Add a test with exactly one archived unit, and, on a real database, archive then bring back with the count read after each step (my probe is ready to adapt).
  - X5: the diver's number replaced after a failed save passes every test. Add `expect(field text, '5')` to test (C) of level_dialog_save_test.dart.

### Remarks
- **R1.** The done key saving at all is not tested: X13 removes `onSubmitted` and every test passes. Test (D) only proves that it does nothing more during a save.
- **R2.** "Back to the shipped value" on a level's row has no guard. Two taps during a held write make two `backToShipped(2)` calls (probe I). The real editor's reset is idempotent (level_editor.dart L328-331), so nothing goes wrong, and D56 (e) does not name this button.
- **R3.** The general text of de, es and pl still says "bei/en/przy {value} oder mehr" for an "at or above" limit that is not in months or years. No shipped level uses it (all millivolt and percent levels are "below"); it is for the content-drafter.
- **R4.** The implementer's report says it overwrote the domain reviewer's probe-levels.txt, and its run.py may have rewritten `__pycache__` in its own faultrun folder. My first fault run also used run.py from that folder without `-B`, so it may have written there too; later runs used `-B`.

### Not reviewed or not run
- Accessibility (corrections 1, 2 and 5) beyond rerunning their faults.
- Task I's code.
- Anything on a device: the whole-number and decimal keyboards, the bar, 200% on real fonts.

### Scratch
/tmp/claude-1000/s/999080772659/scratchpad/rc-h holds the logs, probes/, my_faults.py and one copy, whose build and .dart_tool folders are deleted (94 MB).

### Questions for Arnaud
None.

**Verdict: merge**
