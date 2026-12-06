## Stage 1 of M3: the rules specification is written (no code)

I added one document, `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_ae789bdb-c8d-1/docs/step-7/rules.md`. Nothing under `lib/` or `test/` was touched, and no shared file was changed. `tools/check.sh` exits 0.

## For the main session to decide first

1. **Partly undecided limits (open point O12).** Decision C is applied as written: a limit with any undecided part is never applied and gives "not judged" with its question. A hint field, `wouldRaise`, tells the screen when every possible answer would raise a level; it is never recorded. I propose, but did not apply, a looser reading: judge a value when every answer gives the same outcome. It would warn more, but its result does not say "not judged", and the record would hold a limit whose edge is not decided. If you take it, rows R5.4, R5.6, R5.8, R5.13, R4.9, R6.5 and R10.7 change.
2. **45 rows, not 46.** The M3 section of `docs/step-5/requirements-coverage.md` has 45 rows, and its own count table says 45. I counted them by script from `requirements-reading.json`. The brief says 46. I did not guess a 46th.
3. **The rules take their own plain input classes.** `local_database.dart` (line 19) and `calendar_date.dart` (line 1) both import `package:flutter/foundation.dart`. So `lib/rules` imports nothing from `lib/data/db`. A new adapter, `lib/data/repositories/run_judging.dart`, will build the input from the run row, its frozen copies, its answers, its values and its cells. `CalendarDate` still brings Flutter in indirectly, so the rules run under `flutter test` until that import becomes `package:meta`.
4. **Two inputs that decision A does not list in its brackets.**
   - `RunRow.unitHardwareOptions`: a frozen copy of the run, needed for limits that depend on hardware.
   - `AnswerRow.held`: needed for open point O7.
   Both are named as inputs in section 2.2, so neither is hidden.

## What the document holds

- **Section 2, the function `judgeRun`:**
  - Its inputs, each named with the class and field it comes from today.
  - Its output: the warnings, plus a "not judged" list that is never recorded.
  - Conventions for the table of recorded warnings:
    - a closed list of seven causes;
    - `limit_key`: the identifier of a level or general rule, or `<id>#limits[i]` / `#rules[i]` / `#limitsWithoutValue[i]`;
    - `limit_source`: one word, the first of `user, printed, manual, requirements, arnaud, proposed` that the sources hold.
  - Which answer or value each warning points to, and a walk through every `CHECK` of `schema.drift` lines 301–331 showing each form fits. A rule between two answers stores the second answer's number where a bound or centre goes.
  - The six general rules the code finds by identifier (GR4 to GR9), with the FORMAT.md sentence that says identifiers never change.
  - Numeric literals: none expected in `lib/rules`. The ×100 of a percentage and the 12 months of a year go to helpers in `lib/core`; durations are returned in their own unit.
- **Section 3, rules R1 to R12, each with a decision table on invented files:** about 170 rows. R3 gives the FX CCR 8.8 mV example: one critical warning, key `cell-types.LV5`. R4 takes the four solid state sentences one by one; the current draft can carry all four.
- **Sections 4 to 9:** the statements and what M3 can prove of each, the shipped-values test, the gate 2 checks, 14 open points, the draft's undecided items (Q2, Q3; questions Q1 and Q4), and the decisions taken.

## How I know

- **`tools/check.sh`:** run before any change and after each commit. The last run exits 0; its log ends with `00:15 +1128 ~1: All tests passed!`, then `00:18 +3: All tests passed!` (Linux integration), then `PASS`. Logs are `check-before.log`, `check-after.log`, `check-final.log` and `check-final2.log` in `/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/63c04285-a8f0-4056-97cf-34125324bddc/scratchpad/m3-specification`.
- **Quotes:** `check_quotes.py` (same scratch folder) compares each `L<n>: "…"` with that line of REQUIREMENTS.md. The final result is "76 quotes checked, 0 not found", exit 0. On a copy where I changed two quotes it printed "2 not found", exit 1.
- **Dates and linearities:** `verify_rows.py` recomputes the calendar dates of R7 and the linearity values of R8 with exact fractions. It caught one wrong row, R8.10 (68.148, not 68.149), which I fixed.
- **Fixture numbers:** checked by grep; none of the invented limit numbers appears in REQUIREMENTS.md or `docs/content/*.md`. Two inputs, 6.5 and 60, were replaced because a real limit of the same kind exists or is close.
- **Not checked by script:** the other "Expected" cells (beyond the R7 dates and R8 values) were checked by hand only.
- **Reviews:** two advisor reviews; all their findings are applied.

## Git

- Worktree `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_ae789bdb-c8d-1`, branch `worktree-wf_ae789bdb-c8d-1`.
- Started from `d5a2d78`; commits `589148b`, `4347921`, `6543242` (last).
- `git status --short` is empty.

## Not done

- No code: no rules, no lint, no tests (stages 2 to 4).
- No change to any shared file.
- `tools/gate.py M3` was not run; no test names an M3 requirement yet.

## Changes needed in shared files (each with its owner)

1. `lib/data/db/local_database.dart`: `completeRun` and `abortRun` must write the warnings inside the closing transaction (decision B).
2. `lib/core/numbers`: an exact quotient (BigInt numerator and denominator), and a quotient shown as a percentage, cut at N decimals.
3. `lib/core/dates`: adding or subtracting whole months or years, falling back to the last day of the month (decision E).
4. `lib/core/dates/calendar_date.dart`: replace `package:flutter/foundation.dart` with `package:meta`.
5. `tools/check.sh`: the lint against numeric literals in `lib/rules` (stage 4).
6. Milestones M5 and M6 must store a typed worksheet column as a value of the row that fills it, keyed by the column id, about its cell (decision 9.7).

## Decisions taken

These are the engineering decisions 9.1 to 9.14 in section 9, each with its reason. The main ones:
- plain input classes in `lib/rules`, filled by an adapter;
- "not judged" is computed and never recorded;
- one warning per thing judged, at the highest level raised; at equal levels, the checklist's limit is recorded before the part's and the cell type's;
- the `limit_key`, `limit_source` and cause conventions above;
- a cell's warning points to the first value about that cell; a computed value's warning points to the diver's input that comes last;
- ages are counted in whole calendar months or years;
- general rules are found by identifier, and the two default durations by the role they are the default for.

## Questions for Arnaud

1. **The edge of an age limit (O13).** "A cell past its age limit is a warning." (L146) and "A solid state sensor past its limit is a warning." (L151) say *past*, but "then a warning (orange) at the limit." (L179) says *at*. Is the warning raised on the limit date itself, or the day after? The code reads this from the file. The draft says "at or above" and the shipped-values test asserts the draft until he answers.
2. **A millivolt limit not from the form or the manual (O3).** Does such a limit on a checklist (written from REQUIREMENTS.md, from his answer, or by the user) apply to a solid state sensor? L151 says "a millivolt range printed by the model's checklist or manual does". Meanwhile it applies, which warns more. No sheet has such a limit today.
3. **A test held for less than its minimum (O7).** L92 says only "The time a test was really held is recorded." Is a test held shorter than its minimum duration a warning? Meanwhile it is shown as "not judged" and nothing is recorded.
4. **A reading of zero in air (O10).** The linearity cannot be computed. A galvanic cell is still critical through its millivolt level, but a solid state sensor gets no warning unless the checklist prints a range. Is a zero reading in air a critical warning for the linearity? Meanwhile it is "not judged" (reason `zeroDivisor`).
5. **The 46th row:** see point 2 under "For the main session to decide first" (a question for the main session, not a diving question).
