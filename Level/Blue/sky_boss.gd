class_name SkyBoss
extends Area2D
## Armoured sky fortress guarding the end of the flight. Fires three-bolt spreads, gets angrier
## below half health, and breaks apart when destroyed.

signal health_changed(hp: float, max_hp: float)
signal destroyed

var hp := 24.0
var max_hp := 24.0
var _t := 0.0
var _fire_cd := 2.0
var _volley_idx := 0
var _drone_cd := 5.5
var _dying := false
var _level: LevelBase
var _spr: AnimatedSprite2D


func _ready() -> void:
	collision_layer = 4
	collision_mask = 2
	_spr = AnimatedSprite2D.new()
	SpriteKit.apply(_spr, "res://Level/Blue/Assets/boss.png", "idle")
	add_child(_spr)
	var cs := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(96, 60)
	cs.shape = rect
	add_child(cs)
	body_entered.connect(_on_body_entered)
	_level = get_tree().get_first_node_in_group("level") as LevelBase
	_spr.animation_finished.connect(_on_animation_finished)


func _physics_process(delta: float) -> void:
	if _dying or _level == null or _level.player == null:
		return
	_t += delta
	var angry := hp < max_hp * 0.5
	position.y = 210.0 + sin(_t * (1.35 if angry else 0.9)) * (58.0 if angry else 38.0)
	_fire_cd -= delta
	if _fire_cd <= 0.0:
		_fire_cd = (1.15 if angry else 1.65) / float(Global.difficulty_params().density)
		_volley(angry)
	if angry:
		_drone_cd -= delta
		if _drone_cd <= 0.0:
			_drone_cd = 6.0 / float(Global.difficulty_params().density)
			get_parent().add_child(SkyEnemy.make("drone", global_position + Vector2(-46, randf_range(-44, 44))))


func _volley(angry: bool) -> void:
	_volley_idx += 1
	var to_player := (_level.player.global_position - global_position).normalized()
	var spread: Array
	if not angry:
		spread = [-0.22, 0.0, 0.22] if _volley_idx % 2 == 0 else [-0.12, 0.12]
	else:
		spread = [-0.36, -0.18, 0.0, 0.18, 0.36] if _volley_idx % 2 == 0 else [-0.24, -0.08, 0.08, 0.24]
	for a in spread:
		var d := to_player.rotated(a)
		Projectile.spawn(get_parent(), global_position + Vector2(-42, 0), d * (185.0 if angry else 168.0),
			"res://Level/Blue/Assets/enemy_bolt.png", "fly", Color("#c81e1e"), 5.0)
	Sfx.play_jitter("boss_shot", -4.0)


func on_bullet_hit(damage: int, pos: Vector2, _dir: Vector2) -> void:
	if _dying:
		return
	hp -= damage
	Fx.impact(get_parent(), pos)
	_spr.modulate = Color(1.6, 1.6, 1.6)
	get_tree().create_timer(0.06).timeout.connect(func() -> void:
		if is_instance_valid(_spr):
			_spr.modulate = Color.WHITE)
	health_changed.emit(hp, max_hp)
	if hp <= 0.0:
		_die()


func _die() -> void:
	_dying = true
	set_deferred("monitoring", false)
	_spr.play("destroyed")
	Sfx.play("explosion", -2.0)
	_level.shake(1.5)
	for i in 5:
		var off := Vector2(randf_range(-60.0, 60.0), randf_range(-40.0, 40.0))
		Fx.sheet_once(get_parent(), "res://Player/Sprites/fx_impact.png", "burst", global_position + off, 26)


func _on_animation_finished() -> void:
	if _spr.animation == "destroyed":
		destroyed.emit()
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and not _dying and _level != null:
		_level.hurt(global_position.x, 1.2)
