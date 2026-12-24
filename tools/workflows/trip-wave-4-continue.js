// Copyright 2026 Arnaud Dupuis
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

export const meta = {
  name: 'trip-wave-4-continue',
  description: 'The trip build, wave 4 (the one correction round and the test of the outcomes), after the usage limit cut its five implementers on 2026-12-08: each task of args.tasks is finished in its worktree by an implementer that continues the one that was cut (it reads the commits, runs the check, goes through the list item by item), then read by ONE reviewer. All on Opus 5.5.',
  phases: [
    { title: 'K1', detail: 'the repository and the layer: a cell date corrected during a run is refused, the seam says what the age of a cell in a record is, a row of undecided kind stops a completion, the tests of the surviving faults' },
    { title: 'K2', detail: 'the run screen: the queue that can drop a stop, the stale read, the double touch, the pending opening keeps its row, the header rows of a record, the line under the cell ages of a closed run, the tests and the accessibility the reviews ask' },
    { title: 'K3', detail: 'the parts and the alerts: a failed write of an end, the touch at a cold launch, the device phases that must fail, the ticker in the background, the tests of the surviving faults' },
    { title: 'K4', detail: 'the closing, the entry points, the history: a refusal that outlives its cause, the lines of a completion, the heading of the warnings, one French word, the history when the unit cannot be read, the tests and the texts' },
    { title: 'X', detail: 'integration_test/outcomes_test.dart: one run completed, one aborted, one cancelled, through the screens of the application as it starts' },
    { title: 'Review', detail: 'one reviewer per task, as each ends' },
  ],
}

// args: { main, tasks, left }: tasks is a list among "k1", "k2", "k3", "k4", "x";
// left gives, per task, what the implementer that was cut left:
// { worktree, branch, commit, commits, uncommitted }.
// Decision D67 (d): the five at the same time, cut from main once wave 3 is
// whole on it (G, E, H and C merged), each read by ONE reviewer.
//
// THE INVENTORY OF THIS ROUND, AND WHAT IT LEAVES OUT. Every item below was
// collected from decisions D62 to D67 of docs/step-7/decisions.md, the
// reviews and reports of docs/step-7/reviews/m5/ (waves 1, 2 and 3) and
// docs/HANDOFF.md ("RESUME HERE", point 5), and checked against main (and
// the branch of task C) on 2026-12-08.
//
// (1) LEFT OUT, because a decision or a review puts it AFTER THE TRIP:
//   1. The items of D62 (g) (a test that stop() waits for a pass; a failed
//      launch of the gate test of M4 stops what it started; the Linux gate
//      test and an alarm not set again; the comments that name the probe of
//      wave 1; a stale comment of the seam of the deletions): D67 (e).
//   2. docs/step-7/reviews/m4/wave-4-last-round-review-j.md, "Should" 1 to 5
//      (headed "Thursday round, D62 (g)": the count of passes, a change
//      signal that fails or closes, two comments, a second time zone in
//      tools/check.sh, the texts for the content-drafter): with D62 (g),
//      D67 (e).
//   3. Task K of M4: D67 (e).
//   4. The texts of the trip build on docs/content/app-texts.md (one
//      content-drafter, two domain-checkers), with the French word of D67
//      (c) on the sheet, which key holds TX7 (closingAbortedOutcome or
//      historyOutcomeAborted: wave-3-review-c-outcomes.md, "Should" 5;
//      -c-design.md, "FOR WAVE 4"), the critical line that says "critical
//      warning" twice (-c-design.md, "Remarks"): D67 (e).
//   5. The screen cases that wave-3-review-c-design.md, "Should" 5, asks for
//      (the refusal, not judged, could not be saved, timers not saved, the
//      end states of the dialogs, the busy states): D67 (e) ("beyond the
//      tests of its findings").
//   6. D65 (o): "keep going" chosen after a long absence records the whole
//      time since the start (with the gate of M6); an abort before any
//      reading records no warning of the age of a cell
//      (wave-2-review-r-judgement.md, "should" 4; with the gate of M7).
//   7. D65 (p): the text of the Play policy on exact alarms
//      (wave-2-review-a.md, "Should" 5).
//   8. wave-2-review-r-data.md S6 (_warningOfRow and _appText throw on a
//      recorded cause they do not know): "after the trip".
//   9. wave-2-review-r-judgement.md, "should" 6 (one place for the tick
//      logic) and 7 (a failed step and a short timer on one answer):
//      "After the trip".
//  10. wave-2-review-s-state.md, "Should" 6 (a failed read removes the
//      list, P8): "after the trip, unless D44 (e) is revisited".
//  11. wave-1-review-l-rules.md, "Should" 2 (a sub-step with its own tick,
//      G21; sub-steps are cut by D61 (k)) and 5 (BigInt.one): "after the
//      trip".
//  12. wave-1-review-w.md, "Should" 3 (cell_position stored with each value
//      and the history table): "M7 history, after the trip".
//  13. wave-1-review-z.md, "After the trip": a cell name in
//      RunWorksheetLine; a narrower save outcome type.
//  14. The checks by hand of the gate reviews of M6 (FIELD-09, FIELD-41 by
//      wave-1-review-t.md, "Should" 2; FIELD-42 by wave-2-review-p-domain.md,
//      "Should" 3): with the gate review of M6, after the trip (HANDOFF,
//      RESUME HERE, point 1: no gate before its full review after the trip).
//
// (2) ALREADY DONE, checked on main or on the branch of C:
//   1. The settings key of the place where a run was left, and CHK-27
//      across a new State and a new object of the places (D65 (k);
//      wave-2-report-s.md, "Changes needed" 1; -review-s-state.md "Should"
//      5; -review-s-domain.md "Should" 2, second part): G, second part
//      (lib/ui/run/run_places.dart, test/ui/run/run_places_test.dart).
//   2. The screen kept on under the sheets and dialogs of the run (D65 (g);
//      wave-2-review-s-a11y.md "Should" 1): G, second part
//      (test/ui/run/run_awake_under_test.dart).
//   3. The keys of the worksheet fallback (wave-2-review-s-state.md "Should"
//      1): G, second part (test/ui/run/run_worksheet_fallback_keys_test.dart).
//   4. The sentence of the units setting and its seam constant (D65 (f);
//      D66 (d)): G, second part (unitsSettingNotChosenKey in run_view.dart;
//      test/ui/run/run_units_setting_test.dart).
//   5. openRunUnlessOnTop gives way to openRun (D66 (e), E;
//      wave-3-review-e.md "Should" 5): removed in f6c61ca.
//   6. Two openings of one run before the first frame (wave-3-report-g.md
//      and -g-part-2.md, "FOR WAVE 4"): corrected in openRun by the round on
//      E (D67 (a); wave-3-round-report-e.md, "Decisions taken" 1).
//   7. Metric or Imperial asked before the first start
//      (wave-2-review-r-judgement.md "should" 5; D65 (f)): E.
//   8. The real Sidewinder list at 200% (D65 (n), S;
//      wave-2-review-s-a11y.md "Should" 5, third point): G, the six real
//      cases (wave-3-review-g.md, "Remarks").
//   9. The tests "beforeClosing waits for the queue" (S3) and "one holder
//      for the life of the screen" (K1) of wave-2-review-s-state.md
//      "Should" 2: G (test/ui/run/run_join_test.dart).
//  10. The spoken label of the dash of a computation not done
//      (wave-2-review-s-a11y.md "Should" 6): P (worksheetNotComputed in
//      lib/ui/run/parts/worksheet_part.dart).
//  11. The wall against an import of lib/rules/timer_model.dart and the
//      names rowTimerOf, settleTimers, timersAtClosing in lib/ui (D64 (d),
//      first part; wave-1-round-2-review-z.md "Should" 4): G
//      (test/ui/run/timer_model_sources_test.dart).
//  12. The export of the timer model with its hide list
//      (wave-1-round-review-z.md, "Thursday"): run_view.dart, and its test
//      in test/data/repositories/run_seams_contracts_test.dart.
//  13. The stale "L may add DataArea.runContent" in the doc of changes()
//      (wave-1-round-review-z.md; wave-1-round-report-z.md): no longer in
//      runs_repository.dart.
//  14. The comments of run_view.dart:180, run_row_parts.dart:18-20, the
//      contract M4 and the reading of D61 (i)
//      (wave-1-round-2-review-z.md "Should" 1 to 3): D64 (a), (b).
//  15. TimerAlert equality ignores body (wave-1-review-z.md, Z12): body is
//      compared (lib/ui/common/timer_alerts.dart).
//  16. The worksheet of a record draws the typed millivolts
//      (wave-2-review-p.md "Should" 4; D65 (h)): H.
//  17. A worksheet warning counted twice (wave-2-review-r-judgement.md
//      "Should" 1; D65 (i)): C and H read the slots whose atThisRow is true.
//  18. One alert call at a time per slot (wave-2-review-p.md, "FOR THE NEXT
//      WAVE", A): StartedTimerAlerts serialises its calls (_serial).
//  19. The tests of the parts name FIELD-09 and FIELD-41
//      (wave-1-review-t.md "Should" 2; HANDOFF point 5):
//      test/ui/run/parts/timed_step_part_test.dart.
//  20. The model's time held fed to judgeRun on R35, R37, R46
//      (wave-1-review-t.md "Should" 4): test/data/repositories/
//      runs_repository_test.dart.
//  21. "Keep going" before an end that is saved records the duration
//      (wave-1-review-t.md "Should" 3): D64 (c) (the choice passed to the
//      phase, the start and the stop) and the join that writes each end.
//  22. A test of a unit whose cell was changed before the run
//      (wave-1-review-l-closing.md "Should" 1): D63 (b).
//  23. The timer fallback line (wave-2-review-s-domain.md "Should" 3,
//      "needed only if P's part does not ship"): P's part ships.
//  24. The closed state of the run screen (wave-2-review-s-domain.md
//      "Should" 4): D65 (l).
//  25. The alerts of a timer stopped by the first touch of the big button
//      (wave-3-review-g.md "Should" 6): D66 (a), built by C (the running
//      timer dialog; cancelAll after the closing).
//
// (3) WHERE TWO SOURCES DISAGREE, AND WHICH ONE THIS BRIEF FOLLOWS (order:
// REQUIREMENTS.md, decisions.md with a later decision over an earlier one,
// the reviews, the plan and the maps):
//   1. docs/HANDOFF.md, RESUME HERE, point 5, puts D62 (g) and the "should"
//      of reviews/m4/wave-4-last-round-review-j.md on Thursday; D67 (e)
//      puts D62 (g) and task K after the trip. Followed D67 (e).
//   2. HANDOFF point 5 also puts on Thursday the "should" of wave 1 and of
//      reviews/requirements-w9/; D67 (d) does not name them, and no
//      decision puts them after the trip. Included, each in the task that
//      owns its files and after the items that D67 (d) names; their edits
//      of documents are in (4).
//   3. D65 (n) names five surviving faults of R; wave-2-review-r-judgement.md
//      "should" 2 and -r-domain.md S2, S3, S4 name more. Included after the
//      five, K1 items 14 to 16 and 25.
//   4. D65 (n) names "the tests of its six surviving faults" for P;
//      wave-2-review-p-domain.md "Should" 1 and 2 ask more of the same
//      tests. Included in K3 items 5 and 6.
//   5. wave-2-review-p.md "Should" 3 (an inexact schedule counted as an
//      alert set) against wave-2-review-a.md "FOR THE NEXT WAVE" ("inexact
//      is never returned"), and D65 (n) does not keep it: left out.
//   6. wave-2-review-r-data.md S2 offers "give no age and no dates, or say
//      that they are today's"; D65 (h) says the repository gives in a
//      record "only what the run stored". Followed D65 (h) (K1 item 2).
//   7. wave-2-review-r-data.md S1 offers a refusal by the layer or a view
//      that places a stored value by its stored cell; D61 (a) says "cells
//      cannot be entered while a run is in progress". Followed the first
//      (K1 item 1).
//   8. wave-3-report-h.md keeps the head of a record with the header rows
//      on purpose; wave-3-review-h.md "Should" 4 and D66 (e) ask to drop
//      the repetition. Followed D66 (e) (K4 item 19).
//   9. wave-3-review-g.md "FOR WAVE 4" says a cancel goes through
//      beforeClosing; wave-3-report-c.md, section 6, point 5, says it does
//      not (the stub's doc; fault F22). Followed the code of C; no item;
//      X is told.
//  10. wave-3-review-c-domain.md, question 1 (an "at least" critical
//      warning and the order of the buttons): D67 (b) decides it; no item.
//      Its question 2 (the French word): D67 (c) decides the draft (K4
//      item 6) and sends the question to the sheet, after the trip.
//  11. wave-3-review-e.md "Should" 4 offers one instant or a provider of
//      the clock in lib/app.dart; the round keeps lib/app.dart out of
//      every task. Followed "one instant" (K4 item 5).
//  12. wave-3-review-e-domain.md "Should" 2 (Metric or Imperial asked
//      before a start that the cells will refuse): the review says that no
//      source decides the order and leaves it to the main session; no
//      decision takes it. Left out.
//  13. map-m7.md, E.2 ("already closed: open /run/record") against the brief
//      of C: C followed its brief (wave-3-report-c.md, section 6, point 1).
//      No item.
//
// (4) ITEMS THAT NO ONE TASK CAN TAKE:
//   1. Documents: docs/content/FORMAT.md line 550 (the sentence for D63 (a):
//      wave-1-round-report-l.md, "What I did not do"; -round-check-l.md,
//      "Remarks"), docs/content/FORMAT.md 570-571 and
//      docs/step-7/checklist-format.md 385 and 793
//      (reviews/requirements-w9/review.md "Should" 2; check.md "Should" 3),
//      the quote of D61 (g) in rules.md section 10 (wave-1-round-check-l.md
//      X2): a documenter's, not an implementer's; after the trip.
//   2. The lines "This database has already been closed" printed by tests
//      of several tasks (wave-3-round-review-e.md "Should" 5): each task
//      corrects the teardowns of its own tests (RULES); the rest stays.
//
// (5) TAKEN OUT BY THE MAIN SESSION AFTER IT READ THIS INVENTORY (decision
// D68 (b), (c)): K1 items 3, 4, 18, 20, 21, 24 and 25 and K2 item 8 (each
// keeps its number and says "NOT IN THIS ROUND"); the level of the linearity
// drawn in its cell (no seam member is added); K1 item 2 became a correction
// of the seam's doc comments, and K2 gained item 21 (the line under the cell
// ages of a closed run).

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const SP = '/tmp/claude-1000/s/999080772659/scratchpad/'
const M5 = 'docs/step-7/reviews/m5/'
const M4 = 'docs/step-7/reviews/m4/'

