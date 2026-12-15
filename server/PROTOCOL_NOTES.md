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

The Lua code checks `UserDefine.MsgRecvOK`; the numeric value of that constant has not yet been verified. Do not hardcode a guessed success value.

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
