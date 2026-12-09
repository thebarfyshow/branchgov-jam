extends Sprite2D
func _ready() -> void:
	texture = load("res://images/crowd/" + [
		"basketballing",
		"coolbike",
		"doingyoga",
		"ninjagrandpa",
		"playinginstrumentithink"].pick_random() + ".png")
	var s: Tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT).set_loops()
	s.tween_property(self, "rotation", 0.1, 0.75)
	s.tween_property(self, "rotation", -0.1, 0.75)
	var b: Tween = create_tween().set_trans(Tween.TRANS_QUAD).set_loops()
	b.set_ease(Tween.EASE_IN)
	b.tween_property(self, "scale:y", 0.9, 0.375)
	b.set_ease(Tween.EASE_OUT)
	b.tween_property(self, "scale:y", 1.1, 0.375)
	var p: Tween = create_tween().set_trans(Tween.TRANS_QUAD).set_loops()
	p.set_ease(Tween.EASE_OUT)
	p.tween_property(self, "offset:y", -100, 0.4)
	p.set_ease(Tween.EASE_IN)
	p.tween_property(self, "offset:y", 0, 0.4)
