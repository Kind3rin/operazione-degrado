class_name Arena
extends Node2D

signal run_ended(victory: bool)

const FLOOR_Y := 232.0
const GRAVITY := 620.0
const SPEED := 105.0
const JUMP_SPEED := 225.0
const NET_DT := 1.0 / 30.0
const MAX_PENDING_INPUTS := 120
const MAX_PREDICTION_STEPS := 4
const PlayerMotionScript := preload("res://scripts/player_motion.gd")
const CharacterRosterScript := preload("res://scripts/character_roster.gd")
const ENEMY_VENDOR := preload("res://assets/generated/enemies/vendor_idle_east.png")
const ENEMY_SCALE := preload("res://assets/generated/enemies/bilancia_truccata_idle_east_v2.png")
const ENEMY_BOSS := preload("res://assets/generated/enemies/il_grossista_idle_east.png")
const MARKET_BG := preload("res://assets/generated/market_style_proof.png")
const FONT_UI := preload("res://assets/fonts/Silkscreen-Regular.ttf")
const SFX_SHOT := preload("res://assets/audio/lemon_shot.wav")
const SFX_ENEMY_HIT := preload("res://assets/audio/enemy_hit.wav")
const SFX_PLAYER_HURT := preload("res://assets/audio/player_hurt.wav")
const SFX_ENEMY_DOWN := preload("res://assets/audio/enemy_down.wav")
const SFX_BOSS_ALERT := preload("res://assets/audio/boss_alert.wav")
const SFX_MEME_FULL := preload("res://assets/audio/meme_full.wav")
const SFX_APE_REV := preload("res://assets/audio/ape_rev.wav")
const SFX_APE_HORN := preload("res://assets/audio/ape_horn.wav")
const SFX_APE_SKID := preload("res://assets/audio/ape_skid.wav")
const MUSIC_MARKET := preload("res://assets/audio/market_loop.wav")
const LEMON_PROJECTILE := preload("res://assets/generated/vfx/lemon_projectile.png")
const NICO_PROJECTILE := preload("res://assets/generated/vfx/nico_pulse.png")
const HACKERINO_PROJECTILE := preload("res://assets/generated/vfx/hackerino_pixel.png")
const ANDONIO_PROJECTILE := preload("res://assets/generated/vfx/andonio_wave.png")
const STAMP_PROJECTILE := preload("res://assets/generated/vfx/stamp_projectile.png")
const LEMON_CRATE := preload("res://assets/generated/props/lemon_crate.png")
const MARKET_STALL := preload("res://assets/generated/props/market_stall.png")
const MARKET_STALL_BROKEN := preload("res://assets/generated/props/market_stall_broken.png")
var online := false
var local_player_id := ""
var players: Dictionary = {}
var bullets: Array[Dictionary] = []
var enemies: Array[Dictionary] = []
var props: Array[Dictionary] = []
var broken_props: Array[Dictionary] = []
var defeated_enemies: Array[Dictionary] = []
var particles: Array[Dictionary] = []
var camera_x := 0.0
var meme := 0.0
var last_shot_at := 0
var elapsed := 0.0
var local_shoot_until := 0.0
var hurt_until: Dictionary = {}
var enemy_hit_until: Dictionary = {}
var meme_full_announced := false
var defeat_started_at := -1.0
var boss_phase_two_at := -10.0
var prediction_accumulator := 0.0
var pending_inputs: Array[Dictionary] = []
var jump_latched := false
var special_latched := false
var prediction_ready := false
var local_render_offset := Vector2.ZERO
var remote_targets: Dictionary = {}
var online_enemy_targets: Dictionary = {}
var network: NetworkClient
var music_player: AudioStreamPlayer
var ended := false
var ability_message := ""
var ability_message_until := 0.0
var roster_animation_frames: Dictionary = {}
var gina_idle_frames: Array[Texture2D] = [
	preload("res://assets/generated/gina_idle/frame_00.png"),
	preload("res://assets/generated/gina_idle/frame_01.png"),
	preload("res://assets/generated/gina_idle/frame_02.png"),
	preload("res://assets/generated/gina_idle/frame_03.png"),
	preload("res://assets/generated/gina_idle/frame_04.png")
]
var gina_run_frames: Array[Texture2D] = [
	preload("res://assets/generated/gina_run/frame_01.png"),
	preload("res://assets/generated/gina_run/frame_02.png"),
	preload("res://assets/generated/gina_run/frame_03.png"),
	preload("res://assets/generated/gina_run/frame_04.png"),
	preload("res://assets/generated/gina_run/frame_05.png"),
	preload("res://assets/generated/gina_run/frame_06.png"),
	preload("res://assets/generated/gina_run/frame_07.png"),
	preload("res://assets/generated/gina_run/frame_08.png")
]
var gina_jump_frames: Array[Texture2D] = [
	preload("res://assets/generated/gina_jump/frame_01.png"),
	preload("res://assets/generated/gina_jump/frame_02.png"),
	preload("res://assets/generated/gina_jump/frame_03.png"),
	preload("res://assets/generated/gina_jump/frame_04.png"),
	preload("res://assets/generated/gina_jump/frame_05.png"),
	preload("res://assets/generated/gina_jump/frame_06.png"),
	preload("res://assets/generated/gina_jump/frame_07.png"),
	preload("res://assets/generated/gina_jump/frame_08.png")
]
var gina_shoot_frames: Array[Texture2D] = [
	preload("res://assets/generated/gina_shoot/frame_01.png"),
	preload("res://assets/generated/gina_shoot/frame_02.png"),
	preload("res://assets/generated/gina_shoot/frame_03.png"),
	preload("res://assets/generated/gina_shoot/frame_04.png"),
	preload("res://assets/generated/gina_shoot/frame_05.png"),
	preload("res://assets/generated/gina_shoot/frame_06.png")
]
var gina_hurt_frames: Array[Texture2D] = [
	preload("res://assets/generated/gina_hurt/frame_01.png"),
	preload("res://assets/generated/gina_hurt/frame_02.png"),
	preload("res://assets/generated/gina_hurt/frame_03.png"),
	preload("res://assets/generated/gina_hurt/frame_04.png")
]
var gina_viral_frames: Array[Texture2D] = [
	preload("res://assets/generated/gina_viral/frame_01.png"),
	preload("res://assets/generated/gina_viral/frame_02.png"),
	preload("res://assets/generated/gina_viral/frame_03.png"),
	preload("res://assets/generated/gina_viral/frame_04.png"),
	preload("res://assets/generated/gina_viral/frame_05.png"),
	preload("res://assets/generated/gina_viral/frame_06.png"),
	preload("res://assets/generated/gina_viral/frame_07.png"),
	preload("res://assets/generated/gina_viral/frame_08.png")
]
var gina_ko_frames: Array[Texture2D] = [
	preload("res://assets/generated/gina_ko/frame_01.png"),
	preload("res://assets/generated/gina_ko/frame_02.png"),
	preload("res://assets/generated/gina_ko/frame_03.png"),
	preload("res://assets/generated/gina_ko/frame_04.png"),
	preload("res://assets/generated/gina_ko/frame_05.png"),
	preload("res://assets/generated/gina_ko/frame_06.png")
]
var vendor_walk_frames: Array[Texture2D] = [
	preload("res://assets/generated/enemies/vendor_walk/frame_01.png"),
	preload("res://assets/generated/enemies/vendor_walk/frame_02.png"),
	preload("res://assets/generated/enemies/vendor_walk/frame_03.png"),
	preload("res://assets/generated/enemies/vendor_walk/frame_04.png"),
	preload("res://assets/generated/enemies/vendor_walk/frame_05.png"),
	preload("res://assets/generated/enemies/vendor_walk/frame_06.png"),
	preload("res://assets/generated/enemies/vendor_walk/frame_07.png"),
	preload("res://assets/generated/enemies/vendor_walk/frame_08.png")
]
var vendor_attack_frames: Array[Texture2D] = [
	preload("res://assets/generated/enemies/vendor_attack/frame_01.png"),
	preload("res://assets/generated/enemies/vendor_attack/frame_02.png"),
	preload("res://assets/generated/enemies/vendor_attack/frame_03.png"),
	preload("res://assets/generated/enemies/vendor_attack/frame_04.png"),
	preload("res://assets/generated/enemies/vendor_attack/frame_05.png"),
	preload("res://assets/generated/enemies/vendor_attack/frame_06.png")
]
var vendor_ko_frames: Array[Texture2D] = [
	preload("res://assets/generated/enemies/vendor_ko/frame_01.png"),
	preload("res://assets/generated/enemies/vendor_ko/frame_02.png"),
	preload("res://assets/generated/enemies/vendor_ko/frame_03.png"),
	preload("res://assets/generated/enemies/vendor_ko/frame_04.png"),
	preload("res://assets/generated/enemies/vendor_ko/frame_05.png"),
	preload("res://assets/generated/enemies/vendor_ko/frame_06.png")
]
var bilancia_move_frames: Array[Texture2D] = [
	preload("res://assets/generated/enemies/bilancia_move/frame_01.png"),
	preload("res://assets/generated/enemies/bilancia_move/frame_02.png"),
	preload("res://assets/generated/enemies/bilancia_move/frame_03.png"),
	preload("res://assets/generated/enemies/bilancia_move/frame_04.png"),
	preload("res://assets/generated/enemies/bilancia_move/frame_05.png"),
	preload("res://assets/generated/enemies/bilancia_move/frame_06.png"),
	preload("res://assets/generated/enemies/bilancia_move/frame_07.png"),
	preload("res://assets/generated/enemies/bilancia_move/frame_08.png")
]
var bilancia_punch_frames: Array[Texture2D] = [
	preload("res://assets/generated/enemies/bilancia_punch/frame_01.png"),
	preload("res://assets/generated/enemies/bilancia_punch/frame_02.png"),
	preload("res://assets/generated/enemies/bilancia_punch/frame_03.png"),
	preload("res://assets/generated/enemies/bilancia_punch/frame_04.png"),
	preload("res://assets/generated/enemies/bilancia_punch/frame_05.png"),
	preload("res://assets/generated/enemies/bilancia_punch/frame_06.png")
]
var bilancia_destroy_frames: Array[Texture2D] = [
	preload("res://assets/generated/enemies/bilancia_destroy/frame_01.png"),
	preload("res://assets/generated/enemies/bilancia_destroy/frame_02.png"),
	preload("res://assets/generated/enemies/bilancia_destroy/frame_03.png"),
	preload("res://assets/generated/enemies/bilancia_destroy/frame_04.png"),
	preload("res://assets/generated/enemies/bilancia_destroy/frame_05.png"),
	preload("res://assets/generated/enemies/bilancia_destroy/frame_06.png")
]
var bilancia_stamp_frames: Array[Texture2D] = [
	preload("res://assets/generated/enemies/bilancia_stamp_v2/frame_01.png"),
	preload("res://assets/generated/enemies/bilancia_stamp_v2/frame_02.png"),
	preload("res://assets/generated/enemies/bilancia_stamp_v2/frame_03.png"),
	preload("res://assets/generated/enemies/bilancia_stamp_v2/frame_04.png"),
	preload("res://assets/generated/enemies/bilancia_stamp_v2/frame_05.png"),
	preload("res://assets/generated/enemies/bilancia_stamp_v2/frame_06.png")
]
var grossista_drive_frames: Array[Texture2D] = [
	preload("res://assets/generated/enemies/grossista_drive/frame_01.png"),
	preload("res://assets/generated/enemies/grossista_drive/frame_02.png"),
	preload("res://assets/generated/enemies/grossista_drive/frame_03.png"),
	preload("res://assets/generated/enemies/grossista_drive/frame_04.png"),
	preload("res://assets/generated/enemies/grossista_drive/frame_05.png"),
	preload("res://assets/generated/enemies/grossista_drive/frame_06.png"),
	preload("res://assets/generated/enemies/grossista_drive/frame_07.png"),
	preload("res://assets/generated/enemies/grossista_drive/frame_08.png")
]
var grossista_clamp_frames: Array[Texture2D] = [
	preload("res://assets/generated/enemies/grossista_clamp/frame_01.png"),
	preload("res://assets/generated/enemies/grossista_clamp/frame_02.png"),
	preload("res://assets/generated/enemies/grossista_clamp/frame_03.png"),
	preload("res://assets/generated/enemies/grossista_clamp/frame_04.png"),
	preload("res://assets/generated/enemies/grossista_clamp/frame_05.png"),
	preload("res://assets/generated/enemies/grossista_clamp/frame_06.png")
]
var grossista_scanner_frames: Array[Texture2D] = [
	preload("res://assets/generated/enemies/grossista_scanner/frame_01.png"),
	preload("res://assets/generated/enemies/grossista_scanner/frame_02.png"),
	preload("res://assets/generated/enemies/grossista_scanner/frame_03.png"),
	preload("res://assets/generated/enemies/grossista_scanner/frame_04.png"),
	preload("res://assets/generated/enemies/grossista_scanner/frame_05.png"),
	preload("res://assets/generated/enemies/grossista_scanner/frame_06.png")
]
var grossista_crate_frames: Array[Texture2D] = [
	preload("res://assets/generated/enemies/grossista_crate/frame_01.png"),
	preload("res://assets/generated/enemies/grossista_crate/frame_02.png"),
	preload("res://assets/generated/enemies/grossista_crate/frame_03.png"),
	preload("res://assets/generated/enemies/grossista_crate/frame_04.png"),
	preload("res://assets/generated/enemies/grossista_crate/frame_05.png"),
	preload("res://assets/generated/enemies/grossista_crate/frame_06.png"),
	preload("res://assets/generated/enemies/grossista_crate/frame_07.png"),
	preload("res://assets/generated/enemies/grossista_crate/frame_08.png")
]
var grossista_phase2_frames: Array[Texture2D] = [
	preload("res://assets/generated/enemies/grossista_phase2/frame_01.png"),
	preload("res://assets/generated/enemies/grossista_phase2/frame_02.png"),
	preload("res://assets/generated/enemies/grossista_phase2/frame_03.png"),
	preload("res://assets/generated/enemies/grossista_phase2/frame_04.png"),
	preload("res://assets/generated/enemies/grossista_phase2/frame_05.png"),
	preload("res://assets/generated/enemies/grossista_phase2/frame_06.png"),
	preload("res://assets/generated/enemies/grossista_phase2/frame_07.png"),
	preload("res://assets/generated/enemies/grossista_phase2/frame_08.png")
]
var grossista_ko_frames: Array[Texture2D] = [
	preload("res://assets/generated/enemies/grossista_ko_final/frame_01.png"),
	preload("res://assets/generated/enemies/grossista_ko_final/frame_02.png"),
	preload("res://assets/generated/enemies/grossista_ko_final/frame_03.png"),
	preload("res://assets/generated/enemies/grossista_ko_final/frame_04.png"),
	preload("res://assets/generated/enemies/grossista_ko_final/frame_05.png"),
	preload("res://assets/generated/enemies/grossista_ko_final/frame_06.png"),
	preload("res://assets/generated/enemies/grossista_ko_final/frame_07.png"),
	preload("res://assets/generated/enemies/grossista_ko_final/frame_08.png")
]
var grossista_ape_frames: Array[Texture2D] = [
	preload("res://assets/generated/enemies/grossista_ape/frame_01.png"),
	preload("res://assets/generated/enemies/grossista_ape/frame_02.png"),
	preload("res://assets/generated/enemies/grossista_ape/frame_03.png")
]

