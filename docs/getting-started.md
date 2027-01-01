# Getting started

## Prerequisites

- macOS or Linux
- `git >= 2.38`
- At least one ACP-compatible harness for triage and implementation (e.g. CodeBuddy, agy, Pi, OpenCode). `fabrique doctor` checks your configuration and harness setup.
- `node >= 18` if you enable the automated `security` diff review.

## Install

```sh
brew tap nmasella/lafabrique https://github.com/nmasella/LaFabrique-AI.git
brew trust nmasella/lafabrique   # required by Homebrew 7 for third-party taps
brew install nmasella/lafabrique/fabrique
fabrique version
```

## Initialize a project

Inside an existing Git repository:

```sh
fabrique init
fabrique doctor
```

`fabrique init` creates `.fabrique/config.yaml` (the only `.fabrique/` file tracked in Git), `.fabrique/.env` (local, gitignored) and `AGENTS.md` if it does not exist yet — it never overwrites an existing `AGENTS.md` or `CLAUDE.md`.

For guided setup, use `fabrique init --wizard` (TUI) or `fabrique init --wizard --text` (CLI transcript). To edit an existing configuration later, run `fabrique config wizard` (or `--text`).

Before running any task, configure at least one harness and the profiles used by `triage` and `execute` in `.fabrique/config.yaml` — see [configuration](configuration.md).

**Recommended:** install the operator skill so your AI harness knows how to drive the factory from the CLI (`fabrique skill install fabrique --global`), and install the pinned security-audit snapshot (`fabrique skill install security-audit`). See [Skills](skills.md) for all four skill types.

## Your first task and the daily loop

```sh
fabrique task new "Aggiungi login" --todo --description "Implement email login and add tests"
fabrique run                       # execute one worker step, then exit
fabrique status                    # worker, queue, and what needs a human decision
fabrique task why <TASK_ID>        # diagnose a single stuck task
```

`fabrique run` (equivalent to `fabrique worker --once`) processes pending runs once and exits. To keep a worker running in the background:

```sh
fabrique start                     # background worker, no TUI
fabrique start --tui               # worker + interactive TUI (shortcut: fabrique -t)
fabrique worker stop               # stop the background worker
```

The daily loop is always the same:

1. write tasks (`fabrique task new ... --todo`);
2. run the worker (`fabrique run` or `fabrique start`);
3. check `fabrique status`;
4. answer the human gates (`review`, `security`, `test`);
5. request `merge` / `ship` when you are satisfied.

## Reading `fabrique status`

`status` shows three panels: **FACTORY** (worker state and queue), **STAGES** (task counts per stage) and **NEEDS YOU** (tasks waiting for a decision, with a `why:` reason and the exact `next:` command). `fabrique status --json` returns the same information as structured data.

## Where to look when a task is stuck

Ask `fabrique task why <TASK_ID>` first. It prints the reason, relevant excerpts from `triage.md` or `review.md`, explicit dependencies, and concrete actions with their commands. In the TUI, press `b` in the task view for the same diagnosis panel.

## Output format

One-line confirmations stay one line; reports use rounded panels with `why:` / `next:` lines; lists of tasks and sessions use rounded tables; logs and diffs stay raw text. `--json` always returns structured data with no formatting.
