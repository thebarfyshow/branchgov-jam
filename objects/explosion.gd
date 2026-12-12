extends Node2D

@onready var explosion: Sprite2D = $Explosionsprite

var start_transparency: int = 0

func _ready() -> void:
	explosion.scale = Vector2(1.5,1.5)
	# play sound here

func _process(_delta: float) -> void:
	
	if global.combo >= 25 and global.combo < 50:
		explosion.scale = explosion.scale.lerp(Vector2(2.5,2.5), 5 * _delta)
	if global.combo >= 50:
		explosion.scale = explosion.scale.lerp(Vector2(3.5,3.5), 5 * _delta)
	
	start_transparency += 1
	
	if start_transparency >= 30:
		explosion.modulate.a -= 0.02
	
	if explosion.modulate.a == 0:
		queue_free()
