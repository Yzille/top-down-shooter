extends Area2D

@export var speed: float = 600.0
@export var damage: int = 25
@export var lifetime: float = 2.5

var direction: Vector2 = Vector2.RIGHT
var source: Node


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	var timer := get_tree().create_timer(lifetime)
	timer.timeout.connect(queue_free)


func _physics_process(delta: float) -> void:
	position += direction * speed * delta


func _on_body_entered(body: Node) -> void:
	if body == source:
		return

	if body.has_method("take_damage"):
		body.take_damage(damage)
	queue_free()
