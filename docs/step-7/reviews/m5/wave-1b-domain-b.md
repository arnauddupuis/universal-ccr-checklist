## Domain check of task B, wave 1 (D86 (b)): the offer to redo the positive check

Nothing differs. All six points agree with their sources. The only domain value is the delay, 6 h. It is read from GR3 and matches REQUIREMENTS.md line 169. I found no premise of the task or of the map that is false. There are four remarks at the end. None of them blocks the merge.

### 1. What I checked
- **Commit:** `e2d596df8afe1f01ad4938c975c00d44b5155b5d`, read with `git show` and `git diff c6ec7f5 e2d596d`. I made no checkout and ran no test suite.
- **The diff:** 21 files. I read every line of these:
  - `lib/rules/redo_offer.dart`
  - `lib/ui/run/redo_offer_box.dart`
  - `lib/ui/run/run_screen.dart`
  - `lib/data/repositories/run_view.dart`
  - `lib/data/repositories/database_runs_repository.dart`
  - the five `lib/l10n/app_*.arb` files
- **The sources:**
  - `REQUIREMENTS.md` line 169
  - `docs/step-5/plan.md`: P27, P29, "Proposed defaults" (accepted on 2026-12-04), A12
  - `docs/step-7/decisions.md` D86
  - `docs/step-7/requirements-reading.md` CHK-28 to CHK-30
  - `docs/content/cell-types.md` GR3
  - `docs/content/sidewinder.md` R35 and R37
  - the generated `cell-types.json` and `sidewinder.json`
  - `lib/data/db/drift_local_database.dart` at the commit, for what writes `lastChangedAt`
- **Items:** 1 domain value (the delay, 6 h); 2 role rows (R37 positive, R35 negative); 4 keys × 5 languages = 20 texts; 6 points.

### 2. Totals
- **Domain value:**
  - The delay of GR3, `6 h`: **matches (requirement)**.
- **The two role rows:**
  - R37 "positive check": matches (source document only). The source is PRINTED PROTEC S1.13.
  - R35 "negative check": matches (source document only). The source is PRINTED PROTEC S1.11.
  - Neither sheet has a `## Validation` part, so both are drafts and not validated sources. This is not a validation.
- **Texts:**
  - English `redoOffer`: matches the requirement in meaning. It is a new wording, a draft.
  - fr, de, es, pl: the number and the unit agree with English. I judged only the numbers and units of these four.
- **Differs: 0. No source: 0.**

### 3. The points, one by one

**(1) The delay. Agrees.**
- **The path from the sheet to the screen:**
  - **The sheet:** `docs/content/cell-types.md` L172–178, "General rule GR3", "Value: 6 h".
    - Its origin is the REQ sentence "The offer appears after 6 hours by default …", plus ANSWER A12 c and ANSWER P29.
    - The line "Arnaud:" is empty, so the row is a draft.
  - **The generated file:** `cell-types.json`, `/generalRules/2`: `{"id":"cell-types.GR3", …, "value":{"number":"6","unit":"h"}}`.
    - The worktree's copy and the main checkout's copy have the same sha256, `9eb6994c…`.
  - **The rule:** `lib/rules/redo_offer.dart`.
    - `redoOfferDelayRule = 'cell-types.GR3'`.
    - `readRedoOfferDelay` → `_delayOf` maps `FormatUnit.hours` (`format_model.dart:280`, `hours('h')`) to `Duration(hours: count)`.
    - If the rule is absent, undecided or in another form, there is no offer. Nothing is defaulted.
  - **The repository:** `positiveCheckRowsOf(frozen.list, …, frozen.cellTypes)` in `database_runs_repository.dart`. The delay comes from the run's own frozen copy.
  - **The screen:** `run_screen.dart` `_askRedo` → `redoOfferAt`, then `RedoOfferBox.delayWords`.
- **No 6 and no 21600 in lib/ for it.** I searched `lib/` at the commit for `21600|hours: ?6|Duration\(hours|\b6 ?h\b|6 hours`.
  - The only hits are comments that quote line 169 or P29, and the arb descriptions.
  - The one other hit, `home_view_model.dart:253` `Duration(hours: 12)`, is older code that has nothing to do with this delay.
  - No added line of the diff holds a 6 outside a comment or a description.
