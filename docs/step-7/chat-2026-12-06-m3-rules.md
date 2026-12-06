# The chat of 2026-12-06 on the questions that the rules of M3 leave

Arnaud answered J1, J2 and J4 of `docs/step-7/questions-for-arnaud.md` in the file (commit `482e12f`). The main session then asked three cases of J1 back and proposed three sentences for REQUIREMENTS.md; he answered in the chat. This file keeps both messages whole. Nothing here is a decision by itself: the list of questions and REQUIREMENTS.md record them.

## What he was asked (the part of the message of the main session that he answered)

```
Before I change REQUIREMENTS.md, your answer to J1 leaves three cases open:

- J1 (a). "At least 3 minutes" for the positive check: is it always 3 minutes, or the duration each checklist gives for its positive check? Today the Sidewinder and the FX CCR both give 3 minutes.
- J1 (b). The Sidewinder negative check stops at 60 seconds, a maximum. If it is stopped at 40 seconds, is that a warning too?
- J1 (c). A pre-breathe stopped at 3 minutes of its 5: a warning too?

A test where you did not start the timer has no recorded time, so it raises nothing; only a timer stopped early does.

Then three sentences for REQUIREMENTS.md, each for a yes or a correction:

- S1 (J1). "A timed test stopped before its duration is recorded and is a warning. A positive check held for less than 3 minutes is a critical warning." I will adjust this one to your answers to (a), (b) and (c).
- S2 (J2). "A sensor that reads 0 mV is a critical warning, for a galvanic cell and for a solid state sensor, in air and in oxygen: the possible causes (lack of power, faulty wiring, sensor failure, reversed polarity) are all life threatening." My question was only about a solid state sensor in air; I read your answer as covering every 0 mV reading. Say so if that is too wide.
- S3 (J4). "A cell without an installation date gets a warning that says so. It is an info (blue): if the cell is too old, the linearity check will show it."
```

## His answer (chat, 2026-12-06)

```
J1 a. The question asked for 3 minutes so I answered with that use case in mind. The correct wording of my sentence is "For the specific case of the positive check, if it is not held for at least the time defined by the checklist, it is critical."
J1 b. No, for positive and negative checks if the time defined by the checklist is not reached it's critical.
J1 c. Yes warning for pre-breath (as I said many times, for the vast majority of CCR divers the pre-breath phase is done just before entering water and we don't have our phones at that time).

S1. Yes (adjusted with my answer to J1 a)
S2. No, I answered your question only and my answer only applies to solid state sensor. I did not mention galvanic cells in my answer. You were asking about solid state sensors and I answered **that** question.
S3. Yes
```

## What REQUIREMENTS.md got from it (2026-12-06)

- "Timed steps", after "The time a test was really held is recorded.": "A timed test stopped before its duration is recorded and is a warning; this includes the pre-breathe. For the positive and negative checks, if the time defined by the checklist is not reached, it is a critical warning." (S1 with his answers to J1 (a), (b) and (c).)
- "O2 cells", solid state sensors: "When a solid state sensor reads 0 mV in air, it is a critical warning: the potential causes are multiple (lack of power, faulty wiring, sensor failure, reversed polarity, etc.) but are all life threatening." (The question J2 with his own answer to it, and nothing wider: he refused S2.)
- "O2 cells", the dates of a cell: "A cell without an installation date gets a warning that says so. It is an info (blue): if the cell is too old, the linearity check will show it." (S3, his yes.)
