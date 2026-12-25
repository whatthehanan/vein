# Security

## Report a vulnerability

Please don't open a public issue. Use [Report a vulnerability](https://github.com/whatthehanan/vein/security/advisories/new) on GitHub, which only the maintainer can see. Include the version, the steps to reproduce it, and what an attacker could do. Leave out real passwords and data.

Fixes go into the next release. Older versions aren't patched.

## What to expect from Vein

- **Passwords** are stored in the macOS Keychain, not in Vein's settings file.
- **The settings file is plain text.** It holds your connections, saved queries and last 500 queries, including any secret typed into one.
- **Connections are not encrypted by default.** Without Require TLS or an SSH tunnel, anyone on the network path can read or change the traffic.
- **Require TLS** always checks the server's certificate and host name, and never falls back to an unencrypted connection. The TLS code comes from Blood and has not been audited.
- **An SSH tunnel** runs the Mac's `/usr/bin/ssh`, which refuses a server it doesn't know. It encrypts the way to the SSH server, not from there to the database. The tunnel ends in a socket under `/tmp` that only your user can open, and closes with the connection.
- **The app isn't notarized** or signed with a developer certificate.

## The MCP server

An AI client can read every connection saved in Vein, but isn't meant to be able to write. A way around that is a vulnerability, and so is a way to get a password out of it.

These are known limits:

- A database function can have effects that a read-only transaction doesn't stop. Connect with a database user that has few rights.
- Text in a database can try to give instructions to the AI client that reads it.
- Query results go to the AI client, and from there to whoever runs its model.

[Using Vein from an AI client](docs/mcp.md#what-a-client-can-and-cant-do) has the details.