const NO_ADVISOR = `DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: it runs on another model and Arnaud has asked that sub-agents never use it. Decide by yourself and report.`

const SITUATION = `THE SITUATION. Arnaud, the domain expert and the only user so far, leaves on a dive trip on Sunday 2026-12-13 and will TEST the application there by running the Sidewinder checklist on his own phone, a Pixel 8a on Android 16, with galvanic cells only (decision D60 of docs/step-7/decisions.md; docs/HANDOFF.md, RESUME HERE, point 1). Milestones M5 (running a checklist), M6 (timers and the worksheet) and M7 (completion, abort, history) are built this week by ONE plan: ${M5}trip-build-plan.md, cut from three maps (${M5}map-m5.md, map-m6.md, map-m7.md) and an inventory of the open content (${M5}open-content.md). Decisions D61 to D68 give the main session's answers to the open points and to the reviews of the first three waves; they win over the plan and the maps, and a later decision wins over an earlier one (D63 (a) corrects D61 (g); D65 (b) corrects D63 (c)). The plan and the maps were written by planning agents BEFORE any code of the trip existed: they are working plans, not requirements; where the code shows that one is wrong, follow the code and say so in your report. REQUIREMENTS.md is the source of truth and wins over every other file.
WAVES 1, 2 AND 3 ARE ON MAIN, at ${args.main}. Wave 1: the layer and the completion rules (L), the timer model (T, lib/rules/timer_model.dart), the worksheet table (W), the seams (Z). Wave 2: the runs repository (R), the run screen (S), the timer and worksheet parts (P), the timer alerts (A). Wave 3: the join of the parts into the run screen with what the reviews of wave 2 asked of it (G, two implementers), the entry points (E, then a round on E merged with G), the history (H), the closing screens (C). WHAT EACH BUILT IS IN ITS REPORT, in ${M5}: wave-1-round-2-report-z.md ("FOR THE NEXT TASKS": the contract of the seams), wave-2-report-{r,s,p,a}.md, wave-3-report-g.md and wave-3-report-g-part-2.md, wave-3-report-e.md and wave-3-round-report-e.md, wave-3-report-h.md, wave-3-report-c.md; and what each review found in wave-<n>-review-<task>-<lens>.md. Decision D65 is the triage of wave 2, D66 of the first part of wave 3, D67 of the second part and the cut of this wave, D68 what this round leaves for after the trip.
THIS IS THE ONE CORRECTION ROUND, and the last code before the device tests and the build on his phone (D67 (d); the plan, section 3, "Wave 4", and section 7). Each implementer does EXACTLY the numbered list of its task, nothing wider: no refactoring, no renaming, no "while I am here"; a point of the list that would change the meaning of a seam is not done: you stop on THAT point, say why in your report, and go on with the next. Several items were already done by a later task: CHECK FIRST that each item is still open (read the code, then plant the fault that the item names in a copy: if a test of the repository already fails on it, the item is done; say so with the test, and add nothing). It is a test build, but what it shows and records must be RIGHT, and what it cannot judge is said as such, never guessed: the deadline cuts scope, never correctness, tests or the rules below. The order of each list is the order of importance: if the time runs out, what is left is the end of the list, and you say so.`

const RULES = (scratch) => `You work in a NEW git worktree of your own, cut from main at ${args.main}. Check first "git rev-parse --show-toplevel", "git branch --show-current" and that ${args.main} is an ancestor of your HEAD. A new worktree has no packages and no generated code: tools/check.sh makes them (run it once before any change, and report its exit code). Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH).

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${scratch} (create it). Every copy, fault and log goes there. Never write or delete anything else under /tmp, and never write in the main checkout ${ROOT} nor in another worktree: every path you write starts with your worktree or with your scratch folder. /tmp is a memory disk with a quota: keep at most ONE copy of the project in your scratch folder, and delete its build and .dart_tool folders when you have finished. The probes of earlier reviewers that an item names may still be under ${SP}: read them, copy what you need into your scratch folder, change nothing there.

${SITUATION}

RULES THAT HOLD. You commit on the branch of your worktree only (new commits; never amend, never a merge, never a push, and no git command that rewrites a file: to undo an edit of yours, edit the file back); commit as soon as an item stands, one commit per item where you can, its number in the message. NOTHING FROM MEMORY: no limit, level, duration, age, unit or sentence about rebreathers or cells comes from you; every domain value that a screen shows is read from the runs repository (which reads the frozen copies of the run and the rules), and a test computes an expected value from them or reads it from the quoted sentence of REQUIREMENTS.md or from the line of a content sheet, never types it; test data that is not from a source is INVENTED and named so. A test that proves a requirement names it beside the sentence of REQUIREMENTS.md that it quotes, word for word ("python3 -I tools/gate.py M5", M6, M7 list the identifiers that no test names yet); never name a requirement that the test does not prove; where a sentence has several parts and your test proves one, its name says which. Where what you build rests on a question that Arnaud has not answered (Q26 and W8 among them: docs/content/app-texts.md and docs/step-7/questions-for-arnaud.md), build what the code and this brief say and name the test "present behaviour, not decided (<the question>)". Arnaud has asked for fewer questions (decision D20): a point of engineering or of presentation is a decision that you take and list under "Decisions taken", never a question for him; only a diving question that no file answers goes under "Questions for Arnaud". The decisions of docs/step-7/decisions.md are choices of the main session, not requirements: follow them, and where one cannot hold, stop on that point and say why.
SCHEMA VERSION 2 IS CLOSED: you change no line of lib/data/db/schema.drift. THE SEAMS ARE SHARED: you do NOT change the signature or the meaning of a member of lib/data/repositories/runs_repository.dart, run_view.dart, lib/ui/run/run_row_parts.dart, lib/ui/common/timer_alerts.dart, the route arguments of lib/navigation/route_arguments.dart, nor the constructors of CompleteButton and RunClosingMenu with the type BeforeClosing (lib/ui/run_closing); the members that waves 2 and 3 added to them are seams too. Only the item of your list that names a seam may touch it, and only by the smallest change that ADDS (a new member with a default, never a changed one), said FIRST in your report with the reason; a correction of a doc comment of a seam that your list names changes words, never what a member does. If an item cannot be done without another change of a seam, stop on that item.
HOW A SCREEN REACHES THE RUNS AND THE ALERTS. The runs repository through DiverData.runs() (lib/startup/application_data.dart), never the layer; the timer alerts through the providers of lib/app.dart (TimerAlerts, TimerAlertTouches). NO FILE OF lib/ui IMPORTS lib/rules/timer_model.dart: its types and the functions a screen may call come through runs_repository.dart (decision D64 (c); test/ui/run/timer_model_sources_test.dart holds it).
THE WALL. test/data/repositories/screens_reach_the_repositories_test.dart reads every file of lib/ that is not the layer as a screen: no screen imports lib/data/db, lib/data/seeding, lib/reminders or lib/startup (but application_data.dart); none holds or names the database or an implementation of a repository; no call on a dynamic value. You never loosen it nor any other check of the repository (test/ui/settings/measurement_setting_readers_test.dart, the wall of the timer model, the gate lines of tools/check.sh); if one refuses honest code, stop on that point and report.
THE TEXTS. Every text that a diver reads is a draft, in the FIVE files of lib/l10n (app_en.arb, app_fr.arb, app_es.arb, app_de.arb, app_pl.arb), which ALL FIVE TASKS share in this round: you add or correct ONLY the keys of the prefixes that your task names below; a new key goes after an anchor of your own, placed after the last key of your prefix (read how the other tasks did it: ${M4}wave-3-for-h-and-i.md, "The .arb anchors"), with the mark of a draft that the other texts carry; a corrected existing text is changed in the five files at once and keeps its description (add to it what changed and why, with the reference of the item). The English is yours, and the four translations are drafts of yours that no diver has checked; a sentence is ONE text with its placeholders, never two texts joined in the code; a level is shown by its word, its icon and its colour through the shared widget, never by a colour alone; an error under a field is neutral, never red. A text of a row of the checklist, and a text of the application that a row shows (RunRowView.shows, RunWorksheetView.shows: TX10 and TX11), is read from the view, never typed again. A text of docs/content/app-texts.md that the application shows outside the rows (TX4 to TX8, TX14 to TX19) is a key of the five files, and a test proves that its English is, word for word, the text of the same identifier in assets/checklists/app-texts.json. Your report holds the table of every new or corrected key: the English, its kind, its source.
THE SCREENS (if you change one). Each screen is in a cases file, so that test/ui/screens_test.dart runs it in the four themes, the five languages and at 200% with no text cut; what a screen reader reads follows what is drawn, and a test reads the order of the nodes; while a write runs, the control that started it shows it and nothing is sent twice. The diver stands at the water with wet hands: targets of 64 dp, 24 dp between two opposite actions, text contrast 7:1 on every screen of a run, of its closing and of its record (the plan and the maps cite the rules of docs/step-5/research/uiux.md: R1.2, R1.5, R2.2, R2.4; map-m7.md, O12). A touch on a notification can put a screen ON TOP of yours (decision D62 (e)): your screen keeps its state, its write that runs and what was typed under it.
THE TESTS ON A REAL DATABASE (decision D67 (a)). Three times in waves 2 and 3 the check of two branches merged failed where each passed alone: a test that opens the run screen on a real database WAITS with "settleOnData(tester, until: runScreenRead)" (test/startup/start_up_data_test.dart) before any pumpAndSettle, and a teardown that takes a run screen off waits with "settleOnData(tester)" before it closes the database; with a run in progress at the start, the home screen is under the run screen: find it with skipOffstage: false; a test that listens to runsTouched itself takes the touches away from the runner of the application (one listener at a time): never use such a test to prove what the runner opens (${M5}wave-3-round-report-e.md and wave-3-round-review-e.md). If a test of yours prints "This database has already been closed", correct its teardown.
OTHER IMPLEMENTERS work at the same time in other worktrees, on the other four tasks of this round: K1, the repository and the layer; K2, the run screen; K3, the timer and worksheet parts and the timer alerts; K4, the closing screens, the entry points and the history; X, the integration test of the outcomes. Their files are listed under YOUR FILES in their briefs, and they are FORBIDDEN to you: a change you need there goes, word for word, under "Changes I need in files that are not mine". The test fixtures of one task are used by the tests of others (test/history/history_fixtures.dart imports test/ui/run/run_fixtures.dart; test/support/fake_runs_repository.dart is used everywhere): you may ADD to a fixture of yours, never change what an existing one gives. The main session merges the five, X last, with tools/check.sh on each merge commit.
An existing test that your change breaks is yours to correct, even in a file that is not on your list: only the lines that your change makes wrong, never an assertion weakened, each listed in your report with its reason. tools/check.sh must exit 0 on your last commit, with a clean tree, before you report. For each item you correct, a test that fails without the correction: make the fault in the copy of your scratch folder (at least the faults that your brief names under FAULTS) and say what each test printed.

READ FIRST, in your worktree: REQUIREMENTS.md, whole (lines 84 to 102 and 167 to 178 carry most of the trip build); decisions D60 to D68 of docs/step-7/decisions.md; the plan ${M5}trip-build-plan.md, sections 3 ("Wave 4"), 5 and 7; the seams that your list touches, with their doc comments; then, for each item of your list, the section of the review that it cites, and the code it names.
`

