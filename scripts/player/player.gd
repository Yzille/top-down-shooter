extends CharacterBody2D

const COMBAT_EFFECT_SCENE: PackedScene = preload("res://scenes/effects/combat_effect.tscn")
const COMBAT_EFFECT_SCRIPT = preload("res://scripts/effects/combat_effect.gd")

signal health_changed(current_health: int, maximum_health: int)
signal died

@export var move_speed: float = 220.0
@export var maximum_health: int = 100
@export var invulnerability_time: float = 0.8

var health: int
var can_take_damage: bool = true
var original_sprite_modulate: Color
var damage_flash_tween: Tween

@onready var sprite: Sprite2D = $Sprite
@onready var weapon_runtime: WeaponRuntime = $WeaponRuntime


func _ready() -> void:
	health = maximum_health
	original_sprite_modulate = sprite.modulate
	weapon_runtime.weapon_fired.connect(_on_weapon_fired)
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

	if Input.is_action_just_pressed("reload"):
		weapon_runtime.request_reload()

	if Input.is_action_pressed("shoot"):
		weapon_runtime.request_fire()


func _on_weapon_fired(projectile_scene: PackedScene, damage: int) -> void:
	var projectile := projectile_scene.instantiate() as CharacterBody2D
	if projectile == null:
		push_error("Weapon projectile scene must have a CharacterBody2D root.")
		return

	projectile.global_position = global_position + Vector2.RIGHT.rotated(rotation) * 32.0
	projectile.rotation = rotation
	projectile.set("direction", Vector2.RIGHT.rotated(rotation))
	projectile.set("source", self)
	projectile.set("damage", damage)
	get_tree().current_scene.add_child(projectile)


func take_damage(amount: int) -> void:
	if not can_take_damage or health <= 0:
		return

	health = max(health - amount, 0)
	health_changed.emit(health, maximum_health)
	_play_damage_feedback()

	if health == 0:
		weapon_runtime.cancel_reload()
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

