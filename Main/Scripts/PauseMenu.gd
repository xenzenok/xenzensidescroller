class_name PauseMenu
extends CanvasLayer
## Pause overlay (Escape): resume, restart, level select, title screen.

var level: LevelBase
var _box: PanelContainer
var _open := false


func setup(lvl: LevelBase) -> void:
	level = lvl
	layer = 40
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.01, 0.03, 0.6)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)
	_box = PanelContainer.new()
	_box.theme = Global.ui_theme
	_box.custom_minimum_size = Vector2(300, 0)
	_box.position = Vector2((1152 - 300) * 0.5, 190)
	add_child(_box)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	_box.add_child(v)
	var title := Label.new()
	title.text = "PAUSED"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 32)
	title.add_theme_color_override("font_color", Palette.GOLD_LIGHT)
	v.add_child(title)
	var entries := [["Resume", close], ["Restart level", _restart], ["Level select", _select],
		["Title screen", _title]]
	for e in entries:
		var b := Button.new()
		b.text = e[0]
		b.custom_minimum_size = Vector2(260, 42)
		b.pressed.connect(e[1])
		v.add_child(b)


func toggle() -> void:
	if _open:
		close()
	else:
		open()


func open() -> void:
	_open = true
	visible = true
	get_tree().paused = true
	_box.get_child(0).get_child(1).grab_focus()


func close() -> void:
	_open = false
	visible = false
	get_tree().paused = false


func _restart() -> void:
	get_tree().paused = false
	level.restart_level()


func _select() -> void:
	get_tree().paused = false
	level.goto_select()


func _title() -> void:
	get_tree().paused = false
	Transition.change_scene("res://Main/MainMenu.tscn")
