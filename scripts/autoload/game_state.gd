extends Node

const START_SCENE := "res://scenes/world/village.tscn"
const PLAYER_STATE_SCRIPT = preload("res://scripts/data/player_state.gd")
const QUEST_STATE_SCRIPT = preload("res://scripts/data/quest_state.gd")
const BATTLE_RESULT_SCRIPT = preload("res://scripts/data/battle_result.gd")

var player = PLAYER_STATE_SCRIPT.new()
var quests = QUEST_STATE_SCRIPT.new()
var current_scene_path := START_SCENE
var spawn_marker := "start"
var pending_battle_enemy_id := ""
var game_completed := false
var last_battle_result = BATTLE_RESULT_SCRIPT.new()
var world_message := ""

func reset_game() -> void:
	player = PLAYER_STATE_SCRIPT.new()
	quests = QUEST_STATE_SCRIPT.new()
	current_scene_path = START_SCENE
	spawn_marker = "start"
	pending_battle_enemy_id = ""
	game_completed = false
	last_battle_result = BATTLE_RESULT_SCRIPT.new()
	world_message = opening_guidance_text()

func apply_save_payload(data: Dictionary) -> void:
	player.level = data["player"]["level"]
	player.xp = data["player"]["xp"]
	player.hp = data["player"]["hp"]
	player.max_hp = data["player"]["max_hp"]
	player.mp = data["player"]["mp"]
	player.max_mp = data["player"]["max_mp"]
	player.attack = data["player"]["attack"]
	player.defense = data["player"]["defense"]
	player.gold = data["player"]["gold"]
	player.potions = data["player"]["potions"]
	player.weapon_name = data["player"]["weapon_name"]
	player.accessory_name = data["player"]["accessory_name"]
	quests.main_stage = data["quests"]["main_stage"]
	quests.side_herb_done = data["quests"]["side_herb_done"]
	quests.side_charm_done = data["quests"]["side_charm_done"]
	quests.boss_defeated = data["quests"]["boss_defeated"]
	current_scene_path = data["world"]["current_scene_path"]
	spawn_marker = data["world"]["spawn_marker"]
	game_completed = data["world"]["game_completed"]

func current_objective_text() -> String:
	return quests.objective_text()

func opening_guidance_text() -> String:
	return "The village chief is waiting by the square. Press E near villagers and markers to interact."

func opening_intro_lines() -> PackedStringArray:
	return PackedStringArray([
		"Sunmeadow has felt strange since the old ruin began to glow again.",
		"Speak with the chief, gather clues, and follow the trail east.",
		"Take what aid you can in the village before you follow the trail east."
	])

func relic_discovery_lines() -> PackedStringArray:
	return PackedStringArray([
		"The relic wakes with a low, silver pulse beneath your hand.",
		"A cold answer rises from beyond the sealed stones.",
		"The ruin door yields at last. Whatever leads the corruption is waiting below."
	])

func battle_intro_text(enemy_id: String) -> String:
	match enemy_id:
		"warden":
			return "A deep bell-note rolls through the ruin. The Warden is awake."
		"wolf":
			return "Brush snaps nearby as the dusk wolf circles in."
		"slime":
			return "A slick shape shudders free of the wet grass."
		"sprite":
			return "Light twists sharply as a wild sprite darts into view."
		_:
			return "Something hostile steps into your path."

func ending_summary_lines() -> PackedStringArray:
	return PackedStringArray([
		"The ruin is quiet, and Sunmeadow can rest again.",
		"Level %d   Gold %d" % [player.level, player.gold],
		"Boss defeated  %s   Side quests %d/2" % [_yes_no(quests.boss_defeated), int(quests.side_herb_done) + int(quests.side_charm_done)],
		"Weapon %s   Charm %s" % [player.weapon_name, player.accessory_name]
	])

func _yes_no(value: bool) -> String:
	if value:
		return "Yes"
	return "No"
