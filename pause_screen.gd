extends CanvasLayer
var timer: int = -1

@onready var exit_button: AnimatedSprite2D = $Exit

func _ready() -> void:
	$Progress.value = 0
	DisplayServer.mouse_set_mode(DisplayServer.MOUSE_MODE_VISIBLE)
	
	if get_tree().current_scene.scene_file_path == "res://leveltutorialnew.tscn":
		exit_button.queue_free()
func _exit_tree() -> void:
	DisplayServer.mouse_set_mode(DisplayServer.MOUSE_MODE_CAPTURED)
func shared() -> void: # this is so dumb
	if timer == -1:
		timer = 0
	timer += 1
	if timer % 4 == 1:
		$ProgressSFX.pitch_scale = 0.5 + float(timer) / 45
		$ProgressSFX.play()
func _physics_process(delta: float) -> void:
	if not get_tree().current_scene.scene_file_path == "res://leveltutorialnew.tscn":
		$Exit.scale = lerp($Exit.scale,Vector2(1.0,1.0),0.1)
	$Restart.scale = lerp($Restart.scale,Vector2(1.0,1.0),0.1)
	if not get_tree().current_scene.scene_file_path == "res://leveltutorialnew.tscn":
		if DisplayServer.window_is_focused() && Rect2(Vector2(-65, -65), Vector2(130, 130)).has_point($Exit.get_local_mouse_position()):
			$Exit.scale = lerp($Exit.scale,Vector2(1.1,1.1),0.3)
			shared()
			if timer > 45:
				global.paused = false
				$/root/PauseScreen.queue_free()
				get_tree().change_scene_to_file("res://leveltutorialnew.tscn")
	elif DisplayServer.window_is_focused() && Rect2(Vector2(-65, -65), Vector2(130, 130)).has_point($Restart.get_local_mouse_position()):
		$Restart.scale = lerp($Restart.scale,Vector2(1.1,1.1),0.3)
		shared()
		if timer > 45:
			global.paused = false
			$/root/PauseScreen.queue_free()
			get_tree().reload_current_scene()
	else:
		timer = -1
	if timer != -1:
		$Progress.value = 45 - timer
	else:
		$Progress.value = 0
