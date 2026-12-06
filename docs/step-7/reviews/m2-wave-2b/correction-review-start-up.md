## Review of the correction round, M2 second wave part b: start-up, file check, repository, home screen and texts

**Verdict: merge.** Every finding in my lens that went to the correction round is closed, and nothing blocks. Before the gate of M2, add two tests and fix one wrong claim in the docs (findings A, B and C below).

| Finding (review, label) | Result | Evidence |
|---|---|---|
| start-up 1: draft notice unless the model, cell types and app texts files are all sealed | closed | A probe of all 8 combinations: only "all three sealed" shows no notice. With the rule cut to the model file only (fault F4), the repository and widget tests fail. With the notice removed (F5), all draft-notice tests fail. |
| start-up 2 and database S4: our identifier, and the kept schema fingerprint | closed for a file that has no pending `-wal`; see finding A | Every attack is refused through `DatabaseApplicationData`, in WAL and DELETE modes, with the bytes unchanged. Turning off the identifier check (F1), the fingerprint check (F2) or the identifier write (G5) each fails tests. The application's own file still opens after use and after tools (details below). |
| start-up 3: a locked file or a folder that cannot be written | closed | All three cases give `DatabaseFailureException` with the bytes unchanged, and a new start opens once the lock or the folder is released. The log holds `stage=database`, `problem` only for refusals, and no SQL, no "locked" and no typed text. Faults F3 and G4 fail tests. |
| start-up 5: widget test on the real shipped content | closed; weaker point in D | It uses the real `assets/checklists` files and a real temporary database, at 200% text in the four themes. It fails when the notice vanishes (F5), when a title shows "? (Q2)" (F7) and when a title shows "null" (F8). |
| start-up 6: English notice pinned to TX8 | closed | Changing TX8 in a copy of the asset (F9) or the English ARB text (F10) fails the test. |
| start-up R4: French typography; review note on DE, ES, PL | closed | Faults G1, G2 and G3 fail `translation_drafts_test`. The generated French file keeps the straight apostrophes. French needs no note because Arnaud validates it (plan, line 157). |
| start-up R8: comment in `app_test` | closed | The comment is now true. The new "no .sqlite file" check cannot fail, since no database opens under `flutter test`; the comment says so. |

### What I reviewed
- **Commit:** faa7d78 (branch worktree-wf_de724a02-3f9-1), diff 634a204..faa7d78 read in my lens.
- **Checkout:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m2w2bc-start.
- **Scratch:** /tmp/claude-1000/rc-m2w2b-start. Probes are in `copy/test/probe/`; the fault driver is `faults.py`, with output in `faults.log` and `faults2.log`.

### Checks
- **`tools/check.sh`** in the review checkout: exit 0.
  - Last lines: `00:29 +3: All tests passed!` / `PASS`.
  - `test report: 57 suites, 1 skipped test(s), 1 allowed`; `coverage: 5188 of 5238 lines = 99.05%`.
  - Durable saving on Linux: SQLite 3.54.1, 52 saves, median 7.75 ms, slowest 10.18 ms, closing 21.95 ms.
  - Log: /tmp/claude-1000/rc-m2w2b-start/check.log.
- **`git status --short`** in the review checkout: empty before `check.sh`, after it, and after all probes.
- **`python3 -I tools/gate.py M2`:** "M2: 16 requirements, 1 not proven" (PLAT-07, outside my lens).
- **The database of this machine** (/home/arnaud/.local/share/io.github.arnauddupuis.universalccrchecklist): identical before anything, after `check.sh` and after all probes.
  - Listing with times, plus md5: `logs/app.log` 0e7cd63a…, `shared_preferences.json` 99914b93…. There is no database file in it.
  - ~/.local/share/flutter_tester does not exist, and nothing of the application is under ~/.cache.
  - No new folder was left in /tmp.
- **Not run (device):** `integration_test/durable_saving_test.dart` on Android, for the device-tester. The three points from the first review are unchanged.

### File check, through the start-up code
- **Refused, bytes unchanged, in WAL and DELETE modes:**
  - another application's file at version 1 without our identifier: `notThisApplication`;
  - the same file with our identifier: `schemaNotKept`;
  - our schema with one change made by a tool: `schemaNotKept` in each case. The changes were: a table dropped, a trigger dropped, an index (`answer_values_of_a_cell`) dropped, one character changed in a trigger, an extra table added.
- **A file made by 634a204:** simulated with `application_id=0` on the current schema. That is enough, because the identifier check runs first.
  - It is refused as `notThisApplication`, with the bytes unchanged.
  - That is right: schema version 1 changed after 634a204 (D30), and the main branch never created such a file.
- **Accepted:**
  - an empty file: created as usual;
  - a creation stopped half way (a `-wal` holding only uncommitted frames): created again.
- **The application's own file:**
  - Used first: runs started through `RunStarter`, completed and aborted, 3 levels edited, rows retired by a start with another set of files, then the original set again.
  - Then, one tool after another, each followed by a new start: `ANALYZE` (adds `sqlite_stat1`), `PRAGMA optimize`, `VACUUM`, `REINDEX`, `journal_mode=DELETE`, `wal_checkpoint(TRUNCATE)`, `integrity_check`, `page_size=8192; VACUUM`, `auto_vacuum=FULL; VACUUM`.
  - Every start opened. The fingerprint leaves out the objects whose names start with `sqlite_`, and VACUUM keeps the SQL text.
