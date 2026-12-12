extends Node2D
@export var direction: float = 1

@onready var knife: Node2D = $"."

func _physics_process(_delta: float) -> void:
	knife.rotation_degrees += 7.5 * direction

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
