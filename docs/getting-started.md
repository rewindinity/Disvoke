# Getting started

Disvoke is a single executable. Nothing else needs to be installed to run it.

## Supported systems

| System | Architectures | Release file |
|---|---|---|
| Linux (glibc, X11 or Wayland) | x86_64, arm64 | `disvoke-linux-x86_64`, `disvoke-linux-arm64` |
| Windows 10 and 11 | x86_64, arm64 | `disvoke-windows-x86_64.exe`, `disvoke-windows-arm64.exe` |
| macOS 11 or newer | Apple Silicon, Intel | `disvoke-macos-arm64`, `disvoke-macos-x86_64` |

On Linux, native file dialogs use GTK 3 or `xdg-desktop-portal`, which desktop distributions
already have.

## Install with the installer (recommended)

**Linux and macOS**, in a terminal:

```sh
curl -fsSL https://sh.rewindinity.dev/disvoke.sh | bash
```

**Windows**, in Command Prompt (`cmd`):

```bat
curl -fsSLo disvoke-install.bat https://sh.rewindinity.dev/disvoke.bat && disvoke-install.bat
```

The installer shows a menu (install, update, uninstall), downloads the release for your system
from GitHub, verifies its SHA-256 checksum against the release's `SHA256SUMS` file and installs it:

| System | Program | Menu entry |
|---|---|---|
| Linux | `~/.local/bin/disvoke` (`/usr/local/bin` when run as root) | `~/.local/share/applications/disvoke.desktop` |
| macOS | `~/.local/bin/disvoke` (`/usr/local/bin` when run as root) | none: start it from a terminal |
| Windows | `%LOCALAPPDATA%\Programs\Disvoke\disvoke.exe` | Start menu shortcut |

The same installer ships with every release (`install.sh`, `update.sh`, `install.bat`), so you can
also download and run it from the [Releases page](https://github.com/rewindinity/Disvoke/releases)
without the `sh.rewindinity.dev` site.

Options for scripts (Linux and macOS):

```sh
./install.sh --yes                   # install the latest release without questions
./install.sh --version v2.0.0        # install a specific release
./install.sh --prefix /opt/disvoke   # install into /opt/disvoke/bin
./install.sh --uninstall
./update.sh                          # update to the latest release if a newer one exists
```

## Install by hand

1. Download the file for your system from the
   [Releases page](https://github.com/rewindinity/Disvoke/releases), and `SHA256SUMS`.
2. Check it: `sha256sum -c SHA256SUMS --ignore-missing` (Linux), `shasum -a 256 -c SHA256SUMS`
   (macOS) or `certutil -hashfile disvoke-windows-x86_64.exe SHA256` (Windows, compare by eye).
3. Linux and macOS: `chmod +x disvoke-*` and run it. Windows: double-click the `.exe`.

## Build from source

See [development.md](development.md).

## Update and uninstall

Run the installer again and choose *Update* or *Uninstall*. Uninstalling removes the program and
the menu entry; your settings stay (see [usage.md](usage.md#where-disvoke-keeps-its-files)) until
you delete them.
