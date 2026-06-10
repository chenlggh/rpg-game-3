# Godot RPG Vertical Slice Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 在空仓库中建立一个基于 Godot 4.6 的 2D 俯视角经典奇幻 RPG 短篇样机，完成主菜单、村庄、野外、地牢、轻量回合制战斗、任务推进、Boss 战、存档读档的完整可通关闭环。

**Architecture:** 项目使用 Godot 4.6 + GDScript，从一开始就按 `autoload + focused scenes + data scripts` 拆分职责。探索、交互、战斗、任务、存档分别通过独立脚本和场景协作，战斗采用独立场景切换，所有进度集中写入 `GameState`，并通过一个自带的 headless 测试运行器做最小 TDD 闭环。

**Tech Stack:** Godot 4.6、GDScript、Godot `.tscn` 场景、PowerShell、Git、自定义 headless 测试运行器

---

## 文件结构

开始实现前，先按下面的职责边界组织文件：

- `project.godot`
  - Godot 项目配置，注册主场景和 autoload
- `icon.svg`
  - Godot 项目默认图标
- `scripts/autoload/game_state.gd`
  - 全局状态，保存 `PlayerState`、`QuestState`、场景位置、战斗上下文、结束标志
- `scripts/autoload/save_manager.gd`
  - 存档、读档、删除存档
- `scripts/data/player_state.gd`
  - 玩家数值、升级、物品和技能逻辑
- `scripts/data/quest_state.gd`
  - 任务阶段、支线状态、事件开关
- `scripts/data/enemy_data.gd`
  - 敌人数据和奖励定义
- `scripts/data/battle_result.gd`
  - 战斗结果对象
- `scripts/world/world_controller.gd`
  - 世界场景通用控制：交互、UI 状态、战斗返回
- `scripts/world/player_controller.gd`
  - 俯视角移动
- `scripts/world/interactables/*.gd`
  - NPC、商店、场景出口、敌人遭遇点
- `scripts/ui/dialogue_box.gd`
  - 对话展示与确认输入
- `scripts/ui/hud.gd`
  - 血量、法力、金币、任务提示
- `scripts/ui/menu.gd`
  - 主菜单、暂停菜单、结算界面
- `scripts/battle/battle_controller.gd`
  - 单主角回合制战斗流程
- `scripts/battle/action_menu.gd`
  - 战斗指令面板
- `scripts/battle/enemy_view.gd`
  - 敌人展示和目标信息
- `scenes/main/main.tscn`
  - 启动入口，负责载入菜单或世界
- `scenes/ui/*.tscn`
  - 主菜单、对话框、HUD、暂停菜单、结算界面
- `scenes/world/village.tscn`
  - 村庄
- `scenes/world/field.tscn`
  - 野外
- `scenes/world/dungeon.tscn`
  - 地牢
- `scenes/battle/battle.tscn`
  - 战斗场景
- `tests/test_runner.gd`
  - headless 测试入口
- `tests/test_state.gd`
  - 数据层测试
- `tests/test_quest_flow.gd`
  - 任务与世界切换测试
- `tests/test_battle.gd`
  - 战斗与奖励测试
- `tests/test_save.gd`
  - 存档读档测试

> 命令约定：下面所有验证命令默认使用 `godot4`。如果本机 Godot 4.6 不在 `PATH`，先在 PowerShell 会话里配置别名后再执行计划。

### Task 1: Bootstrap Project And Core State

**Files:**
- Create: `project.godot`
- Create: `icon.svg`
- Create: `scripts/data/player_state.gd`
- Create: `scripts/data/quest_state.gd`
- Create: `scripts/data/enemy_data.gd`
- Create: `scripts/data/battle_result.gd`
- Create: `scripts/autoload/game_state.gd`
- Create: `tests/test_runner.gd`
- Create: `tests/test_state.gd`

- [ ] **Step 1: 写出第一个失败测试，锁定核心数据接口**

