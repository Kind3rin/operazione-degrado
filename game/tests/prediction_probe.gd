extends SceneTree

const PlayerMotionScript := preload("res://scripts/player_motion.gd")
const DT := 1.0 / 30.0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var authoritative := {
		"name": "Gina", "x": 74.0, "y": 232.0,
		"vx": 0.0, "vy": 0.0, "hp": 100.0, "facing": 1.0
	}
	var pending := [
		{"seq": 11, "left": false, "right": true, "jump": false, "shoot": false, "aim": Vector2.RIGHT},
		{"seq": 12, "left": false, "right": true, "jump": true, "shoot": false, "aim": Vector2.RIGHT},
		{"seq": 13, "left": false, "right": true, "jump": false, "shoot": false, "aim": Vector2.RIGHT}
	]
	var predicted: Dictionary = authoritative.duplicate(true)
	for command in pending:
		predicted = PlayerMotionScript.simulate(predicted, command, DT)
	if float(predicted.x) <= float(authoritative.x):
		_fail("La predizione non anticipa il movimento")
		return
	if float(predicted.y) >= float(authoritative.y):
		_fail("Il salto predetto non viene applicato")
		return

	var replayed: Dictionary = authoritative.duplicate(true)
	for command in pending:
		if int(command.seq) > 11:
			replayed = PlayerMotionScript.simulate(replayed, command, DT)
	if float(replayed.x) >= float(predicted.x):
		_fail("L'ack non rimuove gli input confermati")
		return
	print("PREDICTION_OK")
	quit(0)

func _fail(message: String) -> void:
	printerr("PREDICTION_FAIL: %s" % message)
	quit(1)
