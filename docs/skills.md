# Skills

Skills are a first-class concept in LaFabrique. The factory ships with four distinct kinds of skill, each with a different role and a different trust boundary.

| Skill | Role | How it is obtained |
|---|---|---|
| **Operator skill** (`fabrique`) | Teaches your AI harness how to drive the factory from the CLI | `fabrique skill install fabrique [--global]` (`@lafabrique/skill`, Apache-2.0) |
| **Security-audit skill** | Pinned diff-review snapshot used by the `security` stage | `fabrique skill install security-audit` |
| **Run skills** | Project-defined prompts + scripts executed inside runs | Declared in `.fabrique/config.yaml` under `skills:` |
| **Verification skill** | Read-only goal verifier for the optional `test.verify_loop` | Declared in `.fabrique/config.yaml` under `skills:` |

## 1. Operator skill (`fabrique`)

The English playbook `@lafabrique/skill` teaches a trusted harness how to command `fabrique` through the CLI. It is an **adapter over the CLI**, not a reimplementation: it never writes to `.fabrique/` directly, never bypasses a human gate, never prints secrets and never retries automatically after an error. It is open and modifiable under **Apache-2.0** (with attribution and a notice for modifications), and declares `fabrique-version` in its front matter.

Install it into detected harness directories:

```sh
fabrique skill install fabrique           # project-local: .claude/, .cursor/, .codebuddy/, .pi/, .opencode/, .agents/
fabrique skill install fabrique --global  # user-global: ~/.claude/, ~/.cursor/, ~/.codebuddy/, ~/.pi/agent/, ~/.config/opencode/, ~/.gemini/config/
fabrique skill install fabrique --yes     # overwrite without prompting
fabrique init --install-skill             # optional post-init installation
```

The command uses `npm install -g @lafabrique/skill` as its distribution channel (with a fallback to the canonical `SKILL.md` in a checkout when npm is unavailable). Detection is based on existing harness directories, plus CLI presence on `PATH` for global scope. Existing installations are never overwritten without confirmation. `fabrique doctor` includes an `operator.skill` check that verifies installed copies match the running binary version.

## 2. Security-audit skill

The `security` stage reviews the diff of every task using a pinned snapshot of `cloudflare/security-audit-skill` (commit `6ca99d4b0fc6d162bbd31d81abe5c6ed01781711`) in a dedicated `read_only` harness. Shell, write and network permission requests are denied in that session.

```sh
fabrique skill install security-audit
fabrique security ok <id>
fabrique security ko <id> --feedback "..."
```

The snapshot lives in `.fabrique/skills/security-audit/` with an sha256 pin in `.fabrique/skills/security-audit.pin.json`: any modification fails closed (`security.pin_drift`). Findings are private artifacts under `.fabrique/tasks/<id>/runs/<run>/artifacts/security/`; `status` and `task why` show only metadata and counts. `fabrique doctor` checks Node >= 18, git, the pin and profile isolation — see [stages and human gates](stages-and-gates.md).

## 3. Run skills

Run skills are project-defined directories registered top-level under `skills:` and attached to a stage with `skills: [<name>, ...]`. They apply to every run of that stage regardless of profile. A skill directory contains `SKILL.md`, a strict `skill.yaml` (schema 1), assets and scripts:

```yaml
skills:
  go-tests: skills/go-tests
workflow:
  skill_prompt_budget: 12000       # bytes per SKILL.md, default 12000
  skill_compaction_profile: compact
  stages:
    - name: execute
      type: implement
      profile: execute-default
      skills: [go-tests]
```

```yaml
# skills/go-tests/skill.yaml
schema: 1
name: go-tests
assets: [assets/rules.md]
before_agent:
  - name: prepare
    command: ["./scripts/prepare.sh", "--check"]
    timeout: 2m
    env:
      allow: [PATH, HOME]
    secrets:
      - name: API_TOKEN
        ref: dotenv:API_TOKEN
    outputs:
      - name: prepare.log
        path: reports/prepare.log
after_agent:
  - name: report
    command: ["python3", "scripts/report.py"]
outputs:
  - name: findings.sarif
    path: findings.sarif
```

`SKILL.md` and asset paths are injected into the run prompt. With multiple skills, instructions and `before_agent` scripts follow declaration order; `after_agent` scripts run in reverse order. The factory (never the harness as an ACP tool) executes scripts inside a run-scoped copy of the skill directory under `.fabrique/skills/<name>/work/`, with an explicit environment allowlist, resolved SecretRefs and redaction. Asset, script and output paths must stay inside the skill directory. A failing script or a missing declared output fails the run, leaves the task in its stage and advances no gate.

`run.json` records each skill's name, path, repository commit and sha256 of every file; any change during a run fails closed (`skill.pin_mismatch`). The accepted pin is stored in `.fabrique/skills/<name>/pin.json`:

```sh
fabrique skill list               # skills, stages, scripts and pin status
fabrique skill validate [name]    # existence, strict manifest and pin consistency
fabrique skill pin <name>         # accept current files as the new pin
fabrique skill compact <name>     # compact SKILL.md (--force to compact within budget)
```

If `SKILL.md` exceeds `workflow.skill_prompt_budget`, the factory compacts it before the run with a single-shot compaction agent, archives the previous version under `.fabrique/skills/<name>/history/` and logs old/new hashes in `compaction.log`. `fabrique doctor` includes a `skills` check.

## 4. Verification skill

Used only when `test.verify_loop.enabled: true`, this read-only skill tells an independent verifier how to judge whether a task achieved its original goal. It is registered like any other skill and pointed to by `test.verify_loop.skill`:

```yaml
skills:
  verify: skills/verify/SKILL.md
test:
  command: ["go", "test", "./..."]
  verify_loop:
    enabled: true
    profile: verify-p        # separate from execute, harness read_only: true
    skill: verify
    mode: distinct
    max_rounds: 2
```

It receives the original task text, the redacted `test.command` output, the touched files and the previous verdict, and must reply with `verify.md` containing `verdict: pass | fail` plus optional `criteria_missing`, `evidence` and `fix_hints`. Full details in [verification loop](verification-loop.md).