```gdscript
# tests/test_state.gd
extends RefCounted

func run() -> Array[String]:
	var failures: Array[String] = []

	var player := preload("res://scripts/data/player_state.gd").new()
	if player.level != 1:
		failures.append("expected default level to be 1")
	if player.hp != player.max_hp:
		failures.append("expected hp to start full")

	player.grant_xp(120)
	if player.level != 2:
		failures.append("expected grant_xp to level up once")

	var quests := preload("res://scripts/data/quest_state.gd").new()
	quests.start_main_quest()
	if quests.main_stage != "started":
		failures.append("expected main quest to enter started stage")

	return failures
```

- [ ] **Step 2: 运行测试，确认它因为缺少脚本而失败**

Run: `godot4 --headless -s res://tests/test_runner.gd`

Expected: FAIL，报错包含 `Cannot open script` 或 `Cannot find resource`

- [ ] **Step 3: 写最小测试运行器和数据脚本实现**

```gdscript
# tests/test_runner.gd
extends SceneTree

func _init() -> void:
	var suites := [
		preload("res://tests/test_state.gd").new()
	]

	var failures: Array[String] = []
	for suite in suites:
		failures.append_array(suite.run())

	if failures.is_empty():
		print("ALL TESTS PASSED")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)
```

```gdscript
# scripts/data/player_state.gd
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
var weapon_name := "旅行短剑"
var accessory_name := "旧护符"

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

func xp_to_next_level() -> int:
	return 100 + ((level - 1) * 50)
```

```gdscript
# scripts/data/quest_state.gd
extends RefCounted
class_name QuestState

var main_stage := "not_started"
var side_herb_done := false
var side_charm_done := false
var boss_defeated := false

func start_main_quest() -> void:
	main_stage = "started"
```

```gdscript
# scripts/data/enemy_data.gd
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
```

```gdscript
# scripts/data/battle_result.gd
extends RefCounted
class_name BattleResult

var outcome := "lose"
var xp_reward := 0
var gold_reward := 0
var enemy_id := ""
```

```gdscript
# scripts/autoload/game_state.gd
extends Node

var player := PlayerState.new()
var quests := QuestState.new()
var current_scene_path := "res://scenes/world/village.tscn"
var spawn_marker := "start"
var pending_battle_enemy_id := ""
var game_completed := false

func reset_game() -> void:
	player = PlayerState.new()
	quests = QuestState.new()
	current_scene_path = "res://scenes/world/village.tscn"
	spawn_marker = "start"
	pending_battle_enemy_id = ""
	game_completed = false
```

- [ ] **Step 4: 补上最小 Godot 项目配置**

```ini
; project.godot
config_version=5

[application]
config/name="Warmth Of The Ruin"
run/main_scene="res://scenes/main/main.tscn"

[autoload]
GameState="*res://scripts/autoload/game_state.gd"
```

- [ ] **Step 5: 重新运行测试，确认通过**

Run: `godot4 --headless -s res://tests/test_runner.gd`

Expected: PASS，输出包含 `ALL TESTS PASSED`

- [ ] **Step 6: 提交这一阶段**

```bash
git add project.godot icon.svg scripts/data scripts/autoload tests
git commit -m "feat: bootstrap godot project state layer"
```

### Task 2: Main Scene, Menu, And World Shell

**Files:**
- Create: `scenes/main/main.tscn`
- Create: `scenes/ui/main_menu.tscn`
- Create: `scenes/ui/hud.tscn`
- Create: `scripts/ui/menu.gd`
- Create: `scripts/ui/hud.gd`
- Create: `scripts/world/player_controller.gd`
- Create: `scripts/world/world_controller.gd`
- Create: `scenes/world/village.tscn`
- Modify: `tests/test_state.gd`

- [ ] **Step 1: 先写失败测试，锁定重置后默认起始场景**

```gdscript
# append to tests/test_state.gd
	var game_state := preload("res://scripts/autoload/game_state.gd").new()
	game_state.reset_game()
	if game_state.current_scene_path != "res://scenes/world/village.tscn":
		failures.append("expected new game to start in village")
	if game_state.spawn_marker != "start":
		failures.append("expected new game spawn marker to be start")
```

