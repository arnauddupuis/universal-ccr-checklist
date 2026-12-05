# Handoff

State of the project for a session that starts with no memory of the previous ones. Read [CLAUDE.md](../CLAUDE.md) and [REQUIREMENTS.md](../REQUIREMENTS.md) first; this file only adds what they do not say.

Last updated: 2026-12-04, late in the evening (the clock of this machine, US Pacific time), at the end of step 6. The plan is validated. Step 7, the development, has not started.

## Do this first

Arnaud validated the plan on 2026-12-04. His words: "The defaults stand and I validate the plan." The same message ended with: "Update the handoff, I'll clear the context before we start phase 7." Step 7 follows the validated plan in REQUIREMENTS.md, and he named it as what starts next. **Step 7 is open. No application code exists yet.** (The lesson "'Before we start' was not one" under "How Arnaud works" is about an earlier message of the same day, before he had validated.)

1. Run `git status` and `git log --oneline -5`. Arnaud sometimes edits or commits files himself between turns.
2. Read, whole: CLAUDE.md, REQUIREMENTS.md, and the plan, [step-5/plan.md](step-5/plan.md). The plan is longer than one read: read it in two parts, so that you do not miss its end, where "Validation" and "Open" are. The plan is what he validated: technical choices, data model, milestones M0 to M12 and the content stream MC, three gates, the defaults P1 to P31, and the record of his answers.
3. Tell him in a few lines what you start with and how many agents you launch, then start milestone M0. Do not ask again anything that is in "Answers from Arnaud" of the plan.
4. Do the "First actions of M0" below, in order, before any application code.

### First actions of M0

Each was agreed by Arnaud; the reference is to his answer in the plan.

1. **Probe the agent personas** (see "Agent personas" below): run `tools/workflows/agent-personas-probe.js` as a workflow. If the session may not start a workflow, call `device-tester` and `documenter` one by one through the Agent tool with a harmless read-only task. Only the implementer must wait: called before actions 3 and 4 it would get a worktree from the remote `main`. Check in the workflow records that `device-tester` and `documenter` now run on `claude-opus-5-5`.
2. **CLAUDE.md, the rule on commits** (A37 c: he was shown the new sentence in the chat on 2026-12-04 and answered yes). Replace the sentence "Only the main session commits. Sub-agents run no git command that changes the repository: parallel commits in one working tree collide." by: "A sub-agent may commit only on the branch of its own git worktree. Only the main session commits on `main` and merges into it." Change nothing else in CLAUDE.md without asking him.
3. **A project settings file** (agreed on 2026-12-04): agent worktrees start from the local `main`, which is far ahead of the remote (`{"worktree": {"baseRef": "head"}}`), and a list of commands agents may run without asking. The sketch is in [step-5/research/build-test.md](step-5/research/build-test.md), section 7.4. Check the current settings reference of Claude Code for the file and the keys before writing it; the research did not find which file holds `worktree.baseRef`.
4. **`.gitignore`**: it is empty. Ignore `.claude/worktrees/` before the first implementer call, and add the ignore rules of the Flutter template when the project is created. From then on add files to a commit by path, never with `git add -A`.
5. **`.genymotion.json`** allowing 10 cloud devices (A37 d). The skill stops at 5 without it.
6. **One throwaway call of the implementer** through the Agent tool, to see whether it gets its own worktree and from which commit. From a workflow it did not (see below). Give it milestone M0, an empty set of files, and the task: run step 1 of "How to work" and report; change and commit nothing. Afterwards remove the worktree and the branch it left.
7. **A new line by line reading of REQUIREMENTS.md**, which changed a lot since the reading of 2026-12-02, then the coverage table regenerated from it. Write the new reading as a new file and leave [step-5/research/requirements-trace.md](step-5/research/requirements-trace.md) as the record of 2026-12-02: the plan cites its sections, and `tools/step5-plan/generate.py` reads it and asserts 221 rows. Keep a requirement's number where the requirement did not change, since the plan names requirements by number. Then point the coverage part of the script at the new file, and update the sentences that say the coverage keeps the wording of 2026-12-02 (this file, and "Read first" in the implementer and reviewer personas).
8. **Then the deliverables of M0** in the milestones table of the plan: the Flutter project, `tools/check.sh`, and the rest of that row.

