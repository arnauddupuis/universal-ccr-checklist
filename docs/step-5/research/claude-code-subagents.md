# Claude Code rules for sub-agent files

Report of a research agent, made on 2026-12-04 from the Claude Code documentation, for the agent personas in `.claude/agents/`. Its own caveat applies: the quotes come through a tool that renders pages, so check the exact wording on the live page before relying on it. The points marked NOT FOUND were not answered by the pages it read.

Two things were observed in the session itself, after this report: an agent type that is not in the session registry is refused by name, by the Agent tool and by a workflow alike, with the list of the available types; and the new files in `.claude/agents/` were not picked up by the session that wrote them.

---

Report: custom sub-agent file rules, from Claude Code docs fetched 2026-12-04

Caveat: WebFetch returns a model-processed rendering of each page, not raw source. The quotes below are as the fetch returned them. Verify any exact wording against the live page before relying on it in the persona files. The sub-agents page was read in two parts (characters 0 to 100000 and the tail); the tail did not include the "Choose a model" section, so the Agent tool's parameter name and the workflow agent-type option are NOT FOUND (see points 1 and 6).

1. The "model" field
Answer: it accepts the aliases sonnet, opus, haiku, fable, a full model ID such as claude-opus-5-5, or inherit. Omitting it uses the subagent model order (point 2). "inherit" means the main conversation's model, or the spawning subagent's model for a nested subagent. On the Agent tool's model parameter only an alias is accepted, not a full model ID and not inherit.
Quotes: "`sonnet`, `opus`, `haiku`, `fable`, a full model ID such as `claude-opus-5-5`, or `inherit`. When you omit it, Claude Code picks the model in the subagent model order" (https://code.claude.com/docs/en/sub-agents.md). "On an Agent tool call, the parameter takes a model alias, not a full model ID or `inherit`." (same URL).
What "opus" resolves to: Opus 5.5 on the Anthropic API. Quote from the version history: "v2.1.280 | `opus` resolves to Opus 5.5 on the Anthropic API, Claude Platform on AWS, Amazon Bedrock, and Google Cloud's Agent Platform" (https://code.claude.com/docs/en/model-config.md). The alias table says: "Aliases point to the recommended version for your provider and update over time." Note that the alias can move when Anthropic updates it. A full ID such as claude-opus-5-5 pins it.
Also from the same page: "`haiku` resolves to Haiku 5.5 on the Anthropic API" (v2.1.293), "`sonnet` resolves to Sonnet 5.5 on the Anthropic API" (v2.1.284), and "`best` resolves to the same model as `opus`" (v2.1.321).

2. Precedence and overrides
Answer: the first source that sets a model wins, in this order. (1) the per-invocation model parameter; (2) the model field in the file, including inherit; (3) the CLAUDE_CODE_SUBAGENT_MODEL environment variable; (4) the main conversation's model, or the spawning subagent's model for a nested subagent. So if the caller passes a model, it overrides the file's model field.
Quotes: "1. The per-invocation `model` parameter, which Claude can pass when it starts the subagent... 2. The `model` field in the subagent's definition, including `inherit` 3. The [`CLAUDE_CODE_SUBAGENT_MODEL`] environment variable 4. The main conversation's model, or the spawning subagent's model for a nested subagent" (https://code.claude.com/docs/en/sub-agents.md).
Other overrides on that page: an installed mod's agent.spawn hook model replaces the per-invocation parameter; CLAUDE_CODE_SUBAGENT_MODEL alone does not change the built-in Explore and Plan agents; setting both CLAUDE_CODE_SUBAGENT_MODEL and CLAUDE_CODE_SUBAGENT_MODEL_FORCE to 1 (Claude Code v2.1.257 or later) makes the model field and the per-invocation parameter ignored. An availableModels allowlist can substitute a blocked model.
Workflow: "Claude Code picks each workflow agent's model in the same order it uses for subagents. A model the script names for a stage counts as the per-invocation model in that order." (https://code.claude.com/docs/en/workflows.md). The same page says that a model the script names is treated as the per-invocation model. Consequence: a workflow agent() call that names a model overrides the persona's model field, and so does the Agent tool's model parameter. Only the force pair above stops this. Whether a workflow's model option accepts a full ID is NOT FOUND.
Environment variable source: "`CLAUDE_CODE_SUBAGENT_MODEL` | The default model for subagents, agent team teammates, and workflow agents that aren't assigned a model another way. Accepts an alias such as `haiku` or a full model name. A per-invocation model or a definition's `model` field, including `inherit`, takes precedence." (https://code.claude.com/docs/en/model-config.md)

3. Supported frontmatter fields
Answer: the page lists these fields, with the field names in camelCase. Unrecognized fields are ignored without an error.
- name: unique identifier, at most 256 characters. Required.
- description: "When Claude should delegate to this subagent." Required.
- tools: the tools the subagent can use.
- disallowedTools: tools to deny, removed from the inherited or specified list.
- model: the model to use (point 1).
- permissionMode: permission mode.
- maxTurns: maximum number of agentic turns before the subagent stops.
- autoCompactWindow: lowers the auto-compact window; a plain integer of 100000 or more; requires v2.1.296 or later.
- skills: skills to preload into the subagent's context at startup.
- mcpServers: MCP servers added to those the subagent inherits.
- hooks: lifecycle hooks scoped to this subagent.
- memory: persistent memory scope, one of user, project, local.
- background: "Set to `true` to keep this subagent in the background even when Claude asks to wait for it."
- omitClaudeMd: "Set to `true` to start this subagent without the user, project, and local CLAUDE.md files in its initial context."
- effort: effort level when this subagent is active.
- isolation: "Set to `worktree` to run the subagent in a temporary git worktree."
- color: display color; accepts red, blue, green, yellow, purple, orange, pink, cyan.
- initialPrompt: "Auto-submitted as the first user turn when this agent runs as the main session agent."
- experimental: map of experimental options, such as cacheTtl.
Source: https://code.claude.com/docs/en/sub-agents.md

4. tools and disallowedTools
Syntax: "a comma-separated string such as `Read, Grep, Bash` or a YAML list." Same format for disallowedTools. Example in the docs: tools: Read, Grep, Glob, Bash.
Tool names used on the page: Read, Grep, Glob, Edit, Write, Bash, and the Agent tool (the spawning tool; the permission syntax is Agent(agent_type) and Agent(fork)).
Default when omitted: "Inherits every tool available to subagents if omitted." If both are set, disallowedTools is applied first, then tools is resolved against what remains.
Can Bash change files: yes. The page says Bash "can still change files", so omit it for a strict read-only agent.
Read-only agent: the page has no dedicated recipe. Its quickstart uses tools: Read, Grep, Glob. Omit Edit, Write and Bash.
Spawning sub-agents: allowed by default, up to three layers below the main conversation. To prevent it, omit Agent from tools or add it to disallowedTools. CLAUDE_CODE_MAX_SUBAGENT_SPAWN_DEPTH controls depth; the page says "Set `1` to turn nesting off."
Source: https://code.claude.com/docs/en/sub-agents.md

5. isolation: worktree
What it does: runs the subagent in a temporary git worktree. Quote: "Set to `worktree` to run the subagent in a temporary git worktree, giving it an isolated copy of the repository. By default, the copy branches from your default branch rather than the parent session's `HEAD`."
Base branch: the default branch. The worktrees page says: "New worktrees branch from the repository's default branch."
Setting: worktree.baseRef, accepting "fresh" (default; the default branch on the remote, fetched if the repo was not fetched in the last 24 hours, falling back to local HEAD if no remote) or "head" (the current local HEAD of the main checkout; inside a worktree it is that worktree's HEAD). You cannot set a branch name. Example: {"worktree": {"baseRef": "head"}}. The worktrees page says it goes "in settings" and links to the settings reference; the file that holds it is a settings.json (the example is a JSON object). The exact settings file recommended for this project is NOT FOUND on the fetched text; check https://code.claude.com/docs/en/settings-reference.md.
Cleanup: "Changed files, untracked files, or new commits: the worktree stays until it qualifies for the periodic sweep. A clean git status and no new commits: Claude Code can remove the worktree right away." The sweep removes subagent worktrees older than cleanupPeriodDays. During the subagent's first run Claude Code locks the worktree.
Sources: https://code.claude.com/docs/en/worktrees.md and https://code.claude.com/docs/en/sub-agents.md

6. When files load and how agents are called
Loading: "Claude Code watches `~/.claude/agents/` and `.claude/agents/`. When you add or edit a subagent file on disk... Claude Code detects the change within a few seconds and the next delegation uses the updated definition, with no restart needed." Exceptions: directories added with --add-dir or /add-dir are not watched, and sessions started with --disable-slash-commands do not watch these directories. Restart in those cases.
Invocation by name, from the Agent tool: natural language ("Use the code-reviewer subagent to...") or @-mention (@"code-reviewer (agent)" or @agent-<name>). Whole session: claude --agent <name> or the agent setting.
From a workflow script: the docs show agent(prompt, options) with the options schema, label and stallMs, and say agent() "spawns one subagent". The docs I fetched do NOT name an agentType (or subagent_type) option that selects a file by name. The exact option name and whether a workflow can select a .claude/agents file by name: NOT FOUND. Check the Agent SDK reference linked from https://code.claude.com/docs/en/workflows.md before using agentType in a script.
Sources: https://code.claude.com/docs/en/sub-agents.md and https://code.claude.com/docs/en/workflows.md

7. The "description" field
Quote: "Claude automatically delegates tasks based on the task description in your request, the `description` field in subagent configurations, and current context. To encourage proactive delegation, include phrases like 'use proactively' in your subagent's description field." Also: "Keep descriptions brief. When the combined descriptions of non-built-in subagents exceed 15,000 tokens, Claude Code shows a startup warning. Move detail into the system prompt, which loads only when the subagent runs." Best practice on the page: "Write descriptions that single out one subagent". Source: https://code.claude.com/docs/en/sub-agents.md

8. CLAUDE.md and worktrees
Project CLAUDE.md: yes. "every level of the CLAUDE.md hierarchy the main conversation loads, including ~/.claude/CLAUDE.md, project rules, CLAUDE.local.md, managed policy files, and any AGENTS.md files". The built-in Explore, Plan and web-fetch agents skip it. omitClaudeMd: true removes the user, project and local CLAUDE.md files for that subagent. Source: https://code.claude.com/docs/en/sub-agents.md
Worktree: "A subagent in its own worktree takes the instruction files it starts with from your main conversation, not from its worktree. When that worktree is in the default location under `.claude/worktrees/`, the subagent also doesn't load the CLAUDE.md file or `.claude/rules/` directory at the worktree's root as it reads files there, even if those differ on the worktree's branch." Source: https://code.claude.com/docs/en/worktrees.md. Caveat from the same page: for a Desktop-app session, "CLAUDE.md files and .claude/rules/ still load from the worktree." That applies to Desktop sessions, not to subagents.

Implication for this project: a persona with isolation: worktree still gets the main checkout's CLAUDE.md, and the main checkout's REQUIREMENTS.md and CLAUDE.md are what it sees, not any edits on its branch.

Summary for the persona design: the model field is only a default. Any model the caller passes (Agent tool parameter, workflow agent() option) overrides it unless CLAUDE_CODE_SUBAGENT_MODEL_FORCE=1 is set with CLAUDE_CODE_SUBAGENT_MODEL=1 (v2.1.257 or later). "opus" moves with Anthropic's updates (Opus 5.5 today), so use claude-opus-5-5 to pin it. Note that the Agent tool parameter takes an alias only, so a full ID there is not accepted per the docs. The docs do not confirm whether a workflow agent() accepts a full ID.

NOT FOUND items: the agentType option for workflows; the exact name of the Agent tool's agent-type parameter; whether a workflow's model option accepts a full model ID; the worktree.baseRef settings file name in the settings reference (not fetched); the exact text of the "Choose a model" section (the tail of the sub-agents page did not return it).

Sources:
- https://code.claude.com/docs/en/sub-agents.md
- https://code.claude.com/docs/en/worktrees.md
- https://code.claude.com/docs/en/workflows.md
- https://code.claude.com/docs/en/model-config.md