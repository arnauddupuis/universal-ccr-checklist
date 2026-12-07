## Review of task G, wave 3 of M4: accessibility and what a diver sees

**Verdict: do not merge yet.** On real colours the screen meets 4.5:1 and holds at 200%, but the screen reader reads a unit's warnings apart from their cells, and the frame that H and I build on has three test gaps.

**What I reviewed:** commit b7166cc (branch worktree-wf_725792d9-b37-1, main caf0730 merged in), i.e. `git diff caf0730...b7166cc`. Checkout: /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-g-a11y. `git rev-parse --show-toplevel` and `HEAD` match it.

### tools/check.sh
- Run once in the checkout. It ends with `01:05 +4: All tests passed!`, then `PASS`, exit 0.
- `git status --short` was empty before and after.
- `python3 -I tools/gate.py M4`: "32 requirements, 10 not proven". The 10 are CELL-05b, CELL-06, CELL-07b, CELL-11c, CHK-01d, CHK-01f, CHK-17, CHK-18 and two more in lines I did not print. CHK-01d and CHK-01f are H's; I did not check that the other eight are H's or I's.
- All probes and faults ran in one copy at /tmp/claude-1000/s/825097398976/scratchpad/rv-g-a11y/p. Each fault was restored and checked with `diff` against the checkout. That copy's .dart_tool and build folders are deleted.

### The lens, point by point

**1. Semantics.**
- Each warning box has its level word and its own icon. Fault F1 (word removed) fails 15 tests; fault F2 (icon replaced by the neutral one) fails 1.
- The unit card is one merged node with a tap action, but **the order is wrong**. I read the probed labels from `tester.getSemantics` (en, fixture `fixtureHomeUnits`):
  - Card 2: "Fixture unit two | Fixture model | Default unit | Cell 1 · Fixture cell type | Cell 3: not entered | Critical warning: A warning about this cell."
  - Card 1: "Fixture unit one | Fixture model | Cell 1 · … | Cell 2 · … | Cell 3 · … | Cell 4 · … | Cell 5: not entered | Draft, not validated: do not use it for a dive | Info: Nearing… | Warning, or higher: not decided yet. … (edited) | Info: Its manufacture date is missing… | Cannot be judged: … | The cell types cannot be read…"
