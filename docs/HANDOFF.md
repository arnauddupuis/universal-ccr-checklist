# Handoff

State of the project for a session that starts with no memory of the previous ones. Read [CLAUDE.md](../CLAUDE.md) and [REQUIREMENTS.md](../REQUIREMENTS.md) first; this file only adds what they do not say.

Last updated: 2026-12-05 (the clock of this machine, US Pacific time), during milestone M0 of step 7. The plan is validated; the development has started.

## Do this first

1. Run `git status`, `git log --oneline -12`, `git worktree list` and `git branch`. Arnaud sometimes edits or commits files himself between turns, and agents leave worktrees and branches (`worktree-agent-…`) behind.
2. Read, whole: CLAUDE.md, REQUIREMENTS.md, and the plan, [step-5/plan.md](step-5/plan.md). The plan is longer than one read: read it in two parts, so that you do not miss its end, where "Validation" and "Open" are.
3. Read "Milestone M0: where it stands" below, finish what it lists as in progress, then go on with "Next in M0".
4. Tell Arnaud in a few lines what you start with and how many agents you launch. Do not ask again anything that is in "Answers from Arnaud" of the plan.

### Milestone M0: where it stands

Done and committed on the local `main`:

- **Personas probed.** All six run on `claude-opus-5-5` (read from the `agent-*.meta.json` records). Called through the Agent tool, the implementer gets its own worktree and branch, started from the local `main`. In a workflow, pass `isolation: 'worktree'` with `agentType: 'implementer'`.
- **CLAUDE.md, the rule on commits:** "A sub-agent may commit only on the branch of its own git worktree. Only the main session commits on `main` and merges into it." (Arnaud, 2026-12-05: "do it".)
- **`.claude/settings.json`:** `worktree.baseRef` "head"; the allow list of [step-5/research/build-test.md](step-5/research/build-test.md), 7.4 (Arnaud, 2026-12-05: "yes, add the list"); deny rules for `gh` and for edits under `input_data/`.
- **`.gitignore`** (agent worktrees, then the rules of the Flutter template) and **`.genymotion.json`** (10 cloud devices).
- **The new reading of REQUIREMENTS.md:** [step-7/requirements-reading.md](step-7/requirements-reading.md), generated from `step-7/requirements-reading.json` by `tools/requirements-reading/reading.py`. 350 requirements, each with the exact quotes of REQUIREMENTS.md behind it; the numbers of 2026-12-02 are kept (216 unchanged, 2 reworded, 3 changed, 129 new). Two agents read the file without seeing each other; the main session merged them. [step-5/requirements-coverage.md](step-5/requirements-coverage.md) is regenerated from it; the milestone of each new requirement is in `tools/step5-plan/generate.py` (the table `NEW`), chosen by the main session. **When REQUIREMENTS.md changes, `tools/check.sh` fails until the reading follows:** change the JSON file (new quotes, new rows), render, regenerate.
- **The Flutter project** at the root of the repository: Android and Linux (Linux only as a test target), no `ios` folder; application ID and namespace `io.github.arnauddupuis.universalccrchecklist`, label "CCR Checklist", `minSdk` 34, `targetSdk` 36, `compileSdk` 37. The Dart package is `universal_ccr_checklist`. `lib/` is an empty shell with one test.
- **`tools/check.sh`**, the only meaning of "it passes": application ID, the reading and the generated documents, packages, translations when `l10n.yaml` exists, format, analysis, tests, coverage at 85% (`tools/coverage.py`, exclusions in `tools/coverage-exclusions.txt`; a file of `lib/` that no test loads fails it), and the integration tests on the Linux target when `integration_test/` exists. It takes no option. It was seen to fail on an untested file, an unformatted file and a wrong application ID.
- **Packages added for M0:** `flutter_localizations`, `intl`, `provider`, `path_provider`, `shared_preferences`, `integration_test`. `pubspec.yaml` belongs to the main session.

In progress when this was written (check each before relying on it):

- **`.claude/settings.json` has one change that is not committed:** an invalid `GH_TOKEN` in `env`, so that `gh` cannot log in inside this project. Arnaud asked for it on 2026-12-05 ("yes, add it and test"). The variable reaches the shell and the deny rule refuses `gh`; that `gh` itself fails with this token is not tested, because the deny rule stops every `gh` call and the automatic permission check refused to lift it. The same check refused the commit of this change: Arnaud commits the file himself, or says again to commit it.
- **Verification of the reading:** a workflow of 8 agents (two `domain-checker` on the 350 rows; four skeptics on the 38 contradictions and ambiguities that two agents found in REQUIREMENTS.md and the plan; two on the status today of the 60 gaps and contradictions of 2026-12-02). Its inputs and results are in the scratch folder of the session, not in the repository. What it confirms becomes corrections of the reading and a list of questions for Arnaud; none had been shown to him yet.
- **Wave 1 of the development:** five implementers, one worktree each, on parts that share no file: exact decimals and the parser of typed numbers (`lib/core/numbers`), dates and our date field (`lib/core/dates`, `lib/widgets/date_field`), the four themes and the colours of the warning levels (`lib/theme`), the local log and error handling (`lib/core/log`, `lib/core/errors`), the five languages (`l10n.yaml`, `lib/l10n`, `lib/app.dart`). Each commits on its branch. Then: one separate checkout per branch for a `reviewer` (`git worktree add --detach <path> <commit>`), the corrections, and the merges into `main` one at a time with `tools/check.sh` after each.
- **The format of the content sheets:** [content/FORMAT.md](content/FORMAT.md), not committed. Version 1 was reviewed by three agents (39 findings); an agent is rewriting it as version 2 from decisions of the main session. `tools/content/sheet.py` (its `check` and `seal`) is not written. No sheet exists. Nothing of this has been shown to Arnaud.
- **M1, the two photos of 2026-12-04:** two blind readings of each are running (upright tiles in the scratch folder). `PXL_20261205_014024532.jpg` needs no rotation; `PXL_20261205_014425943.jpg` is turned 90 degrees clockwise. Arnaud must confirm the values before they are reference data.

