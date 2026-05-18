# /fix-batch — Run the deno_boa TDD pipeline on the next batch of blocking symbols

This command bridges the distribution project with the shim implementation pipeline.

## What it does

1. Queries the **shim tasks.db** for the highest-priority pending symbols:
```bash
sqlite3 ../deno_boa/tasks/tasks.db \
  "SELECT id, symbol, category, usage_count, COALESCE(notes,'')
   FROM tasks WHERE status='pending'
   ORDER BY priority_rank, usage_count DESC
   LIMIT 4"
```

2. Changes working directory to the shim project and invokes `/start`:

```bash
cd ../deno_boa
# The /start command in deno_boa/.claude/commands/start.md handles the full TDD pipeline
```

Spawn the `/start` orchestrator (as described in `../deno_boa/.claude/commands/start.md`)
with BATCH_SIZE=4 for exactly one batch.

3. After the batch completes, runs `/check-deno` to measure progress.

## Usage

Just run `/fix-batch` — it picks the batch automatically by priority.
No arguments needed.

## When to use

After `/check-deno` identifies blocking symbols, run `/fix-batch` repeatedly until
`/check-deno` reports zero errors or a new category of blocker appears.
