# Codex 5.6 Repair Notes

Use this reference when the skill needs a compact reminder of the intended interpretation:

- backend healthy + inference healthy + new tasks default to 5.6 + current task stale -> repair current task row only
- backend healthy + inference healthy + new tasks still default to 5.4/5.5 -> broader desktop default/cache problem, do not claim a per-thread fix solved everything
- missing `/v1/models` entries for 5.6 -> not a stale-thread case
- failed `/v1/responses` probe for both `gpt-5.6-sol` and `gpt-5.6-terra` -> not a stale-thread case

Preferred repaired model:

- `gpt-5.6-sol`

Preferred fallback probe order:

1. `gpt-5.6-sol`
2. `gpt-5.6-terra`
3. `gpt-5.6-luna`
