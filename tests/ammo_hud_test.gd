extends Node2D

const AMMO_HUD_SCENE: PackedScene = preload("res://scenes/ui/ammo_hud.tscn")
const MAIN_SCENE: PackedScene = preload("res://scenes/main/main.tscn")
const PISTOL_DEFINITION: WeaponDefinition = preload("res://resources/weapons/sidearm.tres")

var failures: int = 0
var checks_run: int = 0


func _ready() -> void:
	_test_initial_ammunition_and_firing()
	_test_empty_magazine_display()
	_test_reload_display_and_transfer()
	_test_restart_initialization()
	_test_main_scene_binding()
	print("Ammo HUD tests: ", checks_run - failures, "/", checks_run, " passed")
	get_tree().quit(1 if failures > 0 else 0)


func _test_initial_ammunition_and_firing() -> void:
	var runtime := _create_runtime()
	var ammo_hud := _create_ammo_hud(runtime)
	var initial_values := _ammo_text(ammo_hud) == "12 / 48"
	var fired := runtime.request_fire()

	_check(
		"HUD initializes from runtime state and updates after firing",
		initial_values and fired and _ammo_text(ammo_hud) == "11 / 48"
	)
	_free_nodes(ammo_hud, runtime)


func _test_empty_magazine_display() -> void:
	var definition := _copy_pistol_definition()
	definition.magazine_capacity = 1
	definition.starting_reserve_ammunition = 0
	var runtime := _create_runtime(definition)
	var ammo_hud := _create_ammo_hud(runtime)
	var fired := runtime.request_fire()

	_check(
		"HUD displays zero ammunition when the magazine is emptied",
		fired and _ammo_text(ammo_hud) == "0 / 0"
	)
	_free_nodes(ammo_hud, runtime)


func _test_reload_display_and_transfer() -> void:
	var runtime := _create_runtime()
	var ammo_hud := _create_ammo_hud(runtime)
	runtime.request_fire()
	var reload_started := runtime.request_reload()
	var indicator_shown := _reload_label(ammo_hud).visible
	runtime._process(runtime.definition.reload_duration + 0.01)

	_check(
		"Reload indicator appears during reload and hides after updated ammo is shown",
		reload_started
			and indicator_shown
			and _ammo_text(ammo_hud) == "12 / 47"
			and not _reload_label(ammo_hud).visible
	)
	_free_nodes(ammo_hud, runtime)


func _test_restart_initialization() -> void:
	var runtime := _create_runtime()
	var ammo_hud := _create_ammo_hud(runtime)

	_check(
		"New HUD binding initializes correctly after a run restart",
		_ammo_text(ammo_hud) == "12 / 48"
			and not _reload_label(ammo_hud).visible
	)
	_free_nodes(ammo_hud, runtime)


func _test_main_scene_binding() -> void:
	var main := MAIN_SCENE.instantiate() as Node2D
	add_child(main)
	var ammo_hud := main.get_node("CanvasLayer/AmmoHUD") as AmmoHUD

	_check(
		"Main scene binds the HUD to the player's initialized weapon runtime",
		_ammo_text(ammo_hud) == "12 / 48"
	)
	main.free()


func _create_runtime(definition: WeaponDefinition = null) -> WeaponRuntime:
	var runtime := WeaponRuntime.new()
	runtime.definition = definition if definition != null else _copy_pistol_definition()
	add_child(runtime)
	return runtime


func _create_ammo_hud(runtime: WeaponRuntime) -> AmmoHUD:
	var ammo_hud := AMMO_HUD_SCENE.instantiate() as AmmoHUD
	add_child(ammo_hud)
	ammo_hud.bind_weapon_runtime(runtime)
	return ammo_hud


func _copy_pistol_definition() -> WeaponDefinition:
	return PISTOL_DEFINITION.duplicate(true) as WeaponDefinition


func _ammo_text(ammo_hud: AmmoHUD) -> String:
	return (ammo_hud.get_node("MarginContainer/VBoxContainer/AmmoLabel") as Label).text


func _reload_label(ammo_hud: AmmoHUD) -> Label:
	return ammo_hud.get_node("MarginContainer/VBoxContainer/ReloadLabel") as Label


func _free_nodes(ammo_hud: AmmoHUD, runtime: WeaponRuntime) -> void:
	ammo_hud.free()
	runtime.free()


func _check(description: String, passed: bool) -> void:
	checks_run += 1
	if passed:
		print("[PASS] ", description)
	else:
		failures += 1
		push_error("[FAIL] " + description)
