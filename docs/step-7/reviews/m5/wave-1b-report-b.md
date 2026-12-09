## Task B, wave 1 (decision D86 (b)): the offer to redo the positive check

All of task B is built. On my last commit `e2d596d`, `tools/check.sh` exits 0 and the tree is clean. In `tools/gate.py M7`, CHK-28, CHK-29 and CHK-30 are now proven.

### A seam that I changed, FIRST
- The task allowed one addition, and I made only that one: `RunView` in `lib/data/repositories/run_view.dart` has one new optional field, `positiveChecks`, which defaults to an empty list.
  - It is in `props` and stored as `List.unmodifiable`.
  - It is filled by `database_runs_repository.dart`.
  - The fake (`test/support/fake_runs_repository.dart`) copies it when it closes a run.
  - Every existing construction of a `RunView` compiles unchanged.
- **One difference from the brief: the elements are not bare keys.** Each element is a `PositiveCheckRow(stepKey, delay)`. Here is why:
  - The run screen has no cell types file. The rule needs the delay of GR3, and one field had to carry both the rows and the delay.
  - So each row carries the delay as the run's own frozen cell types file gives it. This is the same rule as everywhere else: a run is judged with its own frozen copies.
  - I took this as an engineering decision. If the main session prefers bare keys plus the delay from elsewhere, it needs a second field or new provider wiring in the route.
- `run_view.dart` also re-exports `PositiveCheckRow, RedoDelay, RedoDelayUnit, RedoOffer` from the rule file.
- Nothing else changed in the seams: `runs_repository.dart`, `run_row_parts.dart`, `timer_alerts.dart`, the route arguments, `CompleteButton`, `RunClosingMenu` and the constructor of `RunScreen`.

### The premises I verified, FIRST
None is false, but one is narrower than it looks (the first one).
- **GR3 is in hours, and the lint does not allow converting hours.**
  - `docs/content/cell-types.md`, "General rule GR3": "Value: 6 h".
  - The REQ origin "The offer appears after 6 hours by default (…)" is in `assets/checklists/cell-types.json` (what L379, reference L387).
  - `tools/lint/no_numeric_literals.py` lists `Duration.microsecondsPerSecond` and `…PerMinute` but not `…PerHour`, and refuses it. I did not touch the lint.
  - So the rule reads the delay with Dart's own constructor (`Duration(hours: n)`). A delay with decimals (for example "2.5 h") is a form the rule does not know, so it gives no offer.
- **The view had no role on its rows.** `RunRowView` has no roles field, and `RunTimedView` carries a `ResolvedDuration` (number, unit, kind, the general rule it came from), but no role. So the addition was needed.
- **`RunHead.lastChangedAt`** is at `run_view.dart` L146–147: "The last time a field of the run was saved, in UTC".
- **The positive check of the Sidewinder list is row R37.**
  - `assets/checklists/sidewinder.json`: `"id": "sidewinder.R37"`, `"roles": ["positiveCheck"]`.
  - `docs/content/sidewinder.md` L877: `- Text: "Perform positive check. Check that cells maintain above 1.00"`, and L887: `- Role: positive check`.
  - It is the only such row: my test of the rule asserts `['sidewinder.R37']`.
- **How a row is brought into view:** `RunRoutes.openRun(…, focusStepKey)` → `ShownRunScreens.bringBack` → `_RunScreenState._bringIntoView` (run_screen.dart). It lets the focus go, then runs `Scrollable.ensureVisible` after the frame. "Go to the positive check" reuses `_bringIntoView`.
- **The clock:** `RunScreen.now` defaults to `systemNow`, which is `DateTime.now()` (`lib/core/time/clock.dart` L15). The route passes it on (`RunRoutes.runScreenOf(…, now:)`). The database stamps `lastChangedAt` with `DriftLocalDatabase._now`, which defaults to `DateTime.now` (`drift_local_database.dart` L125–126). Both are the wall clock.
- **D61 (h): the diver can run the positive check again.**
  - The timer model's header says: "running a timer again overwrites the time held of the earlier run".
  - `run_rows.dart` L254–270 draws the timer part whenever the row has a timer, whatever the state of its step.
  - `TimedStepPart` offers "Run again" (`timerRunAgain`) after an end (`TimerReached`, once recorded) and after a stop (`TimerStopped`).
  - Proven on the real list: R37 passed and its timer run to its end; after "Go to the positive check", R37 is in view and has `timerRunAgain`. I changed nothing in the timer part.