- **What "6 h" becomes on the screen:**

  | Language | Number | Unit | Rendered |
  |---|---|---|---|
  | en | 6 | h | "6 h" |
  | fr | 6 | h | "6 h" |
  | de | 6 | Std. | "6 Std." |
  | es | 6 | h | "6 h" |
  | pl | 6 | godz. | "6 godz." |

  - The number is the file's, formatted exactly with the phone's decimal mark.
  - Each unit is an hour in each language. These five lines are the number and unit only.
- **Status:** matches (requirement). REQUIREMENTS.md L169 says "The offer appears after 6 hours by default".

**(2) From when it counts. Agrees.**
- **The sources:**
  - P29 (`plan.md` L253): "The 6 hours of the offer to redo the positive check count from the last change made in the checklist."
  - Arnaud accepted the defaults on 2026-12-04 (`plan.md` L221, "The defaults stand").
- **What the rule reads:**
  - It reads `view.head.lastChangedAt`, the "last time a field of the run was saved" (`run_view.dart`).
  - The database sets it on every write of the run: `_touch` and `_updateRun` in `drift_local_database.dart`, called by `saveStepState`, `saveStepTimer`, `saveValue`, `recordWarning`, the date and time, and the closing.
- **How it compares:** `now.difference(lastChangedAt) >= delay`.
- **Status:** matches (requirement, line 169) for the delay and matches (P29, accepted default) for the start of the count.
- **Edge:** "after 6 hours" is read as "6 hours or more". This is D86 (b), a decision of the main session that the decision itself calls "a presentation edge he can overrule". It is not a statement of Arnaud.

**(3) On which checklists. Agrees.**
- **The source:** line 169, "on every checklist that has a positive check".
- **The code:**
  - `positiveCheckRowsOf` keeps the rows that have a known `StepRole.positiveCheck` and that `rowApplies` does not exclude.
  - When no row is kept, it returns `const []`.
  - `redoOfferAt` then loops over nothing and returns null, so there is no offer.
- **The sheet:** `docs/content/sidewinder.md` L876–888, `#### R37`: `- Text: "Perform positive check. Check that cells maintain above 1.00"`, `- Role: positive check`, `- Origin: PRINTED PROTEC S1.13 "Perform positive check"`.
  - The only lines with `Role:` are L749 (negative check, R35), L887 (positive check, R37) and L946 (pre-breathe, R46).
- **The generated file:** I read both copies by script.
  - The worktree's `sidewinder.json`, generated on Dec 9, holds `sidewinder.R37 ['positiveCheck'] {"en": "Perform positive check. Check that cells maintain above 1.00"}`. It is the only row with that role.
  - The main checkout's `sidewinder.json` is older (Dec 6, different sha256) and has the same roles and texts for R35 and R37.
- **Status:** matches (source document only). The sheet is a draft.

**(4) Every sentence a diver reads. Agrees (English); four translations agree in numbers and units, with remarks.**
- **The English sentence:** `redoOffer` = "This checklist was last changed {delay} ago or more. The earlier ticks stay as they are. The positive check can be done again."
  - "last changed {delay} ago or more": from P29 and GR3, with the "or more" edge of D86 (b).
  - "The earlier ticks stay as they are.": the words of line 169.
  - "The positive check can be done again.": line 169, "We can offer to redo the positive check".
  - It gives no reason. It does not mention the negative check, oxygen or cave divers, and it gives no instruction. The text adds nothing that line 169 does not say.
- **"The earlier ticks stay as they are" is true of the code:**
  - `_redoGo` only sets `_redo = null` and `_redoAnswered = true`, then calls `_bringIntoView`. That function unfocuses and calls `Scrollable.ensureVisible` (`run_screen.dart` L510–522).
  - `_redoNotNow` only scrolls the list (`_keepPlaceWithoutTheOffer`) and clears the box.
  - Neither button calls a repository. No tick, state, value or time held is written.
  - The implementer reports that the UI test checks `runs.calls` is empty after "Go". I did not run it.