const REPORT = `Final report: tools/check.sh (last lines, exit code); the lines of "python3 -I tools/gate.py M5", M6 and M7; your worktree path, your branch, the commit you started from and each commit you made; git status --short; A SEAM THAT YOU CHANGED, FIRST (what, why, which task it touches); then EACH NUMBERED ITEM OF YOUR LIST, in order, with one of: "corrected" (the commit, the test that now fails without it, the fault and what the test printed), "already done" (where, and the test that fails on its fault), "stopped" (why: a seam, a check that refuses honest code, a question), or "not reached" (the time ran out); an existing test you corrected, with its reason; the table of the new or corrected texts in the five languages; "FOR THE DEVICE TESTER" (Friday: save and kill, the timer in the background, the outcomes, a whole Sidewinder run at 200%): what only a device shows of what you changed; "FOR THE DOMAIN-CHECKER OF THE WHOLE RUN" (one domain-checker on a whole Sidewinder run on the merged tree, D67 (d)): what changed in what a diver reads or what a run records; "FOR THE CONTENT-DRAFTER (after the trip)": each new or corrected key; "Decisions taken"; "Changes I need in files that are not mine" (word for word, for the main session to place); "What I did not do"; "Questions for Arnaud" (a diving question only, or "none"). In the structured answer, "stopped" is true ONLY if you stopped the WHOLE task before the end on a point that needs the main session; one item stopped is said in the report, with "stopped" false.`

const ITEM_FORM = `Each item says what is wrong (with the file and the evidence of the review), what to do, the test that must fail without the correction, and its reference. The references are to ${M5} unless they say otherwise.`

// ---------------------------------------------------------------- K1

const K1_FILES = `YOUR FILES: lib/data/** (the layer lib/data/db but schema.drift, the repositories lib/data/repositories with the seams runs_repository.dart and run_view.dart for the items that name them, lib/data/format for the comment of item 27, lib/data/settings untouched unless an item names it); lib/rules/** BUT lib/rules/timer_model.dart (K3's); lib/core/numbers/typed_decimal_parser.dart (its doc comment only, item 27); test/data/**, test/rules/**, test/worksheet/**, test/completion/completion_check_test.dart; test/support/fake_runs_repository.dart (shared by every task's tests: add, never change what it gives today). NOT yours: lib/ui/**, lib/navigation/**, lib/startup/**, lib/app.dart, test/ui/**, test/history/**, test/completion/outcomes_test.dart and one_at_a_time_test.dart, test/startup/**, test/timers/**, integration_test/**. THE TEXTS: you add no key and change none (a refusal of item 1 is said on the screens of M4 by the texts they already have; K4 corrects refusalRunInProgress and unitInProgressNotice in this round).`

const K1_LIST = `THE LIST OF K1 (the repository and the layer; D67 (d): "the list of R in D65 (n); the record gives only what the run stored; TX11 only at the row that fills the linearity; the level of the linearity in its cell, a seam addition"; then what waves 1 and 2 left on the rules and the fake; decision D68 (b) and (c) take seven items out of this round and change item 2: they are marked below, and the numbers of the others are kept). ${ITEM_FORM}

FIRST: WHAT MAKES A DIVER SEE OR RECORD SOMETHING WRONG.
1. A CELL DATE CORRECTED DURING A RUN HIDES A TYPED READING. Wrong: the layer accepts a correction of the installation date of a cell while a run is in progress on its unit (lib/data/db/drift_local_database.dart, correctCell: it refuses with Refusal.runInProgress only a change of the type or the position); the reviewer saved 10.5 mV at position 1, corrected that cell's installation date to after the date of the run, and the view then gave RunNoCellAtPosition[1], an empty entry and no target: the diver can neither see nor retype the reading, no blocker appears, nothing is listed as not placed, and the value is still stored and completed (wave-2-review-r-data.md, S1). Do: the reviewer's first correction, which decision D61 (a) supports ("cells cannot be entered while a run is in progress"): the layer refuses, with Refusal.runInProgress, a correction of a date of a cell (installation or removal) that changes which cell is installed at the date of the run in progress on that unit; a correction that changes nothing at that date is not refused. Test: on a file database, a run in progress with a reading saved at a position; the correction of that cell's installation date to after the date of the run is refused, the cell row is unchanged, and the view still gives the reading at its position with its target; the same correction on a unit with no run in progress is accepted. Reference: wave-2-review-r-data.md S1 ("Thursday round, first"); D65 (n), R, first.
2. THE AGE OF A CELL IN A RECORD: THE SEAM SAYS WHAT IS TRUE (doc comments only; decision D68 (c), which corrects D65 (h) for the trip). What is: in a record, row R10 takes the installation date and the age of a cell from the cell row as it is TODAY, computed at the date of the run (lib/data/repositories/database_runs_repository.dart, the cell age of a record), and a position with no stored value is named from the cells at the date of the run read again; the closing stores no installation date, so a correction of a cell's dates after the closing changes what R10 of the record shows, while its typed values, its recorded warnings and its fingerprint do not move (wave-2-review-r-data.md S2: the same record went from "2026-11-02, 1 month" to "2020-01-15, 82 months"). Storing those dates at the closing is a schema version 3, after the trip. Do, NOW: the doc comments of the seam say exactly that (RunRecord and RunEntryCellAge in run_view.dart: the sentence "nor by the cells at the date of the run read again" and the sentence of D63 (c) are corrected to what the code does: every typed value and every recorded warning of a record is what the run stored; the age and the dates of row R10, and the name of a position with no stored value, are computed from the cells as they are recorded today, and are not part of the fingerprint); no member and no behaviour changes; the contract test that quotes those sentences follows. K2 adds, at the same time, the line that says it on the screen. Reference: wave-2-review-r-data.md S2; wave-2-review-r-judgement.md "Should" 3; wave-3-review-h-domain.md R7; D68 (c).
3. NOT IN THIS ROUND (decision D68 (b)): where a text of a worksheet is shown, row by row, needs a word of the checklist file format (the repository must never know a text by its identifier); TX11 stays shown with TX10 at both rows of the worksheet, as the shipped file says, until after the trip. Do nothing for it; if another item of yours meets it, say so in your report.
4. NOT IN THIS ROUND (decision D68 (b)): the check of the cells inside the transaction of the start (a window of milliseconds, one diver, one phone) waits for after the trip: RunStarter is not changed before the device tests. Do nothing for it; if another item of yours meets it, say so in your report.

THEN: THE TESTS OF THE FAULTS THAT SURVIVED, AND WHAT THE ROUND KEEPS FOR THE ENGINEERING.
5. THE POUND (one item for three reviews). Wrong: no test holds the conversion of a weight: a typo in _poundInKilograms would pass every test, and V17 of row R24 is a required value. Do: a test that V17 is in kilograms under Metric and in pounds under Imperial, that a weight typed in pounds is stored in kilograms by the factor, and that it is shown back in pounds; the factor is read from the quote of decision D65 (a) (NIST Handbook 44, Appendix C: "0.453 592 37"), never typed as a number of yours. Fault: change one digit of the factor. Reference: wave-2-review-r-data.md S5 (G7); wave-2-review-r-domain.md S1; wave-2-review-r-judgement.md "should" 2 (F11); D65 (n) "the pound".
6. AN EMPTIED TEXT. Do: a test that saveText(...) with an empty text clears the value. Fault: G9. Reference: wave-2-review-r-data.md S5; D65 (n) "an emptied text".
7. A BLOCKER PER POSITION. Do: a test that a blocker marks only its own position (blocksCompletion per position). Faults: G17, F15. Reference: wave-2-review-r-data.md S5; wave-2-review-r-judgement.md "should" 2; D65 (n) "a blocker per position".
8. THE COUNT OF THE JUDGEMENTS. Do: a test that the warnings of judgeRun equal, one for one, the warnings placed with atThisRow, and that no view holds a judgement twice (the helper warningsOf of the tests uses a Set, which hides a duplicate). Fault: F2. Reference: wave-2-review-r-judgement.md "should" 1 and 2; D65 (n) "the count of the judgements".
9. A POSITION WITH TWO CELLS. Do: a test that a position with two cells at the date of the run has no target. Fault: F23. Reference: wave-2-review-r-judgement.md "should" 2; D65 (n) "a position with two cells".
10. THE FAKE FOLLOWS THE CONTRACT. Do: the tests of the fake for F5 ("the fake keeps the blockers and the skipped steps of a closed run") and F8 ("a list not offered wins over a run in progress"). Reference: wave-1-round-review-z.md (its table and "Thursday"); wave-1-round-2-review-z.md "Should" 5; D64 (d).
11. THE CONTRACT TESTS HOLD MORE THAN A SENTENCE. Do: test/data/repositories/run_seams_contracts_test.dart reads the export directives of runs_repository.dart too (fault R4: an extra export of the timer model without its hide list survived), and a contract sentence is held by more than its presence where a test can hold it (fault R5: "Any unreadable run offers an abort." added to RunUnreadable survived). Reference: wave-1-round-2-review-z.md, its table of faults; D64 (d).
12. THE EQUALITY OF THE VIEW TYPES. Do: tests that change one field at a time (Z5 RunValueSlot ignores blocksCompletion; Z6 RunBlocker ignores position; Z7 RunWarningAtLeast ignores mayBeHigher; Z8 CompletionRefused does not copy its list); and "never empty" held for CompletionRefused and RefusedCellsAtDate (an assert in the constructor: the doc already says "never empty", so the meaning does not change; if it would break a caller, stop on that point). Reference: wave-1-review-z.md, "Thursday's correction round".
13. TWO CLOSINGS AT ONCE. Do: tests of two completions at once and of a completion with an abort at once on a file database (the second gets ClosedRunException, mapped to RunAlreadyClosed), and of the tie order of the summaries ("then the latest started": two runs with the same date and no time); and, if no test holds it yet, that the judgement of the snapshot equals what the closing records, with the skips recorded at the closing. Reference: wave-1-review-l-closing.md "Should" 2, 3, 4.
14. THE ABORT THAT COULD NOT BE JUDGED, IN A RECORD. Do (check first: task H may hold it): a record test of a run aborted with a notJudgedAtClosing row: the row is given, in unplaced or in RecordUnreadable.recorded. Fault: F3. Reference: wave-2-review-r-judgement.md "should" 2 (F3); wave-2-review-r-domain.md S2.
15. "AT LEAST" ON THE TRIAL FILES. Do: a same-key "at least" case and a wouldRaise false case on the trial files, rows R4.31 and R4.27. Faults: F1, F22. Reference: wave-2-review-r-judgement.md "should" 2.
16. FIELD-19. Do: the test that names FIELD-19 also asserts the blockers of C3 (oxygen), or its name says the part it proves. Reference: wave-2-review-r-domain.md S4.
17. A ROW WHOSE KIND IS NOT DECIDED. Wrong: a row of undecided kind with no tick, or the tick "none", passes the completion in silence (lib/rules/completion.dart; X1), while decision D63 (b) says "A row whose kind is not decided on its sheet stops a completion and names its question". No shipped sheet has such a row. Do: the completion follows D63 (b) for that row (the blocker notDecided with the question of its kind), with a row of the completion table (CP) for it. Reference: wave-1-round-check-l.md X1; wave-1-review-l-domain.md "Should" 1; wave-1-review-l-rules.md "Should" 1; D63 (b); HANDOFF, RESUME HERE, point 5.
18. NOT IN THIS ROUND (decision D68 (b)): one function for the rows that apply in judgeRun and in the completion, and one selection of the worksheet values: the two copies are identical today; the rules engine is not refactored before the device tests. Do nothing for it; if another item of yours meets it, say so in your report.
19. THE TRUTH TABLE OF THE COMPLETION. Do (check first: D63 (b) says these rows were added): rows of the table for a tick not decided answered failed; a mandatory step unanswered with its required value missing (exactly one blocker); an optional step unanswered with a value typed; every cell missing. Reference: wave-1-review-l-rules.md "Should" 3.
20. NOT IN THIS ROUND (decision D68 (b)): an exception thrown in the worksheet table would make a run unreadable on the trip, where an empty cell is the lesser harm; after the trip. Do nothing for it; if another item of yours meets it, say so in your report.
21. NOT IN THIS ROUND (decision D68 (b)): with item 18, after the trip. Do nothing for it; if another item of yours meets it, say so in your report.
22. LIN-22. Do: if "python3 -I tools/gate.py" or docs/step-5/requirements-coverage.md shows LIN-22 (REQUIREMENTS.md line 127) proven by no test, a test of the rules that quotes line 127 word for word and proves what it says on the shipped and the trial files. Reference: HANDOFF, RESUME HERE, point 5 ("a test of the rules for LIN-22 may be owed").
23. PRE-44 AND PRE-45. Do: if no test names them, tests on the shipped Sidewinder file of what each says (their sentences: docs/step-7/requirements-reading.md and REQUIREMENTS.md), each quoting its sentence. Reference: reviews/requirements-w9/check.md, "Remarks" 2 ("No test names PRE-44 or PRE-45"); HANDOFF point 5.
24. NOT IN THIS ROUND (decision D68 (b)): a handful of runs on the trip; the layer's read of the history is not changed before the device tests. Do nothing for it; if another item of yours meets it, say so in your report.
25. NOT IN THIS ROUND (decision D68 (b)): no effect on the shipped files; after the trip. Do nothing for it; if another item of yours meets it, say so in your report.

LAST: COMMENTS AND NAMES.
26. THE COMMENTS OF THE SEAMS THAT CAN BE READ TWO WAYS (doc comments only; no member changes): run() "the judgement of the rules as it stands NOW" against RunView "for a closed run it is what the closing recorded"; RunEntryNumber "A whole number typed" reads as "an integer"; RunWorksheetTyped.atThisRow repeats RunWorksheetColumn.filledHere; RunValueSlot.target "null when nothing can be saved" does not mention the cell age (R10) (wave-1-review-z.md, point (5), and "Thursday's correction round"); the doc of the check of the fingerprint of a record says only what the check finds: "the record no longer matches the fingerprint stored when it was closed" (wave-3-review-h-domain.md D1; K4 corrects the text historyHashDiffers with the same words).
27. TWO OTHER STALE COMMENTS: lib/core/numbers/typed_decimal_parser.dart (digitMissing) still says "saves nothing, and keeps the last stored value", while the field saves the text as typed with no number (wave-2-report-s.md, "Changes needed" 2; D61 (b)); lib/data/format/format_model.dart, the doc of UnitBySetting.depth quotes "the Imperial setting only changes depths to feet": quote the whole sentence of REQUIREMENTS.md line 37 as it is now, and give weight the same source (reviews/requirements-w9/review.md, "Should" 1).
28. THE NAMES OF TWO TESTS: the test "a result above 100 % is shown as it is, never capped, and raises nothing (LIN-11)" looks only at the warnings whose cause is computedLimit, on invented readings outside the ranges of REQUIREMENTS.md line 207: its title says "no linearity warning" (wave-1-review-w-domain.md "Should" 1); CP.1 is named "none" or the baseline, or given an unanswered optional step, so that what it names as FIELD-31 is shown (wave-1-review-l-domain.md "Should" 2).

FAULTS (at least one per corrected item, among them): the correction of a date accepted during a run; one digit of the pound; saveText('') that keeps the value; a blocker that marks every position; a judgement held twice; a target at a position with two cells; Z5 to Z8; an undecided kind with no tick that passes.`

