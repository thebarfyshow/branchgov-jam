extends Node2D
var camvelocity = 0.0
# Called when the node enters the scene tree for the first time.
var box_vel: Vector2
var box_prev: Vector2
var box_prev_vel: Vector2
var box_sound_cooldown := 0
var cam_shake = 0.0
var mouse_vel: Vector2
var mouse_prev: Vector2
var otherframe = false
var boxdetached: bool
var box_pos: Vector2
var position_before_softlock: Vector2
var lowestcamera: float = 170
@export var tutorial: bool = false # fsdfsdf
var height: int = 0
var prevheight: int = -1
var heightofs: int = 0
var prevheightofs: int
#var farthest_height = 0

var nonknifesegments = [
	preload("res://segments/0.tscn"),
	preload("res://segments/1.tscn"),
	preload("res://segments/2.tscn"),
	preload("res://segments/3.tscn"),
	preload("res://segments/4.tscn"),
	preload("res://segments/5.tscn"),
	preload("res://segments/6.tscn"),
	preload("res://segments/7.tscn"),
]

var allsegments = [
	preload("res://segments/0.tscn"),
	preload("res://segments/1.tscn"),
	preload("res://segments/2.tscn"),
	preload("res://segments/3.tscn"),
	preload("res://segments/4.tscn"),
	preload("res://segments/5.tscn"),
	preload("res://segments/6.tscn"),
	preload("res://segments/7.tscn"),
	preload("res://segments/8.tscn"),
	preload("res://segments/9.tscn"),
	preload("res://segments/10.tscn"),
]

var previoushadknives: bool = false

