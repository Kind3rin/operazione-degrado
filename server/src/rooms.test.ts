import { describe, expect, it } from "vitest";
import type { WebSocket } from "ws";
import { MAX_PENDING_INPUTS, RoomManager } from "./rooms.js";

const idle = {
  left: false,
  right: false,
  jump: false,
  shoot: false,
  special: false,
  aimX: 1,
  aimY: 0
};

describe("input queue", () => {
  it("acknowledges commands only when the simulation consumes them", () => {
    const manager = new RoomManager();
    const { room, peer } = manager.create(fakeSocket(), "Host");
    manager.input(room, peer.id, { ...idle, seq: 1, right: true });
    manager.input(room, peer.id, { ...idle, seq: 2, left: true });

    manager.step();
    expect(peer.player.lastSeq).toBe(1);
    manager.step();
    expect(peer.player.lastSeq).toBe(2);
    manager.step();
    expect(peer.player.lastSeq).toBe(2);
  });

  it("rejects old input and bounds the pending queue", () => {
    const manager = new RoomManager();
    const { room, peer } = manager.create(fakeSocket(), "Host");

    expect(manager.input(room, peer.id, { ...idle, seq: 2 })).toBe(true);
    expect(manager.input(room, peer.id, { ...idle, seq: 1 })).toBe(false);
    for (let seq = 3; seq <= 30; seq += 1) {
      manager.input(room, peer.id, { ...idle, seq });
    }

    expect(peer.pendingInputs).toHaveLength(MAX_PENDING_INPUTS);
    expect(peer.pendingInputs.at(-1)?.seq).toBe(30);
  });
});

function fakeSocket(): WebSocket {
  return {
    OPEN: 1,
    readyState: 1,
    send: () => undefined,
    close: () => undefined
  } as unknown as WebSocket;
}
