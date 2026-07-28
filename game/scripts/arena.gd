class_name Arena
extends Node2D

signal run_ended(victory: bool)

const FLOOR_Y := 232.0
const GRAVITY := 620.0
const SPEED := 105.0
const JUMP_SPEED := 225.0
var online := false
var local_player_id := ""
var players: Dictionary = {}
var bullets: Array[Dictionary] = []
var enemies: Array[Dictionary] = []
var particles: Array[Dictionary] = []
var camera_x := 0.0
var meme := 0.0
var last_shot_at := 0
var elapsed := 0.0
var network: NetworkClient
var ended := false

func setup(is_online: bool, player_id: String, client: NetworkClient) -> void:
	online = is_online
	local_player_id = player_id if is_online else "solo"
	network = client
	players[local_player_id] = _new_player(Vector2(74, FLOOR_Y))
	if online:
		network.snapshot_received.connect(_on_snapshot)
	_spawn_wave()
	queue_redraw()

func _process(delta: float) -> void:
	if ended:
		return
	elapsed += delta
	var input := _read_input()
	if online:
		network.send_input(input.left, input.right, input.jump, input.shoot, input.aim)
	else:
		_step_local_player(delta, input)
		_step_bullets(delta)
		_step_enemies(delta)
	_step_particles(delta)
	var local: Dictionary = players.get(local_player_id, {})
	camera_x = lerpf(camera_x, maxf(0.0, float(local.get("x", 74)) - 150.0), delta * 5.0)
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0, 0, 480, 270), Color("#101629"))
	for i in range(12):
		var x := float(i * 90) - fmod(camera_x * 0.25, 90.0)
		draw_rect(Rect2(x, 45 + (i % 3) * 7, 70, 70), Color("#1c2940"))
		draw_rect(Rect2(x + 8, 55, 12, 8), Color("#f5b942"))
	draw_set_transform(Vector2(-camera_x, 0))
	draw_rect(Rect2(0, FLOOR_Y + 12, 960, 40), Color("#273544"))
	draw_rect(Rect2(0, FLOOR_Y + 9, 960, 3), Color("#f2cc59"))
	for x in range(30, 950, 105):
		draw_rect(Rect2(x, FLOOR_Y - 26, 60, 35), Color("#76583b"))
		draw_string(ThemeDB.fallback_font, Vector2(x + 8, FLOOR_Y - 6), "AGRUMI", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("#fff2c2"))
	for enemy in enemies:
		_draw_enemy(enemy)
	for bullet in bullets:
		draw_circle(bullet.pos, 3.0, Color("#f7e65a"))
		draw_line(bullet.pos - bullet.vel.normalized() * 7.0, bullet.pos, Color("#ff8f3d"), 2)
	for id in players:
		_draw_player(players[id], id == local_player_id)
	for particle in particles:
		draw_circle(particle.pos, particle.size, particle.color)
	draw_set_transform(Vector2.ZERO)
	_draw_hud()

func _draw_player(player: Dictionary, local: bool) -> void:
	var pos := Vector2(player.x, player.y)
	var color := Color("#f4b942") if local else Color("#58c7d4")
	draw_rect(Rect2(pos.x - 8, pos.y - 22, 16, 22), color)
	draw_circle(pos + Vector2(0, -26), 7, Color("#f4c9a2"))
	draw_rect(Rect2(pos.x - 10, pos.y - 35, 20, 5), Color("#ffe759"))
	draw_line(pos + Vector2(6 * player.facing, -17), pos + Vector2(18 * player.facing, -17), Color("#b7d24b"), 4)
	draw_string(ThemeDB.fallback_font, pos + Vector2(-18, -40), str(player.name), HORIZONTAL_ALIGNMENT_CENTER, 36, 8, Color.WHITE)

func _draw_enemy(enemy: Dictionary) -> void:
	var pos: Vector2 = enemy.pos
	var color := Color("#ef5b5b") if enemy.kind == "normal" else Color("#b94de4")
	if enemy.kind == "boss":
		color = Color("#64b85a")
	draw_rect(Rect2(pos.x - enemy.size.x / 2, pos.y - enemy.size.y, enemy.size.x, enemy.size.y), color)
	draw_rect(Rect2(pos.x - 12, pos.y - enemy.size.y - 7, 24, 4), Color("#25202e"))
	draw_rect(Rect2(pos.x - 12, pos.y - enemy.size.y - 7, 24 * enemy.hp / enemy.max_hp, 4), Color("#67e480"))
	draw_circle(pos + Vector2(-5, -enemy.size.y + 9), 2.0, Color.WHITE)
	draw_circle(pos + Vector2(5, -enemy.size.y + 9), 2.0, Color.WHITE)

