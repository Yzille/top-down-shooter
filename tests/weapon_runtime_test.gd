extends Node2D

const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const PISTOL_DEFINITION: WeaponDefinition = preload("res://resources/weapons/sidearm.tres")

var failures: int = 0
var checks_run: int = 0
var ammo_events: Array[Vector2i] = []
var fired_events: Array[Dictionary] = []
var reload_started_count: int = 0
var reload_completed_count: int = 0


func _ready() -> void:
	_test_initial_state_and_successful_fire()
	_test_fire_cadence()
	_test_empty_magazine()
	_test_reload_transfer_and_signals()
	_test_reload_restrictions()
	_test_partial_reserve_transfer()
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


func _test_player_projectile_integration() -> void:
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
	if is_instance_valid(spawned_projectile):
		spawned_projectile.queue_free()
	player.queue_free()


func _create_runtime(definition: WeaponDefinition = null) -> WeaponRuntime:
	_reset_signal_captures()
	var runtime := WeaponRuntime.new()
	runtime.definition = definition if definition != null else _copy_pistol_definition()
	runtime.ammo_changed.connect(_on_ammo_changed)
	runtime.weapon_fired.connect(_on_weapon_fired)
	runtime.reload_started.connect(_on_reload_started)
	runtime.reload_completed.connect(_on_reload_completed)
	add_child(runtime)
	return runtime


func _copy_pistol_definition() -> WeaponDefinition:
	return PISTOL_DEFINITION.duplicate(true) as WeaponDefinition


func _reset_signal_captures() -> void:
	ammo_events.clear()
	fired_events.clear()
	reload_started_count = 0
	reload_completed_count = 0


func _on_ammo_changed(magazine_ammunition: int, reserve_ammunition: int) -> void:
	ammo_events.append(Vector2i(magazine_ammunition, reserve_ammunition))


func _on_weapon_fired(projectile_scene: PackedScene, damage: int) -> void:
	fired_events.append({"projectile_scene": projectile_scene, "damage": damage})


func _on_reload_started() -> void:
	reload_started_count += 1


func _on_reload_completed() -> void:
	reload_completed_count += 1


func _check(description: String, passed: bool) -> void:
	checks_run += 1
	if passed:
		print("[PASS] ", description)
	else:
		failures += 1
		push_error("[FAIL] " + description)
