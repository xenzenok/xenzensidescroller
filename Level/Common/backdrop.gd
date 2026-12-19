class_name Backdrop
extends Node2D
## Seamless parallax backdrop.
## parallax = 1.0 moves 1:1 with the world; parallax = 0.4 scrolls at 40% speed (distant scenery);
## parallax = 0.0 is pinned to the screen. Uses horizontally seamless textures with no mirror crease.

@export var texture: Texture2D
@export var scale_factor := 0.5
@export var parallax := 0.42
@export var parallax_y := 1.0
@export var top_y := 0.0
@export var ref_y := 460.0
@export var fill_color := Color("#1a0a12")
@export var src_y0 := 0.0
@export var src_h := -1.0
@export var paint_fill := true


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	z_index = -20


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var cam := get_viewport().get_camera_2d()
	var center := cam.get_screen_center_position() if cam != null else Vector2.ZERO
	var zoom := cam.zoom if cam != null else Vector2.ONE
	var view := get_viewport_rect().size / zoom
	var origin := center - view * 0.5 - Vector2(64, 64)
	if paint_fill:
		draw_rect(Rect2(origin, view + Vector2(128, 128)), fill_color)
	if texture == null:
		return
	var W := float(texture.get_width())
	var H := float(texture.get_height())
	var sh := src_h if src_h > 0.0 else H - src_y0
	var tw := W * scale_factor
	var th := sh * scale_factor
	# World-space scroll offset: parallax=1 -> 0 (world-locked), parallax=0.4 -> moves 60% with camera (40% relative scroll)
	var offset_x := center.x * (1.0 - parallax)
	var draw_y := top_y + (center.y - ref_y) * (1.0 - parallax_y)
	var src := Rect2(0.0, src_y0, W, sh)
	var i_min := int(floor((center.x - view.x * 0.5 - offset_x) / tw)) - 1
	var i_max := int(ceil((center.x + view.x * 0.5 - offset_x) / tw)) + 1
	for i in range(i_min, i_max + 1):
		var x := offset_x + i * tw
		draw_texture_rect_region(texture, Rect2(x, draw_y, tw, th), src)