const K1 = `You are called as the implementer of this project, for TASK K1 of the fourth wave of the trip build, THE ONE CORRECTION ROUND: the repository and the layer.

${RULES(SP + 'trip-k1')}
THEN, for your task: ${M5}wave-2-report-r.md, wave-2-review-r-data.md, wave-2-review-r-judgement.md, wave-2-review-r-domain.md (whole); ${M5}wave-1-review-z.md, wave-1-round-review-z.md, wave-1-round-2-review-z.md, wave-1-review-l-closing.md, wave-1-review-l-rules.md, wave-1-review-l-domain.md, wave-1-round-check-l.md, wave-1-review-w.md, wave-1-review-w-domain.md ("Should" sections); ${M5}wave-3-report-h.md and wave-3-review-h.md (how the history uses the record); ${M5}wave-2-review-p-domain.md "Should" 4 and wave-2-report-p.md ("Changes needed" 1); the runs repository and its tests; lib/data/db/drift_local_database.dart around correctCell.

${K1_FILES}

${K1_LIST}

${REPORT}
`

// ---------------------------------------------------------------- K2

const K2_FILES = `YOUR FILES: lib/ui/run/** BUT lib/ui/run/parts/** (K3's); the seam lib/ui/run/run_row_parts.dart for its doc comment only (item 20); lib/navigation/routes/run_routes.dart; test/ui/run/** BUT test/ui/run/parts/**; test/ui/screen_cases/run_cases.dart. NOT yours: lib/ui/run/parts/**, lib/ui/run_closing/**, lib/ui/history/**, lib/ui/home/**, lib/ui/units/**, lib/navigation/run_openings.dart, lib/data/**, lib/startup/**, lib/app.dart, integration_test/**. THE TEXTS: the keys whose name starts with "run", BUT "runStart" (K4's); a new key of yours goes after an anchor of your own placed after the last "run" key of the run screen.`

const K2_LIST = `THE LIST OF K2 (the run screen; D67 (d): "the lists of S and of G in D65 (n) and D66 (e), the row widgets as a record draws them: D66 (e), H; the row of a pending opening kept"). ${ITEM_FORM}

FIRST: WHAT MAKES A DIVER SEE OR RECORD SOMETHING WRONG, OR LOSE WHAT HE TYPED.
1. THE QUEUE CAN DROP A STOP. Wrong: the queue of the writes writes an identical record of a timer once, and nothing holds that it never drops a stop: the reviewer's fault F2 (lib/ui/run/run_write_queue.dart, the key of the write-once built without the time held: "every stop and every end after a start is swallowed as saved, so nothing is written") passed all 206 tests of test/ui/run. Do: the reviewer's probe made a test: on the joined screen through the REAL queue of writes, Start, Stop, Run again, the end, Keep going, Stop, each write reaching the repository (the probe: ${SP}rv-trip-g-state/probes/zz_probe_g_test.dart, PROBE1, if it is still there). Reference: wave-3-review-g.md "Should" 1 ("First in the round"); D66 (e), G, first.
2. A STOP STILL IN THE QUEUE WHEN THE APPLICATION GOES AWAY. Do: a test where a Stop is still in the queue when the application goes to the background and comes back after the end of the timer: the stored time held is the stop, not the duration (fault F3: "on a return to the front, the run is read before the queue drains. No test fails"). If the screen is wrong there, correct it: the settling on a return waits for the queue. Reference: wave-3-review-g.md "Should" 2; D66 (e).
3. A STALE READ OVER A FIELD JUST LEFT (P5). Wrong: type "1", then "12", leave the field, then a read carrying "1" arrives: the field shows "1" (lib/ui/run/run_fields.dart: "_seen is set to the view's entry at the time of the change, not to what was typed"). Do: the reviewer's fix: set _seen to the entry built from what was typed, not to widget.slot.entry. Test: the probe P5. Reference: wave-2-review-s-state.md "Should" 3 and its point "Exception (a)"; D65 (n), S.
4. A DOUBLE TOUCH AFTER THE WRITE HAS ENDED (P7). Wrong: a second touch on a box after its write ended and before the read arrives writes again; "if the read lands between the two touches of a double tap, the step is cleared". Do: the reviewer's fix: keep the box busy until a read shows the asked state, or until the next read. Test: the probe P7 (one write for a double tap whose read lands between the touches). Reference: wave-2-review-s-state.md "Should" 4; D65 (n), S.
5. THE ROW OF A PENDING OPENING IS KEPT. Wrong: lib/navigation/routes/run_routes.dart (around lines 85 to 88 at the review): a second openRun of the same run before the first screen is built returns the pending future and drops its focusStepKey (probe P3d: the row is not in view). Do: the reviewer's fix: keep the last row asked in the pending entry and bring it into view once the screen is shown (for example through ShownRunScreens.bringBack in the post-frame "done"). Test: two openings of one run in one frame, the second with a row: one screen, and that row in view. Reference: wave-3-round-review-e.md "Should" 1; D67 (d).
6. A DOUBLE COLON ON THE HEADER ROWS. Wrong: with the real Sidewinder labels a record and every closed run show "Diver:: Invented Diver" (also Date, Dive Location, Dive Buddy): the line Arnaud compares with his paper sheet (D66 (e)); lib/ui/run/run_rows.dart, _HeaderRow and RunDateTime read-only, build runLabelledValue(label, value) from a text of the list that already ends with ":". Do: the implementer's fix: drop a final ":" of the label before runLabelledValue, or use a "{label} {value}" text when the label ends with a colon. Test: on the shipped Sidewinder labels (read from the list, never typed), a closed run shows each header line with one colon; in progress too. Reference: wave-3-review-h.md "Should" 2; wave-3-review-h-domain.md D3; wave-3-report-h.md, "Changes I need" 2; D66 (e), H.
7. A NUMBER WITH TOO MANY DECIMALS. Wrong: a number with more decimals than allowed (spec.maxDecimals, else 2) is saved as typed and said as "Not a number yet ... counted as missing": not silent, but the reason given is wrong. Do: a message of its own for too many decimals (a new "run" key), in the neutral style. Test: each message under its own case. Reference: wave-2-review-s-state.md "Should" 7; D65 (n), S.
8. NOT IN THIS ROUND (decision D68 (b)): holding every judgement of the screen while any field has the focus would also hold back a critical warning that the diver should see when he leaves a field for the next one; what the list does while a field is typed is looked at on a device first. Do nothing for it; if another item of yours meets it, say so in your report.

THEN: THE TESTS OF THE FAULTS THAT SURVIVED.
9. A PAGE OVER A DIALOG OVER THE RUN SCREEN. Do: a test with a page over a dialog over the run screen, then openRun: the screen of the run on top, nothing of either left (fault F7: "bringBack pops one route instead of popUntil. No test fails"). Reference: wave-3-review-g.md "Should" 3; D66 (e).
10. THE UNITS SENTENCE ON A CLOSED RUN. Do: in test/ui/run/run_units_setting_test.dart, the closed-run case looks for the sentence with textContaining (fault F9). Reference: wave-3-review-g.md "Should" 4.
11. THE ALERTS ASKED ONCE PER OPEN OR RETURN. Do: a test that the alerts are asked once per open or return, not at every read (faults F4, F5). Reference: wave-3-review-g.md "Should" 5 ("Optional").
12. THE TEXT FIELDS AND THE SLOTS WITH NO TARGET. Do: tests for the guards of RunTextField (T1 the focus guard, T2 the judgements while focused, T3 the _seen guard), "not saved" on a step (B2), and a worksheet slot with no target (W1: "That field would crash on slot.target! at the first character typed"). Reference: wave-2-review-s-state.md "Should" 2; D65 (n) "the tests of the text fields".
13. THE GUIDELINES OF THE RUN SCREEN. Do: the targets at 200% in the five languages (the guidelines test is English at 100% only); the contrast of typed values (a finder on EditableText); a warning box under a field in the cases; the bottom sheet of the other answers opened in the guidelines test. Reference: wave-2-review-s-a11y.md "Should" 5; D65 (n) "the targets at 200% in five languages, the contrast of typed values".
14. ONLY THE ROUTE IMPORTS THE PARTS. Do: a source test in test/ui/run (as timer_model_sources_test.dart is): no file of lib/ but lib/navigation/routes/run_routes.dart imports lib/ui/run/parts/ (today only the route does). Fault: an import of the parts in run_screen.dart. Reference: wave-1-review-z.md, "Thursday's correction round".

LAST: ACCESSIBILITY AND WORDING.
15. A READ-ONLY BOX SAYS IT CAN BE TOUCHED. Wrong: on every record and every closed run the step box tells a screen reader "Step 1, Failed: touch to mark it passed" (lib/ui/run/run_rows.dart, _StepRowState). Do: the implementer's fix, word for word: "in the label: of the Semantics(key: ValueKey('runBox.\${row.key}') ...), when readOnly, use a new key runBoxReadOnly = Step {number}: {state} (texts.runBoxReadOnly(number, stateWords)), in place of runBoxPass / runBoxClear". Test: the semantics of a read-only box. Reference: wave-3-review-h.md "Should" 1; wave-3-review-h-domain.md D2; wave-3-report-h.md, "Changes I need" 1; D66 (e), H.
16. THE BOX READ BEFORE ITS STEP AND WITHOUT ITS TEXT. Do: the reviewer's fix: give the box's label the step text ("Step 3, <text>, Not answered: touch to mark it passed") and drop the state from the text node, or order the box after the text (OrdinalSortKey); a test of the order of the nodes. Reference: wave-2-review-s-a11y.md "Should" 3; D65 (n) "the box read before its step".
17. THE DONE KEY THAT MOVES ON. Do: TextInputAction.next with the focus moving to the next field, and done on the last (lib/ui/run/run_fields.dart). Test: next on a field that is not the last, done on the last. Reference: wave-2-review-s-a11y.md "Should" 4; D65 (n).
18. THE SENTENCE OF A POSITION WITH NO CELL. Wrong: runCellNone gives "no cell is installed" as the reason nothing can be entered; REQUIREMENTS.md line 170 says the value is recorded and the cells are created on demand, which this version leaves out (D61 (k): "cells created for a run dated in the past" is said on the screen where it would be). Do: in the five languages, runCellNone says that this version cannot record a value for a position with no cell at that date (read line 170 and D61 (k) before you write it; say no more than they say). K3 corrects worksheetNoCell with the same meaning. Reference: wave-2-review-s-domain.md "Should" 1; D65 (n) "the sentence of a position with no cell says that this version cannot record it: D61 (k)".
19. THE POLISH WORD FOR A CELL, AND A QUOTE. Do: "Cela" becomes "Ogniwo" (and its forms) in every Polish "run" key that says it (runCellValue, runCellNone, runCellSeveral, runCellTakesNoValue, runCellAge, runCellAgeNotCounted, runCellAgeNoDate, runReasonNoCell, runDateRefused: read the file, there may be others), "as in every earlier Polish key"; the quote of FIELD-32 in test/ui/run/run_screen_test.dart says "a step", word for word with line 86; the test "CHK-27, it reopens where it was left" of run_screen_test.dart, which uses places in memory, says in its name that it proves the part of the screen within the life of the process. Reference: wave-2-review-s-domain.md "Should" 2, 5, 6; D65 (n) "the Polish word for a cell; the quote of FIELD-32".
20. THE COMMENT OF RunRowWrites. Do: the doc comment in lib/ui/run/run_row_parts.dart lists every case of SaveOutcome that a save can give (it lists only Saved, RunAlreadyClosed and RunGone), RefusedCellsAtDate included (only saveDateTime can return it). Reference: wave-1-review-z.md, point (5).
21. THE AGE OF A CELL ON A CLOSED RUN SAYS WHERE IT COMES FROM (decision D68 (c); it belongs with the FIRST group: do it after item 6). Wrong: on a closed run and on a record (the history draws your rows read-only), row R10 shows the installation date and the age of each cell computed from the cell as it is recorded TODAY, at the date of the run: a correction of a cell's dates after the closing changes that line of a past checklist, and nothing on the screen says that this line is not what the run stored (wave-2-review-r-data.md S2). Do: when the rows are read-only (a closed run), ONE line under the ages of row R10, in the neutral style, that says that these dates and ages are computed from the cells as they are recorded today (a new "run" key, a draft of yours; it states nothing about diving); nothing is added on a run in progress. Test: a closed run and a run in progress built from the view types: the line is there on the first and only there; the order of the semantics nodes of the row reads it after the ages. Reference: D68 (c); wave-2-review-r-data.md S2; wave-3-review-h.md, "For wave 4", first point.

FAULTS (at least one per corrected item, among them): the write-once keyed without the time held (F2); the run read before the queue drains on a return (F3); bringBack that pops one route (F7); _seen set to the view's entry (P5); the box free again as soon as its write ends (P7); the pending opening that drops its row; a label that keeps its colon; the line of item 21 shown on a run in progress, or missing on a closed one; the message "not a number" for too many decimals; the read-only box with the label of a touch; done on every field; an import of the parts outside the route.`

