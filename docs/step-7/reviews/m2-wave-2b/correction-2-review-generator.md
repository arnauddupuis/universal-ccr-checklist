## Review of the second small correction round, generator branch (822c74b)

**Verdict: merge.** Every point of the brief is closed, and I found no new defect that blocks.

**What I reviewed**
- Commit 822c74b on branch worktree-wf_de724a02-3f9-2, in the detached checkout /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m2w2bd-gen.
- I read the whole diff a8208a4..822c74b: 4 files, +225 and -37.
- Probes, faulty copies and logs are in /tmp/claude-1000/rd-m2w2b-gen. `repo/` there is a copy of the checkout without its build folders, and `probes/` holds my scripts.

### Checks
- **`git status --short` of the checkout:** empty before `tools/check.sh`, after it, after `mutation.py`, and at the end. HEAD is still 822c74b.
- **`tools/check.sh` (run once, first):** exit 0. Last lines: `00:20 +959 ~1: All tests passed!`, `coverage: 4308 of 4322 lines = 99.68% (minimum 85%)`, `00:03 +2: All tests passed!`, `PASS`.
- **Python step, in my copy:** `Ran 385 tests … OK`. The real-sheet test reads app-texts 19 lines, cell-types 14, sidewinder 80.
- **`TMPDIR=… python3 -I tools/content/mutation.py > log 2>&1; echo exit=$?`:** `200 places, 200 caught by a test, 0 not caught`, `exit=0`. That exit code is the script's own, not a pipe's.
- **`python3 -I tools/gate.py M2`:** exit 1, `M2 PLAT-07: NOT PROVEN`, `M2: 16 requirements, 1 not proven`. PLAT-07 belongs to the seeding branch, as in the last review.
- **Device:** this part needs none.

### The points

| Point | Status | Evidence |
|---|---|---|
| 1a. The three real sheets still generate, byte for byte the files of main | Closed | I generated them with the `generate.py` and `sheet.py` of d012ff8 (`git show`, in my folder). `cmp` against the files check.sh wrote from 822c74b: same app-texts 1ffa7f86, cell-types adfb4e9b, sidewinder d5442bfd. `git diff d012ff8 822c74b -- docs/content` is empty. |
| 1b. A legitimate line refused by the new scan | Closed: no false refusal found | See "Point 1b" below. |
| 1c. A file with a zero-in-front identifier that the decoder would refuse | Closed: no hole found | `probes/c.py` rewrites every identifier token with a zero in front, in two ways: one occurrence at a time, and one identifier everywhere across the sheets. It does this in the 4 fixtures and in the 3 real sheets, and does not reuse the author's `sheet.outside` helper. Results: fixtures 36 + 101 zero refusals, 0 files written with different bytes; real sheets 57 + 216 zero refusals, 7 written with different bytes. Those 7 differ only in quoted `en` text: "O2 cylinder" became "O02 cylinder", which is text, not an identifier. The 8 rename cases that `sheet.py` stopped (an `S1.1` item address, `O2` inside a REQ quote) I reran outside quotes and item addresses: all refused for the zero, except `O02` in a free `Question` line of cell-types, which is written, rightly. The Dart decoder was not run, since no written file differs in an identifier. |
| 1c. A test of the repository fails when the fault comes back | Closed | 11 faults in copies of the scan (`zfaults/results.txt`), each failing the two new tests. They remove: the call itself; the placeholder check; the headings; the identifiers of values and options; the Hardware sub-lines; the Origin and Quote sub-lines; the scan of the `NOT_IDENT_KEYS` lines; the two-letter codes; Q; M; and the scan of ordinary lines beyond their markers. |
| 1d. A bare zero ("R0") | Closed. `sheet.py check` refuses every form I tried, so the generator's own refusal of a bare zero is never reached. | Blocks renamed to R0, V0, Q0, LV0 and TX0: check 7 ("not every number from 1 to N"). References `? (Q0)`, `Questions: Q0`, `Hardware: O0`, `ANSWER R0 <date>`: refused as naming nothing. `About: LV0` was not run: my edit did not match the fixture. |
| 2. The real-sheet test compares what a level judges, the kind of a cell type and the role of a default | Closed | See "Point 2" below. |
| 3. `mutation.py` | Done | 200 / 200 caught, exit 0, the checkout unchanged. |

**Point 1b: what `zero_identifiers()` scans and how.**
- It uses one pattern of its own, `ZERO_IDENT`: a code, then `0`, then digits, not preceded by a letter or digit. The codes come from `sheet.CODES`, longest first.
- It also has its own list of keys, `NOT_IDENT_KEYS`.
- It takes from `sheet.py`: `is_free`, `outside`, `QM_ANY`, `ADDRESS` and `ORIGIN`.
- What it scans:
  - the headings of blocks;
  - the identifier of each line;
  - each value that is not free, with its quoted text removed;
  - for the keys of `NOT_IDENT_KEYS`, only the `? (Qn)` markers and a whole-address Quote block (`Mn`);
  - the Hardware sub-lines;
  - the `ANSWER <id>`, `ANSWER Q`, `MANUAL` and `PRINTED Mn` groups of the Origin and Quote sub-lines.
