## Review of task G2 (D93): the reminder lists, the About screen and the older tests

**Verdict: merge.** `tools/check.sh` exits 0. Nothing in this part makes a diver see or record something wrong, lose what he typed, or be unable to use a screen. No seam and no stored form changed. Six points remain under "Should be corrected". The most important one is new: on the screen after a completion, when that screen does not scroll, a double touch on "Reset" can land on "Done". The diver then leaves the screen, but nothing is lost: the first touch had already set the time to zero. No diver sees it today, because no shipped list is a reminder list.

### 1. What I reviewed
- **Commit:** `c3672416935c2627252be71736ce152b3f885116`, branch `worktree-wf_e78c895b-7f4-2`. The part is `git diff cceed20 c367241`: 14 files, 8 commits.
- **Checkout:** `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_e78c895b-7f4-3`, detached. `git rev-parse --show-toplevel` gives that path and `git rev-parse HEAD` gives c367241.
- **Scratch:** one copy of the project, made with rsync and without `.git`, in `/tmp/claude-1000/s/999080772659/scratchpad/rv-wave2-g2/copy`, for my planted faults and my own tests. The whole copy is deleted, its `build` and `.dart_tool` included. The logs are kept in that scratch folder.
- **Files of the brief:** every changed file is one that the G2 brief gives to this part. No file of G1 is touched (`lib/ui/run/**`, `lib/ui/run_closing/**`, `test/ui/run/**`, `test/completion/**`, `test/history/**`). Nothing under `lib/startup`, `lib/reminders`, `lib/l10n`, `lib/rules`, the content sheets, the schema or `input_data/` changed.

### 2. Checks
- **`tools/check.sh`**, run once, first, in the checkout:
  - Unit and widget tests: `07:16 +7655 ~1: All tests passed!`
  - `test report: 246 suites, 1 skipped test(s), 1 allowed`
  - `coverage: 19092 of 19654 lines = 97.14% (minimum 85%)`
  - Integration tests on Linux: `02:53 +10: All tests passed!`, then `PASS`
  - **EXIT=0.**
- **`git status --short`:** empty before and empty after.
- **`python3 -I tools/gate.py`:** the same as the author reports. None of these three requirements belongs to this part.
  - M5: 27 requirements, 1 not proven (CHK-32)
  - M6: 11 requirements, 1 not proven (FIELD-43)
  - M7: 35 requirements, 1 not proven (CHK-47)
- **Not run:** no device was started and no Android build was made. The device items are listed below.

### 3. My lens, point by point

#### (1) The table: ten points checked myself

| # | Point | What I found |
|---|---|---|
| 1 | Retired reminder list (review E, "Should" 1) | Confirmed. The code was already right: `catalogue_repository.dart` L487 and L492–494. The author's planted fault (the `d.retired` filter removed) makes the new test fail with `Expected ['rem.L2','rem.L3','rem.L5']`. |
| 2 | Ticker test (review E, "Should" 2) | Confirmed. With `_follow` reduced to `if (_running)`, the new test fails: `Actual: <1>`, reason `hidden`. |
| 3 | Line above the reminder lists (correction (3)) | Confirmed by my faults C and D, below. |
| 4 | The version guard (correction (4)) | Confirmed by my fault E, below. |
| 5 | D62 (g), `stop()` waits for the pass in progress | Confirmed. With the wait loop of `stop()` disabled, the new test fails with `Expected: false`. |
| 6 | The gaps of the About tab ("Should" 4) | Confirmed. With the kind line at `top: 6`, the new About test fails with `Actual: <6.0>`. |
| 7 | "Already done": a version on CatalogueList (D87) | Confirmed. The structural test and the planted `CatalogueList.version` test are in `version_only_on_about_test.dart`. |
| 8 | "Already done": empty nodes from the spacers | Confirmed. Commit 671b581 exists and is an ancestor of HEAD. |
| 9 | "Already done": the stale comments of D62 (g) | Confirmed. Commit 6dc3727 exists and is an ancestor of HEAD. |
| 10 | D69 (d): the LIN-22 test title | Confirmed still open. `test/rules/lin22_printed_limits_test.dart` L72–74 still says "on the shipped files, every bound printed…". |

#### (2) Each new test proves its point
Every planted fault I tried failed a test, with two exceptions:
- the integration test of `timer_background_test.dart` (my faults G and H, under point (5));
- the `model.retired` check of `_remindersOf`: with it removed, `test/reminder_lists` and `test/data/repositories` still give `+319: All tests passed!`, as the author says. The seeding also retires the lists of a retired model, so the list filter covers that case today.

#### (3) The corrections decided

