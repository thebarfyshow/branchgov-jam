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
	if timer % 3 == 1:
		$ProgressSFX.pitch_scale = 0.5 + float(timer) / 30
		$ProgressSFX.play()
func _process(_delta: float) -> void:
	if Rect2(Vector2(20, 20), Vector2(90, 90)).has_point($Exit.get_local_mouse_position()):
		shared()
		if timer > 30:
			global.paused = false
			$/root/PauseScreen.queue_free()
			get_tree().change_scene_to_file("res://leveltutorialnew.tscn")
	elif Rect2(Vector2(20, 20), Vector2(90, 90)).has_point($Restart.get_local_mouse_position()):
		shared()
		if timer > 30:
			global.paused = false
			$/root/PauseScreen.queue_free()
			get_tree().reload_current_scene()
	else:
		timer = -1
	if timer != -1:
		$Progress.value = 30 - timer
	else:
		$Progress.value = 0
