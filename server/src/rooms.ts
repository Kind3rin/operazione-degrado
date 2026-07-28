import { randomBytes, randomUUID } from "node:crypto";
import type { WebSocket } from "ws";
import { MAX_INPUTS_PER_SECOND, PROTOCOL_VERSION, type CharacterId, type InputState } from "./protocol.js";
import { newArena, newPlayer, stepArena, type ArenaState, type PlayerState } from "./game.js";

const ROOM_TTL_MS = 30 * 60_000;
const ALPHABET = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
export const MAX_PENDING_INPUTS = 12;

type Peer = {
  id: string;
  socket: WebSocket;
  player: PlayerState;
  lastInput: InputState;
  pendingInputs: InputState[];
  lastReceivedSeq: number;
  inputWindowAt: number;
  inputCount: number;
};

export type Room = {
  code: string;
  hostId: string;
  createdAt: number;
  updatedAt: number;
  peers: Map<string, Peer>;
  arena: ArenaState;
};

export class RoomManager {
  readonly rooms = new Map<string, Room>();

  create(socket: WebSocket, name?: string, characterId: CharacterId = "gina"): { room: Room; peer: Peer } {
    let code = roomCode();
    while (this.rooms.has(code)) code = roomCode();
    const peer = makePeer(socket, 0, name, characterId);
    const room: Room = {
      code,
      hostId: peer.id,
      createdAt: Date.now(),
      updatedAt: Date.now(),
      peers: new Map([[peer.id, peer]])
      ,arena: newArena()
    };
    this.rooms.set(code, room);
    return { room, peer };
  }

  join(code: string, socket: WebSocket, name?: string, characterId: CharacterId = "gina"): { room: Room; peer: Peer } | null {
    const room = this.rooms.get(code);
    if (!room || room.peers.size >= 2) return null;
    const peer = makePeer(socket, room.peers.size, name, characterId);
    room.peers.set(peer.id, peer);
    room.updatedAt = Date.now();
    return { room, peer };
  }

  input(room: Room, peerId: string, input: InputState): boolean {
    const peer = room.peers.get(peerId);
    if (!peer) return false;
    const now = Date.now();
    if (now - peer.inputWindowAt >= 1000) {
      peer.inputWindowAt = now;
      peer.inputCount = 0;
    }
    peer.inputCount += 1;
    if (peer.inputCount > MAX_INPUTS_PER_SECOND || input.seq <= peer.lastReceivedSeq) return false;
    peer.lastReceivedSeq = input.seq;
    if (peer.pendingInputs.length >= MAX_PENDING_INPUTS) {
      peer.pendingInputs[peer.pendingInputs.length - 1] = input;
    } else {
      peer.pendingInputs.push(input);
    }
    room.updatedAt = now;
    return true;
  }

  step(): void {
    for (const room of this.rooms.values()) {
      stepArena(
        room.arena,
        [...room.peers.values()].map((peer) => peer.player),
        new Map([...room.peers.values()].map((peer) => [peer.id, consumeInput(peer)]))
      );
    }
  }

  snapshot(room: Room): object {
    return {
      v: PROTOCOL_VERSION,
      type: "snapshot",
      serverTime: Date.now(),
      players: [...room.peers.values()].map(({ player }) => player),
      enemies: room.arena.enemies,
      bullets: room.arena.bullets,
      props: room.arena.props,
      meme: room.arena.meme
    };
  }

  remove(room: Room, peerId: string): void {
    room.peers.delete(peerId);
    if (peerId === room.hostId || room.peers.size === 0) {
      for (const peer of room.peers.values()) {
        send(peer.socket, { v: PROTOCOL_VERSION, type: "event", event: "host_left" });
        peer.socket.close(4001, "Host disconnected");
      }
      this.rooms.delete(room.code);
    }
  }

  cleanup(now = Date.now()): void {
    for (const room of this.rooms.values()) {
      if (now - room.updatedAt > ROOM_TTL_MS) {
        for (const peer of room.peers.values()) peer.socket.close(4002, "Room expired");
        this.rooms.delete(room.code);
      }
    }
  }
}

export function send(socket: WebSocket, payload: object): void {
  if (socket.readyState === socket.OPEN) socket.send(JSON.stringify(payload));
}

function makePeer(socket: WebSocket, index: number, name?: string, characterId: CharacterId = "gina"): Peer {
  const id = randomUUID();
  return {
    id,
    socket,
    player: newPlayer(id, index, name, characterId),
    lastInput: { seq: 0, left: false, right: false, jump: false, shoot: false, special: false, aimX: 1, aimY: 0 },
    pendingInputs: [],
    lastReceivedSeq: 0,
    inputWindowAt: Date.now(),
    inputCount: 0
  };
}

function consumeInput(peer: Peer): InputState {
  const next = peer.pendingInputs.shift();
  if (next) {
    peer.lastInput = { ...next, jump: false, special: false };
    return next;
  }
  return { ...peer.lastInput, seq: peer.player.lastSeq, jump: false, special: false };
}

function roomCode(): string {
  const bytes = randomBytes(5);
  return [...bytes].map((byte) => ALPHABET[byte % ALPHABET.length]).join("");
}
