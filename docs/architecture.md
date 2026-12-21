# Architecture

Disvoke is one Rust binary: an `eframe`/`egui` window plus a tokio runtime for background work.

## Modules

| Module | Responsibility |
|---|---|
| `src/main.rs` | Window setup, icon, starts `DisvokeApp` |
| `src/app.rs` | `DisvokeApp`: all UI state, the tokio runtime, the channel of `AppMsg` messages from background tasks |
| `src/discord.rs` | Discord HTTP client: token check, DM lookup, message scan, edit and delete jobs, 429 handling, stop signal |
| `src/pack.rs` | Reads the GDPR data package into servers and DMs, filters messages |
| `src/history.rs` | Deletion history file: load, add, save |
| `src/store.rs` | `Settings` and their JSON file in the OS config directory |
| `src/i18n.rs` | Translations: built-in `locales/*.json` plus extra files found at runtime |
| `src/theme.rs`, `src/icons.rs` | Colours, themes, vector icons |
| `src/ui/` | One file per screen: `dashboard`, `pack`, `dm`, `review`, `progress`, `settings` |

The current map of every file and symbol is `.codemap/CODEMAP.md`.

## Threading model

The UI runs on the main thread and must never block. Anything slow (HTTP requests, file dialogs,
parsing a data package, deletion jobs) is spawned on the tokio runtime owned by `DisvokeApp`. Tasks
report back by sending an `AppMsg` (or a `DeletionEvent` / `DmFetchEvent`) through a channel and
calling `ctx.request_repaint()`; the next frame applies the message to the state. Jobs check a shared
`StopSignal` between requests so *Stop* takes effect immediately.

## Data package format

Discord's package contains `Messages/c<channel id>/` folders, each with:

- `channel.json`: channel type, name, server (`guild`) for server channels, recipients for DMs;
- `messages.json`: the user's own messages with `ID`, `Timestamp`, `Contents`, `Attachments`.

`pack::parse_pack` groups channels into servers and DMs; `pack::filter_pack` applies the user's
selection and filters.

## Discord API

All calls go to `https://discord.com/api/v10` with the user's token and a browser-like user agent:

| Call | Used for |
|---|---|
| `GET /users/@me` | Verify the token, show the account |
| `GET /channels/{id}` | Resolve a DM channel |
| `POST /users/@me/channels` | Open a DM from a user ID (and reopen closed DMs before deleting) |
| `GET /channels/{id}/messages?limit=100&before=…` | Scan a DM for the user's messages |
| `PATCH /channels/{id}/messages/{message}` | Edit before delete |
| `DELETE /channels/{id}/messages/{message}` | Delete |

Requests are spaced by the configured delay. A 429 response is retried after the `retry_after`
Discord returns. Batch mode adds random pauses between batches.

## Persistence

- Settings: `settings.json` in the OS config directory (`directories::ProjectDirs`). Every field is
  `#[serde(default)]`, so files from older versions load.
- History: a JSON list of deleted message IDs at a path the user picks.
