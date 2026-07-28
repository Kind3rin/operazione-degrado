import type { InputState } from "./protocol.js";

export const TICK_RATE = 30;
export const SNAPSHOT_RATE = 15;
const DT = 1 / TICK_RATE;
const GROUND_Y = 224;
const SPEED = 105;
const JUMP_SPEED = 225;
const GRAVITY = 620;

export type PlayerState = {
  id: string;
  name: string;
  x: number;
  y: number;
  vx: number;
  vy: number;
  hp: number;
  meme: number;
  facing: number;
  lastSeq: number;
};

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
};

export type BulletState = {
  id: number;
  ownerId: string;
  x: number;
  y: number;
  vx: number;
  vy: number;
  life: number;
};

export type ArenaState = {
  enemies: EnemyState[];
  bullets: BulletState[];
  meme: number;
  nextBulletId: number;
  shotCooldowns: Map<string, number>;
};

export function newPlayer(id: string, index: number, name?: string): PlayerState {
  return {
    id,
    name: name ?? `Giocatore ${index + 1}`,
    x: 86 + index * 42,
    y: GROUND_Y,
    vx: 0,
    vy: 0,
    hp: 100,
    meme: 0,
    facing: 1,
    lastSeq: 0
  };
}

export function stepPlayer(player: PlayerState, input: InputState): void {
  const axis = Number(input.right) - Number(input.left);
  player.vx = axis * SPEED;
  if (axis !== 0) player.facing = Math.sign(axis);
  if (input.jump && player.y >= GROUND_Y) player.vy = -JUMP_SPEED;
  player.vy += GRAVITY * DT;
  player.x = clamp(player.x + player.vx * DT, 18, 942);
  player.y = Math.min(GROUND_Y, player.y + player.vy * DT);
  if (player.y >= GROUND_Y) player.vy = 0;
  player.lastSeq = Math.max(player.lastSeq, input.seq);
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
  for (const player of players) {
    const input = inputs.get(player.id);
    if (!input) continue;
    stepPlayer(player, input);
    const cooldown = Math.max(0, (arena.shotCooldowns.get(player.id) ?? 0) - DT);
    arena.shotCooldowns.set(player.id, cooldown);
    if (input.shoot && cooldown <= 0) {
      const length = Math.hypot(input.aimX, input.aimY) || 1;
      arena.bullets.push({
        id: arena.nextBulletId++,
        ownerId: player.id,
        x: player.x,
        y: player.y - 17,
        vx: input.aimX / length * 260,
        vy: input.aimY / length * 260,
        life: 1.8
      });
      arena.shotCooldowns.set(player.id, 0.17);
    }
  }

  for (const bullet of arena.bullets) {
    bullet.x += bullet.vx * DT;
    bullet.y += bullet.vy * DT;
    bullet.life -= DT;
    for (const target of arena.enemies) {
      const width = target.kind === "boss" ? 58 : target.kind === "miniboss" ? 30 : 18;
      const height = target.kind === "boss" ? 58 : target.kind === "miniboss" ? 36 : 24;
      if (Math.abs(bullet.x - target.x) <= width / 2 && bullet.y >= target.y - height && bullet.y <= target.y) {
        target.hp -= 10;
        bullet.life = 0;
        arena.meme = Math.min(100, arena.meme + 6);
        break;
      }
    }
  }
  arena.bullets = arena.bullets.filter((bullet) => bullet.life > 0);
  const defeated = arena.enemies.filter((target) => target.hp <= 0);
  arena.meme = Math.min(100, arena.meme + defeated.reduce((sum, target) => sum + (target.kind === "normal" ? 10 : 25), 0));
  arena.enemies = arena.enemies.filter((target) => target.hp > 0);

  for (const target of arena.enemies) {
    target.cooldown = Math.max(0, target.cooldown - DT);
    const nearest = players.reduce<PlayerState | null>((best, player) =>
      !best || Math.abs(player.x - target.x) < Math.abs(best.x - target.x) ? player : best, null);
    if (!nearest) continue;
    const distance = nearest.x - target.x;
    if (Math.abs(distance) < 250) target.x += Math.sign(distance) * target.speed * DT;
    if (Math.abs(distance) < 24 && target.cooldown <= 0) {
      nearest.hp = Math.max(0, nearest.hp - target.damage);
      target.cooldown = 0.8;
    }
  }
}

function enemy(id: string, kind: EnemyState["kind"], x: number, hp: number, speed: number, damage: number): EnemyState {
  return { id, kind, x, y: GROUND_Y, hp, maxHp: hp, speed, damage, cooldown: 0 };
}

function clamp(value: number, min: number, max: number): number {
  return Math.max(min, Math.min(max, value));
}
