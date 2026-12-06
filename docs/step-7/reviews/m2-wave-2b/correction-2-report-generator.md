## Report: second correction round, generator branch (M2, wave 2, part b)

Both points are done and committed in 822c74b. `tools/check.sh` exited 0 on that commit.

**Worktree:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_de724a02-3f9-2, branch worktree-wf_de724a02-3f9-2.
- Started from a8208a4, ended on **822c74b**. That is one new commit: no amend, no merge, no push.
- Files changed:
  - /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_de724a02-3f9-2/tools/content/generate.py
  - /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_de724a02-3f9-2/tools/content/tests/test_generate.py
  - /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_de724a02-3f9-2/tools/content/tests/test_real_sheet_numbers.py
  - /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_de724a02-3f9-2/docs/step-7/checklist-format.md
- I did not touch sheet.py, docs/content or lib/data/format.

### tools/check.sh (run on 822c74b)
- Exit code: **0**. The whole log is in /tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/63c04285-a8f0-4056-97cf-34125324bddc/scratchpad/wave2b-generator-corrections-2/check.log
- Python step: `Ran 385 tests … OK`.
- Last lines:
  - `test report: 42 suites, 1 skipped test(s), 1 allowed`
  - `coverage: 4308 of 4322 lines = 99.68% (minimum 85%), 52 files under lib/, 7 excluded`
  - Integration tests on the Linux target: `00:03 +2: All tests passed!`, then `PASS`
- The real-sheet test now prints these counts of Limit, Duration, Formula, Rule and Shown lines read: app-texts **19** (it was 0; these are its free-text Shown lines), cell-types **14** (was 12), sidewinder **80**.
- The three real files are unchanged. I regenerated them with a8208a4's generate.py into my scratch folder, and `cmp` against what check.sh wrote gives `same app-texts.json`, `same cell-types.json`, `same sidewinder.json`.

### git status --short
- My worktree: empty.
- Main checkout: ` M docs/HANDOFF.md`, ` M docs/step-7/decisions.md`, and untracked `docs/step-7/reviews/m2-wave-2b/` plus `tools/workflows/m2-data-layer-wave-2b{,-review,-corrections,-correction-review,-corrections-2}.js`. None of these is mine: I wrote nothing in the main checkout.

### The points
**Point 1: the generator refuses an identifier written with a zero in front, for every code.**
- **What it does:** a new `zero_identifiers()` in generate.py runs after `sheet.py check` accepts the sheet. Each refusal gives the sheet, the line and the reason. It looks at:
  - block headings;
  - the identifiers of values and options (Value, Label, Limit, Option V…);
  - every reference outside quoted text, including `? (Qn)` markers, `Questions`, `About`, `Removed`, `Hardware` (as a line or a sub-line), and `ANSWER`, `MANUAL` and `PRINTED Mn` origins;
  - a Quote block used as a whole address (`Source: as printed, M02`);
  - the identifier of a placeholder (`{V05.2}`).
- **Why that rule:** the decoder accepts only a number from 1 without a zero in front. `lib/data/format/format_values.dart:340` reads: `if (RegExp('^$code[1-9][0-9]*\$').hasMatch(rest)) return true;`
- **The old test is now a refusal test:** `test_1_an_identifier_written_with_a_zero_in_front_is_refused`. It covers:
  - Q01 as a heading, in a marker `? (Q01)` and in `Questions: Q01, Q1`, each refused at its own line;
  - LV04 as a heading and LV03 to LV05 in an About line.
- **New test, one kind at a time:** `test_1_no_kind_of_identifier_with_a_zero_in_front_reaches_a_file` rewrites each of the 17 codes in every invented sheet together, so references from another sheet (WD, WP, TX) are covered too. For each sheet that changed, it asserts:
  - `sheet.py check` reports no failure;
  - the generator refuses, and gives no reason other than the zero in front;
  - every line that writes the kind outside quotes is refused, apart from `Last numbers`;
  - no line the rewrite left unchanged is refused;
  - the set of codes tried is exactly the 17 codes.
- **checklist-format.md:** the sentence saying that a file names both `<m>.Q1` and `<m>.Q01` is replaced. A bullet in "What the generator refuses" now lists the 17 codes, where an identifier is refused, and what is not scanned.
- **Fault shown:** a copy of the new generate.py without the `self.zero_identifiers()` call, with sheet.py placed beside it in my scratch folder.
  - Both new tests fail, 19 failures in all. The first prints `AssertionError: Refused not raised`, and so does each of the 17 code subtests: B, C, CT, GR, L, LV, M, N, O, Q, R, S, TX, V, W, WD, WP.
  - The real cell-types output is unchanged under this fault, as expected: no real sheet writes a zero in front.

