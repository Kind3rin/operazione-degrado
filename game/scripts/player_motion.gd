class_name PlayerMotion
extends RefCounted

const FLOOR_Y := 232.0
const GRAVITY := 620.0
const SPEED := 105.0
const JUMP_SPEED := 225.0

static func simulate(player_state: Dictionary, input: Dictionary, delta: float) -> Dictionary:
	var player: Dictionary = player_state.duplicate(true)
	var axis := float(input.right) - float(input.left)
	var speed := float(player.get("speed", SPEED))
	var jump_speed := float(player.get("jump_speed", JUMP_SPEED))
	player.vx = axis * speed
	if axis != 0:
		player.facing = sign(axis)
	if input.jump and player.y >= FLOOR_Y:
		player.vy = -jump_speed
	player.vy += GRAVITY * delta
	player.x = clampf(player.x + player.vx * delta, 18.0, 942.0)
	player.y = minf(FLOOR_Y, player.y + player.vy * delta)
	if player.y >= FLOOR_Y:
		player.vy = 0.0
	return player
