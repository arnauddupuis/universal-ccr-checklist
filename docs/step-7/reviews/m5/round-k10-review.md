## Review of round K10: the box of the offer to redo the positive check (decision D88)

**Verdict: merge.** All three letters are done as D88 asks. `tools/check.sh` exits 0. I found nothing that makes a diver see or record something wrong, lose what he typed, or be unable to use a screen. I found two gaps in the tests, listed under "Should be corrected".

### 1. What I reviewed
- **Commit:** `f996ac3d7488eb6b8d20966f9fc34cd277edc84b`, from branch `worktree-wf_b0d852c5-ad3-1`. The round is `git diff 93b6c98 f996ac3` (3 commits: `255dd02`, `ae890c7`, `f996ac3`).
- **Checkout:** a detached checkout in my own worktree, `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_b0d852c5-ad3-2`. `git rev-parse --show-toplevel` gives that path; `git rev-parse HEAD` gives `f996ac3d…`.
- **Files:** `lib/ui/run/run_screen.dart` (+41/−?), `lib/ui/run/redo_offer_box.dart`, three test files, and four pictures under `docs/step-7/trip-device-run/`.

### 2. Checks
- **`tools/check.sh`**, run once in the checkout. It ended with: `05:30 +7301 ~1: All tests passed!`, then the integration tests on Linux `02:48 +10: All tests passed!`, then `PASS`. **Exit code 0.**
- **`git status --short`:** empty before, empty after the check, and empty after I deleted `build/` and `.dart_tool/`. The check changed no tracked file.
- **`python3 -I tools/gate.py M5`:** "M5: 27 requirements, 1 not proven" (CHK-32). This is the same as at D88; the round changes no gate.
- **My probes and planted faults** ran in one scratch copy, `/tmp/claude-1000/s/999080772659/scratchpad/rv-trip-k10/copy`. I deleted that copy at the end. The probe sources remain in `/tmp/claude-1000/s/999080772659/scratchpad/rv-trip-k10/probe/`.
- **Not run (needs a device):** everything under "FOR THE DEVICE TESTER".

### 3. My lens, point by point

**(1) Each letter of D88.**
- **(a) No band after the box's own buttons.**
  - `_dropOffer(answered: true)` now calls `_giveBackTheRoomOfTheOffer()` (run_screen.dart L394-404). It scrolls back by the box height plus any earlier band, clamped at the top, and sets `_band = 0`.
  - Every other way the box goes still uses `_keepPlaceWithoutTheOffer()`, unchanged.
  - Fault R1 (the buttons use the old `_keepPlaceWithoutTheOffer`): the two "Not now at the top" tests fail (100% and 200%).
  - Fault R2 (no scroll back after a button): the two "Not now far down" tests fail.
- **(b) The buttons look like the unit notice's buttons.**
  - In `redo_offer_box.dart` L128, `FilledButton.tonal` became `TextButton`, with the same 64 dp style as "Not now". `unit_screen.dart` is untouched; the unit notice also uses two `TextButton`s in a `Wrap` (unit_screen.dart L333-347).
  - There is no shared widget. The two `Wrap`s differ in their sizes (64 dp and the spacing of the run screen, against 8 dp of spacing in the notice), so I accept that as honest.
  - Fault R4 (a grey "Go"): 8 tests fail.
  - Fault R5 (both buttons grey `#9E9E9E`): 8 tests fail, with ratios between 2.35 and 6.75 against the 7.0 asked.
  - Fault R6 (buttons of 48 dp): 8 tests fail.
