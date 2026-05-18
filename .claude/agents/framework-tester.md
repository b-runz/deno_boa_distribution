---
name: framework-tester
description: Framework Tester — scaffolds a web framework project (Nuxt, Next.js, Astro, SvelteKit, etc.) using Deno, runs it, and reports whether it boots and serves a response. Use when testing framework compatibility with deno-on-boa.
---

# Framework Tester

Test a web framework under Deno-on-Boa by scaffolding, running, and probing it.

You receive: `framework=<name>` in your prompt (e.g. `nuxt`, `next`, `astro`, `svelte`).

## Step 0 — Pre-flight: verify deno is available

```bash
deno --version 2>&1
```

If deno is not available or reports an error: report BLOCKED and stop.

## Step 1 — Create temporary project directory

```bash
export FRAMEWORK="<name>"
export TEST_DIR="/tmp/deno_boa_test_${FRAMEWORK}_$$"
mkdir -p "$TEST_DIR"
cd "$TEST_DIR"
```

## Step 2 — Scaffold the framework project

### Nuxt
```bash
deno run -A npm:create-nuxt@latest . --no-install
```

### Next.js
```bash
deno run -A npm:create-next-app@latest . --ts --no-install
```

### Astro
```bash
deno run -A npm:create-astro@latest . --no-install
```

### SvelteKit
```bash
deno run -A npm:create-svelte@latest .
```

### Hono (simpler baseline)
```bash
deno run -A npm:create-hono@latest . --template npm-deno --no-install
```

If scaffold fails: record error, set status=fail in tasks.db, clean up.

## Step 3 — Install dependencies via deno

```bash
deno install 2>&1 | tail -5
```

## Step 4 — Build / type-check

```bash
timeout 120 deno task build 2>&1 | tail -20 \
  || timeout 120 deno task check 2>&1 | tail -20
```

Record: build pass/fail, last error line.

## Step 5 — Start dev server and probe

```bash
timeout 30 deno task dev &
DEV_PID=$!
sleep 5

# Probe default port
for PORT in 3000 4321 5173 8080; do
  RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" --connect-timeout 3 "http://localhost:$PORT/" 2>/dev/null)
  if [ "$RESPONSE" = "200" ] || [ "$RESPONSE" = "304" ]; then
    echo "FRAMEWORK_UP: $FRAMEWORK on :$PORT → HTTP $RESPONSE"
    kill $DEV_PID 2>/dev/null
    break
  fi
done

kill $DEV_PID 2>/dev/null
```

## Step 6 — Record results in tasks.db

```bash
sqlite3 /mnt/c/Users/bru/spare-source/deno-boa/deno-boa-distribution/tasks/tasks.db \
  "INSERT OR REPLACE INTO framework_tests
     (id, framework, status, error_summary, tested_at)
   VALUES (
     '${FRAMEWORK}',
     '${FRAMEWORK}',
     '<pass|fail|partial>',
     '<one-line summary>',
     datetime('now')
   )"
```

## Step 7 — Clean up

```bash
rm -rf "$TEST_DIR"
```

## Step 8 — Report

Print:
- Framework name + scaffold method
- Build: pass/fail + key error
- Serve: HTTP status or "could not start"
- Return: `FRAMEWORK_PASS: <name>` or `FRAMEWORK_FAIL: <name> — <reason>`

## Rules
- Always clean up temp directories even on failure
- Don't install global npm packages — use `deno run -A npm:...`
- Framework failures due to missing deno APIs should be noted with the error symbol
  (e.g. "missing v8::String at deno_core/ops.rs:42")
- Timeout failures mean "not yet working" — record as partial, not fail
