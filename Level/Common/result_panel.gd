class_name ResultPanel
extends CanvasLayer
## End-of-level panel. Cleared: stats, essence gained, achievements. Defeated: reason and retry options.

var level: LevelBase
var _box: PanelContainer
var _vbox: VBoxContainer


func setup(lvl: LevelBase) -> void:
	level = lvl
	layer = 50
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.01, 0.03, 0.72)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)
	_box = PanelContainer.new()
	_box.theme = Global.ui_theme
	_box.custom_minimum_size = Vector2(460, 0)
	_box.position = Vector2((1152 - 460) * 0.5, 70)
	add_child(_box)
	_vbox = VBoxContainer.new()
	_vbox.add_theme_constant_override("separation", 8)
	_box.add_child(_vbox)


func open_win(stats: Dictionary, achievements: Array) -> void:
	_clear()
	visible = true
	_title("LEVEL CLEAR", Palette.GOLD_LIGHT)
	_line(level.level_title, Palette.CREAM)
	_line("Time        %s" % _fmt_time(float(stats.get("time", 0.0))))
	_line("Hits taken  %d" % int(stats.get("hits", 0)))
	_line("Collected   %d / %d" % [int(stats.get("collected", 0)), int(stats.get("target", 0))])
	_line("Essence gained: %s" % Palette.ESSENCE_NAMES[level.level_index], Palette.essence(level.level_index))
	for id in achievements:
		_line("Achievement unlocked: %s" % _achievement_name(id), Palette.GOLD_LIGHT)
	if achievements.size() > 0:
		Sfx.play("achievement", -2.0)
	else:
		Sfx.play("pickup_big", -2.0)
	var buttons := [["Continue", level.goto_select], ["Replay", level.restart_level]]
	if Global.god_mode_unlocked():
		buttons.insert(0, ["God Mode", level.goto_god_mode])
	_buttons(buttons)


func open_fail(reason: String) -> void:
	_clear()
	visible = true
	Sfx.play("game_over", -2.0)
	_title("DEFEATED", Color("#ff6a5a"))
	_line(reason, Palette.CREAM)
	_line("Collected   %d / %d" % [level.collected, level.target_count])
	_buttons([["Retry", level.restart_level], ["Level Select", level.goto_select]])


func _clear() -> void:
	for c in _vbox.get_children():
		c.queue_free()


func _title(text: String, color: Color) -> void:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 32)
	l.add_theme_color_override("font_color", color)
	_vbox.add_child(l)


func _line(text: String, color := Palette.CREAM) -> void:
	var l := Label.new()
	l.text = text
	l.add_theme_color_override("font_color", color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_vbox.add_child(l)


func _buttons(list: Array) -> void:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 12)
	_vbox.add_child(row)
	var first: Button = null
	for entry in list:
		var b := Button.new()
		b.text = entry[0]
		b.custom_minimum_size = Vector2(150, 40)
		b.pressed.connect(entry[1])
		row.add_child(b)
		if first == null:
			first = b
	if first != null:
		first.grab_focus()


func _achievement_name(id: String) -> String:
	for a in Global.ACHIEVEMENTS:
		if a.id == id:
			return a.name
	return id


static func _fmt_time(seconds: float) -> String:
	var s := int(seconds)
	return "%d:%02d" % [s / 60, s % 60]
