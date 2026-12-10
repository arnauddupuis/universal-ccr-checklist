K12 is finished: all five letters (a) to (e) are done, with tests and comments only. `tools/check.sh` exits 0 on the last commit `c629eea` with a clean tree. No file of `lib/` changed, and no package was built.

## One sentence of the brief that the code proved false
In (b), the brief says that when the save of R35's end fails on the fake, "Run again" is drawn. That is not what happens in `timer_no_press_test.dart`. That test drives the real run screen over a fake repository that keeps no write. A start pressed there is drawn only while the part holds it. When the end write fails, the part drops what it holds and draws what the view gives, which is "not run", so the first button is "Start timer". The first run printed `Expected: ValueKey 'timerRunAgain' / Actual: ValueKey 'timerStart'`.

This is not a defect of `lib/`: with the real database the view holds the start. The test now opens the run with that one row running, exactly as the real repository reads it (the other rows are left as they are). Today's code passes this test without the fault, so I did not have to stop on (b).

## tools/check.sh
- **Before any change** (`54f7ccb`): exit 0. 7754 unit and widget tests (`All tests passed!`), then 10 integration tests on Linux, `PASS`.
- **On `c629eea`**: exit 0. 7768 unit and widget tests (14 more), then the integration tests: `02:02 +10: All tests passed!`, `PASS`.
- `git status --short`: empty.
- `git diff --stat 54f7ccb HEAD -- lib assets android pubspec.yaml pubspec.lock docs/content`: empty.

Worktree `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_3c9ea7c8-db3-1`, branch `worktree-wf_3c9ea7c8-db3-1`, from `54f7ccb` to `c629eea`, 14 commits: 1c69e40, 0251ed2, 195feba, e471588, a0ef9a3, b8d5b47, 2ca376f, 2ef451e, c13e0e7, fedee32, 79e6f72, c21583c, c579b44, c629eea. Every fault below was planted in a copy of the project in my scratch folder, never in the worktree. The copy and the folder are deleted.

## (a) The guard of the version (`1c69e40`)
- **The pattern:** "conversion" and "aversion" (with their plural) are taken out only where they are a word of the name:
  ```dart
  RegExp(r'(?<![A-Za-z])(?:conversions?|aversions?|CONVERSIONS?|AVERSIONS?)'
         r'|Conversions?|Aversions?')
  ```
  A name is flagged when "version" in any case is still there afterwards. The comment of `namesAVersion` states this contract.
- **Both lists of the brief hold under this one pattern**, name by name in the unit test. `unitconversion` is flagged for nothing, and the test says it is the safe side.
- **Fault 1, today's pattern (case ignored):** the unit test fails with `Expected: true, Actual: <false>, dataVersion`. This also confirms the review's claim.
- **Fault 2, the other words taken out anywhere:** it fails with `Expected: true, Actual: <false>, DATAVERSION`.
- A second test now holds both faults for good: it checks exactly which names each wrong pattern gets wrong.
- **Run on `lib/`:** no name read by `lib/ui` outside `lib/ui/about` is newly flagged, so `_notAListVersion` is unchanged. The names of `lib/` that the new pattern now flags are `currentSchemaVersion`, `schemaVersion` and `unknownSchemaVersion` (`lib/data/db`). They are the version of the database schema, not of a list, and no screen reads them.

## (b) The wait after a failed write of the end (`0251ed2`)
- One new test each for R35, R37 and R46. The end save fails through `failures[FakeRunWrite.saveTimer]` (that name is right).
- "Run again" appears at the place of "Stop", drawn as usual. A press within the second writes nothing, asks no alert and changes nothing drawn. After the second, the test starts again.
- **The fault (no button counted at the first place after a failed end):** the test fails. The press within the second wrote a new run: `Actual: ['saveTimer(41, sidewinder.R35, …, 60000000)', 'saveTimer(41, sidewinder.R35, 2026-12-07T18:01:01.000Z, null)']`.

## (c) The comment of "stopped exactly at the end" (`195feba`)
It now says that since D95 (a) this state is reached only by a clock that moves back, never by touches alone. I checked the reasoning in the code: "Keep going" is drawn at the end or later, and the "Stop" that replaces it waits a second.

## (d) The About test (`e471588`, `a0ef9a3`)
- It no longer asserts that the list is a draft. The 8 px gap is measured from the line just above the version, read from the children of the list. That line must be the draft notice only while the list is a draft.
- **The review's fault, the kind line at `top: 6`:** the test still fails, `Expected: <4> Actual: <6.0>`.
- **An extra fault, the version line at `top: 10`:** it fails, `Expected: <8> Actual: <10.0>`, reason `sidewinder.L1 at 1.0, under [<'aboutDraftNotice'>]`.
- **A gap it does not catch:** changing the draft notice's bottom margin from 8 to 12 passes. The notice's box includes its margin; the old test had the same gap.

