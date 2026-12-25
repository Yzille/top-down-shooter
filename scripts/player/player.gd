extends CharacterBody2D

signal health_changed(current_health: int, maximum_health: int)
signal died

@export var move_speed: float = 220.0
@export var maximum_health: int = 100
@export var invulnerability_time: float = 0.8
@export var projectile_scene: PackedScene

var health: int
var can_take_damage: bool = true
var fire_cooldown: float = 0.0


func _ready() -> void:
	health = maximum_health
	health_changed.emit(health, maximum_health)


func _physics_process(delta: float) -> void:
	fire_cooldown = maxf(fire_cooldown - delta, 0.0)

	var input_direction := Input.get_vector(
		"move_left",
		"move_right",
		"move_up",
		"move_down"
	)
	velocity = input_direction * move_speed
	move_and_slide()

	look_at(get_global_mouse_position())

	if Input.is_action_pressed("shoot"):
		_shoot()


func _shoot() -> void:
	if fire_cooldown > 0.0 or projectile_scene == null:
		return

	fire_cooldown = 0.12
	var projectile: CharacterBody2D = projectile_scene.instantiate()
	projectile.global_position = global_position + Vector2.RIGHT.rotated(rotation) * 32.0
	projectile.rotation = rotation
	projectile.set("direction", Vector2.RIGHT.rotated(rotation))
	projectile.set("source", self)
	get_tree().current_scene.add_child(projectile)


func take_damage(amount: int) -> void:
	if not can_take_damage or health <= 0:
		return

	health = max(health - amount, 0)
	health_changed.emit(health, maximum_health)

	if health == 0:
		died.emit()
		set_physics_process(false)
		return

	can_take_damage = false
	var timer := get_tree().create_timer(invulnerability_time)
	timer.timeout.connect(func() -> void: can_take_damage = true)

