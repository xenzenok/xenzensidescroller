class_name GroundLayer
extends Node2D
## World-locked ground renderer. Draws the level's sliced ground painting strictly over solid
## ground segments so pits visibly open into the chasm behind, with crisp shaded cliff/ledge caps.

var texture: Texture2D
var scale_factor := 0.5
var ground_y := 560.0
var top_overlap := 8.0
var segments: Array = []  # Array[Vector2] where x = start_x, y = end_x
var edge_color := Color("#160a0e")
var rim_color := Color("#ffe08a")
var world_left := -200.0
var world_right := 5000.0


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	z_index = -5


func _draw() -> void:
	if texture == null or segments.is_empty():
		return
	var W := float(texture.get_width())
	var H := float(texture.get_height())
	var tw := W * scale_factor
	var th := H * scale_factor
	var draw_y := ground_y - top_overlap

	for seg in segments:
		var x0: float = seg.x
		var x1: float = seg.y
		if x1 <= x0:
			continue
		# Tile texture in world-locked coordinates clipped cleanly to [x0, x1]
		var cur := x0
		while cur < x1 - 0.5:
			var u_world := fposmod(cur, tw)
			var remain_tile := tw - u_world
			var span := minf(remain_tile, x1 - cur)
			var src_x := u_world / scale_factor
			var src_w := span / scale_factor
			draw_texture_rect_region(
				texture,
				Rect2(cur, draw_y, span, th),
				Rect2(src_x, 0.0, src_w, H)
			)
			cur += span

		# Draw shaded ledge end-caps on pit borders so gaps read unmistakably as drop-offs
		if x0 > world_left:
			_draw_ledge_edge(x0, draw_y, th, true)
		if x1 < world_right:
			_draw_ledge_edge(x1, draw_y, th, false)


func _draw_ledge_edge(edge_x: float, top_y: float, height: float, is_left_edge: bool) -> void:
	var dir := 1.0 if is_left_edge else -1.0
	# Dark vertical cut & soft inner shadow along the broken cliff edge
	var x_outer := edge_x - (2.0 if is_left_edge else 0.0)
	draw_rect(Rect2(x_outer, top_y + 2.0, 2.0, height), Color("#0d070c"))
	for k in 5:
		var alpha := 0.42 * (1.0 - float(k) / 5.0)
		var sx := edge_x + (float(k) * 2.0 if is_left_edge else -(float(k) + 1.0) * 2.0)
		draw_rect(Rect2(sx, top_y + 4.0, 2.0, height - 4.0), Color(edge_color.r, edge_color.g, edge_color.b, alpha))
	# Crisp pixel-art corner lip & highlight so the jump-off / landing point pops clearly
	var lip_x := edge_x if is_left_edge else edge_x - 8.0
	draw_rect(Rect2(lip_x, top_y + 4.0, 8.0, 3.0), rim_color.lerp(Color.WHITE, 0.25))
	draw_rect(Rect2(lip_x, top_y + 7.0, 8.0, 2.0), Color("#120b14"))
	# Stepped rock/beam notches descending into the pit
	for step in 4:
		var ny := top_y + 12.0 + float(step) * 18.0
		var nw := 6.0 - float(step % 2) * 2.0
		var nx := edge_x - (nw if is_left_edge else 0.0)
		draw_rect(Rect2(nx + dir * 1.0, ny, nw, 10.0), Color(edge_color.r, edge_color.g, edge_color.b, 0.85))
