extends CanvasLayer

@onready var score_ui: RichTextLabel = $UI/Score
@onready var rank_ui: RichTextLabel = $UI/Rank
@onready var combo_ui: RichTextLabel = $UI/Combobar/Combo

@onready var timer_bar_ui: TextureProgressBar = $TimerUI/TimeBar
@onready var timer_ui: RichTextLabel = $TimerUI/TimeBar/Time

@onready var starting_blurb: RichTextLabel = $StartingBlurb

@onready var glow_border: Sprite2D = $GlowBorder

@onready var music_normal: AudioStreamPlayer = $"../BGM"
@onready var music_intense: AudioStreamPlayer = $"../BGMIntense"

@onready var ding_sfx: AudioStreamPlayer = $"../DingSFX"

var prev_score := 0
var score_text := 0.0

var time_left: float = 121 # Default: 121
var minutes: int = 0
var seconds: int = 0
var opened_results: bool = false
var current_rank: String = "F"
var hovery_timer: int = -1
func _ready() -> void:
	if !$"..".tutorial:
		$Results.visible = false

func shared() -> void: # this is so dumb
	if hovery_timer == -1:
		hovery_timer = 0
	hovery_timer += 1
	if hovery_timer % 4 == 1:
		$ProgressSFX.pitch_scale = 0.5 + float(hovery_timer) / 45
		$ProgressSFX.play()

func _physics_process(_delta: float) -> void:

	if global.paused:
		return

	if get_tree().current_scene.scene_file_path == "res://level.tscn":
		
		# Score, rank, and combo
		score_text = lerp(score_text,float(global.score),0.2)
		score_ui.text = str(ceili(score_text))
		if global.rank != "S+":
			rank_ui.text = global.rank
			$Results/Rank.text = global.rank
			var rank_color = {
				"F":Color(0.672, 0.081, 0.081, 1.0)
				,"E":Color(0.867, 0.314, 0.098, 1.0)
				,"D":Color(0.867, 0.513, 0.098, 1.0)
				,"C":Color(0.615, 0.746, 0.073, 1.0)
				,"B":Color(0.112, 0.637, 0.145, 1.0)
				,"A":Color(0.119, 0.611, 0.676, 1.0)
				,"S":Color(0.102, 0.263, 0.813, 1.0)
			}[global.rank]
			$UI/Rank.set("theme_override_colors/default_color",rank_color)
			$Results/Rank.set("theme_override_colors/default_color",rank_color)
		if global.rank == "S+":
			rank_ui.text = "[rainbow]S+[/rainbow]"
			$Results/Rank.text = "[rainbow]S+[/rainbow]"

		rank_ui.scale = rank_ui.scale.lerp(Vector2.ONE, 5 * _delta)
		if current_rank != global.rank and time_left > 0:
			rank_ui.scale = Vector2(1.3, 1.3)
			ding_sfx.play()
			current_rank = global.rank

		combo_ui.text = ""
		if global.combo >= 1:
			combo_ui.text = "Combo x" + str(global.combo)
		if global.combo >= 10:
			combo_ui.text = "Combo x" + str(global.combo) + "!"
		if global.combo >= 25:
			combo_ui.text = "Combo x" + str(global.combo) + "!!!"
		if global.combo >= 50:
			combo_ui.text = "Combo x" + str(global.combo) + "!!!!!"
		if global.combo >= 100:
			combo_ui.text = "Combo x" + str(global.combo) + "!?!?!"
		if global.score != prev_score:
			$UI.position.y = -10
		if global.combo > global.stats["best_combo"]:
			global.stats["best_combo"] = global.combo
		prev_score = global.score
		var s: float = randf_range(1, 2)
		$UI.position.y = lerp($UI.position.y,0.0,0.1) #ui bounce animation
		if global.combo >= 10:
			$Speedlines.scale = lerp($Speedlines.scale, Vector2(s,s), 0.25)
			$Speedlines.modulate.a += 0.10
			if $Speedlines.modulate.a > 0.80:
				$Speedlines.modulate.a = 0.80
		if global.combo < 10:
			if $Speedlines.modulate.a > 0:
				$Speedlines.modulate.a -= 0.10

		# Timer
		if !$"..".tutorial:
			time_left -= _delta
			minutes = int(floor(time_left) / 60)
			seconds = int(time_left) % 60
			timer_bar_ui.value = time_left
			timer_ui.text = "%d:%02d" % [minutes, seconds]
			if time_left < 31:
				timer_ui.add_theme_color_override("default_color", Color.RED)
			if time_left < 0:
				if !opened_results:
					show_stats()
					opened_results = true
		
		# Starting blurb
		if time_left <= 119.5:
			starting_blurb.modulate.a -= 0.033
		
		# Enable knives
		if time_left < 91:
			global.enableknives = true
		
		# Dynamic music
		if global.combo >= 25:
			music_normal.volume_db = -80
			music_intense.volume_db = -5
		else:
			music_normal.volume_db = -5
			music_intense.volume_db = -80

		# Glow border when combo is about to end
		if global.combotimer == 0 or global.combotimer > 60 or opened_results:
			if glow_border.modulate.a > 0:
				glow_border.modulate.a -= 0.10
		if global.combotimer <= 60 and not opened_results:
			glow_border.modulate.a += 0.02
	if opened_results:
		hovery_stuff()
