extends CanvasLayer

@onready var score_ui: RichTextLabel = $UI/Score
@onready var combo_ui: RichTextLabel = $UI/Combobar/Combo
var prev_score := 0

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	score_ui.text = "Score: " + str(global.score)
	combo_ui.text = "x" + str(global.combomult)
	if global.combomult >= 3:
		combo_ui.text = "x" + str(global.combomult) + "!"
	if global.combomult >= 5:
		combo_ui.text = "x" + str(global.combomult) + "!!!"
	if global.score != prev_score:
		$UI.position.y = -10
	prev_score = global.score
	
		
	$UI.position.y = lerp($UI.position.y,0.0,0.1)
