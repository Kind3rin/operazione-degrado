extends SceneTree

const NetworkClientScript := preload("res://scripts/network_client.gd")
const TIMEOUT_SECONDS := 12.0

var role := ""
var room_file := ""
var result_file := ""
var client: NetworkClient
var room_code := ""
var player_id := ""
var joined_as_host := false
var latest_snapshot: Dictionary = {}
var failure := ""
var character_id := ""

func _initialize() -> void:
	var args := _parse_args()
	role = str(args.get("role", ""))
	room_file = str(args.get("room-file", ""))
	result_file = str(args.get("result-file", ""))
	if role not in ["host", "guest"] or room_file.is_empty() or result_file.is_empty():
		_finish(false, "Argomenti E2E mancanti")
		return
	call_deferred("_run")

func _run() -> void:
	client = NetworkClientScript.new()
	root.add_child(client)
	client.room_ready.connect(_on_room_ready)
	client.snapshot_received.connect(_on_snapshot)
	client.failed.connect(_on_failed)
	character_id = "nico" if role == "host" else "hackerino"

	if role == "host":
		client.create_room(character_id)
		if not await _wait_until(func(): return not room_code.is_empty() or not failure.is_empty()):
			_finish(false, "Timeout creazione stanza")
			return
		if not failure.is_empty():
			_finish(false, failure)
			return
		if not joined_as_host:
			_finish(false, "Il creatore non risulta host")
			return
		_write_text(room_file, room_code)
	else:
		if not await _wait_until(func(): return FileAccess.file_exists(room_file)):
			_finish(false, "Timeout lettura codice stanza")
			return
		var room_reader := FileAccess.open(room_file, FileAccess.READ)
		if room_reader == null:
			_finish(false, "Codice stanza non leggibile")
			return
		var code := room_reader.get_as_text().strip_edges()
		room_reader.close()
		client.join_room(code, character_id)
		if not await _wait_until(func(): return not room_code.is_empty() or not failure.is_empty()):
			_finish(false, "Timeout ingresso stanza")
			return
		if not failure.is_empty():
			_finish(false, failure)
			return
		if joined_as_host:
			_finish(false, "Il guest risulta host")
			return

	if not await _wait_until(_snapshot_is_complete):
		_finish(false, "Timeout snapshot a due giocatori")
		return

	var stall := _market_stall()
	if stall.is_empty() or int(stall.get("width", 0)) != 72 or int(stall.get("height", 0)) != 52:
		_finish(false, "Prop autorevole market_stall assente o malformato")
		return
	if not _boss_has_combat_state():
		_finish(false, "Stato combattimento boss assente")
		return
	if not _roster_is_synchronized():
		_finish(false, "Roster host/guest non sincronizzato")
		return

	if role == "host":
		var start_x := _player_x()
		for _tick in range(20):
			client.send_input(false, true, false, false, false, Vector2.RIGHT)
			await create_timer(0.04).timeout
		client.send_input(false, false, false, false, false, Vector2.RIGHT)
		if not await _wait_until(func(): return _player_x() > start_x + 10.0):
			_finish(false, "Input host non simulato dal server")
			return
		if _player_last_sequence() <= 0:
			_finish(false, "Ack sequenza input assente")
			return

	_finish(true, "OK %s room=%s players=2" % [role, room_code])

func _parse_args() -> Dictionary:
	var parsed := {}
	for argument in OS.get_cmdline_user_args():
		if not argument.begins_with("--") or not argument.contains("="):
			continue
		var parts := argument.trim_prefix("--").split("=", true, 1)
		parsed[parts[0]] = parts[1]
	return parsed

func _wait_until(predicate: Callable) -> bool:
	var deadline := Time.get_ticks_msec() + int(TIMEOUT_SECONDS * 1000.0)
	while Time.get_ticks_msec() < deadline:
		if predicate.call():
			return true
		await process_frame
	return predicate.call()

func _snapshot_is_complete() -> bool:
	return latest_snapshot.get("players", []).size() == 2 \
		and latest_snapshot.get("enemies", []).size() == 6 \
		and latest_snapshot.get("props", []).size() == 3

func _market_stall() -> Dictionary:
	for prop in latest_snapshot.get("props", []):
		if str(prop.get("kind", "")) == "market_stall":
			return prop
	return {}

func _boss_has_combat_state() -> bool:
	for enemy in latest_snapshot.get("enemies", []):
		if str(enemy.get("kind", "")) == "boss":
			return enemy.has("pendingAttack") and enemy.has("phase") \
				and enemy.has("phase2Cycle") and enemy.has("chargeTime")
	return false

func _roster_is_synchronized() -> bool:
	var ids: Array[String] = []
	for player in latest_snapshot.get("players", []):
		ids.append(str(player.get("characterId", "")))
	ids.sort()
	return ids == ["hackerino", "nico"]

func _player_x() -> float:
	for player in latest_snapshot.get("players", []):
		if str(player.get("id", "")) == player_id:
			return float(player.get("x", 0.0))
	return 0.0

func _player_last_sequence() -> int:
	for player in latest_snapshot.get("players", []):
		if str(player.get("id", "")) == player_id:
			return int(player.get("lastSeq", 0))
	return 0

func _on_room_ready(code: String, id: String, is_host: bool) -> void:
	room_code = code
	player_id = id
	joined_as_host = is_host

func _on_snapshot(snapshot: Dictionary) -> void:
	latest_snapshot = snapshot

func _on_failed(message: String) -> void:
	failure = message

func _write_text(path: String, content: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		failure = "Impossibile scrivere %s" % path
		return
	file.store_string(content)
	file.close()

func _finish(success: bool, message: String) -> void:
	if not result_file.is_empty():
		_write_text(result_file, message)
	if client != null:
		client.close()
	if success:
		print(message)
		quit(0)
	else:
		printerr("E2E_FAIL: %s" % message)
		quit(1)