- **How the rules find a role and whether a row applies:** a known `StepRole.positiveCheck` on `row.roles` (as in `durations.dart` L151), and `rowApplies` (`completion.dart` L186), the one function that says which rows apply.
- **What the rules do with a general rule they cannot use** (`general_rules.dart`): absent gives `Because(generalRuleMissing)`, undecided gives `WaitsFor(question)`, another form gives `Because(generalRuleForm)`. Nothing is defaulted. My rule does the same and then gives no offer.

### tools/check.sh
- **Before any change: not a clean baseline.** I started editing (the view, the repository, the fake) while it was still running. One test file failed to load because of my mid-run edit:
  `test/ui/run/run_semantics_test.dart: Compilation failed … fake_runs_repository.dart:244:11: Error: No named parameter with the name 'positiveChecks'`.
  Last lines: `09:58 +6539 ~1 -1: Some tests failed.`, `FAIL: "$F" test --coverage --file-reporter json:build/test-report.json`, exit 1. This was my mistake.
- **On `dc35579`:** `05:30 +6604 ~1: All tests passed!`, then the integration tests on Linux `02:57 +10: All tests passed!`, `PASS`, exit 0.
- **On the last commit `e2d596d`, clean tree:** `05:17 +6604 ~1: All tests passed!`, `01:50 +10: All tests passed!` (the integration tests on Linux, which check.sh runs), `PASS`, exit 0.

### Worktree, branch, commits
- Worktree `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_b311784e-061-2`, branch `worktree-wf_b311784e-061-2`, started from `c6ec7f5`.
- `24a9c6c`: the rule, the view field, the repository, the fake, the screen, the box, the texts, the two new test files.
- `dc35579`: the box above the list with its buttons always in view; the list kept in place when the box goes; the screen case; the corrected tests.
- `e2d596d`: the four pictures.
- `git status --short` is empty.

### Each part
1. **The rule** (`lib/rules/redo_offer.dart`), done in `24a9c6c`. It is pure: no clock, no file, no numeric literal (the lint passes).
   - `readRedoOfferDelay(CellTypesFile)` reads GR3.
   - `positiveCheckRowsOf(list, hardwareOptions, cellTypes)` returns the rows of the list that have a known positive check role and apply to the unit. A row whose hardware is undecided counts, as in D61 (g). A row whose role waits for a question does not.
   - `redoOfferAt(inProgress, lastChangedAt, checks, now)` returns the first row in list order, or null.
   - At the delay exactly, the offer is made (D86 (b), said in the comment). A clock that moved back gives no offer.
   - Tests in `test/rules/redo_offer_test.dart`, run on the shipped file and on invented files of 13 min and 11 h:
     - one second under the delay: no offer;
     - at the delay: the offer;
     - a closed run: no offer;
     - several rows of the positive check: the first in list order;
     - absent, undecided, no unit, months, zero, decimals, a level: no offer;
     - the shipped Sidewinder list: R37;
     - an invented list with no positive check: never an offer;
     - a row that does not apply, or whose parent does not apply: no offer;
     - hardware undecided: the offer; role undecided: no offer.
   - The number 6 is read from the quoted sentence of REQUIREMENTS.md, never written in the test.
