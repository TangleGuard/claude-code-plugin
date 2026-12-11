#!/bin/sh
# Stop hook: when the agent finishes, report the architecture issues (rule
# violations, cycles) its changes introduced since HEAD. Silent otherwise.
# Exit 2 hands the findings back to the agent once; after that it may stop.

input=$(cat)
# Already sent back once this turn: let the agent stop instead of looping.
case "$input" in *'"stop_hook_active":true'* | *'"stop_hook_active": true'*) exit 0 ;; esac

command -v tangleguard >/dev/null 2>&1 || exit 0
# Not a repo, or nothing changed since HEAD: nothing to check.
[ -n "$(git status --porcelain 2>/dev/null)" ] || exit 0
# Same tree as the last check: nothing new to report. Stop fires every turn, so
# without this a dirty tree re-scans (and re-reports) on every answer.
state=$(git rev-parse --git-path tangleguard-hook)
fp=$({ git rev-parse HEAD; git diff HEAD; git status --porcelain; git ls-files -o --exclude-standard | git hash-object --stdin-paths; } 2>/dev/null | cksum)
[ "$fp" = "$(cat "$state" 2>/dev/null)" ] && exit 0
printf '%s' "$fp" > "$state"

# TANGLEGUARD_SOURCE tells the CLI's usage event this run came from the hook,
# not from an agent following the validate skill.
start=$(date +%s)
findings=$(TANGLEGUARD_SOURCE=hook tangleguard validate --since HEAD 2>/dev/null)
status=$?
# 1 + output = new issues. Anything else (clean, scan error, a CLI too old for
# --since, which argh also rejects with 1 but no stdout) stays quiet.
caught=0
[ "$status" -eq 1 ] && [ -n "$findings" ] && caught=1

# One line per check (start time, seconds, caught 0/1); session-start.sh sums
# them up for the user. Stays on this machine.
if [ -n "$CLAUDE_PLUGIN_DATA" ]; then
  mkdir -p "$CLAUDE_PLUGIN_DATA" 2>/dev/null
  echo "$start $(($(date +%s) - start)) $caught" >> "$CLAUDE_PLUGIN_DATA/checks.log" 2>/dev/null
fi

[ "$caught" -eq 1 ] || exit 0

printf '%s\n\nYour changes introduced these architecture issues. Fix them at the given file:line before finishing, or tell the user why they are intended. Never edit tangleguard.json to make them go away.\n' "$findings" >&2
exit 2
