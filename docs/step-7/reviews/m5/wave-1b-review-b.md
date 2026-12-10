## Review of task B, wave 1 (D86 (b)): the offer to redo the positive check

**My verdict is merge.** None of my probes made a diver see or record something wrong, lose what he typed, or be unable to use a screen. CHK-28, CHK-29 and CHK-30 are each proven by a test that fails when the part it covers is removed. Five points can wait until after the merge.

### 1. What I reviewed
- **Commit:** `e2d596df8afe1f01ad4938c975c00d44b5155b5d`, branch `worktree-wf_b311784e-061-2`, cut from `c6ec7f5`.
- **Checkout:** a detached checkout in `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_b311784e-061-5`.
  - `git rev-parse --show-toplevel` gives that path.
  - `git rev-parse HEAD` gives `e2d596d…`.
- **Diff:** 21 files, +1562 and −17 lines.
- **Read in full:**
  - `lib/rules/redo_offer.dart` and `lib/ui/run/redo_offer_box.dart`;
  - the hunks in `run_screen.dart`, `run_view.dart`, `database_runs_repository.dart` and the fake;
  - the five `.arb` files;
  - the two new test files, and the three existing test files that changed;
  - `run_cases.dart`;
  - brief B in `tools/workflows/after-trip-wave-1.js`, D86, the map (CHK-28 to CHK-30), plan P27 and P29, and GR3 in `docs/content/cell-types.md` (L172–178).

### 2. Checks
- **`tools/check.sh`**, run once in the review checkout:
  - `git status --short` before: empty.
  - Unit tests: `06:49 +6604 ~1: All tests passed!`
  - Integration tests on Linux: `02:58 +10: All tests passed!`, then `PASS`. **Exit 0.**
  - `git status --short` after: empty.
  - Log: `/tmp/claude-1000/s/999080772659/scratchpad/rv-wave1-b/check.log`.
- **`python3 -I tools/gate.py M7`:**
  - After: CHK-28, CHK-29 and CHK-30 each say `2 test file(s): test/rules/redo_offer_test.dart, test/ui/run/redo_offer_test.dart`, and the total is `M7: 35 requirements, 8 not proven`.
  - Before: not run on `c6ec7f5`, because that needs a second copy of the project. As evidence instead, `git grep -E "CHK-(28|29|30)\b" c6ec7f5 -- test integration_test` finds nothing (exit 1). That matches the map: 11 not proven before.
- **My own probes and faults** ran in a single scratch copy (`rv-wave1-b/copy`), which I deleted afterwards along with its build and `.dart_tool` folders. Logs: `probe.log`, `probe8.log`, `faults.log`.
- **Not run:** anything on a device (see "For the device tester").

### 3. My lens, point by point

**(1) The offer changes nothing.**
- **The probe (P1):** the real shipped Sidewinder view, in all four `RealRunState`s (ready, running, reached, stoppedShort), with a controlled clock.
  - I opened the screen one second under the delay, then three times the delay, then tapped "Go".
  - `runs.calls` was `[]` at the opening (both times) and `[]` after "Go", in every state.
- **"Not now"** saves nothing: the implementer's test, plus fault F12.
- **Text kept (P5):** at 200%, the header field kept "Invented AB", the box went, and the focus stayed. Every keystroke was saved (`saveRunText(41, diverName, Invented A)`, then `… Invented AB`).

**(2) When the offer is asked.**
- **Only at two moments:**
  - at the first read of the screen (`_modelChanged`, guarded by `_redoAsked`);
  - at `resumed` after `hidden`, `paused` or `detached` (`didChangeAppLifecycleState`).
- **The clock:** it uses `widget.now`, the clock of the timers. There is no `DateTime.now()` in the diff. In `lib/ui`, the only `DateTime.now` is outside this diff.
- **The delay:** searching `lib/` for `21600`, `hours: 6` and `Duration(hours` finds only the comment in `redo_offer.dart` L72 and the generic `Duration(hours: count)` at L105.
- **Under, at and far over the delay:**
  - The rule tests cover all three on the shipped file and on invented files of 13 min and 11 h.
  - The screen tests cover the opening at 1 s under (no box), at the delay (box) and at 2× (box).
- **Probe P4:** an INVENTED GR3 of 13 min, put on the view. The screen showed no box at 13 min minus 1 s, and the box with "13 min" in its sentence on a return at 13 min. So the screen follows the file's delay.
- **Screen left open across the delay, no return:** no box (a test exists, and fault F6 is caught).

**(3) The seam.**
- `RunView` has one new field, `positiveChecks`: optional, defaulting to `const []`, stored as `List.unmodifiable`, and in `props`.
- Every existing construction compiles: `check.sh` builds all tests.
- **Two departures from the brief:**
  - The elements are `PositiveCheckRow(stepKey, delay)`, not bare keys. This is reasoned (the screen has no cell types file) and stays one field.
  - `run_view.dart` also gains an `export` line for four types. The brief said "nothing else of run_view.dart". It is small, but it is a departure: see "Should be corrected" 5.
