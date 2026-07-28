import type { CharacterId, InputState } from "./protocol.js";

export const TICK_RATE = 30;
export const SNAPSHOT_RATE = 15;
const DT = 1 / TICK_RATE;
const GROUND_Y = 232;
const GRAVITY = 620;

const CHARACTER_PROFILES: Record<CharacterId, {
  name: string; speed: number; jumpSpeed: number; maxHp: number;
  damage: number; projectileSpeed: number; fireInterval: number; specialCooldown: number;
}> = {
  gina: { name: "Gina Citrina", speed: 105, jumpSpeed: 225, maxHp: 100, damage: 10, projectileSpeed: 260, fireInterval: 0.17, specialCooldown: 5 },
  nico: { name: "Nico Centotrenta", speed: 142, jumpSpeed: 248, maxHp: 85, damage: 7, projectileSpeed: 330, fireInterval: 0.115, specialCooldown: 8 },
  hackerino: { name: "Hackerino", speed: 88, jumpSpeed: 205, maxHp: 120, damage: 14, projectileSpeed: 220, fireInterval: 0.23, specialCooldown: 7 },
  andonio: { name: "Andonio", speed: 94, jumpSpeed: 215, maxHp: 135, damage: 9, projectileSpeed: 235, fireInterval: 0.195, specialCooldown: 7 }
};

export type PlayerState = {
  id: string;
  name: string;
  characterId: CharacterId;
  speed: number;
  jumpSpeed: number;
  maxHp: number;
  x: number;
  y: number;
  vx: number;
  vy: number;
  hp: number;
  meme: number;
  specialCooldown: number;
  specialTimer: number;
  facing: number;
  lastSeq: number;
};

export type EnemyAttack = "none" | "stamp" | "scanner" | "crate" | "ape_charge";
export type BulletKind = CharacterId | "gina_special" | "stamp" | "barcode" | "crate";

export type EnemyState = {
  id: string;
  kind: "normal" | "miniboss" | "boss";
  x: number;
  y: number;
  hp: number;
  maxHp: number;
  speed: number;
  damage: number;
  cooldown: number;
  specialCooldown: number;
  telegraph: number;
  pendingAttack: EnemyAttack;
  phase: number;
  specialCount: number;
  phase2Cycle: number;
  chargeTime: number;
  chargeDirection: number;
  chargeHitIds: string[];
};

export type BulletState = {
  id: number;
  ownerId: string;
  kind: BulletKind;
  x: number;
  y: number;
  vx: number;
  vy: number;
  gravity: number;
  damage: number;
  life: number;
};

export type PropState = {
  id: string;
  kind: "lemon_crate" | "market_stall";
  x: number;
  y: number;
  width: number;
  height: number;
  hp: number;
  maxHp: number;
};

export type ArenaState = {
  enemies: EnemyState[];
  bullets: BulletState[];
  props: PropState[];
  meme: number;
  nextBulletId: number;
  shotCooldowns: Map<string, number>;
};

export function newPlayer(id: string, index: number, name?: string, characterId: CharacterId = "gina"): PlayerState {
  const profile = CHARACTER_PROFILES[characterId];
  return {
    id,
    name: name ?? profile.name,
    characterId,
    speed: profile.speed,
    jumpSpeed: profile.jumpSpeed,
    maxHp: profile.maxHp,
    x: 86 + index * 42,
    y: GROUND_Y,
    vx: 0,
    vy: 0,
    hp: profile.maxHp,
    meme: 0,
    specialCooldown: 0,
    specialTimer: 0,
    facing: 1,
    lastSeq: 0
  };
}

export function stepPlayer(player: PlayerState, input: InputState): void {
  const axis = Number(input.right) - Number(input.left);
  player.vx = axis * player.speed;
  if (axis !== 0) player.facing = Math.sign(axis);
  if (input.jump && player.y >= GROUND_Y) player.vy = -player.jumpSpeed;
  player.vy += GRAVITY * DT;
  player.x = clamp(player.x + player.vx * DT, 18, 942);
  player.y = Math.min(GROUND_Y, player.y + player.vy * DT);
  if (player.y >= GROUND_Y) player.vy = 0;
  player.lastSeq = input.seq;
}

