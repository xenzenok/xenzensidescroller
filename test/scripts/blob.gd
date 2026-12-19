class_name Blob
extends CharacterBody2D
## Hero controller: platformer physics, animated shooting (windup, fire, recoil), hits, swimming and flight.

signal hit_taken(health_left: int)
signal fired(origin: Vector2)
signal died
signal death_finished

const SHEET := "res://Player/Sprites/blob.png"

@export var walk_speed := 215.0
@export var accel_ground := 1900.0
@export var accel_air := 1350.0
@export var friction_ground := 2100.0
@export var gravity := 980.0
@export var fall_gravity_mult := 1.48
@export var jump_velocity := -495.0
@export var jump_cut := 0.45
@export var max_fall_speed := 760.0
@export var coyote_time := 0.12
@export var jump_buffer_time := 0.14
@export var shoot_cooldown := 0.24
@export var invuln_time := 1.2
@export var swim_accel := 960.0

var max_hits := 3
var health := 3
var locked := false
var swim_mode := false
var god_mode := false
var dead := false
var missile_time := 0.0
var external_accel := Vector2.ZERO
var shots_fired := 0
var plane_mode := false
var auto_speed := 0.0
var plane_top := 90.0
var plane_bottom := 330.0
var _plane_cd := 0.0

var _sprite: AnimatedSprite2D
var _meta: Dictionary = {}
var _mat: ShaderMaterial
var _aura: PointLight2D
var _cam: Camera2D
var _coyote := 0.0
var _buffer := 0.0
var _cooldown := 0.0
var _invuln := 0.0
var _hurt := 0.0
var _facing := 1
var _shooting := false
var _shot_fired := false
var _shot_aim := "straight"
var _landing := false
var _run_dust := 0.0
var _look := 0.0
var _shake := 0.0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	add_to_group("player")
	_sprite = $Sprite
	_meta = SpriteKit.apply(_sprite, SHEET, "idle").anims
	_sprite.animation_finished.connect(_on_animation_finished)
	_sprite.frame_changed.connect(_on_frame_changed)
	_mat = ShaderMaterial.new()
	_mat.shader = load("res://Player/silhouette.gdshader")
	_sprite.material = _mat
	_aura = $Aura
	_cam = $Camera
	max_hits = int(Global.difficulty_params().max_hits)
	health = max_hits
	set_whiteness(float(Global.essences.size()) / float(Global.LEVELS.size()))
	_rng.randomize()


func _physics_process(delta: float) -> void:
	_cooldown = maxf(_cooldown - delta, 0.0)
	_invuln = maxf(_invuln - delta, 0.0)
	_hurt = maxf(_hurt - delta, 0.0)
	missile_time = maxf(missile_time - delta, 0.0)
	if dead:
		velocity.x = move_toward(velocity.x, 0.0, 600.0 * delta)
		if not is_on_floor():
			velocity.y = minf(velocity.y + gravity * delta, max_fall_speed)
		move_and_slide()
		_update_look(delta)
		return

	var dir := Vector2.ZERO
	if not locked:
		dir.x = Input.get_axis("ui_left", "ui_right")
		dir.y = Input.get_axis("ui_up", "ui_down")
		if Input.is_action_pressed("shoot"):
			_try_shoot()
	if plane_mode:
		_plane(delta, dir)
	elif swim_mode or god_mode:
		_swim(delta, dir)
	else:
		_walk(delta, dir)
	_update_visuals(delta)
	_update_look(delta)


func _walk(delta: float, dir: Vector2) -> void:
	var on_floor := is_on_floor()
	if on_floor:
		_coyote = coyote_time
	else:
		_coyote = maxf(_coyote - delta, 0.0)
	if not locked and Input.is_action_just_pressed("jump"):
		_buffer = jump_buffer_time
	else:
		_buffer = maxf(_buffer - delta, 0.0)

	if not on_floor:
		var g := gravity
		if velocity.y > 0.0:
			g *= fall_gravity_mult
		velocity.y = minf(velocity.y + g * delta, max_fall_speed)
	if _buffer > 0.0 and _coyote > 0.0 and not locked:
		if Input.is_action_pressed("ui_down") and on_floor:
			# Drop through one-way platforms cleanly
			position.y += 4.0
			_buffer = 0.0
			_coyote = 0.0
		else:
			velocity.y = jump_velocity
			_buffer = 0.0
			_coyote = 0.0
			_landing = false
			Fx.dust(get_parent(), global_position)
			Sfx.play_jitter("jump", -4.0)
	if Input.is_action_just_released("jump") and velocity.y < 0.0:
		velocity.y *= jump_cut

	var cap := walk_speed * (0.85 if (_shooting and on_floor) else 1.0)
	if absf(dir.x) > 0.01 and not locked:
		var accel := accel_ground if on_floor else accel_air
		velocity.x = move_toward(velocity.x, dir.x * cap, accel * delta)
		if not _shooting:
			_facing = 1 if dir.x > 0.0 else -1
	else:
		var friction := friction_ground if on_floor else accel_air * 0.35
		velocity.x = move_toward(velocity.x, 0.0, friction * delta)
	velocity += external_accel * delta
	external_accel = Vector2.ZERO

	var fall_speed := velocity.y
	move_and_slide()
	if is_on_floor() and not on_floor and fall_speed > 120.0:
		_on_land()
	_sprite.flip_h = _facing < 0


