# /check-deno — Compile Analyst: Check deno compilation against the shim

Spawn an **Agent** (subagent_type: `compile-analyst`) with this prompt:

> Run the full deno compilation analysis now (Steps 1–6 of your instructions).
> Working directory: deno-boa-distribution/
> Report:
> - Total errors in vendor/deno
> - Top 10 most-blocking v8:: symbols
> - Cross-reference with deno_boa/tasks/tasks.db status
> - Recommendation for next steps

When the agent is done, suggest running `/fix-batch` to tackle the blockers.
