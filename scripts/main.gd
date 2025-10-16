# Main.gd
extends Node

@onready var level_container = $LevelContainer
@onready var player = $Player

var current_level = null

func _ready():
	LevelManager.change_level.connect(load_level)
	LevelManager.restart_game.connect(restart)
	

func load_level(level_scene):
	if current_level != null:
		current_level.queue_free()

	current_level = level_scene.instantiate()
	level_container.add_child(current_level)
	
	var spawn_point = current_level.find_child("SpawnPoint")
	
	if spawn_point:
		player.global_position = spawn_point.global_position
		player.reset_player()
		player.show()
	else:
		print("ERROR: No 'SpawnPoint' node found in a new level!")

	LevelManager.finish_level_transition()


func restart():
	var current_index = LevelManager.current_level_index
	var current_level_scene = load(LevelManager.LEVEL_SCENE_PATHS[current_index])
	load_level(current_level_scene)
	
