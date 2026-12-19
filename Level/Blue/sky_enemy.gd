class_name SkyEnemy
extends Area2D
## Sky enemy drifting in from the right: fighter planes and drones shoot bolts at the hero,
## mines just float and spin. Shots pop them.

var kind := "plane"
var hp := 2
var _t := 0.0
var _y0 := 200.0
var _shot_cd := 1.4
var _spr: AnimatedSprite2D
var _level: LevelBase
var _gone := false


static func make(kind_name: String, pos: Vector2) -> SkyEnemy:
	var e := SkyEnemy.new()
	e.kind = kind_name
	e.position = pos
	e._y0 = pos.y
	e.hp = 1 if kind_name == "drone" else 2
	return e


func _ready() -> void:
	collision_layer = 4
	collision_mask = 2
	var sheet := "res://Level/Blue/Assets/enemy_plane.png"
	var anim := "fly"
	var radius := 15.0
	if kind == "drone":
		sheet = "res://Level/Blue/Assets/drone.png"
		anim = "hover"
		radius = 8.0
	elif kind == "mine":
		sheet = "res://Level/Blue/Assets/mine.png"
		anim = "spin"
		radius = 9.0
	_spr = AnimatedSprite2D.new()
	SpriteKit.apply(_spr, sheet, anim)
	add_child(_spr)
	var cs := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = radius
	cs.shape = circle
	add_child(cs)
	_level = get_tree().get_first_node_in_group("level") as LevelBase
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	if _gone or _level == null or _level.player == null:
		return
	_t += delta
	var speed := 120.0 if kind != "mine" else 40.0
	position.x -= speed * delta
	position.y = _y0 + sin(_t * (2.2 if kind == "plane" else 3.0)) * (26.0 if kind != "mine" else 8.0)
	if kind != "mine":
		_shot_cd -= delta
		if _shot_cd <= 0.0 and position.x < _level.player.global_position.x + 480.0 and position.x > _level.player.global_position.x:
			_shot_cd = 2.0 / float(Global.difficulty_params().density)
			var dir := (_level.player.global_position - global_position).normalized()
			Projectile.spawn(get_parent(), global_position, dir * 200.0, "res://Level/Blue/Assets/enemy_bolt.png",
				"fly", Color("#c81e1e"), 4.0)
	if position.x < _level.player.global_position.x - 900.0:
		queue_free()


func on_bullet_hit(damage: int, pos: Vector2, _dir: Vector2) -> void:
	if _gone:
		return
	hp -= damage
	Fx.impact(get_parent(), pos)
	if hp <= 0:
		_gone = true
		set_deferred("monitoring", false)
		Fx.sheet_once(get_parent(), "res://Player/Sprites/fx_puff.png", "puff", global_position, 25, false, 1.6)
		Sfx.play_jitter("explosion", -6.0, 1.2, 0.05)
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player") or _gone or _level == null:
		return
	_level.hurt(global_position.x, 1.0)
	if kind != "mine":
		_gone = true
		Fx.sheet_once(get_parent(), "res://Player/Sprites/fx_puff.png", "puff", global_position, 25, false, 1.6)
		queue_free()
