extends CanvasLayer

@onready var score_ui: RichTextLabel = $Score
@onready var combo_ui: RichTextLabel = $Combo
@onready var combo_timer_ui: RichTextLabel = $ComboTimer

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	score_ui.text = "Score: " + str(global.score)
	combo_ui.text = "Combo: " + str(global.combo)
	combo_timer_ui.text = "Combo Timer: " + str(global.combotimer)
