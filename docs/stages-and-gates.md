# Stages and human gates

## Lifecycle

```text
backlog → todo → triage → execute → review → security → test → merge → ship → done
```

| Stage | Who works | Output |
|---|---|---|
| `backlog` | you | task description, priority, labels |
| `todo` | you | task ready for the worker |
| `triage` | ACP harness | `triage.md`: plan, dependencies, `touches` |
| `execute` | ACP harness | commits on the task worktree |
| `review` | harness (optionally different) | `review.md`: `approved` or `changes_requested` |
| `security` | pinned diff-review snapshot + read-only reviewer | private findings, then your OK/KO |
| `test` | factory + you | `test.log`, then your OK/KO |
| `merge` | factory, on your request | squash merge into base branch |
| `ship` | factory, on your request | deploy to a configured environment |
| `done` | — | completed task |

Dependencies can be declared explicitly with `fabrique task depends <id> add <other>`; explicit dependencies override triage inference (`dependency_confidence`, default `0.8`). Conflicting tasks are serialized with optimistic concurrency control and requeued as `blocked` (`task retry` to resume).

## Review gate

With `review.auto: true`: `approved` moves to `security`, `changes_requested` returns to `execute` with feedback, up to `review.max_rework_rounds` (default 3) before a human decides. A human decision resets the counter.

With `review.auto: false`:

```sh
fabrique review approve <id>                  # review → security (with review.auto) or merge
fabrique review rework <id> --feedback "..."  # review → execute
fabrique review rerun <id>                    # request a new automated review
```

## Security gate

The `security` stage reviews the diff using a pinned snapshot of `cloudflare/security-audit-skill` (commit `6ca99d4b0fc6d162bbd31d81abe5c6ed01781711`) in a `read_only` harness. Findings are private artifacts in `.fabrique/tasks/<id>/runs/<run>/artifacts/security/`; status only shows metadata and counts.

```sh
fabrique skill install security-audit       # acquire/verify the pinned snapshot
fabrique security ok <id>                   # security → test
fabrique security ko <id> --feedback "..."  # security → execute (rework)
```

`fabrique doctor` verifies Node >= 18, git, the pin and profile isolation. Any modification to the snapshot fails closed (`security.pin_drift`).

## Test gate

The factory itself runs `test.command` in the task worktree, redacts the output and attaches it as `test.log`. You decide:

```sh
fabrique test run <id>                      # run test.command, write test.log
fabrique test ok <id>                       # approve: test → merge
fabrique test ko <id> --feedback "..."      # reject: test → execute with feedback
```

Optional add-ons: [test probes](audit-and-probes.md) and the [verification loop](verification-loop.md).

## Merge and ship

```sh
fabrique merge <id> && fabrique run
fabrique ship <id> --env staging && fabrique run
```

Both are always human-requested. Merge requires a clean working tree outside `.fabrique/`.

## Work sessions

By default one session can be `open` at a time; new tasks attach to it automatically (`--no-session` for a standalone task).

Each session task gets its own branch (`fabrique/session-task/S-XXXXXX/T-XXXXXX`) and isolated worktree (`.fabrique/worktrees/S-XXXXXX-tasks/T-XXXXXX`). Independent tasks run in parallel, and a serialized integration gate merges their commits onto the session carrier branch before a single group merge into `main`.

```sh
fabrique session new "Sito EmDash"
fabrique task new "Home page"                 # auto-attached to the open session
fabrique session promote <SESSION_ID>         # promote backlog tasks to todo
fabrique worker --once                        # parallel triage/execute + integration
fabrique session worktree <SESSION_ID> --open # inspect the integrated carrier
fabrique session ok <SESSION_ID>              # approve all tests and request one group merge
fabrique worker --once                        # merge the carrier into main
```

Use `fabrique session ok`, **not** `fabrique test ok`, on session tasks.
