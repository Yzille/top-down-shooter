extends CharacterBody2D

const COMBAT_EFFECT_SCENE: PackedScene = preload("res://scenes/effects/combat_effect.tscn")
const COMBAT_EFFECT_SCRIPT = preload("res://scripts/effects/combat_effect.gd")
const PROJECTILE_SCENE: PackedScene = preload("res://scenes/projectiles/projectile.tscn")
const WEAPON_PICKUP_SCENE: PackedScene = preload("res://scenes/weapons/weapon_pickup.tscn")
const PISTOL_DEFINITION: WeaponDefinition = preload("res://resources/weapons/sidearm.tres")

signal died

@export var move_speed: float = 95.0
@export var maximum_health: int = 50
@export var contact_damage: int = 10
@export var contact_cooldown: float = 0.8
@export var weapon_definition: WeaponDefinition

var player: Node2D
var health: int
var contact_timer: float = 0.0
var is_dead: bool = false
var original_sprite_modulate: Color
var hit_flash_tween: Tween
var weapon_runtime: WeaponRuntime
var attack_timer: float = 0.0

@onready var sprite: Sprite2D = $Sprite


func _ready() -> void:
	health = maximum_health
	original_sprite_modulate = sprite.modulate
	if weapon_definition == null:
		weapon_definition = PISTOL_DEFINITION
	weapon_runtime = WeaponRuntime.new()
	weapon_runtime.definition = weapon_definition
	weapon_runtime.weapon_fired.connect(_on_weapon_fired)
	add_child(weapon_runtime)


func _physics_process(delta: float) -> void:
	contact_timer = maxf(contact_timer - delta, 0.0)
	attack_timer = maxf(attack_timer - delta, 0.0)

	if player == null or not is_instance_valid(player):
		velocity = Vector2.ZERO
		move_and_slide()
		_update_weapon_combat(delta)
		return

	var to_player := player.global_position - global_position
	if to_player.length() > 1.0:
		velocity = to_player.normalized() * move_speed
	else:
		velocity = Vector2.ZERO

	move_and_slide()

	for index in get_slide_collision_count():
		var collision := get_slide_collision(index)
		var collider := collision.get_collider()
		if collider == player and contact_timer == 0.0:
			contact_timer = contact_cooldown
			if player.has_method("take_damage"):
				player.take_damage(contact_damage)


func take_damage(amount: int) -> void:
	if is_dead:
		return

	health = maxi(health - maxi(amount, 0), 0)
	if health == 0:
		is_dead = true
		_spawn_combat_effect(COMBAT_EFFECT_SCRIPT.EffectType.ENEMY_DEATH, Color(1.0, 0.28, 0.2))
		_drop_assigned_weapon()
		died.emit()
		queue_free()
		return

	_play_hit_flash()


func _update_weapon_combat(_delta: float) -> void:
	if weapon_runtime == null or weapon_definition == null:
		return
	if player == null or not is_instance_valid(player):
		return
	if is_dead:
		return

	var to_player := player.global_position - global_position
	var distance := to_player.length()
	if distance > weapon_definition.weapon_range:
		return

	var ray := PhysicsRayQueryParameters2D.create(
		global_position,
		player.global_position,
		10
	)
	var obstruction := get_world_2d().direct_space_state.intersect_ray(ray)
	if not obstruction.is_empty():
		var first_collider: Variant = obstruction.get("collider")
		if first_collider != player:
			return

	if weapon_runtime.magazine_ammunition <= 0:
		if weapon_runtime.reserve_ammunition > 0:
			weapon_runtime.request_reload()
		return

	match weapon_definition.firing_mode:
		WeaponDefinition.FiringMode.AUTOMATIC:
			weapon_runtime.request_fire()
		WeaponDefinition.FiringMode.SEMI_AUTOMATIC:
			if attack_timer <= 0.0:
				if weapon_runtime.request_fire():
					attack_timer = weapon_definition.fire_interval


func _on_weapon_fired(projectile_scene: PackedScene, damage: int) -> void:
	if projectile_scene == null:
		return

	var projectile := projectile_scene.instantiate() as CharacterBody2D
	if projectile == null:
		push_error("Enemy projectile scene must have a CharacterBody2D root.")
		return

	if player == null or not is_instance_valid(player):
		projectile.queue_free()
		return

	var direction := (player.global_position - global_position).normalized()
	projectile.global_position = global_position + direction * 24.0
	projectile.rotation = direction.angle()
	projectile.set("direction", direction)
	projectile.set("source", self)
	projectile.set("damage", damage)
	projectile.set("speed", weapon_definition.projectile_speed)
	get_tree().current_scene.add_child(projectile)


func _drop_assigned_weapon() -> void:
	if weapon_runtime == null or weapon_definition == null:
		return
	if weapon_definition.weapon_category == WeaponDefinition.WeaponCategory.MELEE:
		return

	var pickup := WEAPON_PICKUP_SCENE.instantiate() as WeaponPickup
	pickup.weapon_definition = weapon_definition
	pickup.pickup_magazine_ammunition = weapon_runtime.magazine_ammunition
	pickup.pickup_reserve_ammunition = weapon_runtime.reserve_ammunition
	get_tree().current_scene.add_child(pickup)
	pickup.global_position = global_position


func _play_hit_flash() -> void:
	if hit_flash_tween != null and hit_flash_tween.is_valid():
		hit_flash_tween.kill()

	sprite.modulate = Color(2.0, 0.65, 0.55, original_sprite_modulate.a)
	hit_flash_tween = create_tween()
	hit_flash_tween.tween_property(sprite, "modulate", original_sprite_modulate, 0.1)


func _spawn_combat_effect(effect_type: int, color: Color) -> void:
	var effect := COMBAT_EFFECT_SCENE.instantiate()
	effect.set("effect_type", effect_type)
	effect.set("effect_color", color)
	get_tree().current_scene.add_child(effect)
	effect.global_position = global_position
