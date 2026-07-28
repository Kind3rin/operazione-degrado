extends Node

const AUBERGINE := Color("#24172d")
const CREAM := Color("#f5dda7")
const LEMON := Color("#e7d73a")
const TOMATO := Color("#d9573f")
const PETROL := Color("#23666d")
const INK := Color("#160f1c")
const MARKET_BG := preload("res://assets/generated/market_style_proof.png")
const GINA_IDLE := preload("res://assets/generated/gina_idle_east_v2.png")
const FONT_DISPLAY := preload("res://assets/fonts/Jersey10-Regular.ttf")
const FONT_UI := preload("res://assets/fonts/Silkscreen-Regular.ttf")
const SFX_UI_CONFIRM := preload("res://assets/audio/ui_confirm.wav")
const CharacterRosterScript := preload("res://scripts/character_roster.gd")

var network: NetworkClient
var arena: Arena
var ui := Control.new()
var status_label := Label.new()
var code_edit := LineEdit.new()
var menu_box := VBoxContainer.new()
var title_label := Label.new()
var hero_portrait: TextureRect
var agent_button: Button
var selected_character_id := "gina"

func _ready() -> void:
	network = NetworkClient.new()
	add_child(network)
	network.connected.connect(func(): _set_status("SERVER SVEGLIO · PREPARO LA STANZA"))
	network.room_ready.connect(_on_room_ready)
	network.failed.connect(_on_network_failed)
	network.host_left.connect(func(): _on_network_failed("L'HOST HA LASCIATO LA PARTITA"))
	if OS.has_environment("CAPTURE_CHARACTER"):
		selected_character_id = CharacterRosterScript.normalize(OS.get_environment("CAPTURE_CHARACTER"))
	_build_menu()
	if OS.has_environment("SMOKE_TEST"):
		call_deferred("_smoke_exit")
	elif OS.has_environment("ROSTER_SMOKE_TEST"):
		_start_solo()
		call_deferred("_roster_smoke_exit")
	elif OS.has_environment("CAPTURE_PROJECTILE"):
		_start_solo()
		var player: Dictionary = arena.players[arena.local_player_id]
		player.x = 650.0
		arena.players[arena.local_player_id] = player
		call_deferred("_capture_projectile")
	elif OS.has_environment("CAPTURE_OPTIONS"):
		_show_options()
		call_deferred("_capture_view", "CAPTURE_OPTIONS")
	elif OS.has_environment("CAPTURE_SPECIAL"):
		_start_solo()
		var player: Dictionary = arena.players[arena.local_player_id]
		player.x = 650.0
		arena.players[arena.local_player_id] = player
		call_deferred("_capture_special")
	elif OS.has_environment("CAPTURE_ARENA"):
		_start_solo()
		call_deferred("_capture_view", "CAPTURE_ARENA")
	elif OS.has_environment("CAPTURE_MENU"):
		call_deferred("_capture_view", "CAPTURE_MENU")

func _smoke_exit() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	get_tree().quit()

func _roster_smoke_exit() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	if not is_instance_valid(arena) or arena.roster_animation_frames.size() != 3:
		push_error("Roster animations non caricate")
		get_tree().quit(1)
		return
	print("ROSTER_SMOKE_OK %s" % selected_character_id)
	get_tree().quit()

func _capture_view(environment_key: String) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var target := OS.get_environment(environment_key)
	var error := get_viewport().get_texture().get_image().save_png(target)
	if error != OK:
		push_error("Impossibile salvare l'anteprima: %s" % error_string(error))
	get_tree().quit()

func _capture_special() -> void:
	await get_tree().create_timer(2.45).timeout
	await _capture_view("CAPTURE_SPECIAL")

func _capture_projectile() -> void:
	await get_tree().create_timer(3.0).timeout
	await _capture_view("CAPTURE_PROJECTILE")