func _draw_hud() -> void:
	var local: Dictionary = players.get(local_player_id, _new_player(Vector2.ZERO))
	draw_rect(Rect2(8, 8, 154, 30), Color("#14111fcc"))
	draw_string(ThemeDB.fallback_font, Vector2(14, 20), "GINA CITRINA", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color.WHITE)
	draw_rect(Rect2(14, 25, 80, 6), Color("#432d3d"))
	draw_rect(Rect2(14, 25, 80 * float(local.get("hp", 100)) / 100.0, 6), Color("#ef5b5b"))
	draw_string(ThemeDB.fallback_font, Vector2(101, 31), "HP %d" % int(local.get("hp", 100)), HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color.WHITE)
	draw_rect(Rect2(314, 8, 158, 30), Color("#14111fcc"))
	draw_string(ThemeDB.fallback_font, Vector2(322, 20), "MEME METER", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("#ffe759"))
	draw_rect(Rect2(322, 25, 140, 6), Color("#382f58"))
	draw_rect(Rect2(322, 25, 140 * meme / 100.0, 6), Color("#f75acd"))
	if meme >= 100:
		draw_string(ThemeDB.fallback_font, Vector2(176, 28), "MODALITÀ VIRALE!", HORIZONTAL_ALIGNMENT_CENTER, 128, 14, Color("#ffe759"))

func _read_input() -> Dictionary:
	var aim := Vector2(
		Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
		Input.get_action_strength("aim_down") - Input.get_action_strength("aim_up")
	)
	if aim.length_squared() < 0.1:
		var player: Dictionary = players.get(local_player_id, {"facing": 1})
		aim = Vector2(float(player.get("facing", 1)), 0)
	return {
		"left": Input.is_action_pressed("move_left"),
		"right": Input.is_action_pressed("move_right"),
		"jump": Input.is_action_just_pressed("jump"),
		"shoot": Input.is_action_pressed("shoot"),
		"aim": aim.normalized()
	}

func _step_local_player(delta: float, input: Dictionary) -> void:
	var player: Dictionary = players[local_player_id]
	var axis := float(input.right) - float(input.left)
	player.vx = axis * SPEED
	if axis != 0:
		player.facing = sign(axis)
	if input.jump and player.y >= FLOOR_Y:
		player.vy = -JUMP_SPEED
	player.vy += GRAVITY * delta
	player.x = clampf(player.x + player.vx * delta, 18, 942)
	player.y = minf(FLOOR_Y, player.y + player.vy * delta)
	if player.y >= FLOOR_Y:
		player.vy = 0
	players[local_player_id] = player
	_try_shoot(input.shoot, input.aim, player)

func _try_shoot(shooting: bool, aim: Vector2, player: Dictionary) -> void:
	if not shooting or Time.get_ticks_msec() - last_shot_at < 170:
		return
	last_shot_at = Time.get_ticks_msec()
	bullets.append({"pos": Vector2(player.x, player.y - 17), "vel": aim * 260.0, "life": 1.8})

func _step_bullets(delta: float) -> void:
	for index in range(bullets.size() - 1, -1, -1):
		var bullet := bullets[index]
		bullet.pos += bullet.vel * delta
		bullet.life -= delta
		var hit := false
		for enemy in enemies:
			if Rect2(enemy.pos - Vector2(enemy.size.x / 2, enemy.size.y), enemy.size).has_point(bullet.pos):
				enemy.hp -= 10
				meme = minf(100, meme + 6)
				_burst(bullet.pos, Color("#ffe759"))
				hit = true
				break
		if bullet.life <= 0 or hit:
			bullets.remove_at(index)
	_check_dead_enemies()

