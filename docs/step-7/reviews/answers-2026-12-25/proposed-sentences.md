<!-- Written on 2026-12-25 by a documenter (decision D130 (d)). Nothing here is in REQUIREMENTS.md: each sentence waits for Arnaud's yes, or his own words. -->

# Sentences proposed for REQUIREMENTS.md, from the answers of 2026-12-25

These sentences come from your answers FU1 to FU11 of 2026-12-25 (`docs/step-7/questions-for-arnaud.md`, "Follow-ups to your answers of 2026-12-23"), read one by one in `check-of-the-readings.md` of this folder. Each says only what your answer says, for the case the question asked. Where the check gives a narrower reading, the narrower reading is used. None of them is in REQUIREMENTS.md. Each waits for your yes, or your own words.

Each entry gives: the line of REQUIREMENTS.md it concerns, where the sentence would go, the sentence, and your words with the label of the question. Line numbers are those of REQUIREMENTS.md after your "all yes" to W13 to W38 was written in (2026-12-25). That change added no line, and no sentence here adds a line.

What waits for one of the follow-ups FU12 to FU18 is not proposed: it is listed at the end, under "Wait for a follow-up".

One answer is enough: "all yes", or "all yes but W.. and W..", with your words for those.

## W39. Extra decimals (FU9, beside W27)

- Line 78: "- an **answer**, which has a type."
- Where: added at the end of line 78, after W27 ("A number typed with something around it … is refused and a message is shown.").
- Sentence: `In a field that takes 2 decimals, a number typed with more decimals is accepted with no message: the extra decimals are dropped, cut and not rounded (10.2399 is kept as 10.23).`
- Your words, U3: "Refuse and show a message. The exception is the correclty formatted number with 2 decimal, we should just silently drop the extra decimal and accept the value." FU9: "yes"
- Fields that take 1 decimal or none are not in this sentence: your words and the example name a field that takes 2.
- Yes, or your words?

## W40. A timer stopped by an abort (FU11)

- Line 92: "A timed test stopped before its duration is recorded and is a warning; this includes the pre-breathe. For the positive and negative checks, if the time defined by the checklist is not reached, it is a critical warning."
- Where: added at the end of line 92, right after "it is a critical warning."
- Sentence: `The exception is the record of an aborted checklist: for a timer that the abort stopped, the time held is recorded, with no warning.`
- Your words, FU11: "b (the checklist was aborted, so we don't know if the timed check would have completed. The fact that the diver abort the checklist is a strong indication that he knows that his CCR is not safe to dive)."
- A timer that you stopped yourself before the abort, and a timer stopped when the checklist is completed, are not in this sentence: line 92 still applies to them.
- Yes, or your words?

## W41. Two of three cells entered (FU3, beside W33)

- Line 137: "The user chooses 3 or 4 cells when creating the unit, and with 4 the checklist shows a fourth millivolt blank." W33 is now at the end of this line.
- Where: added at the end of line 137, after W33.
- Sentence: `When two of the three cells of a unit are entered, the application warns that cells of the unit are not entered: it is a warning (orange).`
- Your words, R10: "a) yes. b) critical." FU3: "warning"
- "(orange)" is the colour of a warning in line 89; your yes would confirm it.
- Other counts (one of three, or a unit of four or five cells) are not in this sentence: they wait for FU14.
- Yes, or your words?

## W42. The 75% is a level of each cell type (FU6 (a))

- Line 142: "  - **linearity health** (optional)." W31 and W32 are now at the end of this line.
- Where: added right after "**linearity health** (optional).", before W31.
- Sentence: `The 75% of the linearity is a level of each cell type (one for galvanic cells, one for solid state sensors), and the user can edit it.`
- Your words, F14 (a): "a) a level that each cell carries and can be edited by the ser." FU6 (a): "(a) each cell type (my mistake sorry)."
- "each cell type" comes from FU6 (a); "the user can edit it" comes from F14 (a), which FU6 corrected only on "each cell".
- Yes, or your words?

## W43. Two levels of one reading (FU4 (3), beside W31)

- Line 142, as W42.
- Where: added at the end of line 142, after W32.
- Sentence: `Two levels of one reading may not have the same number: for levels judged below a bound, a critical level must be below the warning level.`
- Your words, FU4: "3) No, a critical level must be lesser than the warning level (worst case if warning is set to 9 mV, critical has to be set to 8.9 mV)."
- Not in this sentence: whether such a number is refused or accepted with a warning (FU15 (a)); levels judged above a bound; an info level against the others; whether 8.9 mV is the closest number allowed or only an example.
- Yes, or your words?

## W44. A level set to 0, and no largest age (FU4 (1) and (2))

