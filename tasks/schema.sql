-- Distribution-level task database for deno-boa-distribution.
-- Tracks compilation milestones and framework test results.
-- (V8 symbol implementation queue lives in ../deno_boa/tasks/tasks.db)

CREATE TABLE IF NOT EXISTS milestones (
    id          TEXT PRIMARY KEY,
    name        TEXT NOT NULL,
    status      TEXT NOT NULL DEFAULT 'pending',  -- pending | pass | fail
    error_count INTEGER DEFAULT NULL,
    notes       TEXT,
    checked_at  TEXT,
    created_at  TEXT NOT NULL DEFAULT (datetime('now')),
    updated_at  TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE TABLE IF NOT EXISTS framework_tests (
    id             TEXT PRIMARY KEY,
    framework      TEXT NOT NULL,
    status         TEXT NOT NULL DEFAULT 'pending', -- pending | pass | fail | partial
    error_summary  TEXT,
    deno_version   TEXT,
    tested_at      TEXT,
    created_at     TEXT NOT NULL DEFAULT (datetime('now')),
    updated_at     TEXT NOT NULL DEFAULT (datetime('now'))
);

-- Seed: compilation milestones in order
INSERT OR IGNORE INTO milestones (id, name, status) VALUES
    ('check_crate',       'check/ smoke-test crate compiles',      'pending'),
    ('deno_core',         'deno_core crate compiles',              'pending'),
    ('deno_runtime',      'deno_runtime crate compiles',           'pending'),
    ('deno_cli',          'deno CLI crate compiles',               'pending'),
    ('deno_full',         'Full deno workspace compiles',          'pending'),
    ('deno_binary',       'deno binary links and runs --version',  'pending');

-- Seed: framework tests in difficulty order
INSERT OR IGNORE INTO framework_tests (id, framework, status) VALUES
    ('hono',    'hono',      'pending'),
    ('astro',   'astro',     'pending'),
    ('next',    'next',      'pending'),
    ('svelte',  'svelte',    'pending'),
    ('nuxt',    'nuxt',      'pending');
