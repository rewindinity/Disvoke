# Using Disvoke

## Before you start

- **Your token.** Disvoke acts as your account, so it needs your Discord authorization token.
  It is stored only on your computer and sent only to `discord.com`. Anyone with your token can
  use your account: never share it, and change your password afterwards if you are worried
  (that invalidates the token).
- **Terms of Service.** Automating a user account is against Discord's Terms of Service. Use slow
  settings to keep the risk low.

### Finding your token

1. Open Discord in a web browser (or press `Ctrl+Shift+I` in the desktop app) to open the
   developer tools.
2. Open the **Network** tab, then switch channels or send a message.
3. Click any request to `discord.com/api`, find **Request Headers** and copy the value of
   `Authorization`.

## Option A: clean everything with the data package

1. In Discord: **Settings → Privacy & Safety → Request all of my data**. Discord e-mails you a ZIP
   file, usually within a few days.
2. Extract the ZIP. The extracted folder contains a `Messages` folder.
3. In Disvoke, open **Settings → Account**, paste the token, press **Verify token** and
   **Save settings**.
4. On the **Pack** screen, choose the extracted folder or drop it on the window. Disvoke lists your
   servers and direct messages with message counts.
5. Pick conversations, optionally filter by text or date, then **Review**: every selected message
   is listed and can be unticked.
6. Start the deletion. The **Progress** screen shows each message and can stop at any time.

## Option B: clear one DM without the data package

1. Open **Direct DM**.
2. Enter the DM channel ID, a `https://discord.com/channels/@me/...` link, or the other user's ID.
   To copy IDs, enable *Developer Mode* in Discord (Settings → Advanced) and right-click the DM.
3. Optionally enter text the messages must contain, then **Fetch messages**. Disvoke scans the
   conversation and selects your messages.
4. Review or delete directly.

## Settings

### Cleaning & Safety

| Setting | Default | Meaning |
|---|---|---|
| Delay between requests | 4 s | Wait between two API calls. Presets: Fast 2 s, Balanced 4 s, Safe 8 s. Minimum 1 s. |
| Batch mode | off | Delete in batches of a random size (400 to 600 messages), with a random pause (10 to 120 minutes) between batches. |
| Edit before delete | off | Overwrite each message before deleting it, with your text (default `[deleted]`) or random characters (default 16). |

When Discord answers *429 Too Many Requests*, Disvoke waits for the time Discord asks for and retries.

### History

With a history file, Disvoke records the ID of every deleted message (saved every 20 deletions and
at the end) and skips those IDs next time, so an interrupted run can simply be started again.

### Appearance & Language

Theme (Dark, Dark OLED, Light), accent colour (orange, blue, green, red) and interface language.

## Where Disvoke keeps its files

| What | Linux | macOS | Windows |
|---|---|---|---|
| Settings (`settings.json`, includes the token) | `~/.config/disvoke/` | `~/Library/Application Support/com.disvoke.Disvoke/` | `%APPDATA%\disvoke\Disvoke\config\` |
| Deletion history | where you chose (default name `disvoke-history.json`) | same | same |

## Adding a language

Disvoke ships with English, Polish, German, Dutch, Czech, Slovak, Russian, Italian, Spanish and
French. To add another, copy `locales/en.json` from the repository to a folder named `locales`
next to the Disvoke executable (or in the folder you start it from), rename it to the language code
(`pt.json`) and translate the values. It appears in the language list on the next start.
