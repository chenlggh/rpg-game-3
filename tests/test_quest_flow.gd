extends RefCounted

func run(root = null) -> Array[String]:
	var failures: Array[String] = []
	var game_state := preload("res://scripts/autoload/game_state.gd").new()
	if root != null:
		root.root.add_child(game_state)
	game_state.reset_game()
	game_state.quests.start_main_quest()
	if game_state.quests.objective_text() != "Speak with the villagers and gather clues.":
		failures.append("expected started quest objective text")
	game_state.quests.mark_village_clues_complete()
	if game_state.quests.main_stage != "field_open":
		failures.append("expected village clues to unlock field")
	if game_state.quests.objective_text() != "Travel east and inspect the old relic in the field.":
		failures.append("expected field objective text after village clues")

	game_state.quests.mark_relic_found()
	if game_state.quests.main_stage != "dungeon_open":
		failures.append("expected relic to unlock dungeon")
	if game_state.quests.objective_text() != "Enter the ruin and defeat the source of the corruption.":
		failures.append("expected dungeon objective text after relic discovery")
	var relic_lines: PackedStringArray = game_state.relic_discovery_lines()
	if relic_lines.size() != 3:
		failures.append("expected relic discovery to provide three story lines")
	if relic_lines[1] != "A cold answer rises from beyond the sealed stones.":
		failures.append("expected relic discovery middle line to foreshadow the boss")

	game_state.quests.mark_boss_defeated()
	if game_state.quests.main_stage != "return_to_village":
		failures.append("expected boss defeat to require village turn-in")
	if game_state.quests.objective_text() != "Return to the village chief and report what happened.":
		failures.append("expected return objective text after boss defeat")

	game_state.quests.complete_main_quest()
	if game_state.quests.main_stage != "completed":
		failures.append("expected completed main quest after village return")
	if game_state.quests.objective_text() != "The village is safe for now.":
		failures.append("expected completed objective text after turn-in")

	game_state.quests.complete_side_herb()
	if not game_state.quests.side_herb_done:
		failures.append("expected herb side quest to complete")

	game_state.quests.complete_side_charm()
	if not game_state.quests.side_charm_done:
		failures.append("expected charm side quest to complete")

	game_state.current_scene_path = "res://scenes/world/field.tscn"
	game_state.spawn_marker = "from_village"
	if game_state.current_scene_path != "res://scenes/world/field.tscn":
		failures.append("expected scene transfer target to be field")
	if root != null:
		game_state.free()

	return failures
