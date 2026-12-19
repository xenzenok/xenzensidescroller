class_name BouncePad
extends Area2D
## Themed spring / updraft pad that launches the hero into upper routes or across huge chasms.
## Themes: "velvet" (Red), "ember" (Orange), "wind" (Yellow), "shroom" (Green), "prism" (Violet).

var launch_vy := -660.0
var theme_name := "velvet"
var _squash := 0.0
var _t := 0.0
var _cd := 0.0
var _col_main := Color("#d93a2a")
var _col_hi := Color("#ffe070")


func setup(pos: Vector2, theme_id := "velvet", power := -660.0) -> void:
	z_index = 3
	position = pos
	theme_name = theme_id
	launch_vy = power
	match theme_id:
		"velvet":
			_col_main = Color("#c81e1e")
			_col_hi = Color("#ffe070")
		"ember":
			_col_main = Color("#e85812")
			_col_hi = Color("#fff09a")
		"wind":
			_col_main = Color("#d8a424")
			_col_hi = Color("#ffffd8")
		"shroom":
			_col_main = Color("#d4322a")
			_col_hi = Color("#fff4dc")
		"prism":
			_col_main = Color("#9a3ad0")
			_col_hi = Color("#8ae8ff")


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	var cs := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(30.0, 14.0)
	cs.shape = rect
	cs.position = Vector2(0.0, -7.0)
	add_child(cs)
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	_t += delta
	_cd = maxf(_cd - delta, 0.0)
	if _squash > 0.0:
		_squash = maxf(_squash - delta * 4.5, 0.0)
	queue_redraw()


func _on_body_entered(body: Node2D) -> void:
	if _cd > 0.0 or not body.is_in_group("player"):
		return
	_cd = 0.22
	_squash = 1.0
	body.velocity.y = launch_vy
	Sfx.play_jitter("jump", -1.0, 1.38)
	Fx.burst(get_parent(), global_position + Vector2(0.0, -10.0), _col_hi, 14, 130.0, 0.42, 65.0, Vector2(0, 160))


func _draw() -> void:
	var stretch := sin(_squash * PI) * 5.0
	var bob := sin(_t * 4.0) * 0.8
	# Base anchor
	draw_rect(Rect2(-12.0, -4.0, 24.0, 4.0), Color("#120b14"))
	draw_rect(Rect2(-10.0, -3.0, 20.0, 2.0), Color("#4e2e0c"))
	# Spring coil / stem
	var top_y := -11.0 - stretch + bob
	draw_rect(Rect2(-5.0, top_y + 4.0, 10.0, -top_y - 6.0), Color("#120b14"))
	draw_rect(Rect2(-3.0, top_y + 4.0, 6.0, -top_y - 6.0), Color("#dca23a") if theme_name != "shroom" else Color("#efe4c4"))
	# Cap / bouncy dome
	draw_rect(Rect2(-15.0, top_y - 2.0, 30.0, 8.0), Color("#120b14"))
	draw_rect(Rect2(-14.0, top_y - 1.0, 28.0, 6.0), _col_main)
	draw_rect(Rect2(-12.0, top_y - 1.0, 24.0, 2.0), _col_hi)
	# Toadstool spots or chevron accent
	if theme_name == "shroom":
		draw_rect(Rect2(-9.0, top_y + 1.0, 4.0, 3.0), _col_hi)
		draw_rect(Rect2(-1.0, top_y + 1.0, 4.0, 3.0), _col_hi)
		draw_rect(Rect2(6.0, top_y + 1.0, 4.0, 3.0), _col_hi)
	else:
		# Upward pixel chevron hint so players instantly read it as a bounce pad
		var cy := top_y - 6.0 - sin(_t * 6.0) * 1.6
		draw_line(Vector2(-4.0, cy + 3.0), Vector2(0.0, cy), _col_hi, 1.5)
		draw_line(Vector2(0.0, cy), Vector2(4.0, cy + 3.0), _col_hi, 1.5)
