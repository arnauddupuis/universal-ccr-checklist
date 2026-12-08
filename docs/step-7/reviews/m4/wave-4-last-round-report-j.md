## Task J, D62 round: all five points done. tools/check.sh exits 0 on 400a290 and the tree is clean.

**tools/check.sh** on 400a290 (log: /tmp/claude-1000/s/999080772659/scratchpad/m4w4-j/r3/check.log):
- Unit tests: `01:46 +4099 ~1: All tests passed!`, `test report: 149 suites, 1 skipped test(s), 1 allowed`
- Coverage: `coverage: 12232 of 12516 lines = 97.73%`
- Linux integration tests: `00:33 +4: All tests passed!`, then `PASS`. **Exit 0.**

**`python3 -I tools/gate.py M4`:** `M4: 32 requirements, 2 not proven`. These are PLAT-30 and PLAT-31, as before; this round does not touch them.

**Worktree:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_3625871a-59a-1, branch worktree-wf_3625871a-59a-1.
- Started from 44a1086, clean.
- Commits: **6dc3727** (points 1, 2, 4) and **400a290** (point 3, plus the time-zone test of point 1).
- `git status --short`: empty.
- No commit or edit by anyone else appeared. I did not call the advisor tool.

### 1. D62 (a): the day of the "shown" cell (6dc3727, test in 400a290)
- **The fix.** `deleteCell with the real deletion…` now gets its installation date from `_World.installedWhenNearingStarts`:
  - The guess moves today back by the calendar months the rules put between the installation and `nearingFrom`, using `addCount` from lib/rules/calendar.dart.
  - Each candidate is judged by `ageLimitDates` itself on the cell types as they apply now. The ±4-day search is marked TEST FIXTURE.
  - `_asDate` and the `.inDays` offset are gone. Moving a day now uses the fields of a local DateTime at noon, never a duration.
- **The code is right in every zone, across summer time.** `ScheduledNotification.localMoment`, `reminderMoment` and the plugin's `TZDateTime(location, y, m, d, 9, 0)` are all built from date and time fields, not durations.
  - New test in test/platform/notifications/notifications_test.dart: every day of 2027 at 09:00 keeps its day and its hour.
  - Fault "moment = midnight + Duration(9 h)": fails under America/Los_Angeles (`Expected (9, 0) Actual (10, 0)`) and passes under UTC. This is why the second zone should have summer time.
- **No defect of lib/reminders found.**
- **Time zones.** `flutter test --no-pub` on test/startup, test/reminders, test/ui/common, plus test/platform/notifications after the fix:

| Zone | Before (3 folders, 356 tests) | After (4 folders, 437 tests) |
|---|---|---|
| America/Los_Angeles | exit 0 | exit 0 |
| UTC | exit 1: only the deleteCell "shown" test | exit 0 |
| Europe/Paris | exit 1: the same test | exit 0 |
| Pacific/Auckland | exit 1: the same test | exit 0 |
| Asia/Kolkata | exit 1: the same test | exit 0 |

- **A cheap second zone for the whole check** (I did not change tools/check.sh): add one line `TZ=Europe/Paris "$F" test --no-pub test/startup test/reminders test/ui/common test/platform/notifications`. It takes about 25 s.
  - Europe/Paris rather than UTC: UTC has no summer time and lets the fault above through.
  - Europe/Paris is east of UTC, where the original failure showed.

### 2. D62 (b): the change signal is followed from the start of the first pass (6dc3727)
- **The code.** `_pass()` now calls `_follow()` right after the scheduler opens, before `scheduler.run()` reads anything, and whether the pass then succeeds or fails. The call after a successful pass is removed.
- **A write before any pass still brings no pass:** no pass runs before the runner asks for one.
- **Two new tests**, with the reviewer's sequences:
  - "a cell written while the first pass runs, after its reads, gets a pass of its own…": the pass is held at the phone's first `schedule`, the cell is written, then released.
  - "a write after a first pass that failed (a phone that fails once)…".
- **Faults:**
  - "follow only after the first pass" (follow in a `finally` after the run): the held-pass test fails (`Expected: not null Actual: <null>`).
  - "follow only after a pass that succeeded" (the old code): both tests fail.
- **Titles and documents.** The title of the existing test "the data is followed only after the first pass" was no longer true, so I corrected only that title.
  - docs/step-7/cell-reminders.md §5 now says when the signal is followed. I chose not to log a closed signal: §5 and the comments now say so.
  - database.md ("How wave 4 wires the scheduler") and the comments of cell_reminders_wiring.dart say the same.

### 3. D62 (c): the texts (400a290)
All are still drafts, with the description marks kept. The date stays YYYY-MM-DD, and each sentence is still one text with its placeholders.

