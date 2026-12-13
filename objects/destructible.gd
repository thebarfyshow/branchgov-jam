extends Node2D
var damage = 50000
var destroycount = 0
var original_destroycount = 0
@export var object = ""
const hit_score_anim_scene = preload("res://objects/hit_score_anim.tscn")
const explosion = preload("res://objects/explosion.tscn")

@export var variety = 0
@export var spawn_chance = 0
@export var hardness: float
@export var score_value: int = 0

var type = 0
func _ready() -> void:
	randomize()
	if object == "ceiling":
		$Chunks.modulate.a = 1.0
		$Main.visible = false
	elif object == "car":
		$Chunks.modulate.a = 1.0
		$Main.visible = false
		var car_color = [
			Color(1.0, 0.629, 0.629, 1.0),
			Color(1.0, 0.986, 0.629, 1.0),
			Color(0.452, 0.844, 0.495, 1.0),
			Color(0.629, 0.957, 1.0, 1.0),
			Color(0.632, 0.629, 1.0, 1.0),
			Color(0.954, 0.629, 1.0, 1.0),
			Color(1.0, 1.0, 1.0, 1.0),
			Color(0.719, 0.719, 0.719, 1.0),
			Color(0.445, 0.445, 0.445, 1.0),
			Color(0.293, 0.293, 0.293, 1.0),
			Color(0.613, 0.473, 0.34, 1.0),
			Color(0.547, 0.25, 0.25, 1.0),
			Color(0.656, 0.349, 0.349, 1.0)
		].pick_random()
		for i in [$"Chunks/1/Polygon2D/color",$"Chunks/2/Polygon2D/color",$"Chunks/2/Polygon2D/color/color",$"Chunks/3/Polygon2D/color",$"Chunks/3/Polygon2D/color/color"]:
			i.self_modulate = car_color

	else:
		$Main.visible = true
		$Chunks.modulate.a = 0.0

	if spawn_chance > 1:
		if randi_range(1,spawn_chance) != 1:
			queue_free()

	randomize()
	original_destroycount = $Chunks.get_child_count()
	destroycount = original_destroycount

	if variety > 0:
		type = randi_range(0,variety-1)
		for i in $Chunks.get_children():
			i.get_node("Sprite2D2/Sprite2D").frame = type
		$Main.frame = type
#func destroy(velocity):
#	damage -= velocity.length_squared()
#	if damage <= 0:
#		$Main.visible = false
#		$Main.process_mode = Node.PROCESS_MODE_DISABLED
#		$Chunks.visible = true
#		$Chunks.process_mode = Node.PROCESS_MODE_PAUSABLE
#		for i in $Chunks.get_children():
#			i.linear_velocity = Vector2(randf_range(-300.0,300.0),randf_range(-600.0,-150.0))
#			i.linear_velocity += velocity*8

func _physics_process(_delta: float) -> void:
	if destroycount != 0 and destroycount < int(original_destroycount*0.8):

		if get_tree().current_scene.scene_file_path == "res://level.tscn":
			global.score += int(snappedi((score_value * global.combomult), 10))
			print("Multiplier: " + str(global.combomult))
			print("Object Score: " + str(int(score_value * global.combomult)))
			global.combo += 1
			$/root/Level.spawncrowd()
			global.combotimer = 180
			if object != "":
				global.stats[object] += 1
				global.stats["total_objects"] += 1

			var show_hit_score = hit_score_anim_scene.instantiate()
			show_hit_score.global_position = global_position
			show_hit_score.z_index = 5
			show_hit_score.get_node("HitScore").text = str(int(snappedi((score_value * global.combomult), 10)))
			show_hit_score.get_node("HitScore").add_theme_color_override("default_color", Color.YELLOW)
			show_hit_score.get_node("HitScore").add_theme_font_size_override("normal_font_size", 84)
			get_tree().current_scene.add_child(show_hit_score)

			if global.combo >= 25:
				var show_explosion = explosion.instantiate()
				show_explosion.global_position = global_position
				show_explosion.z_index = 0
				get_tree().current_scene.add_child(show_explosion)

		if original_destroycount > 3:
			global.freezeframes = 2
		$Destroy.pitch_scale = randf_range(0.8,1.2)
		$Destroy.play()
		if global.combo < 25:
			get_tree().get_root().get_node("Level").cam_shake = 30.0 + original_destroycount * 3
		if global.combo >= 25 and global.combo < 50:
			get_tree().get_root().get_node("Level").cam_shake = 60.0 + original_destroycount * 3
		if global.combo >= 50:
			get_tree().get_root().get_node("Level").cam_shake = 120.0 + original_destroycount * 3
		for i in $Chunks.get_children():
			if !i.destroyed:
				if global.combo < 25:
					i.destroy(Vector2(randf_range(-20.0,20.0),randf_range(-20.0,-20.0)),null)
				if global.combo >= 25 and global.combo < 50:
					i.destroy(Vector2(randf_range(-100.0,100.0),randf_range(-100.0,-100.0)),null)
				if global.combo >= 50:
					i.destroy(Vector2(randf_range(-200.0,200.0),randf_range(-200.0,-200.0)),null)

func start_destruction():
	$Chunks.modulate.a = 1.0
	$Main.visible = false
