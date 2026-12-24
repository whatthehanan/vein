# Vein

A native macOS database client written in [Blood](https://blood-lang.org), for SQLite, MySQL and PostgreSQL. It is also an [MCP server](#mcp), so Claude and other AI clients can explore your databases, read-only.

## Build and run

Needs Blood 0.0.20 and the Xcode Command Line Tools.

```bash
scripts/build.sh
```

```bash
open build/Vein.app
```

Running `blood` yourself? Set `DEVELOPER_DIR=/Library/Developer/CommandLineTools` first, or linking can fail with a newer Xcode SDK.

## What it does

- **Connections**: up to 8 open at once, each on its own thread with its own tabs. Colors, a read-only switch and a connection test. Passwords live in the macOS Keychain.
- **Tables**: paging, sorting, stackable filters, resizable columns, structure and DDL views, row details, and links to the row a foreign key points at.
- **Editing**: edits, new rows and deletions are staged and shown in color, then committed together. If one fails, none are applied. Only tables with a primary key can be edited.
- **SQL**: highlighting, autocomplete from your schema and aliases, formatting, run one statement or all, several results per run, stop, saved queries and history. A `DELETE` or `UPDATE` without `WHERE`, among others, asks first.
- **Getting around**: ⌘K finds any table, query or action. ⌘/ lists the shortcuts.
- **Export and copy**: CSV, JSON, SQL `INSERT` and Markdown.
- **Right-click menus**: copy, filter, sort and edit from rows, columns, tabs, tables, queries and the SQL editor.
- **AI clients**: an MCP server that lists connections, describes tables and runs read-only queries.
- Light and dark themes.

## MCP

Save a connection in Vein, copy `build/Vein.app` to `/Applications`, then add it to Claude Code:

```bash
claude mcp add --scope user vein -- /Applications/Vein.app/Contents/MacOS/vein mcp
```

For Claude Desktop, Cursor and most other clients, add this to their MCP settings:

```json
{ "mcpServers": { "vein": { "command": "/Applications/Vein.app/Contents/MacOS/vein", "args": ["mcp"] } } }
```

- **Four tools**: `list_connections`, `list_tables`, `describe_table` and `run_query`.
- **Always read-only**, even for connections you can edit in the app.
- **No window needed**: the client starts Vein in the background.
- **Bounded**: up to 1,000 rows a query, stopped after 30 seconds or when the client cancels.
- **Passwords stay in the Keychain**. Every saved connection is available, though, and query results go to the AI client.

[docs/mcp.md](docs/mcp.md) has the steps for each client, the tools' arguments, what read-only covers, and troubleshooting.

## Limits

- PostgreSQL support has not been tested against a real server yet.
- MySQL connections are not encrypted. Use them locally, or through an SSH tunnel.
- PostgreSQL TLS uses Blood's own TLS 1.3 code, which has not been audited.
- IPv4 only.
- A query shows its first 5,000 rows.

## Tests

```bash
DEVELOPER_DIR=/Library/Developer/CommandLineTools blood test src/*_tests.blood
```

SQLite tests always run. The server tests create and drop tables named `vein_*`, and pass without checking anything unless these are set:

```bash
export VEIN_TEST_MYSQL="host:port:user:password:database"
```

```bash
export VEIN_TEST_PG="host:port:user:password:database"
```

`vein --shot table --headless-render out.png --frames 3` renders a screen without opening a window (see `src/shots.blood`). `VEIN_HOME` moves the settings folder, which is normally `~/Library/Application Support/Vein`.
