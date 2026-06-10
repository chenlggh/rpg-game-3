extends RefCounted
class_name PlayerState

var level := 1
var xp := 0
var max_hp := 30
var hp := 30
var max_mp := 10
var mp := 10
var attack := 6
var defense := 2
var gold := 15
var potions := 2
var weapon_name := "Traveler Sword"
var accessory_name := "Old Charm"

func xp_to_next_level() -> int:
	return 100 + ((level - 1) * 50)

func grant_xp(amount: int) -> void:
	xp += amount
	while xp >= xp_to_next_level():
		xp -= xp_to_next_level()
		level += 1
		max_hp += 8
		max_mp += 3
		attack += 2
		defense += 1
		hp = max_hp
		mp = max_mp

func basic_attack_damage(enemy) -> int:
	return max(1, attack - enemy.defense)

func skill_damage(skill_id: String, enemy) -> int:
	match skill_id:
		"arc_slash":
			return max(2, attack + 3 - enemy.defense)
		"focus_burst":
			return max(3, attack + 6 - enemy.defense)
		_:
			return basic_attack_damage(enemy)

func consume_mp_for_skill(skill_id: String) -> void:
	match skill_id:
		"arc_slash":
			mp = max(0, mp - 3)
		"focus_burst":
			mp = max(0, mp - 5)

func use_potion() -> bool:
	if potions <= 0:
		return false
	potions -= 1
	hp = min(max_hp, hp + 18)
	return true

func grant_rewards(xp_amount: int, gold_amount: int) -> void:
	grant_xp(xp_amount)
	gold += gold_amount