**Correction (1): a retired reminder list is kept out.**
- **The test of the author:** seeded through the real seeding (`seedShippedContent`), first with a second version of the list, then without the list, then without the model. The reads of the unit and of the screen after a completion give only the current list.
- **My own test:** a run COMPLETED UNDER VERSION 1, then version 2 seeded.
  - Before the seeding: definition 2, "Invented reminders after".
  - After it: `OLDER 2 NEWER 6 AFTER [(6, … {en: V2 title})]`.
  - The unit gives `[(rem.L2, 6), (rem.L3, 3), (rem.L5, 5)]`.
- **So it shows the CURRENT list, not a frozen one.** That is right by REQUIREMENTS.md line 100: "A reminder list is text only in the first version: it has no ticks and nothing is recorded for it. It is shown after the checklist is completed".
  - Nothing is recorded for a reminder list, so the run has no copy of it to keep.
  - The seeding documents keep frozen copies only of what a run records (`docs/step-7/seeding.md` L69: "Past runs keep their frozen copy").
  - The screen is reached only through `RunClosingRoutes.showCompleted`, right after the completion.
- No test pins this choice (see S5).

**Correction (2): "Reset" is not where "Stop" was.**
- After "Stop", an `IndexedStack` shows an empty box, of the size of a disabled "Stop", at its place. "Reset" is on the next line, on the other side.
- **Fault A** (the stack shows the disabled "Stop"): 10 tests fail, for example `Found 1 widget with text "Stoppen"`.
- **Fault B** (the place shrinks to nothing, so "Reset" moves up): the free timer tests fail. The prints include `Actual: Rect…(16.0, 811.0, 16.0, 811.0)` and `Actual: 'Vergangen: 0:00'`: the time was lost.
- **No sequence of two touches at one place loses a time.**
  - The only way to lose a time is "Reset", which now has its own place.
  - The time shown is still `now() - startedAt`, through `_since`; that code is unchanged.
- **New side effect, measured on the screen after a completion:**
  - At 412 × 915 (the screen scrolls, to its end), after "Reset" the scroll position is clamped. "Start" lands at x 16–134, on the line where "Reset" was, but not under it (Reset was at x 277–396). A touch at "Reset" hits nothing.
  - At 412 × 2400 (the screen does not scroll), before the touch: Reset at y 1275–1339, Done at 1395–1459. After "Reset", Done is at **y 1323–1387**, the full width, so it covers the lowest 16 px of where "Reset" was. A hit test 4 px above the bottom of Reset's old place lands on a button. See S1.

**Correction (3): a line above the reminder lists.**
- The completed screen of the Sidewinder is unchanged. No test of `run_closing` or `reminder_list_places_test` was changed, and they pass.
- **Fault C** (the line drawn also when no reminder list follows): `reminder_list_places_test.dart` "When no reminder list follows the completed list (the Sidewinder)…" fails with `Actual: <33.0>`.
- **Fault D** (room above the line 8 instead of 24): the new test fails with `Actual: <33.0>`, against the 48 asked.
- With a reminder list, the two closing lines stay first. The picture `wave2-g2-completed-divider-100.png` shows bubble check, PO2, the line, then the title.

**Correction (4): the version guard.**
- Extension members and top-level functions of `lib/data` are now flagged.
- **Fault E** (the camel-case part of the pattern removed): 3 tests fail.
- The match is narrower than before, though (see S4).

**Correction (5): the device procedure, read as a device-tester would.**
- The fault of D71 (b) is gone:
  - one build, installed once, started twice;
  - nothing is installed between the alert and the look;
  - no force-stop (`am start` without `-S`, `am kill` and not `force-stop`).
- `.MainActivity` and the package name match `AndroidManifest.xml` and `build.gradle`.
- The second start reads the pending alerts and the shade before `_Run.launch`.
- The author flags as not tried that `am kill` keeps the shade and the alarms on Android 16. The procedure tells the tester to report that case.
- **Fault G** (the second start checks the shade only when the alert is still pending, so an emptied shade passes): **no test fails**, `00:06 +1: All tests passed!`. The fake does not prove the D71 (b) case: an alert that is neither pending nor in the shade (S2).
- **Fault H** (the mark written before the check of the first start): **no test fails**.

#### (4) Nothing else changed
- Every hunk belongs to a point of the table or to a correction.
- **Removed lines of existing tests, each with its reason:**
  - the signature of `_open`: new optional parameters;
  - the import lists;
  - comments;
  - the matcher `toLowerCase().contains('version')`, replaced by `namesAVersion` (correction (4) allows it; it is narrower, see S4);
  - the code of the "schedule" and "observe" phases, merged into `schedule-then-observe`; its check `_expectObserved` is kept.
- `_touch` gained `ensureVisible`. No assertion changed.
- No text a diver reads changed, and no l10n file.

#### (5) My six faults (and two more of the author's)