export function newArena(): ArenaState {
  return {
    enemies: [
      enemy("bagarino", "normal", 260, 30, 17, 8),
      enemy("piccione", "normal", 370, 30, 17, 8),
      enemy("moderatore", "normal", 485, 30, 17, 8),
      enemy("influencer", "normal", 590, 30, 17, 8),
      enemy("bilancia", "miniboss", 710, 80, 12, 9),
      enemy("grossista", "boss", 890, 180, 8, 10)
    ],
    bullets: [],
    props: [
      prop("crate-a", "lemon_crate", 335),
      prop("stall-a", "market_stall", 545),
      prop("crate-c", "lemon_crate", 790)
    ],
    meme: 0,
    nextBulletId: 1,
    shotCooldowns: new Map()
  };
}

export function stepArena(
  arena: ArenaState,
  players: PlayerState[],
  inputs: Map<string, InputState>
): void {
  stepPlayers(arena, players, inputs);
  stepBullets(arena, players);
  arena.props = arena.props.filter((propState) => propState.hp > 0);
  removeDefeatedEnemies(arena);
  stepEnemies(arena, players);
}

function stepPlayers(arena: ArenaState, players: PlayerState[], inputs: Map<string, InputState>): void {
  for (const player of players) {
    const input = inputs.get(player.id);
    if (!input) continue;
    stepPlayer(player, input);
    player.specialCooldown = Math.max(0, player.specialCooldown - DT);
    player.specialTimer = Math.max(0, player.specialTimer - DT);
    if (input.special && player.specialCooldown <= 0) activateSpecial(arena, players, player);
    const cooldown = Math.max(0, (arena.shotCooldowns.get(player.id) ?? 0) - DT);
    arena.shotCooldowns.set(player.id, cooldown);
    if (input.shoot && cooldown <= 0) {
      const profile = CHARACTER_PROFILES[player.characterId];
      const length = Math.hypot(input.aimX, input.aimY) || 1;
      const viralMultiplier = arena.meme >= 100 ? 1.35 : 1;
      const overdriveMultiplier = player.characterId === "nico" && player.specialTimer > 0 ? 1.2 : 1;
      arena.bullets.push({
        id: arena.nextBulletId++,
        ownerId: player.id,
        kind: player.characterId,
        x: player.x,
        y: player.y - 17,
        vx: input.aimX / length * profile.projectileSpeed * (arena.meme >= 100 ? 1.15 : 1),
        vy: input.aimY / length * profile.projectileSpeed * (arena.meme >= 100 ? 1.15 : 1),
        gravity: 0,
        damage: profile.damage * viralMultiplier * overdriveMultiplier,
        life: 1.8
      });
      arena.shotCooldowns.set(
        player.id,
        profile.fireInterval * (player.characterId === "nico" && player.specialTimer > 0 ? 0.45 : 1)
      );
    }
  }
}

function activateSpecial(arena: ArenaState, players: PlayerState[], player: PlayerState): void {
  const profile = CHARACTER_PROFILES[player.characterId];
  player.specialCooldown = profile.specialCooldown;
  player.specialTimer = 0.75;
  if (player.characterId === "gina") {
    arena.bullets.push({
      id: arena.nextBulletId++,
      ownerId: player.id,
      kind: "gina_special",
      x: player.x,
      y: player.y - 18,
      vx: player.facing * 210,
      vy: -30,
      gravity: 70,
      damage: arena.meme >= 100 ? 48 : 36,
      life: 2.2
    });
  } else if (player.characterId === "nico") {
    player.specialTimer = 4;
  } else if (player.characterId === "hackerino") {
    for (const target of arena.enemies) {
      if (Math.abs(target.x - player.x) <= 260) target.hp -= 24;
    }
    arena.meme = Math.min(100, arena.meme + 12);
  } else {
    for (const ally of players) {
      if (ally.hp > 0 && Math.abs(ally.x - player.x) <= 240) {
        ally.hp = Math.min(ally.maxHp, ally.hp + 32);
      }
    }
  }
}

