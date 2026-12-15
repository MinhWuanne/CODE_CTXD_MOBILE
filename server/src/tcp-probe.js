import net from "node:net";

export function createTcpProbe() {
  const captureHex = process.env.TCP_CAPTURE_HEX === "1";

  return net.createServer((socket) => {
    const peer = socket.remoteAddress + ":" + socket.remotePort;
    let totalBytes = 0;
    console.log("[TCP] connected " + peer);

    socket.on("data", (chunk) => {
      totalBytes += chunk.length;
      console.log("[TCP] " + peer + " received " + chunk.length + " bytes (total " + totalBytes + ")");

      // Opt-in only: login packets may contain credentials or session tokens.
      if (captureHex) {
        console.log("[TCP HEX] " + peer + " " + chunk.toString("hex"));
      }
    });

    socket.on("end", () => console.log("[TCP] ended " + peer + "; received " + totalBytes + " bytes"));
    socket.on("error", (error) => console.warn("[TCP] " + peer + ": " + error.message));
    socket.on("close", () => console.log("[TCP] closed " + peer));

    // Intentionally no response: this is a transport probe, not a game server.
  });
}
