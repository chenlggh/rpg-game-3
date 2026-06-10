extends SceneTree

func _init() -> void:
	var suites := [
		preload("res://tests/test_state.gd").new(),
		preload("res://tests/test_quest_flow.gd").new(),
		preload("res://tests/test_battle.gd").new(),
		preload("res://tests/test_save.gd").new(),
		preload("res://tests/test_scene_load.gd").new()
	]

	var failures: Array[String] = []
	for suite in suites:
		failures.append_array(suite.run(self))

	if failures.is_empty():
		print("ALL TESTS PASSED")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)