2. **The view field**, done; see the seam section.
3. **The screen**, done in `24a9c6c` and `dc35579`.
   - The rule is asked on the first read of the run, before its timers are settled, and at each return of the application to the front (`resumed` after `hidden/paused`). It is never asked while the screen simply stays open.
   - The box is `RedoOfferBox` (`lib/ui/run/redo_offer_box.dart`): the sentence is a `NoticeBox` in the info colours, and the two buttons sit under it on the same colour and band.
   - The box sits under the progress line and above the list, so it is in view whatever row the run reopens at. It takes at most two thirds of the height. At large text the sentence scrolls inside it with its scroll bar shown, and the buttons stay whole.
   - "Go to the positive check" calls `_bringIntoView(R37)` and closes the box. "Not now" closes the box until the screen is opened again; a return to the front does not bring it back.
   - The box also goes on any save through the rows (`_changed`) or on a timer started. When it goes, the list is scrolled back by the box's height in the same frame, so the field being typed in does not move.
   - Nothing is saved by the offer or its buttons. The box never shows in a record. The box is one live-region container: the sentence node, then two buttons.
4. **Tests** in `test/ui/run/redo_offer_test.dart`, 17 tests on the real Sidewinder list as the real repository gives it, with a controlled clock:
   - the view carries R37 with the delay of the shipped file;
   - opened 1 s under the delay: no box;
   - opened at the delay: the box, its sentence with the delay of the file, its two buttons, above the list;
   - "Go": R37 wholly in view, the box gone, `runs.calls` empty;
   - D61 (h): R37 passed with its timer run, "Go", then "Run again" is offered and nothing is saved;
   - "Not now": gone, not back on a return to the front, back when the screen is opened again;
   - a tick, a header value, a timer started: the box goes;
   - a reading typed far down the list at 100% and at 200%: the field does not move;
   - left and brought back after the delay: the box; brought back under the delay: no box;
   - the screen left open across the delay, with a read coming back: no box;
   - an invented list with no positive check: never a box;
   - a record (aborted): never a box;
   - the semantics tree: a live region, then the sentence, then two buttons with tap actions, and the sentence heard once in the screen.
   - The screen case is in `run_cases.dart`, "the real Sidewinder run opened after the delay…". It passes `screens_room_test` and `screens_test` in the five languages at 100% and 200%.
- **Faults**, each planted alone in my scratch copy and run against the two test files. Each was caught:
  1. The delay as a number in the code (`const Duration(hours: 6)`): 1 failing, the CHK-29 group on the invented 13-minute file.
  2. The offer under the delay (`length - 1 s`): 3 failing (the rule at one second under; the screen "opened one second under"; "brought back under the delay").
  3. The offer on a list with no positive check (any role counted): 8 failing, among them the rule's "an invented list with no positive check: never an offer".
  4. "Not now" forgotten at once (no `_redoAnswered`): 1 failing, "Not now… back when the screen is opened again".
  5. "Go" saves a step state: 2 failing ("Go… nothing was saved" and the D61 (h) test).
  6. The box shown in a record: 1 failing, "in a record… never a box".
  7. The box still shown after a change: 5 failing (a tick, a header value, a timer started, the worksheet reading at 100% and 200%).
  8. The list not kept in place when the box goes: 2 failing (the worksheet reading at 100% and 200%).
  9. The rule asked at every read: 1 failing, "the screen left open across the delay… no box appears by itself".

### tools/gate.py
- Before: `M7 CHK-28: NOT PROVEN`, `M7 CHK-29: NOT PROVEN`, `M7 CHK-30: NOT PROVEN`, `M7: 35 requirements, 11 not proven`.
- After: each of the three has `2 test file(s): test/rules/redo_offer_test.dart, test/ui/run/redo_offer_test.dart`, and `M7: 35 requirements, 8 not proven`.

