## Second pass on 0b0ec1b: all three findings are closed

**Verdict: merge.**

I read `GIT_OPTIONAL_LOCKS=0 git diff b8d8550 0b0ec1b` in `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-sw-tests` (HEAD is 0b0ec1b1cba79433c3817a0895f60ec9a22343d7). It changes only `test/rules/shipped_files_run_test.dart`, `test/rules/r11_durations_test.dart` and `docs/step-7/rules.md`.

### Checks
- **`tools/check.sh`:** exit 0. Last lines: `00:25 +4: All tests passed!`, `PASS`. It also printed `test report: 87 suites, 1 skipped test(s), 1 allowed` and `coverage: 7596 of 7777 lines = 97.67%`.
- **`git status --short`:** empty before and after.
- **Untouched:** the diff of b8d8550..0b0ec1b on `lib/`, `docs/content`, `docs/step-7/views`, `input_data` and `tools` is empty.
- **Faults:** I made all 18 faults of my first pass again in a scratch copy, this time against the whole `test/rules` folder.
  - Every fault now fails at least one test.
  - On the shipped-files test, each fails the same tests it failed on b8d8550.
  - lib/ and test/ were restored after each fault and match the checkout. The copy is deleted.

### The three findings
1. **Finding 1 (one question for two open parts): closed.**
   - The open roles now get `<model>.Q98` and "keep going" keeps Q99, in the keep-going test and in the FIELD-57 copy.
   - A new count, `bothQuestions > 0`, and a check that the role's question is never the "keep going" question were added.
   - The guard test now holds Q70 to Q89, Q98 and Q99 absent from the model files, and `cell-types.Q99` absent from the cell types file.
   - Fault M1 now fails the keep-going test: `Expected ResolvedDuration[5, minutes, minimum, notDecided, sidewinder.Q99 …]`.
2. **Finding 2 (the whole runs lost the draft's open parts): closed.**
   - The copy in the shape of the draft opens the same rows as the file generated from the a339bbb sheet (my `oldgen/sidewinder.json`):
     - `limitsWithoutValue` of R35, R37, R40, R41 and R45, with the same form (`{undecided, printed}`)
     - the `values` of R35 and R37 (`{undecided}`)
     - the ticks of R15, R16, R17 and R46
     - the role and "keep going" of R46
     - the kind of R47
   - Every form is one the generator wrote.
   - The only differences are deliberate: 16 distinct questions where the draft shared Q22, Q27 and Q34; and R47 keeps `"hardware": "always"` beside its open kind, which the draft did not have. The decoder accepts that, and it is harmless.
   - A test checks that every part is open and each question is distinct. The copy runs through the whole runs with `meets: true`.
   - Fault M13 now fails 6 runs of that copy, plus R5.15 in r05.
3. **Finding 3 (no test sees a missing answer of an open role): closed.**
   - I worked out R11.71 myself before reading it. The row is R12 with its one role open (`trial.Q50`) and no duration, passed, held 1 min.
     - Under the answer pre-breathe: no duration, so nothing (rule 1).
     - Under the negative check: 1 min reaches the 47 s of GR21, so nothing.
     - Under the positive check: 1 min is short of the 4 min of GR22, so GR11.
   - Some answers raise and others do not: case D37 (d). The result is "not judged", `what` `cell-types.GR11`, question Q50, wouldRaise false, which matches the definition in rules.md line 167 (true only beside a level that every answer raises).
   - That is the author's row: `nj cell-types.GR11/trial.Q50 @R12`.
   - GR21 and GR22 are invented general rules of `test/rules/support/trial.dart`, and 1 min is an invented time held: no domain value.
   - The new sentence in R11 rule 6 is true of the code.
   - Fault M12 now fails R11.71: `Expected ['nj cell-types.GR11/trial.Q50 @R12'], Actual []`.

### Anything new
Nothing to correct. The new paragraph in section 8 of rules.md is true.

### Questions for Arnaud
None.

Evidence is in `/tmp/claude-1000/s/825097398976/scratchpad/rv-sw-tests`: `check2.log` (the tools/check.sh run) and `faults2.log` (the fault runs).
