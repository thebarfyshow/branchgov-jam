extends RigidBody2D
var destroyed = false
func _ready() -> void:
	freeze = true

func destroy(velocity):
	if !destroyed:
		$"../../Main".visible = false
		$"../..".destroycount -= 1
		destroyed = true
		set_deferred("freeze",false)
		linear_velocity = Vector2(randf_range(-300.0,300.0),randf_range(-600.0,-150.0))
		linear_velocity += velocity*8
		set_collision_layer_value(1,false)
		