var changing_setting: bool
var current_setting := "camera_sensitivity"
var doingintro: bool
var doingfade: bool
var fadetimer: float
func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	global.reset_stats()
	global.score = 0
	global.newbest = false
	global.combotimer = 0
	global.combo = 0
	global.combomult = 0
	global.rank = "F"
	global.glow = false
	global.disable_pause = false
	global.combodropped = false
	global.enableknives = false
	RenderingServer.render_loop_enabled = true
	# mouse capturing moved to global autoload
	
	if get_tree().current_scene.scene_file_path == "res://leveltutorialnew.tscn":
		$HighScore.visible = false
		if global.highscore > 0:
			$HighScore.visible = true
			$HighScore.text = "High Score: " + str(int(global.highscore))
	
	if !tutorial:
		$Camera2D/Locked/TimeChange.play("Time")
		$UI/ScreenFade.visible = true
		$BGM.seek(1.2)
		$BGMIntense.seek(1.2)
		cam_shake = 60.0
	else:
		$Camera2D/Locked/Clouds.visible = false
		$Camera2D/Locked/CloudsFar.visible = false
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(_delta: float) -> void:
	if Input.is_action_just_pressed("reset"):
		get_tree().reload_current_scene()
	if !tutorial:
		$UI/ScreenFade.color = $UI/ScreenFade.color.lerp(Color.TRANSPARENT, 0.05)
		# procedural stuff
		height = mini(int(($Camera2D.position.y - 720) / 4200), height)
		heightofs = mini(int(($Camera2D.position.y + 720) / 4200), heightofs)
		if heightofs != prevheightofs:
			for i: int in range(6):
				$Level.get_child(i).queue_free()
				$ScissorsLines.get_child(i).queue_free()
			lowestcamera = $Camera2D.position.y + 500
			$SaveArea.position.y = lowestcamera + 556
			print("removed old chunk")
		prevheightofs = heightofs
		if height != prevheight:
			for i: int in range(6):
				if global.enableknives and not previoushadknives:
					var allsegmentschoice = allsegments.pick_random()
					var b = allsegmentschoice.instantiate()
					b.position.y = (height - 1) * 4200 + 720 * i
					$Level.add_child(b)
					print("segment from allsegments generated")
					if allsegmentschoice in allsegments.slice(-3):
						previoushadknives = true
						print("knives found in previous segment")
				else:
					var b = nonknifesegments.pick_random().instantiate()
					b.position.y = (height - 1) * 4200 + 720 * i
					$Level.add_child(b)
					print("nonknife segment generated")
					if global.enableknives:
						previoushadknives = false
				var s = preload("res://objects/scissors_line.tscn").instantiate()
				s.direction = [-1, 1].pick_random()
				s.position.y = height * 4200 - 720 * i + randi_range(-800, -200)
				if $Camera2D.position.y < -4000:
					s.count = 2
				else:
					s.count = 1
				$ScissorsLines.add_child(s)
			print("generated new chunk")
		prevheight = height
		# OLD GENERATION SYSTEM: generates all segments individually instead of chunking them
		#height = int($Camera2D.position.y/700)
		#if height-2 < farthest_height:
		#	farthest_height -= 1
		#	var b = segments.pick_random().instantiate()
		#	b.position.y = farthest_height*700
		#	$Level.add_child(b)
		#	var scissors_height = farthest_height*700
		#	var s = preload("res://objects/scissors_line.tscn").instantiate()
		#	s.direction = [-1,1].pick_random()
		#	scissors_height -= randi_range(400,900)
		#	s.position.y = scissors_height
		#	if height < -8:
		#		s.count = 3
		#	elif height < -4:
		#		s.count = 2
		#	else:
		#		s.count = 1
		#	$ScissorsLines.add_child(s)
		#	if height < -1:
		#		$Level.get_child(0).queue_free()
	else: #if tutorial
		if changing_setting:
			if global.settings[current_setting] == 0 and !["sfx_volume","music_volume"].has(current_setting):
				$SettingAdjust/UI/Percentage.text = "...why?"
			else:
				$SettingAdjust/UI/Percentage.text = str(int(min(global.settings[current_setting],100)),"%")
			$SettingAdjust/Fade.modulate.a = lerp($SettingAdjust/Fade.modulate.a,1.0,0.2)
			$SettingAdjust/UI.position.y = lerp($SettingAdjust/UI.position.y,0.0,0.2)
		else:
			$SettingAdjust/Fade.modulate.a = lerp($SettingAdjust/Fade.modulate.a,0.0,0.2)
			$SettingAdjust/UI.position.y = lerp($SettingAdjust/UI.position.y,410.0,0.2)
		if $Level/Credits.get_overlapping_bodies():
			$Credits/Credits.modulate.a = lerp($Credits/Credits.modulate.a,1.0,0.2)
		else:
			$Credits/Credits.modulate.a = lerp($Credits/Credits.modulate.a,0.0,0.2)
		if $Level/CameraSensitivity.get_overlapping_bodies() or $Level/MouseSensitivity.get_overlapping_bodies() or $Level/MusicVolume.get_overlapping_bodies() or $Level/SFXVolume.get_overlapping_bodies():
			if $Level/CameraSensitivity.get_overlapping_bodies():
				$SettingAdjust/UI/Main.text = "Camera Sensitivity"
				current_setting = "camera_sensitivity"
				$SettingAdjust/UI/Left.text = "(Slow)"
				$SettingAdjust/UI/Right.text = "(Fast)"
			elif $Level/MouseSensitivity.get_overlapping_bodies():
				$SettingAdjust/UI/Main.text = "Mouse Sensitivity"
				current_setting = "mouse_sensitivity"
				$SettingAdjust/UI/Left.text = "(Slow)"
				$SettingAdjust/UI/Right.text = "(Fast)"
			elif $Level/MusicVolume.get_overlapping_bodies():
				$SettingAdjust/UI/Main.text = "Music Volume"
				current_setting = "music_volume"
				$SettingAdjust/UI/Left.text = "(Muted)"
				$SettingAdjust/UI/Right.text = "(Full)"
			elif $Level/SFXVolume.get_overlapping_bodies():
				$SettingAdjust/UI/Main.text = "SFX Volume"
				current_setting = "sfx_volume"
				$SettingAdjust/UI/Left.text = "(Muted)"
				$SettingAdjust/UI/Right.text = "(Full)"
			if !changing_setting:
				$SettingAdjust/UI/TextureProgressBar.value = global.settings[current_setting]
				changing_setting = true
				$BongoIn.play()
				camvelocity = 0.0
			global.settings[current_setting] = maxf(global.settings[current_setting] + (int(Input.is_action_just_pressed(&"up")) - int(Input.is_action_just_pressed(&"down"))) * 5, 0)
			if current_setting == "music_volume":
				AudioServer.set_bus_volume_linear(1, minf(global.settings[current_setting] / 100, 1))
			if current_setting == "sfx_volume":
				AudioServer.set_bus_volume_linear(2, minf(global.settings[current_setting] / 100, 1))
			$SettingAdjust/UI/TextureProgressBar.value = lerpf($SettingAdjust/UI/TextureProgressBar.value, global.settings[current_setting], 0.25)
			if !["sfx_volume","music_volume"].has(current_setting):
				if global.settings[current_setting] > 100:
					if Input.is_action_just_pressed(&"up"):
						if global.settings[current_setting] > 130:
							$Beep.pitch_scale = global.settings[current_setting] / 100
							$Beep.play()
						if global.settings[current_setting] == 200:
							$SecretMode.play()
							cam_shake = 300.0
							$SettingAdjust/UI/Secret.visible = !$SettingAdjust/UI/Secret.visible
							global.settings[current_setting] = 50.0
							global.secretmode = !global.secretmode
					if Input.is_action_just_pressed(&"down"):
						global.settings[current_setting] = 100.0
			else:
				if global.settings[current_setting] > 100:
					global.settings[current_setting] = 100
			$SettingAdjust/UI/TextureProgressBar.tint_progress = Color(0.553, 0.361, 1.0).lerp(Color.CRIMSON, (global.settings[current_setting] - 100) / 100)
		else:
			if changing_setting:
				if global.settings[current_setting] > 100:
					global.settings[current_setting] = 100.0
				changing_setting = false
				$BongoOut.play()
				global.createsettingsfile()
		if $Level/Ceiling/Destroy.playing && !doingintro:
			global.disable_pause = true
			doingintro = true
			$WaitAMinute.play()
			$BGM.stop()
			cam_shake = 100.0
			await get_tree().create_timer(1.5).timeout
			$ReverseCymbal.play()
			doingfade = true
			await get_tree().create_timer(1.2).timeout
			get_tree().change_scene_to_packed(global.levelscene)
			RenderingServer.render_loop_enabled = false
		if doingfade:
			fadetimer += 1
			cam_shake = fadetimer * 0.5
			$Camera2D/Ggg/Fade.color = $Camera2D/Ggg/Fade.color.lerp(Color.WHITE, 0.05)
	if $Player/Cursor/SoftlockPrevention.is_colliding():
		$Player/Cursor.position = position_before_softlock
	else:
		position_before_softlock = $Player/Cursor.position
	if otherframe:
		otherframe = false
		$Camera2D/Locked/Noise.region_rect.position += Vector2(500,500)
	else:
		otherframe = true
	$Player/Bounds.position.y = $Player/Cursor.position.y
	$Player/Rope.num_segments = 25
	$Player/Rope.rope_length = 150.0

	$Player/Cursor.move_and_slide()
	$Player/Cursor.velocity = Vector2(0.0,0.0)
	if box_sound_cooldown > 0:
		box_sound_cooldown -= 1
	$Player/Rope.position = $Player/Cursor.position

	camera_stuff()

	$Player/ClipPrevention.position = $Player/Box.position
	$Player/ClipPrevention.target_position = box_prev-$Player/Box.position

	if $Player/ClipPrevention.is_colliding():
		$Player/Rope.num_segments = 1
		$Player/Rope.rope_length = 1.0
	box_vel = $Player/Box.position - box_prev
	box_prev = $Player/Box.position
	box_prev_vel = box_vel

	mouse_vel = $Player/Cursor.position - mouse_prev
	mouse_prev = $Player/Cursor.position
	$UI/UI/Combobar.value = global.combotimer

	if boxdetached:
		$Player/Cursor/Arrow.look_at(box_pos)

	$Camera2D/Locked/Clouds.region_rect.position.y = $Camera2D.position.y/6
	$Camera2D/Locked/CloudsFar.region_rect.position.y = ($Camera2D.position.y/10)-700