func _build_menu() -> void:
	if is_instance_valid(arena):
		arena.queue_free()
	ui = Control.new()
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(ui)

	var background := TextureRect.new()
	background.texture = MARKET_BG
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(background)

	var shade := ColorRect.new()
	shade.color = Color(0.07, 0.035, 0.08, 0.42)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(shade)

	var top_rule := ColorRect.new()
	top_rule.color = LEMON
	top_rule.position = Vector2(0, 0)
	top_rule.size = Vector2(480, 4)
	ui.add_child(top_rule)

	var archive_tag := Label.new()
	archive_tag.text = "ARCHIVIO NAZIONALE DEL DEGRADO"
	archive_tag.position = Vector2(16, 13)
	archive_tag.size = Vector2(240, 16)
	archive_tag.add_theme_font_override("font", FONT_UI)
	archive_tag.add_theme_font_size_override("font_size", 7)
	archive_tag.add_theme_color_override("font_color", CREAM)
	ui.add_child(archive_tag)

	title_label = Label.new()
	title_label.text = "OPERAZIONE\nDEGRADO"
	title_label.position = Vector2(15, 28)
	title_label.size = Vector2(250, 76)
	title_label.add_theme_font_override("font", FONT_DISPLAY)
	title_label.add_theme_font_size_override("font_size", 37)
	title_label.add_theme_color_override("font_color", LEMON)
	title_label.add_theme_color_override("font_shadow_color", INK)
	title_label.add_theme_constant_override("shadow_offset_x", 2)
	title_label.add_theme_constant_override("shadow_offset_y", 2)
	ui.add_child(title_label)

	var mission := Label.new()
	mission.text = "MISSIONE 01 / IL MERCATO DEI LIMONI"
	mission.position = Vector2(17, 106)
	mission.size = Vector2(248, 18)
	mission.add_theme_font_override("font", FONT_UI)
	mission.add_theme_font_size_override("font_size", 7)
	mission.add_theme_color_override("font_color", CREAM)
	ui.add_child(mission)

	hero_portrait = TextureRect.new()
	hero_portrait.texture = CharacterRosterScript.portrait(selected_character_id)
	hero_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hero_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	hero_portrait.position = Vector2(151, 116)
	hero_portrait.size = Vector2(124, 124)
	hero_portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hero_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(hero_portrait)

	var panel := PanelContainer.new()
	panel.position = Vector2(281, 20)
	panel.size = Vector2(183, 221)
	panel.add_theme_stylebox_override("panel", _panel_style())
	ui.add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 11)
	margin.add_theme_constant_override("margin_right", 11)
	margin.add_theme_constant_override("margin_top", 11)
	margin.add_theme_constant_override("margin_bottom", 10)
	panel.add_child(margin)

	menu_box = VBoxContainer.new()
	menu_box.add_theme_constant_override("separation", 6)
	margin.add_child(menu_box)

	var prompt := Label.new()
	prompt.text = "COME VUOI ENTRARE?"
	prompt.add_theme_font_override("font", FONT_UI)
	prompt.add_theme_font_size_override("font_size", 7)
	prompt.add_theme_color_override("font_color", CREAM)
	menu_box.add_child(prompt)
	agent_button = _button("", _show_character_select)
	_refresh_agent_button()
	menu_box.add_child(agent_button)
	menu_box.add_child(_button("GIOCA DA SOLO", _start_solo, true))
	menu_box.add_child(_button("CREA STANZA", _create_room))

	var divider := HSeparator.new()
	divider.add_theme_constant_override("separation", 2)
	divider.add_theme_stylebox_override("separator", _line_style())
	menu_box.add_child(divider)

	var join_label := Label.new()
	join_label.text = "HAI UN CODICE?"
	join_label.add_theme_font_override("font", FONT_UI)
	join_label.add_theme_font_size_override("font_size", 7)
	join_label.add_theme_color_override("font_color", CREAM)
	menu_box.add_child(join_label)

	var join_row := HBoxContainer.new()
	join_row.add_theme_constant_override("separation", 5)
	code_edit = LineEdit.new()
	code_edit.placeholder_text = "-----"
	code_edit.max_length = 5
	code_edit.alignment = HORIZONTAL_ALIGNMENT_CENTER
	code_edit.custom_minimum_size = Vector2(102, 29)
	code_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	code_edit.add_theme_font_override("font", FONT_UI)
	code_edit.add_theme_font_size_override("font_size", 10)
	code_edit.add_theme_color_override("font_color", LEMON)
	code_edit.add_theme_color_override("font_placeholder_color", Color(CREAM, 0.5))
	code_edit.add_theme_stylebox_override("normal", _input_style())
	code_edit.add_theme_stylebox_override("focus", _input_style(true))
	join_row.add_child(code_edit)
	var join_button := _button("ENTRA", _join_room)
	join_button.custom_minimum_size = Vector2(50, 29)
	join_row.add_child(join_button)
	menu_box.add_child(join_row)

	var controls := Label.new()
	controls.text = "A/D MUOVI · SPAZIO SALTA\nJ SPARA · K SPECIALE"
	controls.add_theme_font_override("font", FONT_UI)
	controls.add_theme_font_size_override("font_size", 6)
	controls.add_theme_color_override("font_color", Color(CREAM, 0.78))
	controls.add_theme_constant_override("line_spacing", 2)
	menu_box.add_child(controls)

	var options_button := _button("OPZIONI", _show_options)
	options_button.position = Vector2(402, 5)
	options_button.size = Vector2(64, 20)
	options_button.custom_minimum_size = Vector2(64, 20)
	options_button.add_theme_font_size_override("font_size", 6)
	ui.add_child(options_button)

	status_label = Label.new()
	status_label.text = "SERVER ONLINE · NESSUN ACCOUNT RICHIESTO"
	status_label.position = Vector2(14, 247)
	status_label.size = Vector2(452, 15)
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.add_theme_font_override("font", FONT_UI)
	status_label.add_theme_font_size_override("font_size", 6)
	status_label.add_theme_color_override("font_color", CREAM)
	status_label.add_theme_stylebox_override("normal", _status_style())
	ui.add_child(status_label)

