extends Node

const SAVE_PATH := "user://save_game.json"

func _game_state():
	return get_node_or_null("/root/GameState")

func build_save_payload(state: Node) -> Dictionary:
	return {
		"player": {
			"level": state.player.level,
			"xp": state.player.xp,
			"hp": state.player.hp,
			"max_hp": state.player.max_hp,
			"mp": state.player.mp,
			"max_mp": state.player.max_mp,
			"attack": state.player.attack,
			"defense": state.player.defense,
			"gold": state.player.gold,
			"potions": state.player.potions,
			"weapon_name": state.player.weapon_name,
			"accessory_name": state.player.accessory_name
		},
		"quests": {
			"main_stage": state.quests.main_stage,
			"side_herb_done": state.quests.side_herb_done,
			"side_charm_done": state.quests.side_charm_done,
			"boss_defeated": state.quests.boss_defeated
		},
		"world": {
			"current_scene_path": state.current_scene_path,
			"spawn_marker": state.spawn_marker,
			"game_completed": state.game_completed
		}
	}

func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)

func save_game() -> void:
	var state = _game_state()
	if state == null:
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	file.store_string(JSON.stringify(build_save_payload(state)))

func load_game() -> void:
	if not has_save():
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	var data: Variant = JSON.parse_string(file.get_as_text())
	var state = _game_state()
	if data is Dictionary and state != null:
		state.apply_save_payload(data)
