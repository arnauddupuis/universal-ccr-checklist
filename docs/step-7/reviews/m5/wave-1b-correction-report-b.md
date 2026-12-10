## Task B, wave 1: the correction round (D87)

All four points of D87 are done. `tools/check.sh` exits 0 on my last commit `53caa7b`, with a clean tree.

### Before I started
- **Checks:**
  - toplevel: the worktree path;
  - branch: `worktree-wf_b311784e-061-2`;
  - HEAD: `e2d596d`;
  - `git status --short`: empty.
- **`git merge-base --is-ancestor main HEAD` exits 1.** This is expected: main has moved past the cut (merge-base = `c6ec7f5`), and the brief says D87 is on main and not in the worktree. I went on.
- **Reports read:** `wave-1b-report-b.md` and `wave-1b-review-b.md`, both whole.
- **The map's statements I relied on, verified in the code:**
  - `_modelChanged` dropped the box without keeping the place (`_redo = null`).
  - `_keepPlaceWithoutTheOffer` clamps at the top of the list.
  - The old test `_whollyInView` measured only `runBox.<key>`.

### tools/check.sh
- Run on `53caa7b` with a clean tree. Last lines:
  - `06:59 +6611 ~1: All tests passed!`
  - `02:05 +10: All tests passed!` (integration tests on the Linux target)
  - `PASS`, `real 10m2.490s`, **exit 0**
- Log: `/tmp/claude-1000/s/999080772659/scratchpad/wave1-b/check3.log`.
- **The two slowest tests of my files** (from `build/test-report.json`):
  - 2343 ms: "CHK-30: the real repository gives the view…" (it builds the real reads first).
  - 1887 ms: "decision D87 (2), text at 100%: Go… brings the WHOLE row R37…".
- `git status --short` after the run: empty.
- `python3 -I tools/gate.py M7`: CHK-28, CHK-29 and CHK-30 are each proven by 2 test files; `M7: 35 requirements, 8 not proven`. Unchanged from the first round.

### Commits
- `13d8bec`: point (4).
- `d6d22b8`: points (1) and (2).
- `53caa7b`: point (3).
- `git status --short`: empty.

### (1) The list keeps its place in every branch (done, `d6d22b8`)
**What changed in `lib/ui/run/run_screen.dart`:**
- **One function, `_dropOffer({answered})`, is now the only way the box goes.** It handles "Not now", "Go", a change, a timer started, the run closed, and a return to the front that makes no offer.
- **It measures before the frame:** it calls `_keepPlaceWithoutTheOffer` with the height of the box from the last layout and the scroll position, then the `setState` follows.
- **(ii) Typing in a field leaves the box in place.** A change made while a field of this screen has the focus, with no pointer on the screen, counts as typing.
  - The box then stays, and the field is remembered (`_typedIn`).
  - A `FocusManager` listener drops the box, with the place kept, when that field loses the focus.
- **A touch drops the box at once.** A `Listener` around the body tracks the pointers; a pointer counts until a microtask after it is lifted, so the tap it ends still counts. A tick is therefore a touch, even while a field has the focus.
- **A timer started also drops it at once.** This is detected in `_modelChanged`, as before, but now through `_dropOffer`.
- **(iii) At the top of the list, where it cannot scroll back:**
  - The part of the box's height that scrolling cannot give back becomes an empty band at the top of the list content (`runOfferBand`). So nothing on the screen moves.
  - After each scroll of the diver ends, once the list is still, the band shrinks by what the list was scrolled down, never more. The list jumps back by the same amount in the same frame, so nothing moves then either. A scroll in progress is never interrupted.
  - Why this holds: the list's content offset changes by exactly the height the viewport gains, so every point keeps its y position.

**Tests** in `test/ui/run/redo_offer_test.dart`, on the real list (412 × 915, with a navigation bar), at 100% and 200%, measured to 0.01 px:
- A tick of the first step: the box goes at once, and the row stays in place.
- R35's "Start timer" tapped, then the real repository's read with the timer started: the box goes, and both the row and its "Stop" stay in place.
- Typing in the first header field at the top:
  - while the field has the focus, the box stays and the field does not move;
  - when the focus leaves, the box goes, the field is at the same place, and the band exists;
  - after a slow scroll of the diver, the field does not move when the band is taken back, and the band has shrunk.
- A header value typed, then a tick while the field still has the focus: the box goes at once, and the row stays in place.
- The worksheet reading far down: the box stays while the field has the focus, and goes when the focus leaves, with the field in place.
- "Not now" and "Go": the earlier tests are kept.

**Faults**, each planted alone in my scratch copy and run against this test file:

| Fault | Tests that failed |
|---|---|
| F1: the timer branch without the place kept | 2 (the timer, at 100% and 200%) |
| F2: the box dropped while a field has the focus | 6 |
| F4: no band (the old clamp) | 2 (typing at the top) |
| F5: the band taken back without scrolling back | 4 |
| F6: pointers not seen, so a tick while typing waits | 2 |

Log: `scratchpad/wave1-b/faults2.log`.

