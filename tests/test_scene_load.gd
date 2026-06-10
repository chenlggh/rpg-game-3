extends RefCounted

func run(_root = null) -> Array[String]:
	var failures: Array[String] = []
	var scene_paths := [
		"res://scenes/main/main.tscn",
		"res://scenes/ui/main_menu.tscn",
		"res://scenes/ui/ending_screen.tscn",
		"res://scenes/world/village.tscn",
		"res://scenes/world/field.tscn",
		"res://scenes/world/dungeon.tscn",
		"res://scenes/battle/battle.tscn"
	]

	for scene_path in scene_paths:
		var packed_scene := load(scene_path)
		if packed_scene == null:
			failures.append("expected scene to load: %s" % scene_path)
			continue
		var instance = packed_scene.instantiate()
		if instance == null:
			failures.append("expected scene to instantiate: %s" % scene_path)
			continue
		instance.free()

	return failures
