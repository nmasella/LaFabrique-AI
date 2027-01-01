# Audit and test probes

## `fabrique audit`

A read-only standard for whether a repository is safe and understandable for agents. It checks nine rows (`upkeep`, `tools`, `principles`, `instructions`, `safety`, `fresh-copy`, `self-check`, `second-review`, `merge`) plus your own `audit.expects` rules.

Findings have a stable level and id (`problem`, `missing`, `ask`, `warn`, `info`), a file/line where applicable, and a `next:` suggestion. Verdicts are `pass`, `fail`, `ask` or `skip`. A `problem` can never be overridden.

```sh
fabrique audit                 # print report, exit 0
fabrique audit --check         # exit 1 unless the standard is met (CI-friendly)
fabrique audit --json          # version 1 JSON report
fabrique audit --only-broken   # only failing/asking rows
```

Letting the team answer what a repository cannot show (`upkeep`, for example) uses `audit.answers` in `.fabrique/config.yaml`:

```yaml
audit:
  answers:
    upkeep:
      yes: "Renovate opens upkeep PRs every Monday"
      on: 2026-12-27
```

Use `skip:` instead of `yes:` if something is deliberately not met. Exactly one of `yes` / `skip` is required, with at least 10 characters of text and a real `on` date (not in the future). Answers expire after 180 days; `yes` marks the row as met *on the team's word* (`onWord`), `skip` never counts as met. Unknown answer ids produce a `problem` (`unknown-answer-row`).

Custom rules:

```yaml
audit:
  expects:
    claimed:
      station: build          # find | build | check | ship
      title: Work is claimed before it is edited
      why: Two agents could edit the same file.
      file: docs/conventions.md
      says: ["claimed before", "it is edited"]
```

## `fabrique test prove`

A test command that always passes is worthless. Probes check that `test.command` actually catches deliberate breakage, in an isolated detached worktree from a clean `HEAD` — never in place.

```yaml
test:
  command: ["go", "test", "./..."]
  probes:
    - name: no-skip
      mutate: ["sh", "-c", "sed -i.bak 's/t.Skip(/t.Fatal(/' pkg/x_test.go"]
      expect: fail
```

```sh
fabrique test prove                 # run all probes sequentially
fabrique test prove --probe no-skip # run one probe
fabrique test prove --json
```

Verdicts: `pass` (the mutated copy fails `test.command`), `blind` (still passes — your test gate is blind), `error` (mutation or test failed to run). Any `blind` or `error` exits 1. The redacted log is saved at `.fabrique/probes/<probe>/test.log`. Probes use the same timeout, `cwd`, environment, SecretRefs and redaction as a normal test run. Probes are authored by hand in config (never auto-generated).
