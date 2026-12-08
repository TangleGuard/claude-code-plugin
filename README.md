# TangleGuard Claude Code Plugin

A Claude Code plugin that keeps your coding agent inside your architecture, powered by [TangleGuard](https://tangleguard.com). It bundles:

- **Skills** that teach the agent to query the codebase's real architecture (layers, packages, dependency graph) instead of guessing it from file paths — and to **preflight every import** with `check-import` before writing it, so dependencies that violate your rules or close a cycle never enter the codebase. Before you commit, the `changes` skill shows you what the agent changed structurally — TangleGuard's own diff of the working tree against HEAD, verbatim, not the agent's summary of its work.
- **A guardrail hook**: when the agent finishes a task, it runs `tangleguard validate --since HEAD` and hands any rule violation or cycle the change introduced back to the agent, with `file:line`. Pre-existing issues are ignored, and a clean change produces no output. [How it works](https://tangleguard.com/docs/getting-started/hooks).
- **A session-start hint**: each session starts with three lines telling the agent which command to run before it edits a file or adds an import. Nothing is scanned at that point.

## Requirements

You need the TangleGuard CLI installed. The [installation guide](https://tangleguard.com/docs/apps/cli#installation) covers the install script, Homebrew and Windows.

## Installation

This repo is a Claude Code plugin and its own marketplace:

```
/plugin marketplace add TangleGuard/claude-code-plugin
/plugin install tangleguard@tangleguard
```

## Privacy

The skills and the hook run the TangleGuard CLI locally, and your code never leaves your machine. The CLI sends one usage event per command to [OpenPanel](https://openpanel.dev): the command name, the CLI version, the operating system, whether `validate --since` was used, whether the plugin's hook started the run, whether it ran on CI, and a random installation ID. The ID is created on first use and stored in a file on your machine, is not derived from your hardware or user name, and is not sent from CI. We need the events to know how the CLI is used and how many installations there are. No code, file paths, user names or account data are sent. The CLI command `tangleguard upload` sends architecture data to TangleGuard Cloud (if the user has an account and provided an API token), but the plugin never runs the upload command. Details are in our [privacy policy](https://tangleguard.com/legal/privacy-policy/en).

## Other agents

For any agent (and for humans), the guardrail check works as a git pre-commit hook. Save this as `.git/hooks/pre-commit` and make it executable:

```sh
#!/bin/sh
exec tangleguard validate --since HEAD
```

The skills follow the [Agent Skills](https://agentskills.io) format — point your agent's skill loader at the [`skills/`](skills/) directory (`architecture`, `validate`, `changes`, `untangle`, `assign-layers`), or copy it into your project's skills folder (e.g. `.claude/skills/`, `.codex/skills/`).
