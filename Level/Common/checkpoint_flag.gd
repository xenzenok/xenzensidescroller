class_name CheckpointFlag
extends Node2D
## Visible pixel-art checkpoint post. Starts dim, flares warm gold with sparks when activated.

var active := false
var accent := Color("#ffe070")
var _t := 0.0
var _glow: PointLight2D


func setup(pos: Vector2, color: Color) -> void:
	z_index = 1
	position = pos
	accent = color


func _ready() -> void:
	_glow = Fx.glow(self, Vector2(0.0, -30.0), accent, 0.0, 3.2, 0.0)


func activate() -> void:
	if active:
		return
	active = true
	Sfx.play("light_on", -3.0)
	Fx.burst(get_parent(), global_position + Vector2(0.0, -30.0), accent, 16, 110.0, 0.55, 180.0, Vector2(0, 80))
	var tw := create_tween()
	tw.tween_property(_glow, "energy", 1.15, 0.4)


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _draw() -> void:
	# Pedestal + gilded pole
	draw_rect(Rect2(-6.0, -4.0, 12.0, 4.0), Color("#120b14"))
	draw_rect(Rect2(-5.0, -3.0, 10.0, 2.0), Color("#7a5422"))
	draw_rect(Rect2(-2.0, -38.0, 4.0, 35.0), Color("#120b14"))
	draw_rect(Rect2(-1.0, -37.0, 2.0, 33.0), Color("#dca23a") if active else Color("#5c5866"))
	# Banner pennant waving in the breeze
	var wave := sin(_t * 6.0) * (2.0 if active else 0.6)
	var col := accent if active else Color("#3a3742")
	var pts := PackedVector2Array([
		Vector2(1.0, -36.0),
		Vector2(16.0, -33.0 + wave),
		Vector2(12.0, -28.0 + wave * 0.7),
		Vector2(16.0, -23.0 + wave),
		Vector2(1.0, -22.0),
	])
	draw_colored_polygon(pts, col)
	# Finial gem on top
	draw_rect(Rect2(-3.0, -42.0, 6.0, 5.0), Color("#120b14"))
	draw_rect(Rect2(-2.0, -41.0, 4.0, 3.0), Color("#fff9d8") if active else Color("#6e6a7a"))