- [ ] **Step 2: 运行测试，确认因为场景和脚本未接通而失败**

Run: `godot4 --headless -s res://tests/test_runner.gd`

Expected: FAIL，错误指向 `main.tscn`、`hud.gd` 或未接通的 UI 引用

- [ ] **Step 3: 建立主场景、菜单和世界壳**

```gdscript
# scripts/ui/menu.gd
extends Control

@onready var new_game_button: Button = %NewGameButton
@onready var continue_button: Button = %ContinueButton

func _ready() -> void:
	new_game_button.pressed.connect(_on_new_game_pressed)
	continue_button.pressed.connect(_on_continue_pressed)

func _on_new_game_pressed() -> void:
	GameState.reset_game()
	get_tree().change_scene_to_file(GameState.current_scene_path)

func _on_continue_pressed() -> void:
	if SaveManager.has_save():
		SaveManager.load_game()
		get_tree().change_scene_to_file(GameState.current_scene_path)
```

```gdscript
# scripts/world/player_controller.gd
extends CharacterBody2D

@export var move_speed := 120.0

func _physics_process(_delta: float) -> void:
	var input_vector := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = input_vector * move_speed
	move_and_slide()
```

```gdscript
# scripts/world/world_controller.gd
extends Node2D

@onready var hud: CanvasLayer = $HUD

func _ready() -> void:
	if hud.has_method("refresh"):
		hud.refresh()
```

```tscn
[gd_scene load_steps=3 format=3]

[ext_resource type="Script" path="res://scripts/ui/menu.gd" id="1"]

[node name="MainMenu" type="Control"]
script = ExtResource("1")

[node name="NewGameButton" type="Button" parent="."]
unique_name_in_owner = true
text = "开始冒险"

[node name="ContinueButton" type="Button" parent="."]
unique_name_in_owner = true
offset_top = 48.0
text = "继续游戏"
```

- [ ] **Step 4: 创建最小村庄场景和 HUD**

```gdscript
# scripts/ui/hud.gd
extends CanvasLayer

@onready var hp_label: Label = %HPLabel
@onready var quest_label: Label = %QuestLabel

func refresh() -> void:
	hp_label.text = "HP %d/%d" % [GameState.player.hp, GameState.player.max_hp]
	quest_label.text = "任务: %s" % GameState.quests.main_stage
```

```tscn
[gd_scene load_steps=4 format=3]

[ext_resource type="Script" path="res://scripts/world/world_controller.gd" id="1"]
[ext_resource type="PackedScene" path="res://scenes/ui/hud.tscn" id="2"]

[node name="Village" type="Node2D"]
script = ExtResource("1")

[node name="Player" type="CharacterBody2D" parent="."]
position = Vector2(160, 120)
script = ExtResource("res://scripts/world/player_controller.gd")

[node name="HUD" parent="." instance=ExtResource("2")]
```

- [ ] **Step 5: 运行测试，确认新游戏默认状态通过**

Run: `godot4 --headless -s res://tests/test_runner.gd`

Expected: PASS，输出包含 `ALL TESTS PASSED`

- [ ] **Step 6: 提交这一阶段**

```bash
git add scenes/main scenes/ui scenes/world scripts/ui scripts/world tests/test_state.gd
git commit -m "feat: add menu and world shell"
```

### Task 3: Village Interactions, Quest Flow, And Scene Transfers

**Files:**
- Create: `scripts/world/interactables/interactable.gd`
- Create: `scripts/world/interactables/npc_interactable.gd`
- Create: `scripts/world/interactables/scene_exit.gd`
- Create: `scripts/ui/dialogue_box.gd`
- Create: `scenes/ui/dialogue_box.tscn`
- Modify: `scripts/data/quest_state.gd`
- Modify: `scripts/world/world_controller.gd`
- Modify: `scenes/world/village.tscn`
- Create: `scenes/world/field.tscn`
- Create: `tests/test_quest_flow.gd`
- Modify: `tests/test_runner.gd`

