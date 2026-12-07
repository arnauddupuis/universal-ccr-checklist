## Review of M4, wave 2, task D (the theme and language settings and how they are wired in)

**Verdict: do not merge yet.** One assertion in an existing test was weakened. The fix is two lines. Everything else holds: all 18 faults I ran were caught by at least one test, and the first frame behaves as D43 (b) asks.

### 1. What I reviewed
- Commit 95dcca7 (two commits on top of main 018d102: 35dc33f and 95dcca7), read with `git diff 018d102 95dcca7`.
- Checkout: /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w2-d (detached at 95dcca7).
- I also read the brief (the constants `COMMON` and `D` of tools/workflows/m4-wave-2.js), the map of task D, decisions D40 to D43, the author's report, and REQUIREMENTS.md lines 38 and 165.

### 2. Checks
- **`tools/check.sh`**, run in the review checkout: **exit 0** (4 min 56 s).
  - Last lines: `test report: 89 suites, 1 skipped test(s), 1 allowed`; `coverage: 7696 of 7877 lines = 97.70% (minimum 85%), 82 files under lib/, 8 excluded`; integration tests on Linux `00:55 +4: All tests passed!`; `PASS`.
  - `git status --short` was empty before and empty after.
  - Log: /tmp/claude-1000/s/255942815893/scratchpad/rv-m4w2-d/check1.log
- **`python3 -I tools/gate.py M4`**: `M4: 32 requirements, 13 not proven`, the same as on main. CHK-01d and CHK-01f stay "NOT PROVEN", as D43 (af) wants.
  - A search for requirement numbers finds none in the new tests or in lib. The only number is in docs/step-7/shell-settings.md line 76, which says that the wave 3 screen will name CHK-01d and CHK-01f. That is correct.
- **Which files changed:** only those the brief allows. `lib/startup/start_up.dart` changes in comments only. Nothing changed under lib/l10n, lib/navigation, or lib/ui other than disclaimer_gate.dart. No .arb file and nothing under input_data/ changed.
- **Device:** none needed for this task; none started.
- **Faults.** The script is /tmp/claude-1000/s/255942815893/scratchpad/rv-m4w2-d/faults/run_faults.py. Run it as `python3 -I run_faults.py <copy of the project> [ids]`; it applies each one-line fault, runs 7 test paths, then restores the file.
  - The copy is /tmp/claude-1000/s/255942815893/scratchpad/rv-m4w2-d/copy. Its build and .dart_tool are deleted, so run `flutter pub get` first, or run the script on a fresh copy of the corrected commit.
  - Results are in faults/summary.txt and faults/R*.log in the same folder.
  - Every fault was caught:

| Fault | What it changes | Caught by |
|---|---|---|
| R1, R2, R24, R25 | the gate ignores `loaded` in four different ways | the first-frame tests, or the existing disclaimer and start-up tests (R25) |
| R3 | the reads wait twice the time limit | the time-limit test of the first frame |
| R4, R5 | the load overwrites a dismissal or a language chosen meanwhile | the tests of choices made during the load |
| R6 | the stored setting wins over the `locale` a test forces | the D43 (c) test |
| R7 | the gate uses `read` instead of `select` | only the time-limit test (see Remarks) |
| R8 | no light high-contrast theme | 6 tests |
| R9 | the warning for an unknown word is logged as info | the unknown-word tests |
| R10 | a timeout is not logged | the timeout tests |
| R12 | no guard when the settings are closed during the load | the "closed while the load is pending" test |
| R13 | choosing "the phone" is not applied at once | 2 tests |
| R17 | `loaded` is set before the reads | 6 tests |
| R26 | the load does not notify | 17 tests |
| R27 | an unknown language word is read as English | 2 tests |
| R28 | a duplicate warning at start | the repository tests only (see M1) |

### 3. Findings

**Must be corrected before the merge**

- **M1. A weakened assertion in an existing test.** `test/ui/disclaimer/disclaimer_test.dart`, test "a setting that cannot be read shows the disclaimer", the lines after `_expectDisclaimerShown()` (about 579 to 591).
  - **What changed.** The old `log.entries.single` held that the failing store caused exactly one warning at start. The new version holds only that one entry mentions "disclaimer" and that every entry is a warning. The total count is gone.
  - **Evidence, by running.** I made fault R28, which adds a duplicate warning to the disclaimer read failure. This test passed with it; the old `.single` would have failed. Only the repository tests caught it.
  - **Why it must be fixed.** The brief says: "only the lines that your change makes wrong, never an assertion weakened to pass". The change made the count go from 1 to 4. It did not make the count wrong to assert.
  - **Correction.** Add `expect(log.entries, hasLength(4))`. Also assert that the three other entries carry the fields `setting=themeMode`, `setting=language` and `setting=translationNoticeDismissed`.

**Should be corrected, can come later**

