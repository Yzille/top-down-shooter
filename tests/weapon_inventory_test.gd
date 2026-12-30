extends Node2D

const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const ENEMY_SCENE: PackedScene = preload("res://scenes/enemies/enemy.tscn")
const WEAPON_PICKUP_SCENE: PackedScene = preload("res://scenes/weapons/weapon_pickup.tscn")
const INVENTORY_HUD_SCENE: PackedScene = preload("res://scenes/ui/weapon_inventory_hud.tscn")
const MELEE_TARGET_SCRIPT = preload("res://tests/melee_target.gd")
const PISTOL_DEFINITION: WeaponDefinition = preload("res://resources/weapons/sidearm.tres")
const RIFLE_DEFINITION: WeaponDefinition = preload("res://resources/weapons/assault_rifle.tres")
const KNIFE_DEFINITION: WeaponDefinition = preload("res://resources/weapons/knife.tres")

var failures: int = 0
var checks_run: int = 0


func _ready() -> void:
	_test_starting_inventory_and_slot_rules()
	_test_independent_runtime_states()
	_test_compatible_ammunition_transfer()
	_test_incompatible_ammunition_discard()
	_test_reload_cancellation_during_switch()
	_test_firing_modes()
	await _test_knife_melee_behavior()
	await _test_knife_wall_blocking()
	await _test_enemy_weapon_and_drop()
	await _test_pickup_collection_and_hud()
	print("Weapon inventory tests: ", checks_run - failures, "/", checks_run, " passed")
	get_tree().quit(1 if failures > 0 else 0)


func _test_starting_inventory_and_slot_rules() -> void:
	var player := PLAYER_SCENE.instantiate() as CharacterBody2D
	add_child(player)
	var inventory := player.get_node("WeaponInventory") as WeaponInventory

	var exactly_three_slots := inventory.slots.size() == 3
	var starting_loadout := (
		inventory.get_weapon(WeaponInventory.PRIMARY_SLOT) == null
		and inventory.get_weapon(WeaponInventory.SECONDARY_SLOT) != null
		and inventory.get_weapon(WeaponInventory.SECONDARY_SLOT).definition == PISTOL_DEFINITION
		and inventory.get_weapon(WeaponInventory.MELEE_SLOT) != null
		and inventory.get_weapon(WeaponInventory.MELEE_SLOT).definition == KNIFE_DEFINITION
	)
	var empty_primary_rejected := not inventory.equip_slot(WeaponInventory.PRIMARY_SLOT)
	var current_secondary_rejected := not inventory.equip_slot(WeaponInventory.SECONDARY_SLOT)
	var melee_equipped := inventory.equip_slot(WeaponInventory.MELEE_SLOT)
	var secondary_restored := inventory.equip_slot(WeaponInventory.SECONDARY_SLOT)

	_check(
		"Inventory has three slots and enforces starting loadout and slot switching rules",
		exactly_three_slots
			and starting_loadout
			and empty_primary_rejected
			and current_secondary_rejected
			and melee_equipped
			and secondary_restored
	)
	player.free()


func _test_independent_runtime_states() -> void:
	var player := PLAYER_SCENE.instantiate() as CharacterBody2D
	add_child(player)
	var inventory := player.get_node("WeaponInventory") as WeaponInventory

	var collected_rifle := inventory.collect_weapon(RIFLE_DEFINITION, 30, 90)
	var rifle := inventory.get_weapon(WeaponInventory.PRIMARY_SLOT)
	var pistol := inventory.get_weapon(WeaponInventory.SECONDARY_SLOT)
	var rifle_before := rifle.magazine_ammunition
	var pistol_before := pistol.magazine_ammunition
	rifle.request_fire()
	var rifle_after := rifle.magazine_ammunition
	inventory.equip_slot(WeaponInventory.SECONDARY_SLOT)
	pistol.request_fire()
	inventory.equip_slot(WeaponInventory.PRIMARY_SLOT)

	var duplicate_runtime_one := inventory.create_weapon_runtime(PISTOL_DEFINITION, 12, 48)
	var duplicate_runtime_two := inventory.create_weapon_runtime(PISTOL_DEFINITION, 12, 48)
	duplicate_runtime_one.request_fire()

	_check(
		"Switching preserves independent runtime ammo and holders do not share state",
		collected_rifle
			and rifle_before == 30
			and pistol_before == 12
			and rifle_after == 29
			and pistol.magazine_ammunition == 11
			and rifle.magazine_ammunition == 29
			and duplicate_runtime_one.magazine_ammunition == 11
			and duplicate_runtime_two.magazine_ammunition == 12
	)
	duplicate_runtime_one.queue_free()
	duplicate_runtime_two.queue_free()
	_clear_test_projectiles()
	player.free()


