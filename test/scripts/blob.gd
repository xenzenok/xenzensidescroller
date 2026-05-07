extends CharacterBody2D

@onready var anim = $AnimatedSprite2D

var speed = 200
var jump_force = -400
var gravity = 900
var shooting = false
var coins = 0
var health = 3
var damaged = false   # track if currently in damage animation

func _physics_process(delta):
	if not is_on_floor():
		velocity.y += gravity * delta

	var moving_left = Input.is_action_pressed("ui_left")
	var moving_right = Input.is_action_pressed("ui_right")

	# Only play move/idle if not shooting or damaged
	if not shooting and not damaged:
		if moving_left:
			velocity.x = -speed
			anim.play("move")
			anim.flip_h = true
		elif moving_right:
			velocity.x = speed
			anim.play("move")
			anim.flip_h = false
		else:
			velocity.x = 0
			anim.play("idle")

	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = jump_force

	if Input.is_action_just_pressed("shoot") and not damaged:
		shooting = true
		anim.play("shoot")

	move_and_slide()

func _on_animated_sprite_2d_animation_finished():
	if anim.animation == "shoot":
		shooting = false
		if Input.is_action_pressed("ui_left"):
			anim.play("move")
			anim.flip_h = true
		elif Input.is_action_pressed("ui_right"):
			anim.play("move")
			anim.flip_h = false
		else:
			anim.play("idle")
	elif anim.animation == "damage":
		damaged = false
		anim.play("idle")

# --- Damage handling ---
func take_damage():
	if damaged:
		return
	health -= 1
	damaged = true
	anim.play("damage")
	
