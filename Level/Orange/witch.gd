class_name Witch
extends Area2D
## Animated witch on a broom. Hovers around a home point, casts and shoots fireballs at the hero,
## takes three hits from player shots, then tumbles into sparks and drops an orb.

const SHEET := "res://Level/Orange/Assets/witch.png"
const FIREBALL := "res://Level/Orange/Assets/fireball.png"

var home := Vector2.ZERO
var hp := 3
var fire_interval := 2.4
var fireball_speed := 190.0
var phase := 0.0
var range_x := 520.0
var _spr: AnimatedSprite2D
var _trail: CPUParticles2D
var _glow: PointLight2D
var _recoil := Vector2.ZERO
var _t := 0.0
var _cd := 1.2
var _state := "fly"
var _cast_fired := false
var _level: LevelBase


func _ready() -> void:
	z_index = 4
	collision_layer = 4
	collision_mask = 2
	_spr = AnimatedSprite2D.new()
	SpriteKit.apply(_spr, SHEET, "fly")
	add_child(_spr)

	_trail = CPUParticles2D.new()
	_trail.texture = load(Fx.PIXEL)
	_trail.amount = 14
	_trail.lifetime = 0.45
	_trail.local_coords = false
	_trail.position = Vector2(-22.0, 18.0)
	_trail.direction = Vector2(-1.0, 0.2)
	_trail.spread = 24.0
	_trail.initial_velocity_min = 16.0
	_trail.initial_velocity_max = 42.0
	_trail.gravity = Vector2(0, -18.0)
	_trail.color = Color("#ffd050")
	_trail.z_index = -1
	add_child(_trail)

	_glow = Fx.glow(self, Vector2(18.0, -2.0), Color("#ff8822"), 0.0, 2.4, 0.0)

	var cs := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 18.0
	cs.shape = circle
	add_child(cs)
	_spr.animation_finished.connect(_on_animation_finished)
	_spr.frame_changed.connect(_on_frame_changed)
	body_entered.connect(_on_body_entered)
	_level = get_tree().get_first_node_in_group("level") as LevelBase
	_cd = randf_range(0.6, fire_interval)


func _process(delta: float) -> void:
	if _state == "dead" or _level == null or _level.player == null:
		return
	_t += delta
	_recoil = _recoil.lerp(Vector2.ZERO, clampf(delta * 8.0, 0.0, 1.0))
	position = home + Vector2(sin(_t * 0.9 + phase) * 76.0, sin(_t * 1.7 + phase * 2.0) * 18.0) + _recoil
	var target := _level.player.global_position
	var to_player := target - global_position
	if _state == "fly":
		_spr.flip_h = to_player.x < 0.0
	var sgn := -1.0 if _spr.flip_h else 1.0
	_trail.position = Vector2(-22.0 * sgn, 18.0)
	_glow.position = Vector2(18.0 * sgn, -2.0)
	_glow.energy = lerpf(_glow.energy, 1.35 if _state == "cast" else 0.25, clampf(delta * 9.0, 0.0, 1.0))
	_cd -= delta
	if _state == "fly" and _cd <= 0.0 and absf(to_player.x) < range_x and to_player.y > -260.0:
		_cd = fire_interval
		_state = "cast"
		_cast_fired = false
		_spr.play("cast")
		Sfx.play_jitter("witch_cast", -6.0)


func _on_frame_changed() -> void:
	if _state == "cast" and not _cast_fired and _spr.frame >= 2:
		_cast_fired = true
		_launch()


func _launch() -> void:
	if _level == null or _level.player == null:
		return
	var dir := (_level.player.global_position + Vector2(0, -8) - global_position).normalized()
	var origin := global_position + dir * 20.0
	Projectile.spawn(get_parent(), origin, dir * fireball_speed, FIREBALL, "burn", Color("#ff8a2a"), 7.0)
	Sfx.play_jitter("fireball", -5.0)


func _on_animation_finished() -> void:
	if _state == "dead":
		queue_free()
	elif _state == "cast" or _state == "hit":
		_state = "fly"
		_spr.play("fly")


func on_bullet_hit(damage: int, pos: Vector2, dir: Vector2) -> void:
	if _state == "dead":
		return
	hp -= damage
	_recoil += dir.normalized() * 24.0
	Fx.impact(get_parent(), pos)
	if hp <= 0:
		_die()
	else:
		_state = "hit"
		_spr.play("hit")
		Sfx.play_jitter("impact", -3.0)


func _die() -> void:
	_state = "dead"
	set_deferred("monitoring", false)
	_spr.play("defeat")
	Sfx.play("witch_defeat", -2.0)
	Fx.puff(get_parent(), global_position + Vector2(0, -6))
	if _level != null:
		_level.add_pickup("orb", global_position + Vector2(0, -8))
	_level.shake(0.5)


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and _state != "dead" and _level != null:
		_level.hurt(global_position.x, 1.0)
