# LaFabrique AI

> [!WARNING]
> **ALPHA SOFTWARE — NOT FOR PRODUCTION USE.** LaFabrique is in alpha. Do **not** use it in production, and do **not** rely on it for critical workflows.
> **No compatibility between versions is guaranteed until 1.0 is released.** Configuration, state layout, commands and binary interfaces may change without notice.

LaFabrique is a **local software factory** for Git repositories. You write tasks; the factory runs them through triage, implementation, review, security and test stages using ACP-compatible harnesses, and stops whenever a human decision is needed.

This repository publishes **only compiled binaries**, the **Homebrew formula** to install them, and **user documentation**. Go source code is not distributed here.

## Install with Homebrew (macOS / Linux)

```sh
brew tap nmasella/lafabrique https://github.com/nmasella/LaFabrique-AI.git
brew trust nmasella/lafabrique   # required by Homebrew 7 for third-party taps
brew install nmasella/lafabrique/fabrique
fabrique version
```

Upgrade to the latest published binary:

```sh
brew upgrade nmasella/lafabrique/fabrique
```

Homebrew selects the right binary for your platform (`darwin/arm64`, `darwin/amd64`, `linux/amd64`, `linux/arm64`). Each formula revision pins the SHA-256 of the binary it installs.

## Quick start

You need `git >= 2.38` and at least one ACP-compatible harness (for example CodeBuddy, agy, Pi or OpenCode) available on your machine.

```sh
cd /path/to/your/git-repo
fabrique init
fabrique config wizard          # guided setup (use --text for a CLI transcript)
fabrique doctor
fabrique task new "My first task" --todo --description "Describe what to build and how to verify it"
fabrique run
fabrique status                 # what is running, and what needs your decision
fabrique task why <TASK_ID>     # why a specific task is waiting
```

A task moves through `backlog → todo → triage → execute → review → security → test → merge → ship → done`. Review, security, test, merge and ship have explicit human gates; `fabrique status` tells you which command to run next.

## Skills: teach your harness and extend every stage

**Skills are central to how LaFabrique works.** The factory ships with an **operator skill** that teaches your AI harness to drive the CLI, a pinned **security-audit skill** for the diff-review gate, and supports **run skills** and a **verification skill** declared in your project config.

| Skill | What it does | Quick command |
|---|---|---|
| **Operator skill** (`@lafabrique/skill`, Apache-2.0) | Playbook for your harness: never writes `.fabrique/`, never bypasses a human gate, never prints secrets | `fabrique skill install fabrique --global` |
| **Security-audit skill** (pinned snapshot) | Read-only diff review with private findings for the `security` gate | `fabrique skill install security-audit` |
| **Run skills** (`skills:` in config) | `SKILL.md` + `skill.yaml` + `before_agent`/`after_agent` scripts with sha256 pins, allowlists and redaction | `fabrique skill list` |
| **Verification skill** (`test.verify_loop`) | Independent read-only check that the task actually met its goal (`verify.md`) | `fabrique test verify <id>` |

**Full guide: [Skills](docs/skills.md).**

## Documentation

| Guide | Content |
|---|---|
| [Skills](docs/skills.md) | Operator skill, security-audit snapshot, run skills, verification skill |
| [Getting started](docs/getting-started.md) | Prerequisites, first run, daily loop, reading `status` |
| [Configuration](docs/configuration.md) | `.fabrique/config.yaml`, harnesses, profiles, secrets, stages |
| [Stages and human gates](docs/stages-and-gates.md) | Lifecycle, review/security/test decisions, work sessions, dependencies |
| [Command reference](docs/commands.md) | All CLI commands and subcommands |
| [Audit and test probes](docs/audit-and-probes.md) | `fabrique audit` and `fabrique test prove` |
| [Verification loop](docs/verification-loop.md) | Optional read-only goal verification (`test.verify_loop`) |
| [FAQ and troubleshooting](docs/faq.md) | Common errors and what to do |

## State and privacy

Only `.fabrique/config.yaml` belongs in Git. All other state — tasks, runs, sessions, worktrees, logs, secrets, security findings — stays local in `.fabrique/` and is gitignored.

## Feedback

Found a bug or want to request a feature? Open an issue on [nmasella/LaFabrique-AI](https://github.com/nmasella/LaFabrique-AI/issues). Include the output of `fabrique version` and `fabrique doctor`, plus the command you ran (never paste secrets or API keys).
