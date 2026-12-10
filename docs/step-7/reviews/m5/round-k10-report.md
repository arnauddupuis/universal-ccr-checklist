## Round K10: the box of the offer to redo the positive check (decision D88)

All three letters are done and committed. `tools/check.sh` exits 0 on my last commit `f996ac3`, and the tree is clean.

**Seams changed:** none. I did not touch `runs_repository.dart`, `run_view.dart`, `run_row_parts.dart`, `timer_alerts.dart`, the route arguments, `CompleteButton` or `RunClosingMenu`.

**Sentences of the brief the code proved false:** none. I checked these in the code before building on them:
- `_dropOffer`, `_keepPlaceWithoutTheOffer` and the `runOfferBand` band are as the brief says.
- "Not now" and "Go" both go through `_dropOffer(answered: true)`.
- "Go" was `FilledButton.tonal`.
- The unit notice draws two plain `TextButton`s of the theme.
- The return to the front sets `_redo = offer` without clearing `_typedIn`.
- The route gives the screen the clock of the phone (`RunRoutes.runScreenOf`, `now = systemNow`), and `openRun` takes no clock.

### Checks and commits
- **Before any change**, on `93b6c98` with a clean tree: `7284 ~1: All tests passed!`, integration tests on Linux `+10: All tests passed!`, `PASS`, **exit 0**. Log: `/tmp/claude-1000/s/999080772659/scratchpad/trip-k10/check-before.log`.
- **On `f996ac3`:** `05:22 +7301 ~1: All tests passed!`, integration tests on Linux `02:00 +10: All tests passed!`, `PASS`, **exit 0**. Log: `.../trip-k10/check-after.log`.
- **Worktree checks:** the toplevel is the worktree path above, the branch is `worktree-wf_b0d852c5-ad3-1`, and `93b6c98` is an ancestor of HEAD.
- **Commits** (all from `93b6c98`):
  - `255dd02`: letters (a) and (b), and the `_typedIn` fix, the return-to-front test and the height comparison of (c).
  - `ae890c7`: the clock part of (c).
  - `f996ac3`: the four pictures.
- `git status --short`: empty.

### (a) No empty band when the box goes by its own buttons (done, `255dd02`)
**What changed in `lib/ui/run/run_screen.dart`:**
- `_dropOffer(answered: true)` ("Not now" or "Go") now calls a new `_giveBackTheRoomOfTheOffer()`. It scrolls the list back by the height of the box plus any band left earlier, as far as the list can go. What it cannot give back is not kept as a band: the list ends at its top, with the first field right under "0 / 34".
- In the middle of the list the place is kept exactly as before.
- Every other way the box goes is unchanged: typing then leaving the field, a tick, a timer, a return to the front with no offer, the run closed. They still keep the place, with a band where scrolling cannot give it back.

**Tests** in `test/ui/run/redo_offer_test.dart`, on the real list (412 × 915, navigation bar 48), each at 100% and 200%, with a controlled clock:
- **"Not now" at the top:** the band has height 0, and the first header field is where it is on the same screen opened 1 s under the delay. The comparison is to 0.01 px, top, left and height, both in the frame the box goes and after the frames.
- **"Not now" far down** (at the R42 worksheet): every row on the screen is at the same place with the same height, in that frame and after. There is no band, and once the list is back at its top the first field is at the no-offer place.
- **"Go" from the top:** no band, R37 brought into view, and the first field at the no-offer place once the list is back at its top.
- The existing tests for typing at the top, a tick and a timer pass unchanged.

**Faults** (each planted alone in the scratch copy):

| Fault | What failed |
|---|---|
| F1: the band left after "Not now" | 2 tests: `Expected: <0> Actual: <356.0>` at 100%, `<455.33>` at 200% |
| F2: the rows not scrolled back after "Not now" in the middle | 2 tests: `Expected: -22.0 (±0.01) Actual: <-378.0>` at 100%, `-1030.67` against `-1486.0` at 200% |

### (b) The two buttons look like the buttons of the unit notice (done, `255dd02`)
- **The change:** in `lib/ui/run/redo_offer_box.dart`, "Go to the positive check" is now a `TextButton` with the same style as "Not now". These are text buttons of the theme at the end of the box, laid out by the same `Wrap`: side by side, or one under the other when they do not fit.
- **No shared widget.** The two `Wrap`s differ in what each screen asks for:
  - the run screen needs `runScreenTouchTarget` and `touchTargetSpacing`;
  - the unit notice uses the theme's default size and 8 dp of spacing.

  A shared widget would need both as parameters to save about ten lines. `lib/ui/units/unit_screen.dart` is untouched and its tests pass unchanged.
- **What holds for the two buttons, and what proves it.** The guideline tests of the run screen (`run_screen_guidelines_test.dart`) never show the box. So I added 8 tests to `redo_offer_test.dart`: the four themes at 100% and at 200%, each opened through the real app with the brightness and high contrast of the phone, and each asserting which theme it got. Each checks that:
  - both buttons are `TextButton`s, with no filled, elevated or outlined button in the box;
  - both labels have the same colour;
  - each button is whole inside the box and above the navigation bar, and its label is not cut;
  - each button is at least `runScreenTouchTarget` (64 dp) wide and high;
  - the two buttons do not overlap, and sit side by side or one under the other;
  - every text of the box holds 7:1 (`CustomMinimumContrastGuideline`, `minimumRatio: 7`).

  All 8 pass.