const K2 = `You are called as the implementer of this project, for TASK K2 of the fourth wave of the trip build, THE ONE CORRECTION ROUND: the run screen.

${RULES(SP + 'trip-k2')}
THEN, for your task: ${M5}wave-2-report-s.md, wave-2-review-s-state.md, wave-2-review-s-a11y.md, wave-2-review-s-domain.md (whole); ${M5}wave-3-report-g.md, wave-3-report-g-part-2.md, wave-3-review-g.md (whole); ${M5}wave-3-round-report-e.md and wave-3-round-review-e.md; ${M5}wave-3-report-h.md and wave-3-review-h.md, wave-3-review-h-domain.md (what the record draws with your row widgets: K4's tests of the history use them); wave-1-review-z.md, point (5); the run screen, its fields, its rows, its queue, its route and their tests.

${K2_FILES}

${K2_LIST}

${REPORT}
`

// ---------------------------------------------------------------- K3

const K3_FILES = `YOUR FILES: lib/ui/run/parts/**; lib/rules/timer_model.dart (a comment or a check of item 7 only); lib/ui/common/timer_alerts.dart (a doc comment only, if an item needs it); lib/startup/timer_alerts_wiring.dart and, for item 2 only, the lines of lib/startup/start_up.dart that give the wiring its lookup of the run in progress; test/ui/run/parts/**, test/ui/screen_cases/run_parts_cases.dart, test/timers/**, test/startup/timer_alerts_wiring_test.dart, integration_test/timer_background_test.dart. NOT yours: the rest of lib/ui/run/**, lib/navigation/**, lib/data/**, the cell reminders (lib/startup/cell_reminders_wiring.dart and lib/reminders/**), lib/app.dart. THE TEXTS: the keys whose name starts with "timer" or "worksheet" (P's and A's); a new key of yours goes after an anchor of your own placed after the last key of those prefixes. You do NOT draw the level of the linearity in its cell: that is after the trip (decision D68 (b)); the warning stays drawn under the field of C3, as today (D61 (f)).`

const K3_LIST = `THE LIST OF K3 (the timer and worksheet parts and the timer alerts; D67 (d): "the lists of P and of A: D65 (n), (p), and the ticker of a running timer that stops while the application is in the background"). ${ITEM_FORM}

FIRST: WHAT MAKES A DIVER SEE SOMETHING WRONG.
1. A FAILED WRITE OF THE END LEAVES NO CONTROL. Wrong: when the write of the end of a timer fails, the part shows "Time reached: 5:00.", no button, and commonWriteFailed, and it stays so after the failure clears and the view is read again: _endWrittenFor (lib/ui/run/parts/timed_step_part.dart) blocks any retry and no "Run again" is drawn while recorded is false. Nothing wrong is recorded (the database still holds a running timer, which the join or the closing ends). Do: the reviewer's recommendation: draw "Run again" in that state, or retry the write on the next view. Test: a failed write of the end, then a view: the end is written again or "Run again" is offered. Reference: wave-2-review-p.md "Should" 2; D65 (n), P.
2. THE TOUCH OF AN ALERT DROPPED AT A COLD LAUNCH. Wrong: _route of lib/startup/timer_alerts_wiring.dart puts the engineering limit of two seconds (defaultRunLookupLimit) on the opening of the data PLUS the query (lib/startup/start_up.dart gives "await data.open()" inside the lookup): a launch from the touch on a slow phone opens the home screen instead of the run (logged). Do: the reviewer's correction, as D65 (p) says: "the limit of two seconds goes on the query only" (wait for the opening of the data without a limit). Test: a data that opens slower than the limit, then a touch at launch: the run is opened. Reference: wave-2-review-a.md "Should" 2; D65 (p).

THEN: THE TESTS OF THE FAULTS THAT SURVIVED, AND THE ENGINEERING THE ROUND KEEPS.
3. THE DEVICE PHASES OF THE GATE TEST OF M6 MUST FAIL WHEN THE PHONE CANNOT ALERT. Wrong: in integration_test/timer_background_test.dart, the phases "background" and "schedule" pass when the reach is not alertsWhenLocked (expectScheduledAsPermitted), the check of the shade sits under "if (outcome == exact)", and "observe" passes when the alert is still pending: a phone with exact alarms refused (the default of a fresh install: D63 (f)), or a "flutter test" install that did not keep the grants, gives a GREEN phase of FIELD-44. Do: the reviewer's correction, as D65 (p) says: "background" and "schedule" fail unless the reach is alertsWhenLocked; a phase (or a define) of its own covers the refused case; "observe" requires the alert in the shade once its moment has passed; the header of the file says how the device tester runs each (D65 (p): "before the device run of Friday"). The phase of tools/check.sh (no phase, Linux) must still pass. Test: run the Linux phase; for the device phases, show by a fault of the reach in a copy that each now fails. Reference: wave-2-review-a.md "Should" 1; D65 (p).
4. THE TICKER OF A RUNNING TIMER IN THE BACKGROUND. Wrong: while a timer runs, the Timer.periodic of 200 ms of lib/ui/run/parts/timed_step_part.dart is never stopped when the application goes to the background or a page covers the screen: the isolate wakes five times a second until the timer ends. Do: the reviewer's fix: stop the ticker on hidden or paused, and start it again on resume (and while the part is not drawn, if a page covers it). Test: the lifecycle sent to hidden: no tick; back to resumed: the time left is drawn again from the clock. Reference: wave-3-round-review-e.md "Should" 4; D67 (d).
5. THE SIX SURVIVORS OF THE PARTS, AND THE TITLE. Do: tests for A10 (the reach line shown in read-only: the read-only test uses the reach alertsWhenLocked, so the line is absent anyway), A12 (RunAlreadyClosed shown as "could not be saved"), A13 (the saved record kept even when the view brings a different one), A14 ("This is the default duration." dropped: it shows on R37, whose duration is the default of the general rule, assets/checklists/sidewinder.json, R37 "default: true"; assert it on R37 and that R35 and R46 do not show it: wave-2-review-p-domain.md "Should" 1), B4 (the header columns reversed relative to the cells: "B4 matters most: no test ties a header label to the column of the values under it"), B7 (no line under the table for a position with two cells), and B9 (the worksheet title is not tested). Reference: wave-2-review-p.md "Should" 1 and its table of survivors; wave-2-review-p-domain.md "Should" 1; D65 (n) "the tests of its six surviving faults".
6. THE PART TESTS HOLD THE WORDS A DIVER READS. Wrong: duration, kind and keep going are all read from the model's TimedRow in the tests of the part: if the generated file changed, every part test would still pass. Do: assert in the part test the words a diver reads for each timed row of the shipped list (the duration with its unit and its kind; keep going present or not), each expected value quoted from its sheet line (docs/content/sidewinder.md, docs/step-7/views/sidewinder.view.md) or from REQUIREMENTS.md (the reviewer names lines 219 and 93), never typed from memory. Reference: wave-2-review-p-domain.md "Should" 2.
7. A STOP AT THE END WHILE KEEPING GOING. Wrong: with a choice still held, timerPhase reads held == length as TimerKeepingGoing: a stop exactly at the end while keeping going is read as still going, and stepTimersAtClosing would stop it again (the part works around it with forget at a stop). Do: the implementer's change 2: a note in lib/rules/timer_model.dart, or a check on the phase of a held record; if you change the behaviour, a test in test/timers. Reference: wave-2-report-p.md, "Changes needed" 2.
8. WHAT THE WIRING TEST CLAIMS OF THE RUNNER. Wrong: test/startup/timer_alerts_wiring_test.dart (around lines 946 to 949 at the review): the assertion and its comment ("the opening at the start of the process, and the touch of its alert give ONE screen") are false: the test listens to runsTouched itself after the runner, so the runner never receives the touch (fault F6 shows it); faults F3 and F4 survive. Do: correct the comment, or write a real-database test where the runner of the application keeps the listener and the touch reaches it (one RunScreen and the same State); and a test with two different runs touched before the application is shown, both opened in order. The runner (lib/navigation/run_openings.dart) is K4's: if a test of yours finds it wrong, report it, do not correct it. Reference: wave-3-round-review-e.md "Should" 2 and 3.

LAST: WORDING.
9. ONE RULE FOR THE LANGUAGE OF THE TWO CHANNELS. Wrong: the channel of the cell reminders is named in the language the application shows (cell_reminders_wiring.dart, _language()), the channel of the timer alerts in the language of the phone (timer_alerts_wiring.dart, _phoneLanguage), while the title and the body of an alert come in the application's language. Do: one rule: the channel of the timer alerts follows the rule of the cell reminders' (the language the application shows), in your file only. Test: the channel named in the application's language when it differs from the phone's. Reference: wave-2-review-a.md "Should" 3; D65 (p) "one rule for the language of the two channels".
10. ONE SET OF TEXTS FOR THE ALERT OF A TIMER. Do: decision D65 (j): "the two keys of A for the same notification (timerAlertTitle, timerAlertBody) are removed on Thursday if nothing uses them" (no file of lib/ but the generated localizations names them on ${args.main}: check again); removed from the five files. Reference: D65 (j); wave-2-review-a.md "Should" 4.
11. THE SENTENCE OF A POSITION WITH NO CELL IN THE WORKSHEET. Wrong: worksheetNoCell says "nothing can be entered" for a position with no cell at the checklist date; REQUIREMENTS.md line 170 (CHK-32) says the value is recorded and the cells are created on demand, which this version leaves out (D61 (k)). Do: in the five languages, worksheetNoCell says that this version cannot record a value for a position with no cell at that date (read line 170 and D61 (k); say no more). K2 corrects runCellNone with the same meaning. Reference: wave-2-review-p-domain.md, "Remarks" (worksheetNoCell); D65 (n) "the sentence of a position with no cell says that this version cannot record it: D61 (k)".

FAULTS (at least one per corrected item, among them): _endWrittenFor that blocks every retry; the limit of two seconds on the opening of the data; a device phase that passes with exact alarms refused; the ticker that runs in the background; A10, A12, A13, A14, B4, B7, B9; the channel in the phone's language.`