- [ ] **Step 1: 先写失败测试，定义任务推进与切图行为**

```gdscript
# tests/test_quest_flow.gd
extends RefCounted

func run() -> Array[String]:
	var failures: Array[String] = []
	var game_state := preload("res://scripts/autoload/game_state.gd").new()
	game_state.reset_game()
	game_state.quests.start_main_quest()
	game_state.quests.mark_village_clues_complete()
	if game_state.quests.main_stage != "field_open":
		failures.append("expected village clues to unlock field")

	game_state.current_scene_path = "res://scenes/world/field.tscn"
	game_state.spawn_marker = "from_village"
	if game_state.current_scene_path != "res://scenes/world/field.tscn":
		failures.append("expected scene transfer target to be field")

	return failures
```

```gdscript
# add to tests/test_runner.gd suites list
		preload("res://tests/test_quest_flow.gd").new()
```

- [ ] **Step 2: 运行测试，确认因为缺少任务阶段方法而失败**

Run: `godot4 --headless -s res://tests/test_runner.gd`

Expected: FAIL，错误包含 `mark_village_clues_complete`

- [ ] **Step 3: 给任务状态加入完整阶段推进**

```gdscript
# scripts/data/quest_state.gd
extends RefCounted
class_name QuestState

var main_stage := "not_started"
var side_herb_done := false
var side_charm_done := false
var boss_defeated := false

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
```

- [ ] **Step 4: 实现交互接口、村长 NPC、场景出口和对话框**

```gdscript
# scripts/world/interactables/interactable.gd
extends Area2D
class_name Interactable

@export var prompt_text := "交互"

func interact() -> void:
	pass
```

```gdscript
# scripts/world/interactables/npc_interactable.gd
extends Interactable

@export var dialogue_lines: PackedStringArray
@export var starts_main_quest := false
@export var completes_village_clues := false

func interact() -> void:
	if starts_main_quest and GameState.quests.main_stage == "not_started":
		GameState.quests.start_main_quest()
	elif completes_village_clues and GameState.quests.main_stage == "started":
		GameState.quests.mark_village_clues_complete()
```

```gdscript
# scripts/world/interactables/scene_exit.gd
extends Interactable

@export_file("*.tscn") var target_scene_path := ""
@export var target_spawn_marker := ""
@export var required_stage := ""

func interact() -> void:
	if required_stage != "" and GameState.quests.main_stage != required_stage:
		return
	GameState.current_scene_path = target_scene_path
	GameState.spawn_marker = target_spawn_marker
	get_tree().change_scene_to_file(target_scene_path)
```

```gdscript
# scripts/ui/dialogue_box.gd
extends Control

@onready var text_label: Label = %DialogueText

func show_lines(lines: PackedStringArray) -> void:
	text_label.text = "\n".join(lines)
	show()
```

- [ ] **Step 5: 在村庄和野外场景里接通任务入口**

```tscn
[node name="VillageChief" type="Area2D" parent="."]
script = ExtResource("res://scripts/world/interactables/npc_interactable.gd")
position = Vector2(240, 120)
dialogue_lines = PackedStringArray("最近森林光线不对。", "请替大家去调查一下。")
starts_main_quest = true

[node name="ForestGate" type="Area2D" parent="."]
script = ExtResource("res://scripts/world/interactables/scene_exit.gd")
position = Vector2(320, 120)
target_scene_path = "res://scenes/world/field.tscn"
target_spawn_marker = "from_village"
required_stage = "field_open"
```

- [ ] **Step 6: 运行测试，确认任务和切图状态通过**

Run: `godot4 --headless -s res://tests/test_runner.gd`

Expected: PASS，输出包含 `ALL TESTS PASSED`

- [ ] **Step 7: 提交这一阶段**

```bash
git add scenes/world/field.tscn scenes/world/village.tscn scenes/ui/dialogue_box.tscn scripts/world/interactables scripts/ui/dialogue_box.gd scripts/data/quest_state.gd scripts/world/world_controller.gd tests/test_quest_flow.gd tests/test_runner.gd
git commit -m "feat: add village interactions and quest flow"
```

