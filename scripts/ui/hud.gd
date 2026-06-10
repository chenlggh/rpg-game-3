extends CanvasLayer

@onready var hp_label: Label = %HPLabel
@onready var mp_label: Label = %MPLabel
@onready var gold_label: Label = %GoldLabel
@onready var quest_label: Label = %QuestLabel
@onready var objective_label: Label = %ObjectiveLabel
@onready var message_label: Label = %MessageLabel

func refresh() -> void:
	var game_state = get_node_or_null("/root/GameState")
	if game_state == null:
		hp_label.text = "HP --/--"
		mp_label.text = "MP --/--"
		gold_label.text = "Gold --"
		quest_label.text = "Quest: preview"
		objective_label.text = "Objective: explore the village"
		message_label.text = "Status: prototype preview"
		return
	hp_label.text = "HP %d/%d" % [game_state.player.hp, game_state.player.max_hp]
	mp_label.text = "MP %d/%d" % [game_state.player.mp, game_state.player.max_mp]
	gold_label.text = "Gold %d" % game_state.player.gold
	quest_label.text = "Quest: %s" % _quest_title(game_state.quests.main_stage)
	objective_label.text = "Objective: %s" % game_state.current_objective_text()
	message_label.text = "Status: %s" % game_state.world_message

func _quest_title(stage: String) -> String:
	match stage:
		"not_started":
			return "A Quiet Morning"
		"started":
			return "Signs of Change"
		"field_open":
			return "Trail Through the Field"
		"dungeon_open":
			return "Into the Ruin"
		"return_to_village":
			return "Home With the Answer"
		"completed":
			return "Light Restored"
		_:
			return stage.capitalize()
