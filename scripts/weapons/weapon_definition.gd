extends Resource
class_name WeaponDefinition

@export var weapon_name: String = "Sidearm"
@export_range(0, 1000, 1) var damage: int = 25
@export_range(0.01, 10.0, 0.01) var fire_interval: float = 0.25
@export_range(1, 999, 1) var magazine_capacity: int = 12
@export_range(0, 9999, 1) var starting_reserve_ammunition: int = 48
@export_range(0.01, 60.0, 0.01) var reload_duration: float = 1.5
@export var projectile_scene: PackedScene