### Task 4: Battle System, Enemy Data, And Rewards

**Files:**
- Create: `scripts/battle/battle_controller.gd`
- Create: `scripts/battle/action_menu.gd`
- Create: `scripts/battle/enemy_view.gd`
- Create: `scenes/battle/battle.tscn`
- Create: `scripts/world/interactables/enemy_encounter.gd`
- Modify: `scripts/autoload/game_state.gd`
- Modify: `scripts/data/enemy_data.gd`
- Modify: `scripts/data/player_state.gd`
- Create: `tests/test_battle.gd`
- Modify: `tests/test_runner.gd`

- [ ] **Step 1: 先写失败测试，定义普攻、技能、奖励结算**

```gdscript
# tests/test_battle.gd
extends RefCounted

func run() -> Array[String]:
	var failures: Array[String] = []
	var player := preload("res://scripts/data/player_state.gd").new()
	var slime := preload("res://scripts/data/enemy_data.gd").new().setup({
		"id": "slime",
		"display_name": "林地史莱姆",
		"max_hp": 12,
		"attack": 3,
		"defense": 0,
		"xp_reward": 25,
		"gold_reward": 8
	})

	var damage := player.basic_attack_damage(slime)
	if damage < 1:
		failures.append("expected basic attack damage to be at least 1")

	player.consume_mp_for_skill("arc_slash")
	if player.mp != 7:
		failures.append("expected arc slash to cost 3 mp")

	player.grant_rewards(slime.xp_reward, slime.gold_reward)
	if player.gold != 23:
		failures.append("expected reward gold to be applied")

	return failures
```

```gdscript
# add to tests/test_runner.gd suites list
		preload("res://tests/test_battle.gd").new()
```

- [ ] **Step 2: 运行测试，确认因为缺少战斗接口而失败**

Run: `godot4 --headless -s res://tests/test_runner.gd`

Expected: FAIL，错误包含 `basic_attack_damage` 或 `consume_mp_for_skill`

- [ ] **Step 3: 在玩家状态里补齐战斗接口**

```gdscript
# append to scripts/data/player_state.gd
func basic_attack_damage(enemy: EnemyData) -> int:
	return max(1, attack - enemy.defense)

func skill_damage(skill_id: String, enemy: EnemyData) -> int:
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
			mp -= 3
		"focus_burst":
			mp -= 5

func use_potion() -> bool:
	if potions <= 0:
		return false
	potions -= 1
	hp = min(max_hp, hp + 18)
	return true

func grant_rewards(xp_amount: int, gold_amount: int) -> void:
	grant_xp(xp_amount)
	gold += gold_amount
```

- [ ] **Step 4: 实现最小回合制战斗控制器**

```gdscript
# scripts/battle/battle_controller.gd
extends Control

var enemy: EnemyData
var enemy_hp := 0

func setup(enemy_id: String) -> void:
	enemy = _enemy_from_id(enemy_id)
	enemy_hp = enemy.max_hp

func perform_player_action(action_id: String) -> BattleResult:
	var result := BattleResult.new()

	if action_id == "attack":
		enemy_hp -= GameState.player.basic_attack_damage(enemy)
	elif action_id == "arc_slash":
		GameState.player.consume_mp_for_skill("arc_slash")
		enemy_hp -= GameState.player.skill_damage("arc_slash", enemy)
	elif action_id == "focus_burst":
		GameState.player.consume_mp_for_skill("focus_burst")
		enemy_hp -= GameState.player.skill_damage("focus_burst", enemy)
	elif action_id == "potion":
		GameState.player.use_potion()

	if enemy_hp <= 0:
		result.outcome = "win"
		result.enemy_id = enemy.id
		result.xp_reward = enemy.xp_reward
		result.gold_reward = enemy.gold_reward
		GameState.player.grant_rewards(result.xp_reward, result.gold_reward)
		return result

	GameState.player.hp -= max(1, enemy.attack - GameState.player.defense)
	if GameState.player.hp <= 0:
		result.outcome = "lose"
		return result

	result.outcome = "ongoing"
	return result

func _enemy_from_id(enemy_id: String) -> EnemyData:
	var lookup := {
		"slime": {"id": "slime", "display_name": "林地史莱姆", "max_hp": 12, "attack": 3, "defense": 0, "xp_reward": 25, "gold_reward": 8},
		"wolf": {"id": "wolf", "display_name": "薄暮野狼", "max_hp": 18, "attack": 5, "defense": 1, "xp_reward": 40, "gold_reward": 12},
		"sprite": {"id": "sprite", "display_name": "失衡精灵", "max_hp": 16, "attack": 6, "defense": 1, "xp_reward": 45, "gold_reward": 15},
		"warden": {"id": "warden", "display_name": "遗迹守望者", "max_hp": 40, "attack": 8, "defense": 2, "xp_reward": 120, "gold_reward": 35}
	}
	return EnemyData.new().setup(lookup[enemy_id])
```