func _input(event):
	if event is InputEventMouseMotion:
		$Player/Cursor.velocity = event.relative * 100 * global.settings["mouse_sensitivity"] / 50
		$Player/Cursor.velocity.x = clamp($Player/Cursor.velocity.x,-16000,16000)
		$Player/Cursor.velocity.y = clamp($Player/Cursor.velocity.y,-16000,16000)

func detachbox():
	boxdetached = true
	var pi: RigidBody2D = load("res://objects/box_pickup.tscn").instantiate()
	pi.position = $Player/Box/Sprite2D.global_position
	pi.linear_velocity = box_prev_vel * 50 / 3
	pi.angular_velocity = box_prev_vel.x / 3
	add_child.call_deferred(pi)
	$Player/Box.enable = false
	$Player/Box.visible = false
	$Player/Cursor/Arrow.visible = true
	if global.combo > 0:
		whencombobreaks()
	if global.secretmode:
		DisplayServer.send_toast_notification("📦", "Your package got cut off...", preload("res://images/box/box0001.png"), Callable())

func attachbox():
	boxdetached = false
	$Pop.pitch_scale = randf_range(0.6,0.8)
	$Pop.play()
	$Player/Box.enable = true
	$Player/Box.visible = true
	$Player/Box.force_update = true # ???
	box_prev = $Player/Box.position
	box_prev_vel = Vector2.ZERO
	box_vel = Vector2.ZERO
	$Player/Cursor/Arrow.visible = false

