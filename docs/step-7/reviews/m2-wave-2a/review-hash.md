## 1. What I reviewed
- Commit 5329e32 (branch worktree-wf_4e663f6c-1bd-1), against base 240d131.
- Checkout: /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m2w2a-hash. HEAD is 5329e32.
- My lens was the hash of a closed run. I read in full:
  - lib/data/db/run_hash.dart
  - in lib/data/db/drift_local_database.dart: `_close`, `_hashedRun`, `verifyRunHash`, `verifyClosedRunHashes`, `_verify` and `_texts`
  - the run tables in lib/data/db/schema.drift
  - docs/step-7/database.md (sections from "The file" to "Adding a schema version", and decisions 17 to 21)
  - test/data/db/run_hash_test.dart, test/data/db/run_hash_storage_test.dart and test/data/migration_test.dart
  - the author's report, D20 to D27, gates.md (first part and the M2 row) and section 4 of the requirements trace (G10 only)
- I ran every experiment in a copy at /tmp/claude-1000/rv-hash/proj. My test files are there under `test/review_*_test.dart`.

## 2. Checks
- **`tools/check.sh` in the review checkout:** last lines `00:03 +2: All tests passed!`, `PASS`, exit 0.
- **`git status --short`:** empty before the run and empty after it.
- **`python3 -I tools/gate.py M2`:** "M2: 16 requirements, 2 not proven". The two are PLAT-07 and DATA-04 (part b). The main checkout gives the same.
- **gate.py for every milestone, M0 to M14, in both checkouts:** only M2 changed:
  - MOD-02b gains what_a_run_points_to_test.dart.
  - FIELD-02 and FIELD-08 gain frozen_copies_test.dart.
  - CHK-37 goes from 2 test files to 5.
  - No requirement of another milestone is newly counted as proven. M7 CHK-14 is the same in both checkouts.
- **The pinned hash:** I recomputed it with Python hashlib on the pinned text (`python3 -I /tmp/claude-1000/rv-hash/pin.py`). It gives `51094a8509c4a6c61be78b86037952171eb0ac4b5ebb4ae3919b640e5fedfe6b`, which is the hash pinned in the test. Python's `json.dumps(json.loads(s), separators=(",",":"), ensure_ascii=False) == s` is also True.
- **Not run:** the device test (part b).

## 3. Findings

### Must be corrected before the merge

**M1. A run aborted with a reason holding a lone surrogate never matches its hash.**
- Where: drift_local_database.dart, lines 710-713 and 755.
- What is wrong: `_close` hashes the `reason` the caller passed. Every other text is read back from the row. SQLite stores UTF-8, so a lone surrogate is stored as U+FFFD.
- Evidence (run, test/review_surrogate_test.dart): a reason ending in half an emoji (`'Invented reason \u{1F600}'.substring(0, 17)`) gives `given d83d stored fffd status=RunStatus.aborted`, then `verifyRunHash: RunHashMismatch`, then `report: checked=1 mismatches=[1]`.
- Same result for a lone high surrogate, a lone low one and a reversed pair.
- No mismatch for the same texts written through `saveRunText` and `saveValue` and then completed. NUL, astral characters, quotes and backslashes, every control character, U+2028 and a 1 MB text all match.
- Why it matters: a run the layer closed itself is then reported as altered. A typed text cut in the middle of an emoji is enough to cause it.
- Correction: either refuse a lone surrogate in `reason` with an ArgumentError before writing (and in every text the layer writes, for consistency), or hash what SQLite will store. Add a test that aborts with such a reason and verifies.

**M2. One run with invalid UTF-8 makes the whole verification throw.**
- Where: drift_local_database.dart, lines 818-844 and 863-870.
- What is wrong: database.md, "Checking", says: "A run ... whose content cannot be read ... is a mismatch with no computed hash."
- Evidence (run, test/review_hash_test.dart and test/review_more_test.dart): with `UPDATE runs SET notes=CAST(x'ff' AS TEXT)` behind the triggers, both `verifyRunHash` on that run and `verifyClosedRunHashes` throw `DatabaseFailureException(FormatException): Invalid UTF-8 byte`. The same happens with a bad byte inside `cell_types_json`.
- Why: the listing selects every column of `runs`, so reading fails before `_verify`, whose catch covers only the hardware options.
- Why it matters: M11 runs this check on an imported file. One damaged run then hides the report on all the others.
- Correction:
  - List the runs by `id`, `status`, `content_hash` and `content_hash_form` only.
  - In `_verify`, turn any failure to read a run into a mismatch with `computedHash: null`.
  - Test it with `CAST(x'ff' AS TEXT)`.

