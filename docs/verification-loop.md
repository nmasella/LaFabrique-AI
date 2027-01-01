# Optional verification loop

`test.command` says whether the code builds and passes tests. The verification loop answers a different question: **did the task actually achieve its original goal?** It is opt-in (`enabled: false` by default).

It requires a profile and harness **separate** from the `execute` stage, with `read_only: true`, so the executor never judges its own work. Configuration is fail-closed.

```yaml
harnesses:
  verify-h:
    executable: /path/to/verify-harness
    args: ["--acp"]
    read_only: true
profiles:
  verify-p:
    harness: verify-h
    timeout: 5m
skills:
  verify: skills/verify/SKILL.md
test:
  command: ["go", "test", "./..."]
  verify_loop:
    enabled: true
    profile: verify-p
    skill: verify
    mode: distinct        # distinct | replace (default distinct)
    auto: false           # true: pass equals test ok for standalone tasks
    max_rounds: 2         # default 2
    timeout: 15m
```

See [Skills](skills.md#4-verification-skill) for the full skill model. The verification skill receives the original task text, the redacted `test.command` output, the touched files and the previous verdict (on rework). It must reply with `verify.md` and YAML front matter:

```md
---
verdict: pass
criteria_missing: []
evidence:
  - "src/pages/index.astro renders the entry list"
fix_hints: []
---
Short explanation.
```

`verdict` must be exactly `pass` or `fail`; a missing or invalid verdict is treated as an error, not a pass.

- `mode: distinct`: `test.command` runs separately; on success a `test-verify` run is scheduled with `test.log` as evidence.
- `mode: replace`: `test.command` runs inside the verification run and its redacted output goes to the verifier; entering `test` schedules `test-verify` directly.
- On `fail`, the task returns to `execute` with `pending_run: rework`, carrying the original task text plus `verify_feedback` and the private `verify/verify.md` artifact, up to `max_rounds` automatic rounds. A human intervention in the security/test gates resets the budget; when exhausted the task stays in `test` for the human gate (not `blocked`).
- On `pass`, with `auto: false` you still decide with `test ok`/`test ko`; with `auto: true`, a standalone task moves to `merge` with `pending_run: merge` (work sessions always require `fabrique session ok <S>`).

```sh
fabrique test verify <id>   # schedule one manual verification round
fabrique test ok <id>       # cancels a pending verify
```

The verdict appears in `fabrique task why <id>` and is stored as a private, redacted artifact under `runs/<run>/artifacts/verify/verify.md`. `fabrique doctor` checks the skill, profile, separation and `read_only` flag.
