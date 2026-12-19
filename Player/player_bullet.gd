class_name PlayerBullet
extends Node2D
## Energy bolt. Flies in a straight line until it hits terrain or an enemy, or leaves the screen.

const SHEET := "res://Player/Sprites/fx_bolt.png"

var dir := Vector2.RIGHT
var speed := 560.0
var damage := 1
var big := false
var _alive := true
var _age := 0.0


static func spawn(parent: Node, pos: Vector2, direction: Vector2, dmg := 1, missile := false) -> PlayerBullet:
	var b := PlayerBullet.new()
	b.position = pos
	b.dir = direction.normalized()
	b.damage = dmg
	b.big = missile
	b.speed = 760.0 if missile else 560.0
	parent.add_child(b)
	return b


func _ready() -> void:
	z_index = 12
	rotation = dir.angle()
	var s := AnimatedSprite2D.new()
	SpriteKit.apply(s, SHEET, "fly")
	if big:
		s.scale = Vector2(1.5, 1.5)
	add_child(s)

	var trail := CPUParticles2D.new()
	trail.texture = load(Fx.PIXEL)
	trail.amount = 14
	trail.lifetime = 0.22
	trail.local_coords = false
	trail.direction = Vector2.LEFT
	trail.spread = 12.0
	trail.initial_velocity_min = 8.0
	trail.initial_velocity_max = 26.0
	trail.color = Color("#ffb040")
	trail.z_index = -1
	add_child(trail)

	var notifier := VisibleOnScreenNotifier2D.new()
	notifier.rect = Rect2(-10, -10, 20, 20)
	notifier.screen_exited.connect(_on_screen_exited)
	add_child(notifier)


func _physics_process(delta: float) -> void:
	if not _alive:
		return
	_age += delta
	if _age > 5.0:
		_miss()
		queue_free()
		return
	var from := global_position
	var to := from + dir * speed * delta
	var query := PhysicsRayQueryParameters2D.create(from, to, 1 | 4)
	query.collide_with_areas = true
	query.collide_with_bodies = true
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		global_position = to
		for n in get_tree().get_nodes_in_group("bullet_test"):
			if n.has_method("bullet_test") and n.bullet_test(from, to, damage):
				_consume(to)
				return
		return
	global_position = hit.position
	var col: Object = hit.collider
	if col and col.has_method("on_bullet_hit"):
		col.on_bullet_hit(damage, hit.position, dir)
	_consume(hit.position)


func _consume(pos: Vector2) -> void:
	_alive = false
	Fx.impact(get_parent(), pos)
	Sfx.play_jitter("impact", -5.0, 1.0, 0.08)
	queue_free()


func _on_screen_exited() -> void:
	if _age > 0.05 and _alive:
		_miss()
		queue_free()


func _miss() -> void:
	var lvl := get_tree().get_first_node_in_group("level")
	if lvl != null and lvl.has_method("on_shot_missed"):
		lvl.on_shot_missed()
