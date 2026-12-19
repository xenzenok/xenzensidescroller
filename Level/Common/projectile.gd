class_name Projectile
extends Area2D
## Enemy projectile (witch fireball, enemy bolt). Flies straight, hurts the hero on contact,
## can be shot down, and disappears on terrain, on contact or after its lifetime.

var vel := Vector2(-120.0, 0.0)
var damage_power := 1.0
var lifetime := 8.0
var _spr: AnimatedSprite2D
var _age := 0.0
var _trail: CPUParticles2D
var _radius := 6.0


static func spawn(parent: Node, pos: Vector2, velocity: Vector2, sheet_png: String, anim_name: String,
		trail_color: Color, radius := 6.0) -> Projectile:
	var p := Projectile.new()
	p.position = pos
	p.vel = velocity
	p.rotation = velocity.angle()
	p._radius = radius
	p._init_visuals(sheet_png, anim_name, trail_color)
	parent.add_child(p)
	return p


func _init_visuals(sheet_png: String, anim_name: String, trail_color: Color) -> void:
	collision_layer = 4
	collision_mask = 2
	_spr = AnimatedSprite2D.new()
	SpriteKit.apply(_spr, sheet_png, anim_name)
	add_child(_spr)
	_trail = CPUParticles2D.new()
	_trail.texture = load(Fx.PIXEL)
	_trail.amount = 22
	_trail.lifetime = 0.35
	_trail.local_coords = false
	_trail.direction = Vector2.LEFT
	_trail.spread = 18.0
	_trail.initial_velocity_min = 10.0
	_trail.initial_velocity_max = 40.0
	_trail.gravity = Vector2.ZERO
	_trail.scale_amount_min = 1.0
	_trail.scale_amount_max = 2.0
	_trail.color = trail_color
	_trail.z_index = -1
	add_child(_trail)
	var cs := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = _radius
	cs.shape = circle
	add_child(cs)
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	_age += delta
	if _age > lifetime:
		queue_free()
		return
	var from := global_position
	var to := from + vel * delta
	var query := PhysicsRayQueryParameters2D.create(from, to, 1)
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		Fx.impact(get_parent(), hit.position)
		queue_free()
		return
	global_position = to


func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	var lvl := get_tree().get_first_node_in_group("level")
	if lvl != null and lvl.has_method("hurt"):
		lvl.hurt(global_position.x, damage_power)
	Fx.impact(get_parent(), global_position)
	queue_free()


## Called by player bullets. Shooting a projectile down removes it.
func on_bullet_hit(_damage: int, pos: Vector2, _dir: Vector2) -> void:
	Fx.impact(get_parent(), pos)
	queue_free()
