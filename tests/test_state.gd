extends RefCounted

func run(root = null) -> Array[String]:
	var failures: Array[String] = []

	var player := preload("res://scripts/data/player_state.gd").new()
	if player.level != 1:
		failures.append("expected default level to be 1")
	if player.hp != player.max_hp:
		failures.append("expected hp to start full")

	player.grant_xp(120)
	if player.level != 2:
		failures.append("expected grant_xp to level up once")

	var quests := preload("res://scripts/data/quest_state.gd").new()
	quests.start_main_quest()
	if quests.main_stage != "started":
		failures.append("expected main quest to enter started stage")

	var game_state := preload("res://scripts/autoload/game_state.gd").new()
	if root != null:
		root.root.add_child(game_state)
	game_state.reset_game()
	if game_state.current_scene_path != "res://scenes/world/village.tscn":
		failures.append("expected new game to start in village")
	if game_state.spawn_marker != "start":
		failures.append("expected new game spawn marker to be start")
	if game_state.world_message != "The village chief is waiting by the square. Press E near villagers and markers to interact.":
		failures.append("expected new game to set opening guidance message")
	var intro_lines: PackedStringArray = game_state.opening_intro_lines()
	if intro_lines.size() != 3:
		failures.append("expected opening intro to contain three lines")
	if intro_lines[2] != "Take what aid you can in the village before you follow the trail east.":
		failures.append("expected opening intro to include travel guidance")
	if game_state.battle_intro_text("warden") != "A deep bell-note rolls through the ruin. The Warden is awake.":
		failures.append("expected boss warning text for warden encounter")
	if root != null:
		game_state.free()

	return failures
