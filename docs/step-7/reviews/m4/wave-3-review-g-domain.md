## Domain check of task G, wave 3 of M4 (b7166cc): what the home screen tells a diver about the cells

**Verdict: merge.** Nothing has to be corrected before the merge. The ambiguous wording of the "nearing" sentence (S1) is the one point to fix before wave 4 reuses those texts in notifications.

### Checkout and tools/check.sh
- Checkout: `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-g-domain`. `git rev-parse --show-toplevel` gives that folder and `git rev-parse HEAD` gives b7166cc56c268e66bb21a57a3815e80f7dc295d3.
- `git status --short` was empty before `tools/check.sh` and empty after it.
- `tools/check.sh` exited 0. Its last lines:
  - `coverage: 9045 of 9274 lines = 97.53% (minimum 85%)`
  - `01:05 +4: All tests passed!`
  - `PASS`
  - The full log is at `/tmp/claude-1000/s/825097398976/scratchpad/rv-g-domain/check.log`.
- `python3 -I -B tools/content/sheet.py check docs/content/cell-types.md` printed nothing and exited 0.
- `python3 -I -B tools/gate.py M4` exited 0 and printed `M4: 32 requirements, 10 not proven`.
- Every sheet is a draft: `docs/content/VALIDATIONS.md` does not exist, and every `- Arnaud:` line of cell-types.md is empty. So "confirmed" below means "matches REQUIREMENTS.md". The sheet only gives where a number comes from; it validates nothing.
- The shipped `assets/checklists/cell-types.json` holds:
  - LV1: 12 months, warning, numberRaises true
  - LV2: 18 months
  - LV7: 5 years
  - LV8: undecided (Q2)
  - GR4: 1 month; GR5: info; GR6: 28; GR7: info; GR12: info
- All of these match the sheet (lines 29-46, 79-93, 180-237) and REQUIREMENTS.md lines 135, 146, 147, 151 and 179.

### 1. The new English texts (67 keys, listed by a script that compares app_en.arb with caf0730)
None says that a cell is safe, good or fit to dive. None describes a pre-breathe or a linearity check: `cellInstallationDateMissing` leaves out the clause of L135 about the linearity check (D44 (h)). The only numbers are placeholders, and the probe in point 3 shows each one filled from the file as it applies now.

| Key | Status and source |
|---|---|
| warningLevelInfo / Warning / Critical | Confirmed. L89: "info (in blue for example), warning (in orange) and critical warning (in red)". |
| warningAtLeastLine "{level}, or higher: not decided yet. {text}" | States no domain fact (D40 (k)). It does not soften the level. |
| ageMonths / ageYears | The number comes from the file. The probe gives "12 months", "18 months" and "5 years", which are L146, L147 and L151. |
| cellAgeNearingInstallation / Manufacture "Nearing its end of life: it reaches {limit} from its installation/manufacture on {date}." | Confirmed: L179 "nearing their end of life", "It starts 1 month before the limit", "It applies to the three age limits". {date} is `reachedFrom`, the day the limit is reached (2027-11-20 in the probe). **The wording is ambiguous: see S1.** |
| …NoDate, …NoLimit, cellAgeReachedNoLimit | Confirmed, the same sources. The shipped file never reaches them (its edges are decided). |
| cellAgeReachedInstallation / Manufacture "Age limit reached: {limit} from its …" | Confirmed: L146 "A cell past its age limit is a warning"; L147 "a second warning at 18 months from the date of manufacture"; L151; L179 "a warning (orange) at the limit". |
| cellManufactureDateMissing | Confirmed, almost word for word L135. On a solid state sensor it rests on Q4 (see R7). |
| cellInstallationDateMissing "Its installation date is missing." | Confirmed: L135 "gets a warning that says so". |
| cellWarningOther | Says only that the rules gave a warning. No claim. |
| cellEditedLevel "(edited)" | D40 (i). L146 says the limit "is a configurable setting". |
| cellAgeCannotBeJudgedAll, cellAgeCannotBeJudged, the 5 cannotJudge* keys, cellNotDecidedYet | States of the application, not diving claims (D43 (n), (o); D40 (k)). |
| translationNotice | Confirmed: TX9 of app-texts.md line 80, word for word, and L38. |
| homeDefaultUnit | L165 "default one". |
| homeCellNotEntered | A fact only. It claims nothing about a warning (R10 is open). |
| The refusal*, commonGone* and home* labels | Kind (a): they state no diving fact. |

