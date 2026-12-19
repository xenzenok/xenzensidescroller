class_name ChaseDog
extends Area2D
## Lively demonic hound in the Red finale chase. Gallops with dust puffs, physically leaps over
## orchestra pits instead of floating across gaps, barks on lunges, and recoils from player shots.

var level: LevelBase
var speed := 190.0
var _spr: AnimatedSprite2D
var _bite_cd := 0.0
var _vy := 0.0
var _dust_t := 0.0
var _in_air := false


func _ready() -> void:
	z_index = 4
	collision_layer = 4
	collision_mask = 2
	_spr = AnimatedSprite2D.new()
	SpriteKit.apply(_spr, "res://Level/Red/Assets/demon_dog_run.png", "run")
	add_child(_spr)
	var cs := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 18.0
	cs.shape = circle
	cs.position = Vector2(4.0, -18.0)
	add_child(cs)
	body_entered.connect(_on_body_entered)
	level = get_tree().get_first_node_in_group("level") as LevelBase
	Sfx.play_jitter("dog_bark", -5.0, 0.95)


func _physics_process(delta: float) -> void:
	if level == null or level.player == null or level.finished or level.dead:
		return
	_bite_cd = maxf(_bite_cd - delta, 0.0)
	var gap := global_position.x - level.player.global_position.x
	var pace := speed * float(Global.difficulty_params().chase) * level.chase_factor
	if gap > 120.0:
		pace *= 0.6
	elif gap < -120.0:
		pace *= 1.25
	global_position.x += pace * delta

	# Detect upcoming pit gaps via ground raycast and physically leap across them!
	if not _in_air:
		var ahead := Vector2(global_position.x + 28.0, level.ground_y - 4.0)
		var q := PhysicsRayQueryParameters2D.create(ahead, ahead + Vector2(0.0, 28.0), 1)
		var floor_ahead := get_world_2d().direct_space_state.intersect_ray(q)
		if floor_ahead.is_empty():
			_in_air = true
			_vy = -410.0
			Fx.dust(get_parent(), global_position)
			Sfx.play_jitter("dog_bark", -8.0, 1.1)
		else:
			global_position.y = level.ground_y
			_dust_t -= delta
			if _dust_t <= 0.0:
				_dust_t = 0.22
				Fx.dust(get_parent(), global_position + Vector2(-12.0, 0.0))
	else:
		_vy += 1050.0 * delta
		global_position.y += _vy * delta
		if global_position.y >= level.ground_y:
			global_position.y = level.ground_y
			_vy = 0.0
			_in_air = false
			Fx.dust(get_parent(), global_position)
	_spr.flip_h = false


func push_back(distance: float) -> void:
	global_position.x -= distance


func on_bullet_hit(_damage: int, pos: Vector2, _dir: Vector2) -> void:
	push_back(42.0)
	Fx.impact(get_parent(), pos)
	Sfx.play_jitter("dog_bark", -6.0, 1.25)


func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player") or _bite_cd > 0.0 or level == null:
		return
	_bite_cd = 1.4
	level.hurt(global_position.x, 1.2)
	Sfx.play_jitter("dog_bark", -3.0, 0.85)
	global_position.x -= 110.0
	Fx.puff(level, global_position + Vector2(0, -16))
