# AGENTS.md: Disvoke

Instructions for code agents (Claude Code, Codex, Cursor and others) working in this repository.
People are welcome to read it too; the user documentation starts at [README.md](README.md).

## What this project is

Disvoke is a native desktop app (Rust 2024, `egui`/`eframe`) that deletes a user's own Discord
messages. It reads the messages from Discord's GDPR data pack (or fetches one DM channel directly),
lets the user filter and review them, then deletes them through the Discord HTTP API with rate
limiting, optional edit-before-delete and a resumable history file. It runs on Linux, Windows and
macOS. There is no server and no telemetry; the only network peer is `discord.com`.

## Code map: refresh it before and after every task (mandatory)

1. **Before you start:** run `make map`, then read `.codemap/CODEMAP.md`.
2. **Find code with the map, not by browsing:** `grep ' Name' .codemap/symbols.txt`, or
   `tools/codemap/codemap.sh def|outline|callers|callees|refs|tests NAME`.
   Results are matched by name, not type: confirm in the source before editing.
3. **When you finish** any task that changed code: run `make map` and include `.codemap/` in the
   change. CI fails when the map is stale.

If `make map` fails because Go or a C compiler is missing, try `make map-tool-download` (prebuilt
binary of the pinned version, Linux and Windows); if that fails too, say so in your report; never skip it
silently. Setup: [docs/development.md](docs/development.md).

## Commands

| Task | Command |
|---|---|
| Run the app | `make run` (`cargo run`) |
| Release build | `make build` (cross: `make build TARGET=x86_64-pc-windows-gnu`) |
| Tests | `make test` (`cargo test --locked`) |
| Lint | `make lint` (clippy, warnings are errors) |
| Everything CI runs | `make validate` |
| Format | `rustfmt --edition 2024 <touched files>`; the tree is not fully fmt-clean, so never run `cargo fmt` on everything in a feature change |

Linux builds need `pkg-config libxkbcommon-dev libwayland-dev libgl1-mesa-dev` (Debian/Ubuntu names).

## Where things are

| Area | Location |
|---|---|
| Entry point, window, icon | `src/main.rs` |
| App state, messages between the UI and background tasks (`AppMsg`), settings save | `src/app.rs` (`DisvokeApp`) |
| Discord API: token check, DM channel lookup, deletion and edit jobs, 429 handling, stop signal | `src/discord.rs` (`DeletionJob`, `DeletionEvent`, `DmFetchEvent`) |
| Data pack parsing and filtering (`Messages/c<channel id>/channel.json` and `messages.json`) | `src/pack.rs` (`parse_pack`, `filter_pack`) |
| Deletion history (resume support) | `src/history.rs` (`DeletionHistory`) |
| Persisted settings (`settings.json` in the OS config dir) | `src/store.rs` |
| Translations: built-in `locales/*.json`, extra files from `locales/` next to the binary | `src/i18n.rs` |
| Theme, colours, icons | `src/theme.rs`, `src/icons.rs` |
| Screens: dashboard, DM cleaner, pack, review, progress, settings | `src/ui/*.rs` |

Architecture overview: [docs/architecture.md](docs/architecture.md).

## Conventions

- Long-running work (HTTP, file dialogs, parsing) runs on the tokio runtime in `DisvokeApp` and
  reports back through `AppMsg` over the channel; the UI thread never blocks.
- Every user-visible string goes through `i18n.t("key")` / `i18n.fmt(...)` and gets a key in
  **every** file in `locales/` (English text as fallback when unsure, never a missing key).
- Settings are `#[serde(default)]` so old `settings.json` files keep loading; never rename a field
  without an alias.
- The account token is a secret: never log it, print it, put it in errors or write it anywhere but
  the settings file the user chose to save.
- Respect Discord rate limits: keep the 429 retry path and the configured delays intact.
- Comments explain why, not what.

## Rules

- Never commit, push or tag unless asked. There is no CHANGELOG: release notes are generated from
  pull requests, so describe user-visible changes in the pull request.
- Releases: set `version` in `Cargo.toml`, then push the tag `vX.Y.Z`; the release workflow refuses a
  tag that differs from `Cargo.toml`.
- Plans, notes and scratch files (`tmp.md`, `plan*.md`, `docs/plan/`) and agent skills stay out of
  git (see `.gitignore`).

## Definition of done

1. `make validate` passes (clippy, tests, code map check).
2. New strings exist in every `locales/*.json`.
3. User-facing behaviour changes are reflected in `README.md` or `docs/`.
4. `make map` was run last and `.codemap/` is part of the change.
