extends Node2D

const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const AMMO_HUD_SCENE: PackedScene = preload("res://scenes/ui/ammo_hud.tscn")
const PISTOL_DEFINITION: WeaponDefinition = preload("res://resources/weapons/sidearm.tres")
const PROJECTILE_SCRIPT = preload("res://scripts/projectiles/projectile.gd")

var failures: int = 0
var checks_run: int = 0
var ammo_events: Array[Vector2i] = []
var fired_events: Array[Dictionary] = []
var reload_started_count: int = 0
var reload_completed_count: int = 0
var reload_cancelled_count: int = 0


func _ready() -> void:
	_test_initial_state_and_successful_fire()
	_test_fire_cadence()
	_test_empty_magazine()
	_test_reload_transfer_and_signals()
	_test_reload_restrictions()
	_test_partial_reserve_transfer()
	_test_fire_requests_during_reload()
	_test_repeated_reload_requests()
	_test_empty_magazine_without_reserve()
	_test_firing_cadence_after_reload()
	_test_reload_interrupted_by_death()
	_test_ammunition_conservation_under_repeated_requests()
	_test_player_projectile_integration()
	print("Weapon runtime tests: ", checks_run - failures, "/", checks_run, " passed")
	get_tree().quit(1 if failures > 0 else 0)


func _test_initial_state_and_successful_fire() -> void:
	var runtime := _create_runtime()
	var initial_ammo_signal := ammo_events.size() == 1 and ammo_events[0] == Vector2i(12, 48)
	var fired := runtime.request_fire()

	_check(
		"Sidearm initializes with 12/48 ammunition and firing consumes one round",
		initial_ammo_signal and fired and runtime.magazine_ammunition == 11
			and runtime.reserve_ammunition == 48
	)
	_check(
		"Firing emits projectile, damage, and ammunition state",
		fired_events.size() == 1
			and fired_events[0]["projectile_scene"] == PISTOL_DEFINITION.projectile_scene
			and int(fired_events[0]["damage"]) == 25
			and ammo_events.size() == 2
			and ammo_events[1] == Vector2i(11, 48)
	)
	runtime.queue_free()


func _test_fire_cadence() -> void:
	var runtime := _create_runtime()
	var first_shot := runtime.request_fire()
	var immediate_blocked := not runtime.request_fire()
	runtime._process(0.24)
	var early_blocked := not runtime.request_fire()
	runtime._process(0.02)
	var cadence_elapsed := runtime.request_fire()

	_check(
		"Fire cadence blocks requests until the configured interval elapses",
		first_shot and immediate_blocked and early_blocked and cadence_elapsed
			and runtime.magazine_ammunition == 10
	)
	runtime.queue_free()


func _test_empty_magazine() -> void:
	var definition := _copy_pistol_definition()
	definition.magazine_capacity = 1
	definition.starting_reserve_ammunition = 0
	var runtime := _create_runtime(definition)

	var initial_shot := runtime.request_fire()
	var empty_requests_blocked := not runtime.request_fire() and not runtime.request_fire()

	_check(
		"Empty magazine blocks firing and ammunition never becomes negative",
		initial_shot and empty_requests_blocked
			and runtime.magazine_ammunition == 0
			and runtime.reserve_ammunition == 0
			and fired_events.size() == 1
	)
	runtime.queue_free()


func _test_reload_transfer_and_signals() -> void:
	var runtime := _create_runtime()
	for shot in 7:
		if not runtime.request_fire():
			_check("Seven rounds can be fired before reload", false)
			runtime.queue_free()
			return
		runtime._process(0.26)

	var ammunition_before_reload := runtime.magazine_ammunition + runtime.reserve_ammunition
	var reload_started := runtime.request_reload()
	var firing_blocked := not runtime.request_fire()
	runtime._process(1.49)
	var reload_still_active := runtime.is_reloading
	runtime._process(0.02)
	var ammunition_after_reload := runtime.magazine_ammunition + runtime.reserve_ammunition

	_check(
		"Reload starts, blocks firing, and remains active until its duration elapses",
		reload_started and firing_blocked and reload_still_active
	)
	_check(
		"Reload fills the magazine without creating ammunition",
		not runtime.is_reloading
			and runtime.magazine_ammunition == 12
			and runtime.reserve_ammunition == 41
			and ammunition_after_reload == ammunition_before_reload
	)
	_check(
		"Reload start, completion, and ammo-change signals are emitted",
		reload_started_count == 1
			and reload_completed_count == 1
			and ammo_events.back() == Vector2i(12, 41)
	)
	runtime.queue_free()


