class_name Tornado
extends Area2D
## Towering giant tornado chasing from the left: swirling storm debris particles, distance-scaled
## roar loop, screen rumble, and close-range suction pull that tugs the hero backward.

var level: LevelBase
var speed := 152.0
var slow := 1.0
var _spr: AnimatedSprite2D
var _debris: CPUParticles2D
var _snd: AudioStreamPlayer
var _rumble_t := 0.0


func _ready() -> void:
	z_index = 7
	collision_layer = 4
	collision_mask = 2
	_spr = AnimatedSprite2D.new()
	SpriteKit.apply(_spr, "res://Level/Yellow/Assets/tornado_giant.png", "spin")
	add_child(_spr)

	_debris = CPUParticles2D.new()
	_debris.texture = load(Fx.PIXEL)
	_debris.amount = 64
	_debris.lifetime = 1.2
	_debris.local_coords = false
	_debris.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_debris.emission_rect_extents = Vector2(54.0, 95.0)
	_debris.position = Vector2(0.0, -105.0)
	_debris.direction = Vector2(0.2, -1.0)
	_debris.spread = 38.0
	_debris.initial_velocity_min = 45.0
	_debris.initial_velocity_max = 125.0
	_debris.gravity = Vector2(0, -30.0)
	_debris.scale_amount_min = 1.0
	_debris.scale_amount_max = 2.4
	_debris.color = Color("#e8c878")
	add_child(_debris)

	var cs := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(68.0, 196.0)
	cs.shape = rect
	cs.position = Vector2(0.0, -104.0)
	add_child(cs)
	body_entered.connect(_on_body_entered)
	level = get_tree().get_first_node_in_group("level") as LevelBase
	_snd = Sfx.loop_player("tornado_loop", -14.0)


func _exit_tree() -> void:
	if _snd != null:
		_snd.stop()


func _physics_process(delta: float) -> void:
	if level == null or level.player == null or level.finished or level.dead:
		return
	var gap := level.player.global_position.x - global_position.x
	var pace := speed * float(Global.difficulty_params().speed) * slow
	if gap > 620.0 and slow >= 0.9:
		pace *= 1.55
	position.x += pace * delta

	var closeness := clampf(1.0 - gap / 580.0, 0.0, 1.0)
	if _snd != null:
		_snd.volume_db = lerpf(-28.0, -3.0, closeness)
	# Subtle close-range vortex suction & rumble so you physically feel the giant funnel behind you!
	if gap > 25.0 and gap < 320.0 and slow >= 0.9:
		var pull := (1.0 - gap / 320.0) * 195.0
		level.player.external_accel += Vector2(-pull, -pull * 0.25)
	_rumble_t -= delta
	if gap < 340.0 and _rumble_t <= 0.0:
		_rumble_t = 0.24
		level.shake(0.32 * closeness)


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and level != null:
		level.hurt(global_position.x, 1.8)
		level.shake(1.0)
