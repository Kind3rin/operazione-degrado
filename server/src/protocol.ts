export const PROTOCOL_VERSION = 1;
export const MAX_MESSAGE_BYTES = 1024;
export const MAX_INPUTS_PER_SECOND = 60;

export type InputState = {
  seq: number;
  left: boolean;
  right: boolean;
  jump: boolean;
  shoot: boolean;
  aimX: number;
  aimY: number;
};

export type ClientMessage =
  | { v: 1; type: "create_room"; name?: string }
  | { v: 1; type: "join_room"; code: string; name?: string }
  | ({ v: 1; type: "input" } & InputState)
  | { v: 1; type: "ping"; at: number };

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
    return { v: 1, type: "create_room", name: cleanName(msg.name) };
  }
  if (msg.type === "join_room" && typeof msg.code === "string") {
    return {
      v: 1,
      type: "join_room",
      code: msg.code.trim().toUpperCase().slice(0, 6),
      name: cleanName(msg.name)
    };
  }
  if (msg.type === "ping" && typeof msg.at === "number") {
    return { v: 1, type: "ping", at: msg.at };
  }
  if (msg.type === "input") {
    const seq = finiteNumber(msg.seq);
    const aimX = finiteNumber(msg.aimX);
    const aimY = finiteNumber(msg.aimY);
    if (seq === null || aimX === null || aimY === null) return null;
    return {
      v: 1,
      type: "input",
      seq: Math.max(0, Math.floor(seq)),
      left: msg.left === true,
      right: msg.right === true,
      jump: msg.jump === true,
      shoot: msg.shoot === true,
      aimX: Math.max(-1, Math.min(1, aimX)),
      aimY: Math.max(-1, Math.min(1, aimY))
    };
  }
  return null;
}

function finiteNumber(value: unknown): number | null {
  return typeof value === "number" && Number.isFinite(value) ? value : null;
}

function cleanName(value: unknown): string | undefined {
  if (typeof value !== "string") return undefined;
  const cleaned = value.replace(/[^\p{L}\p{N} _-]/gu, "").trim().slice(0, 16);
  return cleaned || undefined;
}