### Next in M0

1. Wave 2: navigation and an empty home screen, the settings store, the disclaimer shown at start with its "Accept" button and its "do not show anymore" box (A33), the parts of wave 1 wired into `lib/app.dart`, one integration test on the Linux target. The text of the disclaimer is a proposal that Arnaud validates (sheet of the application's own texts).
2. A reviewer on the whole of M0, then the gate of M0: `tools/check.sh` exits 0, and the parser and decimal tests cover every case found by the research.
3. Write `tools/content/sheet.py` from FORMAT.md, then have the `content-drafter` draft the Sidewinder sheet, a `domain-checker` check it, and give it to Arnaud.
4. Write the exact commands of the gates of M7, M8 and M12 (plan, "Findings that stay open").

The application ID is `io.github.arnauddupuis.universalccrchecklist` (A35 a). It is permanent after the first upload to Play; `tools/check.sh` checks it.

### What starts beside M0

- **MC, the content sheets.** The first sheet is the Sidewinder: the merged checklist is drafted from Arnaud's rules (A25 to A27, A26 c, A30) with the `content-drafter` persona, every row traced to the Protec sheet or to the KISS checklist, and he validates it line by line. He does not fill [step-5/sidewinder-merge-worksheet.md](step-5/sidewinder-merge-worksheet.md): it is the starting point. His rules collide at one place at least: per part B4 of [step-5/research/sidewinder/side-by-side.md](step-5/research/sidewinder/side-by-side.md), the KISS order puts the positive test before the oxygen is opened, while the Protec step checks that the cells stay "above 1.00" after the oxygen flush. The draft marks such places as questions on the sheet and resolves none.
- **M1, the measurement of the import.** After the two photos are confirmed: a throwaway harness on a device with the two candidate engines (gate 3). At the end of M1 a build is made that he tests on a real phone (A24 b). He sets the limits and the scope of the import after the measurement.

### What waits for Arnaud during step 7

- **`gh` and pushes (asked on 2026-12-05, not answered yet).** His rule, in his words: "you cannot use `gh` for any writing operation (you can use it for reading or probing but not for commit, push, etc.), this is because it is authenticated on my professional account and this is a personal project." CLAUDE.md and the deny rule are stricter (no `gh` at all); he was asked whether to relax them to read only. Found the same day: his `~/.gitconfig` uses `gh` as the credential helper for github.com and the remote is HTTPS, so a plain `git push` logs in as his professional account, and with the invalid `GH_TOKEN` a push from a session should fail. He was asked which way pushes should go (he pushes himself, or another login such as an SSH key of his personal account). Until he answers: no push, no `gh`.
- **The Play account.** Its recovery is still pending (his answer of 2026-12-05). The plan assumes it counts as a new one: 12 testers for 14 days before production (A32). Ask again when the first build with the disclaimer exists.
- **Every content sheet,** line by line (gate 1). Nothing a diver reads is in the public release before he validated it. The rEvo sheet has the most questions, among them whether the v0.6 card changes the checklists: REQUIREMENTS.md still names two rEvo documents and there are three.
- **The disclaimer:** he validates a proposal (A33).
- **Signing: decided, to apply before the first upload to Play.** Both versions have the same signature ("Yes for the signing key, same signature for both", 2026-12-05): we generate our own app signing key and give a copy to Google when Play App Signing is configured ([step-5/research/build-test.md](step-5/research/build-test.md), 6.3). The key must never be in the repository nor given to an agent's worktree; where it is kept is his to say when it is generated.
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
| 7. Development | **In progress: milestone M0** | See "Milestone M0: where it stands" above |
| 8. First version reported | Not started | |

What is committed is listed under "Milestone M0: where it stands"; the rest of that section is in progress. Nothing has been pushed by an agent, and Arnaud has not asked for a push. The local `main` is far ahead of `origin/main`.

## Where decisions are recorded

- **REQUIREMENTS.md** holds his decisions in his own voice, and wins over every other file.
- **The plan,** section "Answers from Arnaud", holds each answer to its 37 questions and to the follow-ups, by number, with what he first said where he changed his mind. Its table "Proposed defaults" holds P1 to P31. He accepted them with the plan, P19 as amended above; P28 had been withdrawn, and P6 and P31 had already been decided by his answers A3 and A11 (c). The defaults are not copied into REQUIREMENTS.md; its section "Open points" points to them.
- **The step 3 report,** section "Answers from Arnaud", holds the answers of step 4.
- Working files of the plan, in `docs/step-5/`: `question-map.md`, `requirements-coverage.md` and `sidewinder-merge-worksheet.md` are generated by `python3 -I tools/step5-plan/generate.py`. Change the script, not the files. Since 2026-12-05 the coverage table is made from the reading of step 7 (`docs/step-7/requirements-reading.json`), which follows REQUIREMENTS.md as it stands; the reading of 2026-12-02 stays as the record the plan cites.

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
- Research builds of 2026-12-02 installed things in that SDK: CMake 3.22.1, platform android-35 and NDK 28.2.13676358. Arnaud was told about CMake that day, and about the two others on 2026-12-04; he did not ask to remove them.
- More in [step-5/research/build-test.md](step-5/research/build-test.md), section 0, written on 2026-12-02: where it differs from this list, this list is newer.