- **Disclaimer:** with the database slow (30 s) and with it refused, the first frame is the disclaimer only. The failure view is not built before "Accept"; after "Accept" comes the loading text, then the failure screen or the home screen.

### "Nothing was deleted." in the five languages
- **Back to English:**
  - DE: "The application could not open its data. Nothing was deleted."
  - ES: "… Nothing has been deleted."
  - FR and PL: equal to the English.
  - None is weaker or different in meaning.
- **Paths to the failure screen:** the folders cannot be found, a shipped file is refused, the file is refused, the database fails, the seeding fails (rolled back), the lists cannot be read, or any other error (`home_view_model.dart:55`).
- **Result:** none of these paths loses the diver's data. Two caveats are findings A and C.

### Blocks the merge
None.

### Does not block the merge

**A. A refused file with an unreplayed `-wal` is rewritten, and its `-wal` and `-shm` are removed.** Before the gate of M2.
- **Proved:** in probes `ours_drop_table_with_live_wal` and `other_app_with_live_wal`, the file is refused correctly. But when drift closes the connection, SQLite checkpoints the WAL into the main file and deletes the `-wal` and `-shm`.
- **Nothing is lost:** the hashes after are those of the same files closed cleanly (`ca2d8a1a93b6`, `8d7339b841cb`).
- **What is false:** "It reads, and writes nothing" and "left exactly as it was" in `checkTheFile` (`lib/data/db/open_local_database.dart`), and "byte for byte … nothing beside it" in `docs/step-7/database.md`.
- **Not new:** the way the connection is opened did not change in this round.
- **Correction:** run `checkTheFile` on a separate read-only connection (`OpenMode.readOnly`) before drift opens the file, and handle a file that does not exist yet. A Python probe showed that a read-only connection leaves the main file and the `-wal` untouched; only the `-shm` changes. Add a test with a live `-wal`. If this is not done, correct the sentences.

**B. No test guards the application's own file after ANALYZE or VACUUM.** Before the gate of M2.
- **Proved:** fault F6 narrows the filter to `name NOT LIKE 'sqlite_autoindex%' AND name <> 'sqlite_sequence'`. With it, 222 tests of `test/data/db`, `test/startup` and `migration_test` all pass, yet that filter would refuse a file that has `sqlite_stat1` and lock the diver out.
- **Correction:** add a test: create the file, run `ANALYZE`, `PRAGMA optimize` and `VACUUM` with a raw connection, and expect the next opening to be accepted. My probe loop can be reused.

**C. "Nothing was deleted." on the path "the lists could not be read after seeding".** Destination: the sheet of the application's texts, with R5.
- The seeding commits deletions of shipped cell counts and hardware options that no unit uses (`lib/data/db/drift_local_database.dart:1360-1396`) before the catalogue is read.
- The diver's data is untouched, but the sentence is not literally true there.
- **Correction:** the ARB description, or Arnaud's text, should say what was not deleted (the diver's units and records). No test pins the failure text (fault F11 passed every test); that is acceptable while the text is a draft.

**D. The real-content test asserts at least one notice, not one per draft model.** Before a second shipped model (MC or M4).
- The title of the test says "under every model", but the test only checks that the notice text appears at least once.
- Only `sidewinder.json` ships today, so it holds for now.
- **Correction:** expect one notice for each model in `drafts`.

**E. Nothing to do.**
- A writer already in progress in WAL mode gives a failure at the seeding stage, and the next start opens. On Android only our own process opens the file.
- A file made by 634a204 is logged as `notThisApplication`. That is the right refusal; it only exists on a machine that ran that branch.

### The author's decisions
- **3, identifier 0x43435263 ("CCRc"):** sound. The schema fingerprint covers a foreign file that happens to carry it (probe `other_app_v1_ourid`).
- **4, fingerprint held in the code:** sound.
  - It depends on `canonicalJson` of `run_hash.dart` and on the SQL that drift_dev emits. Two tests guard both: kept fingerprint equal to a newly created file, and to the kept file.
  - The rule to keep two fingerprints after an `ALTER TABLE` migration is written in `database.md`.
- **8, "Nothing was deleted.":** sound. Dropping "or changed" was right; see A and C for the remaining exceptions.
- **1, 2, 5, 6, 7:** outside my lens.

### Requirements without a test; gaps of the trace
- **M2:** PLAT-07 is not proven (`gate.py`), outside my lens.
- **New tests in my lens:** they name no requirement number. `draft_notice_test` quotes the sentence of REQUIREMENTS.md line 32 ("On a unit that I have not validated yet, the application shows a visible notice…"), which is PLAT-21. PLAT-21 belongs to M4, and naming it is R7, kept for M4.
- **Requirements trace, section 4:** G14 (the disclaimer) and G38 (translations) are the only gaps near my lens, and both are answered in the plan (plan line 385 for A29). No open gap.

### What I did not review
- The schema, hash, kept file, seeding, frozen copies, `RunStarter` and the author's decisions 1, 2, 5, 6 and 7: the other reviewer's lens.
- `durable_saving_test` on Android (not run: device). I read it on Linux:
  - still the four facts;
  - the timings are printed and no time is asserted (only a 10-minute timeout);
  - `RunStarter` and `decodeFrozenRun` were added;
  - no new code that holds only on Linux.

### Questions for Arnaud
None.
