# CTXD Mobile - Windows Server Prototype

This directory is the starting point for a compatible, independently implemented server. It is deliberately separate from the extracted client assets.

## Current scope

- [x] Record the HTTP gateway endpoint and form encoding used by the client.
- [x] Record the observed login and role command sequence.
- [x] Separate confirmed Lua-level behavior from unknown native TCP framing.
- [ ] Implement HTTP gateway responses after the exact response/event contract is confirmed.
- [ ] Reverse engineer the TCP frame header, sequence handling, and message types from the native networking library.
- [ ] Implement a TCP server and validate it against the actual APK.
- [ ] Add persistence for accounts, roles, and world state.

## Important limitation

The client Lua layer proves that TCP message bodies are JSON strings and exposes command, sequence, and size through native message objects. It does **not** reveal the complete TCP wire frame. The framing and connection behavior are implemented behind `wolf.NetLua`, so a compatible TCP listener must not be guessed from the Lua calls alone.

The HTTP gateway uses `POST /root/gateway.action` with form fields beginning with `command=<command>` followed by URL-encoded request fields. The exact HTTP response wrapper still needs confirmation from the native HTTP callback contract and runtime behavior.

## Windows prerequisites

- Node.js 22 or newer (for the planned HTTP gateway)
- Python 3.11 or newer (optional, for protocol inspection utilities)
- Git

Docker is not required for the first local prototype.

## Source of truth

All protocol notes must be backed by the extracted client source in `extracted/localized` and compared with the original build where a matching file is available. Do not treat historical IP addresses in backups as active production endpoints.
