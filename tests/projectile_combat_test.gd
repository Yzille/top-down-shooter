extends Node2D

const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const ENEMY_SCENE: PackedScene = preload("res://scenes/enemies/enemy.tscn")
const PROJECTILE_SCENE: PackedScene = preload("res://scenes/projectiles/projectile.tscn")
const COMBAT_EFFECT_SCRIPT = preload("res://scripts/effects/combat_effect.gd")

var failures: int = 0
var checks_run: int = 0


func _ready() -> void:
	await _run_tests()


func _run_tests() -> void:
	var selected_case := "ricochet"
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--case="):
			selected_case = argument.trim_prefix("--case=")

	if selected_case in ["ricochet", "exhaustion", "owner_reflection"]:
		_create_wall("RightWall", 100.0)
	if selected_case in ["exhaustion", "repeated_wall_impacts"]:
		_create_wall("NearTestWall", 40.0, 200.0)
	if selected_case == "repeated_wall_impacts":
		_create_wall("FarTestWall", 100.0, 200.0)
	await get_tree().physics_frame

	match selected_case:
		"ricochet":
			await _test_wall_ricochet()
		"repeated_wall_impacts":
			await _test_repeated_wall_impacts()
		"exhaustion":
			await _test_ricochet_exhaustion()
		"enemy_damage":
			await _test_enemy_damage_once()
		"owner_immunity":
			await _test_owner_immunity_before_ricochet()
		"owner_reflection":
			await _test_owner_damage_after_ricochet()
		_:
			push_error("Unknown projectile test case: " + selected_case)
			failures += 1

	print("Projectile combat tests: ", checks_run - failures, "/", checks_run, " passed")
	get_tree().quit(1 if failures > 0 else 0)


func _test_wall_ricochet() -> void:
	var projectile := _create_projectile(Vector2(70.0, 150.0), Vector2.RIGHT, null, 2)
	await _physics_frames(1)

	var bounced := int(projectile.get("remaining_ricochets")) == 1
	bounced = bounced and bool(projectile.get("has_ricocheted"))
	bounced = bounced and (projectile.get("direction") as Vector2).is_equal_approx(Vector2.LEFT)
	bounced = bounced and is_equal_approx(float(projectile.get("speed")), 1200.0)
	_check("Projectile reflects from a wall and consumes one ricochet", bounced)
	var effects := _effects_of_type(COMBAT_EFFECT_SCRIPT.EffectType.WALL_IMPACT)
	_check("Wall collision creates a wall impact effect", effects.size() == 1)
	var effect_at_contact := false
	if effects.size() == 1:
		effect_at_contact = (effects[0] as Node2D).global_position.is_equal_approx(Vector2(92.0, 150.0))
		effect_at_contact = effect_at_contact and (effects[0] as Node2D).z_index == 20
		effect_at_contact = effect_at_contact and is_equal_approx(float(effects[0].get("duration")), 0.36)
	_check("Wall effect is placed at the contact point and drawn prominently", effect_at_contact)
	if effects.size() == 1:
		effects[0].call("_process", 0.36)
		_check("Wall impact effect queues itself for cleanup", effects[0].is_queued_for_deletion())
	_check("Impact effect does not alter projectile speed or remaining bounces", bounced)
	projectile.queue_free()
	await get_tree().process_frame


func _test_repeated_wall_impacts() -> void:
	var projectile := _create_projectile(Vector2(70.0, 200.0), Vector2.RIGHT, null, 2)
	await _physics_frames(3)

	var effects := _effects_of_type(COMBAT_EFFECT_SCRIPT.EffectType.WALL_IMPACT)
	var separate_impacts := effects.size() == 2
	if separate_impacts:
		separate_impacts = effects[0].get_instance_id() != effects[1].get_instance_id()
	_check("Repeated wall collisions create separate impact effects", separate_impacts)
	_check(
		"Each repeated impact spends one bounce without changing speed",
		int(projectile.get("remaining_ricochets")) == 0
			and is_equal_approx(float(projectile.get("speed")), 1200.0)
	)
	projectile.queue_free()


func _test_ricochet_exhaustion() -> void:
	var projectile := _create_projectile(Vector2(70.0, 200.0), Vector2.RIGHT, null, 1)
	await _physics_frames(2)
	var bounced_once := int(projectile.get("remaining_ricochets")) == 0
	bounced_once = bounced_once and bool(projectile.get("has_ricocheted"))
	projectile.position = Vector2(60.0, 200.0)
	projectile.set("direction", Vector2.LEFT)
	await _physics_frames(2)
	await get_tree().process_frame

	_check(
		"Projectile disappears on its next wall collision after exhausting ricochets",
		bounced_once and not is_instance_valid(projectile)
	)


