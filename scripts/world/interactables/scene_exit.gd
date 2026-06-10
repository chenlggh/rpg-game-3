extends "res://scripts/world/interactables/interactable.gd"

@export_file("*.tscn") var target_scene_path := ""
@export var target_spawn_marker := ""
@export var required_stage := ""

func _game_state():
	return get_node_or_null("/root/GameState")

func interact() -> void:
	var game_state = _game_state()
	if game_state == null:
		return
	if required_stage != "" and game_state.quests.main_stage != required_stage:
		game_state.world_message = "You are not ready to leave yet."
		return
	game_state.current_scene_path = target_scene_path
	game_state.spawn_marker = target_spawn_marker
	if target_scene_path.contains("field"):
		game_state.world_message = "You leave the village path and step into the open field."
	elif target_scene_path.contains("dungeon"):
		game_state.world_message = "Cold air spills from the ruin as you cross the threshold."
	else:
		game_state.world_message = "You make your way onward."
	get_tree().change_scene_to_file(target_scene_path)