func _step_enemies(delta: float) -> void:
	var local: Dictionary = players.get(local_player_id, {})
	if local.is_empty():
		return
	for enemy in enemies:
		var distance: float = float(local.x) - float(enemy.pos.x)
		if absf(distance) < 250:
			enemy.pos.x += signf(distance) * enemy.speed * delta
		if absf(distance) < enemy.size.x / 2 + 10 and enemy.cooldown <= 0:
			local.hp = maxf(0, float(local.hp) - enemy.damage)
			enemy.cooldown = 0.8
		enemy.cooldown -= delta
	players[local_player_id] = local
	if float(local.hp) <= 0:
		ended = true
		run_ended.emit(false)

func _step_particles(delta: float) -> void:
	for index in range(particles.size() - 1, -1, -1):
		particles[index].life -= delta
		particles[index].pos += particles[index].vel * delta
		if particles[index].life <= 0:
			particles.remove_at(index)

func _check_dead_enemies() -> void:
	for index in range(enemies.size() - 1, -1, -1):
		if enemies[index].hp <= 0:
			meme = minf(100, meme + (25 if enemies[index].kind != "normal" else 10))
			_burst(enemies[index].pos - Vector2(0, 15), Color("#f75a5a"))
			enemies.remove_at(index)
	if enemies.is_empty() and not ended:
		ended = true
		get_tree().create_timer(0.8).timeout.connect(func(): run_ended.emit(true))

func _spawn_wave() -> void:
	var specs := [
		["Bagarino", 260.0], ["Piccione", 370.0], ["Moderatore", 485.0], ["Influencer", 590.0]
	]
	for spec in specs:
		enemies.append(_enemy(spec[0], Vector2(spec[1], FLOOR_Y), "normal", 30, Vector2(18, 24), 17))
	enemies.append(_enemy("Bilancia Truccata", Vector2(710, FLOOR_Y), "miniboss", 80, Vector2(30, 36), 12))
	enemies.append(_enemy("Il Grossista", Vector2(890, FLOOR_Y), "boss", 180, Vector2(58, 58), 8))

func _enemy(name: String, pos: Vector2, kind: String, hp: float, size: Vector2, speed: float) -> Dictionary:
	return {"name": name, "pos": pos, "kind": kind, "hp": hp, "max_hp": hp, "size": size, "speed": speed, "damage": 8.0, "cooldown": 0.0}

func _new_player(pos: Vector2) -> Dictionary:
	return {"name": "Gina", "x": pos.x, "y": pos.y, "vx": 0.0, "vy": 0.0, "hp": 100.0, "facing": 1.0}

func _burst(pos: Vector2, color: Color) -> void:
	for i in range(6):
		particles.append({"pos": pos, "vel": Vector2.from_angle(i * TAU / 6.0) * 45, "life": 0.35, "size": 2.0, "color": color})

func _on_snapshot(snapshot: Dictionary) -> void:
	for data in snapshot.get("players", []):
		var id := str(data.get("id", ""))
		var current: Dictionary = players.get(id, _new_player(Vector2(float(data.x), float(data.y))))
		current.name = str(data.get("name", "Giocatore"))
		current.x = lerpf(float(current.x), float(data.x), 0.55)
		current.y = lerpf(float(current.y), float(data.y), 0.55)
		current.vx = float(data.get("vx", 0))
		current.vy = float(data.get("vy", 0))
		current.hp = float(data.get("hp", 100))
		current.facing = float(data.get("facing", 1))
		players[id] = current
	enemies.clear()
	for data in snapshot.get("enemies", []):
		var kind := str(data.get("kind", "normal"))
		var size := Vector2(58, 58) if kind == "boss" else (Vector2(30, 36) if kind == "miniboss" else Vector2(18, 24))
		enemies.append({
			"name": str(data.get("id", "nemico")), "pos": Vector2(float(data.x), float(data.y)),
			"kind": kind, "hp": float(data.hp), "max_hp": float(data.maxHp), "size": size,
			"speed": 0.0, "damage": 0.0, "cooldown": 0.0
		})
	bullets.clear()
	for data in snapshot.get("bullets", []):
		bullets.append({
			"pos": Vector2(float(data.x), float(data.y)),
			"vel": Vector2(float(data.vx), float(data.vy)), "life": float(data.life)
		})
	meme = float(snapshot.get("meme", 0))
	if enemies.is_empty() and not ended:
		ended = true
		get_tree().create_timer(0.8).timeout.connect(func(): run_ended.emit(true))