The application ID is `io.github.arnauddupuis.universalccrchecklist` (A35 a). `flutter create` builds the ID from `--org` and `--project-name`; whatever the Dart package is called, the `applicationId` and the `namespace` of the Android project must be exactly this string. It is permanent after the first upload to Play.

### What starts beside M0

- **MC, the content sheets.** No path and no format exist for them yet: define both first, in M0. The first sheet is the Sidewinder: the merged checklist is drafted from Arnaud's rules (A25 to A27, A26 c, A30) with the `content-drafter` persona, every row traced to the Protec sheet or to the KISS checklist, and he validates it line by line. He does not fill [step-5/sidewinder-merge-worksheet.md](step-5/sidewinder-merge-worksheet.md): it is the starting point. His rules collide at one place at least: per part B4 of [step-5/research/sidewinder/side-by-side.md](step-5/research/sidewinder/side-by-side.md), the KISS order puts the positive test before the oxygen is opened, while the Protec step checks that the cells stay "above 1.00" after the oxygen flush. The draft marks such places as questions on the sheet and resolves none.
- **M1, the measurement of the import.** Its first task: read the two photos he added on 2026-12-04 (`PXL_20261205_014024532.jpg`, a Sidewinder sheet with one box unticked; `PXL_20261205_014425943.jpg`, an O2ptima assembly sheet with unticked boxes and mixed decimal marks) with the step 2 method, two blind readings, and have him confirm the values. Until then they are not reference data. At the end of M1 a build is made that he tests on a real phone (A24 b). He sets the limits and the scope of the import after the measurement (gate 3).

### What waits for Arnaud during step 7

None of these blocks the start. Two are needed sooner than they look: the plan starts the Play tests as soon as a build with the disclaimer exists, which is the end of M0, so ask about the signing key and the Play account early in M0.

- **Every content sheet,** line by line (gate 1). Nothing a diver reads is in the public release before he validated it. The rEvo sheet has the most questions, among them whether the v0.6 card changes the checklists: REQUIREMENTS.md still names two rEvo documents and there are three.
- **The disclaimer:** he validates a proposal (A33).
- **Signing, before the first upload to Play.** With his validation he amended default P19: he also wants a version signed with a private key of ours, for people who install without the Play Store. Android only updates an application over one signed with the same key, so two keys would make two applications. The research gives a way to have one: generate our own app signing key and give a copy to Google when Play App Signing is configured ([step-5/research/build-test.md](step-5/research/build-test.md), 6.3). This was recommended to him on 2026-12-04 and he has not answered: ask him, do not assume it.
- **The Play account.** His account dates from 2017, was deactivated for inactivity and is being recovered. The plan assumes it counts as a new one: 12 testers for 14 days before production (A32).
- **The limits and the scope of the import,** after M1 (gate 3).

## Where the project stands

The steps are the numbered ones in REQUIREMENTS.md.

| Step | State | Result |
|---|---|---|
| 1. Analyse the checklist templates | Done | [step-1/checklist-templates-analysis.md](step-1/checklist-templates-analysis.md) and one verbatim transcription per source in [step-1/templates/](step-1/templates/) |
| 2. Analyse the hand-filled sheets | Done, readings confirmed by Arnaud | [step-2/scanned-checklists-analysis.md](step-2/scanned-checklists-analysis.md) and [step-2/scans-reference-readings.json](step-2/scans-reference-readings.json) |
| 3. Report with sourced research | Done | [step-3/report.md](step-3/report.md) and the quotes behind it in [step-3/evidence/](step-3/evidence/) |
| 4. Arnaud validates the report | Done, validated on 2026-12-02 | "Answers from Arnaud" in the report |
| 5. Plan | Done | [step-5/plan.md](step-5/plan.md), with its research in [step-5/research/](step-5/research/) |
| 6. Arnaud validates the plan | Done, validated on 2026-12-04 | "Answers from Arnaud" in the plan; REQUIREMENTS.md updated |
| 7. Development | **Open, not started** | |
| 8. First version reported | Not started | |

Everything is committed locally. Nothing has been pushed by an agent, and Arnaud has not asked for a push. The local `main` is far ahead of `origin/main`.

