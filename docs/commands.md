# Command reference

Run `fabrique help` or `fabrique <command> --help` in a terminal for the exact syntax of each command. Use `--json` on read commands for structured output.

## Project setup

| Command | Purpose |
|---|---|
| `fabrique init` | Initialize `.fabrique/` and `AGENTS.md` (if absent) in a Git repo |
| `fabrique init --wizard` | Guided TUI setup during init (`--text` for CLI transcript) |
| `fabrique config wizard` | Edit an existing config (`--text` for CLI transcript) |
| `fabrique config validate` | Validate `.fabrique/config.yaml` |
| `fabrique migrate` | Migrate pre-schema-2 `.factory/` state to `.fabrique/` |
| `fabrique doctor` | Check git, config, layout, secrets, skills, security, verify loop |
| `fabrique version` | Print the installed binary version |

## Tasks

| Command | Purpose |
|---|---|
| `fabrique task new "<title>" --todo --description "..."` | Create a task (`--description-file`, `--label`, `--priority`, `--profile`, `--session`, `--no-session`) |
| `fabrique task list` | List tasks with stage, priority, position |
| `fabrique task show <id>` | Show task state, git info, runs and description |
| `fabrique task why <id>` | Explain why a task is waiting and list concrete actions |
| `fabrique task promote <id>` / `demote <id>` | Move between `backlog` and `todo` |
| `fabrique task depends <id> [add\|remove] <other>` | Inspect or edit explicit dependencies |
| `fabrique task retry <id>` | Requeue a blocked/clarification task |
| `fabrique task cancel <id>` | Cancel a task |
| `fabrique task worktree <id> --open` | Open the task worktree |

## Worker

| Command | Purpose |
|---|---|
| `fabrique run` | Execute one pending step and exit |
| `fabrique worker --once` | Same as `run` |
| `fabrique start` | Start a background worker |
| `fabrique start --tui` | Background worker + TUI (shortcut `fabrique -t`) |
| `fabrique worker stop` | Stop the background worker |
| `fabrique status` | Worker, queue and `NEEDS YOU` panel |
| `fabrique logs <id>` | Redacted run logs |
| `fabrique metrics` | Adoption, effectiveness, delivery speed, outcomes and cost (closed tasks only) |
| `fabrique tui` | Interactive observer/operator UI (shortcut `fabrique -t`) |

## Gates

| Command | Purpose |
|---|---|
| `fabrique review approve <id>` | Approve review |
| `fabrique review rework <id> --feedback "..."` | Send back to execute |
| `fabrique review rerun <id>` | Request a fresh automated review |
| `fabrique skill install security-audit` | Install the pinned security-audit snapshot |
| `fabrique security ok <id>` | Approve security → test |
| `fabrique security ko <id> --feedback "..."` | Reject security → execute |
| `fabrique test run <id>` | Run `test.command` and write `test.log` |
| `fabrique test ok <id>` | Approve test → merge (cancels a pending verify) |
| `fabrique test ko <id> --feedback "..."` | Reject test → execute |
| `fabrique test prove` | Run mutation probes declared in `test.probes` |
| `fabrique test verify <id>` | Request a manual verification-loop round (when enabled) |
| `fabrique merge <id>` | Request merge (executed on next worker step) |
| `fabrique ship <id> --env <name>` | Request deploy (executed on next worker step) |

## Sessions, skills and audit

| Command | Purpose |
|---|---|
| `fabrique session new "<name>"` | Create the open work session |
| `fabrique session add <S> <T>` / `promote <S>` | Attach / promote tasks |
| `fabrique session approve <S>` / `ok <S>` | Approve reviews / approve tests and request group merge |
| `fabrique session show <S>` / `list` | Inspect sessions |
| `fabrique session worktree <S> --open` | Open the carrier worktree |
| `fabrique skill install fabrique [--global] [--yes]` | Install the operator skill (`@lafabrique/skill`) into detected harness directories |
| `fabrique skill install security-audit` | Install the pinned security-audit snapshot |
| `fabrique skill list` | List run skills, stages, scripts and pin status |
| `fabrique skill validate [name]` | Check skill existence, strict `skill.yaml` and pin consistency |
| `fabrique skill pin <name>` | Accept current files as the new sha256 pin |
| `fabrique skill compact <name>` | Compact `SKILL.md` (`--force` to compact within budget) |
| `fabrique audit` | Project readiness audit (exit 0) |
| `fabrique audit --check` | Exit 1 unless the standard is met |
| `fabrique audit --only-broken` / `--json` | Filter / structured output |