func _swim(delta: float, dir: Vector2) -> void:
	if not locked:
		if dir.length() > 0.1:
			var target := dir.normalized() * walk_speed * 1.12
			velocity = velocity.move_toward(target, swim_accel * delta)
		else:
			velocity *= pow(0.9, delta * 60.0)
		if absf(dir.x) > 0.1 and not _shooting:
			_facing = 1 if dir.x > 0.0 else -1
	velocity += external_accel * delta
	external_accel = Vector2.ZERO
	move_and_slide()
	_sprite.flip_h = _facing < 0


func _on_land() -> void:
	Fx.dust(get_parent(), global_position)
	Sfx.play_jitter("land", -7.0)
	if not _shooting and _hurt <= 0.0:
		_landing = true
		_sprite.play("land")


func _update_visuals(delta: float) -> void:
	_sprite.visible = not (_invuln > 0.0 and int(_invuln * 14.0) % 2 == 0)
	if plane_mode:
		return
	if _shooting or _landing or _hurt > 0.0:
		return
	if swim_mode or god_mode:
		_play("swim")
		return
	var on_floor := is_on_floor()
	var want := "idle"
	if not on_floor:
		want = "jump" if velocity.y < -40.0 else "fall"
	elif absf(velocity.x) > 24.0:
		want = "run"
	_play(want)
	if on_floor and want == "run":
		_run_dust -= delta
		if _run_dust <= 0.0:
			_run_dust = 0.17
			Fx.dust(get_parent(), global_position + Vector2(-_facing * 10.0, 0.0))


func _play(anim_name: String) -> void:
	if _sprite.animation != anim_name:
		_sprite.play(anim_name)


func _try_shoot() -> void:
	if plane_mode:
		if _plane_cd <= 0.0 and not locked and not dead:
			_plane_cd = 0.17
			_plane_fire()
		return
	if _cooldown > 0.0 or _shooting or locked or dead or _hurt > 0.0:
		return
	var aim := "straight"
	if Input.is_action_pressed("ui_up") and not Input.is_action_pressed("ui_down"):
		aim = "up"
	elif Input.is_action_pressed("ui_down") and not is_on_floor():
		aim = "down"
	_shot_aim = aim
	_shooting = true
	_shot_fired = false
	_landing = false
	_cooldown = shoot_cooldown
	_sprite.play("shoot_" + aim)


func _on_frame_changed() -> void:
	if not _shooting or _shot_fired:
		return
	var anim_name := "shoot_" + _shot_aim
	if _sprite.animation != anim_name:
		return
	var fire_frame := int(_meta.get(anim_name, {}).get("fire_frame", 2))
	if _sprite.frame >= fire_frame:
		_shot_fired = true
		_fire()


func _fire() -> void:
	var anim_name := "shoot_" + _shot_aim
	var m: Array = _meta.get(anim_name, {}).get("muzzle", [22, -32])
	var origin := global_position + Vector2(float(m[0]) * _facing, float(m[1]))
	var ang := 0.0
	match _shot_aim:
		"up":
			ang = -38.0
		"down":
			ang = 38.0
	var dir := Vector2.RIGHT.rotated(deg_to_rad(ang)) * Vector2(_facing, 1.0)
	var missile := missile_time > 0.0
	PlayerBullet.spawn(get_parent(), origin, dir, 3 if missile else 1, missile)
	shots_fired += 1
	fired.emit(origin)
	Sfx.play_jitter("shoot_heavy" if missile else "shoot", -3.0, 1.0, 0.05)


func _on_animation_finished() -> void:
	var a := _sprite.animation
	if a == "death":
		death_finished.emit()
	elif a.begins_with("shoot_"):
		_shooting = false
	elif a == "land":
		_landing = false


func take_hit(from_x := 0.0, power := 1.0) -> bool:
	if dead or god_mode or _invuln > 0.0:
		return false
	health -= 1
	_invuln = invuln_time
	_hurt = 0.34
	_shooting = false
	_landing = false
	var push := -1.0 if from_x > global_position.x else 1.0
	velocity = Vector2(push * 190.0 * power, -260.0 * power)
	if plane_mode:
		flash(0.9)
	else:
		_sprite.play("hurt")
		flash(0.9)
	add_shake(0.8)
	Sfx.play_jitter("hurt", -2.0)
	hit_taken.emit(health)
	if health <= 0:
		_die()
	return true


