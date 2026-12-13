extends Node2D

@onready var explosion: Sprite2D = $Explosionsprite
@onready var explosion_sfx: AudioStreamPlayer = $ExplosionSFX

var start_transparency: int = 0

func _ready() -> void:
	explosion.scale = Vector2(1.5,1.5)
	if global.combo >= 25 and global.combo < 50:
		explosion_sfx.volume_db = -10
	if global.combo >= 50:
		explosion_sfx.volume_db = -5
	explosion_sfx.play()

func _physics_process(_delta: float) -> void:
	if global.combo >= 25 and global.combo < 50:
		explosion.scale = explosion.scale.lerp(Vector2(2.5,2.5), 5 * _delta)
	if global.combo >= 50:
		explosion.scale = explosion.scale.lerp(Vector2(3.5,3.5), 5 * _delta)
	
	start_transparency += 1
	
	if start_transparency >= 30:
		explosion.modulate.a -= 0.02
	
	if explosion.modulate.a == 0:
		queue_free()
