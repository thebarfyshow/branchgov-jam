extends Node2D
var damage = 50000
var destroycount = 0
var original_destroycount = 0
@export var variety = 0
@export var spawn_chance = 0
@export var hardness: float
@export var score_value: int = 0
var type = 0
func _ready() -> void:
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
		print("BAM!")
		
		# Score stuff
		global.score += score_value * (1 + global.combo * 0.2)
		print("Multiplier: " + str(1 + global.combo * 0.2))
		print("Object Score: " + str(score_value * (1 + global.combo * 0.2)))
		global.combo += 1
		global.combotimer = 180
		print("Total Score: " + str(global.score))
		print("Combo: " + str(global.combo))
		
		if original_destroycount > 3:
			global.freezeframes = 2
		$Destroy.pitch_scale = randf_range(0.8,1.2)
		$Destroy.play()
		get_tree().get_root().get_node("Level").cam_shake = 30.0 + original_destroycount * 3
		for i in $Chunks.get_children():
			if !i.destroyed:
				i.destroy(Vector2(randf_range(-20.0,20.0),randf_range(-20.0,-20.0)))
