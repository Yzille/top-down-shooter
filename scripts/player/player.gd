extends CharacterBody2D

const COMBAT_EFFECT_SCENE: PackedScene = preload("res://scenes/effects/combat_effect.tscn")
const COMBAT_EFFECT_SCRIPT = preload("res://scripts/effects/combat_effect.gd")
const KNIFE_DEFINITION: WeaponDefinition = preload("res://resources/weapons/knife.tres")

signal health_changed(current_health: int, maximum_health: int)
signal died
signal weapon_changed(weapon_runtime: WeaponRuntime)
signal inventory_changed
signal nearby_pickup_changed(pickup: WeaponPickup)

@export var move_speed: float = 220.0
@export var maximum_health: int = 100
@export var invulnerability_time: float = 0.8

var health: int
var can_take_damage: bool = true
var original_sprite_modulate: Color
var damage_flash_tween: Tween

@onready var sprite: Sprite2D = $Sprite
@onready var weapon_runtime: WeaponRuntime = $WeaponRuntime
@onready var weapon_inventory: WeaponInventory = $WeaponInventory
@onready var pickup_detector: Area2D = $PickupDetector
var active_weapon_runtime: WeaponRuntime
var nearby_pickups: Array[WeaponPickup] = []
var nearby_pickup: WeaponPickup


func _ready() -> void:
	health = maximum_health
	original_sprite_modulate = sprite.modulate
	weapon_runtime.weapon_fired.connect(_on_weapon_fired)
	weapon_inventory.weapon_runtime_added.connect(_on_weapon_runtime_added)
	weapon_inventory.weapon_changed.connect(_on_inventory_weapon_changed)
	weapon_inventory.inventory_changed.connect(_on_inventory_changed)
	pickup_detector.area_entered.connect(_on_pickup_detector_area_entered)
	pickup_detector.area_exited.connect(_on_pickup_detector_area_exited)
	weapon_inventory.initialize_starting_loadout(weapon_runtime, KNIFE_DEFINITION)
	active_weapon_runtime = weapon_inventory.active_weapon
	health_changed.emit(health, maximum_health)


func _physics_process(_delta: float) -> void:
	var input_direction := Input.get_vector(
		"move_left",
		"move_right",
		"move_up",
		"move_down"
	)
	velocity = input_direction * move_speed
	move_and_slide()

	look_at(get_global_mouse_position())

	_update_nearest_pickup()

	if Input.is_action_just_pressed("interact"):
		collect_nearest_pickup()

	if Input.is_action_just_pressed("reload") and active_weapon_runtime != null:
		active_weapon_runtime.request_reload()

	if Input.is_action_just_pressed("weapon_primary"):
		weapon_inventory.equip_slot(WeaponInventory.PRIMARY_SLOT)
	elif Input.is_action_just_pressed("weapon_secondary"):
		weapon_inventory.equip_slot(WeaponInventory.SECONDARY_SLOT)
	elif Input.is_action_just_pressed("weapon_melee"):
		weapon_inventory.equip_slot(WeaponInventory.MELEE_SLOT)

	_request_attack_input()


func _on_weapon_fired(projectile_scene: PackedScene, damage: int) -> void:
	if projectile_scene == null:
		_perform_melee_attack(damage)
		return

	var projectile := projectile_scene.instantiate() as CharacterBody2D
	if projectile == null:
		push_error("Weapon projectile scene must have a CharacterBody2D root.")
		return

	projectile.global_position = global_position + Vector2.RIGHT.rotated(rotation) * 32.0
	projectile.rotation = rotation
	projectile.set("direction", Vector2.RIGHT.rotated(rotation))
	projectile.set("source", self)
	projectile.set("damage", damage)
	if active_weapon_runtime != null and active_weapon_runtime.definition != null:
		projectile.set("speed", active_weapon_runtime.definition.projectile_speed)
	get_tree().current_scene.add_child(projectile)


func _request_attack_input() -> void:
	if active_weapon_runtime == null or active_weapon_runtime.definition == null:
		return

	var firing_mode := active_weapon_runtime.definition.firing_mode
	match firing_mode:
		WeaponDefinition.FiringMode.SEMI_AUTOMATIC:
			if Input.is_action_just_pressed("shoot"):
				active_weapon_runtime.request_fire()
		WeaponDefinition.FiringMode.AUTOMATIC:
			if Input.is_action_pressed("shoot"):
				active_weapon_runtime.request_fire()
		WeaponDefinition.FiringMode.MELEE:
			if Input.is_action_pressed("shoot"):
				active_weapon_runtime.request_fire()


