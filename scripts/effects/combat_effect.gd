extends Node2D

enum EffectType {
	PROJECTILE_IMPACT,
	WALL_IMPACT,
	PLAYER_HIT,
	ENEMY_DEATH,
}

@export var effect_type: EffectType = EffectType.PROJECTILE_IMPACT
@export var effect_color: Color = Color.WHITE

var elapsed: float = 0.0
var duration: float = 0.22


func _ready() -> void:
	add_to_group("combat_effects")
	match effect_type:
		EffectType.WALL_IMPACT:
			duration = 0.36
		EffectType.PLAYER_HIT:
			duration = 0.3
		EffectType.ENEMY_DEATH:
			duration = 0.42


func _process(delta: float) -> void:
	elapsed += delta
	if elapsed >= duration:
		queue_free()
		return

	queue_redraw()


func _draw() -> void:
	var progress := clampf(elapsed / duration, 0.0, 1.0)
	var color := effect_color
	color.a = 1.0 - progress

	if effect_type == EffectType.ENEMY_DEATH:
		_draw_death_burst(progress, color)
		return
	if effect_type == EffectType.WALL_IMPACT:
		_draw_wall_impact(progress, color)
		return

	var radius := lerpf(5.0, 24.0, progress)
	var width := lerpf(3.0, 1.0, progress)
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 20, color, width, true)
	draw_circle(Vector2.ZERO, lerpf(3.0, 1.0, progress), color)


func _draw_wall_impact(progress: float, color: Color) -> void:
	var radius := lerpf(8.0, 38.0, progress)
	var inner_radius := lerpf(4.0, 16.0, progress)
	var width := lerpf(4.0, 1.5, progress)
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 24, color, width, true)
	draw_arc(Vector2.ZERO, inner_radius, 0.0, TAU, 16, color, width, true)

	for spark in 8:
		var direction := Vector2.RIGHT.rotated(TAU * spark / 8.0)
		var start := direction * lerpf(10.0, 24.0, progress)
		var end := direction * lerpf(19.0, 34.0, progress)
		draw_line(start, end, color, width, true)


func _draw_death_burst(progress: float, color: Color) -> void:
	var inner_radius := lerpf(5.0, 18.0, progress)
	var outer_radius := lerpf(12.0, 34.0, progress)
	for spoke in 8:
		var angle := TAU * spoke / 8.0
		var direction := Vector2.RIGHT.rotated(angle)
		draw_line(direction * inner_radius, direction * outer_radius, color, 2.0, true)
	draw_arc(Vector2.ZERO, inner_radius, 0.0, TAU, 20, color, 2.0, true)
