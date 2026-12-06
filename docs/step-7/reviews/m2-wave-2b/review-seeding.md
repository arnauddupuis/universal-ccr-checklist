## Review of M2, wave 2, part B: the seeding of the shipped content and the frozen copies of a run

### 1. What I reviewed
- **Commit:** 634a204 (branch worktree-wf_de724a02-3f9-1), diff from d012ff8.
- **Checkout:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m2w2b-seed.
- **Scope, my lens only:** docs/step-7/seeding.md, lib/data/seeding/**, writeShippedContent, startRun and the level methods in lib/data/db, decodeFrozenRun, test/data/seeding/**, and the parts of database.md on frozen copies and on what the seeding may do.
- **Where I ran my probes:** in a copy of the checkout, /tmp/claude-1000/rv-m2w2b-seed/copy/test/probe/ (p1_real_test.dart, p2_break_test.dart, p6_test.dart). Their outputs are in /tmp/claude-1000/rv-m2w2b-seed/out/ (p1_dump.json, p1_interface.txt, p2_log.txt, p6_log.txt, p6_frozen_edit.json). The comparison script is /tmp/claude-1000/rv-m2w2b-seed/probe/compare.py.

### 2. Checks
- **`tools/check.sh`** in the review checkout: exit code 0. Last lines: "unit and widget tests ... All tests passed! / test report: 50 suites, 1 skipped test(s), 1 allowed / coverage: 5058 of 5114 lines = 98.90% / integration tests on the Linux target ... All tests passed! / PASS". The full log is /tmp/claude-1000/rv-m2w2b-seed/check.log.
- **`git status --short`** was empty before and after.
- **`python3 -I tools/gate.py M2`**: exit code 0. Its output: "M2: 16 requirements, 1 not proven" and "M2 PLAT-07: NOT PROVEN". The author's report says the same.
- **Not run:**
  - the part of the M2 gate that needs a device ("Durable saving is timed on a device"): it goes to the device-tester.
  - a reset of a user's level edit. No reset exists: there is no such method in lib/data/db, and REQUIREMENTS.md does not ask for one. It only says (L139) "a configuration option that the user can edit".

### 3. Findings

#### Must be corrected before the merge
None. Every fix below is in the Dart layer and needs no change to the schema, so closing schema version 1 does not block any of them.

#### Should be corrected, can come later

**S1. Proved by running: a run can be closed whose frozen cell types file `decodeFrozenRun` refuses. The record is then unreadable for good, and its hash still matches.**
- **The three ways in:**
  - (a) `editLevel` (drift_local_database.dart:340) accepts a unit that is wrong for the level's quantity, and accepts an edit of the level that points to a part of the worksheet (the linearity level, LV3 in the invented file).
  - (b) The seeding keeps an edited limit while the shipped level's quantity changes under it (drift_local_database.dart, the levels loop: when `edited` is set, only "place" is written).
  - (c) `startRun` (line 463) accepts any `cellTypesJson`, and `frozenCopiesOf` (frozen_copies.dart:48) never decodes what it builds.
- **Evidence** (p2_log.txt, P3), each case a run closed and then decoded:
  - LV1 edited in mV, then shipped as `ageFromInstallation`: "DECODE FAILS: FrozenRunException(run 1: $.levels[0].limit.unit levelUnit)";
  - LV1 then shipped as linearity/part: "linearityOwnLimit";
  - the edit of LV3 (the linearity level): "linearityOwnLimit";
  - an edit with unit `years` on a level in mV: "levelUnit";
  - an edit with unit `volts`: `frozenCopiesOf` throws StateError.
- **Why it matters:** this contradicts decision B and D30 ("A closed run is readable from its own row"). It cannot happen at this merge: nothing in lib/ outside lib/data calls `editLevel` or `startRun` (checked with grep). The author defers it to M4/M5 in the report, under "What I did not do".
- **Correction** (Dart only):
  - `frozenCopiesOf` decodes its own output and `checkCellTypesReferences`, and throws when either fails;
  - the code that starts a run runs `decodeFrozenRun` on the row it is about to insert, or decodes the given copies, before `startRun` writes;
  - `editLevel` refuses a unit outside `Quantity.units` of the stored quantity, and refuses a level whose form is `part`;
  - the seeding rule for an edited level whose shipped quantity or form changes becomes: keep the edit in its row (plan, "Upgrades": "The user's edits of levels are kept, as edits"), but `frozenCopiesOf` applies it only while it is valid for the level as shipped. Record this in seeding.md.
- **When:** before the gate of M2. Decision B is part of what the M2 gate shows.

**S2. Proved by running: a retired list can be run, and a unit can be added to a retired model.**
- p2_log.txt, P4: "a run of a RETIRED definition started: 1", "unit added to a RETIRED model: 2".
- The home screen hides retired rows (catalogue_repository.dart:112 and :119), but the layer does not refuse them.
- **Correction:** `startRun` refuses a new run on a definition with `retired` set, and `addUnit` refuses a model with `retired` set. A run already in progress may still be completed, aborted or cancelled: the test on the kept file needs that. Dart only.
- **When:** before M4 (units) and the first screen that starts a run.

**S3. Read only: nothing in the interface gives the levels that apply now.**
- `levels()`, `levelsOf()` and `cellTypes()` return retired rows with a flag, and the caller has to filter them.
- `frozenCopiesOf` is safe: it walks the shipped file, so a retired level never enters a frozen copy. Read in the code, and confirmed by the diff in E below.
- **Correction:** either say in seeding.md that levels are judged from the frozen file only, or add a read of the current levels that leaves retired rows out.
- **When:** before M3 ("Rules and shipped cell types").

**S4. Read and reasoned, not run: the format decoder pinned today can make every existing run unreadable (point 6).**
- `decodeFrozenRun` uses the decoder of today. That decoder refuses any `formatVersion` other than the one constant (format_parts.dart:118-124, `formatVersion = 1` in format_values.dart:540), refuses unknown keys (format_reader.dart:166), and its rules on references and values are strict.
- **What breaks if the decoder later refuses what it accepts today:**
  - every run row of version 1 on a tester's device or on this machine throws `FrozenRunException`, so its history cannot be shown;
  - `verifyClosedRunHashes` still reports no mismatch, because the hash covers the texts, not whether they decode;
  - the seeding itself still works.
- **Which test would notice:** only `expectEveryClosedRunDecodes` in test/data/migration_test.dart:217, on test/data/db/kept/closed_runs_v1.sqlite. Its closed runs freeze a *created* model file and the invented files, so it does not exercise the *shipped* path (sheet link, draft or sealed state, undecided markers in a shipped file). The CHK-37 test of seeding_test.dart builds its runs from the fixtures of the same commit, so it cannot notice a narrowing of the decoder.
- **Rule for the main session to record:**
  - within format version 1, the decoder may only come to accept more, never less; the strict checks on shipped files at start stay where they are;
  - any change that refuses something accepted today is format version 2: the decoder then keeps a reader of version 1, and `decodeFrozenRun` picks the reader from the version in the row's text;
  - add a kept corpus that is never written again, test/data/format/kept/v1/: the generated files of each build given to testers, plus a frozen copy with a user-edited level. Every later decoder must read them.
- **When:** record the rule now. Add the corpus before the first build given to a tester.

**S5. Read only: a content mistake shuts out all of a user's data.**
- A sheet that changes a list's kind without a new version makes the whole seeding refused, on every database with a run on that list. The application then shows only the failure screen (author's test at seeding_test.dart:491; my A1 probe confirms the dump is unchanged).
- **Correction:** a check in `tools/check.sh` against the kept corpus of S4: same list id and version, different kind, means fail.
- **When:** before the first build given to a tester.

#### Remarks
- **R1.** The CHK-37 test does not cover the removed list, the removed model or the changed worksheet definition. My probes did, and each passed (row unchanged, model, list, cell types and texts equal, hash matching). Adding them would be cheap.
- **R2.** The question named by an undecided level (Q2) is not stored. The interface returns `UndecidedLevel` with no reference, and the file keeps it. Acceptable, but say it in seeding.md.
- **R3.** The kind of a level's source is not stored in `cell_type_levels`. Today a reader gets it only from the shipped file, or from the run's `cell_types_json`. A warning recorded later must take `limit_source` from the frozen file.
- **R4.** An edited level whose shipped value became undecided keeps the user's number in the frozen copy (P3, "bound -> undecided": decodes). This matches "The user's edits of levels are kept, as edits"; worth one line in seeding.md.

#### Proven sound
- **Item 1, value by value** (p1 plus compare.py, the three real generated files):
  - counts: 2 cell types, 9 levels, 1 model, 1 number of cells (3), 0 options, 1 list;
  - **no difference** in the type, quantity, level word, side, exact number with its scale (9.5 is stored as 95 with scale 1), unit, whether the number raises the level, or the place each level applies to;
  - the body of the list is byte for byte the text of sidewinder.json, and the model name is "Sidewinder";
  - LV8 (`? (Q2)`) is `form=undecided` with every number column NULL, and the interface returns `UndecidedLevel`;
  - LV9 is `form=part`, `part_key=cell-types.WP4`, with no number, and the interface returns `PartLevel`;
  - the kinds of the sources are not stored (R3).
- **Item 2, the frozen copy:**
  - every change, one at a time, left the closed run row unchanged, decoding to equal model, list, cell types and texts, with its hash matching: same version with another body, new version, list removed (B in p6), model removed, every level changed, a general rule, the worksheet definition, an application text, and a second level edit;
  - with no edit, the frozen text equals the shipped text, for the invented files and for the real ones;
  - with one edit, it differs from the real shipped file only at that level: sources reduced to `user`, and the number. Only the edited level is marked `user`.
- **Item 3, the rules of decision C:**
  - grep finds no REPLACE, ON CONFLICT, OR IGNORE, insertOnConflict or customStatement in drift_local_database.dart or lib/data/seeding;
  - an unedited level follows every change of the file: level word and side, then bound to undecided to tolerance to part, to `all`, to an undecided type, and back. No number is left behind (p6 CD);
  - a level no longer shipped is retired, and keeps its edit (author's test);
  - failures half way, with real writes before the throw, leave the dump of every table unchanged: the kind change on L4 after the new version of L1 and the renamed models (A1), and a user model holding `trial` after `mini` was renamed (A2);
  - a second start writes nothing: report 0/0/0, the dump is the same, and after reopening and seeding the database file has the same bytes and the same modification time.
- **Item 4, retired rows come back:** a retired model shipped again keeps its id and is no longer retired; the old version stays retired.
- **Item 5, gate 2:** no domain number, level word, unit or text in lib/data/seeding, lib/data/repositories or lib/startup. Nothing is invented: an undecided name is NULL, undecided numbers of cells give no row, an undecided kind or technology is NULL.

### 4. Requirements without a test, and gaps of the trace
- PLAT-07 is not proven (`gate.py`). It is outside my lens, but it blocks the M2 gate.
- CHK-37 (REQUIREMENTS.md L173: "An aborted checklist is kept in the history and is immutable like a completed one.") is proven by the seeding test, an aborted run included.
- Section 4 of the requirements trace: G24 and G25 touch this milestone and are answered (Q38, and the plan's "Immutability"). Nothing open there.

### 5. What I did not review
The start-up, the opener, the failure screen, the home screen, the hash, the kept file and the closing of schema version 1 belong to the two other reviewers. I did not review the l10n texts or the integration tests beyond the fact that they pass, and I ran no device.

### 6. Questions for Arnaud
None.
