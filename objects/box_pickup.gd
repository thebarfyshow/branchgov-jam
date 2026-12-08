extends RigidBody2D
var hover: bool
func _ready() -> void:
	$AnimatedSprite2D.play()
func _process(_delta: float) -> void:
	var wee: float = 0.204 + 0.05 * int(hover)
	$AnimatedSprite2D.scale = lerp($AnimatedSprite2D.scale, Vector2(wee, wee), 0.4)
	queue_redraw()
	if hover && Input.is_action_just_pressed(&"click"):
		$/root/Level.attachbox()
		queue_free()
func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.name == &"Cursor":
		hover = true
		$AnimatedSprite2D.modulate = Color(2, 2, 2)
func _on_area_2d_body_exited(body: Node2D) -> void:
	if body.name == &"Cursor":
		hover = false
		$AnimatedSprite2D.modulate = Color(1, 1, 1)
func _draw() -> void:
	draw_line(Vector2(0, 0), to_local($/root/Level/Player/Cursor.position), Color(1, 0, 0.5, 0.5), 3, true)