| Key | Lang | Before | After |
|---|---|---|---|
| reminderTitle | en | {unit}: cell {position} nears its end of life | {unit}: cell {position} nears an age limit |
| | fr | {unit} : la cellule {position} approche de sa fin de vie | {unit} : la cellule {position} approche d'une limite d'âge |
| | es | {unit}: la célula {position} se acerca al final de su vida útil | {unit}: la célula {position} se acerca a un límite de edad |
| | de | {unit}: Zelle {position} nähert sich dem Ende ihrer Lebensdauer | {unit}: Zelle {position} nähert sich einer Altersgrenze |
| | pl | {unit}: ogniwo {position} zbliża się do końca żywotności | {unit}: ogniwo {position} zbliża się do limitu wieku |
| reminderEditedLine | en | {text} (edited) | {text} (limit edited by you) |
| | fr | {text} (modifiée) | {text} (limite modifiée par vous) |
| | es | {text} (modificado) | {text} (límite modificado por usted) |
| | de | {text} (geändert) | {text} (Grenze von Ihnen geändert) |
| | pl | {text} (zmieniony) | {text} (limit zmieniony przez Ciebie) |
| reminderNearingInstallation / Manufacture | fr | Le {date}, elle atteint sa limite d'âge depuis son installation / sa fabrication. | Le {date}, elle atteindra … (same) |
| | es | El {date} alcanza su límite de edad desde su instalación / fabricación. | El {date} alcanzará su límite de edad contado desde su instalación / fabricación. |
| | de | Am {date} erreicht sie ihre Altersgrenze seit ihrem Einbau / seit ihrer Herstellung. | Am {date} erreicht sie ihre Altersgrenze ab dem Einbau / ab der Herstellung. |
| | pl | {date} osiągnie swój limit wieku od instalacji / produkcji. | Dnia {date} osiągnie swój limit wieku od instalacji / produkcji. |
| …NoDate (both) | es | Se acerca a su límite de edad desde su instalación / fabricación. | Se acerca a su límite de edad contado desde su instalación / fabricación. |
| | de | Sie nähert sich ihrer Altersgrenze seit ihrem Einbau / seit ihrer Herstellung. | Sie nähert sich ihrer Altersgrenze ab dem Einbau / ab der Herstellung. |

- The English sentences and the channel texts are unchanged.
- The French and Polish NoDate texts are unchanged.
- The English descriptions of reminderTitle and reminderEditedLine were rewritten. The title's description quotes lines 145, 147 and 179 and cites D62 (c).
- **New tests in test/startup/cell_reminder_texts_test.dart, per language:**
  - The manufacture title equals the installation title.
  - The mark of an edited limit is the same words that close `cellDatesFromInstallationEdited` and `cellDatesFromManufactureEdited` ("limit edited by you").
  - Fault "fr mark back to (modifiée)": fails.
  - All other expected texts are still built from the generated files.

### 4. D62 (g): stale comments (6dc3727)
- lib/platform/notifications/notifications.dart and docs/step-7/database.md: the keys of 2,000,000,000 and above are kept for the timers of M6. No code of lib/ uses them today, and the gate test that replaced the probe uses the row numbers.
- lib/ui/common/diver_deletions.dart: it now says there are two implementations. The application gets the start-up's (through the scheduler); `RepositoryDeletions` is the widget-test fallback, and a test of `startApplication` holds that the application never gets it.

### 5. Earlier faults run again (in place, each file put back)
All nine fail at least one test (/tmp/claude-1000/s/999080772659/scratchpad/m4w4-j/r3/faults-prev.log):
- second-scheduler
- fallback-in-production: `Actual: <Instance of 'RepositoryDeletions'>`
- cancel-before-kept
- joined-text: `Expected '… (limit edited by you)' Actual '… (edited)'`
- follow-never: 3 tests fail
- status-not-updated
- deletion-error-thrown
- follow-before-first-pass
- fr-mark-cell

The touch-route and wall faults were not run again: this round did not change those files.

### Decisions taken
- **The closed signal is not logged.** The documents say so.
- **French keeps "depuis".** Only its tense changed, as asked.
- **"contado desde" also goes in the Spanish NoDate sentences**, so the four Spanish sentences read the same way.
- **The edited mark reuses, word for word, the parenthesis of the existing "…Edited" keys of the screens**, in each language.

### What I did not do
- Anything of D62 (d) to (f), or the rest of (g): "Not now", the refusal, the touch dispatcher, the test that stop() waits, the gate test on the fake.
- No change to tools/check.sh, lib/reminders, the content sheets or the map.
- test/startup/home_cells_test.dart line 470 still adds a `Duration`, but only to land "far past every limit". It passes in all five zones, and I left it.
- I ran the integration tests only in the default zone, inside check.sh.
- No copy of the project was made in my scratch folder, so there was no build or .dart_tool to delete there.

### Questions for Arnaud
None. The domain-checker's question on the manufacture title is made moot by the neutral title "nears an age limit" that D62 (c) chose.
