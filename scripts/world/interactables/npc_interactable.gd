extends "res://scripts/world/interactables/interactable.gd"
class_name NPCInteractable

@export var dialogue_lines: PackedStringArray
@export var starts_main_quest := false
@export var completes_village_clues := false
@export var completes_main_quest := false
@export var grants_herb_sidequest := false
@export var grants_charm_sidequest := false
@export var acts_as_shop := false

func _game_state():
	return get_node_or_null("/root/GameState")

func interact() -> void:
	var game_state = _game_state()
	if game_state == null:
		return
	if starts_main_quest and game_state.quests.main_stage == "not_started":
		game_state.quests.start_main_quest()
		game_state.world_message = "The chief asks you to gather clues before leaving the village."
	elif completes_village_clues and game_state.quests.main_stage == "started":
		game_state.quests.mark_village_clues_complete()
		game_state.world_message = "The path east is clear. Search the field for the relic."
	elif completes_main_quest and game_state.quests.main_stage == "return_to_village":
		game_state.quests.complete_main_quest()
		game_state.world_message = "You returned with hope. The village can breathe again."
		get_tree().change_scene_to_file("res://scenes/ui/ending_screen.tscn")
	elif grants_herb_sidequest and not game_state.quests.side_herb_done:
		game_state.quests.complete_side_herb()
		game_state.player.gold += 8
		game_state.world_message = "The herbalist rewards your help with a few coins."
	elif grants_charm_sidequest and not game_state.quests.side_charm_done:
		game_state.quests.complete_side_charm()
		game_state.player.attack += 1
		game_state.player.accessory_name = "Bright Charm"
		game_state.world_message = "The artisan's charm sharpens your strikes."
	elif acts_as_shop and game_state.player.gold >= 6:
		game_state.player.gold -= 6
		game_state.player.potions += 1
		game_state.world_message = "You buy a potion and tuck it safely away."