## (e) What was still open, and where it stands
| Point | Today | Done here |
|---|---|---|
| D62 (g): `stop()` waits for a pass in progress | test exists (`a069c48`) | already done |
| D62 (g): a failed launch of the gate test stops what it started | was open | **done** (`2ef451e`). With the review's fault `no-reports`, the test now fails after 70 s with "waited 0:01:00 for the first pass", instead of hanging until the 900 s limit. The main sequence also never stops a run twice now. |
| D62 (g): on Linux the gate test could not see a reminder that is not set again | was open | **done** (`2ef451e`). The fake is emptied before the start that follows the restart. A scheduler that does not set the reminder again fails the new test (`Expected length 1, Actual []`) and passed the old one. |
| D62 (g): stale comments about the high notification numbers (2,000,000,000 and up) | corrected in `notifications.dart` and `database.md` | **not done** for `lib/reminders/cell_reminder_facts.dart` around line 70, which still names "the probe of the integration test": it is a comment in `lib/` |
| D62 (g): stale comment of the deletions seam | corrected (`6dc3727`, `diver_deletions.dart`) | already done |
| Title of the first LIN-22 test | said more than it proves | **done** (`b8d5b47`). The title now says it proves only the words a shipped bound prints; a comment says the only one today is `(>1.25V)`. |
| `hidden` alone on the timer's ticker (K3 S1) | was open | **done** (`2ca376f`). The review's fault K13 (hidden not counted as away) now fails: `Expected <242> Actual <267>`, "no tick while hidden". |
| Retry of a failed end at a rebuild (K3 S2) | was open | **done** (`2ca376f`). Fault K14 (no `_endFailedFor` guard) now fails: "not asked again at a rebuild". |
| A box that waits for its read (K2 S1, fault M6) | was open | **done** (`79e6f72`). M6 now fails. |
| K2 S2 (M5), the box freed by any rebuild | was open | **done** (`79e6f72`). M5 now fails. |
| K2 S3 (M4), the read-only box of an optional step | was open | **done** (`c21583c`). M4 now fails: the label lost "(optional step)". |
| K2 S4 (M7), fields on one line taken in the wrong order | was open | **done** (`c579b44`), on an invented row of fields: no screen of the shipped list puts two such fields on one line. M7 now fails. |
| "None." under the recorded warnings when only not-judged entries exist (K4 S1, fault M3) | was open | **done** (`c13e0e7`). M3 now fails. |
| K4 S2, the `!route.isActive` branch | was open | **done** (`c629eea`): the completion written while the confirmation is still leaving. `takenOff = !mounted` alone now fails: the screen with the two closing lines is not shown. |
| K1 S1, the unit filter and the edge of the removal date | was open | **done** (`fedee32`). The two faults the K1 review found surviving now fail. |
| K1 S3, a removal date refused under any run in progress | per D41 (a) | **not done**: it would change `lib/` or a decision |
| K4 S3, the translations of three texts | — | **not done**: a test would have to copy the texts of the `.arb` files; that is for the content-drafter |
| K4 S4, the two buttons of the abort dialog in disabled colours while a write runs | — | **not done**: it needs `lib/` |
| X S1, the label of a cell against its position | the unit tests already catch that fault (review of X) | **not done** in the long integration test; nothing is at risk |
| "This database has already been closed" | still 6 lines on `c629eea` | **traced, not corrected**: `run_join_on_data_test.dart` prints one per test (5), `sub_steps_test.dart` one. The stack is drift's server rolling back an abandoned transaction after the database closed (`_abandonExecutorsOf`, then `rollback`, then `ensureOpen`). The cause is not proven. |

## Existing test lines changed, each with its reason
- **`version_only_on_about_test.dart`:** the header and the comment of `namesAVersion`, because D97 (a) replaces the contract of D95 (c). The unit test that cited D95 (c) keeps every name it had and gains the names of D97 (a).
- **`about_screen_test.dart`:** removed the draft assertion and the measure from the draft notice (S6), and updated the title.
- **`timed_step_part_test.dart`:** `open()` now builds through a new `_host()` with no change in behaviour, so that `rebuild()` can reuse it.
- **`timer_no_press_test.dart`:** `_open` gained an `onlyThisRunning` parameter, off by default, and the header lists the invented failure.
- **`lin22_printed_limits_test.dart`:** the title.
- **`cell_notification_test.dart`:** the try/catch in `launch`, `run = null` after each stop in the sequence on the fake, and the header.
- **`run_screen_test.dart`:** one import added.

## Decisions taken
- (b) is tested on all three timed rows, not on R35 alone.
- M7 is tested on invented fields, because the shipped list has no line of independent fields.
- X S1 and the closed-database lines are left out of this round, for the reasons in the table.

## What I did not do
- No file of `lib/`, of the content sheets, or of the `.arb` files was changed.
- S3 of the G2 review and the two doc texts of D94 (c) are not touched.
- I started no device and built no package.
- I did not call the advisor.

## Questions for Arnaud
None.
