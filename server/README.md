# CTXD Mobile - Windows Server Prototype

This directory contains the first runnable local services for a compatible, independently implemented server. It is deliberately separate from the extracted client assets.

## What is implemented

- HTTP gateway at `POST /root/gateway.action`.
- The five login/server-selection HTTP commands observed in the localized client.
- Configurable single-server response records using the fields read by the client.
- A TCP probe listener that accepts the client's connection and counts incoming bytes.
- Optional TCP hex capture for protocol investigation (disabled by default).
- Node's built-in tests for the HTTP response shapes.

## What is not implemented yet

- The TCP game protocol: the probe does not send replies and cannot log the APK into the game.
- The Android native account web page at `/qqsg`.
- Third-party SDK authentication, payments, push notifications, world state, battle, and persistence.
- Original server business rules or database schema.

The client Lua layer proves that TCP message bodies are JSON strings and exposes command, sequence, and size through native message objects. It does **not** reveal the complete TCP wire frame. The framing and connection behavior are implemented behind `wolf.NetLua`; the probe is intentionally passive until that format is verified.

## Requirements

- Node.js 22 or newer
- Windows PowerShell
- No npm dependencies and no Docker required

## Start on Windows

From PowerShell:

```powershell
cd C:\CTXD_ANALYSIS\server
Copy-Item .\server.config.example.json .\server.config.json
notepad .\server.config.json
npm.cmd test
npm.cmd start
```

Or run `./run-windows.ps1`; it creates the local config on first run.

The HTTP health check is:

```
http://127.0.0.1:4001/health
```

The game gateway is:

```
POST http://127.0.0.1:4001/root/gateway.action
```

## Point the APK to this machine

The current checked-in localized build uses channel `701`, product ID `70`, and a gateway host of `http://160.250.133.81:4001`. The APK will not reach this local gateway until its client configuration is changed and rebuilt/repacked.

For an Android Studio emulator, the host machine is commonly reachable as `10.0.2.2`. For a physical Android device, use the Windows PC's LAN IPv4 address. Set both:

1. `LoginFileServer.host` in the localized `GameConfig.lua` to `http://<PC-or-emulator-host>:4001`.
2. `game.advertiseHost` in `server.config.json` to the address the Android device can use to reach the Windows PC's TCP probe.

Do not use `127.0.0.1` as the advertised game host for an Android device: that address refers to the Android device itself. Allow Node.js through Windows Defender Firewall for the chosen ports.

The sample config defaults to `127.0.0.1`, which is suitable only when the client runs on the same Windows host.

## TCP capture

By default, the TCP probe logs connection events and byte counts only. Login messages can contain credentials or tokens, so use a disposable test account before enabling payload capture:

```powershell
$env:TCP_CAPTURE_HEX = "1"
npm.cmd start
```

Hex output is sensitive. Do not publish captures containing real credentials, tokens, or personal data.

## Current HTTP behavior

The gateway returns the client-observed envelope `{ "state": 1, "data": ... }` for:

- `game@getLoginAnnouncement`
- `getLastLoginInfo`
- `getGameServerList`
- `getRecommendInfo`
- `getServerInfoByServerId`

The server list contains one configurable realm and one configurable game server. This is a development fixture, not a production service directory.

## Source of truth

Protocol notes must be backed by the extracted client source in `extracted/localized` and compared with the original build where a matching file is available. The original Lua files in this repository are not all directly readable as UTF-8, so comparisons must account for that. Do not treat historical IP addresses in backups as active production endpoints.