- **S1. A write that never answers blocks every later choice. This is not documented.** `lib/data/settings/shell_settings.dart`, `_write` (about lines 656 to 660), with the "no time limit" rule of the repository.
  - **Evidence, by running.** My probe /tmp/claude-1000/s/255942815893/scratchpad/rv-m4w2-d/probes/hung_write_probe_test.dart passes on this commit (copy it to test/ and run it). It shows that a theme write that never answers leaves a later language choice applied but never kept, and its call never ends.
  - Every key shares one write queue, so a stuck write of one key blocks the other keys too.
  - **Risk.** A wave 3 screen that waits on `chooseX` to show a spinner or "could not be kept" would hang.
  - **Correction, now or in wave 3.** Say it in the doc comments of `chooseTheme`, `chooseLanguage` and `dismissTranslationNotice`, and in docs/step-7/shell-settings.md "A choice": the screen shows the choice from the listenable and never waits on the call to draw it. Optionally, give the result returned to the caller a time limit and keep the write queue unbounded, so the order of writes still holds.
- **S2. What the doc says wave 4 gets is incomplete.** `docs/step-7/shell-settings.md` line 77.
  - It says that `ShellSettings` notifies on a change of the language chosen. It does not say three things (I checked these by reading):
    - it does not notify when the phone changes its own language while the setting is "the phone";
    - it also notifies on a change of theme and on a dismissal;
    - at start, the language is the phone's until `loaded` is true, so a schedule made before that would use the wrong language (D40 (l), "in the language of that moment").
  - The author's report says the first two; the doc does not.
  - `ShellSettings` is created inside the widget tree (lib/app.dart, around line 112). Scheduler code wired into `startApplication` cannot reach it.
  - **Correction, in the doc now or at the latest in wave 4.** Write these three points into the doc. Recommend that wave 4 runs the scheduler from a widget below `MaterialApp` that reacts when `Localizations.localeOf(context)` changes. That one signal covers both cases of D43 (ac): a change of the setting and a change of the phone's language. Wave 4 should also wait for `ShellSettings.load()`, which is safe to call more than once.

**Remarks**

- **The author wrote a choice equal to the present one again, where the map said to do nothing.** This departure is justified. Without the write, choosing "the phone" during the load while 'dark' is stored would leave 'dark' in the store, and the next start would bring it back. A choice that failed could also not be tried again. The test of a choice made during the load holds this, and the author's fault F16 showed it fails without the write.
- **The empty cover page is drawn in the phone's theme until the reads end (at most 5 s).** A diver who chose dark on a light phone sees a white page briefly. This is documented (shell-settings.md line 55) and is what the map's option O1 (a) accepted, as chosen in D43 (b).
- **Fault R7 (the gate uses `read` instead of `select`) was caught only by the time-limit test.** The held-read tests passed by chance, because the stored language also rebuilt `MaterialApp`. One test where the stored values equal the defaults and the reads answer late would pin this directly. Optional.
- **`onGenerateTitle` (the name in the task switcher) is in the phone's language until the settings are read.** Not seen in the app; no action needed.
- **Answers to the questions of the review:**
  - **First frame.** The first frame is correct and bounded. Both providers are created lazily in the same first build, and each read has the same `readTimeLimit`. The tests prove nothing of the app is shown at the limit minus 1 ms and that the disclaimer shows in the phone's language and theme at the limit. Late answers are dropped, a failing read gives the default, and the case where the disclaimer answers first or last is caught (R25). Closing the app during the load is safe.
  - **Stored forms.** The two old storage names are unchanged and pinned by a test. An unknown word (for example a sixth language written by a later version) is read as "the phone" and stays in the store. A wrong type gives the default. Nothing is written at start, and the logs carry neither the value nor the word.
  - **Wiring.** High contrast follows the phone in all 12 combinations. screens_test.dart and the 200% tests pass. "The language of the phone" follows a change of the phone's language while the app runs, and a chosen language does not.
- **Quotes of REQUIREMENTS.md.** The tests quote line 38 ("English by default, with translations for…", "The application follows the language of the phone.") only next to tests that prove them, and name no requirement.

### 4. Requirements without a test, and gaps of the trace
- CHK-01d and CHK-01f (REQUIREMENTS.md line 165: "the possibility to select dark/light/system mode … and the language") are not proven by this wave, as D43 (af) intends. The wave 3 screen must name both.
- No gap in section 4 of the requirements trace touches this task. G31 (Imperial) and G38 (translations) belong to other tasks.

### 5. What I did not review
- Behaviour on a real phone: the shared_preferences store on Android, and the theme and language of the system splash screen.
- The integration tests beyond their passing run inside `tools/check.sh`.
- Tasks E and F.

### Questions for Arnaud
None.

Verdict: do not merge yet (M1: restore the count of log entries in the changed disclaimer test)
