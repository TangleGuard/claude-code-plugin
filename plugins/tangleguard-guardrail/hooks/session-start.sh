#!/bin/sh
# SessionStart hook: tell the agent which TangleGuard commands to run before
# it edits, and show the user what the Stop hook caught so far. No scan runs
# here. Silent without the CLI.

command -v tangleguard >/dev/null 2>&1 || exit 0

# Sum up guardrail.sh's log (start time, seconds, caught 0/1 per check).
summary=$(awk '{ n++; c += $3; s += $2 }
  END { if (n) printf "TangleGuard guardrail: caught new architecture issues in %d of %d checks (average check %.1f s).", c, n, s / n }' \
  "$CLAUDE_PLUGIN_DATA/checks.log" 2>/dev/null)

# systemMessage is shown to the user, additionalContext goes to the agent.
# Hand-written JSON: keep quotes and backslashes out of the text below.
[ -n "$summary" ] && summary="\"systemMessage\":\"$summary\","
cat <<EOF
{$summary"hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":"TangleGuard is installed. Query the code's structure with it instead of guessing from file paths:\n- Before editing a file: tangleguard context --node <file>  (its dependencies, dependents, layer and rules)\n- Before adding an import: tangleguard check-import --from <file> --to <file>  (ALLOWED or DENIED: dependency rules and cycles)\n- For the big picture: tangleguard architecture\n- Everything else it can do (cycles, structural diff of your changes, diagrams): tangleguard --help\nA Stop hook validates your change when you finish and hands you anything new, so don't run tangleguard validate yourself as well."}}
EOF
