extends Node2D
var direction: int = 1
func _ready() -> void:
	update()
	$AnimatedSprite2D.frame = randi_range(0,7)
func _physics_process(_delta: float) -> void:
	position.x = wrapf(position.x + direction * 8, -600, 1800)
func update():
	if direction == -1:
		scale.x = -1

func _on_area_2d_area_entered(area: Area2D) -> void:
	if area.is_in_group(&"ropevaguebox") && !$/root/Level.boxdetached && global.i_frames == 0:
		$/root/Level.detachbox()
		$Snip.pitch_scale = randf_range(0.8,1.2)
		$Snip.play()
		global.stats["drops"] += 1
		if global.combo > 0:
			global.combo = 0
			global.combotimer = 0
			global.combodropped = true
			print("Rope cut! Combo ended.")
