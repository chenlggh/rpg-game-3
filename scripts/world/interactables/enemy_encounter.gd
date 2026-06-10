extends "res://scripts/world/interactables/interactable.gd"

@export var enemy_id := "slime"

func _game_state():
	return get_node_or_null("/root/GameState")

func interact() -> void:
	var game_state = _game_state()
	if game_state == null:
		return
	game_state.pending_battle_enemy_id = enemy_id
	game_state.world_message = "A %s rushes in from the wilds." % enemy_id.capitalize()
	get_tree().change_scene_to_file("res://scenes/battle/battle.tscn")
