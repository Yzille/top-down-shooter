extends Area2D
class_name WeaponPickup

@export var weapon_definition: WeaponDefinition
@export var pickup_magazine_ammunition: int = 0
@export var pickup_reserve_ammunition: int = 0

@onready var sprite: Sprite2D = $Sprite
var is_collected: bool = false


func _ready() -> void:
	add_to_group("weapon_pickups")
	if weapon_definition == null:
		push_error("WeaponPickup requires a WeaponDefinition.")
		return

	pickup_magazine_ammunition = clampi(
		pickup_magazine_ammunition,
		0,
		weapon_definition.magazine_capacity
	)
	pickup_reserve_ammunition = clampi(
		pickup_reserve_ammunition,
		0,
		weapon_definition.maximum_reserve_ammunition
	)

	if weapon_definition.weapon_icon != null:
		sprite.texture = weapon_definition.weapon_icon


func collect(player: CharacterBody2D) -> bool:
	if is_collected or not is_instance_valid(player) or weapon_definition == null:
		return false
	if not player.has_method("collect_weapon_pickup"):
		return false
	if not player.collect_weapon_pickup(self):
		return false

	is_collected = true
	queue_free()
	return true


func mark_collected() -> void:
	is_collected = true