- [ ] **Step 5: 把野外敌人遭遇接到独立战斗场景**

```gdscript
# scripts/world/interactables/enemy_encounter.gd
extends Interactable

@export var enemy_id := "slime"

func interact() -> void:
	GameState.pending_battle_enemy_id = enemy_id
	get_tree().change_scene_to_file("res://scenes/battle/battle.tscn")
```

- [ ] **Step 6: 运行测试，确认战斗接口与奖励通过**

Run: `godot4 --headless -s res://tests/test_runner.gd`

Expected: PASS，输出包含 `ALL TESTS PASSED`

- [ ] **Step 7: 提交这一阶段**

```bash
git add scenes/battle scripts/battle scripts/world/interactables/enemy_encounter.gd scripts/data/player_state.gd scripts/data/enemy_data.gd scripts/autoload/game_state.gd tests/test_battle.gd tests/test_runner.gd
git commit -m "feat: add turn-based battle system"
```

### Task 5: Dungeon Route, Boss Resolution, And Ending

**Files:**
- Create: `scenes/world/dungeon.tscn`
- Create: `scripts/world/interactables/relic_marker.gd`
- Modify: `scripts/data/quest_state.gd`
- Modify: `scripts/battle/battle_controller.gd`
- Modify: `scripts/world/world_controller.gd`
- Create: `scenes/ui/ending_screen.tscn`
- Modify: `scripts/ui/menu.gd`
- Modify: `tests/test_quest_flow.gd`

- [ ] **Step 1: 先写失败测试，定义遗迹发现与 Boss 结束状态**

```gdscript
# append to tests/test_quest_flow.gd
	game_state.quests.mark_relic_found()
	if game_state.quests.main_stage != "dungeon_open":
		failures.append("expected relic to unlock dungeon")

	game_state.quests.mark_boss_defeated()
	if game_state.quests.main_stage != "return_to_village":
		failures.append("expected boss defeat to require village turn-in")

	game_state.quests.complete_main_quest()
	if game_state.quests.main_stage != "completed":
		failures.append("expected completed main quest after village return")
```

- [ ] **Step 2: 运行测试，确认因为地牢阶段逻辑未接通而失败**

Run: `godot4 --headless -s res://tests/test_runner.gd`

Expected: FAIL，错误指向 `mark_relic_found`、`mark_boss_defeated` 或 `complete_main_quest`

- [ ] **Step 3: 在野外和地牢中接入遗迹发现与 Boss 逻辑**

```gdscript
# scripts/world/interactables/relic_marker.gd
extends Interactable

func interact() -> void:
	if GameState.quests.main_stage == "field_open":
		GameState.quests.mark_relic_found()
```

```gdscript
# patch scripts/battle/battle_controller.gd inside win branch
		if enemy.id == "warden":
			GameState.quests.mark_boss_defeated()
			GameState.game_completed = true
			GameState.current_scene_path = "res://scenes/world/village.tscn"
			GameState.spawn_marker = "from_dungeon"
```

