class_name LevelAtmosphere
extends Node2D
## Subtle camera-following environmental weather & ambient motes tailored to each realm.
## Modes: "opera", "embers", "storm", "spores", "wind", "bubbles", "dream", "rainbow".

var mode := "opera"
var _pts: Array = []
var _t := 0.0
var _flash := 0.0
var _flash_cd := 4.5


func setup(kind: String) -> void:
	mode = kind
	z_index = 14


func _ready() -> void:
	var n := 38 if mode != "storm" else 56
	for i in n:
		_pts.append({
			"x": randf() * 640.0,
			"y": randf() * 380.0,
			"s": randf_range(0.6, 1.6),
			"ph": randf() * TAU,
			"ci": i % 7,
		})


func _process(delta: float) -> void:
	_t += delta
	for p in _pts:
		match mode:
			"opera":
				p["y"] += 10.0 * p["s"] * delta
				p["x"] += sin(_t + p["ph"]) * 8.0 * delta
			"embers":
				p["y"] -= 26.0 * p["s"] * delta
				p["x"] += (18.0 + sin(_t * 2.5 + p["ph"]) * 12.0) * delta
			"storm":
				p["y"] += 260.0 * p["s"] * delta
				p["x"] -= 140.0 * p["s"] * delta
			"spores":
				p["y"] -= 9.0 * p["s"] * delta
				p["x"] += sin(_t * 1.6 + p["ph"]) * 14.0 * delta
			"wind":
				p["x"] -= 280.0 * p["s"] * delta
			"bubbles":
				p["y"] -= 24.0 * p["s"] * delta
				p["x"] += sin(_t * 2.4 + p["ph"]) * 10.0 * delta
			"dream", "rainbow":
				p["y"] -= 12.0 * p["s"] * delta
				p["x"] += sin(_t * 1.2 + p["ph"]) * 9.0 * delta
		p["x"] = fposmod(p["x"], 640.0)
		p["y"] = fposmod(p["y"], 380.0)

	if mode == "storm":
		_flash = maxf(_flash - delta * 2.8, 0.0)
		_flash_cd -= delta
		if _flash_cd <= 0.0:
			_flash_cd = randf_range(5.5, 9.5)
			_flash = 0.28
			Sfx.play("thunder", -10.0)
	queue_redraw()


func _draw() -> void:
	var cam := get_viewport().get_camera_2d()
	var center := cam.get_screen_center_position() if cam != null else Vector2(320, 200)
	var ox := center.x - 320.0
	var oy := center.y - 190.0

	if _flash > 0.01:
		draw_rect(Rect2(ox, oy, 640.0, 380.0), Color(1.0, 0.96, 0.78, _flash))

	for p in _pts:
		var pos := Vector2(ox + p["x"], oy + p["y"])
		var pulse := 0.45 + 0.45 * sin(_t * 3.0 + p["ph"])
		match mode:
			"opera":
				draw_rect(Rect2(pos, Vector2(2, 2)), Color(1.0, 0.86, 0.48, 0.45 * pulse))
			"embers":
				var c := Color("#ffb040") if p["s"] > 1.0 else Color("#ff5a1a")
				c.a = 0.7 * pulse
				draw_rect(Rect2(pos, Vector2(2, 2)), c)
			"storm":
				draw_line(pos, pos + Vector2(-6.0, 12.0), Color(1.0, 0.94, 0.72, 0.26), 1.0)
			"spores":
				draw_rect(Rect2(pos, Vector2(2, 2)), Color(0.68, 1.0, 0.42, 0.65 * pulse))
			"wind":
				draw_line(pos, pos + Vector2(22.0 * p["s"], 0.0), Color(1.0, 1.0, 1.0, 0.22), 1.0)
			"bubbles":
				draw_arc(pos, 1.5 + p["s"] * 1.2, 0.0, TAU, 8, Color(0.6, 0.96, 1.0, 0.42), 1.0)
			"dream":
				var c := Color("#e8a8ff") if p["ci"] % 2 == 0 else Color("#8ae8ff")
				c.a = 0.65 * pulse
				draw_rect(Rect2(pos, Vector2(2, 2)), c)
			"rainbow":
				var c := Palette.essence(int(p["ci"]))
				c.a = 0.7 * pulse
				draw_rect(Rect2(pos, Vector2(2, 2)), c)