- Line 142, as W42.
- Where: added at the end of line 142, after W43.
- Sentence: `A level set to 0 mV or 0 months is accepted with a warning: 0 is bad (0 mV is a completely dead cell). There is no largest age, in months or in years.`
- Your words, FU4: "1) Accepted with a warning. 2) 0 is bad (0 mV is a completely dead cell), no largest age (age for cells is more an indicator than a definitive value, the mV range and speed of increase are the real important data)."
- The question named 0 mV and 0 months. 0 years and a linearity level of 0% are not in this sentence: they wait for FU15 (b).
- Yes, or your words?

## W45. No warning from the manufacture date for a solid state sensor (FU6 (b))

- Line 151: "Solid state sensors can last many years. No manufacturer gives a lifetime (`docs/step-3/report.md`, 4.7). People are talking about 15 years, that is ridiculous: we start with a 5 year limit, counted from the date of installation. A solid state sensor past its limit is a warning."
- Where: added right after "A solid state sensor past its limit is a warning."
- Sentence: `A solid state sensor has no warning from its manufacture date.`
- Your words, F14 (b): "no (it shoud be 5 years to remain consistent)". FU6 (b): "b"
- The blue info of a missing manufacture date is not in this sentence: it waits for FU16.
- Yes, or your words?

## W46. The installation date of a cell created for a past checklist (FU1)

- Line 170: "If no cell is recorded for that date, the value is recorded and the cells are created on demand (obviously the unit had cells at that time)."
- Where: added at the end of line 170.
- Sentence: `The installation date of a cell created this way is one of the things the diver types.`
- Your words, R14: "Type the info with pre-filled data from the installed cells." FU1: "yes"
- The removal date of such a cell is not in this sentence: it waits for FU13.
- Yes, or your words?

## W47. The age of a cell on a past checklist (FU2)

- Line 170: "A checklist dated in the past: its millivolts belong to the cells that were installed at that date."
- Where: added at the end of line 170, after W46.
- Sentence: `For a paper checklist typed by hand after the day it is dated, the age of a cell is judged on the date written on the checklist, not on the day it is typed.`
- Your words, R4: "yes it does". FU2: "a"
- A scanned checklist is not in this sentence: the question named a checklist that you type.
- Yes, or your words?

## W48. When a checklist is "a past checklist typed by hand" (FU8)

- Line 172: "They are not shown when a scanned sheet or a past checklist typed by hand is validated: it is a past sheet."
- Where: added right after "it is a past sheet."
- Sentence: `A checklist is a past checklist typed by hand as soon as its date is changed to an earlier day.`
- Your words, FU8: "a"
- This sentence is for the two closing lines of line 172 only. A date changed back to the day it was started, and the reminder lists after such a checklist, wait for FU18.
- Yes, or your words?

## W49. An abort after some readings (FU7, beside W36)

- Line 173: "An aborted checklist is kept in the history and is immutable like a completed one." W36 is now at the end of this line.
- Where: added at the end of line 173, after W36.
- Sentence: `A checklist aborted after some readings are typed also records the warning for the age of the cells that have no reading yet.`
- Your words, R16: "Yes it should carry it". FU7: "yes"
- The blue infos of a missing installation date or manufacture date of those cells are not in this sentence: they wait for FU17.
- Yes, or your words?

## W50. A checklist that the application cannot judge or cannot read (FU10)

- Line 174: "When a checklist has a critical warning, the final confirmation says so and offers "Aborted / Do not dive" first. The application still never blocks: the diver can complete the checklist."
- Where: added at the end of line 174.
- Sentence: `The exception is a checklist that the application cannot judge or cannot read: it can only be aborted or cancelled.`
- Your words, FU10: "b"
- Yes, or your words?

## Wait for a follow-up

These sentences are NOT proposed now. Each depends on a follow-up that you have not answered yet (`questions-for-arnaud.md`, "Follow-ups to your answers of 2026-12-25").

1. **FU12: W30 and FU5.** W30 ("On a unit of another model than the Symbios, the solid state sensor is offered …") is held. A sentence for FU5 (a solid state sensor on a Sidewinder that reads below 9 mV in air) waits too: FU12 asks whether a Sidewinder offers a solid state sensor at all.
2. **FU13: FU1.** The removal date of a cell created for a past checklist.
3. **FU14: FU3.** The level for a unit with one of its three cells entered, and for units of four or five cells.
4. **FU15: FU4.** Whether a number that makes two levels equal is refused or accepted with a warning; whether 0 is bad for an age in years and for the linearity limit.
5. **FU16: FU6.** Whether the blue info of a missing manufacture date is shown for a solid state sensor (Q4 of the cell types sheet).
6. **FU17: FU7.** Whether the record of an aborted checklist carries the blue infos of a missing installation date or manufacture date of the cells with no reading.
7. **FU18: FU8.** A date changed to an earlier day and then back; the reminder lists after a past checklist typed by hand.