const K3 = `You are called as the implementer of this project, for TASK K3 of the fourth wave of the trip build, THE ONE CORRECTION ROUND: the timer and worksheet parts and the timer alerts.

${RULES(SP + 'trip-k3')}
THEN, for your task: ${M5}wave-2-report-p.md, wave-2-review-p.md, wave-2-review-p-domain.md, wave-2-report-a.md, wave-2-review-a.md (whole); ${M5}wave-1-review-t.md ("For the next wave"); ${M5}wave-3-round-review-e.md; the parts (lib/ui/run/parts/**), the timer model (lib/rules/timer_model.dart), the wiring of the alerts (lib/startup/timer_alerts_wiring.dart), the gate test of M6 (integration_test/timer_background_test.dart, its header) and their tests.

${K3_FILES}

${K3_LIST}

${REPORT}
`

// ---------------------------------------------------------------- K4

const K4_FILES = `YOUR FILES: the closing: lib/ui/run_closing/**, lib/navigation/routes/run_closing_routes.dart, test/ui/run_closing/**, test/completion/outcomes_test.dart, test/ui/screen_cases/run_closing_cases.dart; the entry points: lib/ui/home/home_screen.dart and home_view_model.dart, lib/ui/units/unit_screen.dart and unit_view_model.dart (the parts that task E added: the start and its refusals), lib/navigation/run_openings.dart, a NEW helper file under lib/ui/settings/ for item 13 (the settings screen itself is not yours), test/ui/home/**, test/ui/units/unit_start_test.dart, test/completion/one_at_a_time_test.dart, test/navigation/run_openings_test.dart, test/support/home_fixtures.dart, test/ui/settings/measurement_setting_readers_test.dart (item 13 only: back to folders, never wider), test/ui/screen_cases/shell_cases.dart and units_cases.dart; the history: lib/ui/history/**, lib/navigation/routes/history_routes.dart, test/history/**, test/ui/screen_cases/history_cases.dart. NOT yours: lib/ui/run/** (K2, K3), lib/data/** (K1), lib/startup/**, lib/app.dart, lib/navigation/routes/run_routes.dart, integration_test/**. THE TEXTS: the keys whose name starts with "closing", "history" or "runStart" (C's, H's and E's), and the two keys of M4 that item 21 names (unitInProgressNotice, refusalRunInProgress); a new key of yours goes after an anchor of your own placed after the last key of the prefix it belongs to.`

const K4_LIST = `THE LIST OF K4 (the closing screens, the entry points and the history; D67 (d): "the 'should' of the reviews of C, D66 (e) for E and H, (c) above, and the lines of a completion shown also when the confirmation was taken off while the completion was written"). ${ITEM_FORM}

FIRST: WHAT MAKES A DIVER SEE SOMETHING WRONG.
1. A REFUSED COMPLETION STAYS ON SCREEN. Wrong: lib/ui/run_closing/confirmation_screen.dart ("blockers = refused ?? view.blockers") keeps the refused list for the life of the page: once the view no longer has a blocker, TX4 does not come back, and blockers already answered stay listed (probe U4). Do: the reviewer's recommendation: clear _refused and _notJudged on each new read. Test: a completion refused, then a read with no blocker: TX4 is back and the list is the view's. Reference: wave-3-review-c-outcomes.md "Should" 1.
2. THE LINES OF A COMPLETION ARE NOT LOST. Wrong: when the confirmation is removed while the completion write runs (openRun from the touch of an alert), the completion lands but TX5 and TX6 (REQUIREMENTS.md line 172) are never shown (probe U5; confirmation_screen.dart returns when unmounted). Do: decision D67 (d), "the lines of a completion shown also when the confirmation was taken off while the completion was written", by the reviewer's recommendation: show the completed screen through the navigator when the state is gone. Test: the confirmation taken off while the completion write is held, then let go: the screen of TX5 and TX6 is shown. Reference: wave-3-review-c-outcomes.md "Should" 2; D67 (d); D66 (b) had accepted the loss before.
3. THE HEADING OF THE WARNINGS ABOVE WHAT IS NOT RECORDED. Wrong: closingWarningsHeading, "Warnings that will be recorded", sits above "not judged" boxes, which are never recorded (rules.md line 245 and 2.4.4, as the domain-checker cites them). Do: the reviewer's recommendation: give the not-judged boxes their own heading, or leave them out of this section; the gate test's equality (_warningBoxes excludes RunNotJudged) then holds on a run that has one. Test: a confirmation with a not-judged entry: it is not under the heading of what will be recorded. Reference: wave-3-review-c-domain.md "Should" 1.
4. A REFUSAL FOR THE CELLS OUTLIVES ITS CAUSE. Wrong: the refusal of a start for the cells stays on screen after the diver enters the missing cell (the reviewer's probe printed "position 2 has no cell installed" with the cell now listed below). Do: the reviewer's fix: forget the refusal also on DataArea.cells and DataArea.units (the "concerns" of both view models, home and unit). Test: a refusal, then a cell entered: the refusal is gone and a start succeeds. Reference: wave-3-review-e.md "Should" 2; D66 (e), E.
5. ONE CLOCK FOR THE DATE AND THE TIME OF A START. Wrong: the date and the time of a start are taken from two readings of the clock: one second after midnight, a start can be dated the day before at 00:00. Do: take both from ONE instant, in your files (lib/app.dart is not part of this round). Test: a clock that crosses midnight between two readings: the date and the time of the start come from one instant. Reference: wave-3-review-e.md "Should" 4; D66 (e), E ("one clock for the date and the time of a start").
6. ONE FRENCH WORD FOR AN ABORTED CHECKLIST. Wrong: the history says "Interrompue / Ne pas plonger" (historyOutcomeAborted), the closing says "Abandonnée / Ne pas plonger" (closingAbortedOutcome, and TX16 uses the same word). Do: decision D67 (c), word for word: "The correction round makes the two keys say the same draft, the one of the closing"; both keys stay (which key holds TX7 is for the content-drafter, after the trip: D67 (e)); the description says the word waits for Arnaud's French. Test: the five languages of the two keys are equal. Reference: D67 (c); wave-3-review-c-domain.md "Should" 2; wave-3-review-c-outcomes.md "Should" 5.
7. THE HISTORY LIST FAILS WHOLE WHEN THE UNIT CANNOT BE READ. Wrong: a failing units().unit turns the whole list into "could not be read" (lib/ui/history/history_view_model.dart), although the runs could be read. Do: the reviewer's fix: catch it and keep the draft notice shown (decision 1 of the report of H: "shown when the unit cannot be read"). Test: the units repository fails: the list is drawn, with the notice. Reference: wave-3-review-h.md "Should" 5; D66 (e), H.

THEN: THE TESTS OF THE FAULTS THAT SURVIVED, AND THE ENGINEERING THE ROUND KEEPS.
8. THREE TESTS OF THE OUTCOMES. Do: "/run/completed" with an ABORTED run shows no line (G2; the same as D23 of the design review); TX7 of an unreadable run on the confirmation opens the abort dialog (R12); the first touch with a timer that is held or kept going asks nothing (R11). Reference: wave-3-review-c-outcomes.md "Should" 3; wave-3-review-c-design.md "Should" 4 (D23).
9. THE WARNINGS OF THE GATE TEST, PAIR BY PAIR. Wrong: the gate test compares the NUMBER of warnings shown with the rows of warningsOf, not which warnings they are. Do: compare (row, warning) pairs. Reference: wave-3-review-c-outcomes.md "Should" 4.
10. THE TESTS OF THE DESIGN OF THE CLOSING. Do: the critical line's style, checked as the NoticeBox style or its icon (D3); the not-judged box drawn neutral (D25); "Done" going to the unit (D20b); TX19 disabled while the abort runs (D15); the timers dialog refusing a touch outside (D8); the closing lines given back in place after a screen on top (D14); the 24 dp above the big button (D12); TX5 and TX6 large (D10). Not the screen cases of "Should" 5 (D67 (e): after the trip). Reference: wave-3-review-c-design.md "Should" 4.
11. THE FOUR SURVIVORS OF THE ENTRY POINTS. Do: F16 (scroll to the card that is not the default and assert it has no starts); F10 (a touch for run B while run A is on top opens B); F12b (on a small view, "Enter the cell" is not built before the touch and is in view after it); F3 (with two lists, the refusal is only under the one touched). Reference: wave-3-review-e.md "Should" 3; D66 (e) "the tests of four surviving faults".
12. THE DRAFT NOTICE WHEN THE UNIT CANNOT BE READ. Do: a list test with the unit unreadable in the units fake: the draft notice is shown (M16 has no test). Reference: wave-3-review-h.md "Should" 3; D66 (e), H.
13. THE CHECK OF THE SETTING RETURNS TO FOLDERS. Do: decision D66 (c): "on Thursday the choice moves into a helper of lib/ui/settings and the check returns to folders": chooseMeasurementSystem and a small "is the setting chosen / save it" helper move into a new file of lib/ui/settings/; the home files no longer name MeasurementSystem; test/ui/settings/measurement_setting_readers_test.dart loses its two exact files, and its "the check can fail" assertion stays. Reference: D66 (c); wave-3-review-e.md "Should" 1.
14. THE QUOTE OF TX17. Do: in test/ui/run_closing/closing_texts_test.dart the "Shown" quote of TX17 keeps the clause of Q23 (or marks the cut with an ellipsis), and the test compares the whole quote, not characters 7 to 60. Reference: wave-3-review-c-domain.md "Should" 3.

LAST: ACCESSIBILITY AND WORDING.
15. THE REASON FIELD HAS A NAME. Do: wrap the reason field of the abort (lib/ui/run_closing/abort_dialog.dart) in Semantics(label: texts.closingAbortReason, textField: true), as RunTextField does, with a test that reads the label. Reference: wave-3-review-c-design.md "Should" 1.
16. THE BLOCKERS ARE READ AND TESTED. Do: a hint on each blocker target that says a touch opens the step; a test of the reading order with blockers (it catches D1 and D22); a 64 dp check on a blocker (D2). Reference: wave-3-review-c-design.md "Should" 2.
17. "SAVING..." AT 7:1. Do: draw the busy button in its normal colours with its handler set to a no-op, instead of the disabled colours; the busy state in the 7:1 test. Reference: wave-3-review-c-design.md "Should" 3.
18. THE HEAD OF A RECORD REPEATS THE HEADER ROWS. Wrong: the diver, the date, the location and the buddy are shown twice on a record. Do: the reviewer's fix: drop them from RecordHead when the record is readable (an unreadable record keeps them: its rows are not drawn). Test: a readable record shows each once; an unreadable one shows them in its head. Reference: wave-3-review-h.md "Should" 4; D66 (e), H ("the head of a record repeats the header rows").
19. THE NOTICE OF A DIFFERING FINGERPRINT. Do: historyHashDiffers says, in the five languages, only what the check finds: "the record no longer matches the fingerprint stored when it was closed" (K1 corrects the doc comment of the seam with the same words). Reference: wave-3-review-h-domain.md D1.
20. "ON ITS DATE". Do: runStartRefusedCells says "on the date of the checklist" where it says "installed on its date", in the five languages (the reviewer's suggestion: "...holds exactly one cell installed on the date of the checklist: enter or correct the cells first."; the German "an ihrem Datum" has the same ambiguity). Reference: wave-3-review-e-domain.md "Should" 1; wave-3-review-e.md "Should" 6; D66 (e) "the sentence of the refusal (on the date of the checklist)".
21. THE TEXTS OF M4 THAT OMIT "ABORTED". Do: the implementer's English, word for word: unitInProgressNotice: "A checklist is in progress on this unit. Until it is completed, aborted or cancelled, its cells, its number of cells and its options cannot be changed, and the unit cannot be archived or deleted."; refusalRunInProgress: "A checklist is in progress on this unit: complete, abort or cancel it first."; the four translations follow, and the German says "cancelled" with a word that is not the word of "aborted" (today "abgebrochen" for both). Reference: wave-3-report-e.md, "Changes I need" 1 and 2; wave-3-review-e-domain.md "Remarks" 5; D65 (n) "the text of M4 that omits aborted".
22. "ALREADY COMPLETED: ABORTED" IN GERMAN. Wrong: closingAlreadyClosed reads "bereits abgeschlossen: Abgebrochen / Nicht tauchen", and "Abgeschlossen" is also the file's word for Completed. Do: a German draft that does not say "completed" for a closed run (the English says "closed"). Reference: wave-3-review-c-domain.md "Should" 5.

FAULTS (at least one per corrected item, among them): _refused kept after a new read; the completed screen not shown when the confirmation is gone; a not-judged box under the heading of what will be recorded; a refusal kept after a change of the cells; two readings of the clock; the two French words; the list that fails on the unit; the reason field with no name; the busy button in disabled colours; the head with the header rows on a readable record.`

