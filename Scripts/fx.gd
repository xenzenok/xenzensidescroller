class_name Fx
extends RefCounted
## Effect helpers: one-shot sprite animations, particle bursts, glows and floating text.

const PIXEL := "res://Player/Sprites/fx_pixel.png"
const GLOW := "res://Player/Sprites/fx_glow.png"
const IMPACT := "res://Player/Sprites/fx_impact.png"
const PUFF := "res://Player/Sprites/fx_puff.png"
const DUST := "res://Player/Sprites/fx_dust.png"
const SPARKLE := "res://Player/Sprites/fx_sparkle.png"


## Plays a sheet animation at pos and frees it when it ends (or after life seconds if > 0).
static func sheet_once(parent: Node, png: String, anim: String, pos: Vector2, z := 20,
		flip := false, scale_mul := 1.0, life := 0.0) -> AnimatedSprite2D:
	var s := AnimatedSprite2D.new()
	SpriteKit.apply(s, png, anim)
	s.position = pos
	s.z_index = z
	s.flip_h = flip
	s.scale = Vector2.ONE * scale_mul
	parent.add_child(s)
	if life > 0.0:
		parent.get_tree().create_timer(life).timeout.connect(s.queue_free)
	else:
		s.animation_finished.connect(s.queue_free)
	return s


static func burst(parent: Node, pos: Vector2, color: Color, amount := 10, speed := 90.0,
		life := 0.45, spread_deg := 180.0, grav := Vector2(0, 180.0), size := 1.0) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.texture = load(PIXEL)
	p.amount = amount
	p.lifetime = life
	p.one_shot = true
	p.explosiveness = 1.0
	p.direction = Vector2.UP
	p.spread = spread_deg
	p.initial_velocity_min = speed * 0.5
	p.initial_velocity_max = speed
	p.gravity = grav
	p.color = color
	p.scale_amount_min = size
	p.scale_amount_max = size
	p.position = pos
	p.z_index = 15
	p.emitting = true
	parent.add_child(p)
	parent.get_tree().create_timer(life + 0.3).timeout.connect(p.queue_free)
	return p


static func impact(parent: Node, pos: Vector2) -> void:
	sheet_once(parent, IMPACT, "burst", pos, 25)


static func puff(parent: Node, pos: Vector2, flip := false) -> void:
	sheet_once(parent, PUFF, "puff", pos, 12, flip)


static func dust(parent: Node, pos: Vector2) -> void:
	sheet_once(parent, DUST, "dust", pos + Vector2(0, -3), 11)


static func sparkle(parent: Node, pos: Vector2, color := Color("#fff3c0")) -> void:
	var s := sheet_once(parent, SPARKLE, "twinkle", pos, 30, false, 1.0, 0.45)
	s.modulate = color


## Soft coloured light that fades after life seconds (life 0 keeps it).
static func glow(parent: Node, pos: Vector2, color: Color, energy := 1.0, scale_v := 4.0,
		life := 0.4) -> PointLight2D:
	var l := PointLight2D.new()
	l.texture = load(GLOW)
	l.color = color
	l.energy = energy
	l.texture_scale = scale_v
	l.position = pos
	parent.add_child(l)
	if life > 0.0:
		parent.get_tree().create_timer(life).timeout.connect(l.queue_free)
	return l


## Floating word that rises and fades out, e.g. "+1" or "OUCH".
static func popup_text(parent: Node, pos: Vector2, text: String, color := Color.WHITE, font_size := 16) -> void:
	var l := Label.new()
	l.text = text
	l.position = pos - Vector2(60, 12)
	l.size = Vector2(120, 24)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Palette.INK)
	l.add_theme_constant_override("outline_size", 3)
	l.z_index = 40
	parent.add_child(l)
	var t := l.create_tween()
	t.set_parallel(true)
	t.tween_property(l, "position:y", pos.y - 28.0, 0.7).set_ease(Tween.EASE_OUT)
	t.tween_property(l, "modulate:a", 0.0, 0.5).set_delay(0.35)
	t.chain().tween_callback(l.queue_free)