func show_stats():
	global.combotimer = 0
	glow_border.modulate.a = 0.0
	$Speedlines.modulate.a = 0.0
	DisplayServer.mouse_set_mode(DisplayServer.MOUSE_MODE_VISIBLE)
	global.disable_pause = true
	global.stats["score"] = global.score
	if global.score > global.highscore:
		global.highscore = global.score
		global.newbest = true
		global.settings["high_score"] = global.highscore
		global.createsettingsfile()
	global.stats["highscore"] = global.highscore

	$UI.visible = false
	$TimerUI.visible = false
	$"..".process_mode = Node.PROCESS_MODE_DISABLED
	$"../BGM".stop()
	$Results.visible = true
	$Results/AnimationPlayer.play("Results")
	$Results/BG.play()

	$Results/Stats/Score.text = str("Score: ",int(global.stats["score"]))
	$Results/Stats/HighScore.scale.x = 0.37
	$Results/Stats/HighScore.text = "[color=#515151]High Score: " + str(int(global.stats["highscore"])) + "[/color]"
	if global.newbest:
		$Results/Stats/HighScore.scale.x = 0.275
		$Results/Stats/HighScore.text = "[color=#515151]High Score: [/color][color=#a0a000]" + str(int(global.stats["highscore"])) + " (NEW!)[/color]"
	$Results/Stats/Combo.text = str("Best Combo: ",int(global.stats["best_combo"]))
	$Results/Stats/Distance.text = str("Travel Distance: ",int(global.stats["travel_distance"]))
	$Results/Stats/ObjectsDestroyed.text = str(int(global.stats["total_objects"])," Objects Destroyed")
	$Results/Stats/Drops.text = str("Drops: ",int(global.stats["drops"]))
	$Results/Stats/Houses.text = str(int(global.stats["house"]))
	$Results/Stats/Cars.text = str(int(global.stats["car"]))
	$Results/Stats/Lampposts.text = str(int(global.stats["lamppost"]))
	$Results/Stats/Trashcans.text = str(int(global.stats["trashcan"]))
	$Results/Stats/Benches.text = str(int(global.stats["bench"]))
	$Results/Stats/Trees.text = str(int(global.stats["tree"]))
	$Results/Stats/Signs.text = str(int(global.stats["sign"]))

func hovery_stuff():
	$Results/Exit.scale = lerp($Results/Exit.scale,Vector2(0.5,0.5),0.1)
	$Results/Restart.scale = lerp($Results/Restart.scale,Vector2(0.5,0.5),0.1)
	if DisplayServer.window_is_focused() && Rect2(Vector2(-65, -65), Vector2(130, 130)).has_point($Results/Exit.get_local_mouse_position()):
		$Results/Exit.scale = lerp($Results/Exit.scale,Vector2(0.6,0.6),0.3)
		shared()
		if hovery_timer > 45:
			global.paused = false
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
			get_tree().change_scene_to_file("res://leveltutorialnew.tscn")
	elif DisplayServer.window_is_focused() && Rect2(Vector2(-65, -65), Vector2(130, 130)).has_point($Results/Restart.get_local_mouse_position()):
		$Results/Restart.scale = lerp($Results/Restart.scale,Vector2(0.6,0.6),0.3)
		shared()
		if hovery_timer > 45:
			global.paused = false
			global.combodropped = false
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
			get_tree().reload_current_scene()
	else:
		hovery_timer = -1
	if hovery_timer != -1:
		$Progress.value = 45 - hovery_timer
	else:
		$Progress.value = 0