const K4 = `You are called as the implementer of this project, for TASK K4 of the fourth wave of the trip build, THE ONE CORRECTION ROUND: the closing screens, the entry points and the history.

${RULES(SP + 'trip-k4')}
THEN, for your task: ${M5}wave-3-report-c.md, wave-3-review-c-outcomes.md, wave-3-review-c-design.md, wave-3-review-c-domain.md (whole); ${M5}wave-3-report-e.md, wave-3-review-e.md, wave-3-review-e-domain.md, wave-3-round-report-e.md, wave-3-round-review-e.md; ${M5}wave-3-report-h.md, wave-3-review-h.md, wave-3-review-h-domain.md; the closing screens, the entry points, the history and their tests.

${K4_FILES}

${K4_LIST}

${REPORT}
`

// ---------------------------------------------------------------- X

const X_LIST = `WHAT YOU BUILD: integration_test/outcomes_test.dart, NEW: the integration test of the outcomes of the trip build (the plan, section 3, "Wave 4": "X: integration_test/outcomes_test.dart (one completed, one aborted, one cancelled)"; section 7, device test 3; map-m7.md, W10: "do the trip part now (one completed, one aborted, one cancelled, on Genymotion before the build)"). Its manner is the manner of integration_test/save_and_kill_test.dart and timer_background_test.dart: read both, whole, headers first.
1. THE APPLICATION AS IT STARTS. startApplication with the real start-up, the real runs repository and the shipped Sidewinder list (as the helper _start of save_and_kill_test.dart: the disclaimer accepted, the home screen waited for). The unit of the test and its cells may be made through the units repository as save_and_kill_test.dart does (that is M4, not what you prove; a TEST FIXTURE, INVENTED name, and cells installed on the date of the run so that the start is not refused: D61 (a)). Everything else goes THROUGH THE SCREENS, by the keys that the reports give (${M5}wave-3-report-e.md and wave-3-report-c.md, "FOR WAVE 4"; wave-3-report-h.md, "FOR WAVE 4"): "startList:<definitionId>" on the screen of the unit or the home screen; the dialog "startSystemDialog" with "startSystem:metric" when Metric or Imperial is not chosen yet (D65 (f)); the run screen; "closingComplete" (the big button), "closingCompleteConfirm" (TX4 on the confirmation), "closingAbortOpen" (TX7 on the confirmation); "closingMenu" with "closingMenuAbort" and "closingMenuCancel" (the menu READS THE RUN before it opens: wait for the item, then for the end of its animation); the abort dialog "closingAbortReason", "closingAbortConfirm", "closingAbortBack"; the cancel dialog "closingCancelConfirm", "closingCancelBack"; the running-timer dialog "closingTimersStop", "closingTimersBack"; after a completion "/run/completed" above home ("closingDone" goes to the unit); after an abort the screen of the unit; after a cancel home; "pastChecklists" on the screen of the unit opens the history (HistoryRoutes), whose rows open the read-only record. Check each key in the code before you use it; a key that is not there is a finding, not a guess.
2. ONE RUN COMPLETED: every mandatory step and every mandatory value answered, the values with INVENTED readings, each named as invented in a constant of its own (as save_and_kill_test.dart names its fixtures), the steps and values to answer found from the view or the frozen list (the blockers of the confirmation list what is still missing: use them to find what to answer, never a list typed from memory); the two touches (TX4 on the big button, then TX4 on the confirmation: Arnaud's "Yes." to Q24; REQUIREMENTS.md line 171 still says one click, W8 open: name the test "present behaviour, not decided (W8)" for that part); the two closing lines (TX5 and TX6, read from assets/checklists/app-texts.json, never typed); then the history of the unit lists the run as completed, and its record shows what was typed, value by value, read back from the screen and compared with the invented constants. What the confirmation says about warnings with the invented readings is read from the screen and printed, never asserted from a number of yours.
3. ONE RUN ABORTED WITH A REASON: started again on the same unit; a few steps answered; the abort from the bar (TX14) with a reason (INVENTED) and its second confirmation; no closing line (TX5, TX6 absent); the history lists it as aborted (TX7) with its reason, and its record says so.
4. ONE RUN CANCELLED: started again; a step answered; the cancel with its confirmation; nothing of it in the history (REQUIREMENTS.md line 168: "a cancelled checklist is not recorded"); then a new run CAN start (the start succeeds and opens its screen), and that new run is cancelled too, so that the test leaves no run in progress.
5. THE REQUIREMENTS IT PROVES: each test names, beside the sentence of REQUIREMENTS.md it quotes word for word (lines 167 to 178; the identifiers of docs/step-7/requirements-reading.md; the gate test of C, test/completion/outcomes_test.dart, shows which it names), only what it proves through the application as it starts, and its name says which part.
6. THE PHASES. With no phase (tools/check.sh, the Linux target), the three outcomes run on temporary folders, as the default phase of save_and_kill_test.dart does; a device run takes a dart-define (for example OUTCOMES_PHASE) ONLY if a device needs one (the folders of the installed application, so that the device tester can look at the history on the phone after); if it needs none, the header says why. The header says, as the other two do, how the device tester runs it (the commands) and what each phase prints: ONE line per outcome that starts with "OUTCOMES:" (the run, its outcome, what the history shows), and a last line with the run left in progress (none).
7. THE WAITS. Never a bare pumpAndSettle while a real read runs: wait for the run screen to have read its run, and for each screen, with a loop of real time as _start of save_and_kill_test.dart does (decision D67 (a): the rule of settleOnData, whose helper is in test/; take its manner, not its import, if an integration test cannot import it). The test must not make tools/check.sh fail on Linux nor pass its time limit (it runs "flutter test integration_test -d linux" with a timeout of 900 s: measure your file's time and say it).
8. A DEFECT OF THE APPLICATION. If the test finds that the application does something wrong (an outcome not reached through the screens, a value recorded otherwise than typed, a key missing, a run left in progress), you do NOT correct the application: you report it FIRST, with what the test printed and the line of the code you suspect, and the test that shows it stays in a commit of its own, marked skip with the reason, so that tools/check.sh still exits 0 (the main session decides).`

const X_FILES = `YOUR FILES: integration_test/outcomes_test.dart (new), and NOTHING of lib/, test/, tools/ or the .arb files. You add no text. If you need a key or a hook in the application, write it under "Changes I need in files that are not mine" and work without it.`

const X = `You are called as the implementer of this project, for TASK X of the fourth wave of the trip build: THE INTEGRATION TEST OF THE OUTCOMES (one checklist completed, one aborted, one cancelled), the test that the device tester runs on Friday (the plan, section 7, test 3) before the build on Arnaud's phone.

${RULES(SP + 'trip-x')}
THEN, for your task: integration_test/save_and_kill_test.dart and integration_test/timer_background_test.dart (whole: your pattern); ${M5}trip-build-plan.md, section 3 ("Wave 4") and section 7; ${M5}map-m7.md, sections C (W4, W9, W10) and E; the sections "FOR WAVE 4" and "FOR THE DEVICE TESTER" of ${M5}wave-3-report-g.md, wave-3-report-g-part-2.md, wave-3-review-g.md, wave-3-report-e.md, wave-3-review-e.md, wave-3-round-report-e.md, wave-3-round-review-e.md, wave-3-report-h.md, wave-3-review-h.md, wave-3-report-c.md, wave-3-review-c-outcomes.md, wave-3-review-c-design.md; the gate test of C, test/completion/outcomes_test.dart (what it proves on the widgets: you prove it on the application as it starts); docs/step-7/views/sidewinder.view.md (the list as a diver reads it). What they tell you, among others: beforeClosing stops and saves the running timers at the first touch of the big button, and a completion asked while a timer runs asks first (D66 (a)); a cancel does not go through beforeClosing (wave-3-report-c.md, section 6, point 5); openRun takes off what is above the run screen (D66 (b)); with a run in progress at the start the home screen is under the run screen; a cancelled run is not listed, and the identifier of a cancelled run is used again by the next run (D65 (d)).

${X_FILES}

${X_LIST}

FAULTS (in the copy of your scratch folder, in lib/ of the copy only, never in your worktree): a completion in ONE touch; the closing lines after an abort; a cancelled run listed in the history; a value recorded other than typed (change the saved text in the copy's queue); the abort reason dropped: each must make your test fail; say what it printed.

${REPORT}
`

// ---------------------------------------------------------------- the review

