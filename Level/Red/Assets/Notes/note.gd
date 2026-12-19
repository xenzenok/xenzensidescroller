class_name Note
extends Area2D
## Falling music note. Red notes are collected; blue notes hurt the hero and can be shot down.

var kind := "red"
var fall_speed := 110.0
var _t := 0.0
var _x0 := 0.0
var _y0 := 0.0
var _taken := false
var _spr: AnimatedSprite2D
var _level: LevelBase


static func make(kind_name: String, pos: Vector2, speed_px: float) -> Note:
	var n := Note.new()
	n.kind = kind_name
	n.position = pos
	n._x0 = pos.x
	n._y0 = pos.y
	n.fall_speed = speed_px
	return n


func _ready() -> void:
	_level = get_tree().get_first_node_in_group("level") as LevelBase
	collision_layer = 4 if kind == "blue" else 8
	collision_mask = 2
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	frames.add_animation("idle")
	frames.set_animation_speed("idle", 6.0)
	frames.set_animation_loop("idle", true)
	var names := ["rednote", "rednote1"] if kind == "red" else ["bluenote1", "bluenote2"]
	for n in names:
		frames.add_frame("idle", load("res://Level/Red/Assets/%s.png" % n))
	_spr = AnimatedSprite2D.new()
	_spr.sprite_frames = frames
	_spr.scale = Vector2(0.62, 0.62)
	_spr.play("idle")
	add_child(_spr)
	var cs := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 13.0
	cs.shape = circle
	add_child(cs)
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	_t += delta
	if fall_speed <= 0.0:
		position.y = _y0 + sin(_t * 3.2) * 3.0
	else:
		position.y += fall_speed * delta
		position.x = _x0 + sin(_t * 2.1) * 26.0
	if _level != null and position.y > _level.world_size.y + 80.0:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if _taken or not body.is_in_group("player") or _level == null:
		return
	_taken = true
	if kind == "red":
		Sfx.play_jitter("note_spawn", -4.0, 1.4, 0.05)
		Fx.burst(_level, global_position, Color("#ff4a3a"), 12, 80.0, 0.4, 180.0, Vector2(0, 120))
		_level.collect("red", global_position)
	else:
		Sfx.play_jitter("pop", -4.0, 0.7, 0.05)
		Fx.burst(_level, global_position, Color("#8ad8ff"), 12, 90.0, 0.4, 180.0, Vector2(0, 120))
		_level.hurt(global_position.x, 1.0)
	queue_free()


## Blue notes can be shot down before they reach the hero.
func on_bullet_hit(_damage: int, pos: Vector2, _dir: Vector2) -> void:
	if kind == "blue" and not _taken:
		_taken = true
		Fx.burst(_level, pos, Color("#8ad8ff"), 10, 80.0, 0.35, 180.0, Vector2(0, 80))
		queue_free()