**M3. The fixture of the migration test leaves 13 hashed columns NULL, so the gate test cannot fail for them.**
- Where: test/data/migration_test.dart lines 99-110 and 157-171; the fixture is `makeFixture` and `closedRun` in support.dart.
- Evidence (run, test/review_nulls_test.dart): these columns are NULL in every closed run of the fixture:
  - runs: notes, location, buddy
  - answers: timer_started_at, held_ms
  - answer_values: text_value
  - recorded_warnings: limit_key, limit_side, limit_unscaled, limit_scale, limit_unit, limit_number_raises_level, limit_source
- `limit_edited_by_user` is 0 throughout.
- Mutation 1 (copy): `rebuildTable` maps `runs.diver_name` to NULL. The rebuild test fails at `expectEveryHashMatches` with 2 mismatches. So the hash check does work on the rebuilt table for a field that holds a value.
- Mutation 2 (copy): `rebuildTable` maps `notes`, `location` and `buddy` to NULL. All 8 migration tests pass. Only `runs` is rebuilt in that test, so the `text_value` mapping I added had no effect; I make no claim for it.
- Why it matters: the per-version test, the one the gate names, checks only the hash ("the columns may differ between versions"). A version 2 that loses a text, a timer or a limit of a closed run would pass it.
- Correction: give the closed runs of the migration fixture a value in every hashed field: notes, location, buddy, a timer and its time held, a text value, and a warning with a full limit with `editedByUser` true. Assert in the test that no hashed column is NULL in every closed row.

**M4. database.md and decision 20 justify leaving the row ids out, yet the ids of the unit, the definition and the cell are in the form. Nothing says so or why.**
- Where: database.md line 143, the "Left out" table (line 207) and decision 20.
- What it says: line 143 says a migration that "only ... numbered them again" goes unseen, because "the form depends on neither". Line 207 leaves `runs.id` out because "an import that numbered the runs again would otherwise break every hash". Decision 20 says "identifiers may be numbered again by an import".
- Evidence (run): renumbering the unit, the definition or the cell (with every pointer followed) is found in both runs. Renumbering `runs.id`, `answers.id` or `answer_values.id` is not.
- How I judge it: hashing those three ids holds. The triggers refuse a new key for those rows, and the plan's M11 replaces the whole file, so the ids are kept. But the written reason contradicts the design, and form version 1 is pinned forever.
- Correction: state in database.md (Fields and decision 20) that `run.unitId`, `run.definitionId` and `value.cellId` are row identifiers, kept by the triggers ("a new key" refused), and that renumbering them is reported as a change. Reword line 143 so it applies to the rows of the run tables only.

### Should be corrected, can come later

**S1. The guidance for the first real schema change does not say where the stored hashes of the version N-1 file come from.**
- Where: database.md, "Adding a schema version", point 5.
- What is missing: it says to fill a version N-1 file "with a completed and an aborted run (verifier.schemaAt(N - 1) and its raw database)". A run written in raw SQL needs a stored hash, and nothing forbids computing it with the version N reader. That would make the check circular.
- Correction, before version 2 (cheapest now, while version 1 is current): commit a golden version 1 file written by today's layer, with every field filled (see M3), whose hashes were stored by the version 1 code. Point 5 should say that these hashes are never recomputed.
- Point 5 should also say that the form holds the version 1 words (statuses, states, origins), so a version 2 that renames a stored word maps it back to the version 1 word in `_hashedRun`.

**S2. `runs.unit_hardware_options_json` is hashed as a parsed list, so some changes of the stored text pass.**
- Where: drift_local_database.dart line 768; run_hash.dart line 415.
- Evidence (run): changing the stored text by whitespace (`[ "invented-option" ]`) or by a JSON escape (`i...`) is not found. A duplicate or a removed key is found. Behind the triggers, the stored text can also break the trigger's own rule ("sorted, each once") and still match.
- Why: the two other frozen copies are hashed as "the exact text stored", and this column is not in "Left out".
- How I judge it: parsing serves a version 2 that moves the options elsewhere, so the reason holds. It is just not written.
- Correction: state the reason in database.md (Fields table, or "What it detects"), or hash the exact text like the other two copies. Either can be done in part b.

**S3. `completeRun` fails at once when another connection holds the write lock.**
- Evidence (run, test/review_race_test.dart): a second connection holds `BEGIN IMMEDIATE` for 300 ms, and `completeRun` gives `DatabaseFailureException: database is locked`. The run stays in progress and nothing wrong is written.
- No busy timeout is set. The application uses one connection, so this matters only if part b opens a second one; set `busy_timeout` there if it does.

