## Review of the correction round of task B, wave 1 (D87): the offer to redo the positive check

**Verdict: merge.** The whole check exits 0. In my own probes on the real Sidewinder list nothing moved under the diver's finger, the offer wrote nothing, and every keystroke was saved. I found nothing that makes a diver see or record something wrong, lose what he typed, or be unable to use a screen. Six points can wait until after the merge. The two most important:
- One branch where the box goes has no test: coming back to the app after the run was changed. If its code breaks, the list jumps 356 px at 100% and 455 px at 200%, and no test fails.
- At 200%, after "Go", the "Start timer" button is below the screen with the test font.

### 1. What I reviewed
- **Diff:** `GIT_OPTIONAL_LOCKS=0 git diff e2d596d 53caa7b`, 3 commits, 12 files, +596 and −177 lines:
  - `13d8bec`: point (4);
  - `d6d22b8`: points (1) and (2);
  - `53caa7b`: point (3).
- **Checkout:** a detached checkout of `53caa7b` in `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_9c96b3e6-40b-4`.
  - `git rev-parse --show-toplevel` gives that path.
  - `git rev-parse HEAD` gives `53caa7b025ef9681855c0310c298e8e9ba44d3ff`.
- **Read:** the whole diff, the code of `lib/ui/run/run_screen.dart` around it (`_bringIntoView`, the lifecycle handler, `_placeOnce`, the list), and the earlier review `docs/step-7/reviews/m5/wave-1b-review-b.md` in the main checkout.

### 2. Checks
- **`tools/check.sh`**, run once, first, in the review checkout:
  - `git status --short` before: empty.
  - Unit tests: `05:28 +6611 ~1: All tests passed!`
  - Integration tests on Linux: `02:53 +10: All tests passed!`, then `PASS`, `real 10m17.073s`, **exit 0**.
  - `git status --short` after: empty.
  - Log: `/tmp/claude-1000/s/999080772659/scratchpad/rv2-wave1-b/check.log`.
- **`python3 -I tools/gate.py M7`:** CHK-28, CHK-29 and CHK-30 each give `2 test file(s): test/rules/redo_offer_test.dart, test/ui/run/redo_offer_test.dart`, and the total is `M7: 35 requirements, 8 not proven`. This is unchanged from the first round.
- **Probes and faults:** run in one scratch copy, `rv2-wave1-b/copy`. I deleted the copy afterwards, with its `build` and `.dart_tool` folders.
  - Probe file `zz_probe_test.dart`: the header of `redo_offer_test.dart` (412 × 915, navigation bar 48, real Sidewinder reads, a controlled clock at 3 × the delay), plus my own tests.
  - The fault log is `rv2-wave1-b/faults.log`.
- **faketime:** not installed (`which faketime` finds nothing). How I checked the clock instead is in point (4) below.
- **Not run:** anything on a device. See "For the device tester".

### 3. My lens, point by point

**(1) Nothing moves under the fingers.** Each probe measured the place before and after, at 100% and 200%, first after one frame, then after the screen settled. The place change is the movement of the element's top-left corner (top and left) and its change in height.

| Way the box goes | 100% | 200% |
|---|---|---|
| A tick in the middle of the list (R26) | row and tick box: 0.0000 px | 0.0000 px |
| Typing "I", "In", "Inv", "Inve" in Diver, at the top | box stays after each key, field 0.0000 px | same |
| Then a touch on the second header field | box goes, both fields 0.0000 px, a band is added | same |
| "Not now" at the top | field 0.0000 px, a band is added | same |
| "Not now" in the middle of the list | row 0.0000 px, no band | same |
| Worksheet R42 far down: "4" then "47", then "Done" | box stays while typing, then goes; field 0.0000 px in the frame it goes | same |
| Typing, then the run re-read with a recent last change, then the app left and brought back | box goes, field 0.0000 px, band added, focus kept, "Inv" kept | same |
| Box shown in the middle of the list, same re-read, left and back | row 0.0000 px | same |