func setup(is_online: bool, player_id: String, client: NetworkClient, character_id := "gina") -> void:
	online = is_online
	local_player_id = player_id if is_online else "solo"
	network = client
	prediction_accumulator = 0.0
	pending_inputs.clear()
	jump_latched = false
	special_latched = false
	prediction_ready = false
	local_render_offset = Vector2.ZERO
	remote_targets.clear()
	online_enemy_targets.clear()
	if roster_animation_frames.is_empty():
		_load_roster_animation_frames()
	players[local_player_id] = _new_player(Vector2(74, FLOOR_Y), character_id)
	if online:
		network.snapshot_received.connect(_on_snapshot)
	_spawn_wave()
	_start_music()
	_play_sfx(SFX_BOSS_ALERT, -9.0)
	queue_redraw()

func _process(delta: float) -> void:
	elapsed += delta
	_step_defeated_enemies()
	if ended:
		_step_particles(delta)
		queue_redraw()
		return
	var input := _read_input()
	if online:
		jump_latched = jump_latched or bool(input.jump)
		special_latched = special_latched or bool(input.special)
		prediction_accumulator += minf(delta, 0.25)
		var prediction_steps := 0
		while prediction_accumulator >= NET_DT and prediction_steps < MAX_PREDICTION_STEPS:
			var command: Dictionary = input.duplicate(true)
			command.jump = jump_latched
			command.special = special_latched
			jump_latched = false
			special_latched = false
			var sequence := network.send_input(command.left, command.right, command.jump, command.shoot, command.special, command.aim)
			if sequence > 0:
				command.seq = sequence
				pending_inputs.append(command)
				if pending_inputs.size() > MAX_PENDING_INPUTS:
					pending_inputs.pop_front()
				if prediction_ready and players.has(local_player_id):
					players[local_player_id] = _simulate_player_motion(players[local_player_id], command, NET_DT)
				var local_profile := CharacterRosterScript.profile(str(players.get(local_player_id, {}).get("character_id", "gina")))
				if command.shoot and Time.get_ticks_msec() - last_shot_at >= int(local_profile.fire_interval):
					last_shot_at = Time.get_ticks_msec()
					local_shoot_until = elapsed + 0.22
					_play_sfx(SFX_SHOT, -7.0)
			prediction_accumulator -= NET_DT
			prediction_steps += 1
		if prediction_steps == MAX_PREDICTION_STEPS and prediction_accumulator > NET_DT:
			prediction_accumulator = NET_DT
		local_render_offset = local_render_offset.move_toward(Vector2.ZERO, delta * 240.0)
		_step_remote_players(delta)
		_step_online_enemy_visuals(delta)
	else:
		_step_local_player(delta, input)
		_step_bullets(delta)
		_step_enemies(delta)
	_step_particles(delta)
	if meme >= 100 and not meme_full_announced:
		meme_full_announced = true
		_play_sfx(SFX_MEME_FULL, -4.0)
	var local: Dictionary = players.get(local_player_id, {})
	camera_x = lerpf(camera_x, maxf(0.0, float(local.get("x", 74)) - 150.0), delta * 5.0)
	queue_redraw()

