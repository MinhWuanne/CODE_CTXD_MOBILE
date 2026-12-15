import http from "node:http";

function sendJson(res, statusCode, payload) {
  const body = JSON.stringify(payload);
  res.writeHead(statusCode, {
    "content-type": "application/json; charset=utf-8",
    "content-length": Buffer.byteLength(body),
    "cache-control": "no-store",
    "access-control-allow-origin": "*"
  });
  res.end(body);
}

function serverRecord(game) {
  return {
    isNew: Boolean(game.isNew),
    serverTcpPort: Number(game.port),
    serverState: Number(game.serverState),
    serverId: Number(game.serverId),
    serverName: String(game.serverName),
    serverHost: String(game.advertiseHost)
  };
}

function success(data) {
  return { state: 1, data };
}

function failure(message) {
  return { state: 0, data: { msg: message, errorCode: "LOCAL_UNSUPPORTED_COMMAND" } };
}

export function createGatewayServer(config) {
  const game = config.game;
  const record = serverRecord(game);
  const realm = {
    realmId: Number(game.realmId),
    realmName: String(game.realmName),
    serverList: [record]
  };

  return http.createServer(async (req, res) => {
    if (req.method === "OPTIONS") {
      res.writeHead(204, {
        "access-control-allow-origin": "*",
        "access-control-allow-methods": "POST, GET, OPTIONS",
        "access-control-allow-headers": "content-type"
      });
      res.end();
      return;
    }

    if (req.method === "GET" && req.url === "/health") {
      sendJson(res, 200, { ok: true, service: "ctxd-gateway", mode: "prototype" });
      return;
    }

    if (req.method !== "POST" || req.url !== "/root/gateway.action") {
      sendJson(res, 404, failure("Unknown gateway route"));
      return;
    }

    let raw = "";
    for await (const chunk of req) {
      raw += chunk.toString("utf8");
      if (raw.length > 1024 * 1024) {
        sendJson(res, 413, failure("Request body too large"));
        return;
      }
    }

    const form = new URLSearchParams(raw);
    const command = form.get("command") || "";
    const params = Object.fromEntries(form.entries());
    delete params.command;

    console.log("[HTTP] " + (command || "(missing command)"), {
      productId: params.productId,
      productLineId: params.productLineId,
      channel: params.channel,
      serverId: params.serverId
    });

    switch (command) {
      case "game@getLoginAnnouncement":
        sendJson(res, 200, success({
          title: String(config.announcement?.title || ""),
          announcement: String(config.announcement?.text || "")
        }));
        return;
      case "getLastLoginInfo":
      case "getServerInfoByServerId":
        sendJson(res, 200, success(record));
        return;
      case "getGameServerList":
        sendJson(res, 200, success([realm]));
        return;
      case "getRecommendInfo":
        sendJson(res, 200, success({
          recentList: [],
          recommandList: [record]
        }));
        return;
      default:
        sendJson(res, 200, failure("Command not implemented by local prototype: " + command));
    }
  });
}
