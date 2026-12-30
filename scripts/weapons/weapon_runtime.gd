extends Node
class_name WeaponRuntime

signal weapon_fired(projectile_scene: PackedScene, damage: int)
signal ammo_changed(magazine_ammunition: int, reserve_ammunition: int)
signal reload_started
signal reload_completed
signal reload_cancelled

@export var definition: WeaponDefinition

var magazine_ammunition: int:
	get:
		return _magazine_ammunition

var reserve_ammunition: int:
	get:
		return _reserve_ammunition

var is_reloading: bool:
	get:
		return _is_reloading

var _magazine_ammunition: int = 0
var _reserve_ammunition: int = 0
var _fire_cooldown_remaining: float = 0.0
var _reload_time_remaining: float = 0.0
var _is_reloading: bool = false
var _configuration_valid: bool = false
var _ammunition_initialized: bool = false


func _ready() -> void:
	if not _validate_definition():
		set_process(false)
		return

	_configuration_valid = true
	if not _ammunition_initialized:
		_magazine_ammunition = definition.magazine_capacity
		_reserve_ammunition = definition.starting_reserve_ammunition
		ammo_changed.emit(_magazine_ammunition, _reserve_ammunition)


func _process(delta: float) -> void:
	if not _configuration_valid:
		return

	_fire_cooldown_remaining = maxf(_fire_cooldown_remaining - delta, 0.0)
	if not _is_reloading:
		return

	_reload_time_remaining -= delta
	if _reload_time_remaining <= 0.0:
		_complete_reload()


func request_fire() -> bool:
	if (
		not _configuration_valid
		or _is_reloading
		or _fire_cooldown_remaining > 0.0
		or (
			definition.weapon_category != WeaponDefinition.WeaponCategory.MELEE
			and _magazine_ammunition <= 0
		)
	):
		return false

	if definition.weapon_category != WeaponDefinition.WeaponCategory.MELEE:
		_magazine_ammunition -= 1
	_fire_cooldown_remaining = definition.fire_interval
	ammo_changed.emit(_magazine_ammunition, _reserve_ammunition)
	weapon_fired.emit(definition.projectile_scene, definition.damage)
	return true


func request_reload() -> bool:
	if (
		not _configuration_valid
		or _is_reloading
		or definition.weapon_category == WeaponDefinition.WeaponCategory.MELEE
		or definition.ammo_type == WeaponDefinition.AmmoType.NONE
		or _magazine_ammunition >= definition.magazine_capacity
		or _reserve_ammunition <= 0
	):
		return false

	_is_reloading = true
	_reload_time_remaining = definition.reload_duration
	reload_started.emit()
	return true


func cancel_reload() -> bool:
	if not _configuration_valid or not _is_reloading:
		return false

	_is_reloading = false
	_reload_time_remaining = 0.0
	reload_cancelled.emit()
	return true


func _complete_reload() -> void:
	if not _configuration_valid or not _is_reloading:
		return

	var missing_ammunition := definition.magazine_capacity - _magazine_ammunition
	var transferred_ammunition := mini(missing_ammunition, _reserve_ammunition)
	_magazine_ammunition += transferred_ammunition
	_reserve_ammunition -= transferred_ammunition
	_is_reloading = false
	_reload_time_remaining = 0.0
	ammo_changed.emit(_magazine_ammunition, _reserve_ammunition)
	reload_completed.emit()


func initialize_ammo(magazine_ammunition: int, reserve_ammunition: int) -> void:
	if definition == null:
		return

	var maximum_reserve := maxi(definition.maximum_reserve_ammunition, 0)
	_magazine_ammunition = clampi(magazine_ammunition, 0, definition.magazine_capacity)
	_reserve_ammunition = clampi(reserve_ammunition, 0, maximum_reserve)
	_ammunition_initialized = true
	_is_reloading = false
	_reload_time_remaining = 0.0
	_fire_cooldown_remaining = 0.0
	ammo_changed.emit(_magazine_ammunition, _reserve_ammunition)


func _validate_definition() -> bool:
	if definition == null:
		push_error("WeaponRuntime requires a WeaponDefinition resource.")
		return false
	if (
		definition.weapon_name.is_empty()
		or definition.damage < 0
		or definition.fire_interval <= 0.0
		or definition.magazine_capacity <= 0
		or definition.starting_reserve_ammunition < 0
		or definition.reload_duration <= 0.0
		or (
			definition.weapon_category != WeaponDefinition.WeaponCategory.MELEE
			and definition.projectile_scene == null
		)
	):
		push_error("WeaponRuntime has an invalid WeaponDefinition: " + definition.resource_path)
		return false
	return true
