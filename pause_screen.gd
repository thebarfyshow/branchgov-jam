extends CanvasLayer
var timer: int = -1
func _ready() -> void:
	DisplayServer.mouse_set_mode(DisplayServer.MOUSE_MODE_VISIBLE)
func _exit_tree() -> void:
	DisplayServer.mouse_set_mode(DisplayServer.MOUSE_MODE_CAPTURED)
func shared() -> void: # this is so dumb
	if timer == -1:
		timer = 0
	timer += 1
	if timer % 6 == 1:
		$ProgressSFX.pitch_scale = 0.5 + float(timer) / 60
		$ProgressSFX.play()
func _process(_delta: float) -> void:
	$Restart.self_modulate = lerp($Restart.self_modulate,Color(1.0,1.0,1.0),0.1)
	$Exit.self_modulate = lerp($Exit.self_modulate,Color(1.0,1.0,1.0),0.1)
	if Rect2(Vector2(0, 0), Vector2(130, 130)).has_point($Exit.get_local_mouse_position()):
		$Exit.self_modulate = lerp($Exit.self_modulate,Color(2.0,2.0,2.0),0.3)
		shared()
		if timer > 60:
			global.paused = false
			$/root/PauseScreen.queue_free()
			get_tree().change_scene_to_file("res://leveltutorialnew.tscn")
	elif Rect2(Vector2(0, 0), Vector2(130, 130)).has_point($Restart.get_local_mouse_position()):
		$Restart.self_modulate = lerp($Restart.self_modulate,Color(2.0,2.0,2.0),0.3)
		shared()
		if timer > 60:
			global.paused = false
			$/root/PauseScreen.queue_free()
			get_tree().reload_current_scene()
	else:
		timer = -1
	if timer != -1:
		$Progress.value = 60 - timer
	else:
		$Progress.value = 0
