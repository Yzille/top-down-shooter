extends Node
class_name WeaponInventory

signal inventory_changed
signal weapon_changed(weapon_runtime: WeaponRuntime)
signal weapon_runtime_added(weapon_runtime: WeaponRuntime)

const PRIMARY_SLOT: int = 0
const SECONDARY_SLOT: int = 1
const MELEE_SLOT: int = 2

var slots: Array[WeaponRuntime] = [null, null, null]
var active_slot: int = SECONDARY_SLOT
var active_weapon: WeaponRuntime:
	get:
		return get_active_weapon()


func initialize_starting_loadout(pistol_runtime: WeaponRuntime, knife_definition: WeaponDefinition) -> void:
	slots[PRIMARY_SLOT] = null
	slots[SECONDARY_SLOT] = pistol_runtime
	slots[MELEE_SLOT] = create_weapon_runtime(knife_definition, 1, 0)
	active_slot = SECONDARY_SLOT
	weapon_changed.emit(pistol_runtime)
	inventory_changed.emit()


func get_active_weapon() -> WeaponRuntime:
	if active_slot < 0 or active_slot >= slots.size():
		return null
	return slots[active_slot]


func get_weapon(slot: int) -> WeaponRuntime:
	if slot < 0 or slot >= slots.size():
		return null
	return slots[slot]


func equip_slot(slot: int) -> bool:
	if slot < 0 or slot >= slots.size():
		return false

	var selected_weapon := slots[slot]
	if selected_weapon == null or slot == active_slot:
		return false

	if active_weapon != null:
		active_weapon.cancel_reload()

	active_slot = slot
	weapon_changed.emit(selected_weapon)
	inventory_changed.emit()
	return true


func collect_weapon(
	definition: WeaponDefinition,
	pickup_magazine_ammunition: int,
	pickup_reserve_ammunition: int
) -> bool:
	if definition == null:
		push_error("WeaponInventory cannot collect a null weapon definition.")
		return false

	var slot := _category_to_slot(definition.weapon_category)
	if slot < 0:
		return false

	var old_weapon := slots[slot]
	var transfer_reserve := 0
	if (
		old_weapon != null
		and old_weapon.definition != null
		and old_weapon.definition.ammo_type == definition.ammo_type
		and old_weapon.definition.ammo_type != WeaponDefinition.AmmoType.NONE
	):
		var remaining_capacity := maxi(
			definition.maximum_reserve_ammunition - maxi(pickup_reserve_ammunition, 0),
			0
		)
		transfer_reserve = mini(old_weapon.reserve_ammunition, remaining_capacity)

	var new_weapon := create_weapon_runtime(
		definition,
		pickup_magazine_ammunition,
		pickup_reserve_ammunition + transfer_reserve
	)
	slots[slot] = new_weapon

	var was_active := active_slot == slot
	var was_empty := old_weapon == null
	if old_weapon != null:
		old_weapon.cancel_reload()
		old_weapon.queue_free()

	if was_active or was_empty:
		active_slot = slot
		weapon_changed.emit(new_weapon)

	inventory_changed.emit()
	return true


func create_weapon_runtime(
	definition: WeaponDefinition,
	magazine_ammunition: int,
	reserve_ammunition: int
) -> WeaponRuntime:
	var runtime := WeaponRuntime.new()
	runtime.definition = definition
	add_child(runtime)
	runtime.initialize_ammo(magazine_ammunition, reserve_ammunition)
	weapon_runtime_added.emit(runtime)
	return runtime


func _category_to_slot(category: WeaponDefinition.WeaponCategory) -> int:
	match category:
		WeaponDefinition.WeaponCategory.PRIMARY:
			return PRIMARY_SLOT
		WeaponDefinition.WeaponCategory.SECONDARY:
			return SECONDARY_SLOT
		WeaponDefinition.WeaponCategory.MELEE:
			return MELEE_SLOT
		_:
			return -1
