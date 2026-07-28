import { describe, expect, it } from "vitest";
import { newPlayer, stepPlayer } from "./game.js";
import { MAX_MESSAGE_BYTES, parseMessage } from "./protocol.js";

describe("protocol", () => {
  it("normalizes a valid input", () => {
    expect(parseMessage(JSON.stringify({
      v: 1, type: "input", seq: 2, left: false, right: true,
      jump: false, shoot: true, aimX: 9, aimY: -9
    }))).toMatchObject({ seq: 2, aimX: 1, aimY: -1 });
  });

  it("rejects malformed and oversized messages", () => {
    expect(parseMessage("{")).toBeNull();
    expect(parseMessage("x".repeat(MAX_MESSAGE_BYTES + 1))).toBeNull();
  });

  it("rejects non-finite numbers", () => {
    expect(parseMessage('{"v":1,"type":"input","seq":1,"left":false,"right":true,"jump":false,"shoot":false,"aimX":null,"aimY":0}')).toBeNull();
  });
});

describe("authoritative movement", () => {
  it("moves and clamps the player inside the arena", () => {
    const player = newPlayer("p1", 0);
    for (let i = 0; i < 400; i++) {
      stepPlayer(player, { seq: i, left: false, right: true, jump: false, shoot: false, aimX: 1, aimY: 0 });
    }
    expect(player.x).toBe(942);
  });
});

