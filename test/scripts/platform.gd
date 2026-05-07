extends AnimatableBody2D   # <-- use this instead of CharacterBody2D

@onready var sprite = $Sprite2D
@onready var collision = $CollisionShape2D

var speed = 50
var path_points = [
	Vector2(0, 0),      # start
	Vector2(30, 0),     # move right 30px
	Vector2(30, -30),   # move up 30px
	Vector2(60, -30),
	Vector2(90, -60),
	Vector2(60, -30),
	Vector2(30, -30),
	Vector2(30, 0),
	Vector2(0, 0)       # back to start
]
var current_target = 1
var origin = Vector2.ZERO

func _ready():
	origin = position   # remember starting position

func _process(delta):
	var target = origin + path_points[current_target]
	var direction = (target - position).normalized()
	position += direction * speed * delta

	# Switch to next target when close
	if position.distance_to(target) < 2:
		current_target = (current_target + 1) % path_points.size()
