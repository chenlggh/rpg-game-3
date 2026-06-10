extends Control

@onready var summary_label: Label = %SummaryLabel
@onready var detail_label: Label = %DetailLabel
@onready var return_button: Button = %ReturnButton

func _game_state():
	return get_node_or_null("/root/GameState")

func _ready() -> void:
	var game_state = _game_state()
	if game_state != null:
		var lines: PackedStringArray = game_state.ending_summary_lines()
		if lines.size() > 0:
			summary_label.text = lines[0]
		if lines.size() > 2:
			detail_label.text = "%s\n%s" % [lines[1], lines[2]]
	return_button.pressed.connect(_on_return_pressed)

func _on_return_pressed() -> void:
	var game_state = _game_state()
	if game_state != null:
		game_state.reset_game()
	get_tree().change_scene_to_file("res://scenes/main/main.tscn")