func _draw() -> void:
	draw_texture_rect(MARKET_BG, Rect2(0, 0, 480, 270), false, Color("#b9a8a8"))
	draw_rect(Rect2(0, 0, 480, 270), Color("#160f1c55"))
	draw_set_transform(Vector2(-camera_x, 0))
	draw_rect(Rect2(0, FLOOR_Y + 10, 960, 42), Color("#24172ddd"))
	draw_rect(Rect2(0, FLOOR_Y + 8, 960, 3), Color("#e7d73a"))
	for prop in broken_props:
		_draw_broken_prop(prop)
	for prop in props:
		_draw_prop(prop)
	for enemy in enemies:
		_draw_enemy(enemy)
	for enemy in defeated_enemies:
		_draw_defeated_enemy(enemy)
	for bullet in bullets:
		_draw_bullet(bullet)
	for id in players:
		_draw_player(players[id], id == local_player_id)
	for particle in particles:
		draw_circle(particle.pos, particle.size, particle.color)
	draw_set_transform(Vector2.ZERO)
	_draw_hud()

func _draw_player(player: Dictionary, local: bool) -> void:
	var pos := Vector2(player.x, player.y)
	if local and online:
		pos += local_render_offset
	var moving := absf(float(player.get("vx", 0.0))) > 8.0
	var frames := gina_idle_frames
	var frame_rate := 8.0
	var tint := Color.WHITE if local else Color("#8fd4d1")
	var character_id := CharacterRosterScript.normalize(str(player.get("character_id", "gina")))
	var ko_progress := clampf((elapsed - defeat_started_at) / 0.8, 0.0, 0.999) if defeat_started_at >= 0.0 and float(player.get("hp", 100.0)) <= 0.0 else -1.0
	if character_id != "gina":
		var state := "idle"
		if ko_progress >= 0.0:
			state = "ko"
			frame_rate = 0.0
		elif elapsed < float(hurt_until.get(str(player.get("name", "")), 0.0)):
			state = "hurt"
			frame_rate = 18.0
			tint = Color("#ff8f85")
		elif (character_id == "nico" and float(player.get("special_timer", 0.0)) > 3.25) \
				or (character_id != "nico" and float(player.get("special_timer", 0.0)) > 0.0):
			state = "special"
			frame_rate = 14.0
			if character_id == "nico":
				tint = Color("#fff08a")
		elif local and elapsed < local_shoot_until:
			state = "shoot"
			frame_rate = 18.0
		elif float(player.get("y", FLOOR_Y)) < FLOOR_Y - 1.0:
			state = "jump"
			frame_rate = 12.0
		elif moving:
			state = "run"
			frame_rate = 12.0
		frames = roster_animation_frames.get(character_id, {}).get(state, [])
	elif ko_progress >= 0.0:
		frames = gina_ko_frames
		frame_rate = 0.0
	elif elapsed < float(hurt_until.get(str(player.get("name", "")), 0.0)):
		frames = gina_hurt_frames
		frame_rate = 18.0
		tint = Color("#ff8f85")
	elif local and elapsed < local_shoot_until:
		frames = gina_shoot_frames
		frame_rate = 24.0
	elif float(player.get("y", FLOOR_Y)) < FLOOR_Y - 1.0:
		frames = gina_jump_frames
		frame_rate = 12.0
	elif meme >= 100 and not moving:
		frames = gina_viral_frames
		frame_rate = 12.0
	elif moving:
		frames = gina_run_frames
		frame_rate = 12.0
	var texture: Texture2D
	if character_id != "gina":
		if frames.is_empty():
			texture = CharacterRosterScript.portrait(character_id)
		else:
			var frame_index := int(ko_progress * frames.size()) if ko_progress >= 0.0 else int(elapsed * frame_rate) % frames.size()
			texture = frames[frame_index]
	else:
		var frame_index := int(ko_progress * frames.size()) if ko_progress >= 0.0 else int(elapsed * frame_rate) % frames.size()
		texture = frames[frame_index]
	var sprite_size := Vector2(64, 64)
	var rect := Rect2(pos + Vector2(-28, -59), sprite_size)
	if float(player.facing) < 0:
		rect.position.x += rect.size.x
		rect.size.x *= -1
	draw_texture_rect(texture, rect, false, tint)
	draw_string(FONT_UI, pos + Vector2(-18, -63), str(player.name), HORIZONTAL_ALIGNMENT_CENTER, 36, 6, Color("#f5dda7"))

