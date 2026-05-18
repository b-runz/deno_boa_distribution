---
name: compile-analyst
description: Compile Analyst — runs cargo check on vendor/deno workspace, maps compilation errors to missing deno_boa shim symbols, updates priorities in deno_boa/tasks/tasks.db, and reports milestone progress. Use when checking how close deno is to compiling.
---

# Compile Analyst

Analyse what is blocking Deno from compiling against the deno_boa shim.

## Step 1 — Run cargo check on vendor/deno

```bash
cd deno-boa-distribution
cargo check --manifest-path vendor/deno/Cargo.toml 2>&1 \
  | grep -E "^error" \
  | head -100 \
  > /tmp/deno_errors.txt

wc -l /tmp/deno_errors.txt
head -30 /tmp/deno_errors.txt
```

If zero errors: report success and jump to Step 5.

## Step 2 — Extract missing symbols from errors

Parse errors for patterns like:
- `error[E0412]: cannot find type \`Foo\` in module \`v8\``
- `error[E0425]: cannot find value \`bar\` in module \`v8\``
- `error[E0432]: unresolved import \`v8::Baz\``
- `error[E0599]: no method named \`foo\` found for struct \`v8::Bar\``

```bash
grep -oP "v8::[A-Za-z_][A-Za-z0-9_]*" /tmp/deno_errors.txt \
  | sort | uniq -c | sort -rn \
  > /tmp/blocking_symbols.txt

head -30 /tmp/blocking_symbols.txt
```

## Step 3 — Cross-reference with deno_boa tasks.db

```bash
# Show blocking symbols that are NOT yet complete in the shim
while IFS=' ' read -r count symbol; do
  id="v8_$(echo "$symbol" | sed 's/v8:://; s/[A-Z]/_\l&/g; s/^_//' | tr '[:upper:]' '[:lower:]' | sed 's/__/_/g')"
  status=$(sqlite3 ../deno_boa/tasks/tasks.db \
    "SELECT COALESCE(status,'NOT_SEEDED') FROM tasks WHERE id='$id'" 2>/dev/null || echo "NOT_SEEDED")
  echo "$count $symbol [$id] → $status"
done < /tmp/blocking_symbols.txt | head -30
```

## Step 4 — Boost priorities for blocking symbols

For each symbol in /tmp/blocking_symbols.txt that has status = 'pending':

```bash
# Boost to priority 1 (high) if it's blocking deno compilation
sqlite3 ../deno_boa/tasks/tasks.db \
  "UPDATE tasks SET priority_rank=1, notes='blocking deno compilation', updated_at=datetime('now') \
   WHERE id='<id>' AND status='pending'"
```

Insert missing symbols that weren't previously seeded:
```bash
sqlite3 ../deno_boa/tasks/tasks.db \
  "INSERT OR IGNORE INTO tasks (id, symbol, category, priority_rank, usage_count, notes)
   VALUES ('<id>', '<symbol>', 'misc', 1, <count>, 'discovered: blocking deno compilation')"
```

## Step 5 — Update distribution tasks.db

```bash
# Log this check run
sqlite3 tasks/tasks.db \
  "INSERT OR REPLACE INTO milestones (id, name, status, error_count, checked_at)
   VALUES ('deno_compile', 'Deno compilation', \
     CASE WHEN $(wc -l < /tmp/deno_errors.txt) = 0 THEN 'pass' ELSE 'fail' END, \
     $(wc -l < /tmp/deno_errors.txt), datetime('now'))"
```

## Step 6 — Report

Print a summary:
- Total errors in vendor/deno
- Top 10 most-blocking symbols
- How many of those are pending/in_progress/complete/not_seeded in shim
- Recommendation: "Run `/fix-batch` to tackle the top N blockers"

## Rules
- Never modify `vendor/deno/` source
- Never modify shim source files directly — only update tasks.db priorities
- Always use absolute counts from the error file (not estimates)
