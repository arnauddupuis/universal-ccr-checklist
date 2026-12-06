## Review of the M2 part b correction round: database layer, schema, hash, kept file, seeding and frozen copies (commit faa7d78)

**Reviewed:** commit faa7d78 on branch worktree-wf_de724a02-3f9-1, the diff 634a204..faa7d78 (commits 0af4a45 and faa7d78), read within my lens. I also read `lib/data/db/schema.drift` whole.
- **Checkout:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m2w2bc-db
- **Scratch folder:** /tmp/claude-1000/rc-m2w2b-db. It holds `proj/` and `mut/` (copies of the checkout), `sql/` (build3.py, closed3.sql, attack3.py, out3.txt), the fault drivers (`mutate.py`, `dfaults.py`, `sfaults.py`), `mutlogs/`, and the probes in `proj/test/probe/` (s1_probe_test.dart, empty_test.dart, timing_test.dart) and `proj/test/data/db/rc_probe2_test.dart`.

### Checks
- **`tools/check.sh`**, run once in the review checkout: exit 0. Last lines: "test report: 57 suites, 1 skipped test(s), 1 allowed", "coverage: 5188 of 5238 lines = 99.05%", "durable saving: 52 saves … median 7.80 ms, slowest 9.35 ms", "00:30 +3: All tests passed!", "PASS". Log: /tmp/claude-1000/rc-m2w2b-db/check.log.
- **`git status --short`, review checkout:** empty before the check, after it, and at the end.
- **`git status --short`, main checkout:** the five lines of the start, plus `?? tools/workflows/m2-data-layer-wave-2b-correction-review.js`, which I did not write.
- **`python3 -I tools/gate.py M2`:** "16 requirements, 1 not proven" (PLAT-07, outside my lens).
- **Not run:**
  - the device part of the gate (`integration_test/durable_saving_test.dart` on a device): for the device-tester;
  - start-up review S4, the check of the file: the other reviewer's lens. I checked only the identifier in the kept file and that the fingerprint test passes.
- **Temporary folders:** the tests delete theirs; none was left in /tmp.

### Table
| Finding (review, label) | Status | Evidence |
|---|---|---|
| database M1: the kept file holds every word | closed | Read with python3 sqlite3: every word is in a closed run (list below). Each 0/1 field holds both values. The hashed fields are not defaults (hardware options `["invented-option"]`, both copies non-empty). Written again in a copy: the same bytes; a second write is refused. 21 faults, each misreading one word or field in `_hashedRun`, each fail the CHK-37 kept-file test |
| database S1: no cache of prepared statements | closed | The first reviewer's persistence probe on faa7d78: 3 writes after another writer, then a sound read, then a write, all ok. The author's test of the 8 cases is the P6 probe reordered (it opens the layer first). With the cache turned back on, all 8 fail with "database is locked" |
| database S2 with seeding S1: a run starts only with copies that decode | closed, with a new defect (B1 below) | The review's five cases are refused at the edit or decode. Faults f1 to f5 are each caught. Only `run_starter.dart` calls `startRun` in lib/. A failed check rolls back: no run is kept. But `editLevel` accepts a negative number, and every run start then fails (B1). Applying an edit across a change of quantity or cell type: B2 |
| database S3 with seeding S2: retired rows | closed | SQL attacks in 4 modes: a run on a retired list, and a unit added to or moved to a retired model, are refused. A run in progress on a list retired meanwhile can still be completed, aborted, cancelled and answered. Renaming a unit of a retired model and shipping a model again both pass. Faults g1 and f8 are caught |
| database S4 (my part only) | closed for my lens | The kept file carries application_id 1128485475 (0x43435263). The fingerprint test passes |
| database S5: a warning can hold a tolerance | closed | Pinned hash `e61d01df…f914` = Python hashlib SHA-256 of the pinned bytes: True. The table of database.md equals `runHashFieldsV1` (50 fields, same order). Faults caught: g5 (CHECK removed), f9 (scale left out of the hash), and distance or scale misread at the reader |
| database S6 and D31: the reader chosen by format version | closed | `decodeFrozenRun` reads `formatVersion` from the three copies; another version is `unknownFormatVersion`. Fault f6 is caught. database.md and seeding.md hold the paragraph |
| database R1: no empty names or units | closed | SQL attacks: an empty name, unit, diver name, location, buddy, limit key or source is refused; NULL is accepted for each. Through the layer: `ConstraintViolationException(check)`. Fault g4 is caught |
| database R3: cell types protected, no cascade on the levels | closed | Delete, new id, REPLACE, INSERT OR REPLACE, UPDATE OR REPLACE and upsert on a pointed type: refused in 4 modes. Deleting a type with an edited level: refused by the foreign key when foreign keys are on; when off, the level stays. Faults g2 and g3 are caught |
| seeding S3: the levels that apply now | closed | `currentLevels()` leaves the retired rows out; seeding.md has "Which read judges a value". Fault f7 is caught |
| seeding R1, R2, R4 | closed | The deciding test now also removes the list, removes the model and changes the worksheet definition. seeding.md holds both lines (read) |
| new | new defect | B1, B2, B3 and the remarks below |