func _draw_enemy(enemy: Dictionary) -> void:
	var pos: Vector2 = enemy.pos
	var texture: Texture2D = ENEMY_VENDOR
	var visual_size := Vector2(58, 58)
	var frames := vendor_walk_frames
	var frame_rate := 10.0
	if enemy.kind == "miniboss":
		texture = ENEMY_SCALE
		visual_size = Vector2(82, 82)
		frames = bilancia_move_frames
		frame_rate = 8.0
	elif enemy.kind == "boss":
		texture = ENEMY_BOSS
		visual_size = Vector2(120, 112)
		frames = grossista_drive_frames
		frame_rate = 7.0
	var attack_cooldown := float(enemy.get("cooldown", 0.0))
	var special_attack := str(enemy.get("pending_attack", "none"))
	if enemy.kind == "boss" and elapsed - boss_phase_two_at < 0.9:
		var phase_progress := clampf((elapsed - boss_phase_two_at) / 0.9, 0.0, 0.999)
		texture = grossista_phase2_frames[int(phase_progress * grossista_phase2_frames.size())]
	elif enemy.kind == "boss" and float(enemy.get("charge_time", 0.0)) > 0:
		texture = grossista_ape_frames[2]
	elif special_attack == "ape_charge":
		var special_progress := clampf((1.05 - float(enemy.telegraph)) / 1.05, 0.0, 0.999)
		texture = grossista_ape_frames[0 if special_progress < 0.5 else 1]
	elif special_attack == "stamp":
		var special_progress := clampf((0.7 - float(enemy.telegraph)) / 0.7, 0.0, 0.999)
		texture = bilancia_stamp_frames[int(special_progress * bilancia_stamp_frames.size())]
	elif special_attack == "scanner":
		var special_progress := clampf((0.85 - float(enemy.telegraph)) / 0.85, 0.0, 0.999)
		texture = grossista_scanner_frames[int(special_progress * grossista_scanner_frames.size())]
	elif special_attack == "crate":
		var special_progress := clampf((0.85 - float(enemy.telegraph)) / 0.85, 0.0, 0.999)
		texture = grossista_crate_frames[int(special_progress * grossista_crate_frames.size())]
	elif enemy.kind == "normal" and attack_cooldown > 0.35:
		var attack_progress := clampf((0.8 - attack_cooldown) / 0.45, 0.0, 0.999)
		texture = vendor_attack_frames[int(attack_progress * vendor_attack_frames.size())]
	elif enemy.kind == "miniboss" and attack_cooldown > 0.35:
		var attack_progress := clampf((0.8 - attack_cooldown) / 0.45, 0.0, 0.999)
		texture = bilancia_punch_frames[int(attack_progress * bilancia_punch_frames.size())]
	elif enemy.kind == "boss" and attack_cooldown > 0.35:
		var attack_progress := clampf((0.8 - attack_cooldown) / 0.45, 0.0, 0.999)
		texture = grossista_clamp_frames[int(attack_progress * grossista_clamp_frames.size())]
	elif enemy.kind == "boss" and int(enemy.get("phase", 1)) == 2:
		texture = grossista_ape_frames[int(elapsed * 7.0) % 2]
	elif not frames.is_empty():
		texture = frames[int(elapsed * frame_rate) % frames.size()]
	var rect := Rect2(pos + Vector2(-visual_size.x / 2.0, -visual_size.y + 5.0), visual_size)
	var target: Dictionary = players.get(local_player_id, {})
	if pos.x > float(target.get("x", pos.x - 1.0)):
		rect.position.x += rect.size.x
		rect.size.x *= -1.0
	var hit_color := Color("#ffd0c4") if Settings.reduced_flashes else Color("#ff9b86")
	var hit_tint := hit_color if elapsed < float(enemy_hit_until.get(str(enemy.name), 0.0)) else Color.WHITE
	draw_texture_rect(texture, rect, false, hit_tint)
	var bar_width := 48.0 if enemy.kind == "normal" else (64.0 if enemy.kind == "miniboss" else 84.0)
	var bar_y := pos.y - visual_size.y + 1.0
	draw_rect(Rect2(pos.x - bar_width / 2.0, bar_y, bar_width, 4), Color("#24172d"))
	var health_color := Color("#e7d73a") if enemy.kind == "boss" and int(enemy.get("phase", 1)) == 2 else Color("#d9573f")
	draw_rect(Rect2(pos.x - bar_width / 2.0, bar_y, bar_width * enemy.hp / enemy.max_hp, 4), health_color)
	if enemy.kind != "normal":
		draw_string(FONT_UI, Vector2(pos.x - bar_width / 2.0, bar_y - 3.0), str(enemy.name).to_upper(), HORIZONTAL_ALIGNMENT_CENTER, bar_width, 6, Color("#f5dda7"))
	_draw_telegraph(enemy, pos, visual_size)

func _draw_telegraph(enemy: Dictionary, pos: Vector2, visual_size: Vector2) -> void:
	var attack := str(enemy.get("pending_attack", "none"))
	if attack == "none":
		return
	var pulse := 0.7 if Settings.reduced_flashes else 0.65 + sin(elapsed * 18.0) * 0.25
	var color := Color("#e7d73a", pulse) if attack in ["stamp", "ape_charge"] else Color("#d9573f", pulse)
	var center := pos + Vector2(0, -visual_size.y + 4)
	draw_circle(center, 8.0 + sin(elapsed * 14.0) * 2.0, color, false, 2.0)
	draw_string(FONT_UI, center + Vector2(-28, -11), _attack_label(attack), HORIZONTAL_ALIGNMENT_CENTER, 56, 6, Color("#f5dda7"))
	if attack == "stamp":
		draw_line(Vector2(pos.x - 70, FLOOR_Y + 5), Vector2(pos.x + 70, FLOOR_Y + 5), Color("#e7d73aaa"), 2.0)
	elif attack == "scanner":
		var target: Dictionary = players.get(local_player_id, {})
		draw_dashed_line(pos + Vector2(0, -28), Vector2(float(target.get("x", pos.x)), float(target.get("y", pos.y)) - 20), Color("#d9573fcc"), 1.0, 5.0)
	elif attack == "crate":
		draw_arc(pos + Vector2(0, -45), 42, PI, TAU, 18, Color("#d9573fcc"), 2.0)
	elif attack == "ape_charge":
		var direction := float(enemy.get("charge_direction", -1.0))
		if direction == 0:
			var target: Dictionary = players.get(local_player_id, {})
			direction = signf(float(target.get("x", pos.x - 1.0)) - pos.x)
		var destination := 42.0 if direction < 0 else 918.0
		draw_rect(Rect2(minf(pos.x, destination), FLOOR_Y - 38, absf(destination - pos.x), 40), Color("#e7d73a22"), false, 2.0)
		for marker_x in range(int(minf(pos.x, destination)) + 12, int(maxf(pos.x, destination)), 34):
			draw_line(Vector2(marker_x, FLOOR_Y - 3), Vector2(marker_x + direction * 10.0, FLOOR_Y - 8), Color("#e7d73acc"), 2.0)

func _attack_label(attack: String) -> String:
	match attack:
		"stamp":
			return "TIMBRO!"
		"scanner":
			return "SCANNER!"
		"crate":
			return "CASSE!"
		"ape_charge":
			return "APE!"
	return "ATTACCO!"

func _draw_bullet(bullet: Dictionary) -> void:
	var kind := str(bullet.get("kind", "lemon"))
	var pos: Vector2 = bullet.pos
	var velocity: Vector2 = bullet.vel
	if kind == "lemon" or kind == "gina":
		var bullet_rect := Rect2(pos - Vector2(8, 8), Vector2(16, 16))
		if velocity.x < 0:
			bullet_rect.position.x += bullet_rect.size.x
			bullet_rect.size.x *= -1.0
		draw_texture_rect(LEMON_PROJECTILE, bullet_rect, false)
	elif kind == "gina_special":
		_draw_directional_projectile(LEMON_PROJECTILE, pos, velocity, Vector2(30, 30))
	elif kind == "nico":
		_draw_directional_projectile(NICO_PROJECTILE, pos, velocity, Vector2(18, 18))
	elif kind == "hackerino":
		_draw_directional_projectile(HACKERINO_PROJECTILE, pos, velocity, Vector2(18, 18))
	elif kind == "andonio":
		_draw_directional_projectile(ANDONIO_PROJECTILE, pos, velocity, Vector2(20, 20))
	elif kind == "stamp":
		var stamp_rect := Rect2(pos - Vector2(9, 9), Vector2(18, 18))
		if velocity.x < 0:
			stamp_rect.position.x += stamp_rect.size.x
			stamp_rect.size.x *= -1.0
		draw_texture_rect(STAMP_PROJECTILE, stamp_rect, false)
	elif kind == "barcode":
		draw_rect(Rect2(pos - Vector2(12, 4), Vector2(24, 8)), Color("#f5dda7"))
		for offset in range(-9, 10, 4):
			draw_line(pos + Vector2(offset, -3), pos + Vector2(offset, 3), Color("#23666d"), 1.0)
	elif kind == "crate":
		var crate_rect := Rect2(pos - Vector2(11, 11), Vector2(22, 22))
		draw_texture_rect(LEMON_CRATE, crate_rect, false)

