class_name Swarm
extends Node2D
## Flocking swarm that chases the hero, multiplies over time, can be calmed (scatters) and can be
## thinned by player shots. Drawn in one pass for performance. Violet's wisps reuse this class.

var level: LevelBase
var cap := 90
var start_count := 16
var multiply_every := 6.0
var multiply_add := 6
var speed := 150.0
var sheet_path := "res://Level/Green/Assets/insect.png"
var alt_sheet_path := ""
var anim_name := "fly"
var contact_radius := 15.0
var contact_needed := 3
var tint := Color(1, 1, 1, 1)
var start_delay := 4.0

var _pos := PackedVector2Array()
var _vel := PackedVector2Array()
var _off := PackedVector2Array()
var _spd := PackedFloat32Array()
var _frames: SpriteFrames
var _alt_frames: SpriteFrames
var _t := 0.0
var _mult_t := 0.0
var _calm := 0.0
var _hit_cd := 0.0
var _started := false
var _spawn_x := 0.0


func _ready() -> void:
	z_index = 6
	add_to_group("bullet_test")
	level = get_tree().get_first_node_in_group("level") as LevelBase
	_frames = SpriteKit.sheet(sheet_path).frames
	if alt_sheet_path != "":
		_alt_frames = SpriteKit.sheet(alt_sheet_path).frames
	_mult_t = multiply_every


func calm(seconds: float) -> void:
	_calm = maxf(_calm, seconds)


func is_calm() -> bool:
	return _calm > 0.0


func count() -> int:
	return _pos.size()


func _start() -> void:
	_started = true
	var cx := level.player.global_position.x - 520.0
	for i in start_count:
		_add_insect(Vector2(cx + randf_range(-60.0, 60.0), randf_range(200.0, 520.0)))


func _add_insect(p: Vector2) -> void:
	_pos.append(p)
	_vel.append(Vector2(randf_range(-40.0, 40.0), randf_range(-20.0, 20.0)))
	_off.append(Vector2(randf_range(-34.0, 34.0), randf_range(-26.0, 22.0)))
	_spd.append(randf_range(0.88, 1.12))


func _physics_process(delta: float) -> void:
	if level == null or level.player == null or level.finished or level.dead:
		return
	_t += delta
	_hit_cd = maxf(_hit_cd - delta, 0.0)
	_calm = maxf(_calm - delta, 0.0)
	if not _started:
		if _t >= start_delay:
			_start()
		return

	_mult_t -= delta
	if _mult_t <= 0.0 and _pos.size() < cap:
		_mult_t = multiply_every
		var c := _center()
		for i in multiply_add:
			_add_insect(c + Vector2(randf_range(-30.0, 30.0), randf_range(-24.0, 24.0)))
		Fx.puff(get_parent(), c)

	var player_pos: Vector2 = level.player.global_position
	var n := _pos.size()
	var calmed := _calm > 0.0
	for i in n:
		var p := _pos[i]
		var target: Vector2
		var s := speed * _spd[i]
		if calmed:
			target = p + (p - player_pos).normalized() * 60.0
			s *= 1.3
		else:
			target = player_pos + _off[i]
		var desired := (target - p).normalized() * s
		var sep := Vector2.ZERO
		for j in n:
			if j == i:
				continue
			var d := p - _pos[j]
			var dl := d.length_squared()
			if dl < 196.0 and dl > 0.01:
				sep += d / dl * 26.0
		var v := _vel[i].lerp(desired + sep, clampf(delta * 5.0, 0.0, 1.0))
		_vel[i] = v
		var np := p + v * delta
		np.y = clampf(np.y, 60.0, level.ground_y - 14.0)
		_pos[i] = np

	if not calmed and _hit_cd <= 0.0:
		var near := 0
		for p in _pos:
			if p.distance_squared_to(player_pos) < contact_radius * contact_radius:
				near += 1
		if near >= contact_needed:
			_hit_cd = 1.1
			level.hurt(player_pos.x, 1.0)
	queue_redraw()


func _center() -> Vector2:
	if _pos.is_empty():
		return level.player.global_position
	var c := Vector2.ZERO
	for p in _pos:
		c += p
	return c / float(_pos.size())


func _draw() -> void:
	if _frames == null:
		return
	var f0 := int(_t * 16.0)
	for i in _pos.size():
		var fr := _alt_frames if (_alt_frames != null and i % 3 == 0) else _frames
		var tex := fr.get_frame_texture(anim_name, (f0 + i) % 4)
		var sz := tex.get_size()
		draw_texture(tex, _pos[i] - sz * 0.5, tint)


## Player shots pop the first insect they touch. Returns true when the shot is used up.
func bullet_test(from: Vector2, to: Vector2, _damage: int) -> bool:
	if _pos.is_empty():
		return false
	var seg := to - from
	var len2 := seg.length_squared()
	for i in _pos.size():
		var p := _pos[i]
		var t := clampf((p - from).dot(seg) / maxf(len2, 0.0001), 0.0, 1.0)
		var closest := from + seg * t
		if closest.distance_squared_to(p) < 64.0:
			Fx.puff(get_parent(), p)
			_pos.remove_at(i)
			_vel.remove_at(i)
			_off.remove_at(i)
			_spd.remove_at(i)
			return true
	return false