| Fault | Result |
|---|---|
| A: stack index 0 (disabled "Stop" shown) | 10 failures |
| B: empty place collapsed | failures |
| C: line drawn with no reminder list | 1 failure (Sidewinder places test) |
| D: room above the line 24 → 8 | 1 failure |
| E: guard misses camel case "Version" | 3 failures |
| G: second start passes on an empty shade | **none** |
| (also) H: mark written before the check of the first start | **none** |
| (also) `model.retired` check removed | **none** (covered by the seeding) |

### Must be corrected before the merge
None.

### Should be corrected (later)
- **S1. A double touch on "Reset" can press "Done".** This is on the screen after a completion, when that screen does not scroll (`lib/ui/reminder_lists/free_timer.dart` L232–243; `lib/ui/run_closing/completed_screen.dart` L176–178).
  - "Reset" disappears, and everything under it moves up 72 px (8 of spacing plus 64 of button). "Done" then covers the lowest 16 px of where "Reset" was.
  - The diver leaves for the unit screen. Nothing is lost: the time was already zero and the run is recorded.
  - Recommendation: after "Reset", keep an empty line of the same height until the next "Stop", the same way the place of "Stop" is kept, or put more room above "Done".
  - Test: a double touch on "Reset" leaves the screen after the completion in place.
- **S2. The fake run of `schedule-then-observe` does not prove the D71 (b) failure** (`integration_test/timer_background_test.dart`, ~L535–590).
  - Add a start with the mark present and the alert neither pending nor in the shade (`phone.cancelAll()` before it). It must fail.
  - Also make the test fail when the first start writes its mark before its check (fault H).
- **S3. The device procedure.**
  - Step 4 has no way out when `am kill` leaves the process alive ("else HOME and `am kill` again" can loop forever). Give one, for example `adb shell run-as $P kill <pid>` on this debuggable build, which ends the process without a force-stop. Its effect on the shade should be checked on the device.
  - The "refused" bullet says "built as 'schedule-then-observe' with TIMER_ALERT_PHASE=refused". Write "built as in step 1, with …".
- **S4. The version guard is narrower than before** (`test/ui/about/version_only_on_about_test.dart` L188–196).
  - Checked with the same regex in Python: `versioned`, `versionedAt`, `listversion` and `docVersioning` are no longer flagged; the old matcher flagged them.
  - `UNIT_CONVERSION` and `CONVERSION` are flagged, contrary to its comment ("never inside another word").
  - Add these names to the unit test of the match, and correct the pattern.
- **S5. A test should pin what a run completed under an older version shows** (the current list, as my test showed). The `model.retired` check of `_remindersOf` should also have a test of its own.
- **S6. The new About test asserts `expect(list.draft, isTrue, reason: 'the shipped files are drafts')`** (`about_screen_test.dart`, ~L482). It will fail on the day the Sidewinder sheet is sealed. Measure the gap from the line above the version, whichever it is.
- **Still open, outside the files of G2:**
  - the two D62 (g) items in `integration_test/cell_notification_test.dart`;
  - the LIN-22 title (`test/rules/lin22_printed_limits_test.dart` L72–74);
  - the `hidden`-alone case of `timed_step_part_test`;
  - the other D69 (d) items of G1, as the author lists them.

### FOR THE DEVICE TESTER
- **Gate of M6, phase `schedule-then-observe`:** run the header of `integration_test/timer_background_test.dart`, steps 1–7, on Android 16.
  - Report whether `am kill` ended the process, as `pidof` shows.
  - Report whether the shade still held key 2000100001 after it (`dumpsys notification --noredact`).
  - Report the two "TIMER ALERT GATE" lines.
- **The next package, a picture of each:**
  1. **A reminder list's timer:** Start, Stop, then two quick touches where "Stop" was. The time must stay. At 100% and at 200% text.
  2. **The screen after a completion followed by a reminder list:** this needs an invented reminder list, since no shipped list is one. Check the line and the room above it. Also check a double touch on "Reset" when that screen does not scroll (S1).
  3. **A completed Sidewinder checklist:** unchanged, the two lines then "Done", with no line between them.

### Requirements without a test; gaps of the trace
- The gate lines are unchanged: CHK-32 (M5), FIELD-43 (M6) and CHK-47 (M7) are not proven. None of them belongs to this part.
- FIELD-44 (its device phase) is still owed to a device run.
- I did not read section 4 of `docs/step-5/research/requirements-trace.md` (see below).

### What I did not review
- I read REQUIREMENTS.md only at line 100 (and through the cited sentences), not the whole of it.
- I did not read section 4 of `requirements-trace.md` or `requirements-coverage.md`.
- The device behaviour of `am kill` on Android 16.
- I looked at two of the four pictures: the German timer at 200% and the line at 100%.
- The G1 items of D69 (d).

### Questions for Arnaud
None.

### Verdict
Merge.
