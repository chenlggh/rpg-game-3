extends Control

@onready var new_game_button: Button = %NewGameButton
@onready var continue_button: Button = %ContinueButton
@onready var intro_label: Label = %IntroLabel

func _game_state():
	return get_node_or_null("/root/GameState")

func _save_manager():
	return get_node_or_null("/root/SaveManager")

func _ready() -> void:
	new_game_button.pressed.connect(_on_new_game_pressed)
	continue_button.pressed.connect(_on_continue_pressed)
	var save_manager = _save_manager()
	continue_button.disabled = save_manager == null or not save_manager.has_save()
	var game_state = _game_state()
	if game_state != null:
		intro_label.text = "\n".join(game_state.opening_intro_lines())

func _on_new_game_pressed() -> void:
	var game_state = _game_state()
	if game_state == null:
		return
	game_state.reset_game()
	get_tree().change_scene_to_file(game_state.current_scene_path)

func _on_continue_pressed() -> void:
	var save_manager = _save_manager()
	var game_state = _game_state()
	if save_manager != null and game_state != null and save_manager.has_save():
		save_manager.load_game()
		get_tree().change_scene_to_file(game_state.current_scene_path)
