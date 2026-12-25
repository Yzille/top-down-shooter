extends CharacterBody2D

@export var speed: float = 600.0
@export var damage: int = 25
@export var lifetime: float = 2.5

var direction: Vector2 = Vector2.RIGHT
var source: Node


func _ready() -> void:
	var timer := get_tree().create_timer(lifetime)
	timer.timeout.connect(queue_free)


func _physics_process(delta: float) -> void:
	var collision := move_and_collide(direction * speed * delta)
	if collision == null:
		return

	var body := collision.get_collider()
	if body == source:
		return

	if body.has_method("take_damage"):
		body.take_damage(damage)
	queue_free()
