# Vein

A small, native database client for the Mac. Browse and edit tables, write SQL, and let AI clients such as Claude explore your data without being able to change it.

Vein works with SQLite, MySQL, MariaDB and PostgreSQL. It is written in [Blood](https://blood-lang.org) and draws its own native window, with no Electron or web view.

![The orders table in Vein, with one edited cell and one row marked for deletion, waiting to be committed](docs/images/editing.png)

[Install](#install) · [Features](#features) · [AI clients](#use-it-from-an-ai-client) · [Limits](#limits) · [Contributing](CONTRIBUTING.md)

## Status

Vein is young, and so is the language it is written in. Keep backups, and turn on **Read-only** for connections you can't afford to change by accident.

| Database | State |
| --- | --- |
| SQLite | Tested on every run of the test suite |
| MySQL, MariaDB | Tested against MySQL 8.4 and MariaDB 11.7 |
| PostgreSQL | Tested against PostgreSQL 14, 17 and 18 |

## Install

You need macOS 15 or later on Apple silicon.

With [Homebrew](https://brew.sh):

```bash
brew install --cask whatthehanan/tap/vein
```

Or download the zip from the [latest release](https://github.com/whatthehanan/vein/releases/latest), unzip it and move `Vein.app` to your Applications folder.

Either way, macOS blocks Vein the first time you open it, because the app isn't notarized by Apple. Go to System Settings → Privacy & Security and choose **Open Anyway**.

You can also [build it yourself](#build-from-source).

Then press ⌘O to open a SQLite file, or ⌘N to connect to a server.

## Features

### Browse and edit

- Page, sort and filter tables. Click with ⌘ on a foreign key to open the row it points at.
- See a table's columns, indexes and `CREATE` statement.
- Edits, new rows and deletions are staged and shown in color until you commit. They are applied in one transaction, so if one fails, none are kept.
- Add, change, rename and drop columns, and add and drop indexes, in the Structure view. Changes are staged too, and Vein shows the SQL before it runs. If one statement fails, nothing is changed.
- Right-click rows, columns, tabs and tables for what you can do with them.
- Copy or export as CSV, JSON, SQL `INSERT` or Markdown.
- Import CSV into a table, matching columns by name, or as a new table. If a row doesn't fit, Vein names its line and keeps none of them.
- Run an SQL file, including dumps from `pg_dump`, `mysqldump`, `mariadb-dump` and `sqlite3`. Vein first says how many statements it has, whether any drop something, and whether a failure can be undone.

### Write SQL

![A query in Vein's SQL editor, with its results below](docs/images/query.png)

- Highlighting, formatting, and autocomplete that knows your tables, columns and aliases.
- Run one statement, a selection or everything. Each statement gets its own result.
- Stop a slow query without freezing the window.
- Vein asks before it runs a `DROP`, a `TRUNCATE`, or a `DELETE` or `UPDATE` without `WHERE`.
- Saved queries, and a history of what you ran.
- Open queries are kept when you disconnect or quit, and come back when you next connect.

### Connections

- Up to eight open at once, each with its own tabs and color.
- Passwords are stored in the macOS Keychain.
- A read-only switch for each connection.
- **Require TLS** encrypts the connection and checks the server's certificate, against the ones your Mac trusts or a CA file you choose.
- **Use an SSH tunnel** reaches a server through another one. It runs the Mac's own `ssh`, so your keys, agent and `~/.ssh/config` work.

### Shortcuts

| Keys | Action |
| --- | --- |
| ⌘K | Find any table, query or action |
| ⌘T | New query |
| ⌘↩ | Run the statement at the cursor |
| ⇧⌘↩ | Run everything |
| ⌘. | Stop |
| ⌘F | Filter rows |
| ⌘S | Commit staged changes, or save the query |

⌘/ shows the full list, except in the SQL editor, where it comments out lines.

## Use it from an AI client

Vein is also a local [MCP](https://modelcontextprotocol.io) server. An AI client can list your connections, look up tables and run read-only queries. To add it to Claude Code:

```bash
claude mcp add --scope user vein -- /Applications/Vein.app/Contents/MacOS/vein mcp
```

Before you do, know that the client can read **every** connection saved in Vein, and that query results are sent to it. Passwords are not.

[Using Vein from an AI client](docs/mcp.md) covers other clients, the tools, and exactly what read-only does and doesn't stop.

## Limits

- Connections are only encrypted if you turn on **Require TLS** or **Use an SSH tunnel**. The TLS code comes from Blood and has not been audited.
- TLS needs version 1.3, and a certificate signed by a CA. A MySQL server that made its own certificate needs a tunnel instead.
- An SSH tunnel can't ask for a password or a passphrase. Use a key, and connect to the server once in Terminal first, so your Mac knows it.
- IPv4 only.
- Only tables with a primary key can be edited.
- The Structure view doesn't change primary keys, foreign keys or checks, and doesn't make new tables. Write SQL for those.
- A query shows its first 5,000 rows.
- Files to import have to be UTF-8 text of at most 1 GB. Make a `mysqldump` of binary data with `--hex-blob`.
- MySQL can't undo everything a dump does, so one that fails halfway leaves its first part behind. Vein says so before you run it.
- Text boxes and the Structure and DDL views have no right-click menu yet.

## Build from source

You need the Xcode Command Line Tools (`xcode-select --install`) and Blood 0.0.20. To install Blood:

```bash
curl -fsSLO https://github.com/anomalyco/blood/raw/HEAD/tools/install/install.sh
```

```bash
sh install.sh --version 0.0.20
```

Then build and open Vein:

```bash
git clone https://github.com/whatthehanan/vein.git
```

```bash
cd vein
```

```bash
scripts/build.sh
```

```bash
open build/Vein.app
```

macOS may ask again about your saved passwords after each build, because the app isn't signed with a developer certificate.

## Your data

Vein keeps its connections, saved queries, theme and last 500 queries in `~/Library/Application Support/Vein/vein.json`. That file is plain text, so any secret in a query you run ends up in it. The query tabs you have open are kept the same way in `tabs.json` next to it, whether or not you ran them, until you close them. Passwords for connections go to the Keychain instead.

Vein only connects to the databases you add. It has no telemetry and doesn't check for updates.

## Contributing

Bug reports and pull requests are welcome. [CONTRIBUTING.md](CONTRIBUTING.md) explains the code and the tests, and [SECURITY.md](SECURITY.md) how to report a vulnerability.

## License

[MIT](LICENSE)
