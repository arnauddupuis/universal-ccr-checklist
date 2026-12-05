export const meta = {
  name: 'agent-personas-verify',
  description: 'Probe the six persona files by name and review their final text',
  phases: [
    { title: 'Probe', detail: 'call each persona by its agent type and check what it really has' },
    { title: 'Final review', detail: 'two critics read the six final files', model: 'opus' },
  ],
}

const REPO = '/home/arnaud/Code/universal-ccr-checklist'
const NAMES = ['implementer', 'reviewer', 'domain-checker', 'device-tester', 'documenter', 'content-drafter']

const PROBE_SCHEMA = {
  type: 'object',
  properties: {
    tools: { type: 'array', items: { type: 'string' }, description: 'the exact names of every tool you can call, as your tool list gives them' },
    role_in_one_line: { type: 'string', description: 'what your system prompt says your role is, in one line' },
    first_hard_rule: { type: 'string', description: 'the title of the first hard rule in your system prompt, copied exactly, or NONE' },
    genymotion_skill_preloaded: { type: 'string', description: 'YES plus its first heading if the text of a skill named genymotion is already in your context without reading any file; otherwise NO' },
    commands: { type: 'array', items: { type: 'string' }, description: 'each command you ran and its exact output' },
  },
  required: ['tools', 'role_in_one_line'],
}

phase('Probe')
const probes = await parallel(NAMES.map(n => () =>
  agent(`This is a probe of your own configuration, not a task of your role. Do not read, create or change any file. Answer from what you already have in your context.
1. List the exact names of every tool you can call.
2. Say in one line what your system prompt says your role is, and copy the title of its first hard rule.
3. Say whether the text of a skill named "genymotion" is already in your context (without reading any file).
4. Only if you have a Bash tool: run this single read-only command and report its exact output: pwd; git branch --show-current; git log --oneline -1; git rev-parse main; git merge-base --is-ancestor main HEAD; echo "is-ancestor exit: $?"
Run nothing else.`, { label: `probe: ${n}`, phase: 'Probe', agentType: n, schema: PROBE_SCHEMA })
    .then(r => ({ name: n, result: r }))))

phase('Final review')
const CRIT_SCHEMA = {
  type: 'object',
  properties: {
    findings: { type: 'array', items: { type: 'object', properties: {
      persona: { type: 'string' }, severity: { type: 'string', description: 'must fix, should fix or minor' },
      problem: { type: 'string' }, exact_words: { type: 'string' }, fix: { type: 'string', description: 'exact replacement text' },
    }, required: ['persona', 'severity', 'problem', 'fix'] } },
    verdict: { type: 'string', description: 'one line per persona: usable as it is, or what blocks it' },
  },
  required: ['findings', 'verdict'],
}
const BACK = `Project "Universal CCR Checklist", repository ${REPO}: a Flutter application, a digital pre-dive checklist for rebreather divers. A diver's life depends on it being right. Absolute rule of the project: nothing about rebreathers, thresholds or procedures from memory; open points are questions for Arnaud, the owner, never defaults. Six sub-agent definition files were just written in ${REPO}/.claude/agents/ (implementer, reviewer, domain-checker, device-tester, documenter, content-drafter). They went through one round of drafting and criticism already, except content-drafter, which is new and has had no review. You write nothing in the repository and run no git command that changes it. Read the six files, ${REPO}/CLAUDE.md, and in ${REPO}/docs/step-5/plan.md the sections "Three gates" and "How step 7 is run". The plan is not validated yet.`
const reviews = await parallel([
  () => agent(`${BACK}
Lens: SAFETY. For each of the six files, and most carefully for content-drafter.md, find any wording that still lets the agent: state, invent or "fix" a domain value, a limit, a duration, a step text or an order of steps without a source; pick a default instead of a question for Arnaud; change REQUIREMENTS.md, input_data, CLAUDE.md, a validated content sheet or a check; commit on main, merge, push or run a git command that writes, under today's CLAUDE.md ("Only the main session commits") and under the sentence that will replace it ("A sub-agent may commit only on the branch of its own git worktree. Only the main session commits on main and merges into it."); report success without a command output; leave a Genymotion instance running; alter Arnaud's words. Also report any sentence of a persona that itself states a domain value or presents something of the unvalidated plan as decided. Report only real problems, each with the exact words and an exact replacement. Do not repeat style remarks.`,
    { label: 'final review: safety', phase: 'Final review', model: 'opus', schema: CRIT_SCHEMA }),
  () => agent(`${BACK}
Lens: CONSISTENCY AND USE. Check the six files as a set: does any rule of one file contradict another file or CLAUDE.md; does every file path and every section title they point to exist today (check with ls and grep; "docs/step-5/plan.md" section titles must match exactly); is any instruction impossible today without saying what to do then; is each description short, distinct from the others and true to what the tools list allows; is each frontmatter valid YAML with only these fields: name, description, tools, model, isolation, skills. Then say, per persona, whether a main session could use it today and what blocks it (for example a missing settings file for worktrees). Report only real problems, each with the exact words and an exact replacement.`,
    { label: 'final review: consistency', phase: 'Final review', model: 'opus', schema: CRIT_SCHEMA }),
])

return { probes, reviews: [{ lens: 'safety', result: reviews[0] }, { lens: 'consistency', result: reviews[1] }] }
