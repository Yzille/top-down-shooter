extends CharacterBody2D

signal died

@export var move_speed: float = 95.0
@export var maximum_health: int = 50
@export var contact_damage: int = 10
@export var contact_cooldown: float = 0.8

var player: Node2D
var health: int
var contact_timer: float = 0.0
var is_dead: bool = false


func _ready() -> void:
	health = maximum_health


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

	health = max(health - amount, 0)
	if health == 0:
		is_dead = true
		died.emit()
		queue_free()
		return

	modulate = Color(1.5, 0.7, 0.7)
	await get_tree().create_timer(0.08).timeout
	if is_instance_valid(self):
		modulate = Color.WHITE
