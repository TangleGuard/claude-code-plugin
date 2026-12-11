# TangleGuard Claude Code Plugins

Two Claude Code plugins that give your coding agent the real structure of your codebase, powered by [TangleGuard](https://tangleguard.com). Install the skills, and add the guardrail if you want every change checked.

- **`tangleguard`: the skills.** They teach the agent to query the codebase's real architecture (layers, packages, dependency graph) instead of guessing it from file paths — and to **preflight every import** with `check-import` before writing it, so dependencies that violate your rules or close a cycle never enter the codebase. Before you commit, the `changes` skill shows you what the agent changed structurally — TangleGuard's own diff of the working tree against HEAD, verbatim, not the agent's summary of its work. This plugin installs no hooks and runs nothing on its own: the agent calls the CLI when a skill applies.
- **`tangleguard-guardrail`: the hooks (optional).** When the agent finishes a task, a hook runs `tangleguard validate --since HEAD` and hands any rule violation or cycle the change introduced back to the agent, with `file:line`. Pre-existing issues are ignored, and a clean change produces no output. Each session starts with a short hint telling the agent which command to run before it edits a file or adds an import, and with one line for you: in how many checks the guardrail caught something, and how long a check takes on average. [How it works](https://tangleguard.com/docs/getting-started/hooks).

## Requirements

You need the TangleGuard CLI installed. The [installation guide](https://tangleguard.com/docs/apps/cli#installation) covers the install script, Homebrew and Windows.

## Installation

This repo is its own marketplace. Add it once, then install what you want. From your terminal:

```bash
claude plugin marketplace add TangleGuard/claude-code-plugin
claude plugin install tangleguard@tangleguard
claude plugin install tangleguard-guardrail@tangleguard
```

Or inside a Claude Code session, one after the other:

```
/plugin marketplace add TangleGuard/claude-code-plugin
/plugin install tangleguard@tangleguard
/plugin install tangleguard-guardrail@tangleguard
```

Either way, the plugins load on the next start, or right away after `/reload-plugins`.

The hooks used to be part of the `tangleguard` plugin. Since version 1.9.0 they are their own plugin: if you want to keep them, install `tangleguard-guardrail` once. To switch them off again, disable or uninstall that plugin; the skills stay.

## Privacy

The skills and the hooks run the TangleGuard CLI locally, and your code never leaves your machine. The CLI sends one usage event per command to [OpenPanel](https://openpanel.dev): the command name, the CLI version, the operating system, whether `validate --since` was used, whether the guardrail hook started the run, whether it ran on CI, and a random installation ID. The ID is created on first use and stored in a file on your machine, is not derived from your hardware or user name, and is not sent from CI. We need the events to know how the CLI is used and how many installations there are. No code, file paths, user names or account data are sent. The guardrail's own count of checks and catches is a file in the plugin's data folder on your machine and is never sent. The CLI command `tangleguard upload` sends architecture data to TangleGuard Cloud (if the user has an account and provided an API token), but the plugins never run the upload command. Details are in our [privacy policy](https://tangleguard.com/legal/privacy-policy/en).

## Other agents

For any agent (and for humans), the guardrail check works as a git pre-commit hook: it blocks a commit that adds a rule violation or a cycle, and ignores the ones that were already there. Save this as `.git/hooks/pre-commit` and make it executable:

```sh
#!/bin/sh
exec tangleguard validate --since HEAD
```

The skills follow the [Agent Skills](https://agentskills.io) format — point your agent's skill loader at the [`plugins/tangleguard/skills/`](plugins/tangleguard/skills/) directory (`architecture`, `validate`, `changes`, `untangle`, `assign-layers`), or copy it into your project's skills folder (e.g. `.claude/skills/`, `.codex/skills/`).