**Where each word of version 1 stands (closed runs of the kept file):**
- answer states: passed, failed, skipped and not_answered, in runs 1 to 4;
- warning levels: info, warning and critical, in each closed run;
- sides: low and high;
- a tolerance warning in runs 1 to 4;
- run origins: typed in runs 1 and 2, scanned in run 3, app in run 4;
- definition origins: created in runs 1 and 2, imported in run 3, shipped in run 4;
- cell kinds: galvanic in runs 1 to 4, solidState in run 3;
- statuses: completed in runs 1 and 3, aborted in runs 2 and 4.

**SQL attacks, final schema, four modes:** 162 statements per mode. No row of a completed or aborted run changed in any mode. The six results that differed from my labels were all labelling errors of my adaptation, not defects:
- Run 3 `definition_key` and `app_texts_json` refused: correct, as in the first review.
- Deleting an unpointed cell and then its type: legitimate.
- `technology=NULL` on a pointed type passes: the schema leaves it open on purpose, and the values keep their own copy.
- The two "pointed changed" results come from the cancel statements that executescript ran before the insert was refused.

**What a later milestone needs, all accepted:**
- M4: change a cell's type, position and dates; rename a unit and change its number of cells; drop its hardware options; edit a level (bound, then tolerance, then another unit and quantity).
- A new application version: a new definition version, a new model with a NULL name, retiring and shipping again, a new level.

**Cost of the cache off (S1), 1000 saves of a value on this machine, three rounds:**
- cache off: 1210, 970, 774 ms;
- cache on: 1041, 760, 621 ms.

### Blocks the merge
None. Nothing I found needs a schema change. The kept file covers every word, both values of each 0/1 field and the tolerance, and it writes back byte-identical.

### Does not block the merge

**B1. `editLevel` accepts edits that the format cannot encode, and every run start then fails.** Destination: before the gate of M2 (it is the rest of S2).
- **Proven:**
  - `editLevel(LV1, bound "-5" mV)` is accepted, then `RunStarter.start` throws `Invalid argument (number): not a decimal of the format: no sign …`;
  - the same with a tolerance distance of "-1".
- **Scope, read in the code:** `frozenCopiesOf` encodes the whole shared cell types file before it looks at any list, so one bad edit refuses every run, on every model.
- **Wrong error type:** the error is a raw `ArgumentError` from the encoder, not the `FrozenCopiesException` that `frozenCopiesOf` and `RunStarter` document.
- **Where:** lib/data/db/drift_local_database.dart, `editLevel` (around lines 360 to 402), and lib/data/seeding/frozen_copies.dart, `frozenCopiesOf`.
- **Correction:**
  - `editLevel` refuses any limit that the format does not accept (a sign, a scale or length beyond the format), for example by encoding the edited level as the format does before writing;
  - `frozenCopiesOf` catches encoder errors as `FrozenCopiesException`;
  - a test of both cases.

