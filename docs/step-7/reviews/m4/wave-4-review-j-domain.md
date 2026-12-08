DOMAIN CHECK: the cell age reminder texts and the days of the wiring test, task J of M4. Commit 44a1086, read in /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-j-gate. Diff from b1869aa.

## What I checked
- 8 new keys `reminder*` in lib/l10n/app_en.arb, and the same 8 keys in fr, es, de and pl (40 texts).
- lib/startup/cell_reminder_texts.dart. I built 7 cases in 5 languages with a probe (35 titles and texts).
- The days of test/startup/cell_reminders_wiring_test.dart. I computed them by hand from docs/content/cell-types.md and REQUIREMENTS.md line 179, then compared them with the rules.
- The quotes and the name of the CHK-19 test.
- All test runs were in a scratch copy of the checkout (`rsync` to /tmp/claude-1000/s/999080772659/scratchpad/dc-j/copy). I deleted the copy at the end. The checkout was not touched: `git status --short` is empty. I did not call the advisor tool.

## Sources and their status
- **Content sheet:** docs/content/cell-types.md has every `Arnaud:` line empty, so it is a DRAFT, not a validated sheet. docs/content/VALIDATIONS.md does not exist in this checkout.
  - `python3 -I -B tools/content/sheet.py check docs/content/cell-types.md` printed nothing, exit 0.
- **Shipped file:** assets/checklists/cell-types.json (generated, present). It matches the sheet value by value:
  - LV1: warning, high side, at or above, 12 months.
  - LV2: warning, 18 months.
  - LV7: warning, 5 years.
  - LV8: undecided (Q2).
  - GR4: 1 month.
  - GR5: info.
- **Requirements:** these LV and GR values also match REQUIREMENTS.md line 146 (12 months), line 147 (18 months), line 151 (5 years) and line 179 (1 month, info, then warning). So their status is matches (requirement).
- **Quotes, checked by script** (Python `in` on the line): every quoted sentence of line 179 is in the line, word for word. "The date of installation drives the end of life" is on line 145 and "purely argumentative" is on line 147.

## Totals
- Confirmed (requirement or decision): 23.
- Differs: 1. This is a test day, not a text.
- Not sourced: 0.
- Open, two sources pull apart: 1 (the title on the manufacture limit, see 1d).
- The 32 translated texts: placeholders and statement compared with English only (all match), plus remarks.

## Items

### 1. The English keys in lib/l10n/app_en.arb
a. **`reminderChannelName`** = "Cell age reminders": **confirmed**. It is the same as the existing `settingsRemindersHeader`, and is a channel name with no domain claim.

b. **`reminderChannelDescription`** = "A notification when an O2 cell nears one of its age limits.": **confirmed**.
- Line 179: "The warning is shown on the home screen, during the checklist and as a notification." and "It applies to the three age limits (installation, manufacture, solid state)."

c. **`reminderTitle`** = "{unit}: cell {position} nears its end of life": **confirmed** for the installation limit of a galvanic cell (line 179: "the galvanic cells are nearing their end of life").
- For a solid state sensor: line 179 "It applies to the three age limits (installation, manufacture, solid state)". Line 151 itself calls them "solid state cells", so "cell" holds.
- No number, no "replace", no "do not dive" and no age appears in the title.

d. **The same title on the MANUFACTURE limit: open, two sources.**
- For it, line 179: "We need to display a warning when the galvanic cells are nearing their end of life ... It applies to the three age limits (installation, manufacture, solid state)."
- Against it:
  - Line 145: "The date of installation drives the end of life".
  - Line 147: "Age from the date of manufacture: a second warning at 18 months ... The point is purely argumentative, because the checks tell if the cell behaves correctly and outputs the right voltage."
- The draft sheet uses the same words (GR4 "What": "the warning that the cell nears its end of life", for all three limits).
- I pick neither side. See Questions for Arnaud.

e. **`reminderNearingInstallation`** = "On {date} it reaches its age limit from its installation.": **confirmed**.
- D59 (d): "The text of a reminder gives the cell, the kind of limit and the date it is reached, not the number of the limit".
- Line 179: "then a warning (orange) at the limit".
- The date is `reachedFrom`. It equals the limit date because LV1 and LV7 are "at or above" (`numberRaises: true`).

f. **`reminderNearingManufacture`** = "On {date} it reaches its age limit from its manufacture.": **confirmed**, same sources as e.

