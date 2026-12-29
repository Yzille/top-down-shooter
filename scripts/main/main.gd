extends Node2D

const SPAWN_RADIUS: float = 320.0

@export var enemy_scene: PackedScene

@onready var player: CharacterBody2D = $Player
@onready var wave_label: Label = $CanvasLayer/HUD/WaveLabel
@onready var health_label: Label = $CanvasLayer/HUD/HealthLabel
@onready var status_label: Label = $CanvasLayer/StatusLabel
@onready var weapon_runtime: WeaponRuntime = $Player/WeaponRuntime
@onready var ammo_hud: AmmoHUD = $CanvasLayer/AmmoHUD

var wave: int = 1
var enemies_remaining: int = 0
var wave_active: bool = false
var wave_break_timer: float = 0.0


func _ready() -> void:
	player.health_changed.connect(_on_player_health_changed)
	player.died.connect(_on_player_died)
	ammo_hud.bind_weapon_runtime(weapon_runtime)
	status_label.text = "WAVE %d" % wave
	status_label.visible = true
	_start_wave_break(1.5)


func _process(delta: float) -> void:
	if wave_break_timer > 0.0:
		wave_break_timer -= delta
		if wave_break_timer <= 0.0:
			_start_wave()

	if wave_active:
		if enemies_remaining <= 0:
			wave_active = false
			wave += 1
			status_label.text = "WAVE %d" % wave
			status_label.visible = true
			_start_wave_break(2.0)
	else:
		status_label.visible = wave_break_timer > 0.0


func _start_wave_break(duration: float) -> void:
	wave_break_timer = duration
	status_label.visible = true


func _start_wave() -> void:
	if enemy_scene == null:
		status_label.text = "Enemy scene missing"
		return

	status_label.visible = false
	wave_active = true
	enemies_remaining = 3 + wave * 2
	wave_label.text = "WAVE %d" % wave

	for index in enemies_remaining:
		var enemy: CharacterBody2D = enemy_scene.instantiate()
		var angle := (TAU * index) / enemies_remaining
		enemy.global_position = player.global_position + Vector2(cos(angle), sin(angle)) * SPAWN_RADIUS
		enemy.set("player", player)
		enemy.died.connect(_on_enemy_died)
		add_child(enemy)


func _on_enemy_died() -> void:
	enemies_remaining -= 1
	if enemies_remaining < 0:
		enemies_remaining = 0


func _on_player_health_changed(current_health: int, maximum_health: int) -> void:
	health_label.text = "HEALTH %d / %d" % [current_health, maximum_health]


func _on_player_died() -> void:
	wave_active = false
	status_label.text = "CELL DESTROYED\nPress R to restart"
	status_label.visible = true
	set_process(false)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_tree().quit()
	elif event is InputEventKey and event.pressed and event.keycode == KEY_R:
		if player.health <= 0:
			get_tree().reload_current_scene()
