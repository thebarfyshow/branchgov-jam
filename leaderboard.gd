extends CanvasLayer
var leaderboard_open = false
var users = []
var originalscale = Vector2(0.239,0.266)
var hovery_timer: int = -1
var page_offset = 0
func _ready() -> void:
	$Results.visible = false
	visible = false
# Called when the node enters the scene tree for the first time.
func open():
	leaderboard_open = true
	visible = true
	DisplayServer.mouse_set_mode(DisplayServer.MOUSE_MODE_VISIBLE)
	global.disable_pause = true
	$"..".process_mode = Node.PROCESS_MODE_DISABLED
	$Results.visible = true
	$Results/AnimationPlayer.play("Results")
	$Results/BG.play()

func shared() -> void: # this is so dumb
	if hovery_timer == -1:
		hovery_timer = 0
	hovery_timer += 1
	if hovery_timer % 4 == 1:
		$ProgressSFX.pitch_scale = 0.5 + float(hovery_timer) / 45
		$ProgressSFX.play()

func request_lb():
	global.disable_pause = true
	$Results/AnimationPlayer.stop()
	$Results/AnimationPlayer.seek(0)
	$"../Level/Leaderboard/Label".text = "Loading..."
	$GetLeaderboard.request("https://docs.google.com/spreadsheets/d/1Is-zozuG5NseP4Sd4CJIkCyBZyQZHtglTyc9fmWcryo/gviz/tq?tq=select%20A%2C%20B%2C%20C")

func _physics_process(delta: float) -> void:
	if leaderboard_open:
		if Input.is_action_just_pressed("down"):
			if page_offset < users.size()-4:
				page_offset += 1
				update_leaderboard()
		elif Input.is_action_just_pressed("up"):
			if page_offset > 0:
				page_offset -= 1
				update_leaderboard()
		for i in $Results/List.get_children():
			if i.get_node("Button").is_hovered():
				i.scale = lerp(i.scale,originalscale*1.05,0.2)
			else:
				i.scale = lerp(i.scale,originalscale,0.2)
		if Input.is_action_just_pressed("click"):
			for i in 8:
				if $Results/List.get_node(str(i)).get_node("Button").is_hovered():
					if i+page_offset < users.size():
						OS.shell_open(users[i+page_offset]["link"]) 
						$"../BongoIn".play()
						$Results/List.get_node(str(i)).get_node("Button").disabled = true
						$Results/List.get_node(str(i)).get_node("Button").disabled = false
		if $Results/FormButton.is_hovered():
			$Results/FormButton.scale = lerp($Results/FormButton.scale,Vector2(0.85,0.85),0.2)
			if Input.is_action_just_pressed("click"):
				OS.shell_open("https://forms.gle/dRtm6QgFdjn58MNX6")
				$Results/FormButton.disabled = true
				$Results/FormButton.disabled = false
				$"../BongoIn".play()
		else:
			$Results/FormButton.scale = lerp($Results/FormButton.scale,Vector2(0.8,0.8),0.2)
		hovery_stuff()
func _on_get_leaderboard_request_completed(result: int, response_code: int, headers: PackedStringArray, body: PackedByteArray) -> void:
	$"../Level/Leaderboard/Label".text = "Online Leaderboard"
	users = []
	if "INVALID_QUERY" in body.get_string_from_utf8() or body.get_string_from_utf8() == "":
		$"../Level/Leaderboard/Label".text = "No Runs Found"
	else:
		var lbdata = body.get_string_from_utf8().split('"table":')[1]
		lbdata = lbdata.left(-3)
		lbdata = JSON.parse_string(lbdata)
		for i in lbdata.rows:
			users.append({"name":i["c"][0]["v"],"score":i["c"][1]["v"],"link":i["c"][2]["v"]})
	users.sort_custom(sort_by_score)
	page_offset = 0
	update_leaderboard()
	open()
func sort_by_score(a,b):
	if a.score > b.score:
		return true
	else:
		return false

func hovery_stuff():
	$Results/Exit.scale = lerp($Results/Exit.scale,Vector2(0.5,0.5),0.1)
	if DisplayServer.window_is_focused() && Rect2(Vector2(-65, -65), Vector2(130, 130)).has_point($Results/Exit.get_local_mouse_position()):
		$Results/Exit.scale = lerp($Results/Exit.scale,Vector2(0.6,0.6),0.3)
		shared()
		if hovery_timer > 45:
			leaderboard_open = false
			global.disable_pause = false
			global.paused = false
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
			$"..".process_mode = Node.PROCESS_MODE_INHERIT
			visible = false
			$"../Player/Cursor".position.x -= 300
			$"../BongoOut".play()
	else:
		hovery_timer = -1
	if hovery_timer != -1:
		$Progress.value = 45 - hovery_timer
	else:
		$Progress.value = 0

func update_leaderboard():
	for i in 8:
		if i+page_offset < users.size():
			$Results/List.get_node(str(i)).text = str(i+page_offset+1,". ",users[i+page_offset]["name"],": ",int(users[i+page_offset]["score"]))
		else:
			$Results/List.get_node(str(i)).text = ""