function stepBullets(arena: ArenaState, players: PlayerState[]): void {
  for (const bullet of arena.bullets) {
    bullet.vy += bullet.gravity * DT;
    bullet.x += bullet.vx * DT;
    bullet.y += bullet.vy * DT;
    bullet.life -= DT;

    if (bullet.ownerId.startsWith("enemy:")) {
      for (const propState of arena.props) {
        if (hitsProp(bullet, propState)) {
          propState.hp -= bullet.damage;
          bullet.life = 0;
          break;
        }
      }
      if (bullet.life <= 0) continue;
      for (const player of players) {
        if (Math.abs(bullet.x - player.x) <= 12 && bullet.y >= player.y - 38 && bullet.y <= player.y + 4) {
          player.hp = Math.max(0, player.hp - bullet.damage);
          bullet.life = 0;
          break;
        }
      }
      continue;
    }

    for (const propState of arena.props) {
      if (hitsProp(bullet, propState)) {
        propState.hp -= bullet.damage;
        bullet.life = 0;
        break;
      }
    }
    if (bullet.life <= 0) continue;

    for (const target of arena.enemies) {
      const width = target.kind === "boss" ? 58 : target.kind === "miniboss" ? 30 : 18;
      const height = target.kind === "boss" ? 58 : target.kind === "miniboss" ? 36 : 24;
      if (Math.abs(bullet.x - target.x) <= width / 2 && bullet.y >= target.y - height && bullet.y <= target.y) {
        target.hp -= bullet.damage;
        bullet.life = 0;
        arena.meme = Math.min(100, arena.meme + 6);
        break;
      }
    }
  }
  arena.bullets = arena.bullets.filter((bullet) =>
    bullet.life > 0 && bullet.x >= -40 && bullet.x <= 1000 && bullet.y <= GROUND_Y + 30);
}

function hitsProp(bullet: BulletState, propState: PropState): boolean {
  return Math.abs(bullet.x - propState.x) <= propState.width / 2
    && bullet.y >= propState.y - propState.height
    && bullet.y <= propState.y + 2;
}

function removeDefeatedEnemies(arena: ArenaState): void {
  const defeated = arena.enemies.filter((target) => target.hp <= 0);
  arena.meme = Math.min(
    100,
    arena.meme + defeated.reduce((sum, target) => sum + (target.kind === "normal" ? 10 : 25), 0)
  );
  arena.enemies = arena.enemies.filter((target) => target.hp > 0);
}

function stepEnemies(arena: ArenaState, players: PlayerState[]): void {
  for (const target of arena.enemies) {
    target.cooldown = Math.max(0, target.cooldown - DT);
    target.specialCooldown = Math.max(0, target.specialCooldown - DT);
    if (target.kind === "boss") target.phase = target.hp <= target.maxHp / 2 ? 2 : 1;

    const nearest = players.reduce<PlayerState | null>((best, player) =>
      !best || Math.abs(player.x - target.x) < Math.abs(best.x - target.x) ? player : best, null);
    if (!nearest || nearest.hp <= 0) continue;
    const distance = nearest.x - target.x;

    if (target.chargeTime > 0) {
      stepApeCharge(arena, target, players);
      continue;
    }

    if (target.pendingAttack !== "none") {
      target.telegraph = Math.max(0, target.telegraph - DT);
      if (target.telegraph <= 0) executeSpecial(arena, target, nearest);
      continue;
    }

    if (target.kind !== "normal" && target.specialCooldown <= 0 && Math.abs(distance) < 380) {
      target.pendingAttack = chooseSpecial(target);
      target.telegraph = target.pendingAttack === "stamp" ? 0.7
        : target.pendingAttack === "ape_charge" ? 1.05 : 0.85;
      continue;
    }

    if (Math.abs(distance) < 250) target.x += Math.sign(distance) * target.speed * DT;
    if (Math.abs(distance) < 24 && target.cooldown <= 0) {
      nearest.hp = Math.max(0, nearest.hp - target.damage);
      target.cooldown = 0.8;
    }
  }
}

function chooseSpecial(enemyState: EnemyState): EnemyAttack {
  if (enemyState.kind === "miniboss") return "stamp";
  if (enemyState.kind === "boss" && enemyState.phase === 2) {
    const cycle = enemyState.phase2Cycle % 3;
    if (cycle === 0) return "ape_charge";
    if (cycle === 2) return "crate";
  }
  return "scanner";
}

