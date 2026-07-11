---
name: codex-model-56-repair
description: Diagnose and repair Windows Codex desktop cases where GPT-5.6 does not appear in the UI, does not seem selectable, or an existing task is stuck on GPT-5.4/5.5 even though the local Codex backend already supports GPT-5.6. Use when Codex needs to verify local model availability, probe real GPT-5.6 inference, distinguish default-model state from stale per-thread state, and safely repair current-thread model metadata in `.codex/state_5.sqlite` after backups.
---

# Codex Model 56 Repair

## Overview

Use this skill on Windows Codex desktop installations when the operator says Codex cannot see, select, or stay on GPT-5.6. Treat the problem as a state-layer issue until proven otherwise. Do not assume the account lacks GPT-5.6 before checking the local backend.

## Workflow

Follow this order exactly:

1. Verify the local provider, token, and model list.
2. Verify real GPT-5.6 inference works.
3. Verify whether newly created tasks already default to GPT-5.6.
4. Only if new tasks default to GPT-5.6 while the current task is stale, repair the current task's row in `state_5.sqlite`.
5. Report evidence, backups, changes made, and operator acceptance steps.

## Decision Tree

### 1. Check backend capability first

Run:

- `scripts/backup_codex_state.ps1`
- `scripts/check_models.ps1`

Confirmed backend success means all of these are true:

- `~/.codex/config.toml` exists and points at a local Codex provider
- the local token can authenticate
- `/v1/models` contains one or more of:
  - `gpt-5.6-sol`
  - `gpt-5.6-terra`
  - `gpt-5.6-luna`

If backend capability is missing, stop. Report that this is not a stale-thread repair case.

### 2. Probe real inference

Run:

- `scripts/probe_model.ps1 -Model gpt-5.6-sol`

If `gpt-5.6-sol` fails, retry with `gpt-5.6-terra`.

If both fail, stop. Report backend failure, not UI-state failure.

### 3. Check default-model behavior

If Codex desktop app tools are available, create a probe task without explicitly setting a model. Then inspect the task model using the app tool or local SQLite.

Interpretation:

- If the new task defaults to `gpt-5.6-*`, the global default is already healthy.
- If the new task defaults to `gpt-5.4` or `gpt-5.5`, do not patch a single thread row and call it fixed. Report that the problem is broader than current-thread state.

### 4. Repair only the stale current task

Only repair the current task when all of the following are true:

- backend model list includes GPT-5.6
- real GPT-5.6 inference succeeds
- new tasks default to GPT-5.6
- the current task alone is stuck on `gpt-5.4` or `gpt-5.5`

Use:

- `scripts/fix_thread_model.py --thread-id <current-thread-id> --model gpt-5.6-sol --reasoning-effort medium`

Preferred current-thread id source:

1. current Codex app / goal context
2. explicit operator-provided thread id
3. last resort: inspect recent rows in `state_5.sqlite` and match by title and recency

Do not mutate unrelated task rows.

### 5. Refresh and verify

After repair:

- re-read the repaired row from `state_5.sqlite`
- if app navigation tools exist, navigate back to the repaired task
- create one more default probe task and confirm it still lands on GPT-5.6

## Scripts

### `scripts/backup_codex_state.ps1`

Creates timestamped backups of:

- `.codex/state_5.sqlite`
- `.codex/state_5.sqlite-wal` when present
- `.codex/.codex-global-state.json` when present
- `.codex/config.toml`

Run this before any mutation.

### `scripts/check_models.ps1`

Reads `.codex/config.toml`, extracts the local token, queries `/v1/models`, and prints a JSON summary with:

- provider
- endpoint
- presence of GPT-5.6 models
- raw model ids

### `scripts/probe_model.ps1`

Runs a minimal `/v1/responses` request against a target model and expects an exact success marker.

### `scripts/fix_thread_model.py`

Safely updates exactly one row in `.codex/state_5.sqlite` for the stale task. Supports dry-run and prints before/after values.

## Reporting Format

End with a compact report containing:

1. backend status
2. inference probe status
3. default new-task status
4. current-task status before repair
5. backups created
6. exact repair applied or reason no repair was performed
7. operator acceptance steps

## Constraints

- Windows Codex desktop only
- prioritize evidence over assumptions
- do not edit project repository files for this task
- do not patch SQLite until backups exist
- prefer `gpt-5.6-sol` as the repaired current-task model unless the operator asks for `terra` or `luna`
