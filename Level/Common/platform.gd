class_name Platform
extends AnimatableBody2D
## Solid platform drawn from a tiled texture. Optional one-way collision and a looping motion path.

var size := Vector2(64, 16)
var tex: Texture2D
var draw_caps := true
var _path: PackedVector2Array = []
var _speed := 40.0
var _index := 0
var _origin := Vector2.ZERO


func setup(rect: Rect2, tex_path: String, one_way: bool) -> void:
	z_index = 2
	size = rect.size
	position = rect.position + rect.size * 0.5
	tex = SpriteKit.texture(tex_path) if tex_path != "" else null
	draw_caps = not tex_path.ends_with("dream_platform.png")
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var cs := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = size
	cs.shape = shape
	cs.one_way_collision = one_way
	add_child(cs)


## Moves the platform through local points (relative to its start), at speed px/s.
func set_path(points: PackedVector2Array, speed: float) -> void:
	_path = points
	_speed = speed
	_origin = position


func _physics_process(delta: float) -> void:
	if _path.is_empty():
		return
	var target := _origin + _path[_index]
	var to := target - position
	var step := _speed * delta
	if to.length() <= step:
		position = target
		_index = (_index + 1) % _path.size()
	else:
		position += to.normalized() * step


func _draw() -> void:
	if tex == null:
		return
	var r := Rect2(-size * 0.5, size)
	draw_texture_rect(tex, r, true)
	if not draw_caps:
		return
	# Crisp 1px ink end-caps & top highlight so floating platforms never look sliced mid-tile
	draw_rect(Rect2(r.position.x, r.position.y, 1.0, r.size.y), Color("#120b14"))
	draw_rect(Rect2(r.end.x - 1.0, r.position.y, 1.0, r.size.y), Color("#120b14"))
	draw_rect(Rect2(r.position.x + 1.0, r.position.y + 1.0, 1.0, r.size.y - 2.0), Color(1.0, 0.96, 0.85, 0.28))
	draw_rect(Rect2(r.end.x - 2.0, r.position.y + 1.0, 1.0, r.size.y - 2.0), Color(0.05, 0.02, 0.06, 0.45))
