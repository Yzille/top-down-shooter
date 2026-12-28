extends CharacterBody2D

const COMBAT_EFFECT_SCENE: PackedScene = preload("res://scenes/effects/combat_effect.tscn")
const COMBAT_EFFECT_SCRIPT = preload("res://scripts/effects/combat_effect.gd")

signal died

@export var move_speed: float = 95.0
@export var maximum_health: int = 50
@export var contact_damage: int = 10
@export var contact_cooldown: float = 0.8

var player: Node2D
var health: int
var contact_timer: float = 0.0
var is_dead: bool = false
var original_sprite_modulate: Color
var hit_flash_tween: Tween

@onready var sprite: Sprite2D = $Sprite


func _ready() -> void:
	health = maximum_health
	original_sprite_modulate = sprite.modulate


func _physics_process(delta: float) -> void:
	contact_timer = maxf(contact_timer - delta, 0.0)

	if player == null or not is_instance_valid(player):
		velocity = Vector2.ZERO
		move_and_slide()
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
		died.emit()
		queue_free()
		return

	_play_hit_flash()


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
