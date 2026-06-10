# Warmth Of The Ruin

一个基于 `Godot 4.6` 制作的 `2D 俯视角` 经典奇幻 RPG 短篇样机。

当前仓库交付的是一个可完整通关的垂直切片，而不是单独的战斗原型。玩家可以从村庄出发，收集线索，进入野外与遗迹，完成 Boss 战，并回村结算。

## 项目特点

- 单主角轻量回合制战斗
- 村庄 -> 野外 -> 地牢 的完整主线闭环
- 2 条简短支线与基础补给点
- 存档 / 读档支持
- Headless 自动测试

## 当前玩法闭环

当前版本的完整流程为：

1. 在主菜单开始游戏
2. 在村庄与 NPC 交互，接取并推进主线
3. 进入野外，调查遗迹线索并触发普通战斗
4. 进入地牢，挑战最终 Boss
5. 回到村庄交付任务并进入结算页面

预计首通时长约为 `15 到 30 分钟`。

## 运行要求

- `Godot 4.6`
- Windows PowerShell 已用于当前项目开发与测试

本地实际验证使用的是：

- `Godot_v4.6.3-stable_win64_console.exe`

## 运行项目

在项目根目录打开 Godot：

```powershell
& 'D:\Downloads\Godot_v4.6.3-stable_win64.exe\Godot_v4.6.3-stable_win64_console.exe' --path .
```

如果你使用的是图形界面版本，也可以直接用 Godot Editor 打开 [project.godot](D:/Documents/New%20project%209/project.godot)。

## 运行测试

项目自带一个简单的 headless 测试入口：

```powershell
& 'D:\Downloads\Godot_v4.6.3-stable_win64.exe\Godot_v4.6.3-stable_win64_console.exe' --headless --path . -s res://tests/test_runner.gd
```

期望输出：

```text
ALL TESTS PASSED
```

## 操作说明

- `方向键`：移动
- `E`：交互
- `Space`：关闭对话
- 战斗中使用按钮选择行动

## 目录结构

```text
scenes/
  battle/    战斗场景
  main/      启动入口
  ui/        菜单、HUD、对话框、结算页
  world/     村庄、野外、地牢

scripts/
  autoload/  GameState、SaveManager
  battle/    战斗控制与表现
  data/      玩家、任务、敌人、战斗结果数据
  ui/        菜单、HUD、对话逻辑
  world/     探索、移动、交互物

tests/
  headless 测试入口与功能测试

docs/
  计划文档
```

## 当前已实现内容

- 主菜单与继续游戏入口
- 世界探索与交互提示
- 任务状态推进与目标文案
- 普攻、2 个技能、回复道具
- 普通战斗与 Boss 战
- 村庄支线、商店补给
- 通关结算页
- 存档结构与自动测试

## 当前限制

- 资源主要为占位图形与基础形状
- 战斗仍是非常轻量的单主角结构
- 没有复杂装备系统、技能树、程序化内容或多角色队伍

## 后续可扩展方向

- 增强开场、Boss 前后与结算演出
- 用更完整的像素资源或统一素材替换占位图形
- 扩展敌人行为、地牢机关和支线奖励
- 增加导出配置与发布说明