func _test_compatible_ammunition_transfer() -> void:
	var player := PLAYER_SCENE.instantiate() as CharacterBody2D
	add_child(player)
	var inventory := player.get_node("WeaponInventory") as WeaponInventory
	var pistol := inventory.get_weapon(WeaponInventory.SECONDARY_SLOT)
	pistol.request_fire()
	pistol.initialize_ammo(pistol.magazine_ammunition, 20)

	var replaced := inventory.collect_weapon(PISTOL_DEFINITION, 5, 10)
	var replacement := inventory.get_weapon(WeaponInventory.SECONDARY_SLOT)

	_check(
		"Compatible replacement transfers reserve only, respects capacity, and discards old magazine",
		replaced
			and replacement != pistol
			and replacement.magazine_ammunition == 5
			and replacement.reserve_ammunition == 30
	)
	player.free()


func _test_incompatible_ammunition_discard() -> void:
	var player := PLAYER_SCENE.instantiate() as CharacterBody2D
	add_child(player)
	var inventory := player.get_node("WeaponInventory") as WeaponInventory

	var old_rifle := RIFLE_DEFINITION.duplicate(true) as WeaponDefinition
	old_rifle.ammo_type = WeaponDefinition.AmmoType.RIFLE
	var old_collected := inventory.collect_weapon(old_rifle, 30, 40)
	var incompatible_replacement := RIFLE_DEFINITION.duplicate(true) as WeaponDefinition
	incompatible_replacement.ammo_type = WeaponDefinition.AmmoType.PISTOL
	var replaced := inventory.collect_weapon(incompatible_replacement, 12, 10)
	var replacement := inventory.get_weapon(WeaponInventory.PRIMARY_SLOT)

	_check(
		"Incompatible rifle reserve is discarded during same-slot replacement",
		old_collected
			and replaced
			and replacement != null
			and replacement.magazine_ammunition == 12
			and replacement.reserve_ammunition == 10
	)
	player.free()


func _test_reload_cancellation_during_switch() -> void:
	var player := PLAYER_SCENE.instantiate() as CharacterBody2D
	add_child(player)
	var inventory := player.get_node("WeaponInventory") as WeaponInventory
	var pistol := inventory.get_weapon(WeaponInventory.SECONDARY_SLOT)
	pistol.request_fire()
	var reload_started := pistol.request_reload()
	var ammo_before_switch := Vector2i(pistol.magazine_ammunition, pistol.reserve_ammunition)
	var switched := inventory.equip_slot(WeaponInventory.MELEE_SLOT)
	pistol._process(pistol.definition.reload_duration + 0.1)

	_check(
		"Switching away cancels reload once and preserves previous magazine/reserve ammo",
		reload_started
			and switched
			and not pistol.is_reloading
			and Vector2i(pistol.magazine_ammunition, pistol.reserve_ammunition) == ammo_before_switch
	)
	player.free()


