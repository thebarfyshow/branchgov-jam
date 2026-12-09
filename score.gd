extends CanvasLayer

@onready var score_ui: RichTextLabel = $UI/Score
@onready var combo_ui: RichTextLabel = $UI/Combobar/Combo
var prev_score := 0
var score_text := 0.0
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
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
	
		
	$UI.position.y = lerp($UI.position.y,0.0,0.1)