## Restores hit points up to max_hits. Returns true if health actually increased.
func heal(amount := 1) -> bool:
	if dead or health >= max_hits:
		return false
	health = mini(health + amount, max_hits)
	flash(0.55)
	Fx.burst(get_parent(), global_position + Vector2(0, -24), Color("#ff6a78"), 14, 100.0, 0.5, 180.0, Vector2(0, 60))
	return true


## Instant defeat (fire, pits, crushing hazards). Ignores invulnerability.
func kill() -> void:
	if dead or god_mode:
		return
	health = 0
	_die()


func _die() -> void:
	dead = true
	locked = true
	_shooting = false
	velocity = Vector2(0.0, -240.0)
	_sprite.visible = true
	if plane_mode:
		_sprite.play("level")
		var tw := create_tween()
		tw.tween_property(_sprite, "rotation", 2.6, 0.9)
		get_tree().create_timer(1.0).timeout.connect(func() -> void: death_finished.emit())
	else:
		_sprite.play("death")
	Sfx.play("die")
	died.emit()


func _update_look(delta: float) -> void:
	var target := clampf(velocity.x * 0.12, -42.0, 42.0)
	_look = lerpf(_look, target, clampf(delta * 3.0, 0.0, 1.0))
	_shake = maxf(_shake - delta * 2.4, 0.0)
	var sh := Vector2.ZERO
	if _shake > 0.0 and Global.settings.shake:
		sh = Vector2(_rng.randf_range(-1.0, 1.0), _rng.randf_range(-1.0, 1.0)) * _shake * 6.0
	_cam.offset = Vector2(_look, -28.0) + sh


func add_shake(amount: float) -> void:
	_shake = maxf(_shake, amount)


func flash(amount: float) -> void:
	_mat.set_shader_parameter("flash", amount)
	var t := create_tween()
	t.tween_method(func(v: float) -> void: _mat.set_shader_parameter("flash", v), amount, 0.0, 0.3)


func set_whiteness(v: float) -> void:
	_mat.set_shader_parameter("whiteness", clampf(v, 0.0, 1.0))


func set_rim(color: Color, amount := 0.28) -> void:
	_mat.set_shader_parameter("rim_color", color)
	_mat.set_shader_parameter("rim_amount", amount)
	_aura.color = color.lerp(Color.WHITE, 0.5)


func set_camera_limits(bounds: Rect2) -> void:
	_cam.limit_left = int(bounds.position.x)
	_cam.limit_top = int(bounds.position.y)
	_cam.limit_right = int(bounds.end.x)
	_cam.limit_bottom = int(bounds.end.y)


func set_swim(on: bool) -> void:
	swim_mode = on
	velocity = Vector2.ZERO


func set_god(on: bool) -> void:
	god_mode = on
	velocity = Vector2.ZERO
	if on:
		set_whiteness(1.0)


func grant_missile(seconds: float) -> void:
	missile_time = seconds


func facing() -> int:
	return _facing


const PLANE_SHEET := "res://Level/Blue/Assets/plane.png"


func set_plane(on: bool, speed := 150.0, top := 90.0, bottom := 330.0) -> void:
	plane_mode = on
	auto_speed = speed
	plane_top = top
	plane_bottom = bottom
	velocity = Vector2.ZERO
	if on:
		SpriteKit.apply(_sprite, PLANE_SHEET, "level")
		_sprite.rotation = 0.0


func set_aura(energy: float, scale_v: float) -> void:
	_aura.energy = energy
	_aura.texture_scale = scale_v


func _plane(delta: float, dir: Vector2) -> void:
	if not locked:
		velocity.y = move_toward(velocity.y, dir.y * 230.0, 1600.0 * delta)
	var goal := 0.0 if locked else auto_speed
	velocity.x = move_toward(velocity.x, goal, 500.0 * delta)
	velocity += external_accel * delta
	external_accel = Vector2.ZERO
	global_position += velocity * delta
	global_position.y = clampf(global_position.y, plane_top, plane_bottom)
	if global_position.y <= plane_top or global_position.y >= plane_bottom:
		velocity.y = 0.0
	_plane_cd = maxf(_plane_cd - delta, 0.0)
	_facing = 1
	_sprite.flip_h = false
	var want := "level"
	if velocity.y < -40.0:
		want = "up"
	elif velocity.y > 40.0:
		want = "down"
	_play(want)


func _plane_fire() -> void:
	var missile := missile_time > 0.0
	var origin := global_position + Vector2(30.0, 0.0)
	PlayerBullet.spawn(get_parent(), origin, Vector2.RIGHT, 3 if missile else 1, missile)
	shots_fired += 1
	fired.emit(origin)
	Sfx.play_jitter("shoot_heavy" if missile else "shoot", -4.0)
	
