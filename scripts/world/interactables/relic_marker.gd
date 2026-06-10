extends "res://scripts/world/interactables/interactable.gd"

var dialogue_lines: PackedStringArray = PackedStringArray()

func _game_state():
	return get_node_or_null("/root/GameState")

func interact() -> void:
	var game_state = _game_state()
	if game_state == null:
		return
	if game_state.quests.main_stage == "field_open":
		game_state.quests.mark_relic_found()
		dialogue_lines = game_state.relic_discovery_lines()
		game_state.world_message = dialogue_lines[2]