func _test_reload_restrictions() -> void:
	var full_magazine_runtime := _create_runtime()
	var full_magazine_blocked := not full_magazine_runtime.request_reload()
	full_magazine_runtime.queue_free()

	var empty_reserve_definition := _copy_pistol_definition()
	empty_reserve_definition.starting_reserve_ammunition = 0
	var empty_reserve_runtime := _create_runtime(empty_reserve_definition)
	var empty_reserve_blocked := not empty_reserve_runtime.request_reload()

	_check(
		"Reload is prevented when the magazine is full or reserve ammunition is empty",
		full_magazine_blocked and empty_reserve_blocked
			and not empty_reserve_runtime.is_reloading
			and reload_started_count == 0
	)
	empty_reserve_runtime.queue_free()


func _test_partial_reserve_transfer() -> void:
	var definition := _copy_pistol_definition()
	definition.starting_reserve_ammunition = 3
	var runtime := _create_runtime(definition)
	for shot in 10:
		if not runtime.request_fire():
			_check("Ten rounds can be fired before partial-reserve reload", false)
			runtime.queue_free()
			return
		runtime._process(0.26)

	var ammunition_before_reload := runtime.magazine_ammunition + runtime.reserve_ammunition
	var reload_started := runtime.request_reload()
	runtime._process(definition.reload_duration + 0.01)

	_check(
		"Reload transfers only available reserve ammunition and creates none",
		reload_started and runtime.magazine_ammunition == 5
			and runtime.reserve_ammunition == 0
			and runtime.magazine_ammunition + runtime.reserve_ammunition == ammunition_before_reload
	)
	runtime.queue_free()


func _test_fire_requests_during_reload() -> void:
	var runtime := _create_runtime()
	var fired_before_reload := runtime.request_fire()
	var reload_started := runtime.request_reload()
	var ammunition_before_requests := runtime.magazine_ammunition
	var fired_event_count_before_requests := fired_events.size()
	var all_fire_requests_blocked := true

	for request_index in 5:
		all_fire_requests_blocked = all_fire_requests_blocked and not runtime.request_fire()

	var ammunition_unchanged := runtime.magazine_ammunition == ammunition_before_requests
	var no_projectiles_emitted := fired_events.size() == fired_event_count_before_requests
	runtime._process(runtime.definition.reload_duration + 0.01)
	var fired_after_reload := runtime.request_fire()
	var duplicate_shot_blocked := not runtime.request_fire()

	_check(
		"Held-fire requests during reload consume no ammunition or emit shots, then resume after completion",
		fired_before_reload
			and reload_started
			and all_fire_requests_blocked
			and ammunition_unchanged
			and no_projectiles_emitted
			and fired_after_reload
			and duplicate_shot_blocked
			and fired_events.size() == fired_event_count_before_requests + 1
	)
	runtime.queue_free()


func _test_repeated_reload_requests() -> void:
	var runtime := _create_runtime()
	runtime.request_fire()
	var first_reload_started := runtime.request_reload()
	var repeated_requests_rejected := true
	for request_index in 10:
		repeated_requests_rejected = repeated_requests_rejected and not runtime.request_reload()

	var total_ammunition_before_reload := runtime.magazine_ammunition + runtime.reserve_ammunition
	runtime._process(runtime.definition.reload_duration + 0.01)
	var ammo_signals_after_completion := ammo_events.size()
	runtime.call("_complete_reload")
	runtime.call("_complete_reload")
	runtime._process(runtime.definition.reload_duration + 0.01)
	var total_ammunition_after_reload := runtime.magazine_ammunition + runtime.reserve_ammunition

	_check(
		"Repeated reload inputs perform a single transfer and emit each reload signal once",
		first_reload_started
			and repeated_requests_rejected
			and reload_started_count == 1
			and reload_completed_count == 1
			and total_ammunition_after_reload == total_ammunition_before_reload
			and runtime.magazine_ammunition == runtime.definition.magazine_capacity
			and runtime.reserve_ammunition == 47
			and ammo_signals_after_completion == 3
			and ammo_events.size() == ammo_signals_after_completion
			and not runtime.is_reloading
	)
	runtime.queue_free()


func _test_empty_magazine_without_reserve() -> void:
	var definition := _copy_pistol_definition()
	definition.magazine_capacity = 1
	definition.starting_reserve_ammunition = 0
	var runtime := _create_runtime(definition)
	var ammo_hud := AMMO_HUD_SCENE.instantiate() as AmmoHUD
	add_child(ammo_hud)
	ammo_hud.bind_weapon_runtime(runtime)
	var first_shot_fired := runtime.request_fire()
	var reload_rejected := not runtime.request_reload()
	var additional_fire_rejected := not runtime.request_fire()
	runtime._process(definition.reload_duration * 2.0)

	_check(
		"Empty magazine with no reserve stays empty, cannot reload, and HUD remains accurate",
		first_shot_fired
			and reload_rejected
			and additional_fire_rejected
			and runtime.magazine_ammunition == 0
			and runtime.reserve_ammunition == 0
			and not runtime.is_reloading
			and not _reload_label(ammo_hud).visible
			and _ammo_text(ammo_hud) == "0 / 0"
			and reload_started_count == 0
			and reload_completed_count == 0
	)
	ammo_hud.free()
	runtime.queue_free()


