import { describe, expect, it } from "vitest";
import { newPlayer, stepPlayer } from "./game.js";
import { MAX_MESSAGE_BYTES, parseMessage } from "./protocol.js";

describe("protocol", () => {
  it("normalizes a valid input", () => {
    expect(parseMessage(JSON.stringify({
      v: 3, type: "input", seq: 2, left: false, right: true,
      jump: false, shoot: true, aimX: 9, aimY: -9
    }))).toMatchObject({ seq: 2, aimX: 1, aimY: -1 });
  });

  it("rejects malformed and oversized messages", () => {
    expect(parseMessage("{")).toBeNull();
    expect(parseMessage("x".repeat(MAX_MESSAGE_BYTES + 1))).toBeNull();
  });

  it("rejects non-finite numbers", () => {
    expect(parseMessage('{"v":3,"type":"input","seq":1,"left":false,"right":true,"jump":false,"shoot":false,"aimX":null,"aimY":0}')).toBeNull();
  });

  it("rejects old protocol versions and unsafe sequences", () => {
    expect(parseMessage('{"v":1,"type":"input","seq":1,"aimX":1,"aimY":0}')).toBeNull();
    expect(parseMessage('{"v":2,"type":"input","seq":1,"aimX":1,"aimY":0}')).toBeNull();
    expect(parseMessage('{"v":3,"type":"input","seq":1.5,"aimX":1,"aimY":0}')).toBeNull();
    expect(parseMessage(`{"v":3,"type":"input","seq":${Number.MAX_SAFE_INTEGER + 1},"aimX":1,"aimY":0}`)).toBeNull();
  });

  it("keeps a valid character and falls back safely", () => {
    expect(parseMessage('{"v":3,"type":"create_room","characterId":"nico"}')).toMatchObject({
      type: "create_room",
      characterId: "nico"
    });
    expect(parseMessage('{"v":3,"type":"join_room","code":" abc12 ","characterId":"copied"}')).toMatchObject({
      code: "ABC12",
      characterId: "gina"
    });
  });
});

describe("authoritative movement", () => {
  it("moves and clamps the player inside the arena", () => {
    const player = newPlayer("p1", 0);
    for (let i = 0; i < 400; i++) {
      stepPlayer(player, { seq: i, left: false, right: true, jump: false, shoot: false, special: false, aimX: 1, aimY: 0 });
    }
    expect(player.x).toBe(942);
  });

  it("applies distinct roster statistics", () => {
    const nico = newPlayer("nico-player", 0, undefined, "nico");
    const andonio = newPlayer("andonio-player", 1, undefined, "andonio");

    expect(nico).toMatchObject({ characterId: "nico", speed: 142, maxHp: 85 });
    expect(andonio).toMatchObject({ characterId: "andonio", speed: 94, maxHp: 135 });
  });
});
