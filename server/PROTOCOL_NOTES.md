# Observed Client Protocol

Repository revision at the time of analysis: `main` (source files linked below). These notes describe client-side behavior only; they are not a specification of the original server implementation.

## 1. HTTP gateway

Source: [Network.lua](../extracted/localized/assets/src/wolf/network/Network.lua)

The client constructs the endpoint by appending:

```
/root/gateway.action
```

It sends HTTP POST using `wolf.NetHttp:GetInstance():HttpPost(...)`. The request body is built as:

```
command=<URL-encoded command>&<URL-encoded request fields>
```

Observed HTTP commands in `LoginMgr.lua`:

| Command | Request fields observed | Response fields consumed |
|---|---|---|
| `game@getLoginAnnouncement` | `productId`, `channel`, `userId`, `yx` | `state`, `data.announcement`, `data.title` |
| `getLastLoginInfo` | `productId`, `channel`, `tagId`, `version`, `userId`, `yx` | `state`, `data` |
| `getGameServerList` | `productLineId`, `tagId`, `channel`, `version`, `userId`, `yx` | `state`, `data` |
| `getRecommendInfo` | `productLineId`, `tagId`, `channel`, `version`, `userId`, `yx` | `state`, `data.recentList`, `data.recommandList` |
| `getServerInfoByServerId` | `productId`, `serverId`, `tagId`, `channel`, `version`, `yx` | `state`, `data` |

The Lua code checks `UserDefine.MsgRecvOK`, which is explicitly set to **1** in `san_slgConstants.lua`. The common response envelope therefore needs at least `state` and `data`; error handlers also read `data.msg`.

## 2. TCP message bodies

Source: [Network.lua](../extracted/localized/assets/src/wolf/network/Network.lua)

For the TCP send methods, the Lua layer serializes the payload with `cjson.encode`, then passes the command, JSON byte string, byte length, and optionally a callback/timeout to the native `wolf.NetLua` module.

Observed message types:

| Lua method | Internal type constant |
|---|---:|
| `Send_A` | 0 |
| `Send_A_2` | 1 |
| `Send_B` | 2 |
| `Send_B_2` | 3 |
| `Send_B_3` | 4 |
| `Send_C` | 5 |

These constants are client-side dispatch categories. They do not, by themselves, define the bytes on the network.

The native message object exposes `GetCMD()`, `GetSEQ()`, `GetSize()`, and `GetDataMSG()`. The client decodes `GetDataMSG()` as JSON. This establishes the logical message components, but not their wire order, integer widths, byte order, length prefix, compression, or encryption.

Heartbeat observed: `Network.Send_C("system@heartbeat")`, scheduled every 60 seconds while connected and logged in.

## 3. Login and role flow

Source: [LoginMgr.lua](../extracted/localized/assets/src/app/login/LoginMgr.lua)

For the local username/password flow:

1. Connect to the selected game server using the host and port returned by server selection.
2. Send `user@login` with `userName` and `password`.
3. On success, consume `data.userId`.
4. Send `getRoleList` with `serverId`.
5. If `data.playerList[1]` is absent, send `createRole` with `playerName` and `serverId`.
6. Otherwise send `loginRole` with `playerId`.
7. After role login, send `getRoleInfo` with an empty object.

The third-party SDK flow is separate. Depending on ProductLine flags, the client first sends one of `foreignArea@login`, `efun@login`, `indonesia@login`, `xm@login`, `vietnam@login`, `JP@login`, or `ymn@login`. The Vietnam/Mobo branch sends `vietnam@login` with `thirdparty`, `deviceId`, `channelId`, `clientType`, and `accessToken` (and removes `sid`).

Do not assume the current configured build channel uses the Vietnam/Mobo login branch. The checked-in `constant_config.lua` sets build channel `701`; ProductLine channel mappings include separate Vietnam entries `411/412`.

## 4. What remains unknown

- Exact HTTP callback event structure and response serialization.
- Numeric success/error state constants.
- TCP frame header layout and sequence algorithm.
- Whether native TCP transport applies compression, encryption, checksums, or handshake tokens.
- Full command schemas and server push semantics.
- Original server-side validation, database schema, and game-state logic.

These must be verified before implementing a production-compatible gateway or TCP server.


## 5. Server selection record and status

The selected-server object consumed by the client contains these fields:

- `serverTcpPort`: TCP port used by `Network.Connect`.
- `serverHost`: TCP host/IP used by `Network.Connect`.
- `serverId`: server identifier sent to `getRoleList` and `createRole`.
- `serverName`: display name.
- `serverState`: availability state.
- `isNew`: whether the server is new.

The login UI interprets server states as: `0` hidden/unavailable, `1` busy, `2` smooth, `3` maintenance. Before connecting, it blocks entry when the selected server state is `0` or `3`.

## 6. Channel configuration and local account web flow

The checked-in localized `constant_config.lua` sets `buildChannel = "701"`. `GameConfig.lua` maps 701/702 to product ID 70 and leaves the login gateway at `http://160.250.133.81:4001`. Vietnam channels 411/412 map to product ID 41 and set the gateway host to `192.168.1.111`; `ProductLine.lua` enables `useMobo` for those Vietnam channels. These are distinct configurations.

The Windows/local account path in `LoginView.lua` calls `user@login` (or `user@createUser` for a new account) after the game TCP connection succeeds. The Android SDK path instead calls the channel-specific third-party login command.

The localized Android login view also contains a native account dialog that receives a web base URL ending in `/qqsg`. Its callback expects JSON containing `ok`, `username`, and optionally `password`. When the configured host is empty, localhost, or 127.0.0.1, the current client helper substitutes the production host `160.250.133.81`; a local test build must account for this fallback rather than assuming it will call localhost.

## 7. Vietnam TCP host mapping

The packaged `assets/Data/Config/domain_to_ip.txt` maps the game hostnames `s1-32.vgplay.vn` through `s14-32.vgplay.vn` to fixed IPv4 addresses. `Network.Connect` calls `FixIp` before opening the TCP connection; this function swaps a hostname for its mapped IP (or the reverse) using that file. This mapping is for the game-server TCP hosts, not the HTTP login gateway.
