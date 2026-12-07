Domain check of M4 wave 2, task F (the cell reminder scheduler), commit ce80116. Lens: the days, the levels and the requirement names.

**Verdict: merge.** Nothing has to be corrected before the merge. I found no wrong day, no repeat, nothing sent after a limit and no level of the scheduler's own.

## 1. What I checked and how

- **Checkout:** `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w2-f-days`, detached at ce80116.
- **Files:**
  - `lib/reminders/*.dart` (3 files)
  - `test/reminders/*.dart` (5 files)
  - `docs/step-7/cell-reminders.md`
  - the generated `assets/checklists/cell-types.json`
  - REQUIREMENTS.md L135, L146, L147, L151, L179
  - D40 to D43, `gates.md`, `rules.md` (rules 1, 2 and 4 of R7, lines 711-714; 2.9)
  - the author's report and the map
- **`tools/check.sh`:**
  - `git status --short` was empty before and after.
  - Last lines: `00:55 +4: All tests passed!` / `PASS`. Exit code 0.
- **`python3 -I -B tools/content/sheet.py check docs/content/cell-types.md`:** no output, exit 0.
  - The sheet is a draft: the generated file says `"sheet": {"state": "draft"}`, and `docs/content/VALIDATIONS.md` does not exist. So it is not a source on its own.
- **`python3 -I tools/gate.py M4`:** `M4: 32 requirements, 12 not proven`, exit 0.
  - The names this wave adds: CHK-19 (shipped test); CHK-43 and CHK-45 (shipped test plus `warning_dates_test`); CHK-46 (3 files); CELL-24 (2 files).
- **Items checked:** 17 values of the shipped file and the sentences behind them (section 3); 15 probe cells giving 30 cell-and-level pairs (19 reminders, 11 "nothing"); 953 probe comparisons; 13 faults; 5 requirement names.

**What I proved by running:**

- **Probe 1, the days** (`/tmp/claude-1000/s/255942815893/scratchpad/rv-m4w2-f-days/probes/expected_days.py`).
  - It reads the shipped JSON, not `lib/`. It applies the calendar rule of `rules.md` lines 711-714: months added on the calendar, a missing day becomes the last day of the month, the time before is the limit date minus GR4, a manufacture date with no day starts on the GR6 day, and the limit is reached on the limit date itself (`numberRaises` true).
  - It found no hardware option on any shipped age level (an assert holds it). So the case "a hardware option where a level has one" does not exist in the shipped file.
