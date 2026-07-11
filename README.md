# codex-model-56-repair

Windows Codex desktop skill for diagnosing and repairing cases where GPT-5.6 does not appear in the UI, does not seem selectable, or an existing task is stuck on GPT-5.4/5.5 even though the local Codex backend already supports GPT-5.6.

## What this skill does

This skill follows a strict workflow:

1. Check the local Codex provider and token.
2. Query the local `/v1/models` endpoint and confirm GPT-5.6 models exist.
3. Run a real GPT-5.6 inference probe.
4. Distinguish global default-model health from stale per-thread state.
5. Repair the current task's row in `.codex/state_5.sqlite` only when the evidence shows the problem is limited to the current task.
6. Report backups, findings, repairs, and operator acceptance steps.

It is intentionally conservative. It does not patch SQLite unless backups already exist and the evidence shows a stale-thread case.

## Repository layout

```text
.
├─ SKILL.md
├─ README.md
├─ LICENSE
├─ .gitignore
├─ agents/
│  └─ openai.yaml
├─ scripts/
│  ├─ backup_codex_state.ps1
│  ├─ check_models.ps1
│  ├─ fix_thread_model.py
│  └─ probe_model.ps1
└─ references/
   └─ workflow.md
```

## Requirements

- Windows Codex desktop
- PowerShell
- Python 3
- Access to the local Codex state under `C:\Users\<user>\.codex`

## Install

Copy this repository into your Codex skills directory so the final path looks like:

```text
C:\Users\<your-user>\.codex\skills\codex-model-56-repair
```

If you cloned this repository elsewhere, copy or symlink the folder into `.codex\skills`.

Restart Codex after installation so the skill is rediscovered cleanly.

## How to trigger it

Examples:

- `Use codex-model-56-repair to fix this Codex desktop 5.6 issue`
- `Codex does not show GPT-5.6. Diagnose it with codex-model-56-repair`
- `Repair this Windows Codex task so it uses GPT-5.6 if the backend already supports it`

## Safety model

The skill backs up these files before any mutation:

- `.codex/state_5.sqlite`
- `.codex/state_5.sqlite-wal` when present
- `.codex/.codex-global-state.json` when present
- `.codex/config.toml`

The skill only modifies `state_5.sqlite` when all of these are true:

- GPT-5.6 exists in `/v1/models`
- real GPT-5.6 inference succeeds
- newly created tasks already default to GPT-5.6
- the current task alone is stale

## Scripts

### `scripts/backup_codex_state.ps1`

Creates timestamped backups of critical `.codex` state files.

### `scripts/check_models.ps1`

Reads `config.toml`, extracts the local bearer token, queries `/v1/models`, and reports whether GPT-5.6 models exist.

### `scripts/probe_model.ps1`

Runs a minimal `/v1/responses` probe against a target GPT-5.6 model and verifies the exact success marker.

### `scripts/fix_thread_model.py`

Repairs one stale task row in `.codex/state_5.sqlite` and prints before/after values. Supports `--dry-run`.

## Notes

- Preferred repaired model: `gpt-5.6-sol`
- Preferred probe fallback order: `gpt-5.6-sol`, then `gpt-5.6-terra`, then `gpt-5.6-luna`
- This repository does not modify project source code. It targets local Codex desktop state only.

## License

MIT