### 2. The four translations, by script, key by key on the 67 keys
- Same placeholders in every language: no difference.
- Same digits: no difference, apart from fr ageMonths/ageYears, which use `one{{count} …}` where English has `=1{1 …}`. The output is the same.
- Every description starts "Draft, not validated by Arnaud".
- The level words are the same everywhere: Information/Avertissement/Avertissement critique, Información/Advertencia/Advertencia crítica, Info/Warning/Kritische Warnung, Informacja/Ostrzeżenie/Ostrzeżenie krytyczne.
- No "not" is dropped in any of the sentences I read (fairly sure for fr and es, moderately sure for de and pl).
- Plurals:
  - pl uses `=1/few/many/other`. A whole number of months or years never falls in `other`, so 12 and 18 give "miesięcy" and 5 gives "lat". This is correct.
  - de and es use =1/other; fr uses one/other.
- The de and pl drafts put the date first ("am {date}", "{date} upłynie"), so they are not ambiguous. The fr and es drafts copy the ambiguity of the English (S1).

### 3. Probe on the real shipped files with the clock of the tests
The probe is a copy of the helpers of `home_cells_test.dart`. It is at `/tmp/claude-1000/s/825097398976/scratchpad/rv-g-domain/probe_domain_test.dart`. Its days are typed from L135, L146, L147, L151 and L179. Command: `flutter test test/startup/probe_domain_test.dart` in the copy, 9 tests, exit 0.

| Cell | Day | What REQUIREMENTS.md asks | What the screen shows |
|---|---|---|---|
| Galvanic, installed 2026-11-20 | 2027-10-19 | nothing | nothing |
| | 2027-10-20 | info, month before (L179) | INFO style: "Info: Nearing its end of life: it reaches 12 months from its installation on 2027-11-20." |
| | 2027-11-19 | info | the same |
| | 2027-11-20 | warning at 12 months (L146) | WARNING style: "Warning: Age limit reached: 12 months from its installation." |
| Galvanic, made 2025-02 with no day (counts from 2025-02-28, L135) | 2026-07-27 | nothing | nothing |
| | 2026-07-28 | info | INFO: "…reaches 18 months from its manufacture on 2026-08-28." |
| | 2026-08-28 | warning at 18 months (L147) | WARNING: "Age limit reached: 18 months from its manufacture." |
| Galvanic, made 2025-02-10 | 2026-07-09 / 07-10 / 08-09 / 08-10 | nothing / info / info / warning | the same, limit day 2026-08-10 |
| Solid state, installed 2026-11-20 | 2031-10-19 / 10-20 / 11-19 / 11-20 | nothing / info / info / warning at 5 years (L151) | the same, "5 years from its installation on 2031-11-20" |
| Galvanic, no manufacture date | 2026-12-07, 12-08, 2030-01-01 | an info that stays (L135) | INFO "Its manufacture date is missing…" every day; on 2030-01-01 also the installation warning; nothing from the manufacture date |
| Galvanic, no installation date | 2026-12-07; 2028-05-28 | info (L135) | INFO "Its installation date is missing."; on 2028-05-28 also WARNING 18 months from manufacture |
| Galvanic, no date at all | 2026-12-07 | two infos | both infos |
| Solid state, made 2000-01 (Q2 open) | 2026-12-07 | open question | nothing |
| Solid state, no manufacture date (Q4 open) | 2026-12-07 | open question | INFO "manufacture date is missing" |
| Unit with no cell entered (R10 open) | 2026-12-07 | open question | no box; "Cell 1/2/3: not entered" |

The three open cases (Q2, Q4, R10) are what the code does today. The tests that cover them are named "present behaviour, not decided (Q2, Q4)" and "(R10)" in `test/startup/home_cells_test.dart`. rules.md 2.9 lists them as open.

