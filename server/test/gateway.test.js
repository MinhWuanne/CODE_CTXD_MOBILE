import test from "node:test";
import assert from "node:assert/strict";
import { createGatewayServer } from "../src/gateway.js";

const config = {
  game: {
    port: 9000,
    advertiseHost: "127.0.0.1",
    serverId: 7,
    serverName: "Test Server",
    serverState: 2,
    isNew: true,
    realmId: 3,
    realmName: "Test Realm"
  },
  announcement: { title: "Test", text: "Local only" }
};

async function withServer(run) {
  const server = createGatewayServer(config);
  await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve));
  const address = server.address();
  try {
    await run("http://127.0.0.1:" + address.port);
  } finally {
    await new Promise((resolve, reject) => server.close((error) => error ? reject(error) : resolve()));
  }
}

async function post(baseUrl, command, fields = {}) {
  const body = new URLSearchParams({ command, ...fields });
  const response = await fetch(baseUrl + "/root/gateway.action", {
    method: "POST",
    headers: { "content-type": "application/x-www-form-urlencoded" },
    body
  });
  assert.equal(response.status, 200);
  return response.json();
}

test("getLastLoginInfo returns the selected server record", async () => {
  await withServer(async (baseUrl) => {
    const result = await post(baseUrl, "getLastLoginInfo");
    assert.equal(result.state, 1);
    assert.equal(result.data.serverId, 7);
    assert.equal(result.data.serverTcpPort, 9000);
    assert.equal(result.data.serverHost, "127.0.0.1");
  });
});

test("getGameServerList returns realmId, realmName and serverList", async () => {
  await withServer(async (baseUrl) => {
    const result = await post(baseUrl, "getGameServerList");
    assert.equal(result.state, 1);
    assert.equal(result.data[0].realmId, 3);
    assert.equal(result.data[0].serverList[0].serverName, "Test Server");
  });
});

test("getRecommendInfo returns recentList and recommandList", async () => {
  await withServer(async (baseUrl) => {
    const result = await post(baseUrl, "getRecommendInfo");
    assert.deepEqual(result.data.recentList, []);
    assert.equal(result.data.recommandList[0].serverId, 7);
  });
});

test("unknown commands fail with a structured error envelope", async () => {
  await withServer(async (baseUrl) => {
    const result = await post(baseUrl, "not-a-real-command");
    assert.equal(result.state, 0);
    assert.match(result.data.msg, /not implemented/);
  });
});