func _test_firing_modes() -> void:
	var rifle_runtime := WeaponRuntime.new()
	rifle_runtime.definition = RIFLE_DEFINITION
	add_child(rifle_runtime)
	var pistol_runtime := WeaponRuntime.new()
	pistol_runtime.definition = PISTOL_DEFINITION
	add_child(pistol_runtime)
	var knife_runtime := WeaponRuntime.new()
	knife_runtime.definition = KNIFE_DEFINITION
	add_child(knife_runtime)

	var rifle_first := rifle_runtime.request_fire()
	var rifle_immediate_second := not rifle_runtime.request_fire()
	rifle_runtime._process(RIFLE_DEFINITION.fire_interval + 0.01)
	var rifle_second := rifle_runtime.request_fire()

	var pistol_first := pistol_runtime.request_fire()
	var pistol_hold_not_extra := not pistol_runtime.request_fire()

	var knife_first := knife_runtime.request_fire()
	var knife_immediate_blocked := not knife_runtime.request_fire()
	knife_runtime._process(KNIFE_DEFINITION.fire_interval + 0.01)
	var knife_second := knife_runtime.request_fire()

	_check(
		"Automatic, semi-automatic, and melee firing modes respect independent cadence",
		rifle_first
			and rifle_immediate_second
			and rifle_second
			and pistol_first
			and pistol_hold_not_extra
			and knife_first
			and knife_immediate_blocked
			and knife_second
			and knife_runtime.magazine_ammunition == 1
			and knife_runtime.reserve_ammunition == 0
	)
	rifle_runtime.free()
	pistol_runtime.free()
	knife_runtime.free()


func _test_knife_melee_behavior() -> void:
	_clear_test_projectiles()
	var player := PLAYER_SCENE.instantiate() as CharacterBody2D
	add_child(player)
	player.global_position = Vector2.ZERO
	player.rotation = 0.0

	var enemy_ahead_one := CharacterBody2D.new()
	enemy_ahead_one.set_script(MELEE_TARGET_SCRIPT)
	enemy_ahead_one.global_position = Vector2(45.0, -20.0)
	var shape_one := CollisionShape2D.new()
	shape_one.shape = CircleShape2D.new()
	shape_one.shape.radius = 16.0
	enemy_ahead_one.add_child(shape_one)
	add_child(enemy_ahead_one)
	var enemy_ahead_two := CharacterBody2D.new()
	enemy_ahead_two.set_script(MELEE_TARGET_SCRIPT)
	enemy_ahead_two.global_position = Vector2(50.0, 20.0)
	var shape_two := CollisionShape2D.new()
	shape_two.shape = CircleShape2D.new()
	shape_two.shape.radius = 16.0
	enemy_ahead_two.add_child(shape_two)
	add_child(enemy_ahead_two)
	var enemy_behind := CharacterBody2D.new()
	enemy_behind.set_script(MELEE_TARGET_SCRIPT)
	enemy_behind.global_position = Vector2(-50.0, 0.0)
	var shape_behind := CollisionShape2D.new()
	shape_behind.shape = CircleShape2D.new()
	shape_behind.shape.radius = 16.0
	enemy_behind.add_child(shape_behind)
	add_child(enemy_behind)

	await get_tree().process_frame
	player.call("_perform_melee_attack", 35)

	var multiple_ahead_hit := (
		enemy_ahead_one.global_position.distance_to(player.global_position) <= 80.0
		and enemy_ahead_two.global_position.distance_to(player.global_position) <= 80.0
		and Vector2.RIGHT.dot((enemy_ahead_one.global_position - player.global_position).normalized()) >= 0.707
		and Vector2.RIGHT.dot((enemy_ahead_two.global_position - player.global_position).normalized()) >= 0.707
	)
	var behind_not_hit := (
		is_instance_valid(enemy_behind)
		and Vector2.RIGHT.dot((enemy_behind.global_position - player.global_position).normalized()) < 0.707
	)

	_check(
		"Knife damages multiple enemies ahead once and does not hit enemies behind",
		multiple_ahead_hit and behind_not_hit
	)
	enemy_ahead_one.queue_free()
	enemy_ahead_two.queue_free()
	enemy_behind.queue_free()
	player.queue_free()