func _test_firing_cadence_after_reload() -> void:
	var definition := _copy_pistol_definition()
	definition.fire_interval = 2.0
	definition.reload_duration = 0.5
	var runtime := _create_runtime(definition)
	var first_shot_fired := runtime.request_fire()
	var reload_started := runtime.request_reload()
	runtime._process(definition.reload_duration)
	var shot_blocked_before_interval := not runtime.request_fire()
	runtime._process(definition.fire_interval - definition.reload_duration - 0.01)
	var shot_still_blocked := not runtime.request_fire()
	runtime._process(0.02)
	var shot_allowed_after_interval := runtime.request_fire()
	var duplicate_shot_blocked := not runtime.request_fire()

	_check(
		"Reload neither bypasses nor resets the firing interval and allows one shot when ready",
		first_shot_fired
			and reload_started
			and shot_blocked_before_interval
			and shot_still_blocked
			and shot_allowed_after_interval
			and duplicate_shot_blocked
			and fired_events.size() == 2
			and runtime.magazine_ammunition == 11
			and runtime.reserve_ammunition == 47
	)
	runtime.queue_free()


func _test_reload_interrupted_by_death() -> void:
	_reset_signal_captures()
	_clear_test_projectiles()
	var player := PLAYER_SCENE.instantiate() as CharacterBody2D
	add_child(player)
	var runtime := player.get_node("WeaponRuntime") as WeaponRuntime
	runtime.reload_started.connect(_on_reload_started)
	runtime.reload_completed.connect(_on_reload_completed)
	runtime.reload_cancelled.connect(_on_reload_cancelled)
	var ammo_hud := AMMO_HUD_SCENE.instantiate() as AmmoHUD
	add_child(ammo_hud)
	ammo_hud.bind_weapon_runtime(runtime)

	var fired_before_death := runtime.request_fire()
	var reload_started := runtime.request_reload()
	var reload_indicator_shown := _reload_label(ammo_hud).visible
	player.call("take_damage", int(player.get("maximum_health")))
	var ammunition_at_death := Vector2i(
		runtime.magazine_ammunition,
		runtime.reserve_ammunition
	)
	var reload_indicator_hidden_on_death := not _reload_label(ammo_hud).visible
	runtime._process(runtime.definition.reload_duration + 0.1)

	var fresh_player := PLAYER_SCENE.instantiate() as CharacterBody2D
	add_child(fresh_player)
	var fresh_runtime := fresh_player.get_node("WeaponRuntime") as WeaponRuntime
	ammo_hud.bind_weapon_runtime(fresh_runtime)

	_check(
		"Player death cancels reload without transferring ammo or completing later; fresh player starts clean",
		fired_before_death
			and reload_started
			and reload_indicator_shown
			and reload_indicator_hidden_on_death
			and ammunition_at_death == Vector2i(11, 48)
			and Vector2i(runtime.magazine_ammunition, runtime.reserve_ammunition) == ammunition_at_death
			and not runtime.is_reloading
			and reload_started_count == 1
			and reload_completed_count == 0
			and reload_cancelled_count == 1
			and fresh_runtime.magazine_ammunition == fresh_runtime.definition.magazine_capacity
			and fresh_runtime.reserve_ammunition == fresh_runtime.definition.starting_reserve_ammunition
			and not fresh_runtime.is_reloading
			and _ammo_text(ammo_hud) == "12 / 48"
			and not _reload_label(ammo_hud).visible
	)
	ammo_hud.free()
	player.free()
	fresh_player.free()
	_clear_test_projectiles()


func _test_ammunition_conservation_under_repeated_requests() -> void:
	var definition := _copy_pistol_definition()
	definition.magazine_capacity = 3
	definition.starting_reserve_ammunition = 5
	var runtime := _create_runtime(definition)
	var starting_total := runtime.magazine_ammunition + runtime.reserve_ammunition
	var fired_rounds := 0
	while runtime.request_fire():
		fired_rounds += 1
		runtime._process(definition.fire_interval + 0.01)
	var empty_fire_requests_blocked := not runtime.request_fire() and not runtime.request_fire()
	var reload_started := runtime.request_reload()
	var repeated_reloads_blocked := not runtime.request_reload() and not runtime.request_reload()
	runtime._process(definition.reload_duration + 0.01)
	var ammunition_after_reload := runtime.magazine_ammunition + runtime.reserve_ammunition
	var repeated_completion_has_no_effect := not runtime.is_reloading
	runtime._process(definition.reload_duration * 2.0)

	_check(
		"Repeated fire/reload inputs never make ammunition negative or increase its total",
		fired_rounds == 3
			and empty_fire_requests_blocked
			and reload_started
			and repeated_reloads_blocked
			and repeated_completion_has_no_effect
			and runtime.magazine_ammunition == 3
			and runtime.reserve_ammunition == 2
			and ammunition_after_reload == starting_total - fired_rounds
			and runtime.magazine_ammunition + runtime.reserve_ammunition == starting_total - fired_rounds
			and runtime.magazine_ammunition >= 0
			and runtime.reserve_ammunition >= 0
	)
	runtime.queue_free()


