import { describe, expect, it } from "vitest";
import { newArena, newPlayer, stepArena } from "./game.js";

const idleInput = {
  seq: 1,
  left: false,
  right: false,
  jump: false,
  shoot: false,
  special: false,
  aimX: 1,
  aimY: 0
};

describe("authoritative enemy specials", () => {
  it("executes four distinct player specials", () => {
    const specialInput = { ...idleInput, special: true };

    const ginaArena = newArena();
    const gina = newPlayer("gina", 0, undefined, "gina");
    stepArena(ginaArena, [gina], new Map([[gina.id, specialInput]]));
    expect(ginaArena.bullets.some((bullet) => bullet.kind === "gina_special")).toBe(true);

    const nicoArena = newArena();
    const nico = newPlayer("nico", 0, undefined, "nico");
    stepArena(nicoArena, [nico], new Map([[nico.id, specialInput]]));
    expect(nico.specialTimer).toBeGreaterThan(3.9);

    const hackerArena = newArena();
    const hackerino = newPlayer("hackerino", 0, undefined, "hackerino");
    const firstEnemyHp = hackerArena.enemies[0].hp;
    stepArena(hackerArena, [hackerino], new Map([[hackerino.id, specialInput]]));
    expect(hackerArena.enemies[0].hp).toBeLessThan(firstEnemyHp);

    const andonioArena = newArena();
    const andonio = newPlayer("andonio", 0, undefined, "andonio");
    andonio.hp = 60;
    stepArena(andonioArena, [andonio], new Map([[andonio.id, specialInput]]));
    expect(andonio.hp).toBe(92);
  });

  it("telegraphs and fires the Bilancia stamp", () => {
    const arena = newArena();
    const player = newPlayer("player", 0);
    player.x = 650;
    const inputs = new Map([[player.id, idleInput]]);
    let sawTelegraph = false;
    let sawStamp = false;

    for (let tick = 0; tick < 180; tick += 1) {
      stepArena(arena, [player], inputs);
      const bilancia = arena.enemies.find((enemy) => enemy.id === "bilancia");
      sawTelegraph ||= bilancia?.pendingAttack === "stamp";
      sawStamp ||= arena.bullets.some((bullet) => bullet.kind === "stamp");
    }

    expect(sawTelegraph).toBe(true);
    expect(sawStamp).toBe(true);
  });

  it("switches the Grossista to crate attacks below half health", () => {
    const arena = newArena();
    const player = newPlayer("player", 0);
    player.x = 820;
    const grossista = arena.enemies.find((enemy) => enemy.id === "grossista");
    if (!grossista) throw new Error("Grossista missing");
    arena.enemies = [grossista];
    grossista.hp = 80;
    grossista.phase2Cycle = 2;
    grossista.specialCooldown = 0;
    const inputs = new Map([[player.id, idleInput]]);
    let sawCrate = false;

    for (let tick = 0; tick < 90; tick += 1) {
      stepArena(arena, [player], inputs);
      sawCrate ||= arena.bullets.some((bullet) => bullet.kind === "crate");
    }

    expect(grossista.phase).toBe(2);
    expect(sawCrate).toBe(true);
  });

  it("telegraphs the Ape corazzata first in phase two", () => {
    const arena = newArena();
    const player = newPlayer("player", 0);
    player.x = 820;
    const grossista = arena.enemies.find((enemy) => enemy.id === "grossista");
    if (!grossista) throw new Error("Grossista missing");
    grossista.hp = 80;
    grossista.specialCooldown = 0;

    stepArena(arena, [player], new Map([[player.id, idleInput]]));

    expect(grossista.phase).toBe(2);
    expect(grossista.pendingAttack).toBe("ape_charge");
    expect(grossista.telegraph).toBeCloseTo(1.05);
  });

  it("hits a grounded player once during the Ape charge", () => {
    const arena = newArena();
    const player = newPlayer("player", 0);
    player.x = 800;
    const grossista = arena.enemies.find((enemy) => enemy.id === "grossista");
    if (!grossista) throw new Error("Grossista missing");
    arena.enemies = [grossista];
    grossista.hp = 80;
    grossista.pendingAttack = "ape_charge";
    grossista.telegraph = 0;

    const inputs = new Map([[player.id, idleInput]]);
    for (let tick = 0; tick < 40; tick += 1) stepArena(arena, [player], inputs);

    expect(player.hp).toBe(76);
  });

  it("lets an airborne player avoid the Ape and destroys crossed cover", () => {
    const arena = newArena();
    const player = newPlayer("player", 0);
    player.x = 800;
    player.y = 180;
    player.vy = -225;
    const grossista = arena.enemies.find((enemy) => enemy.id === "grossista");
    if (!grossista) throw new Error("Grossista missing");
    grossista.x = 740;
    grossista.hp = 80;
    grossista.chargeTime = 0.85;
    grossista.chargeDirection = 1;

    const inputs = new Map([[player.id, idleInput]]);
    for (let tick = 0; tick < 20; tick += 1) stepArena(arena, [player], inputs);

    expect(player.hp).toBe(100);
    expect(arena.props.some((propState) => propState.id === "crate-c")).toBe(false);
    expect(grossista.x).toBeLessThanOrEqual(918);
  });

  it("cycles Ape, scanner and crate in phase two", () => {
    const arena = newArena();
    const player = newPlayer("player", 0);
    player.x = 820;
    const grossista = arena.enemies.find((enemy) => enemy.id === "grossista");
    if (!grossista) throw new Error("Grossista missing");
    grossista.hp = 80;
    const inputs = new Map([[player.id, idleInput]]);
    const expected = ["ape_charge", "scanner", "crate"];

    for (let cycle = 0; cycle < expected.length; cycle += 1) {
      grossista.phase2Cycle = cycle;
      grossista.pendingAttack = "none";
      grossista.specialCooldown = 0;
      stepArena(arena, [player], inputs);
      expect(grossista.pendingAttack).toBe(expected[cycle]);
    }
  });

  it("lets projectiles destroy market cover", () => {
    const arena = newArena();
    const player = newPlayer("player", 0);
    player.x = 300;
    const inputs = new Map([[player.id, { ...idleInput, shoot: true }]]);

    for (let tick = 0; tick < 45; tick += 1) {
      inputs.set(player.id, { ...idleInput, seq: tick + 1, shoot: true });
      stepArena(arena, [player], inputs);
    }

    expect(arena.props.some((propState) => propState.id === "crate-a")).toBe(false);
  });

  it("uses authoritative dimensions and health for the market stall", () => {
    const arena = newArena();
    const stall = arena.props.find((propState) => propState.id === "stall-a");

    expect(stall).toMatchObject({
      kind: "market_stall",
      width: 72,
      height: 52,
      hp: 40,
      maxHp: 40
    });

    const player = newPlayer("player", 0);
    player.x = 500;
    const inputs = new Map([[player.id, idleInput]]);
    for (let tick = 0; tick < 120; tick += 1) {
      inputs.set(player.id, { ...idleInput, seq: tick + 1, shoot: true });
      stepArena(arena, [player], inputs);
    }

    expect(arena.props.some((propState) => propState.id === "stall-a")).toBe(false);
  });
});
