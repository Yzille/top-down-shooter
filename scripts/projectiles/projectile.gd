extends CharacterBody2D

@export var speed: float = 600.0
@export var damage: int = 25
@export var lifetime: float = 2.5
@export var maximum_ricochets: int = 2

var direction: Vector2 = Vector2.RIGHT
var source: CollisionObject2D
var remaining_ricochets: int
var has_ricocheted: bool = false
var hit_targets: Dictionary[int, bool] = {}


func _ready() -> void:
	direction = direction.normalized()
	remaining_ricochets = maxi(maximum_ricochets, 0)
	if is_instance_valid(source):
		add_collision_exception_with(source)

	var timer := get_tree().create_timer(lifetime)
	timer.timeout.connect(queue_free)


func _physics_process(delta: float) -> void:
	var collision := move_and_collide(direction * speed * delta)
	if collision == null:
		return

	var collider := collision.get_collider()
	if collider is Node and collider.is_in_group("arena_walls"):
		_ricochet(collision)
		return

	if collider == source and not has_ricocheted:
		queue_free()
		return

	if collider is CollisionObject2D:
		var target_id := collider.get_instance_id()
		if not hit_targets.has(target_id):
			hit_targets[target_id] = true
			if collider.has_method("take_damage"):
				collider.take_damage(damage)

	queue_free()


func _ricochet(collision: KinematicCollision2D) -> void:
	if remaining_ricochets <= 0:
		queue_free()
		return

	remaining_ricochets -= 1
	direction = direction.bounce(collision.get_normal()).normalized()
	has_ricocheted = true

	if is_instance_valid(source):
		remove_collision_exception_with(source)
