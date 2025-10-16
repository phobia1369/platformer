extends Camera2D

@export var target: Node2D
@export var stop_follow_y = 650

func _process(delta):
	if target:
		if target.global_position.y < stop_follow_y:
			global_position = target.global_position
