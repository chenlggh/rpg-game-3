extends RefCounted
class_name EnemyData

var id := ""
var display_name := ""
var max_hp := 1
var attack := 1
var defense := 0
var xp_reward := 0
var gold_reward := 0
var skill_name := ""

func setup(data: Dictionary) -> EnemyData:
	id = data.get("id", "")
	display_name = data.get("display_name", "")
	max_hp = data.get("max_hp", 1)
	attack = data.get("attack", 1)
	defense = data.get("defense", 0)
	xp_reward = data.get("xp_reward", 0)
	gold_reward = data.get("gold_reward", 0)
	skill_name = data.get("skill_name", "")
	return self

