extends RefCounted

func run(root = null) -> Array[String]:
	var failures: Array[String] = []
	var save_manager := preload("res://scripts/autoload/save_manager.gd").new()
	var game_state := preload("res://scripts/autoload/game_state.gd").new()
	if root != null:
		root.root.add_child(game_state)
		root.root.add_child(save_manager)

	game_state.reset_game()
	game_state.player.gold = 77
	game_state.quests.start_main_quest()
	var payload := save_manager.build_save_payload(game_state)

	if payload["player"]["gold"] != 77:
		failures.append("expected save payload to include player gold")
	if payload["quests"]["main_stage"] != "started":
		failures.append("expected save payload to include quest stage")
	if payload["world"]["game_completed"] != false:
		failures.append("expected save payload to include completion flag")

	game_state.quests.mark_village_clues_complete()
	game_state.quests.mark_relic_found()
	game_state.quests.mark_boss_defeated()
	game_state.quests.complete_main_quest()
	game_state.game_completed = true
	game_state.player.level = 2
	game_state.player.gold = 58
	game_state.player.weapon_name = "Traveler Sword"
	game_state.player.accessory_name = "Bright Charm"
	game_state.quests.complete_side_herb()
	game_state.quests.complete_side_charm()
	var ending_summary := game_state.ending_summary_lines()
	if ending_summary[0] != "The ruin is quiet, and Sunmeadow can rest again.":
		failures.append("expected ending summary opening line")
	if "Level 2" not in ending_summary[1]:
		failures.append("expected ending summary to mention player level")
	if ending_summary[2] != "Boss defeated  Yes   Side quests 2/2":
		failures.append("expected ending summary to mention boss and side quest completion")
	if ending_summary[3] != "Weapon Traveler Sword   Charm Bright Charm":
		failures.append("expected ending summary to mention equipment summary")
	if root != null:
		save_manager.free()
		game_state.free()

	return failures
