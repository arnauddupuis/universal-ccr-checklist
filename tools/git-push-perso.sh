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

# tools/git-push-perso.sh: runs `git push` as Arnaud's PERSONAL GitHub account.
#
# The remote is HTTPS and git asks `gh` for the password; the plain `gh` of this machine is logged in
# on his professional account, and a session gets an invalid GH_TOKEN on purpose, so a plain
# `git push` fails. This script reads the token of his personal account from the file .env of the
# main checkout (ignored by git, never committed, never printed) and gives it to this one command.
# The token is never on a command line and never in the output.
#
#   tools/git-push-perso.sh origin main
#
# Only the main session uses it, and only when Arnaud asks for a push: each push needs his request.
# It refuses a forced push: nothing of the remote is ever rewritten by this script.
set -euo pipefail
for arg in "$@"; do
  case "$arg" in
    -f | --force | --force-with-lease* | --mirror | --delete | -d | +*)
      echo "tools/git-push-perso.sh: refused: $arg" >&2; exit 2 ;;
  esac
done
here="$(cd "$(dirname "$0")/.." && pwd)"
main="$(cd "$(git -C "$here" rev-parse --git-common-dir)/.." && pwd)"
if [ ! -f "$main/.env" ]; then echo "tools/git-push-perso.sh: no .env in $main" >&2; exit 2; fi
token="$(sed -n 's/^GH_TOKEN=//p' "$main/.env" | head -n 1 | tr -d "\"'[:space:]")"
if [ -z "$token" ]; then echo "tools/git-push-perso.sh: no GH_TOKEN in $main/.env" >&2; exit 2; fi
GH_TOKEN="$token" exec git -C "$main" push "$@"
