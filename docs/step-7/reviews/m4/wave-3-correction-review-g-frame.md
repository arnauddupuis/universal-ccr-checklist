## Review of the correction round of task G (M4, wave 3): the frame and the home screen

### 1. What I reviewed
- **Commit:** 06d2dd1, branch worktree-wf_725792d9-b37-1, with main 08a0825 merged in.
- **Checkout:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-gc-frame. Checked first: `rev-parse --show-toplevel` gives that folder and `HEAD` gives 06d2dd151335f6ba94bb57750821f57406e6013b.
- **Diffs read:** e7221ee..f0e7227 (the frame and the home screen) and the merge. The wall test diff (56f7d55..e7221ee) belongs to the other reviewer.

### 2. Checks
- **`tools/check.sh`, the first run on the corrected branch together with main:** exit 0.
  - `test report: 115 suites, 1 skipped test(s), 1 allowed`
  - `coverage: 9216 of 9446 lines = 97.57%`
  - integration `00:48 +4: All tests passed!`, then `PASS`, `EXIT 0`
  - Log: /tmp/claude-1000/s/825097398976/scratchpad/rc-g-frame/check.log
- **`git status --short`:** empty before the check, empty after it, and empty at the end.
- **`python3 -I tools/gate.py M4`:** `M4: 32 requirements, 10 not proven`, unchanged.
- **Faults:** 72, made in a copy, never in the checkout. The tests run for each fault are test/ui, test/widgets, test/navigation, test/app_frame_test.dart, test/startup/home_cells_test.dart, test/core/dates and test/support; with no fault they give `+437: All tests passed!`.
  - Script: /tmp/claude-1000/s/825097398976/scratchpad/rc-g-frame/tools/faults.py
  - Output: /tmp/claude-1000/s/825097398976/scratchpad/rc-g-frame/faults.out
- **Probes:**
  - Re-run: the reviewer's frame probes P1 to P8, the author's adapted P1b, and the author's accessibility probe.
  - Mine: P9 to P12, a probe of the card label in five languages, and two probes of the app bar.
  - Output: /tmp/claude-1000/s/825097398976/scratchpad/rc-g-frame/probes.out
- **Not run:**
  - O17. It is a refusal of the wall test, which is the other reviewer's lens.
  - Everything that needs a device: TalkBack, Android's largest font, the edge of the card. D51 keeps these for the device pass.

### 3. The numbered corrections

**1. The card read in order: closed, with one gap in the tests.**
- What the screen reader reads is exactly what is drawn, in the order drawn, for every state:
  - The probe compares the card's label with every Text drawn in the card, in tree order.
  - Cases: the two-unit fixture, the long fixture (five positions, three warnings on one cell, the draft notice) and a fixture of my own with edited limits (with and without a number), "cannot be judged", a position with no cell and a cell with nothing to show.
  - Result: `same=true` for all 15 cards, in en, fr, es, de and pl.
- F4 and F4a to F4f each fail tests.
- F12 rebuilt (the drawing order reversed in `UnitPositions`) fails unit_positions_test.
- My N3 ("Default unit" in the label but not drawn), N4 (the model drawn as the name) and N13 (the label leaves out positions with no cell) each fail tests.
- **Gap:** N1, the draft notice drawn after the cells while the label still reads it before them, passes every test. Nothing compares the card's drawing order with its label. See "Should".
- **The long label:** 633 to 842 characters for a 13-line card. No rule of docs/step-5/research/uiux.md asks for one node per line.
  - R3.21 asks only that the label of a warning contains its level word, which holds.
  - F8.20 asks that descriptions be "intelligible", and R8.11 asks for a TalkBack pass on a device.
  - So keeping one target is consistent with the research. Whether a reader can navigate it is a question for the TalkBack pass (D51 keeps it for the device pass), not for this merge.
- **The shared widget drawn on its own:** each line and each box is a node of its own, in order. unit_positions_test checks this, in English only.

