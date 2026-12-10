extends Node




func _on_box_area_body_entered(body: Node2D) -> void:
	$"..".box_area_entered(body)
