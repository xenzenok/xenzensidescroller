class_name Twister
extends Area2D
## Small twister that drifts along the ground. Hurts on contact and can be shot apart (three hits).

var speed := 70.0
var ground_y := 600.0
var hp := 3
var _t := 0.0
var _dust_t := 0.0
var _spr: AnimatedSprite2D
var _gone := false


func _ready() -> void:
	z_index = 4
	collision_layer = 4
	collision_mask = 2
	_spr = AnimatedSprite2D.new()
	SpriteKit.apply(_spr, "res://Level/Yellow/Assets/twister.png", "spin")
	add_child(_spr)
	var cs := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 15.0
	cs.shape = circle
	cs.position = Vector2(0, -24)
	add_child(cs)
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	if _gone:
		return
	_t += delta
	position.x += speed * delta
	position.y = ground_y + sin(_t * 3.0) * 1.5
	_dust_t -= delta
	if _dust_t <= 0.0:
		_dust_t = 0.32
		Fx.dust(get_parent(), global_position)


func on_bullet_hit(damage: int, pos: Vector2, _dir: Vector2) -> void:
	if _gone:
		return
	hp -= damage
	Fx.impact(get_parent(), pos)
	if hp <= 0:
		_gone = true
		Fx.puff(get_parent(), global_position)
		Sfx.play("explosion", -8.0)
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and not _gone:
		var lvl := get_tree().get_first_node_in_group("level")
		if lvl != null and lvl.has_method("hurt"):
			lvl.hurt(global_position.x, 1.0)
