extends CharacterBody2D
class_name MeleeTarget

var health: int = 50
var hit_count: int = 0
var last_damage_msec: int = -1000


func _ready() -> void:
	collision_layer = 2
	collision_mask = 0
	add_to_group("enemies")


func take_damage(amount: int) -> void:
	var now_msec := Time.get_ticks_msec()
	if now_msec - last_damage_msec < 100:
		return
	last_damage_msec = now_msec
	health = maxi(health - maxi(amount, 0), 0)
	hit_count += 1
