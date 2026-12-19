class_name FireWall
extends Node2D
## Wall of fire chasing from the left. Three periodic flame layers (deep, main, bright tongues),
## ember sparks, rising smoke, a warm light that moves with the front, and a crackling loop whose
## volume follows the distance. Touching the flames is instant defeat. Extinguishers slow it down.

const LAYERS := [
	{"png": "res://Level/Orange/Assets/fire_back.png", "x0": 98.0, "dx": -34.0, "tint": Color(0.9, 0.6, 0.5)},
	{"png": "res://Level/Orange/Assets/fire_mid.png", "x0": 62.0, "dx": -8.0, "tint": Color(1, 1, 1)},
	{"png": "res://Level/Orange/Assets/fire_front.png", "x0": 34.0, "dx": 4.0, "tint": Color(1, 1, 1)},
]

var level: LevelBase
var front_x := -150.0
var base_speed := 70.0
var max_mult := 2.2
var top := -220.0
var bottom := 760.0
var slow_time := 0.0
var delay := 3.0
var tint_mul := Color(1, 1, 1, 1)
var _layers: Array = []
var _area: Area2D
var _embers: CPUParticles2D
var _light: PointLight2D
var _snd: AudioStreamPlayer
var _t := 0.0
var _smoke_t := 0.0
var _shake_t := 0.0
var _active := false


func setup(lvl: LevelBase, start_x: float, speed: float, top_y: float, bottom_y: float) -> void:
	level = lvl
	front_x = start_x
	base_speed = speed
	top = top_y
	bottom = bottom_y
	if _area != null:
		_area.position = Vector2(front_x - 32.0, (top + bottom) * 0.5)


func _ready() -> void:
	z_index = 8
	for l in LAYERS:
		var info := SpriteKit.sheet(l["png"])
		_layers.append({"frames": info.frames, "tile_h": info.fh, "tile_w": info.fw, "x0": l["x0"], "dx": l["dx"],
			"tint": l["tint"] * tint_mul})
	_area = Area2D.new()
	_area.collision_layer = 0
	_area.collision_mask = 2
	_area.position = Vector2(front_x - 32.0, (top + bottom) * 0.5)
	var cs := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(64, bottom - top)
	cs.shape = rect
	_area.add_child(cs)
	_area.body_entered.connect(_on_body_entered)
	add_child(_area)

	_embers = CPUParticles2D.new()
	_embers.texture = load(Fx.PIXEL)
	_embers.amount = 90
	_embers.lifetime = 1.4
	_embers.local_coords = false
	_embers.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_embers.emission_rect_extents = Vector2(10, (bottom - top) * 0.5)
	_embers.direction = Vector2(0.35, -1.0)
	_embers.spread = 28.0
	_embers.initial_velocity_min = 30.0
	_embers.initial_velocity_max = 110.0
	_embers.gravity = Vector2(20, -30)
	_embers.scale_amount_min = 1.0
	_embers.scale_amount_max = 2.0
	_embers.color = Color("#ffb040")
	_embers.z_index = 2
	add_child(_embers)

	_light = Fx.glow(self, Vector2(-6, 0), Color("#ff7a2a"), 1.4, 16.0, 0.0)
	_snd = Sfx.loop_player("fire_loop", -12.0)


func _exit_tree() -> void:
	if _snd != null:
		_snd.stop()


func slow_down(seconds: float) -> void:
	slow_time = seconds
	Sfx.play("steam", -2.0)
	Fx.burst(self, Vector2(front_x - 40.0, 470.0), Color("#e8f4ff"), 26, 120.0, 0.6, 60.0, Vector2.ZERO, 2.0)


func is_slowed() -> bool:
	return slow_time > 0.0


func _process(delta: float) -> void:
	_t += delta
	if level == null or level.finished or level.dead:
		return
	if not _active:
		if _t >= delay:
			_active = true
			Sfx.play("fire_whoosh", -2.0)
		return
	slow_time = maxf(slow_time - delta, 0.0)
	var player := level.player
	var gap := player.global_position.x - front_x
	var catchup := 1.45 if (gap > 560.0 and slow_time <= 0.0) else 1.0
	var mult := minf(1.0 + _t / 95.0, max_mult) * (0.25 if slow_time > 0.0 else catchup)
	front_x += base_speed * mult * delta
	_area.position = Vector2(front_x - 32.0, (top + bottom) * 0.5)
	_embers.position = Vector2(front_x - 8.0, (top + bottom) * 0.5)
	_light.position = Vector2(front_x - 10.0, (top + bottom) * 0.5)
	_light.energy = 1.35 + 0.3 * sin(_t * 9.0)

	var closeness := clampf(1.0 - gap / 520.0, 0.0, 1.0)
	_snd.volume_db = lerpf(-30.0, -4.0, closeness)
	_shake_t -= delta
	if gap < 260.0 and _shake_t <= 0.0:
		_shake_t = 0.25
		level.shake(0.35)

	_smoke_t -= delta
	if _smoke_t <= 0.0:
		_smoke_t = 0.16
		Fx.puff(get_parent(), Vector2(front_x - randf_range(10, 40), randf_range(top, bottom)))
	queue_redraw()


func _draw() -> void:
	if not _active and _t < delay:
		return
	# Engulf everything behind the roaring flame front so the left edge never clips cleanly
	var back_h := bottom - top + 160.0
	var deep_col := Color("#360602") * tint_mul
	var core_col := Color("#6e1004") * tint_mul
	draw_rect(Rect2(front_x - 900.0, top - 80.0, 770.0, back_h), deep_col)
	draw_rect(Rect2(front_x - 135.0, top - 80.0, 55.0, back_h), core_col)

	var frame := int(_t * 12.0)
	for li in _layers.size():
		var L: Dictionary = _layers[li]
		var frames: SpriteFrames = L["frames"]
		var th: float = L["tile_h"]
		var start_y := floorf(top / th) * th
		var k := 0
		var y := start_y
		while y < bottom:
			var f := (frame + k * 3 + li * 5) % 12
			var tex := frames.get_frame_texture("wall", f)
			var x := front_x - float(L["x0"]) + float(L["dx"])
			draw_texture(tex, Vector2(x, y), L["tint"])
			y += th
			k += 1


func _on_body_entered(body: Node2D) -> void:
	if not _active:
		return
	if body.is_in_group("player") and level != null and not level.dead:
		level.fail("The wall of fire caught you.")