func _draw_directional_projectile(texture: Texture2D, pos: Vector2, velocity: Vector2, size: Vector2) -> void:
	var projectile_rect := Rect2(pos - size / 2.0, size)
	if velocity.x < 0:
		projectile_rect.position.x += projectile_rect.size.x
		projectile_rect.size.x *= -1.0
	draw_texture_rect(texture, projectile_rect, false)

func _draw_prop(prop: Dictionary) -> void:
	var pos := Vector2(float(prop.x), float(prop.y))
	var kind := str(prop.get("kind", "lemon_crate"))
	var visual_size := Vector2(96, 64) if kind == "market_stall" else Vector2(32, 32)
	var texture: Texture2D = MARKET_STALL if kind == "market_stall" else LEMON_CRATE
	draw_texture_rect(texture, Rect2(pos - Vector2(visual_size.x / 2.0, visual_size.y - 1.0), visual_size), false)
	var ratio := float(prop.hp) / float(prop.max_hp)
	var bar_width := 70.0 if kind == "market_stall" else 28.0
	var bar_y := pos.y - visual_size.y - 3.0
	draw_rect(Rect2(pos.x - bar_width / 2.0, bar_y, bar_width, 3), Color("#24172d"))
	draw_rect(Rect2(pos.x - bar_width / 2.0, bar_y, bar_width * ratio, 3), Color("#e7d73a"))

func _draw_broken_prop(prop: Dictionary) -> void:
	if str(prop.get("kind", "")) != "market_stall":
		return
	var pos := Vector2(float(prop.x), float(prop.y))
	draw_texture_rect(MARKET_STALL_BROKEN, Rect2(pos - Vector2(48, 63), Vector2(96, 64)), false)

func _draw_defeated_enemy(enemy: Dictionary) -> void:
	var frames := vendor_ko_frames
	var visual_size := Vector2(58, 58)
	if enemy.kind == "miniboss":
		frames = bilancia_destroy_frames
		visual_size = Vector2(82, 82)
	elif enemy.kind == "boss":
		frames = grossista_ko_frames
		visual_size = Vector2(112, 112)
	var progress := clampf((elapsed - float(enemy.defeated_at)) / 0.75, 0.0, 0.999)
	var texture: Texture2D = frames[int(progress * frames.size())]
	var rect := Rect2(enemy.pos + Vector2(-visual_size.x / 2.0, -visual_size.y + 5.0), visual_size)
	var target: Dictionary = players.get(local_player_id, {})
	if float(enemy.pos.x) > float(target.get("x", float(enemy.pos.x) - 1.0)):
		rect.position.x += rect.size.x
		rect.size.x *= -1.0
	draw_texture_rect(texture, rect, false)

func _draw_hud() -> void:
	var local: Dictionary = players.get(local_player_id, _new_player(Vector2.ZERO))
	var profile := CharacterRosterScript.profile(str(local.get("character_id", "gina")))
	draw_rect(Rect2(8, 8, 228, 42), Color("#14111fcc"))
	draw_string(FONT_UI, Vector2(14, 20), str(profile.name), HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color("#f5dda7"))
	draw_rect(Rect2(14, 25, 80, 6), Color("#432d3d"))
	draw_rect(Rect2(14, 25, 80 * float(local.get("hp", 100)) / float(profile.max_hp), 6), Color("#ef5b5b"))
	draw_string(FONT_UI, Vector2(101, 31), "HP %d" % int(local.get("hp", 100)), HORIZONTAL_ALIGNMENT_LEFT, -1, 6, Color("#f5dda7"))
	draw_string(FONT_UI, Vector2(14, 42), str(profile.weapon), HORIZONTAL_ALIGNMENT_LEFT, -1, 6, Color("#8fd4d1"))
	var special_cooldown := float(local.get("special_cooldown", 0.0))
	var special_status := "PRONTA" if special_cooldown <= 0.05 else "%.1fs" % special_cooldown
	draw_string(FONT_UI, Vector2(118, 42), "K %s %s" % [str(profile.special), special_status], HORIZONTAL_ALIGNMENT_LEFT, 110, 5, Color("#e7d73a"))
	draw_rect(Rect2(314, 8, 158, 30), Color("#14111fcc"))
	draw_string(FONT_UI, Vector2(322, 20), "MEME METER", HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color("#e7d73a"))
	draw_rect(Rect2(322, 25, 140, 6), Color("#382f58"))
	draw_rect(Rect2(322, 25, 140 * meme / 100.0, 6), Color("#f75acd"))
	if meme >= 100:
		draw_string(FONT_UI, Vector2(244, 47), "VIRALE · DANNI +35%", HORIZONTAL_ALIGNMENT_CENTER, 228, 6, Color("#e7d73a"))
	if elapsed < ability_message_until:
		draw_rect(Rect2(141, 54, 198, 20), Color("#24172dee"))
		draw_string(FONT_UI, Vector2(148, 68), ability_message, HORIZONTAL_ALIGNMENT_CENTER, 184, 7, Color("#e7d73a"))
	if elapsed - boss_phase_two_at < 1.2:
		draw_rect(Rect2(145, 44, 190, 24), Color("#24172dee"))
		draw_string(FONT_UI, Vector2(151, 60), "APE CORAZZATA!", HORIZONTAL_ALIGNMENT_CENTER, 178, 8, Color("#e7d73a"))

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
		"special": Input.is_action_just_pressed("special"),
		"aim": aim.normalized()
	}

func _step_local_player(delta: float, input: Dictionary) -> void:
	var player := _simulate_player_motion(players[local_player_id], input, delta)
	player.special_cooldown = maxf(0.0, float(player.get("special_cooldown", 0.0)) - delta)
	player.special_timer = maxf(0.0, float(player.get("special_timer", 0.0)) - delta)
	players[local_player_id] = player
	_try_shoot(input.shoot, input.aim, player)
	_try_special(bool(input.special), player)

func _simulate_player_motion(player_state: Dictionary, input: Dictionary, delta: float) -> Dictionary:
	return PlayerMotionScript.simulate(player_state, input, delta)

func _step_remote_players(delta: float) -> void:
	for id in remote_targets:
		if id == local_player_id or not players.has(id):
			continue
		var current: Dictionary = players[id]
		var target: Dictionary = remote_targets[id]
		current.x = lerpf(float(current.x), float(target.x), minf(1.0, delta * 12.0))
		current.y = lerpf(float(current.y), float(target.y), minf(1.0, delta * 12.0))
		current.vx = float(target.vx)
		current.vy = float(target.vy)
		current.facing = float(target.facing)
		current.hp = float(target.hp)
		current.name = str(target.name)
		players[id] = current

func _step_online_enemy_visuals(delta: float) -> void:
	for enemy in enemies:
		var enemy_id := str(enemy.name)
		if not online_enemy_targets.has(enemy_id):
			continue
		var target: Vector2 = online_enemy_targets[enemy_id]
		if float(enemy.get("charge_time", 0.0)) > 0:
			enemy.pos.x = clampf(float(enemy.pos.x) + float(enemy.get("charge_direction", 0.0)) * 360.0 * delta, 42.0, 918.0)
			enemy.charge_time = maxf(0.0, float(enemy.charge_time) - delta)
		else:
			enemy.pos.x = lerpf(float(enemy.pos.x), target.x, minf(1.0, delta * 12.0))
		enemy.pos.y = lerpf(float(enemy.pos.y), target.y, minf(1.0, delta * 12.0))