- **The real repository** fills the field from `positiveCheckRowsOf(frozen.list, row.unitHardwareOptions, frozen.cellTypes)`.
- **The fake** never computes the field. It carries the view it is given, which in these tests comes from the real repository, and its `_close` copies it.
- **The test "CHK-30: the real repository gives …"** asserts `[PositiveCheckRow(R37, GR3 of the shipped file)]`.

**(4) "Go to the positive check".**
- **R37 is the right row:**
  - `docs/content/sidewinder.md` L877 has "Perform positive check. Check that cells maintain above 1.00", and L887 has "Role: positive check".
  - The rule test asserts `['sidewinder.R37']`.
- **At 100%:** the implementer's test passes.
- **At 200% (probe P2):** before "Go", the box is at y 240–695, "Go" at 483–603 and "Not now" at 611–675. After "Go", the tick box of R37 is at y 248–312, inside the list (240–867), and nothing is saved.
- **The step already passed, with its timer run to its end (probe P3, at 200%):**
  - After "Go", `timerRunAgain` exists.
  - It sits at y 1538, off a screen 915 tall, so the diver must scroll down to it (see "Should be corrected" 3).
  - Tapping it saves `saveTimer(41, sidewinder.R37, 2026-12-06T12:00:03.000Z, null)`, a new start. So the diver can run the positive check again.
- **"Not now"** is covered by a test, including that a return to the front does not bring the box back and a new opening does.
- **A change of a row** removes the box: a tick, a header value, a worksheet reading, or a timer started. Faults F3 and F11 are caught.

**(5) A record, a closed run, a list with no positive check.**
- **An aborted record:** the implementer's test shows no box.
- **A completed record (probe P8):** I closed the run through the fake's `complete`, opened the screen and came back from the background: no box.
- **A list with no positive check:**
  - In the rules, an invented list never gets an offer, up to 4000 days.
  - The screen test uses an invented view whose `positiveChecks` is empty.
- **Defence in depth:** removing only the screen's `inProgress` guard (F9) is caught by nothing, because the rule's own check holds. Removing both (F13) is caught.

**Each requirement, quoted from REQUIREMENTS.md L169, and the test that proves it:**
- **CHK-28**, "We can offer to redo the positive check (the negative one is going to be false, because the unit is still full of oxygen)."
  - The screen test "opened at the delay exactly, the box, its sentence … its two buttons" and the "Go" tests.
  - With the box removed (F10), 10 screen tests fail.
  - The parenthesis is not shown on screen, which follows the brief.
- **CHK-29**, "The offer appears after 6 hours by default (or else we might bug the cave divers, who often have a long walk to their dive site)".
  - The rule's CHK-29 group, on the shipped file and on invented ones.
  - It checks that the 6 comes from the quoted origin sentence of the file.
  - A strict ">" (F2) and hours read as minutes (F8) are both caught.
  - "6 h or more" is decision D86 (b).
  - The setting (P27) is wave 2, so "by default" is not yet a setting.
- **CHK-30**, "on every checklist that has a positive check."
  - The rules: R37 on the shipped list, an invented list without one, rows that do not apply (F4 caught), and an undecided hardware.
  - The screen: the real repository fills R37 (F7 caught), and the invented list gets no box.

**Faults I planted** (each alone, then reverted, run against the two new test files, `data_drives_warning_test` and my probe file):

| Fault | Tests that failed |
|---|---|
| F1: the rule ignores a closed run | 1 (rule CHK-28) |
| F2: `>` instead of `>=` | 20 |
| F3: `_changed` keeps the box | 5 |
| F4: `rowApplies` ignored | 2 |
| F5: "Go" does not scroll | 4 |
| F6: a return does not ask | 2 |
| F7: the repository fills nothing | 14 |
| F8: hours read as minutes | 1 (rule CHK-29; the screen tests take the delay from the rule) |
| F9: the screen's record guard removed alone | **none** (the rule still holds) |
| F10: the box never drawn | 14 |
| F11: a timer start keeps the box | 1 |
| F12: "Not now" not remembered | 1 |
| F13: F9 and F1 together | 3 |

**What a screen reader hears** (from my dump of the semantics tree):
- The box is one node with `isLiveRegion`.
- Inside it, a scrollable node holds the sentence label, heard once.
- Then come two buttons with `tap`: "Go to the positive check" and "Not now".

