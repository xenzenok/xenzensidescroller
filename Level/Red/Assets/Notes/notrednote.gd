extends Area2D

@onready var anim = $AnimatedSprite2D

var speed = 100.0              # slower, like snow
var amplitude = 40.0           # gentle side sway
var frequency = 2.0            # slower wiggle
var time_passed = 0.0

func _ready():
	anim.play("blue")
	connect("body_entered", Callable(self, "_on_body_entered"))

	# Randomize starting X position across the camera width
	var viewport_width = get_viewport_rect().size.x
	position.x = randf_range(0, viewport_width)
	position.y = -50  # start just above the screen

func _process(delta):
	time_passed += delta
	# Downward drift
	position.y += speed * delta
	# Gentle horizontal sway
	position.x += sin(time_passed * frequency) * amplitude * delta

	if position.y > get_viewport_rect().size.y + 50:
		queue_free()

func _on_body_entered(body):
	if body.is_in_group("player"):
		anim.play("disappear")
		await anim.animation_finished
		queue_free()
		# Blue notes are bad → damage the player
		if body.has_method("take_damage"):
			body.take_damage()
