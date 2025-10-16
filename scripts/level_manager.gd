
extends Node

signal change_level(level_scene)
signal player_hit_by_mob
signal restart_game

const LEVEL_SCENE_PATHS = [
	"res://scenes/levels/level1.tscn",
	"res://scenes/levels/level2.tscn"
]


var current_level_index = 0 
var is_transitioning = false

func _ready():
	var first_level = load(LEVEL_SCENE_PATHS[current_level_index])
	call_deferred("emit_signal", "change_level", first_level)

func level_completed():
	if is_transitioning:
		return

	is_transitioning = true
	current_level_index += 1
	
	if current_level_index >= LEVEL_SCENE_PATHS.size():
		print("u win frog")
	else:
		var next_level = load(LEVEL_SCENE_PATHS[current_level_index])
		call_deferred("emit_signal", "change_level", next_level)

func finish_level_transition():
	is_transitioning = false

func game_over():
	if is_transitioning:
		return
	
	emit_signal("restart_game")
