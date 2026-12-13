extends Node2D

@onready var hit_score_anim: RichTextLabel = $HitScore

var start_transparency: int = 0

func _ready() -> void:
	pass

func _physics_process(delta: float) -> void:
	
	hit_score_anim.position.y = lerp(hit_score_anim.position.y,-100.0,0.1)
	
	start_transparency += 1
	
	if start_transparency >= 10:
		hit_score_anim.modulate.a -= 0.02
	
	if hit_score_anim.modulate.a == 0:
		queue_free()