### Remarks
- **Detection table (run).** Each change was made from a raw connection, triggers dropped and foreign keys off, on a completed run (C) and an aborted run (A). Both runs held answers, a cell value, a battery value, texts, a timer and two warnings with limits.
  - **Found:** every change listed below unless it is under "Not found" or "Not run".
    - run texts: diver name, notes, location and buddy each set to empty, given a trailing space or changed in case
    - notes or location going from NULL to empty
    - é (NFC) turned into e + U+0301 (NFD)
    - abort reason going from NULL to empty, or changed in case
    - time set to NULL
    - started_at and last_changed_at moved by 1 ms
    - definition_json and cell_types_json changed by whitespace or by key order
    - status changed
    - the hashes of the two runs swapped
    - the hash written in capitals
    - an answer added or deleted (its values left pointing to nothing)
    - two step keys swapped
    - states swapped
    - timer moved by 1 ms
    - held_ms set to NULL
    - a value added or deleted
    - 9.50 turned into 9.5, 3.4 turned into 3.40
    - a text going from NULL to empty, from a value to NULL, or given a trailing space
    - two numbers or two texts swapped between values
    - a value moved to another answer
    - the cell position, the case of the cell type key, a trailing space on the battery name
    - a warning added (a duplicate) or deleted
    - a warning moved to another value
    - two warnings swapping their values or their levels
    - a limit of 7.25 turned into 7.250
    - limit_unit set to empty
    - a warning's answer_id set to NULL, or pointed at a value that does not exist
    - a warning moved from C to A (both runs found)
    - a NUL inside a text
  - **Not found, by design:** renumbering the run, the answers or the values with their pointers; a closed run deleted whole (the count falls from 2 to 1, as documented); S2's whitespace and escape changes.
  - **Not found, correctly (the legitimate corrections of M4):** the unit's name, number of cells and options; the cell's dates, position and type; renaming the cell type; editing the levels; the definition's body and altered mark; the model's name.
  - **Not run:** moving a row from a run in progress (my fixture had none).
- **The encoding is unambiguous.**
  - Proved by running (test/review_texts_test.dart): `canonicalJson` gives 18 different encodings for my 18 samples, including `['a,b']` against `['a','b']`, `'1'` against `1`, `null` against `'null'`, `[]` against `'[]'` and `['x']` against `'x'`. Each sample also round-trips through `jsonDecode`.
  - Read only: the form is built from the written list over `HashedRun`, not from the columns; the lists have a fixed number of entries; rows are sorted by their bytes; the unique index of `answer_values` makes the subject pointer of a warning unique.
- **The moment of the hash is safe.**
  - Proved by running: a `saveValue` started without awaiting before `completeRun` is included, and the hash matches. A `saveRunText` called after `completeRun` is refused with ClosedRunException, and the hash matches.
  - The `CHECK`s on `runs` (lines 183-184 of schema.drift) refuse a closed run without a hash and a run in progress with one.
  - A write from another connection between the read and the update would hit SQLite's snapshot conflict rather than be hashed wrongly. That is read, not run.
  - `verifyRunHash` on a run in progress, or on a run that does not exist, throws StateError. That is tested and documented.
- **The CHK-37 names.** The quote is exact (REQUIREMENTS.md line 173: "An aborted checklist is kept in the history and is immutable like a completed one."). The tests of run_hash_storage_test prove that a change made behind the triggers is detected, which supports the sentence. The test in run_hash_test.dart, on the pure function, proves only that the hash is sensitive, not that a record is immutable. It counts towards the gate all the same. I recommend dropping CHK-37 from its title.
- **The author's claims I checked hold:** the 45 fields match the table of database.md; the pinned bytes and hash; `crypto` made a direct dependency; check.sh passes.

## 4. Requirements without a test, and gaps of the trace
- M2: PLAT-07 and DATA-04 are not proven. Both are part b.
- CHK-37 is proven by immutability_test.dart; the hash tests add detection (see M2 and M3 for their holes).
- Trace gap G10 (is an aborted record immutable) is answered by REQUIREMENTS.md line 173.
- No other open gap of section 4 touches the hash.

## 5. What I did not review
- The frozen copies and the new triggers (frozen_copies_test.dart, what_a_run_points_to_test.dart): another reviewer has that lens.
- lib/data/format, the generator, the content sheets.
- The rest of plan.md beyond what the brief quotes.
- The fault-injection scripts of the author.

## 6. Questions for Arnaud
none
