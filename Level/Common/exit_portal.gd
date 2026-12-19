class_name ExitPortal
extends Area2D
## Level exit gate. Stays closed (dim, no glow) until the collect target is met, then opens.

signal entered

const SHEET := "res://Level/Indigo/Assets/gate.png"

var open := false
var _spr: AnimatedSprite2D
var _glow: PointLight2D
var _t := 0.0
var _sparkle_t := 0.0


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	_spr = AnimatedSprite2D.new()
	SpriteKit.apply(_spr, SHEET, "closed")
	add_child(_spr)
	var cs := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(28, 60)
	cs.shape = rect
	cs.position = Vector2(0, -30)
	add_child(cs)
	_glow = Fx.glow(self, Vector2(0, -30), Color("#ffe9a0"), 0.0, 4.5, 0.0)
	body_entered.connect(_on_body_entered)


func set_open(on: bool) -> void:
	if on == open:
		return
	open = on
	_spr.play("open" if on else "closed")
	if on:
		Sfx.play("gate_open", -3.0)
	var tw := create_tween()
	tw.tween_property(_glow, "energy", 1.1 if on else 0.0, 0.6)


func _process(delta: float) -> void:
	if not open:
		return
	_t += delta
	_sparkle_t -= delta
	if _sparkle_t <= 0.0:
		_sparkle_t = 0.18
		Fx.sparkle(get_parent(), global_position + Vector2(randf_range(-14, 14), randf_range(-56, -6)))


func _on_body_entered(body: Node2D) -> void:
	if open and body.is_in_group("player"):
		entered.emit()
