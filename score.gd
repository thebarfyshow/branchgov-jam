extends CanvasLayer

@onready var score_ui: RichTextLabel = $UI/Score
@onready var combo_ui: RichTextLabel = $UI/Combobar/Combo
var prev_score := 0
var score_text := 0.0
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(_delta: float) -> void:
	score_text = lerp(score_text,float(global.score),0.2)
	score_ui.text = str(ceili(score_text))
	combo_ui.text = ""
	if global.combo >= 1:
		combo_ui.text = "Combo x" + str(global.combo)
	if global.combo >= 10:
		combo_ui.text = "Combo x" + str(global.combo) + "!"
	if global.combo >= 20:
		combo_ui.text = "Combo x" + str(global.combo) + "!!!"
	if global.score != prev_score:
		$UI.position.y = -10
	prev_score = global.score
	var s: float = randf_range(1, 2)
	$Speedlines.scale = lerp($Speedlines.scale, Vector2(s, s), 0.25)
	$Speedlines.modulate.a = clamp(float(global.combo) / 10 - 0.5, 0, 1)
	$UI.position.y = lerp($UI.position.y,0.0,0.1) # ??? what is this line for
