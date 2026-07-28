import cors from "@fastify/cors";
import websocket from "@fastify/websocket";
import Fastify from "fastify";
import type { WebSocket } from "ws";
import { TICK_RATE, SNAPSHOT_RATE } from "./game.js";
import { parseMessage, PROTOCOL_VERSION } from "./protocol.js";
import { RoomManager, send, type Room } from "./rooms.js";

export function buildApp() {
  const app = Fastify({ logger: process.env.NODE_ENV !== "test" });
  const manager = new RoomManager();
  let tickTimer: NodeJS.Timeout | undefined;
  let snapshotTimer: NodeJS.Timeout | undefined;
  let cleanupTimer: NodeJS.Timeout | undefined;

  app.register(cors, { origin: true });
  app.register(websocket);
  app.get("/health", async () => ({ status: "ok", rooms: manager.rooms.size }));
  app.register(async (scoped) => {
    scoped.get("/ws", { websocket: true }, (socket) => {
      let room: Room | null = null;
      let peerId: string | null = null;

      socket.on("message", (buffer) => {
        const msg = parseMessage(buffer.toString());
        if (!msg) return send(socket, { v: PROTOCOL_VERSION, type: "error", code: "INVALID_MESSAGE" });

        if (msg.type === "ping") return send(socket, { v: PROTOCOL_VERSION, type: "pong", at: msg.at });
        if (msg.type === "create_room" && !room) {
          const result = manager.create(socket as WebSocket, msg.name, msg.characterId);
          room = result.room;
          peerId = result.peer.id;
          return send(socket, { v: PROTOCOL_VERSION, type: "room_created", code: room.code, playerId: peerId });
        }
        if (msg.type === "join_room" && !room) {
          const result = manager.join(msg.code, socket as WebSocket, msg.name, msg.characterId);
          if (!result) return send(socket, { v: PROTOCOL_VERSION, type: "error", code: "ROOM_UNAVAILABLE" });
          room = result.room;
          peerId = result.peer.id;
          broadcast(room, { v: PROTOCOL_VERSION, type: "event", event: "player_joined", playerId: peerId });
          return send(socket, { v: PROTOCOL_VERSION, type: "room_joined", code: room.code, playerId: peerId });
        }
        if (msg.type === "input" && room && peerId) manager.input(room, peerId, msg);
      });

      socket.on("close", () => {
        if (room && peerId) manager.remove(room, peerId);
      });
    });
  });

  app.addHook("onReady", async () => {
    tickTimer = setInterval(() => manager.step(), 1000 / TICK_RATE);
    snapshotTimer = setInterval(() => {
      for (const room of manager.rooms.values()) broadcast(room, manager.snapshot(room));
    }, 1000 / SNAPSHOT_RATE);
    cleanupTimer = setInterval(() => manager.cleanup(), 60_000);
  });
  app.addHook("onClose", async () => {
    if (tickTimer) clearInterval(tickTimer);
    if (snapshotTimer) clearInterval(snapshotTimer);
    if (cleanupTimer) clearInterval(cleanupTimer);
  });

  return app;
}

function broadcast(room: Room, payload: object): void {
  for (const peer of room.peers.values()) send(peer.socket, payload);
}
