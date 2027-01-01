# Configuration

All project configuration lives in `.fabrique/config.yaml` (schema version `2`). The rest of `.fabrique/` is local state and must stay gitignored.

## Minimal example

```yaml
version: 2
git:
  base_branch: main
worktrees:
  provider: git
merge:
  strategy: squash
  checks: []
harnesses:
  my-harness:
    executable: "/absolute/path/to/harness"
    args: ["--acp"]
    env:
      allow: [PATH, HOME, TMPDIR]
    secrets:
      - name: HARNESS_API_KEY
        ref: dotenv:HARNESS_API_KEY
profiles:
  triage:
    harness: my-harness
    timeout: 10m
  execute:
    harness: my-harness
    timeout: 20m
  review:
    harness: my-harness
    timeout: 15m
  security-readonly:
    harness: my-readonly-harness
    timeout: 15m
workflow:
  stages:
    - name: triage
      type: triage
      profile: triage
    - name: execute
      type: implement
      profile: execute
    - name: review
      type: review
      profile: review
    - name: security
      type: security
      profile: security-readonly
    - name: test
      type: test
      gate: human
review:
  auto: true
  max_rework_rounds: 3
security:
  reviewer_profile: security-readonly
test:
  command: ["sh", "-c", "npm run typecheck && npm run build"]
  timeout: 10m
  env:
    allow: [PATH, HOME, TMPDIR]
ship:
  environments: []
```

Key sections:

| Section | Purpose |
|---|---|
| `harnesses` | ACP executables, args, allowed environment variables, SecretRefs, `read_only: true` for isolated reviewers |
| `profiles` | Named harness + timeout + `config_options` (e.g. `model`) used by stages |
| `workflow.stages` | Ordered stage list; types `triage`, `implement`, `review`, `security`, `test`, `custom` |
| `review` | `auto`, `max_rework_rounds` (default 3) |
| `security` | `reviewer_profile` (read-only harness) |
| `test` | `command`, `timeout`, `cwd`, `env`, `secrets`, `probes`, `verify_loop` |
| `skills` | Named `SKILL.md` files injected into harness prompts (run skills and verification skill) — see [skills](skills.md) |
| `audit` | `answers`, `expects` — see [audit](audit-and-probes.md) |
| `ship.environments` / `environments` | Deploy environments for `fabrique ship` |

## Secrets

Never put API keys in `config.yaml`. Reference them via `dotenv:` and put the values in `.fabrique/.env` (gitignored, mode `0600`):

```yaml
harnesses:
  codebuddy:
    secrets:
      - name: CODEBUDDY_API_KEY
        ref: dotenv:CODEBUDDY_API_KEY
```

`fabrique doctor` checks that every referenced secret resolves. Output, logs and artifacts are redacted.

## Optional LLM over HTTP

Stateless read-only stages (`triage`, `review`, `security`) can use `transport: http` with `openai_chat` or `anthropic_messages` dialects instead of an ACP harness. Keys are SecretRef-only, HTTPS (or HTTP loopback with `allow_remote`), with token budget, retry up to 3 and `max_concurrent: 1`. There is no fallback to ACP.

## Validate

```sh
fabrique config validate
fabrique doctor
```
