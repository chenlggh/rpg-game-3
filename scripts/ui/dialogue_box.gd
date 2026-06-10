extends Control

@onready var text_label: Label = %DialogueText

func show_lines(lines: PackedStringArray) -> void:
	text_label.text = "\n".join(lines)
	show()

func hide_box() -> void:
	hide()