g. **`reminderNearingInstallationNoDate`** and **`reminderNearingManufactureNoDate`** = "It nears its age limit from its installation." and "... from its manufacture.": **confirmed** by D59 (d): "when the day is not decided, the sentence without a date". No shipped level leaves its edge open today, so a diver gets neither text with the shipped files.

h. **`reminderEditedLine`** = "{text} (edited)": **confirmed**.
- It is the same mark as the home screen (`cellEditedLevel` "(edited)"), per D40 (i) and D44 (h), as its description says.
- No domain claim.

i. **The level said by its word:** **confirmed**. `warningLine` gives "Info: …" and `warningAtLeastLine` gives "Info, or higher: not decided yet. …", per D59 (d) and D37 (c).
- On the shipped file the word is "Info": GR5 = info, and line 179 says "an info (blue) during that month".

j. **Draft marking:** **confirmed**.
- All 8 English descriptions begin "Draft, not validated by Arnaud: new wording."
- All 32 translations begin "Draft, not validated by Arnaud." The fr ones lack the "to be reviewed by independent agents" tail, but so do the existing fr entries.

k. **Overall:** no text states a number, an age, "replace the cell" or "do not dive".

### 2. The translations (numbers, units and placeholders only, compared with English)
- **Placeholders, checked by script:** all 8 keys have the same placeholders in the 5 languages: `reminderTitle` {position, unit}, the two dated texts {date}, `reminderEditedLine` {text}, the others none.
- **Statement:** I compared the meaning by eye. Each translation has the same statement as English; nothing is added or dropped. **confirmed** for fr, es, de and pl.
- Native readers' stumbles are under Remarks.

### 3. What a diver receives
I printed these with a probe in the scratch copy that calls `CellReminderTextsOf`, with invented names "My JJ" and "Symbios". Exit 0.

| Case | English | French |
|---|---|---|
| Title, all cases | "My JJ: cell 2 nears its end of life" | "My JJ : la cellule 2 approche de sa fin de vie" |
| Installation limit | "Info: On 2027-12-07 it reaches its age limit from its installation." | "Information : Le 2027-12-07, elle atteint sa limite d'âge depuis son installation." |
| Manufacture limit | "Info: On 2027-06-28 it reaches its age limit from its manufacture." | "Information : Le 2027-06-28, elle atteint sa limite d'âge depuis sa fabrication." |
| Solid state sensor (title "Symbios: cell 1 nears its end of life") | "Info: On 2031-12-07 it reaches its age limit from its installation." | (same pattern as installation) |
| Level "at least" | "Info, or higher: not decided yet. On 2027-12-07 it reaches …" | "Information, ou plus : pas encore décidé. Le 2027-12-07, …" |
| Day not decided | "Info: It nears its age limit from its installation." | "Information : Elle approche de sa limite d'âge depuis son installation." |
| Edited limit | "Info: On 2028-01-07 it reaches its age limit from its installation. (edited)" | "… (modifiée)" |
| Edited, no date, manufacture | "Info: It nears its age limit from its manufacture. (edited)" | "… (modifiée)" |

Read on a locked phone:
- **True and says when:** every dated case is true and gives the day. The level word is right. The unit and the cell's position are clear.
- **Not clear:**
  - The solid state case says "cell" and does not say it is a solid state sensor.
  - In "(edited)" the thing that was edited is not named.
  - "Info, or higher: not decided yet." cannot happen with the shipped files (GR5 is decided).
  - The undated case gives no "when". That is what D59 (d) decides.

### 4. The days of the wiring test
**a. The CHK-19 test and the edit tests: confirmed, the same day.** They compute every day through `ageLimitDates`; no day and no number of months is typed.
- By hand: a galvanic cell installed 2026-03-15 (invented) gets LV1 "at or above 12 months", reached 2027-03-15. GR4 is 1 month and line 179 says "sent … when the month before the limit starts", so the reminder is due 2027-02-15.
- What the rules give: I added a print to the CHK-19 test in the scratch copy, with the clock moved by `--dart-define`.
  - today=2026-03-15: limitDate=2027-03-15, reached=2027-03-15, nearing=2027-02-15, level info, then warning. The same day.
  - today=2026-12-07 (the test's fixture): nearing=2027-11-07. By hand: 2027-12-07 minus 1 month = 2027-11-07. The same day.
  - today=2027-01-31: nearing=2027-12-31.
  - All three runs: "All tests passed!".

**b. "deleteCell with the real deletion of the repository", line 518: DIFFERS. The test depends on the time zone and is wrong by construction.**
- The "shown" cell's installation date is computed as today plus (today minus the probe cell's `nearingFrom`) in DAYS, with `DateTime.difference(...).inDays` (lines 507–516). That is not the rules: months differ in length.
  - In Europe/Paris and UTC the offset is −335 days. The cell is installed 2026-01-06 and its time before starts 2026-12-06, not today (2026-12-07).
  - It passes only on this machine (America/Los_Angeles), because US daylight time ends on 2027-11-07. The difference loses one hour and `inDays` truncates −334d23h to −334.
