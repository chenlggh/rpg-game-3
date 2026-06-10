extends Control

const ENEMY_LOOKUP := {
	"slime": {"id": "slime", "display_name": "Forest Slime", "max_hp": 12, "attack": 3, "defense": 0, "xp_reward": 25, "gold_reward": 8},
	"wolf": {"id": "wolf", "display_name": "Dusk Wolf", "max_hp": 18, "attack": 5, "defense": 1, "xp_reward": 40, "gold_reward": 12},
	"sprite": {"id": "sprite", "display_name": "Wild Sprite", "max_hp": 16, "attack": 6, "defense": 1, "xp_reward": 45, "gold_reward": 15},
	"warden": {"id": "warden", "display_name": "Ruin Warden", "max_hp": 40, "attack": 8, "defense": 2, "xp_reward": 120, "gold_reward": 35}
}
const ENEMY_DATA_SCRIPT = preload("res://scripts/data/enemy_data.gd")
const BATTLE_RESULT_SCRIPT = preload("res://scripts/data/battle_result.gd")

@onready var status_label: Label = %StatusLabel
@onready var enemy_label: Label = %EnemyLabel
@onready var attack_button: Button = %AttackButton
@onready var skill_a_button: Button = %SkillAButton
@onready var skill_b_button: Button = %SkillBButton
@onready var potion_button: Button = %PotionButton
@onready var battle_hint_label: Label = %BattleHintLabel
@onready var enemy_panel: Panel = %EnemyPanel

var enemy
var enemy_hp := 0
var game_state_override = null

func _game_state():
	if game_state_override != null:
		return game_state_override
	return get_node_or_null("/root/GameState")

func _ready() -> void:
	var game_state = _game_state()
	var enemy_id := "slime"
	if game_state != null and game_state.pending_battle_enemy_id != "":
		enemy_id = game_state.pending_battle_enemy_id
	setup(enemy_id)
	attack_button.pressed.connect(func(): _on_action("attack"))
	skill_a_button.pressed.connect(func(): _on_action("arc_slash"))
	skill_b_button.pressed.connect(func(): _on_action("focus_burst"))
	potion_button.pressed.connect(func(): _on_action("potion"))
	_refresh_text()
	_refresh_enemy_visual()

func setup(enemy_id: String) -> void:
	enemy = ENEMY_DATA_SCRIPT.new().setup(ENEMY_LOOKUP.get(enemy_id, ENEMY_LOOKUP["slime"]))
	enemy_hp = enemy.max_hp
	_refresh_enemy_visual()

func perform_player_action(action_id: String):
	var result = BATTLE_RESULT_SCRIPT.new()
	var game_state = _game_state()
	if game_state == null:
		result.outcome = "lose"
		return result

	if action_id == "attack":
		var attack_damage: int = game_state.player.basic_attack_damage(enemy)
		enemy_hp -= attack_damage
		game_state.world_message = "You struck %s for %d damage." % [enemy.display_name, attack_damage]
	elif action_id == "arc_slash" and game_state.player.mp >= 3:
		game_state.player.consume_mp_for_skill("arc_slash")
		var slash_damage: int = game_state.player.skill_damage("arc_slash", enemy)
		enemy_hp -= slash_damage
		game_state.world_message = "Arc Slash carved through %s for %d damage." % [enemy.display_name, slash_damage]
	elif action_id == "focus_burst" and game_state.player.mp >= 5:
		game_state.player.consume_mp_for_skill("focus_burst")
		var burst_damage: int = game_state.player.skill_damage("focus_burst", enemy)
		enemy_hp -= burst_damage
		game_state.world_message = "Focus Burst flared for %d damage." % burst_damage
	elif action_id == "potion":
		game_state.player.use_potion()
		game_state.world_message = "You steady yourself and drink a potion."
	else:
		game_state.world_message = "%s watches for an opening." % enemy.display_name

	if enemy_hp <= 0:
		result.outcome = "win"
		result.enemy_id = enemy.id
		result.xp_reward = enemy.xp_reward
		result.gold_reward = enemy.gold_reward
		game_state.player.grant_rewards(result.xp_reward, result.gold_reward)
		if enemy.id == "warden":
			game_state.quests.mark_boss_defeated()
			game_state.game_completed = true
			game_state.current_scene_path = "res://scenes/world/village.tscn"
			game_state.spawn_marker = "from_dungeon"
			game_state.world_message = "The Ruin Warden falls. Return to the village with the truth."
		else:
			game_state.world_message = "%s is defeated. The road ahead opens." % enemy.display_name
		game_state.last_battle_result = result
		return result

	var incoming_damage: int = max(1, enemy.attack - game_state.player.defense)
	game_state.player.hp -= incoming_damage
	if game_state.player.hp <= 0:
		result.outcome = "lose"
		game_state.world_message = "%s overwhelms you." % enemy.display_name
		game_state.last_battle_result = result
		return result

	result.outcome = "ongoing"
	game_state.world_message += " %s hits back for %d." % [enemy.display_name, incoming_damage]
	game_state.last_battle_result = result
	return result

func _on_action(action_id: String) -> void:
	var result = perform_player_action(action_id)
	_refresh_text()
	_refresh_enemy_visual()
	if result.outcome == "win":
		if enemy.id == "warden":
			status_label.text = "Victory! The ruin grows quiet. +%d XP +%d Gold" % [result.xp_reward, result.gold_reward]
		else:
			status_label.text = "Victory! +%d XP +%d Gold" % [result.xp_reward, result.gold_reward]
		await get_tree().create_timer(0.5).timeout
		var game_state = _game_state()
		if game_state != null:
			get_tree().change_scene_to_file(game_state.current_scene_path)
	elif result.outcome == "lose":
		status_label.text = "You fell in battle."
		await get_tree().create_timer(0.5).timeout
		var game_state = _game_state()
		if game_state != null:
			game_state.reset_game()
		get_tree().change_scene_to_file("res://scenes/main/main.tscn")

func _refresh_text() -> void:
	var game_state = _game_state()
	if game_state == null:
		enemy_label.text = "%s HP %d/%d" % [enemy.display_name, max(enemy_hp, 0), enemy.max_hp]
		status_label.text = "Battle preview"
		battle_hint_label.text = "Choose an action."
		return
	enemy_label.text = "%s HP %d/%d" % [enemy.display_name, max(enemy_hp, 0), enemy.max_hp]
	status_label.text = "HP %d/%d  MP %d/%d  Potions %d" % [game_state.player.hp, game_state.player.max_hp, game_state.player.mp, game_state.player.max_mp, game_state.player.potions]
	if enemy.id == "warden":
		battle_hint_label.text = "Boss: survive the counterattack and finish the guardian."
	else:
		battle_hint_label.text = "Press the advantage before %s can answer." % enemy.display_name

func _refresh_enemy_visual() -> void:
	if enemy_panel == null or enemy == null:
		return
	var ratio: float = float(max(enemy_hp, 0)) / float(max(enemy.max_hp, 1))
	if enemy.id == "warden":
		enemy_panel.self_modulate = Color(0.55 + 0.25 * ratio, 0.18 + 0.05 * ratio, 0.2 + 0.05 * ratio, 1)
	else:
		enemy_panel.self_modulate = Color(0.25 + 0.35 * ratio, 0.35 + 0.25 * ratio, 0.3 + 0.15 * ratio, 1)
