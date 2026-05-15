.PHONY: all check deno clean update-deno

all: check

# Verify the dep chain: distribution → (patch) deno_boa shim → boa_engine
check:
	cargo build -p check

# Build Deno with our v8 shim.
# Cargo's [patch.crates-io] cannot be injected from outside a workspace (issue #5539),
# so we temporarily append the patch to deno's workspace Cargo.toml, build, then restore.
# The submodule commit is never changed — only the working-tree file is touched during the build.
deno: check
	@[ -d vendor/deno ] || (echo "Missing vendor/deno — run: git submodule update --init" && exit 1)
	@cp vendor/deno/Cargo.toml vendor/deno/Cargo.toml.bak
	@printf '\n[patch.crates-io]\nv8 = { git = "https://github.com/b-runz/deno_boa" }\n' \
		>> vendor/deno/Cargo.toml
	cd vendor/deno && cargo build --bin deno; EXIT=$$?; \
		mv Cargo.toml.bak Cargo.toml; exit $$EXIT

# Pull latest deno (update submodule pointer)
update-deno:
	git submodule update --remote vendor/deno
	@echo "Check vendor/deno/Cargo.lock for v8 version and update:"
	@echo "  - deno_boa/Cargo.toml  [package] version"
	@echo "  - check/Cargo.toml     v8 = \"<version>\""

clean:
	cargo clean
