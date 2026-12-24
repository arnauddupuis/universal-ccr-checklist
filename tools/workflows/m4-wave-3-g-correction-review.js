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
  name: 'm4-wave-3-g-correction-review',
  description: 'Milestone M4, third wave, task G: two reviewers on Opus 5.5 run the probes and faults of the first reviews again on the corrected branch, each in its own detached checkout',
  phases: [
    { title: 'Review', detail: 'the wall test; the frame, the reading order of a unit card and the tests of every screen' },
  ],
}

// args: { base: main at the launch, before: the commit that the first reviews read, start: the head before the corrections,
//         wall: the end of the first correction round, commit: the head of the branch with main merged }

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const WT = ROOT + '/.claude/worktrees/'
const M4 = 'docs/step-7/reviews/m4/'
const SP = '/tmp/claude-1000/s/825097398976/scratchpad/'

const COMMON = (checkout, scratch, files) => `You are called as the reviewer of this project.

Milestone: M4, "Units, cells, settings" (docs/step-5/plan.md, "Milestones", row M4; its gate is the row M4 of docs/step-7/gates.md). You read the CORRECTION ROUND of task G of its third wave (the wall that keeps the screens off the database layer, the frame of the screens, the home screen). The task was reviewed at commit ${args.before}; the main session decided what to do with each finding (decision D51 of docs/step-7/decisions.md), and two implementers corrected, one after the other. You say, for each correction, whether it is closed, and what the corrections broke. Tasks H (the settings and the editor of the levels) and I (the units and the cells) are cut from this branch as soon as it is merged: if your verdict is "merge", it goes to main.

Commit to read: ${args.commit} (branch worktree-wf_725792d9-b37-1, with main at ${args.base} merged into it; main gained meanwhile a growth of the checklist file format and of the rules, which is not yours to review). The corrections are "GIT_OPTIONAL_LOCKS=0 git diff ${args.start} ${args.wall}" (the wall test) and "GIT_OPTIONAL_LOCKS=0 git diff ${args.wall} f0e7227" (the frame and the home screen). Your checkout, a detached checkout of ${args.commit} made for you alone: ${checkout}. YOUR SHELL MAY START IN ANOTHER FOLDER: go into your checkout first and check "git rev-parse --show-toplevel" and "git rev-parse HEAD". A new checkout has no packages and no generated files: run tools/check.sh in it once, first (some minutes); report its last lines, its exit code, and git status --short before and after. This is the FIRST run of the whole check on the corrected branch together with what main gained: a failure there is a finding, said first.

DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: it runs on another model and Arnaud has asked that sub-agents never use it. Decide by yourself and report.

YOUR SCRATCH FOLDER, yours alone: ${scratch} (create it). Every copy, probe and output goes there. Never write or delete anything else under /tmp, nothing in the checkout beyond what tools/check.sh generates, nothing in the main checkout ${ROOT} nor in another worktree (other agents are at work under .claude/worktrees). /tmp is a memory disk with a quota: keep at most one copy of the project, and delete its build and .dart_tool folders when you have finished. You start no device and build no Android package.

READ, in your checkout: ${files}; the brief of the corrections, tools/workflows/m4-wave-3-g-corrections.js (the constant COMMON and the part of your lens: its numbered corrections are your list); decision D51, with D44 to D49.

Rules that your instructions may not hold yet: Arnaud, the domain expert, has asked for fewer questions (decision D20): a point of engineering or of presentation is a finding with the correction you recommend, never a question for him; only a diving question that no file answers goes under "Questions for Arnaud". Nothing from memory. The decisions are choices of the main session, not requirements: a place where the code departs from them is a finding; a place where one of them cannot hold is a finding too. The first reviewers left their probes and fault scripts on this machine, read only: RUN THEM AGAIN on this commit (copy what you need into your scratch folder and adapt it to the changed code). A correction is "closed" only when the probe or the fault that proved the finding now gives the right thing AND a fault made in a copy makes a test of the repository fail. A correction reported "done" that a probe still breaks is the finding that matters most.

Your report: tools/check.sh; for each numbered correction, "closed" or "not closed" with the evidence; then the findings in three groups: "Must be corrected before the merge", "Should be corrected, can come later" (say where: tasks H and I, wave 4, the gate), "Remarks"; "Questions for Arnaud" (or "none"); then one line: your verdict, "merge" or "do not merge yet". Keep it as short as the findings allow.
`