func _button(text: String, callback: Callable, primary := false) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size.y = 30
	button.add_theme_font_override("font", FONT_UI)
	button.add_theme_font_size_override("font_size", 8)
	button.add_theme_color_override("font_color", INK if primary else CREAM)
	button.add_theme_color_override("font_hover_color", INK)
	button.add_theme_color_override("font_pressed_color", CREAM)
	button.add_theme_stylebox_override("normal", _button_style(primary))
	button.add_theme_stylebox_override("hover", _button_style(true))
	button.add_theme_stylebox_override("pressed", _button_style(false, true))
	button.add_theme_stylebox_override("focus", _button_style(primary, false, true))
	button.pressed.connect(func():
		_play_ui_confirm()
		callback.call()
	)
	return button

func _play_ui_confirm() -> void:
	var player := AudioStreamPlayer.new()
	player.stream = SFX_UI_CONFIRM
	player.volume_db = -8.0 + Settings.sfx_gain_db
	player.finished.connect(player.queue_free)
	add_child(player)
	player.play()

func _refresh_agent_button() -> void:
	if not is_instance_valid(agent_button):
		return
	var profile := CharacterRosterScript.profile(selected_character_id)
	agent_button.text = "AGENTE / %s" % str(profile.name)
	if is_instance_valid(hero_portrait):
		hero_portrait.texture = CharacterRosterScript.portrait(selected_character_id)