- **Probe 2, the scheduler** (`.../probes/days_probe_test.dart`). It runs the real scheduler with a real database (`Bench` of `test/reminders/support.dart`), `FakeNotifications` and the shipped file, on the 15 cells of `.../probes/cells.json`:
  - with and without a day of manufacture, ends of month, 29 February, installation only, manufacture only, both, neither;
  - 5 solid state sensors among the 15 cells.
  - Walks (the phone's alarm rings at 09:00 every day; the application runs a pass only on its open days):
    - every day at 10:00, and every day at 08:00;
    - every 7 days; every 45 days;
    - opened once, then never again;
    - first opened inside the month (2025-02-10; 2025-01-28 at 08:00 and at 10:00);
    - first opened on a limit day (2025-02-28, at 08:00 and at 10:00) and the day before it;
    - opened only after every limit.
- **Comparison** (`.../probes/compare.py`): **953 comparisons, 0 differences.**
  - It checks the day and 09:00 of every scheduled reminder, its level (`info`), that it carries no "at least" question, its limit date and the day the limit is reached. A level left open is never scheduled.
  - In every walk it checks: at most one delivery per cell and limit; delivered on the reminder day by the alarm when a pass came before 09:00 of that day, otherwise at once on the first opening inside the month; never on or after the limit day.
  - Opened only after the limits: 0 notifications. Opened late inside the month: one notification at once per cell and limit.
- **Rerun:**
  - The probe: copy the project into the scratch folder, put `days_probe_test.dart` in its `test/zz_probe/`, then run `PROBE_CELLS=.../probes/cells.json PROBE_OUT=.../probe_out.json flutter test test/zz_probe/days_probe_test.dart`.
  - The expectation: `python3 -I .../probes/expected_days.py assets/checklists/cell-types.json .../probes/cells.json > .../expected.json`.
  - The comparison: `python3 -I .../probes/compare.py .../expected.json .../probe_out.json`. It exits 1 on any difference.
  - The faults: `.../probes/faults.sh <copy> <scratch>`. Its log is `.../faults.log`.
  - The copy is `.../proj`; I deleted its `build` and `.dart_tool`.
- **Faults (13 one-line faults, each caught by at least one test):**

| Fault | Tests that failed | Probe differences |
|---|---|---|
| 10:00 in place of 09:00 | 9 | 151 |
| sent on the limit day | 7, including the shipped "on the limit day" test (rerun alone) | 0 (see below) |
| stops the day before the limit | 4 | 0 |
| an open edge never stops | 2 | not applicable |
| the reached level in place of the level of the time before | 6 | 163 |
| "at least" dropped | 2 | not applicable |
| the day is the limit date | many | 290 |
| the day plus one | many | 174 |
| shown again after a shown one | 2 | not applicable |
| a shown day ignored | 1 | not applicable |
| archived units included | 1 | not applicable |
| removed cells included | 2 | not applicable |
| hardware options not passed | 1 | not applicable |

  - The "sent on the limit day" fault gave 0 probe differences on the first run, because no walk then opened on a limit day. After it, I added the walks that open on 2025-02-28.

**What I only read:** the plugin section of the document, and the order of a pass.

## 2. Findings

### Must be corrected before the merge

None.

### Should be corrected, can come later

**S1. CHK-46 is named on tests that use the invented file F, whose time before is 2 months.**
- Where: `test/reminders/cell_reminders_test.dart` L45, L70, L85, L99, L119, L132. The header at L4-5 says: the reminder is on 2024-11-01 and the limit on 2025-01-01.
- The sentence they quote is "The notification is sent once per cell and per limit, when the month before the limit starts." These tests prove "once per cell and per limit" and "on the first day of the time before". They do not prove "the month".
- The month is proven only by `cell_reminders_shipped_test.dart` L129, which also names CHK-46. So the line of `gate.py` would not change without these names.
- Recommended: either drop CHK-46 from the F tests, or write the part beside the name, for example "CHK-46 (once per cell and per limit; the month is the shipped test)".
- When: before the gate review, at the latest with the scheduler tests of wave 4. It is a renaming.

**S2. CHK-19 is counted as proven by `gate.py` from one scheduler test that proves only its notification part.**
- Where: `cell_reminders_shipped_test.dart` L186.
- The sentence (L179): "We need to display a warning when the galvanic cells are nearing their end of life. The warning is shown on the home screen, during the checklist and as a notification."
- What the test proves, by reading and by the faults "level reached" and "time": a galvanic cell opened inside its month gets one notification at once, at the level that L179 gives that month (`info`), with no "at least" question.
- Its title is honest: "as a notification (the home screen is the test of its screen…)".
- But `gates.md` L45 asks M4 for "on the home screen and as a notification". D41 (m) asks for "a test of a screen or of the scheduler". With "or", the gate of CHK-19 could pass without the home screen test.
- This is a finding on D41 (m): its "or" is weaker than `gates.md` L45.
- Without this name: `M4: 32 requirements, 13 not proven` (CHK-19 not proven).
- Recommended: the home screen test of wave 3 names CHK-19 beside "The warning is shown on the home screen". D41 (m) is made precise for CHK-19: a screen test and the scheduler test, as in `gates.md` L45. The gate review checks both.

**S3. CELL-24 is named on the scheduler test beside its first clause only.**
- Where: `cell_reminders_test.dart` L155, on the invented file F.
- It proves "When a cell has no manufacture date, the warning from the manufacture date cannot be shown", for the notification.
- It does not prove "a warning tells the user that the cell is missing its manufacture date". That is the home screen, wave 3. No notification is sent for it, because D40 (l) notifies age limits only.
- The name is honest as written, since the title quotes only that clause. The gate line does not depend on it: `warning_dates_test` also names CELL-24.
- Recommended: as for S2, the home screen test of wave 3 names CELL-24 beside its second clause, and the gate review does not count the scheduler test as the "what the diver sees" proof that D41 (m) asks for.

### Remarks

**R1. A CHK-45 test also holds a point of Q2 without the label.**
- `cell_reminders_shipped_test.dart` L159-167 expects exactly three remembered rows. That includes "no reminder for the age from manufacture of the solid state sensor" (LV8, still open as Q2). D40 (p) wants that held under "present behaviour, not decided".
- It does hold it in L241, correctly named. The Q2 dependence of L159 is weak: at that moment a limit counted from 2019-12-01 would already be past unless Q2's answer is about 5 years or more.
- Recommended: compare only the three named levels in L159, or say "(LV8 open, Q2)" in a comment.

**R2. 09:00 is D40 (l), "a choice of the main session with no source"** (`cell_reminder_facts.dart` L34-37). Not a finding.

**R3. A moved day can notify a second time for the same cell and limit.** This follows D41 (i), which the decision itself calls a reading of "once per cell and per limit". The code follows D41 (i) and D43 (y). Not a departure.

**R4. Search of `lib/reminders` for numbers, durations and level words (item 4).** I searched for every digit and for `info`, `warning`, `critical`, `month`, `year`, `day`, `Duration(`, `WarningLevel.` and `FormatUnit`.
- The only domain-like constant is `ClockTime(9, 0)` (R2).
- The other numbers are engineering: `unit/<id>` and its pattern, `unitId < 1`, counters, `== 1`.
- The level a reminder carries is `nearingLevel` of `ageLimitDates`. It never comes from `reachedLevel`: the fault "level reached" fails 6 tests.
- "At least" is `mayBeHigher` (fault caught).
- No level word or duration is written in `lib/reminders`.

**R5. No departure from the files the wave may touch.** The diff touches only `lib/reminders`, `test/reminders`, `docs/step-7/cell-reminders.md` and one regex test in `test/platform/notifications/notifications_test.dart` (import or export). Nothing under `lib/l10n`, `lib/navigation` or `lib/ui`. No text a diver reads: the texts come through `CellReminderTexts`, and the tests use fixture texts.

## 3. Values and their status

The sheet is a draft; each shipped value below is checked against REQUIREMENTS.md.

| Value | Status | Source |
|---|---|---|
| LV1, galvanic, 12 months from installation, warning, high, reached on the date | confirmed | L146: "A cell past its age limit is a warning. The limit is 12 months from the date of installation by default"; "at the limit" from L179 |
| LV2, galvanic, 18 months from manufacture, warning | confirmed | L147: "a second warning at 18 months from the date of manufacture" |
| LV7, solid state, 5 years from installation, warning | confirmed | L151: "we start with a 5 year limit, counted from the date of installation. A solid state sensor past its limit is a warning." |
| LV8, solid state, from manufacture: undecided (Q2) | draft, open | nothing scheduled: "present behaviour, not decided (Q2)" (shipped test L241; open-parts test L249) |
| GR4, 1 month | confirmed | L179: "It starts 1 month before the limit" |
| GR5, info | confirmed | L179: "an info (blue) during that month, then a warning (orange) at the limit" |
| GR6, 28 | confirmed | L135: "When the date has no day, the limit counts from the 28 of that month." |
| Once per cell and limit, at the start of the month; none at the limit | confirmed | L179: "The notification is sent once per cell and per limit, when the month before the limit starts." The test L217 and my walks hold none on or after the limit. |
| Three age limits | confirmed | L179: "It applies to the three age limits (installation, manufacture, solid state)." |
| No reminder without a manufacture date | confirmed | L135: "the warning from the manufacture date cannot be shown" |
| The calendar rule (last day of the month; limit date minus GR4, not start plus 11 or 17 months) | not sourced in REQUIREMENTS.md | decision E / D35 (`rules.md` lines 711-714) |
| 09:00 | not sourced | D40 (l), a choice with no source |

The calendar rule changes days. Example G5 (made 2024-05-31): limit 2025-11-30, reminder 2025-10-30, where start plus 17 months would be 2025-10-31. Same for G10's manufacture reminder: 2025-03-30.

**Days from my script, all matching the scheduler.** Each pair is reminder day / limit day.

| Cell | Dates | From installation | From manufacture |
|---|---|---|---|
| G1 | installed 2024-06-15, made 2023-12-10 | 2025-05-15 / 2025-06-15 | 2025-05-10 / 2025-06-10 |
| G2 | installed 2024-01-31, made `2023-08` | 2024-12-31 / 2025-01-31 | 2025-01-28 / 2025-02-28 |
| G3 | installed 2024-02-29, made 2024-02-29 | 2025-01-28 / 2025-02-28 | 2025-07-29 / 2025-08-29 |
| G4 | installed 2024-03-31 | 2025-02-28 / 2025-03-31 | none (no date) |
| G5 | made 2024-05-31 | none (no date) | 2025-10-30 / 2025-11-30 |
| G6 | installed 2023-12-31, made `2023-02` | 2024-11-30 / 2024-12-31 | 2024-07-28 / 2024-08-28 |
| G7 | no date | none | none |
| G8 | installed 2024-07-31 | 2025-06-30 / 2025-07-31 | none |
| G9 | made `2024-02` | none | 2025-07-28 / 2025-08-28 |
| G10 | installed 2024-08-31, made 2023-10-31 | 2025-07-31 / 2025-08-31 | 2025-03-30 / 2025-04-30 |
| G11 | installed 2024-01-31, made 2023-08-31 | 2024-12-31 / 2025-01-31 | 2025-01-28 / 2025-02-28 |
| S1 | installed 2020-02-29, made 2019-12-01 | LV7: 2025-01-28 / 2025-02-28 | LV8: none (Q2) |
| S2 | installed 2021-03-31 | LV7: 2026-02-28 / 2026-03-31 | LV8: none (Q2) |
| S3 | made `2020-05` | LV7: none (no date) | LV8: none (Q2) |
| S4 | installed 2024-02-29, made `2023-11` | LV7: 2029-01-28 / 2029-02-28 | LV8: none (Q2) |
| S5 | no date | LV7: none | LV8: none (Q2) |

**Against `test/cells/warning_dates_test.dart`:**
- Its fixtures are installed 2024-01-31 with made 2023-08-31 or `2023-08`, and a solid state sensor installed 2020-02-29. They are my G11, G2 (manufacture) and S1.
- Its helper `plusMonths(limit, -monthBefore())` (L122) uses the same calendar rule (read, not run on its own). The test passes in `check.sh`, and the scheduler gives my days on the same fixtures: 4 days, 0 differences.

## 4. `docs/step-7/cell-reminders.md` (item 6)

Every sentence about cells, limits or what the diver is told rests on a source:
- "Past the limit, no notification" (Td): D40 (l), consistent with L179.
- The age limits only, with nothing for a missing date (L28): D40 (l) and L135.
- LV8 as "present behaviour, not decided (Q2)": correct.
- "The home screen still shows the warning" (L95, L113): D40 (k), a screen of wave 3.
- 09:00: D40 (l). Its line in the document (L11) does not say "no source"; the code comment does. That is a remark only.

I found no unsourced domain sentence.

## 5. Not checked

- The decision table, the order of a pass, the plugin reading and the crash window (the other reviewer's lens).
- The time zones, the permission paths beyond what the faults touched, and the device behaviour of "left to the phone" (wave 4).
- Edits of levels moving a day, on the shipped file.

## Questions for Arnaud

none
