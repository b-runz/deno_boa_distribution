// Smoke-test: verifies the full dep chain compiles.
// deno_boa_distribution → (patch) v8 → deno_boa shim → boa_engine
pub use v8::boa_engine;
