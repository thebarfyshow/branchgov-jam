extends Node
# cool effect

var score: int = 0
var highscore: int = 0
var newbest: bool = false
var combo: int = 0
var combotimer: int = 0
var combomult: float = 0
var rank: String = "F"
var rankcolor: String = "red"
var combodropped: bool = false
var enableknives: bool = false

var i_frames: int = 0
var freezeframes: int = 0
var settings := {}
var settingsnew := {}
var defaultsettings := {
	"camera_sensitivity":50.0,
	"mouse_sensitivity":50.0,
	"music_volume": 100.0,
	"sfx_volume": 100.0,
	"high_score": 0,
}
var stats = {

}

var secretmode = false
var paused: bool
var disable_pause = true
var levelscene: PackedScene = preload("res://level.tscn")
var pause_delay = 0
var glow = false
func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	process_mode = Node.PROCESS_MODE_ALWAYS

	if FileAccess.file_exists("user://settings.txt"):
		settings = defaultsettings.duplicate()
		var file = FileAccess.open("user://settings.txt",FileAccess.READ)
		settingsnew = JSON.parse_string(file.get_as_text())
		settings.merge(settingsnew,true)
		highscore = settings["high_score"]
	else:
		settings = defaultsettings.duplicate()
	createsettingsfile()
func _physics_process(_delta: float) -> void:
	if pause_delay > 0:
		pause_delay -= 1
	if Input.is_action_just_pressed("click") && !paused && !disable_pause:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	if Input.is_action_just_pressed("escape") and !disable_pause and pause_delay == 0:
		pause_delay = randi_range(10,40)
		if paused:
			$/root/PauseScreen.queue_free()
			if get_tree().current_scene.scene_file_path == "res://leveltutorialnew.tscn":
				$/root/Level/BGM.stream_paused = false
		else:
			pause_delay = 20
			$/root.add_child(load("res://pause_screen.tscn").instantiate())
			if get_tree().current_scene.scene_file_path == "res://leveltutorialnew.tscn":
				$/root/Level/BGM.stream_paused = true
		paused = !paused
		get_tree().paused = paused
		$/root/Level/Player/Rope.pause = paused
	if !paused:
		if freezeframes:
			get_tree().paused = true
			# replace with get_node_or_null check eventually

			var r: Node = get_node_or_null("/root/Level/Player/Rope")
			if r:
				r.pause = true
			freezeframes -= 1
		else:
			get_tree().paused = false
			var r: Node = get_node_or_null("/root/Level/Player/Rope")
			if r:
				r.pause = false

	# convenient
	#if Input.is_action_just_pressed(&"debug"):
	#	DisplayServer.mouse_set_mode(DisplayServer.MOUSE_MODE_VISIBLE)
	if !paused:
		if i_frames > 0:
			i_frames -= 1

		if get_tree().current_scene && get_tree().current_scene.scene_file_path == "res://level.tscn" and disable_pause == false:

			# Calculate rank
			if score >= 0 and score <= 24999:
				rank = "F"
			if score >= 25000 and score <= 74999:
				rank = "E"
			if score >= 75000 and score <= 124999:
				rank = "D"
			if score >= 125000 and score <= 199999:
				rank = "C"
			if score >= 200000 and score <= 299999:
				rank = "B"
			if score >= 300000 and score <= 499999:
				rank = "A"
			if score >= 500000:
				rank = "S"
			if score >= 500000 and combo >= 100 and not combodropped:
				rank = "S+"

			combomult = 1 + combo * 0.2

			if combotimer > 0:
				combotimer -= 1
			if combotimer == 0 and combo > 0:
				combo = 0
				combodropped = true
				$/root/Level.whencombobreaks()
				print("Timer expired! Combo ended.")

func reset_stats():
	stats = {
	"score":0
	,"best_combo":0
	,"travel_distance":0
	,"total_objects":0
	,"drops":0
	,"house":0
	,"car":0
	,"lamppost":0
	,"trashcan":0
	,"bench":0
	,"tree":0
	,"sign":0
	}
	
func createsettingsfile():
	var file = FileAccess.open("user://settings.txt",FileAccess.WRITE)
	file.store_string(JSON.stringify(settings))