func _try_shoot(shooting: bool, aim: Vector2, player: Dictionary) -> void:
	var profile := CharacterRosterScript.profile(str(player.get("character_id", "gina")))
	var overdrive := str(player.get("character_id", "gina")) == "nico" and float(player.get("special_timer", 0.0)) > 0.0
	var fire_interval := int(float(profile.fire_interval) * (0.45 if overdrive else 1.0))
	if not shooting or Time.get_ticks_msec() - last_shot_at < fire_interval:
		return
	last_shot_at = Time.get_ticks_msec()
	local_shoot_until = elapsed + 0.22
	var viral_multiplier := 1.35 if meme >= 100 else 1.0
	var overdrive_multiplier := 1.2 if overdrive else 1.0
	var speed_multiplier := 1.15 if meme >= 100 else 1.0
	bullets.append({
		"pos": Vector2(player.x, player.y - 17), "vel": aim * float(profile.projectile_speed) * speed_multiplier,
		"gravity": 0.0, "damage": float(profile.damage) * viral_multiplier * overdrive_multiplier,
		"kind": str(player.get("character_id", "gina")), "hostile": false, "life": 1.8
	})
	_play_sfx(SFX_SHOT, -7.0)

func _try_special(pressed: bool, player: Dictionary) -> void:
	if not pressed or float(player.get("special_cooldown", 0.0)) > 0.05:
		return
	var character_id := str(player.get("character_id", "gina"))
	var profile := CharacterRosterScript.profile(character_id)
	player.special_cooldown = float(profile.special_cooldown)
	player.special_timer = 0.75
	ability_message = str(profile.special)
	ability_message_until = elapsed + 1.1
	if character_id == "gina":
		bullets.append({
			"pos": Vector2(player.x, player.y - 18),
			"vel": Vector2(float(player.facing) * 210.0, -30.0),
			"gravity": 70.0, "damage": 48.0 if meme >= 100 else 36.0,
			"kind": "gina_special", "hostile": false, "life": 2.2
		})
	elif character_id == "nico":
		player.special_timer = 4.0
	elif character_id == "hackerino":
		for enemy in enemies:
			if absf(float(enemy.pos.x) - float(player.x)) <= 260.0:
				enemy.hp -= 24.0
		meme = minf(100.0, meme + 12.0)
		_check_dead_enemies()
	else:
		for id in players:
			var ally: Dictionary = players[id]
			if float(ally.hp) > 0.0 and absf(float(ally.x) - float(player.x)) <= 240.0:
				var ally_profile := CharacterRosterScript.profile(str(ally.get("character_id", "gina")))
				ally.hp = minf(float(ally_profile.max_hp), float(ally.hp) + 32.0)
				players[id] = ally
	players[local_player_id] = player

func _load_roster_animation_frames() -> void:
	var state_counts := {
		"idle": 4, "run": 8, "shoot": 6, "jump": 6,
		"hurt": 4, "ko": 6, "special": 6
	}
	for character_id in ["nico", "hackerino", "andonio"]:
		var character_frames := {}
		for state in state_counts:
			character_frames[state] = _load_animation_frames(
				"res://assets/generated/players/%s_%s" % [character_id, state],
				int(state_counts[state])
			)
		roster_animation_frames[character_id] = character_frames

func _load_animation_frames(directory: String, count: int) -> Array[Texture2D]:
	var result: Array[Texture2D] = []
	for index in range(1, count + 1):
		var texture := load("%s/frame_%02d.png" % [directory, index]) as Texture2D
		if texture != null:
			result.append(texture)
	return result

func _step_bullets(delta: float) -> void:
	for index in range(bullets.size() - 1, -1, -1):
		var bullet := bullets[index]
		bullet.vel.y += float(bullet.get("gravity", 0.0)) * delta
		bullet.pos += bullet.vel * delta
		bullet.life -= delta
		var hit := false
		for prop in props:
			var prop_width := float(prop.get("width", 32.0))
			var prop_height := float(prop.get("height", 30.0))
			if Rect2(Vector2(float(prop.x) - prop_width / 2.0, float(prop.y) - prop_height), Vector2(prop_width, prop_height + 2.0)).has_point(bullet.pos):
				prop.hp -= float(bullet.get("damage", 10.0))
				_burst(bullet.pos, Color("#e7d73a"))
				_play_sfx(SFX_ENEMY_HIT, -10.0)
				hit = true
				break
		if not hit and bool(bullet.get("hostile", false)):
			for id in players:
				var player: Dictionary = players[id]
				if Rect2(Vector2(float(player.x) - 10, float(player.y) - 38), Vector2(20, 42)).has_point(bullet.pos):
					player.hp = maxf(0, float(player.hp) - float(bullet.get("damage", 10.0)))
					players[id] = player
					hurt_until[str(player.get("name", "Gina"))] = elapsed + 0.24
					_play_sfx(SFX_PLAYER_HURT, -8.0)
					hit = true
					break
		elif not hit:
			for enemy in enemies:
				if Rect2(enemy.pos - Vector2(enemy.size.x / 2, enemy.size.y), enemy.size).has_point(bullet.pos):
					enemy.hp -= float(bullet.get("damage", 10.0))
					enemy_hit_until[str(enemy.name)] = elapsed + 0.12
					meme = minf(100, meme + 6)
					_burst(bullet.pos, Color("#ffe759"))
					_play_sfx(SFX_ENEMY_HIT, -8.0)
					hit = true
					break
		if bullet.life <= 0 or bullet.pos.y > FLOOR_Y + 28 or hit:
			bullets.remove_at(index)
	_check_dead_props()
	_check_dead_enemies()

func _check_dead_props() -> void:
	for index in range(props.size() - 1, -1, -1):
		if float(props[index].hp) <= 0:
			_remember_destroyed_prop(props[index])
			_burst(Vector2(float(props[index].x), float(props[index].y) - float(props[index].get("height", 30.0)) / 2.0), Color("#e7d73a"))
			_play_sfx(SFX_ENEMY_DOWN, -10.0)
			props.remove_at(index)

func _step_enemies(delta: float) -> void:
	var local: Dictionary = players.get(local_player_id, {})
	if local.is_empty():
		return
	for enemy in enemies:
		enemy.cooldown = maxf(0.0, float(enemy.cooldown) - delta)
		enemy.special_cooldown = maxf(0.0, float(enemy.special_cooldown) - delta)
		if enemy.kind == "boss":
			var previous_phase := int(enemy.phase)
			enemy.phase = 2 if float(enemy.hp) <= float(enemy.max_hp) / 2.0 else 1
			if previous_phase == 1 and int(enemy.phase) == 2:
				boss_phase_two_at = elapsed
				enemy.phase2_cycle = 0
				_play_sfx(SFX_BOSS_ALERT, -6.0)
		if float(enemy.get("charge_time", 0.0)) > 0:
			_step_ape_charge(enemy, delta)
			continue
		var distance: float = float(local.x) - float(enemy.pos.x)
		if str(enemy.pending_attack) != "none":
			enemy.telegraph = maxf(0.0, float(enemy.telegraph) - delta)
			if float(enemy.telegraph) <= 0:
				_execute_enemy_special(enemy, local)
			continue
		if enemy.kind != "normal" and float(enemy.special_cooldown) <= 0 and absf(distance) < 380:
			enemy.pending_attack = _choose_enemy_special(enemy)
			enemy.telegraph = 0.7 if enemy.pending_attack == "stamp" else (1.05 if enemy.pending_attack == "ape_charge" else 0.85)
			if enemy.pending_attack == "ape_charge":
				_play_sfx(SFX_APE_REV, -5.0)
			continue
		if absf(distance) < 250:
			enemy.pos.x += signf(distance) * enemy.speed * delta
		if absf(distance) < enemy.size.x / 2 + 10 and enemy.cooldown <= 0:
			local.hp = maxf(0, float(local.hp) - enemy.damage)
			hurt_until[str(local.get("name", "Gina"))] = elapsed + 0.24
			_play_sfx(SFX_PLAYER_HURT, -8.0)
			enemy.cooldown = 0.8
	players[local_player_id] = local
	if float(local.hp) <= 0:
		ended = true
		defeat_started_at = elapsed
		get_tree().create_timer(0.9).timeout.connect(func(): run_ended.emit(false))

