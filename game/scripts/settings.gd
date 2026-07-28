extends Node

const SETTINGS_PATH := "user://settings.cfg"

var music_volume_db := -18.0
var sfx_gain_db := 0.0
var streamer_mode := false
var reduced_flashes := false

func _ready() -> void:
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) != OK:
		return
	music_volume_db = float(config.get_value("audio", "music_volume_db", music_volume_db))
	sfx_gain_db = float(config.get_value("audio", "sfx_gain_db", sfx_gain_db))
	streamer_mode = bool(config.get_value("audio", "streamer_mode", streamer_mode))
	reduced_flashes = bool(config.get_value("accessibility", "reduced_flashes", reduced_flashes))

func set_music_volume(value: float) -> void:
	music_volume_db = clampf(value, -40.0, 0.0)
	_save()

func set_sfx_gain(value: float) -> void:
	sfx_gain_db = clampf(value, -24.0, 6.0)
	_save()

func set_streamer_mode(enabled: bool) -> void:
	streamer_mode = enabled
	_save()

func set_reduced_flashes(enabled: bool) -> void:
	reduced_flashes = enabled
	_save()

func _save() -> void:
	var config := ConfigFile.new()
	config.set_value("audio", "music_volume_db", music_volume_db)
	config.set_value("audio", "sfx_gain_db", sfx_gain_db)
	config.set_value("audio", "streamer_mode", streamer_mode)
	config.set_value("accessibility", "reduced_flashes", reduced_flashes)
	config.save(SETTINGS_PATH)
