class_name BubbleStream
extends Area2D
## Rising underwater bubble vent: lifts the swimming hero gently upward and lights up crystal caves.

var height := 220.0
var lift_force := 360.0
var _player_in := false
var _frames: SpriteFrames
var _bubbles: Array = []
var _t := 0.0


func setup(base_pos: Vector2, stream_h := 220.0) -> void:
	z_index = 2
	position = base_pos
	height = stream_h


func _ready() -> void:
	collision_layer = 16
	collision_mask = 2
	_frames = SpriteKit.sheet("res://Level/Indigo/Assets/bubble.png").frames
	var cs := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(36.0, height)
	cs.shape = rect
	cs.position = Vector2(0.0, -height * 0.5)
	add_child(cs)
	body_entered.connect(func(b: Node2D) -> void:
		if b.is_in_group("player"):
			_player_in = true
			Sfx.play_jitter("bubble", -8.0))
	body_exited.connect(func(b: Node2D) -> void:
		if b.is_in_group("player"):
			_player_in = false)
	for i in 12:
		_bubbles.append({"y": -randf() * height, "x": randf_range(-10.0, 10.0),
			"spd": randf_range(55.0, 90.0), "ph": randf() * TAU})


func _physics_process(delta: float) -> void:
	_t += delta
	if _player_in:
		for p in get_tree().get_nodes_in_group("player"):
			p.external_accel += Vector2(0.0, -lift_force)
	for b in _bubbles:
		b["y"] -= float(b["spd"]) * delta
		if float(b["y"]) < -height:
			b["y"] = -4.0
			b["x"] = randf_range(-10.0, 10.0)
	queue_redraw()


func _draw() -> void:
	# Subtle aqua current glow column + seabed vent cap
	draw_rect(Rect2(-14.0, -height, 28.0, height), Color(0.25, 0.85, 0.95, 0.08))
	draw_rect(Rect2(-12.0, -4.0, 24.0, 4.0), Color("#1c5a6a"))
	if _frames == null:
		return
	var f0 := int(_t * 8.0)
	for i in _bubbles.size():
		var b: Dictionary = _bubbles[i]
		var tex := _frames.get_frame_texture("rise", (f0 + i) % 3)
		var pos := Vector2(float(b["x"]) + sin(_t * 3.0 + float(b["ph"])) * 4.0, float(b["y"]))
		draw_texture(tex, pos - Vector2(3.0, 3.0))
