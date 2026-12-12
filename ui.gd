extends CanvasLayer

@onready var score_ui: RichTextLabel = $UI/Score
@onready var combo_ui: RichTextLabel = $UI/Combobar/Combo

@onready var timer_bar_ui: TextureProgressBar = $TimerUI/TimeBar
@onready var timer_ui: RichTextLabel = $TimerUI/TimeBar/Time

var prev_score := 0
var score_text := 0.0

var time_left: float = 6 #originally 121
var minutes: int = 0
var seconds: int = 0
var opened_results = false

func _ready() -> void:
	if !$"..".tutorial:
		$Results.visible = false
	
func _physics_process(_delta: float) -> void:

	# Score and combo
	score_text = lerp(score_text,float(global.score),0.2)
	score_ui.text = str(ceili(score_text))
	combo_ui.text = ""
	if global.combo >= 1:
		combo_ui.text = "Combo x" + str(global.combo)
	if global.combo >= 10:
		combo_ui.text = "Combo x" + str(global.combo) + "!"
	if global.combo >= 25:
		combo_ui.text = "Combo x" + str(global.combo) + "!!!"
	if global.combo >= 50:
		combo_ui.text = "Combo x" + str(global.combo) + "!!!!!"
	if global.combo >= 100:
		combo_ui.text = "Combo x" + str(global.combo) + "!?!?!"
	if global.score != prev_score:
		$UI.position.y = -10
	prev_score = global.score
	var s: float = randf_range(1, 2)
	$Speedlines.scale = lerp($Speedlines.scale, Vector2(s, s), 0.25)
	$Speedlines.modulate.a = clamp(float(global.combo) / 10 - 0.5, 0, 1)
	$UI.position.y = lerp($UI.position.y,0.0,0.1) #ui bounce animation

	# Timer
	if !$"..".tutorial:
		time_left -= _delta
		minutes = int(floor(time_left) / 60)
		seconds = int(time_left) % 60
		timer_bar_ui.value = time_left
		timer_ui.text = "%d:%02d" % [minutes, seconds]
		if time_left == 0:
			print("shit")
		if time_left < 31:
			timer_ui.add_theme_color_override("default_color", Color.RED)
		if time_left < 0:
			if !opened_results:
				show_stats()
				opened_results = true
			timer_ui.text = "Time's up!"

func show_stats():
	$UI.visible = false
	$TimerUI.visible = false
	$"..".process_mode = Node.PROCESS_MODE_DISABLED
	$"../BGM".stop()
	$Results.visible = true
	$Results/AnimationPlayer.play("Results")
	$Results/BG.play()