- Runs (`flutter test --no-pub test/startup/cell_reminders_wiring_test.dart`, on the scratch copy):
  - local time zone (America/Los_Angeles): "+47: All tests passed!" (both test files), exit 0.
  - `TZ=Europe/Paris`: "Expected: CalendarDate:<2026-12-07> Actual: CalendarDate:<2026-12-06>" at line 518:9, "Some tests failed.", exit 1.
  - `TZ=UTC`: the same test fails.

### 5. CHK-19 as the test names it
- **The quotes:** `endOfLife` in test/cells/warning_dates_test.dart line 42 is in REQUIREMENTS.md line 179 word for word (script). So is `notification` at line 55. **confirmed.**
- **The part it proves:** the test proves what it claims for "as a notification": the reminder is pending on `nearingFrom`, opens `unit/<id>`, has the en title and text and the `cell-age` channel, and is scheduled again in fr under the same number. **confirmed.**
- **Remark:** the name also inserts the CHK-46 sentence (`$notification`, "once per cell and per limit, when the month before the limit starts"). It says the month is proven elsewhere, but it does not say which part of "once per cell and per limit" it proves: only "rescheduled under the same number". This is the D45 (q) rule for tests that name CHK-46.

## Must be corrected
1. Lines 504–518 of test/startup/cell_reminders_wiring_test.dart: the "shown" cell must get its date from the rules, not from a day offset of another cell. For example, take the installation date for which `ageLimitDates` gives `nearingFrom == today`, computed the way the rules count months. Today the test fails in Europe/Paris and UTC: on a machine there, or a CI in UTC, it would fail. Item 4 asked that every expected day come from the rules.

## Should be corrected (for the content-drafter, on the sheet of the application's texts)
1. **The title "nears its end of life" on the manufacture limit** pulls against lines 145 and 147, quoted in 1d. Put it on the sheet as a question, with a neutral wording ready: "{unit}: cell {position} nears an age limit". Wait for Arnaud's answer.
2. **"(edited)" after the sentence** does not say that the limit was edited. In French "(modifiée)" can be read as "the cell was modified", since cellule and limite are both feminine. Suggest "(limit edited)" or the equivalent.
3. **French, Spanish and Polish tense:** native readers expect the future: fr "atteindra", es "alcanzará". Polish "osiągnie" is already future.
4. **Polish:** "2027-12-07 osiągnie …" starts with a bare date. A native writes "Dnia 2027-12-07 osiągnie …" or "W dniu …".
5. **German:** "Altersgrenze seit ihrem Einbau / seit ihrer Herstellung": "seit" reads as "since (a duration)". "ab dem Einbau" or "nach dem Einbau" reads better.
6. **Spanish:** "límite de edad desde su instalación" is understandable. "contado desde su instalación" is clearer.
7. **The date is written YYYY-MM-DD in prose in every language** ("Le 2027-12-07, …"). It reads as a code to a native reader; ask the main session whether this is intended.

## Remarks
- The channel description says "O2 cell" and the title says "cell": consistent enough.
- With the shipped files a diver only ever gets "Info: On <date> it reaches its age limit from its installation/manufacture." The undated and "at least" texts are reachable only with a level or rule that the sheet leaves open.
- LV8 (solid state, from manufacture) is undecided (Q2). I did not check here whether it schedules anything: D41 (h) and D40 (l) cover that, outside this scope.
- The texts are not yet on docs/content/app-texts.md (grep found no reminder rows): expected, the drafter does that next.

## Not checked
- The integration test (integration_test/cell_notification_test.dart). I did not run tools/check.sh, as asked.
- The other changed files (navigation, runner, wall test). They are outside the texts and days.

## Questions for Arnaud
1. Is the reminder of the MANUFACTURE limit (18 months) titled "nears its end of life", as line 179 says for "the three age limits"? Or does it use another wording, because line 145 says "The date of installation drives the end of life" and line 147 calls that warning "purely argumentative"?

## Verdict
**Do not merge yet.** The texts are right; the test at lines 504–518 of the wiring test must first compute its day by the rules, because it fails in Europe/Paris and UTC.
