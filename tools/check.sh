#!/bin/sh
# Project checks. Exit non-zero on failure. Add build and test commands here as code lands.
set -eu
cd "$(git rev-parse --show-toplevel)"
for f in tools/*.sh; do sh -n "$f"; done
bad=$(git ls-files | grep -Ei '\.(iso|bin|exe|dll|ocx|pxd|mix|hlp|ejv|hyp|skn|abo|raw)$' || true)
[ -z "$bad" ] || { echo "original disc content must not be committed:" >&2; echo "$bad" >&2; exit 1; }
if [ -f .claude/team.conf ]; then team lint; fi
