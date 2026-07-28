export const PROTOCOL_VERSION = 3;
export const MAX_MESSAGE_BYTES = 1024;
export const MAX_INPUTS_PER_SECOND = 60;

export type InputState = {
  seq: number;
  left: boolean;
  right: boolean;
  jump: boolean;
  shoot: boolean;
  special: boolean;
  aimX: number;
  aimY: number;
};

export type ClientMessage =
  | { v: 3; type: "create_room"; name?: string; characterId: CharacterId }
  | { v: 3; type: "join_room"; code: string; name?: string; characterId: CharacterId }
  | ({ v: 3; type: "input" } & InputState)
  | { v: 3; type: "ping"; at: number };

export type CharacterId = "gina" | "nico" | "hackerino" | "andonio";

export function parseMessage(raw: string): ClientMessage | null {
  if (Buffer.byteLength(raw, "utf8") > MAX_MESSAGE_BYTES) return null;
  let value: unknown;
  try {
    value = JSON.parse(raw);
  } catch {
    return null;
  }
  if (!value || typeof value !== "object") return null;
  const msg = value as Record<string, unknown>;
  if (msg.v !== PROTOCOL_VERSION || typeof msg.type !== "string") return null;

  if (msg.type === "create_room") {
    return { v: PROTOCOL_VERSION, type: "create_room", name: cleanName(msg.name), characterId: cleanCharacterId(msg.characterId) };
  }
  if (msg.type === "join_room" && typeof msg.code === "string") {
    return {
      v: PROTOCOL_VERSION,
      type: "join_room",
      code: msg.code.trim().toUpperCase().slice(0, 6),
      name: cleanName(msg.name),
      characterId: cleanCharacterId(msg.characterId)
    };
  }
  if (msg.type === "ping" && typeof msg.at === "number") {
    return { v: PROTOCOL_VERSION, type: "ping", at: msg.at };
  }
  if (msg.type === "input") {
    const seq = finiteNumber(msg.seq);
    const aimX = finiteNumber(msg.aimX);
    const aimY = finiteNumber(msg.aimY);
    if (seq === null || aimX === null || aimY === null || !Number.isSafeInteger(seq) || seq < 1) return null;
    return {
      v: PROTOCOL_VERSION,
      type: "input",
      seq,
      left: msg.left === true,
      right: msg.right === true,
      jump: msg.jump === true,
      shoot: msg.shoot === true,
      special: msg.special === true,
      aimX: Math.max(-1, Math.min(1, aimX)),
      aimY: Math.max(-1, Math.min(1, aimY))
    };
  }
  return null;
}

function cleanCharacterId(value: unknown): CharacterId {
  return value === "nico" || value === "hackerino" || value === "andonio" ? value : "gina";
}

function finiteNumber(value: unknown): number | null {
  return typeof value === "number" && Number.isFinite(value) ? value : null;
}

function cleanName(value: unknown): string | undefined {
  if (typeof value !== "string") return undefined;
  const cleaned = value.replace(/[^\p{L}\p{N} _-]/gu, "").trim().slice(0, 16);
  return cleaned || undefined;
}
