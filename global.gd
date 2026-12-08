extends Node
# cool effect
var freezeframes: int = 0
func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	process_mode = Node.PROCESS_MODE_ALWAYS
func _process(_delta: float) -> void:
	# convenient
	if Input.is_action_just_pressed(&"debug"):
		if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		elif Input.get_mouse_mode() == Input.MOUSE_MODE_VISIBLE:
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	# must remove later
	if Input.is_action_just_pressed(&"debug2"):
		freezeframes = 15
	if freezeframes:
		get_tree().paused = true
		# replace with get_node_or_null check eventually
		$/root/Level/Player/Rope.pause = true
		freezeframes -= 1
	else:
		get_tree().paused = false
		$/root/Level/Player/Rope.pause = false
