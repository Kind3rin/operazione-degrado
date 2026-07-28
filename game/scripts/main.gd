extends Node

const BG := Color("#0b1020")
const PANEL := Color("#171d33")
const LIME := Color("#d8ef43")
var network: NetworkClient
var arena: Arena
var ui := Control.new()
var status_label := Label.new()
var code_edit := LineEdit.new()
var menu_box := VBoxContainer.new()
var title_label := Label.new()

func _ready() -> void:
	network = NetworkClient.new()
	add_child(network)
	network.connected.connect(func(): _set_status("Server sveglio. Preparo la stanza…"))
	network.room_ready.connect(_on_room_ready)
	network.failed.connect(_on_network_failed)
	network.host_left.connect(func(): _on_network_failed("L'host ha lasciato la partita."))
	_build_menu()

func _build_menu() -> void:
	if is_instance_valid(arena):
		arena.queue_free()
	ui = Control.new()
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(ui)
	var background := ColorRect.new()
	background.color = BG
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.add_child(background)
	var stripe := ColorRect.new()
	stripe.color = LIME
	stripe.position = Vector2(0, 0)
	stripe.size = Vector2(480, 5)
	ui.add_child(stripe)
	menu_box = VBoxContainer.new()
	menu_box.position = Vector2(100, 38)
	menu_box.size = Vector2(280, 200)
	menu_box.add_theme_constant_override("separation", 7)
	ui.add_child(menu_box)
	title_label = Label.new()
	title_label.text = "OPERAZIONE\nDEGRADO"
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.add_theme_font_size_override("font_size", 28)
	title_label.add_theme_color_override("font_color", LIME)
	menu_box.add_child(title_label)
	var subtitle := Label.new()
	subtitle.text = "MISSIONE 01 · IL MERCATO DEI LIMONI"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 9)
	menu_box.add_child(subtitle)
	menu_box.add_child(_button("GIOCA DA SOLO", _start_solo))
	menu_box.add_child(_button("CREA STANZA ONLINE", _create_room))
	var join_row := HBoxContainer.new()
	code_edit = LineEdit.new()
	code_edit.placeholder_text = "CODICE"
	code_edit.max_length = 6
	code_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	join_row.add_child(code_edit)
	join_row.add_child(_button("ENTRA", _join_room))
	menu_box.add_child(join_row)
	status_label = Label.new()
	status_label.text = "A/D muovi · SPAZIO salta · J/mouse spara"
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_label.add_theme_font_size_override("font_size", 9)
	menu_box.add_child(status_label)

func _button(text: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size.y = 28
	button.pressed.connect(callback)
	return button

func _start_solo() -> void:
	_start_game(false, "solo")

func _create_room() -> void:
	_lock_menu()
	_set_status("Risveglio il server gratuito: può servire circa un minuto…")
	network.create_room()

func _join_room() -> void:
	var code := code_edit.text.strip_edges().to_upper()
	if code.length() != 5:
		_set_status("Il codice stanza deve avere 5 caratteri.")
		return
	_lock_menu()
	_set_status("Contatto il server e cerco la stanza…")
	network.join_room(code)

func _on_room_ready(code: String, player_id: String, is_host: bool) -> void:
	if is_host:
		_unlock_menu()
		_set_status("Stanza %s creata. Condividi il codice; puoi iniziare ora." % code)
		title_label.text = "STANZA %s" % code
		var start := _button("AVVIA PARTITA", func(): _start_game(true, player_id))
		menu_box.add_child(start)
	else:
		_start_game(true, player_id)

func _start_game(is_online: bool, player_id: String) -> void:
	ui.queue_free()
	arena = Arena.new()
	add_child(arena)
	arena.setup(is_online, player_id, network)
	arena.run_ended.connect(_on_run_ended)

func _on_run_ended(victory: bool) -> void:
	var overlay := ColorRect.new()
	overlay.color = Color("#0b1020dd")
	overlay.position = Vector2(70, 85)
	overlay.size = Vector2(340, 100)
	arena.add_child(overlay)
	var label := Label.new()
	label.text = "MISSIONE COMPLETATA" if victory else "ACCOUNT DEFINITIVAMENTE SOSPESO"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.position = Vector2(0, 18)
	label.size = Vector2(340, 28)
	label.add_theme_font_size_override("font_size", 16)
	overlay.add_child(label)
	var back := _button("TORNA ALLA LOBBY", func():
		network.close()
		arena.queue_free()
		call_deferred("_build_menu")
	)
	back.position = Vector2(80, 55)
	back.size = Vector2(180, 30)
	overlay.add_child(back)

func _on_network_failed(message: String) -> void:
	_set_status(message)
	_unlock_menu()
	if is_instance_valid(arena):
		network.close()
		arena.queue_free()
		call_deferred("_build_menu")

func _set_status(message: String) -> void:
	if is_instance_valid(status_label):
		status_label.text = message

func _lock_menu() -> void:
	for child in menu_box.get_children():
		if child is Button or child is LineEdit:
			child.disabled = true
		elif child is HBoxContainer:
			for nested in child.get_children():
				if nested is Button or nested is LineEdit:
					nested.disabled = true

func _unlock_menu() -> void:
	for child in menu_box.get_children():
		if child is Button or child is LineEdit:
			child.disabled = false
		elif child is HBoxContainer:
			for nested in child.get_children():
				if nested is Button or nested is LineEdit:
					nested.disabled = false