const WALL = COMMON(WT + 'review-gc-wall', SP + 'rc-g-wall',
  M4 + 'wave-3-review-g-wall.md (the first review of your lens) and the report of the corrections ' + M4 + 'wave-3-correction-report-g-wall.md (trust none of its claims)') + `
YOUR LENS: the wall test after its correction (test/data/repositories/wall.dart, screens_reach_the_repositories_test.dart and its fixtures; the paragraph "A screen imports the repositories, never the layer" of docs/step-7/database.md): the constant WALL of the brief, corrections 1 to 6. Another reviewer reads the frame and the home screen: do not repeat that. The probes of the first review: ${SP}rv-g-wall (its probes P1 to P13 under copy or tools, tools/faults.py with its 21 faults); the author's: ${SP}m4w3-g-wall-2 (probes, tools/faults.py with 50 faults, faults-final.out).
1. The thirteen probes of the first review, each put where it was (lib/core, lib/app.dart, a new folder, lib/startup, the three screen folders): refused by the test or by the analysis, or NOT refused. Then get around the test again, with at least twelve NEW ways: the selection is now "every file of lib/ is a screen but lib/data/, lib/startup/, lib/reminders/ and lib/main.dart": what can a file of those four places hand to a screen that the rules of "a file a screen may import" do not see (lib/startup/application_data.dart is the one file of lib/startup that a screen may import: what does it export, and through it?); lib/reminders is refused to every screen: wave 4 must wire the scheduler from lib/app.dart, which is now read as a screen: is that possible at all without an exception, and does the report say how; lib/rules and lib/platform are screens now: do they pass honestly, or by an exception; a generated file (lib/l10n, *.g.dart): is it read; a file with a syntax error: does the test fail loudly.
2. The dynamic calls (correction 2): every form that the first review found (P6, P7, P8) and the forms that the author added; then false refusals: does ordinary code of a screen now fail the test (a call on a type parameter with a real bound, a callback of a typed function, a pattern on a sealed class, "==" on two typed values, a JSON map read in lib/core or lib/platform)? A test that refuses honest code will be loosened by the next implementer: find what it would push them to loosen.
3. The fixtures (correction 3): the 21 faults of the first review in the test's own code, and twelve of your own, each run: which test fails, or none. The author reports one that passes (the case of a top-level variable, "never reached"): check that claim.
4. The seam of the deletions (correction 4): a screen that calls, tears off, or names by symbol deleteUnit or deleteCell of the repository is refused everywhere but in lib/ui/common/diver_deletions.dart; a screen that reaches the same write another way (through an alias of the repository's type, an extension, a helper of lib/core that takes the repository) is refused or not.
5. database.md, the paragraph, sentence by sentence against the test: the gaps it names are the gaps you found, no fewer.
6. The time of the test inside the whole check, and whether it can fail for a reason that is not the code (the order of the files, the machine's load).
`

const FRAME = COMMON(WT + 'review-gc-frame', SP + 'rc-g-frame',
  M4 + 'wave-3-review-g-a11y.md, ' + M4 + 'wave-3-review-g-frame.md and ' + M4 + 'wave-3-review-g-domain.md (the three first reviews of your lens) and the report of the corrections ' + M4 + 'wave-3-correction-report-g-frame-and-home.md (trust none of its claims)') + `
YOUR LENS: the frame and the home screen after their correction: the function FRAME of the brief, corrections 1 to 8. Another reviewer reads the wall test: do not repeat that. The probes of the first reviews: ${SP}rv-g-a11y (its faults F1 to F13 and its probes), ${SP}rv-g-frame (scripts/faults.py with M1 to M10 and O1 to O17, the probes P1 to P8), ${SP}rv-g-domain; the author's: ${SP}m4w3-g-2.
1. What a screen reader reads of the card of a unit (correction 1): the author did NOT keep a merge of what is drawn; the card now carries one label BUILT from the same texts, and hides its children. Is what is read exactly what is drawn, in the order drawn, for every state (no warning, an info, a warning that is "at least", "cannot be judged", the draft notice, two cells with one warning each, a position with no cell, five positions, the notice of an edited limit), in the five languages? Can the label and the drawing come apart (change one in a copy: which test fails)? One long label for a card with five cells and several warnings: is that usable, or should each cell be a node of its own inside a card that stays one target (say what the interface research, docs/step-5/research/uiux.md, asks; cite the rule)? The shared widget that task I reuses for the screen of a unit: drawn on its own, each line is a node, in order.
2. The tests of every screen (correction 2): the faults F3, F5 and F13 of the first review now fail; the contrast is checked on real Text widgets of the whole screen in the four themes; a screen of a route file that is in no case fails a test (add a route in a copy); the 200% case with long names: a cut text fails a test. The author left the app bar OUT of the cut-text check because the title "Universal CCR Checklist" is cut at 200% on a narrow phone: say what the research asks (rule R2.9), and what the smallest correction is (the title on two lines, a shorter title in the bar: REQUIREMENTS.md, "Name", gives "CCR Checklist" as the name under the icon), so that the main session can decide it before H and I copy the bar.
3. The base of a view model (correction 4): the probes P1, P1b, P2 and the faults O1, O3 of the first review; the latch "gone" (after "gone", a signal reads nothing, also when a new row takes the same number; it is opt-in: what does a view model of a row do if its author forgets to opt in, and does the section "For tasks H and I" say it clearly enough to be followed); the signals merged into one more read: find a sequence where a change is LOST (a signal that arrives after the follow-up read started and before it ended), or where the screen shows data older than the last change for ever; a new day during a read; the author says the reviewer's P1b "still prints ScreenLoading": read why, and say whether a screen can stay on "loading" for ever.
4. The fakes, the ScreenCase clock, the routes with wrong arguments (correction 5); the seam of the deletions (correction 6: a call returns normally once the deletion is kept; what a screen shows when the phone fails afterwards); the texts (correction 7): the table of the texts that changed, in the five languages: the date first, the same numbers and placeholders in all five, "(edited)" beside the number.
5. The faults M1 to M10 and O1 to O17 of the first frame review and F1 to F13 of the accessibility review, all of them again: which fail a test now, which still pass; and ten of your own in the lines that this round changed.
6. The section "What changes in 'For tasks H and I'" of the correction report, line by line against the code: H and I are cut from it tomorrow. Whatever is wrong or missing there costs two tasks. Write, at the end of your report, the corrected lines if any.
7. What main gained meanwhile and the home screen: the rules have a new reason for "not judged" (partNotFilledByDiver) and the format new value types; the home screen shows the reasons of "cannot be judged" for the age of a cell through a default text: is that still right, and does anything of the home screen read a value type?
`

phase('Review')
const [wall, frame] = await parallel([
  () => agent(WALL, { label: 'reviewer: G corrected, the wall test', phase: 'Review', agentType: 'reviewer' }),
  () => agent(FRAME, { label: 'reviewer: G corrected, the frame, the unit card, the tests of every screen', phase: 'Review', agentType: 'reviewer' }),
])
return { wall, frame }
