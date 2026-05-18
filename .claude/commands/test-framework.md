# /test-framework — Framework Tester: scaffold and test a web framework under Deno-on-Boa

Usage: `/test-framework <framework-name>`

Supported frameworks: `nuxt`, `next`, `astro`, `svelte`, `hono`

## What it does

Spawn an **Agent** (subagent_type: `framework-tester`) with this prompt:

> Test the `<framework-name>` framework under Deno-on-Boa.
> framework=<framework-name>
>
> Run all Steps 0–8 of your agent instructions.
> Return: `FRAMEWORK_PASS: <name>` or `FRAMEWORK_FAIL: <name> — <reason>`

## Prerequisites

Before running this command:
1. Ensure `deno --version` works (deno is compiled and on PATH)
2. Run `/check-deno` to confirm deno itself compiles
3. The shim must be advanced enough for deno_core to load

## Running multiple frameworks

To test all frameworks in sequence, run:
```
/test-framework hono
/test-framework astro
/test-framework next
/test-framework nuxt
/test-framework svelte
```

Start with `hono` (simplest) and work up to `nuxt` (most complex).
