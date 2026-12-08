#!/bin/sh
# SessionStart hook: tell the agent which TangleGuard commands to run before
# it edits. Stdout goes into the agent's context. No scan runs here.
# Silent without the CLI.

command -v tangleguard >/dev/null 2>&1 || exit 0

cat <<'EOF'
TangleGuard is installed. Query the code's structure with it instead of guessing from file paths:
- Before editing a file: tangleguard context --node <file>  (its dependencies, dependents, layer and rules)
- Before adding an import: tangleguard check-import --from <file> --to <file>  (ALLOWED or DENIED: dependency rules and cycles)
- For the big picture: tangleguard architecture
- Everything else it can do (cycles, structural diff of your changes, diagrams): tangleguard --help
EOF
