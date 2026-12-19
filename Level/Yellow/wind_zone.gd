class_name WindZone
extends Area2D
## Gust zone: while active it pushes the hero sideways, and it cycles on and off. Drawn with
## drifting wind streaks so the player can read the timing.

var push_dir := 1.0
var force := 520.0
var on_time := 2.2
var off_time := 2.6
var zone_size := Vector2(280.0, 120.0)
var _t := 0.0
var _player_in := false
var _frames: SpriteFrames
var _fr := 0.0


func _ready() -> void:
	collision_layer = 16
	collision_mask = 2
	var cs := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = zone_size
	cs.shape = rect
	add_child(cs)
	_frames = SpriteKit.sheet("res://Level/Yellow/Assets/wind_streak.png").frames
	body_entered.connect(func(b: Node2D) -> void:
		if b.is_in_group("player"):
			_player_in = true)
	body_exited.connect(func(b: Node2D) -> void:
		if b.is_in_group("player"):
			_player_in = false)


func is_active() -> bool:
	return fmod(_t, on_time + off_time) < on_time


func _physics_process(delta: float) -> void:
	_t += delta
	if is_active() and _player_in:
		for p in get_tree().get_nodes_in_group("player"):
			p.external_accel += Vector2(push_dir * force, -30.0)
	queue_redraw()


func _process(delta: float) -> void:
	_fr += delta * 14.0


func _draw() -> void:
	if not is_active() or _frames == null:
		return
	var f := int(_fr) % 4
	var tex := _frames.get_frame_texture("gust", f)
	for row in 4:
		for col in 3:
			var x := -zone_size.x * 0.5 + 20.0 + col * 90.0 + fmod(_fr * 9.0 + row * 17.0, 40.0)
			var y := -zone_size.y * 0.5 + 16.0 + row * 26.0
			draw_texture(tex, Vector2(x, y), Color(1, 1, 1, 0.8))