- Every key it scans has a strict grammar in `sheet.py`. I read `grammar()` to its end: the only keys without a pattern are the free ones and History, which the scan does not read in full. Inside those grammars, a code followed by `0` can only be an identifier.
- Probes that reached the scan with `sheet.py` accepting the sheet, all accepted: `0.5` in a Limit; `007, 11` and `007` in the cells lines; a History line with a date and an unquoted `R01 M01`; `Page: PDF page 04, R01`; a Version on another line; the 7 quoted `O02` texts; `O02` in a free Question line.
- Probes that `sheet.py` refused for another reason before the generator ran (the scan alone finds no zero in them): `R01`, `S0.3` and `(V07)` inside a quoted text; a printed limit `"(V07)"`; a quoted Revision `R01`; Last numbers `V09 M00`; `ANSWER P030`, `A026 b` and `SAMPLE "R01"`. A duration `05` and a Version `01` are refused by the grammar of their line.
- `Last numbers` and the item of a source (`S1.7`) are left out on purpose.

**Point 2: the real-sheet test.**
- **The faults of the author's report:** I reran faults2 f00 to f06 in copies of the generator: the quantity of LV1 and of LV3, the cell type of LV1 changed and of LV3 written for all, `defaultFor` changed or dropped, and the kind of CT1. All 7 fail `test_every_number_and_word…`; 6 also fail the new self-test.
  - faults2 f07 (the `printed` words of V14) still passes. That field is outside the comparison by design (`NOT_COMPARED`), as at a8208a4: it is not a miss of this round.
- **The 79 faults of the last review** (faults/ f00 to f76 and faults3 f00 to f01): all 79 caught, and each fails `test_every_number_and_word…` itself. Three, f00, f13 and f14, change `limit()` or the global `WORDS` and so leave no marker that they were applied, as at a8208a4.
- **Independence:** the test imports only the standard library. It uses `gen` only through `gen.generate`. It never touches `sheet`.
- **Word tables:** `QUANTITIES`, `CELL_KINDS` and `ROLES` match checklist-format.md lines 700, 697 and 664. The test writes no number of a sheet.
- **The 19 Shown lines of the texts sheet:** they are counted, not compared, and that is right.
  - checklist-format.md says so twice: line 721, "`Shown` | not carried", and line 732, item 7: "`Shown` of an application text".
  - I changed one Shown line of a copy of app-texts.md: the generated file is byte for byte the same.
- **Fail-closed checks, rerun:**
  - A Shown line in a CT block or in a GR block now stops the test with "does not know".
  - An unknown word in Quantity, Default for or the Kind of a cell type stops it with "cannot read".
  - `- Limit:x`, with no space after the colon, still passes the reader silently; `sheet.py` refuses that line.

### Findings not closed or new
1. **D29 departure. Does not block the merge.**
   - D29 says: "the patterns that read a line of a sheet live in `tools/content/sheet.py` only". The new scan reads every scanned value with `ZERO_IDENT` and `NOT_IDENT_KEYS`, both defined in `generate.py`, at lines 64 to 74.
   - No false refusal follows from it today: the grammars are strict, and the probes above found none.
   - Where it should go: with the item already kept for later, check 4 of `sheet.py` refusing an identifier with a zero in front. Then this scan and its patterns leave `generate.py`.
2. **A misleading example. Does not block the merge.**
   - checklist-format.md, line 226 of the new text, gives `R0` as an example of what the generator refuses. `sheet.py check` already refuses every bare-zero form I tried, so that refusal is never reached.
   - Correction: give `Q01` and `LV04` only, or add "(already refused by `sheet.py check`)". This can go in the same later change as finding 1.

**Nothing else.**
- The test that pinned "Q01 is written" was replaced, as the brief asked.
- The order and the repeats of questions are still pinned. With a fault that keeps repeats, `test_questions_named_twice` and `test_1_the_order_of_questions…` fail.
- No other test was removed or weakened. No domain value was added to the code or the tests.
- `sheet.py`, `docs/content` and `lib/data/format` are untouched.

### Requirements and gaps of the trace
- None of these tests names a requirement of M2, rightly: gate 1 is a script, and `gate.py` reads only Dart tests.
- PLAT-07 is not proven; it belongs to the seeding branch.
- I did not read section 4 of requirements-trace.md.

### What I did not review
- REQUIREMENTS.md, plan.md, requirements-coverage.md and section 4 of the trace: this round touches only the generator and its tests.
- The seeding branch.
- The Dart decoder on the 7 written variants. Not run: they differ only in quoted text.
- The domain values of the sheets, which are the domain-checker's work.

### Questions for Arnaud
none
