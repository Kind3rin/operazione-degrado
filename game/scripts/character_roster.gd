class_name CharacterRoster
extends RefCounted

const IDS := ["gina", "nico", "hackerino", "andonio"]

const PROFILES := {
	"gina": {
		"name": "GINA CITRINA",
		"role": "DEMOLIZIONI",
		"weapon": "SPARALIMONI",
		"special": "SPREMUTA ACIDA",
		"speed": 105.0,
		"jump_speed": 225.0,
		"max_hp": 100.0,
		"damage": 10.0,
		"projectile_speed": 260.0,
		"fire_interval": 170,
		"special_cooldown": 5.0
	},
	"nico": {
		"name": "NICO CENTOTRENTA",
		"role": "ASSALTO RAPIDO",
		"weapon": "DOPPIETTA BPM",
		"special": "OVERDRIVE 130",
		"speed": 142.0,
		"jump_speed": 248.0,
		"max_hp": 85.0,
		"damage": 7.0,
		"projectile_speed": 330.0,
		"fire_interval": 115,
		"special_cooldown": 8.0
	},
	"hackerino": {
		"name": "HACKERINO",
		"role": "CONTROLLO",
		"weapon": "SPARA-PIXEL",
		"special": "STACCA STACCA / EMP",
		"speed": 88.0,
		"jump_speed": 205.0,
		"max_hp": 120.0,
		"damage": 14.0,
		"projectile_speed": 220.0,
		"fire_interval": 230,
		"special_cooldown": 7.0
	},
	"andonio": {
		"name": "ANDONIO",
		"role": "SUPPORTO",
		"weapon": "MEGAFONO D'URTO",
		"special": "SALUTA GIOCATORE 2",
		"speed": 94.0,
		"jump_speed": 215.0,
		"max_hp": 135.0,
		"damage": 9.0,
		"projectile_speed": 235.0,
		"fire_interval": 195,
		"special_cooldown": 7.0
	}
}

static func normalize(id: String) -> String:
	return id if IDS.has(id) else "gina"

static func profile(id: String) -> Dictionary:
	return PROFILES[normalize(id)].duplicate(true)

static func portrait(id: String) -> Texture2D:
	match normalize(id):
		"nico":
			return preload("res://assets/generated/players/nico_idle_east.png")
		"hackerino":
			return preload("res://assets/generated/players/hackerino_idle_east.png")
		"andonio":
			return preload("res://assets/generated/players/andonio_idle_east.png")
	return preload("res://assets/generated/gina_idle_east_v2.png")