- **The buttons:** `redoGoToCheck` "Go to the positive check" and `redoNotNow` "Not now" are the words D86 (b) gives.
- **The translations:** I compared only the numbers and units with the English; the {delay} placeholder is kept in each.
  - fr "il y a {delay} ou plus … Les coches déjà faites restent telles quelles … Le test positif peut être refait": the same as the English, and no more.
  - de "vor {delay} oder mehr geändert … Die bisherigen Häkchen bleiben, wie sie sind … Der Positivtest kann erneut gemacht werden": the same, and no more.
  - es "hace {delay} o más … Las marcas anteriores se quedan como están … La prueba positiva se puede volver a hacer": the same, and no more.
  - pl "{delay} temu lub dawniej … Wcześniejsze zaznaczenia pozostają bez zmian … Test pozytywny można wykonać ponownie": the same, and no more.
  - None of the four mentions the negative check or oxygen.
- **Remark:** I cannot judge German or Polish idiom. "vor 6 Std. oder mehr geändert" may read awkwardly. de, es and pl are marked "to be reviewed by independent agents" (gate 1).

**(5) What the offer leads to. Agrees.**
- `_redoGo(redo.stepKey)`. The `stepKey` is the first row from `positiveCheckRowsOf`, which keeps only `StepRole.positiveCheck` rows.
- On the shipped list that is `sidewinder.R37` (role `positiveCheck`). It is not `sidewinder.R35` (role `negativeCheck`, sheet L749 "Role: negative check").
- Status: matches (source document only). The sheet is a draft.

**(6) Domain claims the task makes with no source. None found.**
- Every statement about the checks quotes line 169, P29 or the sheet, or concerns code (timers, "Run again" from D61 (h)).
- The implementer's text adds no claim about cells, oxygen or rebreathers.

### 4. Differences
None.

### 5. Remarks (no difference, for the main session)
1. **The count can start later than the diver's own last action.**
   - `lastChangedAt` is also moved by writes the diver does not make by hand: a timer end that the screen writes when it settles its timers (`saveStepTimer` → `_touch`), and `recordWarning`.
   - So the 6 h can count from the end of a timer, which is at most one timer's length after the diver's last action.
   - P29 says "the last change made in the checklist", and a saved timer end is a change of the run. I judge it consistent with P29. Whether such writes count is a point of interpretation; it is not a domain value.
2. **The "or more" reading of "after 6 hours" is D86 (b).** It is not a statement of Arnaud.
3. **The main checkout's `assets/checklists/sidewinder.json` is stale.** It dates from Dec 6, before the sheet change of 2026-12-09. The worktree's copy is current. Roles R35 and R37 are the same in both.
4. **The two sheets are drafts.** `cell-types.md` and `sidewinder.md` have no `## Validation` part. `docs/content/VALIDATIONS.md` does not exist. So no fingerprint could be checked.

### 6. Scripts
- `python3 -I -B tools/content/sheet.py check docs/content/cell-types.md`: no output, exit 0.
- `python3 -I -B tools/content/sheet.py check docs/content/sidewinder.md`: exit 0. The output is info lines only (check 12 for M1 to M10, check 17 for Q9).
- `git diff --stat e2d596d HEAD -- docs/content REQUIREMENTS.md docs/step-5/plan.md`: empty, so the sources are the same at the commit and on main.
- An inline Python read of the generated JSON (GR3 value, and every row with roles), on both the main checkout and the worktree. The output is quoted above.
- `sha256sum` of the generated files: cell-types.json is the same in both, sidewinder.json differs (main is stale).
- `git grep` at the commit for written delays.
- I compared the sheet with the JSON by eye, on the quoted lines.
- `tools/gate.py` and `tools/check.sh` were not run, as the task says.

### 7. Not checked
- Whether the tests pass; I ran no suite.
- The four pictures.
- The work of the "FOR THE DEVICE TESTER" steps on a phone.
- German and Polish idiom.
- The rest of the two sheets beyond R35, R37, R46 and GR3, since they are out of this task's scope.

### Questions for Arnaud
None.