- **Fault F5** (the tonal button back): all 8 fail with `Found 1 widget with type "TextButton"`.

### (c) The tests the review of the correction found missing (done)
- **The return to the front that makes no offer keeps the place** (`255dd02`, at 100% and 200%):
  - The setup: the box shown far down the list, then the run read again with its last change at the clock (the box stays), then the app left and brought back.
  - The result: the box goes, and every row is at the same place with the same height, to 0.01 px.
  - Fault F3 (`setState(() => _redo = null)` in that branch) fails both tests: `-22.0` against `-378.0`, and `-1030.67` against `-1486.0`.
- **`_typedIn` is cleared when a new offer is shown:**
  - The test: a value typed in Diver with the box shown, the app left, the clock set past the delay again, the app brought back. The new box shows and the field still has the focus. When the focus leaves, the box is still there; "Not now" then removes it.
  - The correction is one line in the lifecycle branch: `_typedIn = null;` before `_redo = offer;`.
  - Fault F4 (that line removed) fails the test: `Found 0 widgets with key [<'redoOffer'>]`.
  - I wrote the line just before the test, not after it; F4 proves that the test fails without the line.
- **The clock** (`ae890c7`):
  - `run_opens_at_top_test.dart`: `_views` gives the views to the screen via `changedAt(RunOpened(...), systemNow())`. Each of the four openings now asserts that no box shows.
  - `outcomes_test.dart`: the route always gives the screen `systemNow`, and the test cannot pass a clock through `RunRoutes.openRun`. So `_Counting`, the real repository the screens read through, overrides `run()` to return `changedAt(read, systemNow())`. The checks of the file read through `fx.runs`, not through `_Counting`. `_run` now asserts that no box shows after the opening.
  - Fault F6 (the override returns the read as it is): 15 tests fail with `Found 1 widget with key [<'redoOffer'>]`.
  - Fault F7 (the views keep the database's last change): all 3 tests of the top-of-run file fail the same way.
- **The worksheet-far-down test compares the height too:** `_samePlace` got an optional `height:`, used in its three lines.
- Fault log: `/tmp/claude-1000/s/999080772659/scratchpad/trip-k10/faults.log`.

### The pictures, and what I saw
They were made by a test in my scratch copy: the real list, state `ready`, 412 × 915 with a bar of 48, Roboto and the Material icons of the SDK. They are committed in `docs/step-7/trip-device-run/`:
- **`k10-box-100.png`:** the blue box with its sentence. "Go to the positive check" and "Not now" are both dark text on the blue, side by side at the right, like the unit notice. There is no grey pill.
- **`k10-box-200.png`:** "Go to the positive check" fills one line and "Not now" is under it; both are whole. The sentence scrolls inside the box, with its scroll bar, and "again" is cut at the bottom edge. This is the known point kept for wave 2 (D87 (d)), and this round does not change it.
- **`k10-after-not-now-top.png`:** "0 / 34", then the Diver field right under it, with no blank band. It matches the device's picture 31.
- **`k10-after-typing-top.png`:** after typing "Invented AB" in Diver with the box shown and leaving the field, the empty band is still there above Diver. This is unchanged, as the brief asks.

### Existing tests changed, each with its reason
- **`redo_offer_test.dart`, the worksheet-far-down test:** its three `_samePlace` calls now also compare the height ("Should be corrected" 4). This is stronger. The helper's default behaviour is unchanged for every other caller.
- **`run_opens_at_top_test.dart`, `_views`:** the views are last changed at the clock of the phone ("Should be corrected" 3). Four `expect(_redoOffer, findsNothing)` were added, and the fixture line of the file header names the invented last change.
- **`outcomes_test.dart`:** `_Counting.run` was overridden, for the same reason, and one `findsNothing` was added in `_run`.
- No assertion was weakened, and no test was skipped or deleted.

### For the device tester
1. **"Not now" at the top**, with the clock forward by 7 h, at 100% and 200%: "0 / 34" then 'Diver:' directly, with no blank band. This is the opposite of picture 33.
2. **"Not now" far down:** scroll to step 30 or later with the box shown and touch "Not now". The rows on the screen must not move.
3. **"Go" from the top:** step 31 is at the top, and nothing is blank when you scroll back up.
4. **The box at 100%:** "Go to the positive check" is dark text like "Not now", not a grey pill. Compare it with the notifications notice on the unit screen.
5. **The box at 200%:** the two buttons are one under the other and both are whole.
6. **Unchanged:** type in Diver with the box shown, then leave the field. The band stays, as before.

### Decisions taken
- When "Not now" or "Go" is touched while the list is between its top and the height of the box, the list goes to its top. Rows above move up by what scrolling cannot give back. This is the closest to keeping the place without a band.
- A band left by an earlier box is also removed by "Not now" or "Go", with the scroll compensating as far as it can.
- The return to the front that makes no offer keeps today's rule (place kept, band where needed). It is neither one of the box's buttons nor something the diver did in the list.
- There is no shared widget for the actions of an information box; the reasons are under (b).

### What I did not do
- I started no device and no Android build.
- I changed no text, rule, content sheet or seam, and nothing that a run records.
- I did not touch `unit_screen.dart`, `run_cases.dart` or the screen cases.
- I did not fix the sentence scrolling inside the box at 200% (kept for wave 2).
- The scratch copy's `build` and `.dart_tool` are deleted. The copy itself, its picture test and the logs remain in `/tmp/claude-1000/s/999080772659/scratchpad/trip-k10` (160 MB).

### Questions for Arnaud
none