### The pictures, and what I saw
They were made by a test in my scratch copy: the real list, the `ready` state, 412 × 915 with a navigation bar of 48, Roboto and the Material icons of the SDK, the five languages at 100% and 200%. I looked at each with Read.
- **`wave1-b-offer-100.png`** (English, 100%): the info box under "0 / 34", with the sentence on four lines, "Go to the positive check" and "Not now" side by side and apart, and the header fields under it.
- **`wave1-b-offer-200.png`** (English, 200%): the box takes two thirds of the screen. The sentence scrolls inside it: its last word "again." is half under the edge, and the scroll bar is drawn. The two buttons are whole, one above the other. Below are the Diver and Date fields.
- **`wave1-b-after-go.png`** (English, 100%): the box is gone. Step 31, "Perform positive check. Check that cells maintain above 1.00", is at the top with "Not answered", its duration and "Start timer".
- **`wave1-b-offer-longest-language.png`** (Polish, the tallest box, 200%): the sentence scrolls. "Przejdź do testu pozytywnego" wraps onto two lines inside its button, readable but with little side padding. "Nie teraz" is whole.
- In the first version (a box capped at half the height that scrolled as a whole), the buttons were out of view at 200%. That is why the buttons are now pinned.

### Existing tests I corrected
- **`test/rules/data_drives_warning_test.dart`:** `_readByNoRule` held `cell-types.GR3` ("milestone M7"), and its branch asserted that no file of `lib/rules` names GR3. That is now false by design. I removed the entry (the map is empty) and added a probe, `probeRedoOfferDelay`:
  - shipped delay: the offer is made at the delay and not 1 µs under;
  - delay changed by one step up and down: the offer moves with it, including at the old delay.
  - This is a stronger assertion; none was removed.
- **`test/ui/run/focus_release_real_test.dart`,** the two "decision D80 (h)" tests: they now touch "Not now" right after opening. The fixture run was last changed on 2026-12-06, days before the clock of the phone, so the box shows. At 200% it covered the middle of the big button, and the tap landed in it.
- **`test/ui/run/worksheet_focus_real_test.dart`,** helper `open()`: it touches "Not now" after opening. At 200% the list left under the box is small, and the field taking the focus scrolled by 31 px. The 100% tests had already passed with the box shown.

### Texts: the five languages, all drafts at the end of each file, prefix `redo`
The English descriptions quote REQUIREMENTS.md line 169 whole, plus P29 and D86 (b). de, es and pl carry "to be reviewed by independent agents".
- **`redoOffer`**
  - en: "This checklist was last changed {delay} ago or more. The earlier ticks stay as they are. The positive check can be done again."
  - fr: "Cette checklist a été modifiée pour la dernière fois il y a {delay} ou plus. Les coches déjà faites restent telles quelles. Le test positif peut être refait."
  - de: "Diese Checkliste wurde zuletzt vor {delay} oder mehr geändert. Die bisherigen Häkchen bleiben, wie sie sind. Der Positivtest kann erneut gemacht werden."
  - es: "Esta lista se modificó por última vez hace {delay} o más. Las marcas anteriores se quedan como están. La prueba positiva se puede volver a hacer."
  - pl: "Ta lista kontrolna została ostatnio zmieniona {delay} temu lub dawniej. Wcześniejsze zaznaczenia pozostają bez zmian. Test pozytywny można wykonać ponownie."
  - It follows line 169 ("the earlier ticks stay as they are", "We can offer to redo the positive check") and P29 (counted from the last change). It does not mention the negative check.
- **`redoGoToCheck`:** "Go to the positive check" / "Aller au test positif" / "Zum Positivtest" / "Ir a la prueba positiva" / "Przejdź do testu pozytywnego". It is the wording D86 (b) gives.
- **`redoNotNow`:** "Not now" / "Pas maintenant" / "Nicht jetzt" / "Ahora no" / "Nie teraz". It is the wording D86 (b) gives.
- **`redoHours`:** "{number} h" / "{number} h" / "{number} Std." / "{number} h" / "{number} godz.". This is the unit of GR3 ("Value: 6 h"), in the same form as `timerMinutes` "{number} min". Seconds and minutes reuse `timerSeconds` and `timerMinutes`.

