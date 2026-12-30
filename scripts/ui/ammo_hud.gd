extends PanelContainer
class_name AmmoHUD

@onready var ammo_label: Label = $MarginContainer/VBoxContainer/AmmoLabel
@onready var reload_label: Label = $MarginContainer/VBoxContainer/ReloadLabel

var _weapon_runtime: WeaponRuntime


func bind_weapon_runtime(weapon_runtime: WeaponRuntime) -> void:
	if _weapon_runtime == weapon_runtime:
		_refresh_from_runtime()
		return

	if _weapon_runtime != null:
		if _weapon_runtime.ammo_changed.is_connected(_on_ammo_changed):
			_weapon_runtime.ammo_changed.disconnect(_on_ammo_changed)
		if _weapon_runtime.reload_started.is_connected(_on_reload_started):
			_weapon_runtime.reload_started.disconnect(_on_reload_started)
		if _weapon_runtime.reload_completed.is_connected(_on_reload_completed):
			_weapon_runtime.reload_completed.disconnect(_on_reload_completed)
		if _weapon_runtime.reload_cancelled.is_connected(_on_reload_cancelled):
			_weapon_runtime.reload_cancelled.disconnect(_on_reload_cancelled)

	_weapon_runtime = weapon_runtime
	_weapon_runtime.ammo_changed.connect(_on_ammo_changed)
	_weapon_runtime.reload_started.connect(_on_reload_started)
	_weapon_runtime.reload_completed.connect(_on_reload_completed)
	_weapon_runtime.reload_cancelled.connect(_on_reload_cancelled)
	_refresh_from_runtime()


func _refresh_from_runtime() -> void:
	_on_ammo_changed(
		_weapon_runtime.magazine_ammunition,
		_weapon_runtime.reserve_ammunition
	)
	reload_label.visible = _weapon_runtime.is_reloading
	if _weapon_runtime.definition != null:
		if _weapon_runtime.definition.weapon_category == WeaponDefinition.WeaponCategory.MELEE:
			ammo_label.text = "MELEE"
			reload_label.visible = false


func _on_ammo_changed(magazine_ammunition: int, reserve_ammunition: int) -> void:
	if (
		_weapon_runtime != null
		and _weapon_runtime.definition != null
		and _weapon_runtime.definition.weapon_category == WeaponDefinition.WeaponCategory.MELEE
	):
		ammo_label.text = "MELEE"
		return
	ammo_label.text = "%d / %d" % [magazine_ammunition, reserve_ammunition]


func _on_reload_started() -> void:
	reload_label.visible = true


func _on_reload_completed() -> void:
	reload_label.visible = false


func _on_reload_cancelled() -> void:
	reload_label.visible = false
