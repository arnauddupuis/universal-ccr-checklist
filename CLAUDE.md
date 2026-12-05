# Universal CCR Checklist

A Flutter application (Android first, iOS later): a digital pre-dive checklist for Closed Circuit Rebreather divers.

[REQUIREMENTS.md](REQUIREMENTS.md) is the source of truth. Read it before any work. When it and this file disagree, REQUIREMENTS.md wins.

[docs/HANDOFF.md](docs/HANDOFF.md) says where the project stands and what to do next. The main session reads it at the start of every session and updates it when a step ends or before the context is cleared.

## Safety rule: nothing from memory

A CCR diver's life depends on the checklist being right. Everything said about rebreathers, O2 cells, thresholds or procedures must be sourced.

- Cite the source of every domain claim: a file and location in `input_data/`, a section of REQUIREMENTS.md, a validated document in `docs/`, or the URL of a reputable source.
- Never fill a gap from memory or by supposition. If something is not sourced, it is an open question.
- Only the main session can talk to Arnaud, the domain expert. A sub-agent that hits an open question returns it in its result, in a list titled "Questions for Arnaud". It does not guess and does not pick a default.
- Explore and Plan agents do not receive this file. Whoever starts one must put this rule in its prompt.

## Gated steps

The project follows the numbered steps in REQUIREMENTS.md. Arnaud validates the report (step 4) and the plan (step 6). Do not start a step he has not opened.

Reports and plans go in `docs/`, with a summary in the chat.

## Git

- `gh` is logged in on Arnaud's professional GitHub account: never run it directly. For this project use `tools/gh-perso.sh`, which runs `gh` as his personal account with the token of `.env`. Never print or commit `.env`. Only the main session uses it.
- A sub-agent may commit only on the branch of its own git worktree. Only the main session commits on `main` and merges into it.
- Do not push unless Arnaud asks.

## Input data

- `input_data/` is committed to the repository. It is reference material: never modify it.
- The scans are Ultra HDR JPEGs, which make ImageMagick fail on write. Read them with the `jpeg:` prefix and add `-strip`, for example `magick "jpeg:scan.jpg" -auto-orient -strip -resize 1800x1800 out.png`.
- The scans are photographed sideways. Rotate them upright before reading values from them.

## Tools

- Flutter is not on PATH. Use `/home/arnaud/Local_Installs/flutter/bin/flutter` and `/home/arnaud/Local_Installs/flutter/bin/dart`.
- Use Genymotion for Android devices, through the `genymotion` skill (`.claude/skills/genymotion`). The cloud recipe, the device limit and the local project device are listed in the Tooling section of REQUIREMENTS.md.
- Always stop the Genymotion Cloud instances you started, also when the tests fail.