func _choose_enemy_special(enemy: Dictionary) -> String:
	if enemy.kind == "miniboss":
		return "stamp"
	if enemy.kind == "boss" and int(enemy.phase) == 2:
		var cycle := int(enemy.phase2_cycle) % 3
		if cycle == 0:
			return "ape_charge"
		if cycle == 2:
			return "crate"
	return "scanner"

func _execute_enemy_special(enemy: Dictionary, target: Dictionary) -> void:
	var direction := signf(float(target.x) - float(enemy.pos.x))
	if direction == 0:
		direction = -1
	var attack := str(enemy.pending_attack)
	if attack == "stamp":
		_spawn_enemy_bullet(enemy, attack, Vector2(direction * 165, 0), 0, 12, 2.4, float(enemy.pos.y) - 11)
		enemy.special_cooldown = 3.6
	elif attack == "scanner":
		_spawn_enemy_bullet(enemy, "barcode", Vector2(direction * 220, 0), 0, 14, 2.0, float(enemy.pos.y) - 28)
		enemy.special_cooldown = 2.5 if int(enemy.phase) == 2 else 3.2
	elif attack == "crate":
		_spawn_enemy_bullet(enemy, attack, Vector2(direction * 115, -170), 390, 18, 2.6, float(enemy.pos.y) - 58)
		enemy.special_cooldown = 2.8
	elif attack == "ape_charge":
		enemy.charge_time = 0.85
		enemy.charge_direction = direction
		enemy.charge_hit_ids = []
		enemy.special_cooldown = 999.0
		_play_sfx(SFX_APE_HORN, -4.0)
	enemy.pending_attack = "none"
	enemy.telegraph = 0.0
	enemy.special_count = int(enemy.special_count) + 1
	if enemy.kind == "boss" and int(enemy.phase) == 2:
		enemy.phase2_cycle = int(enemy.phase2_cycle) + 1

func _step_ape_charge(enemy: Dictionary, delta: float) -> void:
	enemy.charge_time = maxf(0.0, float(enemy.charge_time) - delta)
	enemy.pos.x = clampf(float(enemy.pos.x) + float(enemy.charge_direction) * 360.0 * delta, 42.0, 918.0)
	for prop in props:
		if absf(float(prop.x) - float(enemy.pos.x)) <= 42.0 + float(prop.get("width", 32.0)) / 2.0:
			prop.hp = 0.0
	for id in players:
		var player: Dictionary = players[id]
		if enemy.charge_hit_ids.has(str(id)) or float(player.hp) <= 0:
			continue
		var overlaps := float(player.x) + 10.0 >= float(enemy.pos.x) - 42.0 \
			and float(player.x) - 10.0 <= float(enemy.pos.x) + 42.0 \
			and float(player.y) >= FLOOR_Y - 40.0 \
			and float(player.y) - 42.0 <= FLOOR_Y
		if not overlaps:
			continue
		player.hp = maxf(0.0, float(player.hp) - 24.0)
		player.x = clampf(float(player.x) + float(enemy.charge_direction) * 64.0, 18.0, 942.0)
		player.vy = -110.0
		players[id] = player
		enemy.charge_hit_ids.append(str(id))
		hurt_until[str(player.get("name", "Gina"))] = elapsed + 0.24
		_play_sfx(SFX_PLAYER_HURT, -8.0)
	_check_dead_props()
	if float(enemy.charge_time) <= 0.0 or float(enemy.pos.x) <= 42.0 or float(enemy.pos.x) >= 918.0:
		enemy.charge_time = 0.0
		enemy.special_cooldown = 4.2
		enemy.cooldown = 0.8
		enemy.charge_hit_ids = []
		_play_sfx(SFX_APE_SKID, -6.0)

func _spawn_enemy_bullet(enemy: Dictionary, kind: String, velocity: Vector2, gravity: float, damage: float, life: float, y: float) -> void:
	bullets.append({
		"pos": Vector2(float(enemy.pos.x), y), "vel": velocity, "gravity": gravity,
		"damage": damage, "kind": kind, "hostile": true, "life": life
	})

func _step_particles(delta: float) -> void:
	for index in range(particles.size() - 1, -1, -1):
		particles[index].life -= delta
		particles[index].pos += particles[index].vel * delta
		if particles[index].life <= 0:
			particles.remove_at(index)

func _step_defeated_enemies() -> void:
	for index in range(defeated_enemies.size() - 1, -1, -1):
		if elapsed - float(defeated_enemies[index].defeated_at) >= 0.85:
			defeated_enemies.remove_at(index)

func _check_dead_enemies() -> void:
	for index in range(enemies.size() - 1, -1, -1):
		if enemies[index].hp <= 0:
			meme = minf(100, meme + (25 if enemies[index].kind != "normal" else 10))
			_burst(enemies[index].pos - Vector2(0, 15), Color("#f75a5a"))
			_play_sfx(SFX_ENEMY_DOWN, -7.0)
			var defeated: Dictionary = enemies[index].duplicate(true)
			defeated.defeated_at = elapsed
			defeated_enemies.append(defeated)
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
	props = [
		_prop("crate-a", "lemon_crate", 335.0),
		_prop("stall-a", "market_stall", 545.0),
		_prop("crate-c", "lemon_crate", 790.0)
	]

func _enemy(name: String, pos: Vector2, kind: String, hp: float, size: Vector2, speed: float) -> Dictionary:
	return {
		"name": name, "pos": pos, "kind": kind, "hp": hp, "max_hp": hp, "size": size,
		"speed": speed, "damage": 8.0, "cooldown": 0.0,
		"special_cooldown": 2.2 if kind == "miniboss" else (3.2 if kind == "boss" else 999.0),
		"telegraph": 0.0, "pending_attack": "none", "phase": 1, "special_count": 0,
		"phase2_cycle": 0, "charge_time": 0.0, "charge_direction": 0.0, "charge_hit_ids": []
	}

func _new_player(pos: Vector2, character_id := "gina") -> Dictionary:
	var normalized := CharacterRosterScript.normalize(character_id)
	var profile := CharacterRosterScript.profile(normalized)
	return {
		"name": str(profile.name).capitalize(), "character_id": normalized,
		"x": pos.x, "y": pos.y, "vx": 0.0, "vy": 0.0,
		"hp": float(profile.max_hp), "facing": 1.0,
		"speed": float(profile.speed), "jump_speed": float(profile.jump_speed),
		"special_cooldown": 0.0, "special_timer": 0.0
	}

func _prop(id: String, kind: String, x: float) -> Dictionary:
	var market_stall := kind == "market_stall"
	var hp := 40.0 if market_stall else 20.0
	return {
		"id": id, "kind": kind, "x": x, "y": FLOOR_Y,
		"width": 72.0 if market_stall else 32.0,
		"height": 52.0 if market_stall else 30.0,
		"hp": hp, "max_hp": hp
	}

func _remember_destroyed_prop(prop: Dictionary) -> void:
	if str(prop.get("kind", "")) != "market_stall":
		return
	if broken_props.any(func(existing: Dictionary): return str(existing.id) == str(prop.id)):
		return
	broken_props.append(prop.duplicate(true))

func _burst(pos: Vector2, color: Color) -> void:
	for i in range(6):
		particles.append({"pos": pos, "vel": Vector2.from_angle(i * TAU / 6.0) * 45, "life": 0.35, "size": 2.0, "color": color})

func _start_music() -> void:
	if Settings.streamer_mode:
		return
	music_player = AudioStreamPlayer.new()
	music_player.stream = MUSIC_MARKET
	music_player.volume_db = Settings.music_volume_db
	music_player.finished.connect(func(): music_player.play())
	add_child(music_player)
	music_player.play()