func _test_player_projectile_integration() -> void:
	_clear_test_projectiles()
	var player := PLAYER_SCENE.instantiate() as CharacterBody2D
	add_child(player)
	var runtime := player.get_node("WeaponRuntime") as WeaponRuntime
	var fired := runtime.request_fire()
	var spawned_projectile: CharacterBody2D
	for child in get_children():
		if child is CharacterBody2D and child.name == "Projectile":
			spawned_projectile = child

	_check(
		"Player weapon event spawns the configured projectile with weapon damage",
		fired
			and is_instance_valid(spawned_projectile)
			and int(spawned_projectile.get("damage")) == 25
			and spawned_projectile.get("source") == player
	)

	var reload_started := runtime.request_reload()
	var projectiles_before_reload_fire_requests := _count_test_projectiles()
	var fire_requests_blocked := true
	for request_index in 5:
		fire_requests_blocked = fire_requests_blocked and not runtime.request_fire()
	var projectiles_unchanged := _count_test_projectiles() == projectiles_before_reload_fire_requests
	runtime._process(runtime.definition.reload_duration + 0.01)
	var fired_after_reload := runtime.request_fire()
	var projectiles_after_reload := _count_test_projectiles()

	_check(
		"Player reload blocks fire requests without spawning projectiles",
		reload_started
			and fire_requests_blocked
			and projectiles_unchanged
			and projectiles_before_reload_fire_requests == 1
	)
	_check(
		"Player firing resumes after reload completion",
		fired_after_reload
			and projectiles_after_reload == projectiles_before_reload_fire_requests + 1
	)
	_clear_test_projectiles()
	player.free()


func _create_runtime(definition: WeaponDefinition = null) -> WeaponRuntime:
	_reset_signal_captures()
	var runtime := WeaponRuntime.new()
	runtime.definition = definition if definition != null else _copy_pistol_definition()
	runtime.ammo_changed.connect(_on_ammo_changed)
	runtime.weapon_fired.connect(_on_weapon_fired)
	runtime.reload_started.connect(_on_reload_started)
	runtime.reload_completed.connect(_on_reload_completed)
	runtime.reload_cancelled.connect(_on_reload_cancelled)
	add_child(runtime)
	return runtime


func _copy_pistol_definition() -> WeaponDefinition:
	return PISTOL_DEFINITION.duplicate(true) as WeaponDefinition


func _reset_signal_captures() -> void:
	ammo_events.clear()
	fired_events.clear()
	reload_started_count = 0
	reload_completed_count = 0
	reload_cancelled_count = 0


func _count_test_projectiles() -> int:
	var projectile_count := 0
	for child in get_children():
		if child.get_script() == PROJECTILE_SCRIPT:
			projectile_count += 1
	return projectile_count


func _clear_test_projectiles() -> void:
	for child in get_children():
		if child.get_script() == PROJECTILE_SCRIPT:
			child.free()


func _ammo_text(ammo_hud: AmmoHUD) -> String:
	return (ammo_hud.get_node("MarginContainer/VBoxContainer/AmmoLabel") as Label).text


func _reload_label(ammo_hud: AmmoHUD) -> Label:
	return ammo_hud.get_node("MarginContainer/VBoxContainer/ReloadLabel") as Label


func _on_ammo_changed(magazine_ammunition: int, reserve_ammunition: int) -> void:
	ammo_events.append(Vector2i(magazine_ammunition, reserve_ammunition))


func _on_weapon_fired(projectile_scene: PackedScene, damage: int) -> void:
	fired_events.append({"projectile_scene": projectile_scene, "damage": damage})


func _on_reload_started() -> void:
	reload_started_count += 1


func _on_reload_completed() -> void:
	reload_completed_count += 1


func _on_reload_cancelled() -> void:
	reload_cancelled_count += 1


func _check(description: String, passed: bool) -> void:
	checks_run += 1
	if passed:
		print("[PASS] ", description)
	else:
		failures += 1
		push_error("[FAIL] " + description)