**Point 2: the real-sheet test compares what a level judges, the kind of a cell type and the role of a default, and counts Shown.**
- **What the test now reads and compares:**
  - each level's `Cell type` (`all` → `"all"`, CTn → `cell-types.CTn`, or a marker) and its `Quantity`, with the words of checklist-format.md "Cell type, Level…";
  - the role a general rule is the default for (`Default for` → `defaultFor`, through ROLES);
  - the `Kind` of a cell type (`solid state` → `solidState`).
- **Unknown words:** the reader refuses them as "cannot read". The self-test checks this for each new key.
- **Shown in the plain count:** `Shown` is now in the plain count of the fail-closed check.
  - A Shown line in a Text block is free text (FORMAT.md line 86), so it is counted as read and no value is compared.
  - A Shown line in a CT block now stops the test with "does not know". At a8208a4 such a line passed silently: that is part (d) of the review.
- **New self-test:** `test_a_change_of_what_a_level_judges_of_a_kind_or_of_a_default_is_found` changes each of these fields on the decoded real file, to every other word, to another cell type of the file, to "all", or drops it. Each change must give a difference.
- **Faults shown:** six copies of generate.py, each with sheet.py beside it. Each changed the cell-types output, and `test_every_number_and_word…` printed:
  - LV3 millivolts in air written as oxygen: `cell-types.LV3 quantity: the sheet writes millivoltsInAir, the file holds millivoltsInOxygen`
  - LV1 age from installation written as from manufacture: `cell-types.LV1 quantity: the sheet writes ageFromInstallation, the file holds ageFromManufacture`
  - LV1 cell type CT1 written as CT2: `cell-types.LV1 cellType: the sheet writes cell-types.CT1, the file holds cell-types.CT2`
  - LV3 written for all: `cell-types.LV3 cellType: the sheet writes cell-types.CT1, the file holds all`
  - galvanic written as solid state: `cell-types.CT1 kind: the sheet writes galvanic, the file holds solidState`
  - the default written for the other role: `cell-types.GR1 defaultFor: the sheet writes negativeCheck, the file holds positiveCheck`
- Under the first five faults the new self-test also fails. The faulty generator and the test's own change cancel out, the effect the review called harmless on the older self-test.
- The faulty copies and their logs are in /tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/63c04285-a8f0-4056-97cf-34125324bddc/scratchpad/wave2b-generator-corrections-2/faults/ (one folder per fault, each with log.txt). The script that made them is faults.py in the same scratch folder.

### Decisions taken
- **Any number starting with 0 is refused,** including a bare `R0`, because the decoder accepts `[1-9][0-9]*` only. No test pins the bare zero, and I have not shown that `sheet.py check` accepts such a sheet.
- **`Last numbers` is not scanned.** It is a counter: the fixtures write `V0` and `M0` there when no block of that code exists yet.
- **Not scanned either:**
  - free-text keys (sheet.is_free) and quoted texts, except placeholders in a row Text;
  - the item of a source address (`SAMPLE S1.7` is not a section);
  - File, Transcription, Address, SHA-256, Waits for, and the validation part.
  - In Source, Printed, Item, Printed limit, Printed duration and History, only the `? (Qn)` markers and a whole-address Quote block `Mn` are checked.
- **References that never reach a file are refused too:** `Removed`, `About`, `ANSWER` and `MANUAL` origins. This keeps one spelling per identifier.
- **The reader of the real-sheet test has its own word tables,** taken from checklist-format.md, so it does not use the generator's QUANTITIES or CELL_KINDS.
- **I set TMPDIR to my scratch folder** for every run after the first, `tools/check.sh` included.

### What I did not do
- I did not run `tools/content/mutation.py`. It mutates sheet.py, which this round does not change, and it writes in the system temp folder.
- I did not run the Dart decoder on the rewritten sheets. The proof is the generator's refusal, plus the `isBlockId` line quoted above.
- **One breach of the scratch rule:** my first full Python test run, before I set TMPDIR, made its temporary folders directly under /tmp. Python's tempfile removes them when a test ends.
- I did not read REQUIREMENTS.md, the plan, requirements-coverage.md or m2-data-layer-wave-2b.js this round. I worked from the task list and the review.
- No device, no Android build.
- **Change wanted in a file outside this round, already recommended by the review:** make check 4 of sheet.py refuse an identifier written with a zero in front, so that the checker and the generator agree.

### Questions for Arnaud
none
