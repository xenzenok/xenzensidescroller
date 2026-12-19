class_name Pickup
extends Area2D
## Collectible with a bobbing spin animation. On pickup it plays its sound and reports to the level.

const KINDS := {
	"orb": {"png": "res://Collectables/orb_orange.png", "anim": "spin", "sfx": "collect_orb"},
	"treat": {"png": "res://Collectables/note_dog_treat.png", "anim": "idle", "sfx": "pickup"},
	"lightning": {"png": "res://Collectables/lightning_bolt.png", "anim": "zap", "sfx": "zap"},
	"seed": {"png": "res://Collectables/seed.png", "anim": "shine", "sfx": "pickup"},
	"fuel": {"png": "res://Level/Blue/Assets/fuel_can.png", "anim": "idle", "sfx": "fuel"},
	"star": {"png": "res://Collectables/blue_star.png", "anim": "sparkle", "sfx": "star_collect"},
	"crystal": {"png": "res://Collectables/crystal_indigo.png", "anim": "sparkle", "sfx": "crystal"},
	"fragment": {"png": "res://Collectables/fragment_violet.png", "anim": "shimmer", "sfx": "pickup_big"},
	"heart": {"png": "res://Collectables/heart_pickup.png", "anim": "pulse", "sfx": "pickup_big"},
	"extinguisher": {"png": "res://Collectables/PowerUps/extinguisher.png", "anim": "idle", "sfx": "pickup_big"},
	"umbrella": {"png": "res://Collectables/PowerUps/umbrella.png", "anim": "idle", "sfx": "umbrella"},
	"spray": {"png": "res://Collectables/PowerUps/bug_spray.png", "anim": "idle", "sfx": "pickup_big"},
	"missile": {"png": "res://Collectables/PowerUps/missile.png", "anim": "idle", "sfx": "missile_pickup"},
}

var kind := "orb"
var taken := false
var _spr: AnimatedSprite2D
var _t := 0.0


static func make(kind_name: String, pos: Vector2) -> Pickup:
	var p := Pickup.new()
	p.kind = kind_name
	p.position = pos
	return p


func _ready() -> void:
	z_index = 4
	var def: Dictionary = KINDS[kind]
	collision_layer = 8
	collision_mask = 2
	_spr = AnimatedSprite2D.new()
	SpriteKit.apply(_spr, def["png"], def["anim"])
	add_child(_spr)
	var cs := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 9.0
	cs.shape = circle
	add_child(cs)
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	if taken:
		return
	_t += delta
	_spr.position.y = sin(_t * 3.2) * 1.5


func _on_body_entered(body: Node2D) -> void:
	if taken or not body.is_in_group("player"):
		return
	taken = true
	set_deferred("monitoring", false)
	var def: Dictionary = KINDS[kind]
	Sfx.play_jitter(def["sfx"], -2.0, 1.0, 0.04)
	Fx.sparkle(get_parent(), global_position)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(self, "scale", Vector2(1.6, 1.6), 0.18)
	tw.tween_property(self, "modulate:a", 0.0, 0.18)
	tw.chain().tween_callback(queue_free)
	var lvl := get_tree().get_first_node_in_group("level")
	if lvl != null and lvl.has_method("collect"):
		lvl.collect(kind, global_position)
