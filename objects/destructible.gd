extends Node2D
var damage = 50000
var destroycount = 0
var original_destroycount = 0
func _ready() -> void:
	original_destroycount = $Chunks.get_child_count()
	destroycount = original_destroycount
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

func _physics_process(delta: float) -> void:
	if destroycount != 0 and destroycount < int(original_destroycount*0.7):
		
		for i in $Chunks.get_children():
			if !i.destroyed:
				i.destroy(Vector2(randf_range(-20.0,20.0),randf_range(-20.0,-20.0)))
				$Destroy.pitch_scale = randf_range(0.8,1.2)
				$Destroy.play()
				get_tree().get_root().get_node("Node2D").cam_shake = 60.0
