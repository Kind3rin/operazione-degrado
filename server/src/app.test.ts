import { afterEach, describe, expect, it } from "vitest";
import WebSocket from "ws";
import { buildApp } from "./app.js";

const apps: ReturnType<typeof buildApp>[] = [];
afterEach(async () => Promise.all(apps.splice(0).map((app) => app.close())));

describe("http", () => {
  it("reports health", async () => {
    const app = buildApp();
    apps.push(app);
    const response = await app.inject({ method: "GET", url: "/health" });
    expect(response.statusCode).toBe(200);
    expect(response.json()).toEqual({ status: "ok", rooms: 0 });
  });

  it("creates a room, joins a second player and broadcasts snapshots", async () => {
    const app = buildApp();
    apps.push(app);
    await app.listen({ host: "127.0.0.1", port: 0 });
    const address = app.server.address();
    if (!address || typeof address === "string") throw new Error("Missing test port");
    const host = new WebSocket(`ws://127.0.0.1:${address.port}/ws`);
    const guest = new WebSocket(`ws://127.0.0.1:${address.port}/ws`);
    await Promise.all([opened(host), opened(guest)]);

    host.send(JSON.stringify({ v: 3, type: "create_room", name: "Host", characterId: "nico" }));
    const created = await nextType(host, "room_created");
    guest.send(JSON.stringify({ v: 3, type: "join_room", code: created.code, name: "Guest", characterId: "hackerino" }));
    const joined = await nextType(guest, "room_joined");
    expect(joined.code).toBe(created.code);

    host.send(JSON.stringify({
      v: 3, type: "input", seq: 1, left: false, right: true,
      jump: false, shoot: true, aimX: 1, aimY: 0
    }));
    const snapshot = await nextType(host, "snapshot");
    expect(snapshot.v).toBe(3);
    expect(snapshot.players).toHaveLength(2);
    expect(snapshot.players.map((player: any) => player.characterId).sort()).toEqual(["hackerino", "nico"]);
    expect(snapshot.enemies).toHaveLength(6);
    expect(snapshot.props).toHaveLength(3);
    expect(snapshot.enemies[0]).toHaveProperty("pendingAttack");
    host.close();
    guest.close();
  });
});

function opened(socket: WebSocket): Promise<void> {
  return new Promise((resolve, reject) => {
    socket.once("open", () => resolve());
    socket.once("error", reject);
  });
}

function nextType(socket: WebSocket, type: string): Promise<Record<string, any>> {
  return new Promise((resolve, reject) => {
    const timeout = setTimeout(() => reject(new Error(`Timed out waiting for ${type}`)), 2000);
    const handler = (raw: WebSocket.RawData) => {
      const message = JSON.parse(raw.toString());
      if (message.type !== type) return;
      clearTimeout(timeout);
      socket.off("message", handler);
      resolve(message);
    };
    socket.on("message", handler);
  });
}
