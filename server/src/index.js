import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { createGatewayServer } from "./gateway.js";
import { createTcpProbe } from "./tcp-probe.js";

const here = path.dirname(fileURLToPath(import.meta.url));
const configPath = process.env.CTXD_CONFIG
  ? path.resolve(process.env.CTXD_CONFIG)
  : path.resolve(here, "../server.config.json");

if (!fs.existsSync(configPath)) {
  console.error("Missing server.config.json.");
  console.error("Copy server.config.example.json to server.config.json and edit game.advertiseHost.");
  process.exit(1);
}

const config = JSON.parse(fs.readFileSync(configPath, "utf8"));
const gateway = createGatewayServer(config);
const tcp = createTcpProbe();

gateway.listen(Number(config.gateway.port), config.gateway.host, () => {
  console.log("[HTTP] listening on " + config.gateway.host + ":" + config.gateway.port + "/root/gateway.action");
});
tcp.listen(Number(config.game.port), config.game.host, () => {
  console.log("[TCP PROBE] listening on " + config.game.host + ":" + config.game.port);
  console.log("[TCP PROBE] no game-protocol replies are implemented yet.");
});
