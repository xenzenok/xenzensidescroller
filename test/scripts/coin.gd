extends Area2D

@onready var anim = $AnimatedSprite2D   # your coin animation node

func _ready():
	connect("body_entered", Callable(self, "_on_body_entered"))
	anim.connect("animation_finished", Callable(self, "_on_animation_finished"))

func _on_body_entered(body):
	if body.is_in_group("player"):
		body.coins += 1   # increment player’s coin count
		anim.play("disappear")   # play your disappear animation

		# disable collision so player can’t trigger it again
		$CollisionShape2D.disabled = true

func _on_animated_sprite_2d_animation_finished():
	if anim.animation == "disappear":
		queue_free()   # remove coin after animation completes