### FOR THE DEVICE TESTER
**What the app reads:** the wall clock of Android (`DateTime.now()`), both for the last change (the database) and for "now" (the run screen). So setting the clock of Android forward by seven hours and coming back to the app is enough. Leaving for the Settings app puts the app in the background, and the return to the front asks the rule again; the app does not need to be closed.
1. In Android Settings › System › Date & time, turn off "Set time automatically".
2. Start a Sidewinder checklist and tick one step, so that the last change is now. Leave the run screen open.
3. Go to Settings and set the time 7 hours later, then come back to the app. The info box is under "n / 34", above the list: "This checklist was last changed 6 h ago or more. …", with "Go to the positive check" and "Not now".
4. Touch "Go to the positive check". The list goes to step 31, "Perform positive check…", the box closes, and nothing is ticked. If that step's timer has already run, "Run again" is there.
5. Set the clock 7 hours later again and come back: the box returns. Touch "Not now": it closes and does not come back on the next return. Leave the run screen and open it again with "Continue": the box is back.
6. With the box shown, tick a step or type a value: the box closes at once and the field does not jump.
7. Keep the screen open with no return to the front: no box appears by itself.
8. Open the record of a completed or aborted checklist: never a box.
9. At the end, turn "Set time automatically" back on. A checklist changed while the clock was ahead has its last change "in the future", so it gets no offer until 6 h after that instant.
10. With TalkBack on, the sentence should be heard once as the box appears, then its two buttons. Only the semantics tree is tested; it was not tried on a phone.

### Decisions taken
1. The view field carries each positive check row with the delay from the run's own frozen cell types (see the seam section).
2. The box is pinned above the list, not inside it, so it is in view whatever row the run reopens at. It takes at most 2/3 of the height; the sentence scrolls with a visible scroll bar, and the buttons stay pinned.
3. "Go to the positive check" also closes the box, since the offer is answered.
4. Once answered ("Not now" or "Go"), there is no new offer on this screen until the screen of the run is pushed again. Bringing back the same screen through `openRun` is not a new opening.
5. "A change made in the checklist" means any save through the rows (ticks, values, texts, dates, notes) or a timer started (its start instant differs). A timer end that the screen itself writes when it settles its timers is not counted, so the screen never withdraws its own offer.
6. The rule is asked on the first read, before the timers are settled.
7. The list is kept in place when the box goes.
8. The delay accepted is a whole number above 0 in s, min or h. Decimals give no offer (the lint point above).
9. The style is the info colours of `NoticeBox`; the buttons are tonal and text, with the touch target of the run screen.
10. The box is one live-region container for the screen reader.
11. The negative check is not mentioned on the screen.
12. The Polish picture is the "longest language" one, because its box is the tallest.

### What I did not do
- The setting of P27 (wave 2) and the timer part: I touched neither.
- Starting a device or an Android build.
- Adding `Duration.microsecondsPerHour` to `ALLOWED_NAMES` of `tools/lint/no_numeric_literals.py` (a shared check; it is not my file). It is needed only if a delay with decimals in hours must be read.
- A clean baseline run of check.sh (see above).

### Changes needed in shared files, and notes for the merge
- No shared file must change.
- The four `redo` keys are the last keys of the five `.arb` files. Tasks A and D may also add at the file end, so expect a merge conflict there.
- After the merge, every test or screen case that opens the real Sidewinder list on the wall clock shows the box, because the fixture run was last changed on 2026-12-06. New tests of task A that measure positions on the real list may need to touch "Not now" first, as my two corrections do.

### Questions for Arnaud
none

Scratch: `/tmp/claude-1000/s/999080772659/scratchpad/wave1-b` holds the logs, the picture test, the pictures and the fault script. The copy's `build` and `.dart_tool` are deleted.
