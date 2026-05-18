# deno-boa-distribution — Claude Code Project Instructions

## Project Goal
Compile Deno against the `deno_boa` shim (a drop-in replacement for the `v8` crate backed by Boa)
and ultimately run standard web frameworks (Nuxt, Next.js, Astro) under Deno-on-Boa.

## Repo Layout
```
deno-boa/
├── deno-boa-distribution/       ← YOU ARE HERE
│   ├── .claude/
│   │   ├── CLAUDE.md            ← this file
│   │   ├── agents/              ← compile-analyst, framework-tester
│   │   └── commands/            ← /check-deno, /fix-batch, /test-framework
│   ├── tasks/
│   │   ├── tasks.db             ← SQLite: distribution-level goals & framework tests
│   │   ├── schema.sql           ← DB schema
│   │   └── init_db.sh           ← initialize or reset tasks.db
│   ├── vendor/deno/             ← pinned Deno source (the target to compile)
│   ├── check/                   ← smoke-test crate (verifies patch chain)
│   └── Cargo.toml               ← workspace: patches v8 → deno_boa
└── deno_boa/                    ← the shim crate (name = "v8")
    ├── .claude/                 ← shim-specific agents/commands (analyst, tdd, impl, validate)
    ├── src/                     ← shim implementation
    ├── tests/                   ← per-symbol test files
    └── tasks/tasks.db           ← SQLite: V8 symbol implementation queue
```

## Two-Level Task System

### Level 1: `deno_boa/tasks/tasks.db` (V8 Symbol Queue)
Tracks individual V8 API symbols that the shim must implement.
Managed by `deno_boa/.claude/` agents. Use `/seed` and `/start` from that project.

### Level 2: `deno-boa-distribution/tasks/tasks.db` (Distribution Goals)
Tracks higher-level milestones:
- Deno compilation progress (which modules compile)
- Framework test scaffolds (nuxt, next, astro, etc.)

## Workflow

```
/check-deno  →  compile-analyst  →  identifies blocking symbols
              →  updates deno_boa tasks.db priorities
              →  reports milestone progress

/fix-batch   →  pick N highest-priority pending symbols
              →  run deno_boa /start pipeline
              →  re-run /check-deno to measure progress

/test-framework <name>  →  framework-tester
                         →  scaffold project + run test
```

## Agents

| Agent (`agents/`)       | Role                                                        |
|-------------------------|-------------------------------------------------------------|
| `compile-analyst`       | Runs cargo check on vendor/deno, maps errors to shim gaps  |
| `framework-tester`      | Scaffolds framework project, runs, checks output           |

## Commands

| Command (`commands/`)   | What it does                                                |
|-------------------------|-------------------------------------------------------------|
| `/check-deno`           | cargo check vendor/deno, report errors + update priorities  |
| `/fix-batch`            | Pick next batch of blockers, delegate to deno_boa /start    |
| `/test-framework`       | Test a specific framework (nuxt/next/astro)                 |

## Key Tools
- `cargo check -p deno`       → check deno CLI crate compilation
- `cargo check --workspace`   → check all vendor/deno crates
- `sqlite3 tasks/tasks.db`    → distribution task queue
- `sqlite3 ../deno_boa/tasks/tasks.db` → shim symbol queue

## Coding Rules
- Never modify `vendor/deno/` source — it is a pinned reference
- Compilation fixes go in `../deno_boa/src/` (the shim)
- Framework tests use temporary directories (cleaned up after each test)
- All framework scaffold commands use `deno` (not node/npm directly)

## Current Status
- Shim crate: compiles with stubs; ~3 symbols implemented
- Deno compilation: not yet attempted against the shim
- Frameworks: not yet tested