**2. The tests of every screen: closed for the body, NOT closed for the app bar.**
- F3 fails 3 tests, F5 fails 15, F13 fails 4. C2 (a route screen in no case) fails the route-coverage test.
- My N11 (the model name cut on one line) fails 15 tests at 200%.
- The contrast is checked on the Text widgets of the whole screen, in a tall view, in the four themes.
- **The app bar is still cut.** `_expectNoTextCut` (test/ui/screens_test.dart) leaves out the app bar, so the bar title is never checked. Probe at 200% on a 360 dp phone, with the settings action:
  - "Universal CCR Checklist" on one line is cut. On 2 lines it is still cut; it needs 3 lines (111 dp of text).
  - "CCR Checklist" on one line is cut; on 2 lines it fits.
  - A clamp of 1.3 or 1.5 on one line still cuts both titles.
  - With a back button, "Add a unit" needs 2 lines, and "Rebreather hinzufügen" (a German-length title) needs 3.
- R2.9 says "Every screen works with the Android font size at its maximum (200 %): no clipped, truncated or overlapping text". R8.13 says "nothing is cut off" and allows a clamp only "where a fixed-size element truly cannot grow", listed in the plan. A clamp does not fix it anyway. See "Must".

**3. The view model base: the tests are closed; one sequence still breaks the promise.**
- P1: "reads after a burst of 10: 1"; the one follow-up read starts when the first read ends.
- P1b as the reviewer wrote it prints `ScreenLoading`. That probe answers every read except the one running, and with merged reads only one read ever runs, so it never answers anything. The screen can stay on "loading" only if a read never ends.
- P1b adapted: 6 reads, `ScreenReady` five times.
- My P10: signals during the follow-up read give one more read, the last change is shown (`Ready(r4)`), and nothing is left running. I found no sequence that loses a change while the subscription lives.
- P2: no exception escapes. O1, O3, M3 and C4a to C4e each fail tests.
- My N5 (a stream error that does not drop the running read), N6 (gone still listens to the day) and N7 (retry after gone not guarded) each fail tests.
- **NOT closed: P9.** `_signalFailed` cancels the subscription, but the day listener stays. A new day then reads and shows `ScreenReady`, with no subscription left. Probe output: "after error: ScreenReadFailed; after the new day: Ready(v2 (new day)); a change after that started a read: false; hasListener false". From then on the screen shows data older than every later change, and since the state is "ready" it shows no "Try again" button. See "Must".
- **The latch is opt-in.** My P11: a view model of one row that forgets `isGone` shows `Ready(null)` and then `Ready(ANOTHER unit with the same number)`. The "For tasks H and I" section shows an example but does not say what forgetting costs, and does not name the screen of a cell. See "Should" and section 6.

**4. Fakes, clock, routes, deletion seam, texts: closed.**
- The fakes and the routes:
  - C5a to C5d and O15 each fail tests.
  - P3 prints "fake throws DiverRowGoneException".
  - P4 and P5: no throw. My N8 (an unknown route shows the settings) fails a test.
- The deletion seam:
  - C6 fails 2 tests.
  - My N9 (`kept` set before the deletion runs, which turns a refusal into "done") fails 2 tests.
  - The seam matches `CellReminderScheduler.deleteUnit` and `deleteCell` (lib/reminders/cell_reminders.dart:164-185: delete, then cancel).
  - After a kept deletion, the screen gets `WriteDone` and the error is logged once as a warning by its type.
- The texts:
  - The table in the correction report matches the five .arb files.
  - The date comes first in en, fr and es; de and pl already had it first.
  - `{date}` and `{limit}` appear in all five languages.
  - "(edited)" stands right after the number, and after the sentence only when no number is shown.
  - C7a, C7b and my N10 ("(edited)" dropped when no number) each fail tests.

**5. Every fault again on 06d2dd1.**
- All fail a test: M1 to M10; O1 to O16; F1 to F11, F11b and F13; F12 rebuilt; C2 to C7.
- My 13: 12 fail a test; N1 passes. O17 was not run (wall lens).

**6. "For tasks H and I": two lines are wrong and some are missing.** The corrected lines are at the end of this report.

**7. What main gained.**
- `partNotFilledByDiver` is only raised for worksheet column limits (lib/rules/judge_run.dart:960), not for the age of a cell.
- If it ever reached the home screen, it would fall to `cannotJudgeOther` ("the application cannot name the reason."), which is honest. This is still right.
- The home screen reads no value type of the format: only `Known` and `Undecided` of names, via format_values.dart.

