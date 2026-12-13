extends RigidBody2D

@export var combo_timer_refill: int = 0
@export var score_value: int = 50

const hit_score_anim_scene = preload("res://objects/hit_score_anim.tscn")
var shake = 0.0
var destroyed = false
func _ready() -> void:
	freeze = true
func _physics_process(_delta: float) -> void:
	if ["dummy","leaderboard"].has($"../..".object):
		if shake > 0.0:
			$"../../Main".offset.x = randf_range(-shake,shake)
			$"../../Main".offset.y = randf_range(-shake,shake)
		else:
			$"../../Main".offset.x = 0.0
			$"../../Main".offset.y = 0.0
		shake = lerp(shake,0.0,0.1)
	if is_in_group("trashcan"):
		if $"../..".destroycount == $"../..".original_destroycount:
			$CollisionPolygon2D.disabled = true
		else:
			$CollisionPolygon2D.disabled = false
	if destroyed:
		modulate.a -= 0.005
		if modulate.a < 0.0:
			queue_free()
func destroy(velocity,score_position):
	if ["dummy","leaderboard"].has($"../..".object):
		shake = clamp(velocity.length_squared()/200,0,300.0)
		return
	if is_in_group("trashcan"):
		if $"../..".destroycount == $"../..".original_destroycount:
			return
	if !destroyed:

		if score_position != null:
			if is_in_group("car"):
				$"../../Honk".play()

			if get_tree().current_scene.scene_file_path == "res://level.tscn":
				global.score += int(snappedi((score_value * global.combomult), 10))
				print("Multiplier: " + str(global.combomult))
				print("Object Score: " + str(score_value * global.combomult))
				if global.combotimer > 0:
					global.combotimer += combo_timer_refill
				if global.combotimer > 180:
					global.combotimer = 180
				if is_in_group("sign"):
					global.stats["total_objects"] += 1
					global.stats["sign"] += 1
				var show_hit_score = hit_score_anim_scene.instantiate()
				show_hit_score.global_position = score_position
				show_hit_score.z_index = 5
				show_hit_score.get_node("HitScore").text = str(int(snappedi((score_value * global.combomult), 10)))
				get_tree().current_scene.add_child(show_hit_score)

		$"../..".start_destruction()
		$"../..".destroycount -= 1
		destroyed = true
		set_deferred("freeze",false)
		linear_velocity = Vector2(randf_range(-300.0,300.0),randf_range(-600.0,-150.0))
		linear_velocity += velocity*8
		set_collision_layer_value(1,false)
		set_collision_layer_value(2,false)
