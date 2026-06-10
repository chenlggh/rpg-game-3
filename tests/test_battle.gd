extends RefCounted

func run(root = null) -> Array[String]:
	var failures: Array[String] = []
	var player := preload("res://scripts/data/player_state.gd").new()
	var slime := preload("res://scripts/data/enemy_data.gd").new().setup({
		"id": "slime",
		"display_name": "Forest Slime",
		"max_hp": 12,
		"attack": 3,
		"defense": 0,
		"xp_reward": 25,
		"gold_reward": 8
	})

	var damage := player.basic_attack_damage(slime)
	if damage < 1:
		failures.append("expected basic attack damage to be at least 1")

	player.consume_mp_for_skill("arc_slash")
	if player.mp != 7:
		failures.append("expected arc slash to cost 3 mp")

	player.grant_rewards(slime.xp_reward, slime.gold_reward)
	if player.gold != 23:
		failures.append("expected reward gold to be applied")

	var battle_scene := load("res://scenes/battle/battle.tscn")
	var battle = battle_scene.instantiate()
	var game_state = preload("res://scripts/autoload/game_state.gd").new()
	if root != null:
		root.root.add_child(game_state)
		root.root.add_child(battle)
	game_state.reset_game()
	game_state.pending_battle_enemy_id = "warden"
	battle.game_state_override = game_state
	battle.setup("warden")
	battle.enemy_hp = 1
	var result = battle.perform_player_action("attack")
	if result.outcome != "win":
		failures.append("expected boss battle finishing blow to win")
	if game_state.quests.main_stage != "return_to_village":
		failures.append("expected boss win to move quest to return stage")
	if not game_state.game_completed:
		failures.append("expected boss win to mark game completed")
	if game_state.current_scene_path != "res://scenes/world/village.tscn":
		failures.append("expected boss win to return player to village scene")
	if root != null:
		battle.queue_free()
		game_state.free()

	return failures
