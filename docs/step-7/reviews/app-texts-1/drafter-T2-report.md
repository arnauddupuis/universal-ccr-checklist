# Texts wave, drafter T2: report

Saved by the main session on 2026-12-24 from the result of the run wf_cf57fea1-b1b, whole. Branch texts-fragments-T2, last commit 22370aa, 120 blocks.

## Texts to look at

- TX100 settingsNotKept: this text is also shown under the three choices of the end of a timer. The comment of PhoneSettingsViewModel says a choice there that could not be kept stays applied until the screen closes, but the text says it will be lost when the application closes. I could not tell which one is true.
- TX105 settingsMeasurementNote: it carries units (bar, feet, pounds (lb)). It says 'In this version' where REQUIREMENTS.md line 37 says 'In the first version', and it leaves out 'even for people using imperial units'. Its @description calls it 'shortened'.
- TX115 settingsRemindersText: the text is fine. Its @description quotes REQUIREMENTS.md line 179 as 'when the galvanic cells are nearing', but the line now says 'when the cells are nearing'. The block cites the current sentence.
- TX122 settingsRemindersSettingsFailed: it gives the path of Android as Apps, then CCR Checklist, then Notifications. Its @description says 'Apps' was not seen on a picture and the device-tester must confirm it.
- TX128 to TX132 (settingsTimerEndSilencedSound, settingsTimerEndSilencedVibration, settingsTimerEndSilencedBoth, settingsTimerEndSoundGiven, settingsTimerEndImportanceLowered): they describe what the application reads about the alert channels of Android. These are statements about Android behaviour, sourced only in their @descriptions (decision D117 (b), k14-research, uiux F6.29).
- TX136 settingsRedoDefault: the {delay} is the number of rule GR3 (6 h in docs/content/cell-types.md) with its unit.
- TX145 levelsIntro: it states rules of the application: only the number can change, a change applies at once to the cell warnings and to the next checklist, and a checklist in progress keeps its levels (decisions D40 (h), (i), D56 (h)).
- TX155 to TX166 (levelsAtOrAbove ... levelsBelowYears): these are level conditions. They carry units (months, years) and give a number through a placeholder.
- TX167, TX168 levelsFartherThan, levelsAtOrFartherThan: code paths kept as guards. No level of docs/content/cell-types.md is a tolerance today.
- TX169, TX170, TX186, TX187, TX189 to TX192 (levelsValueMillivolts, levelsValuePercent, levelsNumberLabelMillivolts, levelsNumberLabelPercent, levelsSuffixMonths, levelsSuffixYears, levelsSuffixMillivolts, levelsSuffixPercent): these texts are or carry a unit (mV, %, months, years).
- TX175 levelsPartNotEditable: 'Set by the linearity worksheet: it cannot be changed for now.' Its @description ties 'for now' to question F14 (a) being open (decision D40 (i)).
- TX195 levelsNumberTooManyDecimals: its {count} is a constant of the code (levelTypedDecimals = 2, decision D21), not a value read from a sheet.

---

I wrote both fragment files (fragments 04 and 05, 120 blocks). Each text is copied from app_en.arb by script and matches it exactly. The checker's only failure comes from the other drafters' numbers being missing. Everything is committed on branch texts-fragments-T2. Nothing was validated.

**Fragments**
- docs/step-7/reviews/app-texts-1/fragments/04-settings.md: 58 blocks, TX83 to TX140.
- docs/step-7/reviews/app-texts-1/fragments/05-levels.md: 62 blocks, TX141 to TX202.
- Each block has the number and key given by plan.json, in its order. Each has a Key line, the Text, its origins, a Shown line, one Placeholder line per argument and an empty Arnaud line. The files hold nothing else.
- Each Shown line starts with "Settings:" or "Levels:".