func _perform_melee_attack(damage: int) -> void:
	if active_weapon_runtime == null or active_weapon_runtime.definition == null:
		return

	var definition := active_weapon_runtime.definition
	var forward := Vector2.RIGHT.rotated(rotation)
	var attack_range := definition.melee_range
	var arc_cosine := cos(deg_to_rad(definition.melee_arc_degrees * 0.5))
	var damaged_instance_ids: Array[int] = []
	var state := get_world_2d().direct_space_state
	for collider_node in get_tree().get_nodes_in_group("enemies"):
		if damaged_instance_ids.has(collider_node.get_instance_id()):
			continue
		if not (collider_node is CharacterBody2D):
			continue
		var enemy: CharacterBody2D = collider_node
		var to_enemy: Vector2 = enemy.global_position - global_position
		if to_enemy.length() <= attack_range and forward.dot(to_enemy.normalized()) >= arc_cosine:
			var ray := PhysicsRayQueryParameters2D.create(
				global_position,
				enemy.global_position,
				10
			)
			var obstruction := state.intersect_ray(ray)
			if not obstruction.is_empty():
				var first_collider: Variant = obstruction.get("collider")
				if first_collider != enemy:
					continue

			damaged_instance_ids.append(enemy.get_instance_id())
			if enemy.has_method("take_damage"):
				enemy.take_damage(damage)


func equip_weapon_slot(slot: int) -> bool:
	return weapon_inventory.equip_slot(slot)


func collect_weapon_pickup(pickup: WeaponPickup) -> bool:
	if not is_instance_valid(pickup) or pickup.is_collected or pickup.weapon_definition == null:
		return false

	var collected := weapon_inventory.collect_weapon(
		pickup.weapon_definition,
		pickup.pickup_magazine_ammunition,
		pickup.pickup_reserve_ammunition
	)
	if collected:
		pickup.mark_collected()
		nearby_pickups.erase(pickup)
		_update_nearest_pickup()
		pickup.queue_free()
	return collected


func collect_nearest_pickup() -> bool:
	_update_nearest_pickup()
	if nearby_pickup == null:
		return false
	return collect_weapon_pickup(nearby_pickup)


func _on_pickup_detector_area_entered(area: Area2D) -> void:
	if area is WeaponPickup:
		if not nearby_pickups.has(area):
			nearby_pickups.append(area)
		_update_nearest_pickup()


func _on_pickup_detector_area_exited(area: Area2D) -> void:
	if nearby_pickups.has(area):
		nearby_pickups.erase(area)
	_update_nearest_pickup()


func _update_nearest_pickup() -> void:
	var nearest: WeaponPickup = null
	var nearest_distance := INF
	for pickup in nearby_pickups:
		if not is_instance_valid(pickup):
			continue
		var distance := global_position.distance_squared_to(pickup.global_position)
		if distance < nearest_distance:
			nearest = pickup
			nearest_distance = distance

	if nearest != nearby_pickup:
		nearby_pickup = nearest
		nearby_pickup_changed.emit(nearby_pickup)


func _on_weapon_runtime_added(runtime: WeaponRuntime) -> void:
	runtime.weapon_fired.connect(_on_weapon_fired)


func _on_inventory_weapon_changed(runtime: WeaponRuntime) -> void:
	active_weapon_runtime = runtime
	if runtime != null:
		if not runtime.weapon_fired.is_connected(_on_weapon_fired):
			runtime.weapon_fired.connect(_on_weapon_fired)
	weapon_changed.emit(runtime)


func _on_inventory_changed() -> void:
	inventory_changed.emit()


func take_damage(amount: int) -> void:
	if not can_take_damage or health <= 0:
		return

	health = max(health - amount, 0)
	health_changed.emit(health, maximum_health)
	_play_damage_feedback()

	if health == 0:
		if active_weapon_runtime != null:
			active_weapon_runtime.cancel_reload()
		died.emit()
		set_physics_process(false)
		return

	can_take_damage = false
	var timer := get_tree().create_timer(invulnerability_time)
	timer.timeout.connect(func() -> void: can_take_damage = true)


func _play_damage_feedback() -> void:
	if damage_flash_tween != null and damage_flash_tween.is_valid():
		damage_flash_tween.kill()

	sprite.modulate = Color(1.8, 0.45, 0.45, original_sprite_modulate.a)
	damage_flash_tween = create_tween()
	damage_flash_tween.tween_property(sprite, "modulate", original_sprite_modulate, 0.14)

	var effect := COMBAT_EFFECT_SCENE.instantiate()
	effect.set("effect_type", COMBAT_EFFECT_SCRIPT.EffectType.PLAYER_HIT)
	effect.set("effect_color", Color(1.0, 0.22, 0.2))
	get_tree().current_scene.add_child(effect)
	effect.global_position = global_position