func camera_stuff():
	if !changing_setting && !doingintro:
		if Input.is_action_just_pressed("up") and not Input.is_action_pressed("down"):
			if camvelocity > 0:
				camvelocity = 0.0
			camvelocity -= 8 * global.settings["camera_sensitivity"] / 50
		elif Input.is_action_just_pressed("down") and not Input.is_action_pressed("up"):
			if camvelocity < 0:
				camvelocity = 0.0
			camvelocity += 8 * global.settings["camera_sensitivity"] / 50

		# For keyboard users, holding the key keeps moving the camera
		if Input.is_action_pressed("up") and not Input.is_action_pressed("down"):
			camvelocity -= 1.5 * global.settings["camera_sensitivity"] / 50
		if Input.is_action_pressed("down") and not Input.is_action_pressed("up"):
			camvelocity += 1.5 * global.settings["camera_sensitivity"] / 50
		
		camvelocity = clamp(camvelocity,-100.0,100.0)

	if $Player/Cursor/DownCheck.is_colliding():
		if camvelocity > 0.0:
			camvelocity = 0.0
	if $Player/Cursor/UpCheck.is_colliding():
		if camvelocity < 0.0:
			camvelocity = 0.0
	camvelocity = lerp(camvelocity,0.0,0.06)
	$Camera2D.position.y += camvelocity
	$Player/Cursor.position.y += camvelocity

	if !tutorial:
		$Camera2D.position.y = clamp($Camera2D.position.y,-INF,lowestcamera)
	else:
		$Camera2D.position.y = clamp($Camera2D.position.y,-2600,lowestcamera)

	if $Camera2D.position.y == lowestcamera:
		if camvelocity > 0.0:
			camvelocity = 0.0
	if cam_shake > 0.0:
		cam_shake = lerp(cam_shake,0.0,0.1)
		$Camera2D.offset.x = randf_range(-cam_shake/4,cam_shake/4)
		$Camera2D.offset.y = randf_range(-cam_shake,cam_shake)
	else:
		cam_shake = 0.0
		$Camera2D.offset = Vector2(0.0,0.0)
	if tutorial:
		$Camera2D/Locked/BG.region_rect.position.y = $Camera2D.position.y / 5

func spawncrowd() -> void:
	if global.secretmode:
		if global.combo < 5:
			return
		var c: Sprite2D = load("res://objects/crowdperson.tscn").instantiate()
		c.position.x = randf_range(-1300, 1300)
		c.position.y = randf_range(600, 750)
		$Crowd/Tint.add_child(c)
		if $Crowd/Tint.get_child_count() > 8 && !$CrowdSFX.playing:
			$CrowdSFX.play()

func whencombobreaks() -> void: # sorry man
	$WompWomp.play()
	for i: Sprite2D in $Crowd/Tint.get_children():
		i.queue_free()
	$CrowdSFX.stop()

func box_area_entered(body):
	if box_prev_vel.length_squared() > 50:
		if box_sound_cooldown == 0:
			var volume: float = minf(box_prev_vel.length_squared() / 500 - 8, 8)
			$Player/Box/Hit.volume_db = volume
			$Player/Box/Hit.stream = [preload("res://sounds/box/hit1.wav"),preload("res://sounds/box/hit2.wav")].pick_random()
			$Player/Box/Hit.pitch_scale = randf_range(0.8,1.4)
			$Player/Box/Hit.play()
			box_sound_cooldown = 10
			var new_cam_shake = ((box_prev_vel.length_squared()*3)/1700)
			if cam_shake < new_cam_shake:
				cam_shake = new_cam_shake

			if cam_shake > 40:
				cam_shake = 40.0
			if body.get_parent().is_in_group("destructible"):
				if box_prev_vel.length_squared() > body.get_parent().get_parent().hardness:
					if body.get_parent().get_parent().object == "leaderboard":
						$Leaderboard.request_lb()
					body.destroy(box_prev_vel,$Player/Box.position)

func glow():
	global.glow = true