### Must be corrected before the merge
1. **A screen can stay on old data for ever after an error on the change signal (P9).** lib/ui/common/reading_view_model.dart, `_onDay` (line 168) and `_signalFailed` (lines 184-191).
   - Correction: while the subscription is gone, a new day goes through `start()`, which subscribes again (for example `_subscription == null ? start() : reload()`). Or `_signalFailed` also stops listening to the day until `retry`.
   - Add a test: a stream error, then a new day, then a change gives a read.
   - H and I inherit this base, so it is cheapest now.
2. **The title of the app bar is cut at 200% on every screen, and the 200% test hides it.** test/ui/screens_test.dart, `_expectNoTextCut`, the `inBar` exception.
   - Smallest correction:
     - One shared bar in lib/ui/common whose title wraps (no `maxLines`) and whose `toolbarHeight` grows with `MediaQuery.textScalerOf`.
     - Use the name under the icon, "CCR Checklist" (REQUIREMENTS.md, "Name"), on the home screen: it fits on 2 lines. "Universal CCR Checklist" needs 3.
     - Remove the bar from the exception, so that the titles of H and I are checked.
   - This is a choice of presentation for the main session (D20), not a question for Arnaud.

### Should be corrected, can come later
1. **The card's drawing order is untested against its label (N1 passes).** Add the comparison my probe makes (label == the drawn Texts joined, in the five languages, on the long fixture) to test/ui/home/home_screen_test.dart. Do it in the same small round as the two "Must" items.
2. **The "gone" latch is opt-in (P11).** Either make `isGone` abstract (lists return false), or add a `RowReadingViewModel` base where it is required. At least, the briefs of H and I should require one test per row view model: "after gone, a new row with the same number is never shown". For tasks H and I.
3. **A change stream that closes is silent (P12: `Ready(v1)` for ever).** Add an `onDone` that is treated like `onError`. Wave 4 or now.
4. **`AppNavigation.onUnknownRoute` logs nothing.** A mistake in a helper of H or I silently shows the home screen. Log a fixed warning with the route name. Tasks H and I.
5. **The reading order of `UnitPositions` drawn on its own is tested in English only.** Add one more language when I uses it. Task I.

### Remarks
- One long label per card is allowed by the research. The TalkBack pass on a device decides whether it is usable (R8.11, F8.20).
- The author ran `git checkout` on one file in his worktree (reported by him). No effect on the commits.

### Questions for Arnaud
None.

### Corrected lines for "For tasks H and I"
- **Replaces "Wrong arguments give no route."** (it contradicts the line the round added): "`onGenerateRoute` gives no route for an unknown name or wrong arguments; `MaterialApp` then asks `AppNavigation.onUnknownRoute`, which shows the home screen with no exception and no log. Check in your own tests that each helper opens YOUR screen."
- **Replaces the round's line on `isGone`:** "A view model of one row MUST override `isGone`, or a deleted row shows as data and a new row that takes its number is shown in its place (D48 (d)):
  - the unit: `isGone(UnitDetail? d) => d == null`, with `goneText(texts, DiverRowKind.unit)`;
  - the cell: `isGone(CellDetail? d) => d == null`, with `goneText(texts, DiverRowKind.cell)`;
  - the level editor: catch `DiverRowGoneException` in `read` and return a value that `isGone` recognises; uncaught, it is a failed read with "Try again".

  Once a read says gone, the base shows `ScreenGone` and reads nothing more. Give `ReadingBody(..., gone: goneText(...))`. Each row view model has a test: after gone, a signal and a new row with the same number show nothing new."
- **Added after the screen cases line:** "The bar titles are left out of the cut-text check until the shared bar exists (see the review); do not copy `AppBar(title: Text(...))` with a long title." Drop this line once "Must" 2 is done.
- **Added, if "Must" 1 is corrected:** "After an error on the change signal, a new day subscribes again before it reads."

**Verdict: do not merge yet.** Two small corrections ("Must" 1 and 2); "Should" 1 can go in the same round.

Scratch: /tmp/claude-1000/s/825097398976/scratchpad/rc-g-frame, 92 MB, with the build and .dart_tool folders of the copy deleted.