func _play_sfx(stream: AudioStream, volume_db: float = -6.0) -> void:
	var player := AudioStreamPlayer.new()
	player.stream = stream
	player.volume_db = volume_db + Settings.sfx_gain_db
	player.finished.connect(player.queue_free)
	add_child(player)
	player.play()

func _on_snapshot(snapshot: Dictionary) -> void:
	var previous_enemy_hp: Dictionary = {}
	var previous_enemy_phase: Dictionary = {}
	var previous_enemy_attack: Dictionary = {}
	var previous_enemy_charge: Dictionary = {}
	for enemy in enemies:
		previous_enemy_hp[str(enemy.name)] = float(enemy.hp)
		previous_enemy_phase[str(enemy.name)] = int(enemy.get("phase", 1))
		previous_enemy_attack[str(enemy.name)] = str(enemy.get("pending_attack", "none"))
		previous_enemy_charge[str(enemy.name)] = float(enemy.get("charge_time", 0.0))
	var previous_props: Dictionary = {}
	for prop in props:
		previous_props[str(prop.id)] = prop.duplicate(true)
	var snapshot_player_ids: Array[String] = []
	for data in snapshot.get("players", []):
		var id := str(data.get("id", ""))
		snapshot_player_ids.append(id)
		var existed := players.has(id)
		var current: Dictionary = players.get(id, _new_player(Vector2(float(data.x), float(data.y)), str(data.get("characterId", "gina"))))
		var previous_hp := float(current.get("hp", 100))
		var authoritative := {
			"name": str(data.get("name", "Giocatore")),
			"character_id": CharacterRosterScript.normalize(str(data.get("characterId", "gina"))),
			"x": float(data.x), "y": float(data.y),
			"vx": float(data.get("vx", 0)), "vy": float(data.get("vy", 0)),
			"hp": float(data.get("hp", 100)), "facing": float(data.get("facing", 1)),
			"speed": float(data.get("speed", 105.0)), "jump_speed": float(data.get("jumpSpeed", 225.0)),
			"special_cooldown": float(data.get("specialCooldown", 0.0)),
			"special_timer": float(data.get("specialTimer", 0.0))
		}
		if float(authoritative.hp) < previous_hp:
			hurt_until[str(authoritative.name)] = elapsed + 0.24
		if id == local_player_id:
			var old_position := Vector2(float(current.x), float(current.y))
			var acknowledged_sequence := int(data.get("lastSeq", 0))
			for index in range(pending_inputs.size() - 1, -1, -1):
				if int(pending_inputs[index].seq) <= acknowledged_sequence:
					pending_inputs.remove_at(index)
			var reconciled: Dictionary = authoritative.duplicate(true)
			for pending in pending_inputs:
				reconciled = _simulate_player_motion(reconciled, pending, NET_DT)
			players[id] = reconciled
			if prediction_ready:
				local_render_offset += old_position - Vector2(float(reconciled.x), float(reconciled.y))
				if local_render_offset.length() > 64.0:
					local_render_offset = local_render_offset.normalized() * 64.0
			else:
				local_render_offset = Vector2.ZERO
			prediction_ready = true
		else:
			remote_targets[id] = authoritative.duplicate(true)
			if not existed:
				players[id] = authoritative.duplicate(true)
		if id == local_player_id and float(authoritative.hp) <= 0 and not ended:
			ended = true
			defeat_started_at = elapsed
			get_tree().create_timer(0.9).timeout.connect(func(): run_ended.emit(false))
	for id in players.keys():
		if id != local_player_id and not snapshot_player_ids.has(str(id)):
			players.erase(id)
			remote_targets.erase(id)
	enemies.clear()
	online_enemy_targets.clear()
	for data in snapshot.get("enemies", []):
		var kind := str(data.get("kind", "normal"))
		var enemy_id := str(data.get("id", "nemico"))
		if previous_enemy_hp.has(enemy_id) and float(data.hp) < float(previous_enemy_hp[enemy_id]):
			enemy_hit_until[enemy_id] = elapsed + 0.12
			_play_sfx(SFX_ENEMY_HIT, -8.0)
		var size := Vector2(58, 58) if kind == "boss" else (Vector2(30, 36) if kind == "miniboss" else Vector2(18, 24))
		var phase := int(data.get("phase", 1))
		if kind == "boss" and phase == 2 and int(previous_enemy_phase.get(enemy_id, 1)) == 1:
			boss_phase_two_at = elapsed
			_play_sfx(SFX_BOSS_ALERT, -6.0)
		var pending_attack := str(data.get("pendingAttack", "none"))
		var charge_time := float(data.get("chargeTime", 0.0))
		if pending_attack == "ape_charge" and str(previous_enemy_attack.get(enemy_id, "none")) != "ape_charge":
			_play_sfx(SFX_APE_REV, -5.0)
		if charge_time > 0.0 and float(previous_enemy_charge.get(enemy_id, 0.0)) <= 0.0:
			_play_sfx(SFX_APE_HORN, -4.0)
		if charge_time <= 0.0 and float(previous_enemy_charge.get(enemy_id, 0.0)) > 0.0:
			_play_sfx(SFX_APE_SKID, -6.0)
		var snapshot_enemy := {
			"name": enemy_id, "pos": Vector2(float(data.x), float(data.y)),
			"kind": kind, "hp": float(data.hp), "max_hp": float(data.maxHp), "size": size,
			"speed": 0.0, "damage": 0.0, "cooldown": float(data.get("cooldown", 0.0)),
			"special_cooldown": float(data.get("specialCooldown", 0.0)),
			"telegraph": float(data.get("telegraph", 0.0)),
			"pending_attack": pending_attack,
			"phase": phase, "special_count": int(data.get("specialCount", 0)),
			"phase2_cycle": int(data.get("phase2Cycle", 0)),
			"charge_time": charge_time, "charge_direction": float(data.get("chargeDirection", 0.0)),
			"charge_hit_ids": []
		}
		enemies.append(snapshot_enemy)
		online_enemy_targets[enemy_id] = snapshot_enemy.pos
	bullets.clear()
	for data in snapshot.get("bullets", []):
		bullets.append({
			"pos": Vector2(float(data.x), float(data.y)),
			"vel": Vector2(float(data.vx), float(data.vy)),
			"gravity": float(data.get("gravity", 0.0)), "damage": float(data.get("damage", 10.0)),
			"kind": str(data.get("kind", "lemon")),
			"hostile": str(data.get("ownerId", "")).begins_with("enemy:"), "life": float(data.life)
		})
	props.clear()
	if snapshot.has("props"):
		for data in snapshot.get("props", []):
			var prop_id := str(data.get("id", "prop"))
			var previous: Dictionary = previous_props.get(prop_id, {})
			if not previous.is_empty() and float(data.hp) < float(previous.hp):
				_burst(Vector2(float(data.x), float(data.y) - 14), Color("#e7d73a"))
				_play_sfx(SFX_ENEMY_HIT, -10.0)
			props.append({
				"id": prop_id, "kind": str(data.get("kind", "lemon_crate")),
				"x": float(data.x), "y": float(data.y),
				"width": float(data.get("width", 32.0)), "height": float(data.get("height", 30.0)),
				"hp": float(data.hp), "max_hp": float(data.maxHp)
			})
		for prop_id in previous_props:
			if not props.any(func(prop: Dictionary): return str(prop.id) == str(prop_id)):
				var destroyed: Dictionary = previous_props[prop_id]
				_remember_destroyed_prop(destroyed)
				_burst(Vector2(float(destroyed.x), float(destroyed.y) - float(destroyed.get("height", 30.0)) / 2.0), Color("#e7d73a"))
				_play_sfx(SFX_ENEMY_DOWN, -10.0)
	meme = float(snapshot.get("meme", 0))
	if enemies.is_empty() and not ended:
		ended = true
		get_tree().create_timer(0.8).timeout.connect(func(): run_ended.emit(true))
