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
  name: 'agent-personas-probe',
  description: 'Call each of the six personas by name with a harmless read-only probe, to prove that they load with the right tools',
  phases: [
    { title: 'Probe', detail: 'one call per persona, no model passed, nothing written' },
  ],
}

const NAMES = ['implementer', 'reviewer', 'domain-checker', 'device-tester', 'documenter', 'content-drafter']

const PROBE_SCHEMA = {
  type: 'object',
  properties: {
    tools: { type: 'array', items: { type: 'string' }, description: 'the exact names of every tool you can call, as your tool list gives them' },
    role_in_one_line: { type: 'string', description: 'what your system prompt says your role is, in one line' },
    first_hard_rule: { type: 'string', description: 'the title of the first hard rule in your system prompt, copied exactly, or NONE' },
    genymotion_skill_preloaded: { type: 'string', description: 'YES plus the first heading of its text, if the text of a skill named genymotion is already in your context without reading any file; otherwise NO' },
    command_output: { type: 'string', description: 'the exact output of the one command you were asked to run, or NO BASH' },
  },
  required: ['tools', 'role_in_one_line'],
}

phase('Probe')
const probes = await parallel(NAMES.map(n => () =>
  agent(`This is a probe of your own configuration, not a task of your role. The rule of your role to stop when a task gives no input does not apply to this probe: answer the five points below. Do not read, create or change any file.
1. List the exact names of every tool you can call.
2. Say in one line what your system prompt says your role is.
3. Copy the title of the first hard rule of your system prompt.
4. Say whether the text of a skill named "genymotion" is already in your context, without reading any file.
5. Only if you have a Bash tool, run this single read-only command once and report its exact output: pwd; GIT_OPTIONAL_LOCKS=0 git branch --show-current; GIT_OPTIONAL_LOCKS=0 git log --oneline -1; GIT_OPTIONAL_LOCKS=0 git rev-parse --short main; GIT_OPTIONAL_LOCKS=0 git merge-base --is-ancestor main HEAD; echo "main is ancestor of HEAD, exit code: $?"
Run nothing else.`, { label: `probe: ${n}`, phase: 'Probe', agentType: n, schema: PROBE_SCHEMA })
    .then(r => ({ name: n, result: r }))))

return probes