func _show_character_select() -> void:
	var overlay := Control.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.add_child(overlay)
	var shade := ColorRect.new()
	shade.color = Color(INK, 0.88)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(shade)
	var panel := PanelContainer.new()
	panel.position = Vector2(14, 12)
	panel.size = Vector2(452, 246)
	panel.add_theme_stylebox_override("panel", _panel_style())
	overlay.add_child(panel)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 12)
	margin.add_theme_constant_override("margin_right", 12)
	margin.add_theme_constant_override("margin_top", 9)
	margin.add_theme_constant_override("margin_bottom", 9)
	panel.add_child(margin)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	margin.add_child(box)
	var heading := Label.new()
	heading.text = "SCEGLI L'AGENTE"
	heading.add_theme_font_override("font", FONT_DISPLAY)
	heading.add_theme_font_size_override("font_size", 23)
	heading.add_theme_color_override("font_color", LEMON)
	box.add_child(heading)
	var hint := Label.new()
	hint.text = "OGNI AGENTE CAMBIA VELOCITÀ, RESISTENZA E ARMA"
	hint.add_theme_font_override("font", FONT_UI)
	hint.add_theme_font_size_override("font_size", 6)
	hint.add_theme_color_override("font_color", CREAM)
	box.add_child(hint)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	box.add_child(grid)
	for character_id in CharacterRosterScript.IDS:
		var card_character_id := str(character_id)
		var profile := CharacterRosterScript.profile(card_character_id)
		var card := Button.new()
		card.custom_minimum_size = Vector2(207, 70)
		card.text = "%s\n%s · %s\nHP %d  VEL %d" % [
			profile.name, profile.role, profile.weapon,
			int(profile.max_hp), int(profile.speed)
		]
		card.icon = CharacterRosterScript.portrait(card_character_id)
		card.icon_max_width = 54
		card.expand_icon = true
		card.alignment = HORIZONTAL_ALIGNMENT_LEFT
		card.add_theme_font_override("font", FONT_UI)
		card.add_theme_font_size_override("font_size", 6)
		card.add_theme_color_override("font_color", INK if card_character_id == selected_character_id else CREAM)
		card.add_theme_stylebox_override("normal", _button_style(card_character_id == selected_character_id))
		card.add_theme_stylebox_override("hover", _button_style(true))
		card.add_theme_stylebox_override("focus", _button_style(card_character_id == selected_character_id, false, true))
		card.pressed.connect(_select_character.bind(card_character_id, overlay))
		grid.add_child(card)
	box.add_child(_button("ANNULLA", overlay.queue_free))

func _select_character(character_id: String, overlay: Control) -> void:
	selected_character_id = CharacterRosterScript.normalize(character_id)
	_refresh_agent_button()
	_play_ui_confirm()
	overlay.queue_free()

func _show_options() -> void:
	var overlay := Control.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.add_child(overlay)

	var shade := ColorRect.new()
	shade.color = Color(INK, 0.78)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(shade)

	var panel := PanelContainer.new()
	panel.position = Vector2(88, 25)
	panel.size = Vector2(304, 220)
	panel.add_theme_stylebox_override("panel", _panel_style())
	overlay.add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_bottom", 12)
	panel.add_child(margin)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	margin.add_child(box)

	var heading := Label.new()
	heading.text = "AUDIO E ACCESSIBILITÀ"
	heading.add_theme_font_override("font", FONT_DISPLAY)
	heading.add_theme_font_size_override("font_size", 22)
	heading.add_theme_color_override("font_color", LEMON)
	box.add_child(heading)

	box.add_child(_slider_row("MUSICA", Settings.music_volume_db, -40.0, 0.0, Settings.set_music_volume))
	box.add_child(_slider_row("EFFETTI", Settings.sfx_gain_db, -24.0, 6.0, Settings.set_sfx_gain))

	var streamer := _check_option("MODALITÀ STREAMER / MUSICA OFF", Settings.streamer_mode)
	streamer.toggled.connect(Settings.set_streamer_mode)
	box.add_child(streamer)

	var flashes := _check_option("FLASH RIDOTTI", Settings.reduced_flashes)
	flashes.toggled.connect(Settings.set_reduced_flashes)
	box.add_child(flashes)

	var note := Label.new()
	note.text = "LE IMPOSTAZIONI RESTANO SU QUESTO DISPOSITIVO"
	note.add_theme_font_override("font", FONT_UI)
	note.add_theme_font_size_override("font_size", 6)
	note.add_theme_color_override("font_color", Color(CREAM, 0.7))
	box.add_child(note)

	box.add_child(_button("CHIUDI", overlay.queue_free, true))

func _slider_row(label_text: String, value: float, minimum: float, maximum: float, callback: Callable) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	var label := Label.new()
	label.text = label_text
	label.custom_minimum_size.x = 74
	label.add_theme_font_override("font", FONT_UI)
	label.add_theme_font_size_override("font_size", 7)
	label.add_theme_color_override("font_color", CREAM)
	row.add_child(label)
	var slider := HSlider.new()
	slider.min_value = minimum
	slider.max_value = maximum
	slider.step = 1.0
	slider.value = value
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.value_changed.connect(callback)
	row.add_child(slider)
	return row

