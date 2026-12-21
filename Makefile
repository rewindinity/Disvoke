# Disvoke: run `make help` for the targets. Every target is a plain command you can also run
# by hand (Windows users without make: copy the command from the target).
CARGO ?= cargo
# Cross-compile with `make build TARGET=x86_64-pc-windows-gnu` (any installed rustup target).
TARGET ?=
TARGET_FLAG := $(if $(TARGET),--target $(TARGET),)

# Code map (https://github.com/rewindinity/codemap), pinned in tools/codemap/go.mod.
# tools/codemap/codemap.sh runs the version pinned in tools/codemap/go.mod: the prebuilt binary
# after `make map-tool-download`, otherwise compiled from source by `go tool` (cached).
# Developing codemap itself? Run `make map CODEMAP="go -C ../codemap run ./cmd/codemap"`.
CODEMAP ?= tools/codemap/codemap.sh

.PHONY: help run build test lint fmt validate map map-check map-tool-update map-tool-download

help: ## Show the targets
	@awk 'BEGIN {FS = ":.*## "} /^[a-zA-Z0-9_-]+:.*## / {printf "  %-18s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

run: ## Run the app (debug build)
	$(CARGO) run

build: ## Build the optimised binary (target/[TARGET/]release/disvoke)
	$(CARGO) build --release --locked $(TARGET_FLAG)

test: ## Run the tests
	$(CARGO) test --locked

lint: ## Run clippy with warnings as errors
	$(CARGO) clippy --locked --all-targets -- -D warnings

fmt: ## Format the code
	$(CARGO) fmt

validate: lint test map-check ## Everything CI runs on a pull request

map: ## Refresh the code map in .codemap/
	$(CODEMAP) build --root "$(CURDIR)"

map-check: ## Fail if .codemap/ does not match the code
	$(CODEMAP) check --root "$(CURDIR)"

map-tool-update: ## Update the pinned codemap to its latest release
	cd tools/codemap && go get -tool github.com/rewindinity/codemap/cmd/codemap@latest && go mod tidy

map-tool-download: ## Optional: download the prebuilt codemap of the pinned version (skips compiling it)
	tools/codemap/codemap.sh --download
