extends Node

func _ready() -> void:
	$Cursor/Dird/Eye.frame = 0

func _physics_process(_delta: float) -> void:
	$Cursor/Dird/Eye.position.y = lerp($Cursor/Dird/Eye.position.y,0.0,0.5)
	$Cursor/Dird.rotation_degrees = lerp($Cursor/Dird.rotation_degrees,$"..".mouse_vel.x*2,0.1)
	$Rope.global_position = $Cursor.global_position

func _on_box_area_body_entered(body: Node2D) -> void:
	$"..".box_area_entered(body)

func blink():
	$Cursor/Dird/Eye.frame = [0,2,3].pick_random()
	$Cursor/Dird/Eye.position.y = -6
