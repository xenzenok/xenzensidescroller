class_name SeaCreature
extends CharacterBody2D
## Physics-driven deep-sea creatures! Collide and elastically bounce off coral shelves, seabed,
## and cave ceilings with bubble bursts & squash wobble. Jellyfish pulse rhythmically; anglerfish
## patrol with flickering bioluminescent lure light and lunge when the hero draws near.

var kind := "jelly"
var hp := 2
var _t := 0.0
var _phase := 0.0
var _chasing := false
var _bump_cd := 0.0
var _wobble := 0.0
var _spr: AnimatedSprite2D
var _lure: PointLight2D
var _hitbox: Area2D
var _level: LevelBase
var _gone := false


static func make(kind_name: String, pos: Vector2) -> SeaCreature:
	var c := SeaCreature.new()
	c.kind = kind_name
	c.position = pos
	c.hp = 2 if kind_name == "jelly" else 3
	return c


func _ready() -> void:
	z_index = 4
	collision_layer = 4
	collision_mask = 1  # collides cleanly with solid world & coral platforms!
	_phase = randf() * TAU

	var sheet := "res://Level/Indigo/Assets/jellyfish.png" if kind == "jelly" else "res://Level/Indigo/Assets/anglerfish.png"
	_spr = AnimatedSprite2D.new()
	SpriteKit.apply(_spr, sheet, "pulse" if kind == "jelly" else "swim")
	add_child(_spr)

	var cs := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 11.0 if kind == "jelly" else 14.0
	cs.shape = circle
	add_child(cs)

	# Separate Area2D hitbox strictly for player contact (bullets hit the CharacterBody2D on layer 4 directly)
	_hitbox = Area2D.new()
	_hitbox.collision_layer = 0
	_hitbox.collision_mask = 2
	var hcs := CollisionShape2D.new()
	var hcircle := CircleShape2D.new()
	hcircle.radius = 13.0 if kind == "jelly" else 16.0
	hcs.shape = hcircle
	_hitbox.add_child(hcs)
	_hitbox.body_entered.connect(_on_body_entered)
	add_child(_hitbox)

	if kind == "angler":
		_lure = Fx.glow(self, Vector2(-14, -8), Color("#9a88ff"), 0.9, 2.2, 0.0)
		velocity = Vector2(-58.0, randf_range(-18.0, 18.0))
	else:
		_lure = Fx.glow(self, Vector2(0, -4), Color("#40e8f0"), 0.65, 1.8, 0.0)
		velocity = Vector2(randf_range(-32.0, 32.0), -64.0)

	_level = get_tree().get_first_node_in_group("level") as LevelBase


func _physics_process(delta: float) -> void:
	if _gone or _level == null or _level.player == null:
		return
	_t += delta
	_bump_cd = maxf(_bump_cd - delta, 0.0)
	if _wobble > 0.0:
		_wobble = maxf(_wobble - delta * 5.0, 0.0)
		var sq := 1.0 + sin(_wobble * PI * 2.0) * 0.18 * _wobble
		_spr.scale = Vector2(sq, 2.0 - sq)
	else:
		_spr.scale = Vector2.ONE

	var speed_mult := float(Global.difficulty_params().speed)
	if kind == "jelly":
		# Rhythmic upward propulsion pulse + gentle drift & buoyancy
		var pulse := sin(_t * 2.4 + _phase)
		velocity.y += (42.0 - maxf(pulse, 0.0) * 145.0) * delta
		velocity.x += cos(_t * 1.1 + _phase) * 28.0 * delta
		velocity = velocity.limit_length(95.0 * speed_mult)
	else:
		var to_player := _level.player.global_position - global_position
		var dist := to_player.length()
		if dist < 310.0 * float(Global.difficulty_params().density):
			_chasing = true
		elif dist > 520.0:
			_chasing = false
		if _chasing:
			var desired := to_player.normalized() * 112.0 * speed_mult
			velocity = velocity.lerp(desired, clampf(delta * 3.4, 0.0, 1.0))
		else:
			velocity.y = lerpf(velocity.y, sin(_t * 1.6 + _phase) * 26.0, delta * 2.0)
			if absf(velocity.x) < 35.0:
				velocity.x = -54.0 if velocity.x <= 0.0 else 54.0
		_spr.flip_h = velocity.x > 6.0
		if _lure != null:
			_lure.position.x = 14.0 if _spr.flip_h else -14.0
			_lure.energy = 0.8 + 0.35 * sin(_t * 6.0 + _phase)

	move_and_slide()

	# Elastic bounce + bubble burst + squash wobble when bumping into coral reefs or cave walls!
	if get_slide_collision_count() > 0:
		var col := get_slide_collision(0)
		var n := col.get_normal()
		velocity = velocity.bounce(n) * 0.92 + n * 38.0
		if _bump_cd <= 0.0:
			_bump_cd = 0.35
			_wobble = 1.0
			Fx.burst(get_parent(), global_position - n * 8.0, Color("#9af0f0"), 6, 55.0, 0.4, 140.0, Vector2(0, -60))
			if absf(global_position.x - _level.player.global_position.x) < 380.0:
				Sfx.play_jitter("bubble", -14.0, 1.15)


func on_bullet_hit(damage: int, pos: Vector2, dir: Vector2) -> void:
	if _gone:
		return
	hp -= damage
	velocity += dir.normalized() * 150.0  # physical knockback into nearby coral!
	_wobble = 1.0
	Fx.impact(get_parent(), pos)
	if hp <= 0:
		_gone = true
		Fx.burst(get_parent(), global_position, Color("#8ad8ff"), 12, 95.0, 0.45, 180.0, Vector2(0, -70))
		Sfx.play_jitter("pop", -5.0, 0.9)
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and not _gone and _level != null:
		_level.hurt(global_position.x, 1.0)
		# Recoil bounce after bumping the hero!
		velocity = (global_position - body.global_position).normalized() * 130.0
		_wobble = 1.0
