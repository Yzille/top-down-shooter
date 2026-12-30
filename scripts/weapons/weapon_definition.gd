extends Resource
class_name WeaponDefinition

enum WeaponCategory {
	PRIMARY,
	SECONDARY,
	MELEE,
}

enum AmmoType {
	NONE,
	PISTOL,
	RIFLE,
}

enum FiringMode {
	SEMI_AUTOMATIC,
	AUTOMATIC,
	MELEE,
}

@export var weapon_name: String = "Sidearm"
@export var weapon_category: WeaponCategory = WeaponCategory.SECONDARY
@export var ammo_type: AmmoType = AmmoType.PISTOL
@export var firing_mode: FiringMode = FiringMode.SEMI_AUTOMATIC
@export var weapon_icon: Texture2D
@export_range(0, 1000, 1) var damage: int = 25
@export_range(0.01, 10.0, 0.01) var fire_interval: float = 0.25
@export_range(1, 999, 1) var magazine_capacity: int = 12
@export_range(0, 9999, 1) var starting_reserve_ammunition: int = 48
@export_range(0, 9999, 1) var maximum_reserve_ammunition: int = 48
@export_range(0.01, 60.0, 0.01) var reload_duration: float = 1.5
@export var projectile_scene: PackedScene
@export_range(100.0, 2000.0, 10.0) var projectile_speed: float = 600.0
@export_range(1.0, 500.0, 1.0) var weapon_range: float = 600.0
@export_range(1.0, 300.0, 1.0) var melee_range: float = 80.0
@export_range(1.0, 360.0, 1.0) var melee_arc_degrees: float = 90.0
