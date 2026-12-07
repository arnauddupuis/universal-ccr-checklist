## Correction review of M4, wave 2, task D (the shell settings), round D45 (a) to (c) plus the R7 remark

All five corrections are closed and nothing is broken. Nothing must be corrected before the merge. **Verdict: merge.**

### 1. What I reviewed
- **Commit:** 82d835f, on branch worktree-wf_44d224c3-b5c-1.
- **Checkout:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w2-d. Both `git rev-parse --show-toplevel` and `git rev-parse HEAD` gave the expected values.
- **Diffs read:**
  - The corrections: `git diff 95dcca7 82d835f`.
  - Their scope against main: `git diff 069a647 82d835f`.
- **Documents read:** the first review, the correction report, the constants COMMON and D of tools/workflows/m4-wave-2-corrections.js, and D45.

### 2. Checks
- **`tools/check.sh`**, run in the review checkout: **exit 0**.
  - Last lines: `test report: 89 suites, 1 skipped test(s), 1 allowed`; `coverage: 7696 of 7877 lines = 97.70% (minimum 85%)`; Linux integration tests `00:34 +4: All tests passed!`; `PASS`.
  - Log: /tmp/claude-1000/s/825097398976/scratchpad/rc-m4w2-d/check1.log
- **`git status --short`:** empty before and empty after.
- **`python3 -I tools/gate.py M4`:** `M4: 32 requirements, 13 not proven`, the same as before this round.
- **Faults:** I adapted the first reviewer's script, which now holds the 18 old faults and 5 new ones, and ran all of them on a copy of 82d835f.
  - Script: /tmp/claude-1000/s/825097398976/scratchpad/rc-m4w2-d/faults/run_faults.py
  - Results: /tmp/claude-1000/s/825097398976/scratchpad/rc-m4w2-d/faults/summary.txt and N4.log
  - The copy's build and .dart_tool folders are deleted.
- **Device:** none needed, none started.

### 3. The corrections, one by one
1. **D45 (a), M1 (the count of log entries): closed.**
   - The test asserts `hasLength(4)` and that every entry is a warning. The three setting entries are checked by their fields, in any order.
   - Fault R28 (a duplicate warning) now fails "a setting that cannot be read shows the disclaimer" with `Expected: an object with length of <4> … Which: has length of <5>`. It also fails the two repository tests.
   - New fault N4 (every failed read logs `setting=themeMode`) fails the same test with `has no match for 'setting=language'`.
2. **D45 (b), S1 (a write that never answers): closed.**
   - **No behaviour changed.** In lib, the only change since 95dcca7 is 24 added comment lines in shell_settings.dart. `settings_repository.dart` is unchanged.
   - **The comments are accurate.** The three method comments and the new paragraphs of shell-settings.md ("A choice" and "The rule for a screen") match the code (`_write` chains every key on `_writes`) and what the probe shows.
   - **The first reviewer's probe still passes** (hung_write_probe_test.dart: `00:02 +1: All tests passed!`). That is the documented behaviour.
   - **The adopted test holds it:**
     - N2 (a 5-second time limit on the returned result) fails "a write that never answers leaves every later choice…".
     - N3 (`_writes = kept;` removed, so writes are no longer queued) fails both that test and "two quick choices are kept in the order…".
3. **D45 (c), S2 (what the document tells wave 4): closed.** I checked each sentence against the code:
   - **No signal when the phone changes its own language: true.** Nothing under lib/data/settings or in lib/app.dart observes the phone's language. Only `MaterialApp`, given a null `locale`, follows it (app.dart lines 147-149).
   - **A signal on theme, language, dismissal, and once at the end of `load`: true.** See shell_settings.dart lines 95, 112, 131 and 150.
   - **Created inside the widget tree: true.** A provider in app.dart lines 112-115 creates it and calls `..load()`.
   - **`load()` is safe to call twice: true.** It is memoised (`_loading ??= _load()`, line 74). Two tests hold it: "the load reads each kept value once, notifies once, and writes nothing" and the new "a load asked again after a choice reads nothing, notifies no one, and leaves the choice". Fault N1 (no memo) fails both.
4. **The R7 remark: closed.**
   - The two new tests in app_shell_settings_test.dart store values equal to the defaults and hold the text reads. While the settings are unread they find no `Text`.
   - R7 (the gate uses `read` instead of `select`) now fails both new tests as well as the time-limit test.
   - New fault N5 (the load notifies only when a value differs from its default) fails the same three tests.
5. **The 18 faults: closed.** All 18 still exit 1. Failing tests per fault:

| Fault | Failing tests |
|---|---|
| R1 | 2 |
| R2 | 5 |
| R3 | 1 |
| R4 | 1 |
| R5 | 1 |
| R6 | 1 |
| R7 | 3 |
| R8 | 6 |
| R9 | 2 |
| R10 | 2 |
| R12 | 1 |
| R13 | 2 |
| R17 | 8 |
| R24 | 2 |
| R25 | 3 |
| R26 | 19 |
| R27 | 2 |
| R28 | 3 |

   The five faults I added in the lines this round changed (N1 to N5) each fail at least one test, as described above.

### 4. What the round may have broken: nothing found
- **First frame:** the earlier first-frame tests and the two new ones pass, and R1, R2, R3, R24, R25 and R7 still fail them.
- **The two old storage names:** unchanged against main 069a647 (`disclaimer.doNotShowAgain`, `disclaimer.doNotShowForVersion`).
- **Files the task may not touch:** against main, nothing changed under lib/l10n, lib/navigation, lib/data/db, lib/data/repositories, lib/reminders or input_data, and no .arb file changed. The whole task changes 13 files, all within task D's allowed files. lib/startup/start_up.dart changes in comments only, as the first review found.

### 5. Findings
**Must be corrected before the merge:** none.

**Should be corrected, can come later:** none.

**Remarks**
- **R-a. One sentence of shell-settings.md is too broad** ("The scheduler", third point). "until `loaded` is true, its language is the default, 'the phone', whatever is kept" is not true when a choice is made before the load ends (shell_settings.dart lines 86-91 keep that choice). In practice the gate hides every screen until `loaded`, so it does not matter. Suggested wording when the document is next edited: "unless a choice was made in this run".
- **R-b. Two different reasons are given for the absence of a time limit on writes.** shell-settings.md says "two writes of one key cannot reach the store out of order" in the repository section, and "two writes cannot reach the store out of order" in "A choice". Only the second matches the single queue of `ShellSettings`. This is wording only.
- **R-c. No test holds "`ShellSettings` does not notify on a change of the phone's language".** It holds by construction (there is no observer). Wave 4's own wiring test should cover it, by changing the phone's locale with the setting on "the phone" and checking that the scheduler runs again.

### 6. Requirements without a test, and gaps of the trace
- CHK-01d and CHK-01f stay not proven, as D43 (af) intends: the wave 3 settings screen must name them.
- No gap of section 4 of the requirements trace touches this round.

### 7. What I did not review
- Behaviour on a device (the shared_preferences store on Android).
- Tasks E and F.
- The documents and the content sheet that the merges of main brought; they are outside this task.

### Questions for Arnaud
None.

Verdict: merge
