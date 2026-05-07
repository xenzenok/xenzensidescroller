extends Control

@onready var camera = $Camera2D
@onready var logo = $Logo
@onready var press_start = $PressStart
@onready var blink_timer = $BlinkTimer   # Add a Timer node as a child

var zoom_duration = 3.0
var zoom_timer = 0.0
var zoom_start = Vector2(2.5, 2.5)
var zoom_end = Vector2(1, 1)

var fade_duration = 2.0
var fade_timer = 0.0
var fade_started = false

func _ready():
	camera.zoom = zoom_start
	logo.modulate.a = 0.0
	press_start.visible = false
	blink_timer.wait_time = 0.5   # half a second
	blink_timer.connect("timeout", Callable(self, "_on_blink_timer_timeout"))

func _process(delta):
	# Zoom out
	if zoom_timer < zoom_duration:
		zoom_timer += delta
		var t = zoom_timer / zoom_duration
		camera.zoom = zoom_start.lerp(zoom_end, t)
		if zoom_timer >= zoom_duration:
			fade_started = true

	# Fade in logo
	if fade_started and fade_timer < fade_duration:
		fade_timer += delta
		var t = fade_timer / fade_duration
		logo.modulate.a = t
		if fade_timer >= fade_duration:
			press_start.visible = true
			if not blink_timer.is_stopped():
				blink_timer.start()

func _on_blink_timer_timeout():
	press_start.visible = !press_start.visible

func _input(event):
	if event.is_action_pressed("ui_accept"):
		get_tree().change_scene_to_file("res://Main/MainMenu.tscn")
