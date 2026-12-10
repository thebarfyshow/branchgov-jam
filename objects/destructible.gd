extends Node2D
var damage = 50000
var destroycount = 0
var original_destroycount = 0

const hit_score_anim_scene = preload("res://objects/hit_score_anim.tscn")

@export var variety = 0
@export var spawn_chance = 0
@export var hardness: float
@export var score_value: int = 0

var type = 0
func _ready() -> void:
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
	if destroycount != 0 and destroycount < int(original_destroycount*0.7):

		global.score += int(snappedi((score_value * global.combomult), 10))
		print("Multiplier: " + str(global.combomult))
		print("Object Score: " + str(int(score_value * global.combomult)))
		global.combo += 1
		$/root/Level.spawncrowd()
		global.combotimer = 180

		var show_hit_score = hit_score_anim_scene.instantiate()
		show_hit_score.global_position = global_position
		show_hit_score.z_index = 5
		show_hit_score.get_node("HitScore").text = str(int(snappedi((score_value * global.combomult), 10)))
		show_hit_score.get_node("HitScore").add_theme_color_override("default_color", Color.YELLOW)
		get_tree().current_scene.add_child(show_hit_score)

		if original_destroycount > 3:
			global.freezeframes = 2
		$Destroy.pitch_scale = randf_range(0.8,1.2)
		$Destroy.play()
		get_tree().get_root().get_node("Level").cam_shake = 30.0 + original_destroycount * 3
		for i in $Chunks.get_children():
			if !i.destroyed:
				i.destroy(Vector2(randf_range(-20.0,20.0),randf_range(-20.0,-20.0)),null)

func start_destruction():
	$Chunks.modulate.a = 1.0
	$Main.visible = false