## Where decisions are recorded

- **REQUIREMENTS.md** holds his decisions in his own voice, and wins over every other file.
- **The plan,** section "Answers from Arnaud", holds each answer to its 37 questions and to the follow-ups, by number, with what he first said where he changed his mind. Its table "Proposed defaults" holds P1 to P31. He accepted them with the plan, P19 as amended above; P28 had been withdrawn, and P6 and P31 had already been decided by his answers A3 and A11 (c). The defaults are not copied into REQUIREMENTS.md; its section "Open points" points to them.
- **The step 3 report,** section "Answers from Arnaud", holds the answers of step 4.
- Working files of the plan, in `docs/step-5/`: `question-map.md`, `requirements-coverage.md` and `sidewinder-merge-worksheet.md` are generated by `python3 -I tools/step5-plan/generate.py`. Change the script, not the files. The coverage table keeps the wording of REQUIREMENTS.md as it was on 2026-12-02.

## Agent personas

Written on 2026-12-04 at Arnaud's request. He asked that the implementation and review agents run on Opus 5.5, then that the device tester and the documenter do too.

- **Six files in `.claude/agents/`:** `implementer`, `reviewer`, `domain-checker`, `content-drafter`, `device-tester`, `documenter`, all with `model: claude-opus-5-5`. Read a file before the first use of its persona: it says what the task must give, and the persona stops when an input is missing.
- **How they were made.** Drafted and criticised by two workflows: three critics on the drafts, two on the final text. The corrections of the last two were applied and not reviewed again.
- **Callers pass no model** (Agent tool `model`, workflow `agent()` `model`): a model passed in the call overrides the one in the file.
- **What a probe showed on 2026-12-04** (`tools/workflows/agent-personas-probe.js`). The models come from the session's records: the field `model` of each `agent-*.meta.json` under `~/.claude/projects/-home-arnaud-Code-universal-ccr-checklist/<session id>/subagents/workflows/<run id>/`. The tools, the skill and the working directory come from each agent's own answer. Never take an agent's word for its model.
  - All six are found by name. New or changed files were picked up by the session only after some minutes.
  - The reviewer and the domain-checker have Read and Bash only. No persona has a tool that starts sub-agents. The device-tester has Monitor and gets the genymotion skill at start. Grep and Glob are not separate tools in this harness.
  - `implementer`, `reviewer`, `domain-checker` and `content-drafter` ran on `claude-opus-5-5`. `device-tester` and `documenter` ran on `claude-fable-5-2`. Their files had been changed to Opus 5.5 seconds before the probe, which is the likely cause and is not proven: probe these two again.
  - **Called from a workflow by agent type, the implementer got no worktree:** it ran in the main checkout on `main`. Its own first check stops it in that case. In a workflow, pass `isolation: 'worktree'` in the `agent()` call.
- **What the documentation says** about these files is in [step-5/research/claude-code-subagents.md](step-5/research/claude-code-subagents.md), with the points it could not find.
- **Duties that stay with the main session:** it gives the reviewer a separate checkout of the commit to review; after every `device-tester` call, whatever the outcome, it lists the Genymotion Cloud instances and stops any that the call started; it merges, one branch at a time, and reruns `tools/check.sh` after each merge; it keeps this handoff current; it alone talks to Arnaud.
- **No persona for translations.** Gate 1 of the plan gives the procedure for Spanish, German and Polish (three agents: translate, translate back, compare). Write those roles when the first translation is due.

## How step 7 is run

The plan has a section with this title; read it. In short, and with what was learned since:

- **One script decides.** `tools/check.sh`, written in M0, is the only meaning of "it passes". No agent reports "done" without its output.
- **Many agents, as Arnaud wants.** Implementers in parallel, each in its own worktree; then a reviewer and a domain-checker that did not write the work; then the main session merges. Say how many agents a workflow runs before or as it starts.
- **`ultracode`.** Arnaud used this keyword on 2026-12-04 and said he defers to the main session on how it works. When a session has it on, substantive work runs as workflows.
- **Nothing from memory,** for every agent: an unanswered domain question comes back in a list "Questions for Arnaud", never as a default.
- **Always stop the Genymotion Cloud instances,** also when tests fail.

## How Arnaud works

