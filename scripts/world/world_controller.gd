extends Node2D

@onready var hud: CanvasLayer = $HUD
@onready var dialogue_box: Control = $DialogueBox
@onready var interaction_hint: Label = $InteractionHint

func _ready() -> void:
	if hud.has_method("refresh"):
		hud.refresh()
	_update_interaction_hint()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		if dialogue_box.visible:
			dialogue_box.hide_box()
			_update_interaction_hint()
			return
		var target = _nearest_interactable()
		if target != null:
			interact_with(target)
	elif event.is_action_pressed("ui_accept") and dialogue_box.visible:
		dialogue_box.hide_box()
		_update_interaction_hint()

func _process(_delta: float) -> void:
	_update_interaction_hint()

func interact_with(target) -> void:
	target.interact()
	if target.get("dialogue_lines") != null:
		dialogue_box.show_lines(target.dialogue_lines)
	if hud.has_method("refresh"):
		hud.refresh()

func _nearest_interactable():
	var nearest = null
	var nearest_distance := INF
	var player := $Player

	for child in get_children():
		if child is Area2D and child.has_method("interact"):
			var distance = player.global_position.distance_to(child.global_position)
			if distance < 96.0 and distance < nearest_distance:
				nearest = child
				nearest_distance = distance

	return nearest

func _update_interaction_hint() -> void:
	if dialogue_box.visible:
		interaction_hint.text = "Press E or Space to close"
		interaction_hint.show()
		return

	var target = _nearest_interactable()
	if target != null:
		var prompt = target.get("prompt_text")
		if prompt == null or String(prompt).is_empty():
			prompt = "Interact"
		interaction_hint.text = "E: %s" % prompt
		interaction_hint.show()
	else:
		interaction_hint.hide()
