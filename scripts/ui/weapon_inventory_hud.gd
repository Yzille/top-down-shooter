extends PanelContainer
class_name WeaponInventoryHUD

@onready var primary_button: Button = $VBoxContainer/WeaponButtons/PrimaryButton
@onready var secondary_button: Button = $VBoxContainer/WeaponButtons/SecondaryButton
@onready var melee_button: Button = $VBoxContainer/WeaponButtons/MeleeButton
@onready var interaction_button: Button = $VBoxContainer/InteractionButton

var inventory: WeaponInventory
var player: CharacterBody2D


func _ready() -> void:
	primary_button.pressed.connect(func() -> void: _equip_slot(WeaponInventory.PRIMARY_SLOT))
	secondary_button.pressed.connect(func() -> void: _equip_slot(WeaponInventory.SECONDARY_SLOT))
	melee_button.pressed.connect(func() -> void: _equip_slot(WeaponInventory.MELEE_SLOT))
	interaction_button.pressed.connect(_collect_nearest_pickup)
	interaction_button.visible = false
	_update_buttons()


func bind_inventory_and_player(bound_inventory: WeaponInventory, bound_player: CharacterBody2D) -> void:
	if inventory != null:
		if inventory.inventory_changed.is_connected(_on_inventory_changed):
			inventory.inventory_changed.disconnect(_on_inventory_changed)
		if inventory.weapon_changed.is_connected(_on_weapon_changed):
			inventory.weapon_changed.disconnect(_on_weapon_changed)

	inventory = bound_inventory
	player = bound_player
	if inventory != null:
		inventory.inventory_changed.connect(_on_inventory_changed)
		inventory.weapon_changed.connect(_on_weapon_changed)
	_update_buttons()


func set_nearby_pickup(pickup: WeaponPickup) -> void:
	if pickup == null:
		interaction_button.visible = false
		return

	interaction_button.visible = true
	if pickup.weapon_definition != null:
		interaction_button.text = "PICK UP " + pickup.weapon_definition.weapon_name
	else:
		interaction_button.text = "PICK UP WEAPON"


func _equip_slot(slot: int) -> void:
	if inventory != null:
		inventory.equip_slot(slot)


func _collect_nearest_pickup() -> void:
	if player != null and player.has_method("collect_nearest_pickup"):
		player.collect_nearest_pickup()


func _on_inventory_changed() -> void:
	_update_buttons()


func _on_weapon_changed(_runtime: WeaponRuntime) -> void:
	_update_buttons()


func _update_buttons() -> void:
	_update_slot_button(primary_button, WeaponInventory.PRIMARY_SLOT)
	_update_slot_button(secondary_button, WeaponInventory.SECONDARY_SLOT)
	_update_slot_button(melee_button, WeaponInventory.MELEE_SLOT)


func _update_slot_button(button: Button, slot: int) -> void:
	if inventory == null:
		button.text = "EMPTY"
		button.icon = null
		button.modulate = Color.WHITE
		return

	var runtime := inventory.get_weapon(slot)
	if runtime == null or runtime.definition == null:
		button.text = "EMPTY"
		button.icon = null
		button.modulate = Color.WHITE
		return

	button.text = runtime.definition.weapon_name
	button.icon = runtime.definition.weapon_icon
	button.modulate = (
		Color(1.35, 1.35, 1.35, 1.0)
		if slot == inventory.active_slot
		else Color.WHITE
	)