Things learned over the sessions that are not written elsewhere.

- **He answers numbered lists by number.** Keep the numbering stable between a question list and his reply. Give every question and every reading a label when you first show it: he noticed a label he had never seen and asked whether he had missed a question.
- **A validation is said, not inferred.** "Before we start" was not one. Ask it as its own question. Silence on a proposal is not an acceptance.
- **He answers in several messages** and says when the rest comes later. Record what he gave and wait.
- **He wants the project to use many agents.** He said so on 2026-12-01 ("heavily multi agents").
- **He edits documents directly.** He answered the Sidewinder questions inside [step-1/templates/sidewinder.md](step-1/templates/sidewinder.md). Check `git diff` when he says he answered something in a file. He also adds files to `input_data` and says "done".
- **He makes slips and says so.** When an answer contradicts an earlier one or the evidence, show both and ask before recording it; do not pick one silently. Several of his first answers changed once he saw a source or a consequence.
- **He is the source for domain facts, and the sources can still disagree with him.** Show both and ask.
- **He asks back when a question is unclear.** Explain with a concrete case, then ask again.
- **Record his words, not an improved version.** REQUIREMENTS.md is written in his voice. Where an answer had to be interpreted, say so in the chat and let him confirm.
- **English is not his first language.** Keep questions short and concrete.

## Methods used so far, to reuse

- **Transcribing a printed checklist:** one agent transcribes it into `docs/step-1/templates/`, a second reads the same PDF without seeing the first one's work, a script compares the two, and `tools/analysis/strict_check.py` searches every quoted string in the PDF text. The workflow is `tools/workflows/step1-transcribe-templates.js`. For the KISS checklist the two readings were compared with `tools/step5-sidewinder/compare_readings.py`.
- **Reading hand-filled sheets:** two blind readings per photo on upright, full-resolution tiles (`tools/workflows/step2-read-scans.js`), then an arithmetic cross-check. Two readings by the same model can share a mistake, so Arnaud confirms the values.
- **Sourced research:** agents download the documents and quote from the downloaded text; `tools/analysis/verify_quotes.py` checks each quote against its document (`tools/workflows/step3-sourced-research.js`). The verified claims are in [step-3/evidence/claims.json](step-3/evidence/claims.json); `tools/analysis/q.py` searches them and `tools/analysis/report_check.py` checks that every quotation in a report exists in them.
- **After editing the step 3 report,** rerun `python3 -I tools/analysis/report_check.py docs/step-3/evidence/claims.json docs/step-3/report.md` from the repository root. Its remaining misses should only be section titles and phrases of ours in quotation marks.
- **Reviewing a document before it goes to Arnaud:** fresh agents that did not write it, each with one lens (coverage, domain claims against their sources, feasibility), then one more that compares the record of his answers with what was written.
- **Measuring the import on a desktop:** the scripts of `tools/step5-import-measure/`, described in [step-5/research/paper-import.md](step-5/research/paper-import.md), section 5.
- **The downloaded manuals are not kept.** Each evidence file lists the address and the SHA-256 of every document, so they can be downloaded again with `curl`. The KISS manual and the iQsub manual of the FX CCR are in this case.
- **The workflow scripts contain absolute paths** of Arnaud's machine and of old scratch directories. Pass new paths when reusing them.

## Facts about this machine

- Flutter 3.50.1 and Dart 3.14.0 are in `/home/arnaud/Local_Installs/flutter/bin/`, not on PATH. Android platforms 35, 36 and 37 are installed in `/home/arnaud/Android/Sdk`.
- `gmsaas` now uses the same Android SDK as Flutter, `/home/arnaud/Android/Sdk` (A37 a). Arnaud says his Genymotion Desktop licence is permanent (A37 b); `gmtool license info` still printed an expiry date two days ahead on 2026-12-04, which a licence server renews. Check it before using the local device.
- Research builds of 2026-12-02 installed things in that SDK: CMake 3.22.1, platform android-35 and NDK 28.2.13676358. Arnaud was told about CMake that day, and about the two others in the last message of the session that wrote this handoff.
- More in [step-5/research/build-test.md](step-5/research/build-test.md), section 0, written on 2026-12-02: where it differs from this list, this list is newer.