**What the checker printed on my scratch sheet**
I set up the scratch sheet like this: a copy of docs/content, with the part "## Interface texts" inserted before "## Questions for Arnaud" and "Last numbers" set to TX202 Q27. I ran this from the worktree root, so the checker read REQUIREMENTS.md, questions-for-arnaud.md and lib/l10n/app_en.arb from the repository.
- Command: `python3 -I -B tools/content/sheet.py check <scratch>/content/app-texts.md`, exit code 1.
- Six info lines from check 17 on Q2, Q3, Q4, Q11, Q14 and Q24, all blocks already in the sheet: "a sentence that this answered question quotes is not in REQUIREMENTS.md; the quote is kept as the record of what he was asked".
- One failure: "check 7.not-every-number [# Content sheet: Application texts]: TX: the numbers used and removed are [1..19, 83..202], not every number from 1 to 202". This is only the hole TX20 to TX82, the other drafters' blocks.
- No other failure. The keys were found in app_en.arb, the REQ quotes passed, and so did ANSWER GENERAL R17, R18, R11 and U11.
- `python3 -I -B tools/content/sheet.py view` on the scratch sheet ran with exit code 0.

**My comparison script**
- `compare.py <root>`: for each block it checks the number, key and order against the plan, the Text against app_en.arb character for character, and the Placeholder names against the arguments of the ICU message and the "placeholders" of the @key.
- Output: "blocks 120 differences 0", exit code 0.
- Its first version reported TX189 and TX190 wrongly: its naive parser read the plural forms {month} and {year} as arguments. I fixed the parser, not the blocks.

**Origins**
- PROPOSED: 116 blocks.
- No PROPOSED, REQ only: 4 blocks.
  - TX101, TX102, TX103 cite REQ "a setting, Metric or Imperial." (line 37).
  - TX123 cites REQ "End of a timer:** the application shows it, vibrates and plays a sound; this behaviour can be modified in the settings." (line 92). The two asterisks are part of that line, as in TX1.
- A REQ origin: 41 blocks. Apart from the 4 above, each REQ is the sentence that asks for the text. The lines cited are 165, 37, 38, 92, 139, 146 to 150, 169 and 179, each checked in the current REQUIREMENTS.md.
- An origin from his words: 8 blocks, each also PROPOSED (his answer asks for the text, it does not give it).
  - ANSWER GENERAL R17: TX124 to TX127.
  - ANSWER GENERAL R18: TX135, TX138.
  - ANSWER GENERAL U11: TX140.
  - ANSWER GENERAL R11: TX202.

**Keys whose place in the code I could not find:** none. All 120 were found under lib/ui/settings and lib/ui/levels. Three keys are also shown elsewhere, and their Shown lines say so: settingsMeasurementHeader, settingsMetric and settingsImperial also appear in the dialog of lib/ui/settings/start_system_choice.dart. That dialog opens from the Start buttons (RunStartRows) of the home screen and of the screen of a unit, while Metric or Imperial is not chosen.

**Texts to look at:** listed in texts_to_look_at; none was changed. The ones that need a decision:
- **TX100 (settingsNotKept):** the same text is shown under the end-of-timer choices. There the code comment says a choice that could not be kept stays applied until the screen closes, while the text says until the application closes. I could not settle which is true.
- **TX105 (settingsMeasurementNote):** it shortens REQUIREMENTS.md line 37 ("In this version" instead of "In the first version", and the end of the sentence is dropped).
- **TX122 (settingsRemindersSettingsFailed):** "Apps" in the Android path is still to be confirmed on a device.

**What I could not source**
- The @description of settingsRemindersText quotes REQUIREMENTS.md line 179 with words the line no longer has ("galvanic cells"); I cited the current sentence.
- The statements about Android in TX128 to TX132 rest only on their @descriptions. No sentence of REQUIREMENTS.md gives them.
- I wrote no diving fact.

**Commits:** 22370aa "Texts wave, T2: the fragments 04 (settings, TX83 to TX140) and 05 (levels, TX141 to TX202)…", on branch texts-fragments-T2, cut from eb1923e.

**git status --short:** empty. The scratch folder /home/arnaud/.claude/jobs/1e84495a/tmp/texts-T2 is deleted.

**Questions for Arnaud:** none.
