extends RefCounted
class_name QuestState

var main_stage := "not_started"
var side_herb_done := false
var side_charm_done := false
var boss_defeated := false

func objective_text() -> String:
	match main_stage:
		"not_started":
			return "Speak with the village chief to begin the investigation."
		"started":
			return "Speak with the villagers and gather clues."
		"field_open":
			return "Travel east and inspect the old relic in the field."
		"dungeon_open":
			return "Enter the ruin and defeat the source of the corruption."
		"return_to_village":
			return "Return to the village chief and report what happened."
		"completed":
			return "The village is safe for now."
		_:
			return "Continue the investigation."

func start_main_quest() -> void:
	main_stage = "started"

func mark_village_clues_complete() -> void:
	if main_stage == "started":
		main_stage = "field_open"

func mark_relic_found() -> void:
	if main_stage == "field_open":
		main_stage = "dungeon_open"

func mark_boss_defeated() -> void:
	main_stage = "return_to_village"
	boss_defeated = true

func complete_main_quest() -> void:
	if boss_defeated:
		main_stage = "completed"

func complete_side_herb() -> void:
	side_herb_done = true

func complete_side_charm() -> void:
	side_charm_done = true
