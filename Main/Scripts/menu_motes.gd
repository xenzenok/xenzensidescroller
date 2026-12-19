class_name MenuMotes
extends Node2D
## Slow drifting gold motes that give the menus a living, lantern-lit feel.

var _p: Array = []
var _t := 0.0


func _ready() -> void:
	for i in 42:
		_p.append({"x": randf() * 1152.0, "y": randf() * 648.0, "s": randf_range(0.6, 1.7), "ph": randf() * TAU})


func _process(delta: float) -> void:
	_t += delta
	for p in _p:
		p["y"] -= 9.0 * p["s"] * delta
		if p["y"] < -4.0:
			p["y"] = 652.0
			p["x"] = randf() * 1152.0
	queue_redraw()


func _draw() -> void:
	for p in _p:
		var a := 0.3 + 0.4 * sin(_t * 2.0 + p["ph"])
		var x: float = p["x"] + sin(_t + p["ph"]) * 6.0
		draw_rect(Rect2(x, p["y"], 2, 2), Color(1.0, 0.88, 0.5, a))