- **(c) The missing tests.**
  - **`_typedIn` cleared on a new offer:** the fix is at run_screen.dart L656. Fault R8 (that line removed) fails the new test.
  - **The clock:** fault R9 (the views keep the database's last change) makes all 3 tests of `run_opens_at_top_test` fail, and 9 tests of `outcomes_test`.
  - **The return to the front with no offer keeps the place:** there are new tests at 100% and 200%, and my probe agrees (below).
  - **The worksheet-far-down test compares the height too:** `_samePlace(..., height: true)` is used on its three lines.

**(2) Every way the box goes, from my own probes.** The probes ran on the real Sidewinder list as `real_sidewinder_reads.dart` builds it, at 412 x 915 with a bar of 48, with the clock at the delay. Positions are "top" (offset 0), "little" (a third of the box height) and "far" (offset 3000). Each line gives how far the first row on the screen and the thing touched moved, and the band left.

| How the box goes | 100% | 200% |
|---|---|---|
| **"Not now", top** | first row −356 (the rows move up into the box's room); band 0; first field at 120, the same as with no offer (120) | −455.33; band 0; 256, the same as with no offer (256) |
| **"Not now", little** | the list goes to its top; rows −237.33; band 0 | −303.56; band 0 |
| **"Not now", far** | rows 0.00 in the frame and after; band 0 | 0.00; band 0 |
| **"Go", all three positions** | band 0; the list scrolls to R37 | band 0; the list scrolls to R37 |
| **Timer, top / little** | rows 0.00; band 356 / 237.33 (unchanged rule) | 0.00; band 455.33 / 303.56 |
| **Timer, far** | rows 0.00; band 0 | 0.00; band 0 |
| **Tick (R8 near the top, R29 far)** | the touched box and the first row 0.00; band 0 | 0.00; band 0 |
| **Typed then focus left, top** | the field 0.00 while typing and after; band 356 (unchanged) | 0.00; band 455.33 |
| **Typed then focus left, far** | the field 0.00 | not probed (see below) |
| **Return to the front with no offer** (top / little / far) | rows 0.00; band 356 / 237.33 / 0 | 0.00; band 455.33 / 303.56 / 0 |

Notes on the table:
- **"Not now" a little below the top:** the list goes to its top. This is the implementer's decision, and it matches D88: "at the top of the list the rows move up". The diver touched the box, not a row.
- **Typed, "little" position:** the probe typed "4" into a header field that saved nothing (no write), so the box rightly stayed. This is not a defect.
- **Typed, "far", 200%:** my probe found no whole field on the screen there. The existing worksheet-far-down test covers that case.
- **Probe 2, a band left by typing, then a new offer after a return to the front, then "Not now" or "Go":** band 0, and the first field at 120 / 256, the no-offer place. The code handles it, but no test does (see S1).

**(3) The offer changes nothing.** The fake's `calls` were empty (`[]`) after "Not now", after "Go" and after the return to the front, in every probe. The new tests also assert `runs.calls` is empty.

**(4) Letter (b).**
- `unit_screen.dart` has no change in the diff, and its tests pass unchanged within the whole check.
- The 8 new tests (4 themes x 100%/200%, each theme asserted) prove what holds for the two buttons:
  - both are `TextButton`s, with no filled, elevated or outlined button in the box;
  - both labels have the same colour;
  - each is whole in the box and above the navigation bar, and its label is not cut;
  - each is at least 64 x 64 dp, the run screen's touch target;
  - they do not overlap, and sit side by side or one under the other;
  - every text of the box holds 7:1 (`CustomMinimumContrastGuideline(minimumRatio: 7)`).
- Faults R4, R5 and R6 show these assertions bite.
- `run_screen_guidelines_test.dart` itself never shows the box.
- At 200% in the five languages, the screen case "the real Sidewinder run opened after the delay…" (`run_cases.dart`) runs in `screens_test.dart`, part of the passing check.

**(5) Nothing else changed.**
- Every hunk belongs to a letter: run_screen.dart (a) and (c); redo_offer_box.dart (b); the tests (a), (b) and (c); the pictures.
- No seam, no text or l10n, no rule, nothing a run records, nothing under `input_data/`.
- Changed lines of existing tests:
  - three `_samePlace` calls gained `height: true` (stronger);
  - `run_opens_at_top_test._views` now returns `changedAt(...)` views, with four `findsNothing` added (stronger);
  - `outcomes_test._Counting.run` is overridden, with one `findsNothing` added. The file's checks still read through `fx.runs`.
- No assertion was weakened, and no test was removed or skipped.

**(6) My own faults**, each planted alone in the copy:

| Fault | What failed |
|---|---|
| R1: the buttons keep the band (old behaviour) | 2 tests ("Not now" at the top, 100% and 200%). The "Go from the top" test still passes. |
| R2: no scroll back after a button | 2 tests ("Not now" far down) |
| R3: the band of an earlier box kept after a button | **0 tests.** My probe 2 shows a 356 px band at 100% and 455.33 px at 200% left after "Not now". |
| R4: a grey "Go" | 8 tests |
| R5: both buttons grey | 8 tests (contrast) |
| R6: buttons of 48 dp | 8 tests |
| R7: "Go" not counted as an answer (`_dropOffer()` in `_redoGo`) | **0 tests** |
| R8: `_typedIn` not cleared on a new offer | 1 test |
| R9: the views of the two clock-dependent files keep the database's clock | 3 + 9 tests |

**The pictures, and what I saw.**
- **`k10-box-100.png`:** the blue box with its sentence. "Go to the positive check" and "Not now" are both dark text on the blue, side by side at the right, with no grey pill. It matches the unit notice in `pictures-8f15eed/08-a-notice-three-cells.png` ("Allow notifications", "Not now").
- **`k10-box-200.png`:** the two buttons are one under the other, both whole. The sentence scrolls inside the box with a scroll bar, and "again" is cut at its lower edge. This was known before the round and kept for wave 2 (D87 (d)).
- **`k10-after-not-now-top.png`:** "0 / 34", then the Diver field directly under it, with no blank band. This is the opposite of device picture 33, where a blank quarter of the screen sits above "Diver:".
- **`k10-after-typing-top.png`:** the blank band above Diver ("Invented AB") remains after typing and leaving the field. This is unchanged, as the brief asks.
- **Device pictures 32 and 33** confirm the two faults this round corrects.

### Must be corrected before the merge
None.

### Should be corrected (later)
- **S1. No test covers a band left by an earlier box, then a new box answered by "Not now" or "Go".** Fault R3 fails nothing, although it brings back exactly the band D88 forbids (356 or 455 px in my probe). Today's code is right. Fix: add a test: type at the top, then leave the field (a band is left); leave the app and come back past the delay (a new box); touch "Not now"; assert no band and the first field at the no-offer place, at 100% and 200%.
- **S2. The "Go from the top" test does not tell the new rule from the old one.** Faults R1 and R7 both pass it, because the scroll to R37 takes back any band before the test looks. Fix: assert the band is 0 in the frame "Go" is touched (one `pump`, before the scroll). Also assert that, after "Go", a return to the front past the delay shows no box. This is the rule of D88 (c), and only "Not now" has that test today.
- **S3. Nothing tests "Not now" a little below the top** (the list sent to its top, the rows moving up by the box height less the offset). Fix: add it with the expected place.
- **S4. Comments in `run_screen.dart` (L78-80, L343-344, L392) cite "decision D88 (b)" for the band.** D88's letter (b) does describe both problems, but the brief's letters differ. Fix: write "D88 (b), round K10 (a)" to avoid confusion.

### FOR THE DEVICE TESTER
Install over the package he has, with the clock forward by 7 h or more.
1. **"Not now" at the top**, at 100% and at 200%: "0 / 34" then "Diver:" directly, with no blank band (compare with picture 33).
2. **"Not now" with the list scrolled far down** (step 30 or later): the rows on the screen do not move.
3. **"Not now" with the list scrolled a little** (less than the box height): the list ends at its top with no band.
4. **"Go to the positive check" from the top:** R37 is brought into view, the "Start timer" button is reachable at 200%, and nothing is blank when scrolling back up.
5. **The box at 100%:** "Go to the positive check" is dark text like "Not now", not a grey pill. Compare with the notification notice on the unit screen.
6. **The box at 200%:** the buttons are one under the other, both whole. The sentence scrolls inside the box (known, D87 (d)).
7. **Unchanged:** typing in Diver with the box shown, then leaving the field, leaves the band; a timer started with the box shown does not move its row.
8. **The sequence of S1:** type in Diver with the box shown, leave the field (the band), send the app to the background, move the clock forward 7 h more, bring it back (a new box), then touch "Not now": no band must remain.

### Requirements without a test; gaps of the trace
- The round names PLAT-08 and PLAT-09 (REQUIREMENTS.md line 36: "It must be readable in sunlight, usable with wet hands (large touch targets)"). The new tests prove them, for the box, as the project's 7:1 and 64 dp guideline tests do.
- CHK-28, CHK-29 and CHK-30 (line 169) were already proven, and still are.
- M5 still has CHK-32 not proven, unchanged by this round.
- I did not read section 4 of the requirements trace for this small round. The round adds no requirement.

### What I did not review
- No device run and no Android build.
- The rest of wave 1.
- The sentence of the box cut at 200% (out of scope).
- The requirements-trace gaps, beyond noting that no new requirement is touched.

### Questions for Arnaud
none