**The texts:**
- The English sentence says what line 169 and P29 say: last changed {delay} ago or more, the earlier ticks stay as they are, the positive check can be done again. It gives no reason and says nothing about the negative check.
- "Go to the positive check" and "Not now" are the wording D86 (b) gives.
- fr, de, es and pl carry the same three statements.
- All four new keys in the four other languages are marked Draft. de, es and pl also say "to be reviewed by independent agents".
- `redoHours` is "{number} h", "Std." or "godz.".

**The pictures:**
- `wave1-b-offer-100.png`: the blue info box under "0 / 34". The four-line sentence is whole, "Go to the positive check" (tonal) and "Not now" sit side by side, and the Diver, Date and Time fields are below.
- `wave1-b-offer-200.png`: the box fills about two thirds of the screen. The word "again." is cut at the edge of the scroll area, with the scroll bar shown. Both buttons are whole, stacked, and only the Diver and Date fields are left visible below.
- `wave1-b-after-go.png`: the box is gone. "31. Perform positive check. Check that cells maintain above 1.00" is at the top, with "Not answered", "Duration: 3 min, minimum.", "This is the default duration." and "Start timer".
- `wave1-b-offer-longest-language.png` (Polish, 200%): only the first part of the sentence shows, up to "Wcześniejsze zaznaczenia". The part "Test pozytywny można wykonać ponownie" needs a scroll inside the box. "Przejdź do testu pozytywnego" wraps onto two lines inside the button, and "Nie teraz" is whole.

### 4. Must be corrected before the merge
None.

### 5. Should be corrected (later)
1. **A header field jumps when the box goes (probe P5, 200%).** Typing in the Diver field moved it from y 699.7 to y 256, about 444 px.
   - `_keepPlaceWithoutTheOffer` (`run_screen.dart`) can only scroll back as far as the top of the list, so near the top the field jumps anyway.
   - No text is lost and the focus stays.
   - Fix: keep the box until the field loses focus, or replace the box by an empty space of the same height until the next scroll.
2. **A timer start makes the list jump.** In `_modelChanged`, the `else if (_redo != null && !_sameStarts(...)) _redo = null;` branch drops the box without calling `_keepPlaceWithoutTheOffer`. The row whose timer was just started moves by the box's height.
   - Fix: call it there, measuring before the frame.
3. **"Go" at 200% leaves the timer out of view (probe P3).** "Run again" sits about 620 px below the screen. Also, `_whollyInView` in the test checks only the 64×64 tick box `runBox.<key>`, not the whole row, so "wholly in view" in the test name overstates it.
   - Fix: bring the whole row container into view, or at least its timer part, and assert on that.
4. **Existing tests and screen cases now depend on when the box shows.**
   - `focus_release_real_test.dart` and `worksheet_focus_real_test.dart` now tap "Not now" unconditionally. They rely on the wall clock being past the fixture's last change (2026-12-06 06:00 UTC) plus 6 h.
   - Every real-Sidewinder screen case in `run_cases.dart` runs on `screenCaseNow` (2026-12-07 10:00), so all of them now show the box. At 200% the timer cases keep only a third of the screen, which silently changes what those cases look at.
   - Fix: give those tests a controlled clock (or a fixture last change) under the delay, and keep one explicit case with the box.
5. **`run_view.dart` gained an `export` of four types.** The brief allowed only the one field.
   - Fix: import them from `rules/redo_offer.dart` where they are used, or record the exception.
6. **At 200%, the sentence's last clause needs a scroll inside the box**, half of it in Polish (see the pictures). The meaning still reaches the diver through the button label.

### 6. Requirements without a test, and gaps of the trace
- None for CHK-28, CHK-29 and CHK-30.
- Still open:
  - P27 (the delay as a setting) is wave 2. Until then, "by default" in CHK-29 is only the value of the file.
  - The delay is accepted only as a whole number above 0 in s, min or h. A decimal delay gives no offer (a lint point the implementer reports).
- I did not re-read section 4 of the requirements trace beyond a search for "redo" and "positive check", which found no gap on the offer itself.

### 7. What I did not review
- Device behaviour: the clock set forward, TalkBack, a real return from the background.
- The screen cases in all five languages beyond `check.sh` passing.
- The merge with tasks A and D.
- The wording of de, es and pl beyond their meaning.

### FOR THE DEVICE TESTER
- **Follow the implementer's steps 1–10.** The app reads the Android wall clock for both "now" and the last change.
- **Add these at 200% text:**
  - type in the Diver field while the box is shown, and see whether the field jumps (point 1 above);
  - tap "Start timer" with the box shown, and see whether the list jumps (point 2);
  - after "Go", scroll to "Run again", run it, and check that the timer restarts;
  - in Polish, scroll the sentence inside the box.
- **With TalkBack:** the sentence should be announced once when the box appears, then the two buttons.
- **At the end:** set the clock back to automatic.

### Questions for Arnaud
none