func _check_option(label_text: String, enabled: bool) -> CheckButton:
	var check := CheckButton.new()
	check.text = label_text
	check.button_pressed = enabled
	check.add_theme_font_override("font", FONT_UI)
	check.add_theme_font_size_override("font_size", 7)
	check.add_theme_color_override("font_color", CREAM)
	return check

func _panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(AUBERGINE, 0.95)
	style.border_color = CREAM
	style.set_border_width_all(2)
	style.corner_radius_top_left = 3
	style.corner_radius_top_right = 3
	style.corner_radius_bottom_left = 3
	style.corner_radius_bottom_right = 3
	style.shadow_color = Color(INK, 0.8)
	style.shadow_size = 4
	return style

func _button_style(highlight := false, pressed := false, focused := false) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = TOMATO if pressed else (LEMON if highlight else PETROL)
	style.border_color = LEMON if focused else INK
	style.set_border_width_all(2)
	style.corner_radius_top_left = 2
	style.corner_radius_top_right = 2
	style.corner_radius_bottom_left = 2
	style.corner_radius_bottom_right = 2
	style.content_margin_left = 7
	style.content_margin_right = 7
	style.content_margin_top = 5
	style.content_margin_bottom = 5
	return style

func _input_style(focused := false) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = INK
	style.border_color = LEMON if focused else PETROL
	style.set_border_width_all(2)
	style.corner_radius_top_left = 2
	style.corner_radius_top_right = 2
	style.corner_radius_bottom_left = 2
	style.corner_radius_bottom_right = 2
	return style

func _line_style() -> StyleBoxLine:
	var style := StyleBoxLine.new()
	style.color = Color(CREAM, 0.35)
	style.thickness = 1
	return style

func _status_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(INK, 0.88)
	style.border_color = TOMATO
	style.border_width_left = 3
	return style

func _start_solo() -> void:
	_start_game(false, "solo")

func _create_room() -> void:
	_lock_menu()
	_set_status("RISVEGLIO IL SERVER · PUÒ SERVIRE CIRCA UN MINUTO")
	network.create_room(selected_character_id)

func _join_room() -> void:
	var code := code_edit.text.strip_edges().to_upper()
	if code.length() != 5:
		_set_status("IL CODICE STANZA DEVE AVERE 5 CARATTERI")
		return
	_lock_menu()
	_set_status("CERCO LA STANZA %s" % code)
	network.join_room(code, selected_character_id)

func _on_room_ready(code: String, player_id: String, is_host: bool) -> void:
	if is_host:
		_unlock_menu()
		_set_status("STANZA %s CREATA · CONDIVIDI IL CODICE" % code)
		var start := _button("AVVIA %s" % code, func(): _start_game(true, player_id), true)
		menu_box.add_child(start)
	else:
		_start_game(true, player_id)

func _start_game(is_online: bool, player_id: String) -> void:
	ui.queue_free()
	arena = Arena.new()
	add_child(arena)
	arena.setup(is_online, player_id, network, selected_character_id)
	arena.run_ended.connect(_on_run_ended)

func _on_run_ended(victory: bool) -> void:
	var overlay := PanelContainer.new()
	overlay.position = Vector2(78, 78)
	overlay.size = Vector2(324, 112)
	overlay.add_theme_stylebox_override("panel", _panel_style())
	arena.add_child(overlay)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 9)
	overlay.add_child(box)
	var label := Label.new()
	label.text = "MISSIONE COMPLETATA" if victory else "ACCOUNT DEFINITIVAMENTE SOSPESO"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_override("font", FONT_DISPLAY)
	label.add_theme_font_size_override("font_size", 22)
	label.add_theme_color_override("font_color", LEMON if victory else TOMATO)
	box.add_child(label)
	box.add_child(_button("TORNA ALLA LOBBY", func():
		network.close()
		arena.queue_free()
		call_deferred("_build_menu")
	))

func _on_network_failed(message: String) -> void:
	_set_status(message.to_upper())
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