func _test_enemy_damage_once() -> void:
	var shooter := _create_player(Vector2(-200.0, 0.0))
	var enemy := _create_enemy(Vector2(40.0, 0.0))
	await get_tree().physics_frame

	var projectile := _create_projectile(Vector2.ZERO, Vector2.RIGHT, shooter, 0)
	await _physics_frames(4)
	await get_tree().process_frame

	_check(
		"Projectile damages an enemy once and is consumed",
		int(enemy.get("health")) == 25 and not is_instance_valid(projectile)
	)
	_check(
		"Enemy collision creates a projectile impact effect",
		_has_effect_type(COMBAT_EFFECT_SCRIPT.EffectType.PROJECTILE_IMPACT)
	)
	shooter.queue_free()
	enemy.queue_free()
	await get_tree().process_frame


func _test_owner_immunity_before_ricochet() -> void:
	var shooter := _create_player(Vector2.ZERO)
	await get_tree().physics_frame

	var projectile := _create_projectile(Vector2(40.0, 0.0), Vector2.LEFT, shooter, 2)
	await _physics_frames(1)

	_check(
		"Projectile does not damage its shooter before ricocheting",
		int(shooter.get("health")) == 100
	)
	if is_instance_valid(projectile):
		projectile.queue_free()
	shooter.queue_free()
	await get_tree().process_frame


func _test_owner_damage_after_ricochet() -> void:
	var shooter := _create_player(Vector2(40.0, 0.0))
	await get_tree().physics_frame

	var projectile := _create_projectile(Vector2(70.0, 0.0), Vector2.RIGHT, shooter, 1)
	await _physics_frames(5)
	await get_tree().process_frame

	_check(
		"Reflected projectile can damage its original shooter",
		int(shooter.get("health")) == 75 and not is_instance_valid(projectile)
	)
	_check(
		"Player collision creates player damage feedback",
		_has_effect_type(COMBAT_EFFECT_SCRIPT.EffectType.PLAYER_HIT)
	)
	shooter.queue_free()
	await get_tree().process_frame


func _create_wall(wall_name: String, x_position: float, y_position: float = 0.0) -> void:
	var wall := StaticBody2D.new()
	wall.name = wall_name
	wall.position = Vector2(x_position, y_position)
	wall.collision_layer = 8
	wall.add_to_group("arena_walls")

	var shape_node := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(16.0, 40.0 if wall_name == "NearTestWall" else 500.0)
	shape_node.shape = shape
	wall.add_child(shape_node)
	add_child(wall)


func _create_player(at_position: Vector2) -> CharacterBody2D:
	var player := PLAYER_SCENE.instantiate() as CharacterBody2D
	player.position = at_position
	add_child(player)
	return player


func _create_enemy(at_position: Vector2) -> CharacterBody2D:
	var enemy := ENEMY_SCENE.instantiate() as CharacterBody2D
	enemy.position = at_position
	add_child(enemy)
	return enemy


func _create_projectile(
	at_position: Vector2,
	projectile_direction: Vector2,
	shooter: CollisionObject2D,
	ricochet_count: int
) -> CharacterBody2D:
	var projectile := PROJECTILE_SCENE.instantiate() as CharacterBody2D
	projectile.position = at_position
	projectile.set("direction", projectile_direction)
	projectile.set("source", shooter)
	projectile.set("maximum_ricochets", ricochet_count)
	projectile.set("speed", 1200.0)
	add_child(projectile)
	return projectile


func _physics_frames(frame_count: int) -> void:
	for frame in frame_count:
		await get_tree().physics_frame


func _effects_of_type(effect_type: int) -> Array[Node]:
	var matching_effects: Array[Node] = []
	for effect in get_tree().get_nodes_in_group("combat_effects"):
		if int(effect.get("effect_type")) == effect_type:
			matching_effects.append(effect)
	return matching_effects


func _has_effect_type(effect_type: int) -> bool:
	return not _effects_of_type(effect_type).is_empty()


func _check(description: String, passed: bool) -> void:
	checks_run += 1
	if passed:
		print("[PASS] ", description)
	else:
		failures += 1
		push_error("[FAIL] " + description)
