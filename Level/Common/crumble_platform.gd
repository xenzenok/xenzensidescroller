class_name CrumblePlatform
extends StaticBody2D
## Fragile platform over chasms: trembles with dust when stepped on, drops away after 0.45s,
## and reforms with a subtle shimmer after 2.4s.

var size := Vector2(64, 16)
var tex: Texture2D
var draw_caps := true
var shake_time := 0.48
var respawn_time := 2.4

var _col: CollisionShape2D
var _sensor: Area2D
var _state := "idle"  # idle, shaking, gone
var _t := 0.0
var _shake_off := Vector2.ZERO
var _drop_y := 0.0
var _alpha := 1.0


func setup(rect: Rect2, tex_path: String, one_way := true) -> void:
	z_index = 2
	size = rect.size
	position = rect.position + rect.size * 0.5
	tex = SpriteKit.texture(tex_path) if tex_path != "" else null
	draw_caps = not tex_path.ends_with("dream_platform.png")
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	_col = CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = size
	_col.shape = shape
	_col.one_way_collision = one_way
	add_child(_col)

	_sensor = Area2D.new()
	_sensor.collision_layer = 0
	_sensor.collision_mask = 2
	var scs := CollisionShape2D.new()
	var srect := RectangleShape2D.new()
	srect.size = Vector2(size.x - 4.0, 10.0)
	scs.shape = srect
	scs.position = Vector2(0.0, -size.y * 0.5 - 4.0)
	_sensor.add_child(scs)
	_sensor.body_entered.connect(_on_step)
	add_child(_sensor)


func _on_step(body: Node2D) -> void:
	if _state != "idle" or not body.is_in_group("player"):
		return
	if body.velocity.y < -40.0:
		return
	_state = "shaking"
	_t = shake_time
	Fx.dust(get_parent(), global_position + Vector2(0.0, -size.y * 0.5))
	Sfx.play_jitter("land", -6.0, 1.35)


func _physics_process(delta: float) -> void:
	if _state == "shaking":
		_t -= delta
		_shake_off = Vector2(randf_range(-2.2, 2.2), randf_range(-1.0, 1.0))
		if _t <= 0.0:
			_state = "gone"
			_t = respawn_time
			_col.disabled = true
			_shake_off = Vector2.ZERO
			Fx.puff(get_parent(), global_position)
			Sfx.play_jitter("pop", -6.0, 0.75)
		queue_redraw()
	elif _state == "gone":
		_t -= delta
		_drop_y = minf(_drop_y + 260.0 * delta, 90.0)
		_alpha = maxf(_alpha - 3.0 * delta, 0.0)
		if _t <= 0.0:
			_state = "idle"
			_col.disabled = false
			_drop_y = 0.0
			_alpha = 1.0
			Fx.sparkle(get_parent(), global_position, Color("#fff3d6"))
		queue_redraw()


func _draw() -> void:
	if _alpha <= 0.01:
		return
	var r := Rect2(-size * 0.5 + _shake_off + Vector2(0.0, _drop_y), size)
	var mod := Color(1.0, 0.78, 0.72, _alpha) if _state == "shaking" else Color(0.92, 0.86, 0.82, _alpha)
	if tex != null:
		draw_texture_rect(tex, r, true, mod)
	else:
		draw_rect(r, Color("#6a5244") * mod)
	# Subtle crack zigzag across the middle so fragile ledges are readable at a glance
	var cy := r.position.y + r.size.y * 0.5
	var cx := r.position.x + r.size.x * 0.5
	draw_line(Vector2(cx - 8.0, r.position.y + 1.0), Vector2(cx - 2.0, cy), Color(0.07, 0.04, 0.08, 0.85 * _alpha), 1.5)
	draw_line(Vector2(cx - 2.0, cy), Vector2(cx + 5.0, r.end.y - 1.0), Color(0.07, 0.04, 0.08, 0.85 * _alpha), 1.5)
	if draw_caps:
		draw_rect(Rect2(r.position.x, r.position.y, 1.0, r.size.y), Color(0.07, 0.04, 0.08, _alpha))
		draw_rect(Rect2(r.end.x - 1.0, r.position.y, 1.0, r.size.y), Color(0.07, 0.04, 0.08, _alpha))