function executeSpecial(arena: ArenaState, source: EnemyState, target: PlayerState): void {
  const direction = Math.sign(target.x - source.x) || -1;
  const kind = source.pendingAttack;
  if (kind === "stamp") {
    spawnEnemyBullet(arena, source, kind, direction * 165, 0, 0, 12, 2.4, source.y - 11);
    source.specialCooldown = 3.6;
  } else if (kind === "scanner") {
    spawnEnemyBullet(arena, source, "barcode", direction * 220, 0, 0, 14, 2.0, source.y - 28);
    source.specialCooldown = source.phase === 2 ? 2.5 : 3.2;
  } else if (kind === "crate") {
    spawnEnemyBullet(arena, source, kind, direction * 115, -170, 390, 18, 2.6, source.y - 58);
    source.specialCooldown = 2.8;
  } else if (kind === "ape_charge") {
    source.chargeTime = 0.85;
    source.chargeDirection = direction;
    source.chargeHitIds = [];
    source.specialCooldown = 999;
  }
  source.pendingAttack = "none";
  source.telegraph = 0;
  source.specialCount += 1;
  if (source.kind === "boss" && source.phase === 2) source.phase2Cycle += 1;
}

function stepApeCharge(arena: ArenaState, source: EnemyState, players: PlayerState[]): void {
  source.chargeTime = Math.max(0, source.chargeTime - DT);
  source.x = clamp(source.x + source.chargeDirection * 360 * DT, 42, 918);

  for (const propState of arena.props) {
    if (Math.abs(propState.x - source.x) <= 42 + propState.width / 2) propState.hp = 0;
  }

  const chargeLeft = source.x - 42;
  const chargeRight = source.x + 42;
  const chargeTop = GROUND_Y - 40;
  const chargeBottom = GROUND_Y;
  for (const player of players) {
    if (source.chargeHitIds.includes(player.id) || player.hp <= 0) continue;
    const overlaps = player.x + 10 >= chargeLeft && player.x - 10 <= chargeRight
      && player.y >= chargeTop && player.y - 42 <= chargeBottom;
    if (!overlaps) continue;
    player.hp = Math.max(0, player.hp - 24);
    player.x = clamp(player.x + source.chargeDirection * 64, 18, 942);
    player.vy = -110;
    source.chargeHitIds.push(player.id);
  }

  if (source.chargeTime <= 0 || source.x <= 42 || source.x >= 918) {
    source.chargeTime = 0;
    source.specialCooldown = 4.2;
    source.cooldown = 0.8;
    source.chargeHitIds = [];
  }
}

function spawnEnemyBullet(
  arena: ArenaState,
  source: EnemyState,
  kind: BulletKind,
  vx: number,
  vy: number,
  gravity: number,
  damage: number,
  life: number,
  y: number
): void {
  arena.bullets.push({
    id: arena.nextBulletId++,
    ownerId: `enemy:${source.id}`,
    kind,
    x: source.x,
    y,
    vx,
    vy,
    gravity,
    damage,
    life
  });
}

function enemy(
  id: string,
  kind: EnemyState["kind"],
  x: number,
  hp: number,
  speed: number,
  damage: number
): EnemyState {
  return {
    id,
    kind,
    x,
    y: GROUND_Y,
    hp,
    maxHp: hp,
    speed,
    damage,
    cooldown: 0,
    specialCooldown: kind === "miniboss" ? 2.2 : kind === "boss" ? 3.2 : 999,
    telegraph: 0,
    pendingAttack: "none",
    phase: 1,
    specialCount: 0,
    phase2Cycle: 0,
    chargeTime: 0,
    chargeDirection: 0,
    chargeHitIds: []
  };
}

function prop(id: string, kind: PropState["kind"], x: number): PropState {
  const marketStall = kind === "market_stall";
  const hp = marketStall ? 40 : 20;
  return {
    id,
    kind,
    x,
    y: GROUND_Y,
    width: marketStall ? 72 : 32,
    height: marketStall ? 52 : 30,
    hp,
    maxHp: hp
  };
}

function clamp(value: number, min: number, max: number): number {
  return Math.max(min, Math.min(max, value));
}