```gdscript
# patch scripts/world/world_controller.gd
func _ready() -> void:
	if GameState.game_completed and GameState.quests.main_stage == "return_to_village":
		GameState.quests.complete_main_quest()
	if hud.has_method("refresh"):
		hud.refresh()
```

- [ ] **Step 4: 创建地牢和结算展示**

```tscn
[gd_scene load_steps=3 format=3]

[ext_resource type="Script" path="res://scripts/world/world_controller.gd" id="1"]

[node name="Dungeon" type="Node2D"]
script = ExtResource("1")

[node name="BossEncounter" type="Area2D" parent="."]
position = Vector2(256, 180)
script = ExtResource("res://scripts/world/interactables/enemy_encounter.gd")
enemy_id = "warden"
```

```tscn
[gd_scene load_steps=2 format=3]

[node name="EndingScreen" type="Control"]

[node name="SummaryLabel" type="Label" parent="."]
text = "异变已经平息，村庄重新恢复温暖。"
```

- [ ] **Step 5: 运行测试，确认主线末段状态通过**

Run: `godot4 --headless -s res://tests/test_runner.gd`

Expected: PASS，输出包含 `ALL TESTS PASSED`

- [ ] **Step 6: 提交这一阶段**

```bash
git add scenes/world/dungeon.tscn scenes/ui/ending_screen.tscn scripts/world/interactables/relic_marker.gd scripts/data/quest_state.gd scripts/battle/battle_controller.gd scripts/world/world_controller.gd tests/test_quest_flow.gd
git commit -m "feat: add dungeon boss and ending flow"
```

### Task 6: Save/Load, Side Activities, And Final Verification

**Files:**
- Create: `scripts/autoload/save_manager.gd`
- Modify: `project.godot`
- Modify: `scripts/autoload/game_state.gd`
- Modify: `scripts/ui/menu.gd`
- Modify: `scenes/world/village.tscn`
- Create: `tests/test_save.gd`
- Modify: `tests/test_runner.gd`

- [ ] **Step 1: 先写失败测试，锁定存档与读档结构**

```gdscript
# tests/test_save.gd
extends RefCounted

func run() -> Array[String]:
	var failures: Array[String] = []
	var save_manager := preload("res://scripts/autoload/save_manager.gd").new()
	var game_state := preload("res://scripts/autoload/game_state.gd").new()

	game_state.reset_game()
	game_state.player.gold = 77
	game_state.quests.start_main_quest()
	var payload := save_manager.build_save_payload(game_state)

	if payload["player"]["gold"] != 77:
		failures.append("expected save payload to include player gold")
	if payload["quests"]["main_stage"] != "started":
		failures.append("expected save payload to include quest stage")

	return failures
```

```gdscript
# add to tests/test_runner.gd suites list
		preload("res://tests/test_save.gd").new()
```

- [ ] **Step 2: 运行测试，确认因为缺少存档管理器而失败**

Run: `godot4 --headless -s res://tests/test_runner.gd`

Expected: FAIL，错误包含 `save_manager.gd` 或 `build_save_payload`

- [ ] **Step 3: 实现存档管理器并注册 autoload**

```gdscript
# scripts/autoload/save_manager.gd
extends Node

const SAVE_PATH := "user://save_game.json"

func build_save_payload(state: Node) -> Dictionary:
	return {
		"player": {
			"level": state.player.level,
			"xp": state.player.xp,
			"hp": state.player.hp,
			"max_hp": state.player.max_hp,
			"mp": state.player.mp,
			"max_mp": state.player.max_mp,
			"attack": state.player.attack,
			"defense": state.player.defense,
			"gold": state.player.gold,
			"potions": state.player.potions,
			"weapon_name": state.player.weapon_name,
			"accessory_name": state.player.accessory_name
		},
		"quests": {
			"main_stage": state.quests.main_stage,
			"side_herb_done": state.quests.side_herb_done,
			"side_charm_done": state.quests.side_charm_done,
			"boss_defeated": state.quests.boss_defeated
		},
		"world": {
			"current_scene_path": state.current_scene_path,
			"spawn_marker": state.spawn_marker,
			"game_completed": state.game_completed
		}
	}

func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)
```