- Every plain Text of the card comes first. Every NoticeBox comes last, because it has its own `MergeSemantics` (lib/ui/common/notice_box.dart:315). So the reader says all the cell lines, then all the warnings: it never ties a warning to its cell. On card 2, "Cell 3: not entered" falls between cell 1 and cell 1's critical warning. The draft notice comes after the cells.
- The levels themselves are all read. The node has no button role, and there is no "Open <name>" label (map 4.4).
- **No test reads this node.** Fault F4 (the card's `MergeSemantics` replaced by a plain `Semantics`) passes all 268 tests. That contradicts report line 221 ("Without it, the labeled-tap-target guideline failed").

**2. Contrast.**
- In the four themes (probe at 800x5000, locale de with the translation notice, all 9 boxes on screen), every Text passes `CustomMinimumContrastGuideline` 4.5 and `textContrastGuideline`.
- Colour pairs computed from the themes:

  | Pair | Light | Dark | Light HC | Dark HC |
  |---|---|---|---|---|
  | `primary` (Hide button) on `info.container` | 18.39 | 15.54 | 19.63 | 18.07 |
  | Neutral text: `onSurface` on `surfaceContainerHigh` | 14.06 | 11.08 | 14.17 | 11.20 |
  | Neutral icon: `onSurfaceVariant` on `surfaceContainerHigh` | 7.58 | 8.40 | 14.17 | 11.20 |
  | Card edge: `outlineVariant` on `surface` | 1.62 | 2.00 | 8.55 | 10.43 |

- The level text pairs are all at 13.3 or more.
- But `test/ui/screens_test.dart` does not cover the home screen whole:
  - It checks contrast only on the first 800x600 frame. It never scrolls in the theme tests.
  - `textContrastGuideline` skips every Text inside a merged card, because `find.text(<merged label>)` matches nothing.
  - The translation notice is never in a theme case (en only).
- Proof: fault F3 (neutral text in `scheme.outline`, 3.65:1) passes all 268 tests. My tall probe catches it: "Expected contrast ratio of at least 4.5 but found 3.65".
- Red is used only for `WarningLevel.critical`. But fault F10 (draft notice in the critical style, against D32 and D44 (ad)) passes every test.

**3. Text at 200% (360x640).**
- I probed a long German unit name, a long model name, five positions and three warnings on each cell (info, "at least" warning, critical), in de, pl, fr, es and en. There was no exception, and the screen scrolls (maximum scroll from 13412 in en to 15324 in de).
- Measured at 200%: settings button 48x48; Add button full width; model rows 152 to 232 dp tall. The size for this screen is uiux.md R1.1, "at least 48 × 48 dp"; R1.2's 64 dp is for the run screen only.
- An overflow fails the tests: fault F6 (`Expanded` removed in NoticeBox) fails 90.
- Gaps:
  - The repository's 200% cases use short names and at most one warning per cell.
  - Fault F5 (unit name cut to one line with an ellipsis) passes every test. R2.9 says "no clipped, truncated … text".
  - Fault F13 (Hide button shrunk to 24 dp) passes every test: no tap-target check ever sees the notice.

**4. States.**
- Loading shows a spinner and `homeLoading`, never "No unit yet". `ScreenLoading` is the first state (reading_view_model.dart:77), and the test at home_screen_test:103 holds it.
- No unit: "No unit yet." and a `FilledButton`, full width through the ListView (D44 (c)). Fault F7 (button not full width) passes every test.
- Failed read: "Try again", and the old warnings are gone (D44 (e)); tested at lines 150 and 182.
- Models: `_ListRow` is a `ListTile` with no `onTap`, raised to 48 dp by `minimumTouchTarget`. It looks like a list row and nothing answers a touch. Fault F8 (`onTap: () {}`) passes every test, so D44 (b) is untested.
- A position with no cell: a neutral bodyLarge line (D44 (f)).

**5. Screen cases.**
- `shellCases` has the disclaimer and five home states. `settingsCases` and `unitsCases` are empty and ready.
- The three stub screens (`SettingsScreen`, `NewUnitScreen`, `UnitScreen`) are in no case, so they never run in the four themes or at 200%.
- I added a route `/probe` with a new screen to `UnitsRoutes` in the copy:
  - `screens_test.dart` passed.
  - Only `app_navigation_test.dart` "the table is the union of the three route files" failed, and that test checks the `_takes` map of argument types, not the screen cases.
  - Nothing makes a new screen join the cases.

**6. The .arb files.**
- 82 keys in each of the five files. Every key has a description starting "Draft, not validated…", except `applicationName`, as on main.
- The anchors hold in all five files:
  - G: after `dataFailureText`.
  - H: after `settingsTitle`, followed by `translationNotice` and `translationNoticeHide`.
  - I: after `unitTitle`, followed by `commonWriteFailed`, which is not the end of the file.
- The duplicate-key test works: I put `homeAddUnit` twice in app_pl.arb, and "app_pl.arb: no key is written twice [E] … Actual: ['$.homeAddUnit']".
- French: all 19 colons have a no-break space (U+00A0) before them, as on main. There is no `;`, `!`, `?` or `«»`.
- de, es and pl: no typographic fault seen. The past participles agree with the word they refer to (fr "(modifiée)" with limite, es "(modificado)" with límite, pl "(zmieniony)" with limit). Polish plurals have one/few/many/other.

**7. Faults (13 one-line faults; tests run: test/ui, test/widgets, test/startup/home_cells_test.dart, test/startup/draft_notice_test.dart, test/navigation, test/app_frame_test.dart).** F12 turned out to change nothing and is left out, which leaves 12 real faults.

| Fault | Result |
|---|---|
| F1 level word dropped | 15 tests fail |
| F2 level icon replaced by the neutral one | 1 test fails |
| F6 `Expanded` removed in NoticeBox (overflow) | 90 tests fail |
| F3 neutral text at 3.65:1 | all pass |
| F4 card `MergeSemantics` removed | all pass |
| F5 unit name ellipsised | all pass |
| F7 Add button not full width | all pass |
| F8 model rows tappable | all pass |
| F9 level band drawn in `outline`, hue lost | all pass |
| F10 draft notice in critical red | all pass |
| F11 headers lose `header: true` | all pass |
| F13 Hide button at 24 dp | all pass |

### Must be corrected before the merge
1. **The reading order of the unit card** (lib/ui/home/home_screen.dart:215 with notice_box.dart:315). Make each position read "cell line, then its boxes, in order". One way: keep the card's tap with `Semantics(button: true, label: "Open <name>")` on the InkWell. Then either stop merging the content, so each cell line and its warnings are nodes in order, or build the merged label in order. Add a semantics test of the card for: no warning, an info, an "at least", a "cannot be judged", and the draft notice. I's unit screen reuses this layout (D44 (x)).
2. **Contrast in the screens test** (test/ui/screens_test.dart:121-155). The theme tests must check every part of the screen: scroll and check at each step, or use a tall view. They need a theme case with the translation notice (de, the phone's language) so its Hide button meets the tap-target and contrast guidelines. They also need a check that does not depend on `find.text` of merged labels (`CustomMinimumContrastGuideline` over `Text`). Today F3 and F13 pass.
3. **Every screen in its cases.** Add a test that the screen types of `HomeRoutes`, `SettingsRoutes` and `UnitsRoutes` are all among the `screen` of the cases. Add cases for the three stubs now. H and I then cannot forget theirs.

### Should be corrected, can come later
- In the 200% home case, use long unit and model names, five positions and three warnings on one cell (my probe passes, so this is coverage only). Add a test that no Text of the card is cut (F5): tasks H and I, or the gate.
- Add tests for:
  - the draft notice in the warning style, never critical (F10, D32, D44 (ad));
  - the level band in its accent (F9, R2.6);
  - the full-width Add button (F7, D44 (c));
  - model rows with no tap action (F8, D44 (b)).

  These can come with H and I, or the gate.
- Map section 2 says CHK-44 is "Tested in the four themes". `test/startup/home_cells_test.dart` uses only `AppThemes.light` (line 75). This belongs to the gate.

### Remarks
- The card edge (`outlineVariant` on `surface`) is 1.62:1 in light and 2.00:1 in dark. R2.3 asks 3:1 for controls, and the card is the tap target. The chevron and the 12 dp gap separate the cards today. To look at with the device pass.
- The `_ListRow` rows have a 48 dp minimum height but open nothing (D44 (b)). That is as decided; it may look tappable.
- The headers' `header: true` is untested (F11).
- The age date shows as YYYY-MM-DD in every language (`CalendarDate.format`, calendar_date.dart:100). That was an earlier choice; I only note it.

### Not reviewed
The frame and data flow, the domain content of the texts, the wall test, and rules.md 2.9: the three other reviewers read these. Not run: the device checks (TalkBack on Android, the colour-blind simulation of R2.5, Android's font size at its maximum); they go to the device-tester.

### Questions for Arnaud
None.

**Verdict: do not merge yet.**
