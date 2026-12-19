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
	blink_timer.stop()
	blink_timer.wait_time = 0.55
	if not blink_timer.timeout.is_connected(_on_blink_timer_timeout):
		blink_timer.timeout.connect(_on_blink_timer_timeout)
	add_child(MenuMotes.new())
	Sfx.music("menu")

func _process(delta):
	# Zoom out
	if zoom_timer < zoom_duration:
		zoom_timer += delta
		var t = clampf(zoom_timer / zoom_duration, 0.0, 1.0)
		camera.zoom = zoom_start.lerp(zoom_end, t)
		if zoom_timer >= zoom_duration:
			fade_started = true

	# Fade in logo
	if fade_started and fade_timer < fade_duration:
		fade_timer += delta
		var t = clampf(fade_timer / fade_duration, 0.0, 1.0)
		logo.modulate.a = t
		if fade_timer >= fade_duration:
			press_start.visible = true
			blink_timer.start()

func _on_blink_timer_timeout():
	press_start.visible = !press_start.visible

func _input(event: InputEvent) -> void:
	if Transition.is_busy():
		return
	var triggered: bool = event.is_action_pressed("ui_accept") or event.is_action_pressed("jump")
	if event is InputEventMouseButton and event.pressed:
		triggered = true
	if triggered:
		Sfx.play("menu_select")
		Transition.change_scene("res://Main/MainMenu.tscn")