### 4. "At least" and "cannot be judged"
- An "at least" warning keeps the colour of its level and its text says "{level}, or higher: not decided yet." The widget test checks this.
- `CellAgeNotJudged` and each `cannotJudge` entry draw a neutral box: grey, help icon, "Cannot be judged: …". The widget tests check the style is null and the help icon is used.
- `notDecided` is not drawn on home (`showsAnything` is false; widget test).
- The new keys contain no "all is well" sentence. A cell with nothing to show draws nothing, not even its line (widget test plus the probe's empty days).
- None of the three can be read as "all is well". The one place where a card says nothing is R7 below, and that follows D40 (k).

### 5. The tests that name the requirements
- A script checked each quoted sentence against REQUIREMENTS.md, word for word:
  - `home_cells_test.dart`: `_endOfLife`, `_startsBefore`, `_twoLevels` and `_threeLimits` are found in L179; `_noManufacture`, `_staysWhileEmpty`, `_noManufactureInfo` and `_noInstallation` in L135; `_draft` in L32; `_onlyOne` in L165.
  - `home_screen_test.dart`: `_draftSentence` is found in L32 and `_translationSentence` in L38.
- The expected days come from `UnitsRepository.cell(...).dates`, and the numbers come from the shipped cell types file (`_shippedLevel`). No day or number is typed.
- The name of the CHK-19 test says it proves the home part only: "(the home screen: the checklist is milestone M5, the notification is the scheduler)".
- Gaps are listed under R1 and R2 and under S2.

### 6. rules.md 2.9
- Each sentence holds against the code: the repository reads the file at each read; installed means no removal date; the pairing goes through `levelKey`; "never dropped"; the neutral box; "not on home"; the line for a position with no cell.
- Both points of D45 (l) are there:
  - "No cell types file can hold a hardware condition on a level today: the decoder refuses it". I verified this: `shared_decoders.dart` L338 uses `const LimitPlace()` with hardware false, which gives `limitHardwareNotAllowed`.
  - The pairing is narrower than 2.4.4 when one quantity has two levels. This is true of the sheet (LV1, LV2, LV7, LV8: one level per quantity and cell type).
- It contradicts nothing in REQUIREMENTS.md.

### 7. The two notices
- **Draft notice (D44 (d)):** TX8 "Draft, not validated: do not use it for a dive", L32's own example. It is on the card of a unit whenever the repository's `showsDraftNotice` is true, under the name and model and above the cells, in orange with no level word (D32). The probe and `home_cells_test` show it on the shipped Sidewinder, a draft.
- **Translation notice (D44 (k)):** TX9 word for word, in the language shown. It is first on home, only when the application follows the phone into es, de or pl and the notice was not hidden. It is not shown in en or fr. Once hidden it does not come back (TX9 Shown, Q21).
- L38 is met within what TX9 and D44 (k) decide. Until task H, no screen can choose a language, so the case "es chosen in the settings, so no notice on home" cannot be reached yet.

### Faults run
I made no fault in the code. My lens is the texts and the domain, and the reviewers of the code run the faults of section 6. The probe above is my run-based evidence.

### Must be corrected before the merge
None.

### Should be corrected, can come later
- **S1 (content-drafter pass, before wave 4 reuses these texts for notifications):** in en, fr and es, "it reaches {limit} from its installation on {date}" and "…from its manufacture on {date}" read as "installed (or made) on {date}". The probe shows "12 months from its installation on 2027-11-20" for a cell installed on 2026-11-20. Put the date first, as de and pl already do: "Nearing its end of life: on {date} it reaches {limit} from its installation."
- **S2 (now or task H):** the PLAT-35 tests are named "in the colours of an info" (`home_screen_test.dart` L480), but they never check the style. Add `expect(box.style, same(info))`.

### Remarks
- **R1.** The test named "CHK-01c: the only unit is the default one" proves only the home part; the settings part belongs to task H. Say so in its name, as D45 (q) does for CHK-46.
- **R2.** The check "nothing the day before" in the CHK-43 test filters out boxes without a level style, so a neutral box on that day would pass. The R10 and Q2 tests would catch that fault.
- **R3.** In de, "Ihr Zelltyp" and "Ihr Herstellungsdatum" after a colon can read as the formal "Your". The meaning is still clear. Low certainty.
- **R4.** The description of `translationNotice` says "new wording", but the text is TX9 of the sheet.
- **R5.** The CHK-45 test moves the clock to 2026-07-28 for a cell installed on 2026-11-20 and gets a warning: the home screen shows age warnings before an installation date. A diver can only reach this with a future installation date, which part I's date field (`latest: today`, D43 (s)) prevents.
- **R6.** "(edited)" comes after the whole sentence, not next to the number. D44 (h) asks for "beside it".
- **R7.** A solid state sensor made in 2000 gets a card that says nothing about it on home: LV8 is open (Q2) and D40 (k) keeps open levels off home. No text says all is well, and the test is named as present behaviour. On a solid state sensor with no manufacture date, the L135 sentence "the warning from the manufacture date cannot be shown" assumes that such a warning exists, which is what Q2 asks. The content-drafter should put Q4 next to it on the sheet.

### Not checked
- The accessibility, the code faults and the wall test (other reviewers).
- The four themes for CHK-44 on real data.
- Translations of keys that state no domain fact, beyond the placeholder and number script.

### Clean-up
- My copy has no `build` or `.dart_tool` folder left. `/tmp/claude-1000/s/825097398976/scratchpad/rv-g-domain` holds 91 MB.
- I changed no file in the checkout or in the repository.

### Questions for Arnaud
None.

merge
