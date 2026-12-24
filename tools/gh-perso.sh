#!/bin/bash
# Copyright 2026 Arnaud Dupuis
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

# tools/gh-perso.sh: runs `gh` as Arnaud's PERSONAL GitHub account.
#
# The plain `gh` of this machine is logged in on his professional account and must never be used
# for this project. This script reads the token of his personal account from the file .env of the
# main checkout (ignored by git, never committed, never printed) and gives it to `gh` for this one
# command. The token is never on a command line and never in the output.
#
#   tools/gh-perso.sh api user --jq .login
#   tools/gh-perso.sh run list
#
# Only the main session uses it. Anything that writes on GitHub still needs Arnaud's request.
set -euo pipefail
here="$(cd "$(dirname "$0")/.." && pwd)"
# In an agent's worktree the file is not there: it lives in the main checkout only.
main="$(cd "$(git -C "$here" rev-parse --git-common-dir)/.." && pwd)"
if [ ! -f "$main/.env" ]; then echo "tools/gh-perso.sh: no .env in $main" >&2; exit 2; fi
token="$(sed -n 's/^GH_TOKEN=//p' "$main/.env" | head -n 1 | tr -d "\"'[:space:]")"
if [ -z "$token" ]; then echo "tools/gh-perso.sh: no GH_TOKEN in $main/.env" >&2; exit 2; fi
GH_TOKEN="$token" exec gh "$@"
