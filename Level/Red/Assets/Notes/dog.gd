extends Area2D

@onready var anim = $AnimatedSprite2D
@onready var range = $RangeArea

var red_note_scene = preload("res://Level/Red/Assets/Notes/RedNote.tscn")
var blue_note_scene = preload("res://Level/Red/Assets/Notes/BlueNote.tscn")

var spawn_timer: Timer
var player_in_range = false

func _ready():
	anim.play("idle")
	range.connect("body_entered", Callable(self, "_on_range_entered"))
	range.connect("body_exited", Callable(self, "_on_range_exited"))

	spawn_timer = Timer.new()
	spawn_timer.wait_time = 5.0
	spawn_timer.one_shot = false
	spawn_timer.autostart = false
	add_child(spawn_timer)
	spawn_timer.connect("timeout", Callable(self, "_on_spawn_timer_timeout"))

func _on_range_entered(body):
	if body.is_in_group("player"):
		player_in_range = true
		_spawn_notes()  # immediate spawn + animation
		spawn_timer.start()

func _on_range_exited(body):
	if body.is_in_group("player"):
		player_in_range = false
		anim.play("idle")
		spawn_timer.stop()

func _on_spawn_timer_timeout():
	if player_in_range:
		_spawn_notes()

func _spawn_notes():
	anim.play("note")
	$SFX.play()
	for i in range(10):  # easy mode: 10 notes
		var note_type = ["red", "blue"].pick_random()
		var note_instance
		if note_type == "red":
			note_instance = red_note_scene.instantiate()
		else:
			note_instance = blue_note_scene.instantiate()

		get_tree().current_scene.add_child(note_instance)

		# Spawn across screen width
		var viewport_width = get_viewport_rect().size.x
		var offset_x = randf_range(0, viewport_width)
		note_instance.global_position = Vector2(offset_x, -50)