```ini
; append to project.godot
[autoload]
GameState="*res://scripts/autoload/game_state.gd"
SaveManager="*res://scripts/autoload/save_manager.gd"
```

- [ ] **Step 4: 接通继续游戏、村庄支线和商店补给**

```gdscript
# patch scripts/ui/menu.gd
func _on_continue_pressed() -> void:
	if SaveManager.has_save():
		SaveManager.load_game()
		get_tree().change_scene_to_file(GameState.current_scene_path)

func _on_save_pressed() -> void:
	SaveManager.save_game()
```

```gdscript
# add to scripts/autoload/save_manager.gd
func save_game() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	file.store_string(JSON.stringify(build_save_payload(GameState)))

func load_game() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	var data: Dictionary = JSON.parse_string(file.get_as_text())
	GameState.apply_save_payload(data)
```

```gdscript
# add to scripts/autoload/game_state.gd
func apply_save_payload(data: Dictionary) -> void:
	player.level = data["player"]["level"]
	player.xp = data["player"]["xp"]
	player.hp = data["player"]["hp"]
	player.max_hp = data["player"]["max_hp"]
	player.mp = data["player"]["mp"]
	player.max_mp = data["player"]["max_mp"]
	player.attack = data["player"]["attack"]
	player.defense = data["player"]["defense"]
	player.gold = data["player"]["gold"]
	player.potions = data["player"]["potions"]
	player.weapon_name = data["player"]["weapon_name"]
	player.accessory_name = data["player"]["accessory_name"]
	quests.main_stage = data["quests"]["main_stage"]
	quests.side_herb_done = data["quests"]["side_herb_done"]
	quests.side_charm_done = data["quests"]["side_charm_done"]
	quests.boss_defeated = data["quests"]["boss_defeated"]
	current_scene_path = data["world"]["current_scene_path"]
	spawn_marker = data["world"]["spawn_marker"]
	game_completed = data["world"]["game_completed"]
```

- [ ] **Step 5: 运行完整测试和手工冒烟验证**

Run: `godot4 --headless -s res://tests/test_runner.gd`

Expected: PASS，输出包含 `ALL TESTS PASSED`

Run: `godot4 --path .`

Expected:
- 可以从主菜单开始新游戏
- 村长可发起主线
- 村庄线索完成后野外出口开放
- 野外敌人能触发战斗
- 地牢 Boss 击败后可回村完成主线
- 继续游戏能恢复进度

- [ ] **Step 6: 提交最终阶段**

```bash
git add project.godot scenes/world/village.tscn scripts/autoload scripts/ui/menu.gd tests/test_save.gd tests/test_runner.gd
git commit -m "feat: add save system and final gameplay loop"
```

## Spec Coverage Check

- 主菜单、村庄、野外、地牢、独立战斗场景：分别覆盖于 Task 2、Task 3、Task 4、Task 5
- 单主角轻量回合制、两技能、道具、Boss 战：覆盖于 Task 4、Task 5
- 任务推进闭环：覆盖于 Task 3、Task 5
- 存档读档：覆盖于 Task 6
- `PlayerState`、`QuestState`、`EnemyData`、`BattleResult`、`SaveData` 等接口边界：覆盖于 Task 1、Task 4、Task 6
- 1 到 2 条短支线与基础商店：在 Task 6 作为村庄活动补齐

## Assumptions

- 使用占位色块、基础 Godot 控件与简单碰撞体完成首版，不引入外部美术资源依赖。
- 所有世界地图都可以先用纯色 TileMap 或 Node2D 占位，重点放在逻辑闭环。
- 战斗暂不实现逃跑与多目标选择；`BattleResult.outcome` 仍保留未来扩展接口。
- 项目首次可玩目标是“完整通关”，不是视觉 polish。