### (2) "Go" brings the whole row into view (done, `d6d22b8`)
- **The code:** `_redoGo` goes through `_dropOffer`, then `_bringIntoView`. That calls `Scrollable.ensureVisible` on the whole row's subtree, which puts the row's top at the top of the list.
- **The new helper `_rowBroughtIntoView`** asserts on the bounds of the whole `RunRow`:
  - When the row fits in what the list shows (the list above the navigation bar), it asserts that the row, its tick box, its `TimedStepPart` and its timer button are all inside it.
  - Otherwise, it asserts that the row's top is at the top of the list.
- **The tests:** "Go" at 100% and 200%, plus the D61 (h) test ("Run again").
  - At 100% the row fits. The test asserts this, so it proves the whole-row branch.
  - At 200% the row is taller than the list, so it proves the top-at-top branch.
  - The picture at 200% still shows "Start timer" on the screen.
- **Fault F3** (only the tick box brought into view, `keepVisibleAtEnd`): 3 tests failed (both D87 (2) tests and D61 (h)).

### (3) The tests no longer depend on the clock of the machine (done, `53caa7b`)
- **New helper `changedAt(read, at)`** in `test/ui/run/real_sidewinder_reads.dart`:
  - It returns the repository's view with its last change at `at`, the instant of the clock the screen is given, so no time has passed and no box shows, whatever the delay or the date.
  - It asserts that its copy of the view equals the original, so a field the copy forgets fails.
- **The screen cases:** `screenCaseNow()` for the cases. The real Sidewinder cases in `run_cases.dart` (`_openReal`) now show no box, and assert it. The one explicit case, `_openRealWithTheOffer`, still shows the box; `screens_test` and `screens_room_test` pass in the five languages at 100% and 200%.
- **Tests opened by the route** (which always uses the clock of the phone): `systemNow()` at the opening. The elapsed time is only the test's own seconds.
- **Every test and case changed, each for this one reason:**
  - `focus_release_real_test.dart`: 4 places. The two "Not now" touches are taken out and replaced by `expect(redoOffer, findsNothing)`.
  - `worksheet_focus_real_test.dart`: `open()`. The "Not now" touch is taken out and the expectation added.
  - `bring_back_real_test.dart`, `parts/worksheet_lines_real_test.dart`, `run_no_question_ids_test.dart` (one import that became unused was removed) and `worksheet_most_serious_real_test.dart` (2 places).
  - `screen_cases/run_cases.dart`: `_openReal`.
- **Fault:** `changedAt` keeping the old last change makes 100+ tests fail, among them the D80 (h) tests, the worksheet focus tests, and every real Sidewinder screen case except the case of the box.

### (4) The re-export (done, `13d8bec`)
- No rule keeps `lib/ui` from importing `lib/rules` in general. The only such rule is `test/ui/run/timer_model_sources_test.dart`, and it covers only `timer_model.dart`: "no file of lib/ui imports lib/rules/timer_model.dart". Also, `run_texts.dart` already imports `rules/judgement.dart`.
- So I dropped the export from `run_view.dart`. The types are now imported where they are used: `redo_offer_box.dart`, `run_screen.dart` and `run_cases.dart`.

### Existing tests corrected
- **In `test/ui/run/redo_offer_test.dart` (written in the first round of this task):**
  - "a reading typed far down": the box now stays until the focus leaves.
  - "a value typed in the header: the box goes": replaced by the typing-at-the-top tests.
  - "Go… R37 in view" and D61 (h): they now assert on the whole row.
- **The point (3) tests above.**
- No assertion was weakened.

### The pictures
I made them again with a scratch test in my copy (Roboto and the Material icons of the SDK, 412 × 915, navigation bar 48). The four committed pictures came out **byte-identical** (`cmp`), so none is committed again.

I also made pictures of the new behaviours and looked at them:
- **`typing-en-200`:** the box is shown, and "Invented AB" with its cursor is in the Diver field just under it.
- **`focus-left-en-200`:** the box is gone. The Diver and Date fields are at exactly the same place, under an empty band of about 450 px below "0 / 34". This band is the cost of the rule at 200%: it stays until the diver scrolls.
- **`after-go-en-200`:** step 31 is at the top of the list with its text, "Not answered", its duration and "Start timer" in view. Its notice continues below the screen.

### FOR THE DEVICE TESTER
- The steps of the first report still hold, with these changes:
  - Typing in a field no longer makes the box go while the field has the focus.
  - The box goes when the field is left (keyboard "Done" or "Next", or a touch on a sheet or menu), with nothing moving.
- **At 200%, at the top of a new run:** type in Diver, then leave the field. The field must not move, and an empty band shows above it. Scroll down a little and stop: nothing must jump, and the band shrinks.
- **"Start timer" with the box shown,** at 100% and 200%: the row and its "Stop" must not move.
- **A tick while a field still has the focus:** the box goes at once, and the row ticked does not move.
- **"Go" at 200%:** step 31 is at the top. The rest of the row, including its notice, needs a scroll.
- **Not tested here:** with TalkBack, a double-tap on a tick while a field has the focus sends no pointer. That tick would count as typing, so the box would stay until the field is left.

### What I did not do
- I started no device and no Android build.
- I changed no seam.
- I used no shared file beyond the tests that D87 names. `real_sidewinder_reads.dart` and the four other real-list tests were changed only under point (3).
- My scratch copy's `build` and `.dart_tool` are deleted.
- The first implementer's scratch picture test was removed by my sync of the copy. I wrote a new one: `scratchpad/wave1-b/copy/test/pics/`.

### Questions for Arnaud
none
