extends Node2D

const COMBAT_EFFECT_SCENE: PackedScene = preload("res://scenes/effects/combat_effect.tscn")
const ENEMY_SCENE: PackedScene = preload("res://scenes/enemies/enemy.tscn")
const MAIN_SCENE: PackedScene = preload("res://scenes/main/main.tscn")
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const COMBAT_EFFECT_SCRIPT = preload("res://scripts/effects/combat_effect.gd")

var failures: int = 0
var checks_run: int = 0
var impact_effect: Node


func _ready() -> void:
	await _run_selected_test()


func _run_selected_test() -> void:
	var selected_case := "repeated_enemy_hits"
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--case="):
			selected_case = argument.trim_prefix("--case=")

	match selected_case:
		"repeated_enemy_hits":
			await _test_repeated_enemy_hit_flash()
		"player_damage":
			await _test_player_damage_feedback()
		"player_death":
			_test_player_death_stops_run()
		"impact_cleanup":
			_test_impact_effect_cleanup()
		"enemy_death":
			_test_enemy_death_and_wave_progression()
		"wave_progression":
			_test_wave_progression_through_wave_four()
		_:
			push_error("Unknown combat feedback test case: " + selected_case)
			failures += 1

	print("Combat feedback tests: ", checks_run - failures, "/", checks_run, " passed")
	get_tree().quit(1 if failures > 0 else 0)


func _test_repeated_enemy_hit_flash() -> void:
	var enemy := ENEMY_SCENE.instantiate() as CharacterBody2D
	add_child(enemy)
	await get_tree().process_frame
	var sprite := enemy.get_node("Sprite") as Sprite2D
	var original_modulate := sprite.modulate

	enemy.take_damage(5)
	enemy.take_damage(5)
	var flashing := sprite.modulate != original_modulate
	await get_tree().create_timer(0.16).timeout

	_check(
		"Repeated enemy hits restart the flash and restore the original appearance",
		flashing and sprite.modulate.is_equal_approx(original_modulate) and int(enemy.get("health")) == 40
	)
	enemy.queue_free()
	await get_tree().process_frame


func _test_player_damage_feedback() -> void:
	var player := PLAYER_SCENE.instantiate() as CharacterBody2D
	add_child(player)
	await get_tree().process_frame
	var sprite := player.get_node("Sprite") as Sprite2D
	var original_modulate := sprite.modulate
	player.velocity = Vector2(45.0, -20.0)

	player.take_damage(10)
	var flashing := sprite.modulate != original_modulate
	var movement_preserved := player.velocity == Vector2(45.0, -20.0)
	await get_tree().create_timer(0.2).timeout

	_check(
		"Player damage flashes without changing health or movement behavior",
		flashing
			and movement_preserved
			and int(player.get("health")) == 90
			and sprite.modulate.is_equal_approx(original_modulate)
	)
	player.queue_free()
	await get_tree().process_frame


func _test_player_death_stops_run() -> void:
	var main := MAIN_SCENE.instantiate() as Node2D
	add_child(main)
	var player := main.get_node("Player") as CharacterBody2D
	var death_signal_count := [0]
	player.died.connect(func() -> void: death_signal_count[0] += 1)

	player.take_damage(int(player.get("maximum_health")))
	player.take_damage(1)

	var status_label := main.get_node("CanvasLayer/StatusLabel") as Label
	_check(
		"Player death emits once, shows defeat text, and stops wave processing",
		death_signal_count[0] == 1
			and int(player.get("health")) == 0
			and not player.is_physics_processing()
			and not main.is_processing()
			and not bool(main.get("wave_active"))
			and status_label.visible
			and status_label.text.contains("CELL DESTROYED")
	)
	main.queue_free()


func _test_impact_effect_cleanup() -> void:
	impact_effect = COMBAT_EFFECT_SCENE.instantiate()
	impact_effect.set("effect_type", COMBAT_EFFECT_SCRIPT.EffectType.WALL_IMPACT)
	impact_effect.set("effect_color", Color(1.0, 0.72, 0.25))
	add_child(impact_effect)
	impact_effect.call("_process", 0.4)

	_check("Projectile impact effects queue themselves for cleanup", impact_effect.is_queued_for_deletion())


func _test_enemy_death_and_wave_progression() -> void:
	var main := MAIN_SCENE.instantiate() as Node2D
	add_child(main)
	main.call("_start_wave")
	main.set("wave_break_timer", 0.0)
	var initial_enemy_count: int = main.get("enemies_remaining")
	var enemy := main.get_children().filter(
		func(child: Node) -> bool: return child.is_in_group("enemies")
	)[0] as Node

	enemy.call("take_damage", 50)
	var wave_count_decremented: bool = main.get("enemies_remaining") == initial_enemy_count - 1
	var death_effect_spawned := not get_tree().get_nodes_in_group("combat_effects").is_empty()
	var death_effects := get_tree().get_nodes_in_group("combat_effects")
	var correct_death_effect := false
	for effect in death_effects:
		correct_death_effect = correct_death_effect or (
			int(effect.get("effect_type")) == COMBAT_EFFECT_SCRIPT.EffectType.ENEMY_DEATH
		)
		effect.call("_process", 1.0)
	var death_effects_expire := true
	for effect in death_effects:
		death_effects_expire = death_effects_expire and effect.is_queued_for_deletion()

	_check(
		"Enemy death spawns a temporary effect and advances wave tracking",
		wave_count_decremented
			and death_effect_spawned
			and correct_death_effect
			and death_effects_expire
	)
	main.queue_free()


func _test_wave_progression_through_wave_four() -> void:
	var main := MAIN_SCENE.instantiate() as Node2D
	add_child(main)
	main.call("_start_wave")

	var expected_enemy_counts := [5, 7, 9]
	var progression_passed := true
	for expected_wave in range(1, 4):
		var current_wave: int = main.get("wave")
		var remaining: int = main.get("enemies_remaining")
		progression_passed = progression_passed and current_wave == expected_wave
		progression_passed = progression_passed and remaining == expected_enemy_counts[expected_wave - 1]

		for enemy in main.get_children():
			if enemy.is_in_group("enemies"):
				enemy.take_damage(1000)

		progression_passed = progression_passed and int(main.get("enemies_remaining")) == 0
		main.call("_process", 0.01)
		progression_passed = progression_passed and int(main.get("wave")) == expected_wave + 1
		main.call("_process", 2.1)

	var status_label := main.get_node("CanvasLayer/StatusLabel") as Label
	var wave_label := main.get_node("CanvasLayer/HUD/WaveLabel") as Label
	_check(
		"Completing Waves 1-3 schedules the next wave and Wave 4 starts with scaled spawns",
		progression_passed
			and bool(main.get("wave_active"))
			and int(main.get("wave")) == 4
			and int(main.get("enemies_remaining")) == 11
			and wave_label.text == "WAVE 4"
			and not status_label.visible
	)
	main.queue_free()


func _check(description: String, passed: bool) -> void:
	checks_run += 1
	if passed:
		print("[PASS] ", description)
	else:
		failures += 1
		push_error("[FAIL] " + description)
