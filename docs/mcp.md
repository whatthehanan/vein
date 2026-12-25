# Using Vein from an AI client

Vein is an [MCP](https://modelcontextprotocol.io) server. Claude and other AI clients can use it to explore the databases you saved in Vein and answer questions about them. The client starts Vein in the background when it needs it, so the window doesn't have to be open.

## Before you start

1. [Install Vein](../README.md#install) in `/Applications`. If you keep it elsewhere, change the path in the steps below. It must be a full path.
2. Open Vein and save at least one connection, with its password.
3. Check that you're happy for the client to read [every connection you saved](#what-a-client-can-and-cant-do).

## Add it to a client

The Claude Code steps have been tried. The Claude Desktop and Cursor steps haven't been yet, so please [open an issue](https://github.com/whatthehanan/vein/issues) if one is wrong.

### Claude Code

```bash
claude mcp add --scope user vein -- /Applications/Vein.app/Contents/MacOS/vein mcp
```

`--scope user` makes it available in all your projects. Check that it connects:

```bash
claude mcp get vein
```

Sessions that were already open need a restart. To remove it again:

```bash
claude mcp remove vein -s user
```

### Claude Desktop

Open Settings, then Developer, then Edit Config. This opens `~/Library/Application Support/Claude/claude_desktop_config.json`. Add `vein` to `mcpServers`, next to any servers already there:

```json
{
  "mcpServers": {
    "vein": {
      "command": "/Applications/Vein.app/Contents/MacOS/vein",
      "args": ["mcp"]
    }
  }
}
```

Then quit Claude Desktop and open it again.

### Cursor

Put the same JSON in `~/.cursor/mcp.json`, or in `.cursor/mcp.json` inside one project.

### Other clients

Any client that can run a local (stdio) MCP server works. Give it this command:

```
/Applications/Vein.app/Contents/MacOS/vein mcp
```

## Try it

- "Which databases do I have in Vein?"
- "What tables are in my shop database, and how are they related?"
- "Which ten customers spent the most last month?"

## Tools

| Tool | What it does | Arguments |
| --- | --- | --- |
| `list_connections` | Lists the saved connections | none |
| `list_tables` | Lists tables, views and other schemas | `connection`, optional `schema`, `search` |
| `describe_table` | Shows columns, keys, foreign keys, indexes and the `CREATE` statement | `connection`, `table`, optional `schema` |
| `run_query` | Runs one read-only statement | `connection`, `sql`, optional `schema`, `max_rows` |

`connection` is a name or id from `list_connections`. `schema` is a PostgreSQL schema or a MySQL database.

## What a client can and can't do

- **It can't write**, even on connections you can edit in the app. Vein only accepts statements that start with `SELECT`, `WITH`, `VALUES` or `EXPLAIN`, plus `PRAGMA` on SQLite, `SHOW`, `DESCRIBE` and `TABLE` on MySQL, and `SHOW` and `TABLE` on PostgreSQL. SQLite files are opened read-only. On MySQL and PostgreSQL, queries run in a read-only transaction that is rolled back.
- **Functions are the exception.** A function your database user may call can have effects a read-only transaction doesn't stop, such as ending another session. A database user with few rights is the safest choice.
- **It can see every saved connection.** There is no switch per connection yet. What a query returns goes to the AI client.
- **It never gets your passwords** or database user names from `list_connections`. Passwords stay in the macOS Keychain.
- **It leaves Vein's settings alone.** Its queries don't appear in Vein's history.

## Limits

- One statement at a time, without a `;` inside text or a comment in front.
- 100 rows unless more are asked for, and 1,000 at most. Long answers and long values are cut, and the answer says so.
- A query is stopped after 30 seconds, or when the client cancels it. Calls run one after another.
- Local clients only: there is no HTTP server.

## If something goes wrong

- **A window opens, or the client can't connect.** The installed Vein is older than 0.2.0, the first version with MCP support. Install the [latest release](https://github.com/whatthehanan/vein/releases/latest).
- **macOS asks about the Keychain.** Choose Always Allow. It may ask again after an update or a rebuild, because the app isn't signed with a developer certificate.
- **"Vein found no password for this connection."** Open the connection in Vein and save its password.
- **"The SSH tunnel didn't open."** The server runs `ssh` the way Vein does. If the key has a passphrase, add it with `ssh-add` first.
- **"No database selected."** Pass `schema`, or set a database on the connection.

## Protocol

Vein supports MCP 2026-07-28, and the older 2025-11-25, 2025-06-18 and 2024-11-05. The messages are in [`src/mcp.blood`](../src/mcp.blood) and the server is in [`src/mcp_server.blood`](../src/mcp_server.blood).
