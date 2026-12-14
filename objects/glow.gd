extends Sprite2D

func _ready() -> void:
	modulate.a = 0.0
	if global.glow:
		modulate.a = 1.0
func _physics_process(delta: float) -> void:
	if global.glow:
		modulate.a = lerp(modulate.a,1.0,0.01)