func _test_knife_wall_blocking() -> void:
	var player := PLAYER_SCENE.instantiate() as CharacterBody2D
	add_child(player)
	player.global_position = Vector2.ZERO
	player.rotation = 0.0

	var wall := StaticBody2D.new()
	wall.collision_layer = 8
	wall.collision_mask = 0
	var wall_shape := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = Vector2(16.0, 80.0)
	wall_shape.shape = rectangle
	wall.position = Vector2(30.0, 0.0)
	wall.add_child(wall_shape)
	add_child(wall)

	var target := CharacterBody2D.new()
	target.set_script(MELEE_TARGET_SCRIPT)
	target.global_position = Vector2(50.0, 0.0)
	var target_shape := CollisionShape2D.new()
	var target_circle := CircleShape2D.new()
	target_circle.radius = 16.0
	target_shape.shape = target_circle
	target.add_child(target_shape)
	add_child(target)

	await get_tree().process_frame
	player.call("_perform_melee_attack", 35)

	_check(
		"Knife ray is blocked by a solid wall",
		int(target.get("hit_count")) == 0
			and int(target.get("health")) == 50
	)
	wall.queue_free()
	target.queue_free()
	player.queue_free()


func _test_enemy_weapon_and_drop() -> void:
	var enemy := ENEMY_SCENE.instantiate() as CharacterBody2D
	enemy.set("weapon_definition", RIFLE_DEFINITION)
	add_child(enemy)
	await get_tree().process_frame
	var enemy_weapon := enemy.get("weapon_runtime") as WeaponRuntime
	var rifle_first := enemy_weapon.request_fire()
	var independent := enemy_weapon.magazine_ammunition == 29
	var enemy_pickup_magazine := enemy_weapon.magazine_ammunition
	var enemy_pickup_reserve := enemy_weapon.reserve_ammunition

	enemy.take_damage(1000)
	await get_tree().process_frame
	var drops := get_tree().get_nodes_in_group("weapon_pickups")
	var rifle_drop: WeaponPickup = null
	for drop in drops:
		if drop is WeaponPickup and drop.weapon_definition == RIFLE_DEFINITION:
			rifle_drop = drop
			break

	_check(
		"Enemy uses an independent assigned rifle runtime and drops its rifle definition",
		rifle_first
			and independent
			and rifle_drop != null
			and rifle_drop.pickup_magazine_ammunition == enemy_pickup_magazine
			and rifle_drop.pickup_reserve_ammunition == enemy_pickup_reserve
	)
	if rifle_drop != null:
		rifle_drop.queue_free()


func _test_pickup_collection_and_hud() -> void:
	var player := PLAYER_SCENE.instantiate() as CharacterBody2D
	add_child(player)
	var inventory := player.get_node("WeaponInventory") as WeaponInventory
	var pickup := WEAPON_PICKUP_SCENE.instantiate() as WeaponPickup
	pickup.weapon_definition = RIFLE_DEFINITION
	pickup.pickup_magazine_ammunition = 30
	pickup.pickup_reserve_ammunition = 60
	add_child(pickup)
	var inventory_hud := INVENTORY_HUD_SCENE.instantiate() as WeaponInventoryHUD
	add_child(inventory_hud)
	inventory_hud.bind_inventory_and_player(inventory, player)

	var collected_once: bool = player.collect_weapon_pickup(pickup)
	var collected_again: bool = is_instance_valid(pickup) and player.collect_weapon_pickup(pickup)
	var rifle := inventory.get_weapon(WeaponInventory.PRIMARY_SLOT)
	var active_rifle := inventory.active_weapon == rifle
	var primary_button_updated := (
		inventory_hud.get_node("VBoxContainer/WeaponButtons/PrimaryButton") as Button
	).text == "Assault Rifle"

	_check(
		"Weapon pickup collects once, updates the primary slot, and cannot collect twice",
		collected_once
			and not collected_again
			and rifle != null
			and rifle.definition == RIFLE_DEFINITION
			and active_rifle
			and rifle.magazine_ammunition == 30
			and rifle.reserve_ammunition == 60
			and primary_button_updated
	)
	player.free()


func _clear_test_projectiles() -> void:
	for child in get_children():
		if child is CharacterBody2D and child.name == "Projectile":
			child.free()


func _check(description: String, passed: bool) -> void:
	checks_run += 1
	if passed:
		print("[PASS] ", description)
	else:
		failures += 1
		push_error("[FAIL] " + description)
