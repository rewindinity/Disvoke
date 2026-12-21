# Disvoke

<p align="center">
  <img src="assets/logo.svg" alt="Disvoke Logo" width="120" height="120">
</p>

**Disvoke** deletes your old Discord messages: direct messages and server messages, in bulk,
safely and at a pace Discord accepts. It is a small native desktop app for Linux, Windows and macOS.

It reads the list of your messages from the data package Discord gives you on request
(Settings → Privacy & Safety → _Request all of my data_), lets you pick what to remove, and deletes
it. One DM conversation can also be cleared without the data package.

## Install

**Linux and macOS**

```sh
curl -fsSL https://sh.rewindinity.dev/disvoke.sh | bash
```

**Windows** (Command Prompt)

```bat
curl -fsSLo disvoke-install.bat https://sh.rewindinity.dev/disvoke.bat && disvoke-install.bat
```

The installer downloads the latest release from GitHub, checks its SHA-256 checksum and installs
it for your user. Run it again to update or uninstall. Prefer to do it by hand? Download the file
for your system from the [Releases page](https://github.com/rewindinity/Disvoke/releases): it is a
single executable with nothing else to install. Details:
[docs/getting-started.md](docs/getting-started.md).

## Use

1. Request your data from Discord and wait for the e-mail with the ZIP file. Extract it.
2. Start Disvoke, open **Settings** and paste your Discord token.
   Your token is like a password: never share it.
3. Load the extracted folder (or drop it on the window), choose the conversations and filters.
4. Review the selection and start. You can stop at any time; with a history file the next run
   skips what was already deleted.

Step-by-step guide with every option: [docs/usage.md](docs/usage.md).

## Features

- Direct messages and server messages from the data package, with filters and a review step.
- DM cleaner that needs only a channel or user ID, no data package.
- Optional overwrite of each message (custom or random text) before it is deleted.
- Rate limiting with safety presets, automatic retry on HTTP 429, optional batch mode with random
  pauses.
- Resumable history file: interrupted runs continue where they stopped.
- Dark, Dark OLED and Light themes with four accent colours.
- 10 languages built in; more can be added as JSON files without rebuilding.

## Disclaimer

Automating a user account (self-botting) is against Discord's Terms of Service. Disvoke limits its
request rate to reduce the risk, but you use it entirely at your own risk. The authors are not
responsible for suspended accounts or lost data.

## Documentation

| Document                                           | For                                           |
| -------------------------------------------------- | --------------------------------------------- |
| [docs/getting-started.md](docs/getting-started.md) | Installing, updating, uninstalling            |
| [docs/usage.md](docs/usage.md)                     | Every screen and option, where files are kept |
| [docs/architecture.md](docs/architecture.md)       | How the app works inside                      |
| [docs/development.md](docs/development.md)         | Building, testing, translating, releasing     |
| [AGENTS.md](AGENTS.md)                             | Instructions for code agents                  |

## License

MIT, see [LICENSE](LICENSE).
