extends RigidBody2D
var hover: bool
var hover_timer := 0
func _ready() -> void:
	$AnimatedSprite2D.play()
	$HUD.rotation = -rotation
	$HUD.visible = false
func _physics_process(delta: float) -> void:
	$/root/Level.box_pos = position
	var wee: float = 0.204 + 0.05 * int(hover)
	$AnimatedSprite2D.scale = lerp($AnimatedSprite2D.scale, Vector2(wee, wee), 0.4)

	
	if hover:
		$AnimatedSprite2D.modulate = lerp($AnimatedSprite2D.modulate,Color(1.5, 1.5, 1.5),0.1)
		$HUD.visible = true
		hover_timer += 1
		if hover_timer >= 10:
			$/root/Level.attachbox()
			queue_free()
			
			global.i_frames = 20
	else:
		$AnimatedSprite2D.modulate = lerp($AnimatedSprite2D.modulate,Color(1, 1, 1),0.1)
		$HUD.visible = false
		hover_timer = 0
		
	$HUD/HoverBar.value = hover_timer
	$HUD.rotation = -rotation
	if position.x < -380:
		position.x = -300
	if position.x > 1650:
		position.x = 1580
func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.name == &"Cursor":
		hover = true
		
func _on_area_2d_body_exited(body: Node2D) -> void:
	if body.name == &"Cursor":
		hover = false
		