**B2. An edit follows its level to another quantity with the same unit, to another cell type, and to `all`.** Destination: before the gate of M2, or at the latest before M4 (the first screen that edits a level).
- **Proven** (probe A in s1_probe_test.dart): LV1 is edited as a low bound in mV in air, then shipped as `millivoltsInOxygen`, then for CT2, then for `all`. Each time the run freezes the user's limit, marked `user`, for the new place.
- **The place of the edit is lost:** the seeding writes the new place over the edited row (drift_local_database.dart, around lines 1553 to 1571). So the row no longer says which quantity the edit was made for.
- **What this weakens:** `editApplies` (frozen_copies.dart, around line 101) checks only that the edit's unit belongs to the shipped quantity. The brief asked that an edit apply "only while it is valid for the level as shipped" when "the shipped quantity or form … changes".
- **Correction (no schema change):** the seeding leaves the place (applies_to, cell type, quantity) of an edited row as the edit was made. `editApplies` also requires that place to equal the shipped one. seeding.md says so, and run_starter_test adds the cases mV-in-air to mV-in-oxygen and CT1 to CT2. No edit exists yet on any device, since no screen calls `editLevel`.

**B3. Two tests name CHK-37 without proving "the database refuses the change" (gates.md line 44).** Destination: before the gate of M2.
- **retired_rows_test.dart:115:** it proves that a run in progress can still be closed or cancelled. Remove the requirement number, or assert that the aborted run then refuses a change.
- **applied_limit_and_names_test.dart:36:** it proves only that the hash detects a change made behind the triggers. Add, before the trigger is dropped, that an update of the tolerance of the aborted run is refused.

**R-a. Empty optional texts.** Destination: M5.
- A screen that clears the diver name, location or buddy gets `ConstraintViolationException(check)` (probe empty_test.dart). NULL is accepted.
- The `saveRunText` and `NewRun` documentation does not say so.
- Correction: say it in the interface documentation, or have the layer store '' as NULL for those three fields.

**R-b. The source test of `startRun` callers is easy to bypass.** Destination: nothing now; M5 if it matters.
- The test matches `\.startRun\s*\(`, so a tear-off (`final f = db.startRun;`) escapes it.

**R-c. The kept file holds few non-run shapes.** Destination: a sentence in database.md, "Adding a schema version".
- It has one level only, bound and not edited. It has no tolerance, part or undecided level, no `all` or `undecided` scope, no retired row, no NULL name, kind or technology, and no reminder.
- A version-2 migration of `cell_type_levels` and of the catalogue tables must therefore build those rows with raw SQL on `schemaAt(1)`. That is safe there, since no hash is involved.

### Decisions taken alone by the author
1. **No empty text in more columns** (diver name, location, buddy, limit key and source): sound for the schema. See R-a for the layer.
2. **The cell type's `type_key` and technology stay open:** sound. Values keep their own copies; the SQL attacks confirm a change of the technology of a pointed type leaves past values as they were.
3. **Application identifier 0x43435263:** sound as far as the kept file goes (it carries the value).
4. **The kept schema as a fingerprint in the code:** sound. The test holds it equal to a new file and to the kept file. The note on ALTER TABLE SQL text is in database.md.
5. **An edit applies while its unit belongs to the shipped quantity:** to change (B2). Use the place of the edit, not only its unit.
6. **`startRun` without a check stays for the layer's tests:** acceptable (R-b).
7. **The row check runs inside the transaction and rolls back:** sound. Fault f1 is caught, and no run is kept after a refusal.

### Requirements and the trace
- PLAT-07 is not proven (gate.py); it is outside my lens.
- CHK-37 is proven by the kept-file and seeding tests; B3 lists the weak tags.

### What I did not review
- REQUIREMENTS.md whole, the plan sections, requirements-coverage.md beyond the CHK rows, and section 4 of the requirements trace.
- The start-up, the check of the file (S4 beyond the identifier and the fingerprint test), the home screen, the l10n texts and the draft notice: the other reviewer's lens.
- The cost of S1 on a device.

**Verdict:** merge. Before the gate of M2, correct B1 (`editLevel` refuses what the format cannot encode, and `frozenCopiesOf` throws only `FrozenCopiesException`), B2 (an edit applies only at the place it was made for) and B3 (the CHK-37 tags).

### Questions for Arnaud
none
