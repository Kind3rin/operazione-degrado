class_name NetworkClient
extends Node

signal connected
signal room_ready(code: String, player_id: String, is_host: bool)
signal snapshot_received(snapshot: Dictionary)
signal player_joined
signal failed(message: String)
signal host_left

const PROTOCOL_VERSION := 3
const DEFAULT_SERVER := "wss://operazione-degrado-server.onrender.com/ws"
var socket := WebSocketPeer.new()
var status := WebSocketPeer.STATE_CLOSED
var request_after_connect: Dictionary = {}
var player_id := ""
var sequence := 0
var reconnect_attempts := 0
var reconnect_payload: Dictionary = {}
var server_url := DEFAULT_SERVER

func _ready() -> void:
	server_url = _server_from_query()
	set_process(false)

func create_room(character_id := "gina") -> void:
	_open({"v": PROTOCOL_VERSION, "type": "create_room", "characterId": character_id})

func join_room(code: String, character_id := "gina") -> void:
	_open({"v": PROTOCOL_VERSION, "type": "join_room", "code": code, "characterId": character_id})

func send_input(left: bool, right: bool, jump: bool, shoot: bool, special: bool, aim: Vector2) -> int:
	if status != WebSocketPeer.STATE_OPEN:
		return 0
	sequence += 1
	_send({
		"v": PROTOCOL_VERSION, "type": "input", "seq": sequence,
		"left": left, "right": right, "jump": jump, "shoot": shoot, "special": special,
		"aimX": aim.x, "aimY": aim.y
	})
	return sequence

func close() -> void:
	reconnect_attempts = 3
	if status == WebSocketPeer.STATE_OPEN:
		socket.close(1000, "Leaving")
	set_process(false)

func _open(payload: Dictionary) -> void:
	request_after_connect = payload
	reconnect_payload = payload
	reconnect_attempts = 0
	socket = WebSocketPeer.new()
	var error := socket.connect_to_url(server_url)
	if error != OK:
		failed.emit("Server non raggiungibile.")
		return
	status = WebSocketPeer.STATE_CONNECTING
	set_process(true)

func _process(_delta: float) -> void:
	socket.poll()
	var next_status := socket.get_ready_state()
	if next_status == WebSocketPeer.STATE_OPEN:
		if status != next_status:
			status = next_status
			connected.emit()
			_send(request_after_connect)
		while socket.get_available_packet_count() > 0:
			_receive(socket.get_packet().get_string_from_utf8())
	elif next_status == WebSocketPeer.STATE_CLOSED and status != WebSocketPeer.STATE_CLOSED:
		status = next_status
		set_process(false)
		if reconnect_attempts < 2 and not reconnect_payload.is_empty():
			reconnect_attempts += 1
			get_tree().create_timer(float(reconnect_attempts)).timeout.connect(
				func(): _open(reconnect_payload)
			)
		else:
			failed.emit("Connessione terminata. Torno alla lobby.")

func _receive(raw: String) -> void:
	var data = JSON.parse_string(raw)
	if not data is Dictionary:
		return
	match data.get("type", ""):
		"room_created":
			player_id = str(data.playerId)
			room_ready.emit(str(data.code), player_id, true)
		"room_joined":
			player_id = str(data.playerId)
			room_ready.emit(str(data.code), player_id, false)
		"snapshot":
			snapshot_received.emit(data)
		"event":
			if data.get("event") == "player_joined":
				player_joined.emit()
			elif data.get("event") == "host_left":
				host_left.emit()
		"error":
			var message := "Stanza non disponibile." if data.get("code") == "ROOM_UNAVAILABLE" else "Messaggio rifiutato dal server."
			failed.emit(message)

func _send(payload: Dictionary) -> void:
	socket.send_text(JSON.stringify(payload))

func _server_from_query() -> String:
	if OS.has_feature("web"):
		var query := JavaScriptBridge.eval("window.location.search", true) as String
		for part in query.trim_prefix("?").split("&"):
			if part.begins_with("server="):
				return part.trim_prefix("server=").uri_decode()
	return OS.get_environment("OPERAZIONE_DEGRADO_SERVER") if OS.has_environment("OPERAZIONE_DEGRADO_SERVER") else DEFAULT_SERVER
