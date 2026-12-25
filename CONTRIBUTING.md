# Contributing to Vein

Bug reports, fixes and ideas are welcome. For anything large, open an issue first so we can agree on the approach.

For a security problem, follow [SECURITY.md](SECURITY.md) instead of opening an issue.

## Report a bug

Say what you did, what you expected and what happened, along with:

- the Vein version and your macOS version
- the database and its version
- the table's `CREATE` statement or the query, if it matters

Remove passwords, host names and real data first, from screenshots too.

## Set up

Follow [Build from source](README.md#build-from-source). For a quicker, unoptimized build:

```bash
scripts/build.sh --dev
```

`build.sh` finds Blood and the right SDK by itself. To run `blood` directly, set these in your shell first. Without the second one, linking can fail with a newer Xcode SDK.

```bash
export PATH="$HOME/.blood/bin:$PATH"
```

```bash
export DEVELOPER_DIR=/Library/Developer/CommandLineTools
```

To keep your own connections out of the way while you work, use another settings folder:

```bash
VEIN_HOME=/tmp/vein-dev build/Vein.app/Contents/MacOS/vein
```

## Test

```bash
blood test src/*_tests.blood
```

SQLite tests always run. The MySQL, MariaDB and PostgreSQL tests need a server, and **pass without checking anything** unless you point them at one. Use a throwaway database, because they create and drop tables named `vein_*`, and a PostgreSQL schema named `vein_x`:

```bash
export VEIN_TEST_MYSQL="host:port:user:password:database"
```

```bash
export VEIN_TEST_PG="host:port:user:password:database"
```

If you don't have a server, Docker can run one:

```bash
docker run --rm -p 127.0.0.1:33971:3306 -e MYSQL_ROOT_PASSWORD=veintest -e MYSQL_DATABASE=vein mysql:8.4
```

The variable for that one is `127.0.0.1:33971:root:veintest:vein`. For PostgreSQL:

```bash
docker run --rm -p 127.0.0.1:33972:5432 -e POSTGRES_PASSWORD=veintest -e POSTGRES_DB=vein postgres:17
```

Its variable is `127.0.0.1:33972:postgres:veintest:vein`.

The tests for encrypted connections and SSH tunnels need more, and are also skipped without it:

| Variable | What it is |
| --- | --- |
| `VEIN_TEST_CA` | The CA file that signed the servers' certificates. They must be valid for the host you use, but not for `0.0.0.0` |
| `VEIN_TEST_MYSQL_TLS`, `VEIN_TEST_PG_TLS` | Servers with TLS on, in the same form as above |
| `VEIN_TEST_SSH` | `host:port:user:keyfile` of an SSH server that allows forwarding |
| `VEIN_TEST_MYSQL_FAR`, `VEIN_TEST_PG_FAR` | Databases that only that SSH server can reach |
| `VEIN_SSH_CONFIG` | An SSH config to use instead of your own, which should set `UserKnownHostsFile` |

Tests run at the same time, so give each variable its own database.

### See a screen without clicking

`--shot` puts the app in a scripted state, and `--headless-render` saves it as an image without opening a window:

```bash
VEIN_HOME=/tmp/vein-dev build/Vein.app/Contents/MacOS/vein --shot table --headless-render out.png --frames 3
```

It uses the first saved connection in that settings folder, and most states expect tables named `orders` and `customers`. The states are listed in [`src/shots.blood`](src/shots.blood).

A shot really runs its queries. Point `VEIN_HOME` at sample data, never at your own settings.

## How the code fits together

Every click, key press and database reply becomes a message. `update` changes the state and returns the side effects it wants, the main loop carries those out, and the views draw the new state. Since `update` does no I/O, tests can drive the whole app without a window.

| Files in `src/` | What they do |
| --- | --- |
| `main` | The window, the worker threads and every side effect |
| `state`, `update` | Everything the window shows, and how each message changes it |
| `view`, `view_tabs`, `view_grid`, `view_editor`, `view_over`, `view_import` | Drawing. `view_over` has menus, dialogs and the ⌘K palette |
| `theme` | Colors and shared building blocks |
| `grid`, `browse` | Rows and staged edits, and the SQL for filters, sorting and pages |
| `edit`, `sqltext`, `complete` | The editor's text, SQL parsing and formatting, autocomplete |
| `alter` | The SQL that changes a table's columns and indexes |
| `worker`, `session` | One thread per connection, and one interface over all the databases |
| `link`, `tunnel` | TLS for MySQL, and SSH tunnels |
| `sqlite`, `mysql` | Database drivers. PostgreSQL uses Blood's `pg` package from `session` |
| `store` | The settings file and the Keychain |
| `export` | CSV, JSON, SQL and Markdown |
| `import`, `load` | Reading CSV files and SQL scripts, and running them |
| `mcp`, `mcp_server` | MCP messages, and the server behind `vein mcp` |

[`native/right_click_mac.m`](native/right_click_mac.m) passes right clicks on to the app, which Blood's window doesn't do yet.

## Open a pull request

- Keep it to one change, and say why it's needed.
- Run the tests, and add one for what you changed. If you touched a driver, say which server you tested against.
- Include a screenshot if it changes how something looks.
- Update the docs if they no longer match.
- Start the title with `feat:`, `fix:`, `docs:` or `chore:`.

Two rules matter more than the rest: **the MCP server stays read-only**, and **edits made in the grid stay staged until the user commits them**.

## Make a release

For maintainers:

1. Change the version in `package.blood`, `scripts/build.sh` (and raise `CFBundleVersion` there) and `src/mcp.blood`. Merge that as `chore: Release X.Y.Z`.
2. Run `scripts/build.sh`, then zip the app:

   ```bash
   ditto -c -k --keepParent build/Vein.app Vein-X.Y.Z-macos-arm64.zip
   ```

3. Create a GitHub release tagged `vX.Y.Z` with the zip attached. Say what's new, how to install it and which limits are known.
4. In [homebrew-tap](https://github.com/whatthehanan/homebrew-tap), change `version` and `sha256` in `Casks/vein.rb`. `shasum -a 256` on the zip gives the checksum. Until then, Homebrew keeps installing the old version.
