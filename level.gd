extends Node2D
var camvelocity = 0.0
# Called when the node enters the scene tree for the first time.
var box_vel: Vector2
var box_prev: Vector2
var box_prev_vel: Vector2
var box_sound_cooldown := 0
var cam_shake = 0.0
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	
		
	if box_sound_cooldown > 0:
		box_sound_cooldown -= 1
	$Player/Rope.position = get_global_mouse_position()

	camera_stuff()
		
	box_vel = $Player/Box.position - box_prev
	box_prev = $Player/Box.position
	box_prev_vel = box_vel

func camera_stuff():
	if Input.is_action_just_pressed("up"):
		camvelocity -= 8
	elif Input.is_action_just_pressed("down"):
		camvelocity += 8
		
	camvelocity = lerp(camvelocity,0.0,0.06)
	$Camera2D.position.y += camvelocity
	$Camera2D.position.y = clamp($Camera2D.position.y,-INF,360.0)
	
	if $Camera2D.position.y == 360:
		if camvelocity > 0.0:
			camvelocity = 0.0
	if cam_shake > 0.0:
		cam_shake = lerp(cam_shake,0.0,0.1)
		$Camera2D.offset.x = randf_range(-cam_shake,cam_shake)
		$Camera2D.offset.y = randf_range(-cam_shake,cam_shake)
	else:
		cam_shake = 0.0
		$Camera2D.offset = Vector2(0.0,0.0)

func _on_box_area_body_entered(body: Node2D) -> void:
	if box_prev_vel.length_squared() > 200:
		if box_sound_cooldown == 0:
			var volume = ((box_prev_vel.length_squared()*3)/1000)-8
			if volume > 8.0:
				volume = 8.0
			print(volume)
			$Player/Box/Hit.volume_db = volume
			$Player/Box/Hit.stream = [preload("res://sounds/box/hit1.wav"),preload("res://sounds/box/hit2.wav")].pick_random()
			$Player/Box/Hit.pitch_scale = randf_range(0.8,1.4)
			$Player/Box/Hit.play()
			box_sound_cooldown = 20
			cam_shake = ((box_prev_vel.length_squared()*3)/1400)
