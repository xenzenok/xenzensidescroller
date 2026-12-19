class_name Lantern
extends Area2D
## Light lantern for the light puzzles. Lanterns in a group must be lit in order (left to right);
## touching one out of order puts every lantern in its group out again.

var index := 0
var group := 0
var lit := false
var _spr: AnimatedSprite2D
var _level: LevelBase
var _glow: PointLight2D


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	_spr = AnimatedSprite2D.new()
	SpriteKit.apply(_spr, "res://Level/Indigo/Assets/lantern.png", "unlit")
	add_child(_spr)
	var cs := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 18.0
	cs.shape = circle
	add_child(cs)
	_glow = Fx.glow(self, Vector2(0, -4), Color("#ffb040"), 0.22, 2.2, 0.0)
	_level = get_tree().get_first_node_in_group("level") as LevelBase
	body_entered.connect(_on_body_entered)


func set_lit(on: bool) -> void:
	lit = on
	_spr.play("lit" if on else "unlit")
	var tw := create_tween()
	tw.tween_property(_glow, "energy", 1.35 if on else 0.22, 0.35)
	queue_redraw()


func _draw() -> void:
	# Glowing order pips above each lantern (1..4 dots) so players can read the puzzle sequence cleanly
	var count := index + 1
	var total_w := float(count - 1) * 5.0
	var col := Color("#ffe070") if lit else Color("#8ae8ff")
	for k in count:
		var px := -total_w * 0.5 + float(k) * 5.0
		draw_rect(Rect2(px - 2.0, -23.0, 4.0, 4.0), Color("#120b14"))
		draw_rect(Rect2(px - 1.0, -22.0, 2.0, 2.0), col)


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and not lit and _level != null and _level.has_method("lantern_touched"):
		_level.lantern_touched(self)