- **The saves on the fake while typing:** `saveRunText(41, diverName, I)`, `… In`, `… Inv`, `… Inve`, one per change, with the box still shown. The worksheet gave `saveNumber(… 4 …)` then `saveNumber(… 47 …)`.
- **A timer started:** I did not probe this myself. The implementer's R35 test at 100% and 200% fails under my fault (a) below, so it measures the place.
- **What I saw after "Done" at 200%:** the field stays at its place in the frame the box goes. Over the next 2 frames, the list then scrolls 260 px.
  - My frame-by-frame probe (G) shows why. "Done" moves the focus to the next element, which is at y 1039.7, below the end of the list (y 867), and the framework scrolls it into view.
  - Without the box, the same element is at y 584 and nothing scrolls.
  - So this scroll comes from the focus moving on, not from the box going. Still, the device tester should look at it.

**(2) The offer still changes nothing.**
- `runs.calls` is `[]` after the opening (probe A asserts it), after "Not now" (C and C2), after "Go" (D), and after a return to the front (E2), at both sizes.
- The only writes I saw were the diver's own tick or keystrokes.

**(3) "Go".**
- **At 100%:**
  - what the list shows: y 104–867;
  - the R37 row: y 104–722;
  - its timer part: y 298–714;
  - its "Start timer" button: y 442–506.
  - So the whole row is in view, both from the top of the list and from the end of the list (probe D2).
- **At 200%:**
  - the row is y 240–2266, taller than the list (y 240–867), and its top is at the top of the list;
  - "Start timer" is at y 1346–1426, about 480 px below the screen;
  - the test only asserts "top at top" in this case.
  - The implementer's picture, made with Roboto, shows "Start timer" in view. The test font has wider letters, so the real layout is shorter, but no test proves the button is in view at 200%. See "Should be corrected" 2.

**(4) The clock of the tests.**
- **Search for `DateTime.now`** in `test/ui/run` and `test/ui/screen_cases`. Neither hit is about the offer:
  - `run_seams_test.dart` L155 and L159 test the phone clock itself;
  - `open_run_test.dart` L275 uses an invented view, and no invented view sets `positiveChecks` (the only places that read it are the fake and `run_cases.dart`).
- **Touches of "Not now":** none left outside `redo_offer_test.dart`.
- **`changedAt`** asserts that its copy of the view equals the original, so a field it forgets fails.
- **Screen cases:**
  - `_openReal` sets the last change to the clock of the cases and asserts that no box shows;
  - `_openRealWithTheOffer` asserts that the box shows;
  - both use the fixed `screenCaseNow`.
- **How I checked without faketime:** I copied a test, made its views' last change "now" (which is what a machine clock earlier than the fixture plus the delay gives), and ran it again.
- **A test of `test/ui/run` still depends on the wall clock: `run_opens_at_top_test.dart`.** It opens the real repository's views (last changed 2026-12-06 06:00 UTC) through the route, which reads the phone clock.
  - I added a print in my copy: `PROBE H box 1` today.
  - With the views' last change set to now: `PROBE H box 0`.
  - All 3 tests pass both ways. See "Should be corrected" 3.

**Every hunk belongs to a point:**
- (4): the `run_view.dart` export removed, and the imports in `redo_offer_box.dart`, `run_screen.dart` and `run_cases.dart`.
- (1): `_dropOffer`, the band, the focus listener, the pointer `Listener`, `_changed`, the lifecycle branch, and the closed-run branch in `_modelChanged`.
- (2): `_redoGo`.
- (3): every changed test file and `run_cases.dart`.
- **No seam changed:** nothing in `lib/rules` and nothing in `lib/data` beyond the export line. Nothing a run records or judges changed.

**Changed lines of existing tests, with their reason:**
- The "Not now" touches in `focus_release_real_test` and `worksheet_focus_real_test` became `expect(redoOffer, findsNothing)`. This is stronger.
- "a change of a row: the box goes" became the tick tests, which assert the same and the place too.
- "a value typed in the header: the box goes" was removed. D87 (1)(ii) changes that behaviour; the typing-at-the-top tests replace it.
- `_whollyInView` became `_rowBroughtIntoView`, which is stronger at 100%.
- In the worksheet-far-down test, `expect(tester.getRect(field), before)` became `_samePlace`. That checks only top and left, to 0.01 px, so it is a slight weakening (the size is no longer compared). See "Should be corrected" 4.

**Faults I planted** (each alone, with one line changed, run against `redo_offer_test.dart` and my probe file):

