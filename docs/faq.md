# FAQ and troubleshooting

## Why is LaFabrique alpha?

LaFabrique is under active development. Until 1.0, configuration, state layout, commands and binary interfaces can change between releases without compatibility guarantees. Do not use it for production or critical work.

## How do I install or update the binary?

First-time install (Homebrew 7 requires trusting a third-party tap once):

```sh
brew tap nmasella/lafabrique https://github.com/nmasella/LaFabrique-AI.git
brew trust nmasella/lafabrique
brew install nmasella/lafabrique/fabrique
```

Update to the latest published binary:

```sh
brew upgrade nmasella/lafabrique/fabrique
fabrique version
```

## `fabrique doctor` says a secret is unresolved

Put the variable in `.fabrique/.env` (gitignored, mode `0600`) with the `ref: dotenv:NAME` name declared in `config.yaml`, then run `fabrique doctor` again.

## `doctor` reports `security.snapshot_missing` or `security.pin_drift`

```sh
fabrique skill install security-audit
```

This restores the pinned snapshot. Do not edit `.fabrique/skills/security-audit/`: any change fails closed.

## A task is stuck in `triage`

Usually the harness asked for clarification. Edit the task description and run `fabrique task retry <id>`.

## A task is `blocked` by dependencies or OCC

Run `fabrique task why <id>` for the reason, then `fabrique task retry <id>`. To fix the graph, use `fabrique task depends <id> remove <other>`.

## `error: unknown task subcommand "run"`

The command is `fabrique test run <id>` for the test gate. `fabrique run` is the worker command.

## `session merge already requested`

The merge is already pending: run `fabrique worker`, do not request another one.

## My project uses the old `.factory/` layout

Run `fabrique migrate` (or any command — migration starts automatically). `fabrique doctor` reports schema `2` and the migrated counts.

## A test fails

Read `test.log` with `fabrique task why <id>` or `fabrique logs <id>`, fix the code, then `fabrique test run <id>`. If the test gate never catches real bugs, add `test.probes` and run `fabrique test prove`.

## How do I report a bug?

Open an issue on [nmasella/homebrew-lafabrique](https://github.com/nmasella/homebrew-lafabrique/issues) with `fabrique version`, `fabrique doctor` output, and the command you ran. Never paste API keys or secrets.