const REVIEW = (task, what, impl, list, probes, scratch) => `You are called as the reviewer of this project.

You read ${what}, task ${task} of the fourth wave of THE TRIP BUILD, the ONE correction round. ${SITUATION}

If you say "merge", the branch goes to main, and the domain-checker of a whole Sidewinder run on the merged tree, the device tests of Friday and the build on Arnaud's phone on Saturday stand on it; there is no other round before the trip. Say "do not merge yet" only for what makes a diver see or record something wrong, lose what he typed, or breaks what another task or the device tests rely on; everything else goes under "Should be corrected", with where (the main session before the merge, or after the trip).

Commit to read: ${impl.end_commit} (branch ${impl.branch}, cut from main at ${args.main}); the change is "GIT_OPTIONAL_LOCKS=0 git diff ${args.main} ${impl.end_commit}". YOUR CHECKOUT: you are given a NEW git worktree of your own; make it a detached checkout of the commit to read: "git checkout --detach ${impl.end_commit}", then check "git rev-parse --show-toplevel" and "git rev-parse HEAD". A new checkout has no packages and no generated files: run tools/check.sh in it once, first (some minutes); report its last lines, its exit code, and git status --short before and after. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH). You commit nothing and change no file of the checkout beyond what tools/check.sh generates.

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${scratch} (create it). Every copy, probe and output goes there. Never write or delete anything else under /tmp, nothing in the main checkout ${ROOT} nor in another worktree. /tmp is a memory disk with a quota: keep at most one copy of the project, and delete its build and .dart_tool folders when you have finished. You start no device.

READ, in your checkout: REQUIREMENTS.md (the sentences that the task names); decisions D60 to D68 of docs/step-7/decisions.md; the plan ${M5}trip-build-plan.md (sections 3, 5 and 7); THE LIST OF THE TASK, below, and for each item the section of the review that it cites; the rules that bound the implementer: tools/workflows/trip-wave-4.js, the constant RULES; then the report of the implementer, at the end of this brief (trust none of its claims).

Rules that your instructions may not hold yet: Arnaud has asked for fewer questions (decision D20): a point of engineering or of presentation is a finding with the correction you recommend, never a question for him; only a diving question that no file answers goes under "Questions for Arnaud". NOTHING FROM MEMORY: nothing about rebreathers, cells, limits or durations is taken from what you know; you compare the code and its tests with REQUIREMENTS.md, the sheets, the generated files and the decisions, and say where two differ. A thing is right only when a fault made in a copy makes a test of the repository fail.

YOUR LENS, and only it:
(1) EACH NUMBERED ITEM OF THE LIST, corrected or not: for each, what the report says (corrected, already done, stopped, not reached) and what you find in the code: is it corrected as the item says (or as the decision it cites says), and does a test fail without it (make the fault the item names in your copy: does a test fail?). An item said "already done": find the test that fails on its fault. An item "stopped": is the reason true.
(2) THE FIRST GROUP OF THE LIST BY YOUR OWN PROBES (what a diver sees or records): ${probes}
(3) THE IMPLEMENTER'S FAULTS: run again at least five of them in your copy, and plant at least eight of your own on the items it corrected.
(4) NOTHING ELSE CHANGED: the diff holds only what the list names (list every hunk that no item names: a refactoring, a renaming, a file of another task); the files of the other tasks are untouched; in the five .arb files, only keys of the task's prefixes, each change in the five files, descriptions kept.
(5) NO ASSERTION WEAKENED: every changed line of an existing test, with its reason; a test removed or skipped; a check of the repository loosened (the wall, the check of the setting, the gate lines).
(6) THE SEAMS: a change of runs_repository.dart, run_view.dart, run_row_parts.dart, timer_alerts.dart, route_arguments.dart or the closing constructors: is it the one the list names, an addition with a default, and what does it change for the other four tasks merged at the same time.

THE LIST OF THE TASK:
${list}

Your report: tools/check.sh; point by point of your lens, what holds and what does not, with the evidence; the items one by one; the faults and which test each failed, or none; then "Must be corrected before the merge", "Should be corrected" (say where), "Remarks"; "FOR THE DEVICE TESTER" and "FOR THE DOMAIN-CHECKER OF THE WHOLE RUN": what they must know that the report does not say; "Questions for Arnaud" (or "none"); then one line: your verdict, "merge" or "do not merge yet". Keep it as short as the findings allow.

THE REPORT OF THE IMPLEMENTER:
${impl.report}`

const X_REVIEW_LIST = `${X_FILES}

${X_LIST}`

const SCHEMA = {
  type: 'object',
  properties: {
    worktree: { type: 'string' },
    branch: { type: 'string' },
    start_commit: { type: 'string' },
    end_commit: { type: 'string' },
    check_exit_code: { type: 'integer' },
    seam_changed: { type: 'boolean', description: 'true if you changed or added a member of a seam' },
    advisor_called: { type: 'boolean' },
    items_corrected: { type: 'integer', description: 'the number of items of your list corrected in this task' },
    items_already_done: { type: 'integer' },
    items_stopped: { type: 'integer', description: 'items stopped on a point that needs the main session' },
    items_not_reached: { type: 'integer' },
    app_defect_found: { type: 'boolean', description: 'task X only: true if the test found a defect of the application' },
    stopped: { type: 'boolean', description: 'true ONLY if you stopped the WHOLE task before the end on a point that needs the main session' },
    stopped_on: { type: 'string' },
    report: { type: 'string', description: 'the whole final report, in markdown' },
  },
  required: ['worktree', 'branch', 'end_commit', 'check_exit_code', 'stopped', 'report'],
}

const impl = (prompt, label, phaseName) => agent(prompt, { label, phase: phaseName, agentType: 'implementer', isolation: 'worktree', schema: SCHEMA })
const ok = (r) => r && !r.stopped && r.check_exit_code === 0
const review = (prompt, label) => agent(prompt, { label, phase: 'Review', agentType: 'reviewer', isolation: 'worktree' })

const CONT = (name, left) => `A FIRST IMPLEMENTER OF THIS TASK WAS CUT BY A USAGE LIMIT of the account, in the middle of its work and before any report. YOU CONTINUE IT; this paragraph wins over the brief below where they differ.
WHERE YOU WORK. You are NOT given a new worktree: where the brief says "a NEW git worktree of your own", read: the worktree of the task, ${left.worktree} (branch ${left.branch}, at ${left.commit}: ${left.commits} commits of the first implementer on top of main at ${args.main}). Start every Bash call with "cd ${left.worktree} &&"; check first "git rev-parse --show-toplevel", "git branch --show-current", "git rev-parse --short HEAD" (${left.commit}) and "git status --short". ${left.uncommitted ? 'THE TREE IS NOT CLEAN: the first implementer left uncommitted edits in ' + left.uncommitted + '. Read "git diff" first: they are the item it was working on when it was cut. Finish that item and commit it, or, if an edit is half made and you do not take it, edit the file back by hand (no git command that rewrites a file).' : 'The tree is clean.'} The packages and the generated code are there. The scratch folder that the brief names is yours now: it holds the logs of the first implementer and its tools; if it holds a copy of the project, a fault may be half made in it: delete that copy and make a new one when you need one.
WHAT YOU DO, in this order. (a) Read "git log ${args.main}..HEAD" and the diff of each commit: that is what was done; each commit names the items of the list it corrects; nobody has reviewed it and no report says what it is. (b) Run tools/check.sh on the branch as it stands and report its exit code and last lines; whatever fails is yours to correct. (c) Go through THE LIST of the brief below, item by item, in its order, against the code and the tests: for each, "corrected" (the commit, and the test that fails without it: plant the fault that the item names in a copy and say what the test printed; a fault whose result is already recorded in the logs of the first implementer need not be planted again: say which you took from those logs), "already done", "NOT IN THIS ROUND" as the list marks it, or STILL TO DO: then do it, one commit per item, its number in the message. COMMIT AS SOON AS AN ITEM STANDS: the limit may cut you too, and only what is committed is kept. (d) tools/check.sh at exit 0 on your last commit, with a clean tree. (e) The final report, WHOLE, as the brief asks it, written as the report of the task (you answer for all of it). In the structured answer, worktree and branch are those above.

THE BRIEF OF THE TASK:

`

const run = async (key, brief, what, list, probes) => {
  const name = key.toUpperCase()
  const left = args.left[key]
  if (!left) throw new Error('args.left has nothing for ' + key)
  const r = await agent(CONT(name, left) + brief, { label: `implementer ${name}, continued: ${what}`, phase: name, agentType: 'implementer', schema: SCHEMA })
  if (!ok(r)) return { impl: r, review: null }
  const rv = await review(REVIEW(name, what, r, list, probes, SP + 'rv-trip-' + key), `reviewer: ${name}, the list, the faults, nothing else changed`)
  return { impl: r, review: rv }
}

const TASKS = {
  k1: () => run('k1', K1, 'the repository and the layer (the correction round)', K1_FILES + '\n\n' + K1_LIST,
    'on a file database seeded from the shipped files, through the real runs repository: (a) a run in progress with a reading saved at a position; correct the installation date of that cell to after the date of the run, then to a date that changes nothing at the date of the run, then its removal date to before the date of the run: each is refused or accepted as item 1 says, the cell row is unchanged after a refusal, and in every case the reading is still in the view at its position with its target; the same corrections on a unit with no run in progress are accepted; (b) with the unit as M4 lets a diver manage it (the screens of a cell are not yours: use the units repository), what a diver is told by the refusal: the typed Refusal that the layer gives, and that the screen of a cell of M4 has a text for it (read lib/ui/units for Refusal.runInProgress); (c) a weight typed in pounds on the shipped Sidewinder list (the value of row R24): what is stored and what is shown back, against the factor quoted in decision D65 (a); (d) a run whose row has a kind not decided and no tick (an invented list): the completion is refused with the question of the kind.'),
  k2: () => run('k2', K2, 'the run screen (the correction round)', K2_FILES + '\n\n' + K2_LIST,
    'on the joined screen with the REAL queue and, for (a) and (b), the real repository over a file database: (a) Start, Stop, Run again, the end, Keep going, Stop on R37 or R46: each write reaches the store (count them); (b) a Stop held in the queue, the application sent to the background and back after the end: the time held stored is the stop; (c) type "1", "12", leave, then a stale read: the field shows "12"; (d) a double tap whose read lands between the touches: one write, the step in the asked state; (e) two openings of one run in one frame, the second with a row: one screen, the row in view; (f) a closed Sidewinder run and a record (K4\'s screen uses these rows): one colon on each header line; (g) too many decimals: the message says so; (h) a closed run and a record: the one line under the ages of row R10 (item 21), and not on a run in progress.'),
  k3: () => run('k3', K3, 'the timer and worksheet parts and the timer alerts (the correction round)', K3_FILES + '\n\n' + K3_LIST,
    '(a) a failed write of the end of R46 (a failing fake), then the failure cleared and a new view: the end is written or "Run again" offered, and nothing wrong stored; (b) a start-up whose data opens slower than two seconds, launched by the touch of an alert: the run opens; (c) the phases of integration_test/timer_background_test.dart read with the reach "exact alarms refused": "background" and "schedule" fail, the phase of the refused case passes, the Linux phase passes; (d) the ticker after the lifecycle goes to hidden: no tick, and the time left is right after resumed.'),
  k4: () => run('k4', K4, 'the closing screens, the entry points and the history (the correction round)', K4_FILES + '\n\n' + K4_LIST,
    '(a) a completion refused, then the blockers answered: TX4 comes back and the list is the view\'s; (b) the confirmation taken off by openRun while the completion write is held, then let go: TX5 and TX6 are shown; (c) a confirmation with a not-judged entry: it is not under the heading of what will be recorded; (d) a refusal for the cells, then the cell entered (on a real database): the refusal goes, the next start succeeds; (e) a clock that crosses midnight between two readings: the start has one instant; (f) the two French keys of an aborted checklist; (g) the units repository failing under the history list: the list and the draft notice are drawn.'),
  x: () => run('x', X, 'the integration test of the outcomes (integration_test/outcomes_test.dart)', X_REVIEW_LIST,
    'run integration_test/outcomes_test.dart alone on the Linux target (the command of tools/check.sh for the integration tests, with your own temporary folders) and read what it prints; then in a copy plant in lib/: a completion in one touch; the closing lines after an abort; a cancelled run listed in the history; a typed value recorded otherwise; an abort that drops its reason; a run left in progress at the end: each must make the test fail. Check that every step goes through the screens (no call of the runs repository but what the header says is set-up), that every reading is named INVENTED, that each requirement named is proved by what the test does, that its time fits the timeout of tools/check.sh, and that the device instructions of its header are enough for a device tester. A defect of the application that the test found: is it real (reproduce it), and is the skip that keeps tools/check.sh at 0 said as such.'),
}

const wanted = (args.tasks || []).filter((t) => TASKS[t])
if (wanted.length === 0) throw new Error('args.tasks names no task of this wave')
log(`tasks of this launch: ${wanted.join(', ')}`)
const results = await parallel(wanted.map((t) => TASKS[t]))
const out = {}
wanted.forEach((t, i) => { out[t] = results[i] })
return out