| Fault | Tests of the branch that failed |
|---|---|
| (a) `_dropOffer` without `_keepPlaceWithoutTheOffer` | 10 (tick, timer, typing at the top, tick while typing, worksheet: each at 100% and 200%). **No "Not now" test failed.** |
| (b) the band taken back whole, not by what was scrolled | 2 (typing at the top, 100% and 200%) |
| (c) a pointer forgotten at once on lift, not after a microtask | 2 (tick while a field has the focus) |
| (d) the return to the front drops the box with `setState(() => _redo = null)`, so the place is not kept | **0.** My probes E and E2 show the field or row jumping −356 px at 100% and −455.3 px at 200%. |
| (e) the box never goes when the focus leaves | 4 |

### 4. Must be corrected before the merge
None.

### 5. Should be corrected (later)
1. **Two branches keep the place with no test proving it.**
   - The return to the front that makes no offer (`didChangeAppLifecycleState`, `if (_redo != null) _dropOffer();`): fault (d) fails no test, and the jump would be 356 or 455 px.
   - "Not now": fault (a) fails no "Not now" test.
   - Fix: add both cases to the D87 (1) tests, measuring the place to the pixel. My probes E2 and C2 show how.
2. **"Go" at 200% leaves "Start timer" about 480 px below the screen with the test font** (row y 240–2266, button y 1346–1426).
   - When the row is taller than the list, D87 (2) is met only as "top at top", and no test proves the timer button is in view.
   - Fix: when the row does not fit, bring the `TimedStepPart`, or its button, into view, and assert on the button. At the least, the device tester must check it with Roboto.
3. **The box still depends on the wall clock in tests outside the changed set.**
   - `test/ui/run/run_opens_at_top_test.dart`: the box shows today and would not before 2026-12-06 12:00 UTC. It passes both ways (checked).
   - `test/completion/outcomes_test.dart`: its `startApp(clock: …)` is not the clock the route gives the screen (`runScreenOf` defaults to `systemNow`), so all 9 openings show the box today (`PROBE O box 1` ×9).
   - Fix: give these views `changedAt(…, systemNow())`, as point (3) did elsewhere.
4. **`_samePlace` replaced exact `Rect` equality** in the worksheet-far-down test, which no longer compares the size. Fix: also compare the height, with the same epsilon.
5. **`_typedIn` is not cleared when a return to the front makes a new offer** (`setState(() { _redo = offer; … })`).
   - If the diver typed with the box shown, left the app for longer than the delay with the field still focused, then came back, the new box would go at the next loss of focus, without being answered.
   - This is rare and nothing is written. Fix: set `_typedIn = null` when a new offer is shown.
6. **At the top, the band left by the box stays until the diver scrolls.** At 200% this is an empty space of about 455 px above Diver (the implementer's `focus-left-en-200` picture). This is by design. The device tester should judge whether it reads as a blank screen.

### 6. Requirements without a test, and gaps of the trace
- CHK-28, CHK-29 and CHK-30 are each proven by `test/rules/redo_offer_test.dart` and `test/ui/run/redo_offer_test.dart`, and the gate is unchanged.
- I did not re-read section 4 of the trace: this round changes no requirement.

### 7. What I did not review
- Device behaviour.
- The pictures: the implementer reports they are byte-identical, and I did not regenerate them.
- The merge with tasks A and D.
- Any file outside the correction's diff, beyond the reads named above.

### FOR THE DEVICE TESTER
- **At 200%, top of a new run, with the box shown:**
  - Type in Diver. The box stays and the field does not move.
  - Press "Done" or touch another field. The box goes, nothing moves, and an empty band shows above Diver.
  - Scroll down a little and stop: nothing jumps, and the band shrinks.
  - Say whether the band reads as a blank screen.
- **At 200%, a worksheet reading far down:** type, then "Done". The box goes without the field moving. Then the list may scroll to show the next field, as it does without the box (260 px with the test font). Say whether this reads as a jump.
- **"Go" at 200%:** is R37's "Start timer" on the screen without scrolling (Roboto)? With the test font it is about 480 px below the screen.
- **"Start timer" (R35) and a tick, with the box shown, at 100% and 200%:** the row and its "Stop" must not move.
- **Box shown, type a value, leave the app (home button) and come back:** the box goes, and the field and the row stay where they were.
- **With TalkBack:** a double-tap on a tick while a field has the focus. The box is expected to stay until the field is left.
- **At the end:** set the clock back to automatic.

### Questions for Arnaud
none
