extends MenuBase
## Settings: music and effects volume, fullscreen, screen shake, and reset.

var _music: HSlider
var _sfx: HSlider


func _ready() -> void:
	super._ready()
	make_title("Settings", 30.0)
	var box := VBoxContainer.new()
	box.position = Vector2(336, 130)
	box.custom_minimum_size = Vector2(480, 0)
	box.add_theme_constant_override("separation", 14)
	add_child(box)

	_music = _slider_row(box, "Music volume", Global.settings.music, func(v: float) -> void:
		Global.settings.music = v
		Sfx.apply_volumes()
		Global.save_game())
	_sfx = _slider_row(box, "Effects volume", Global.settings.sfx, func(v: float) -> void:
		Global.settings.sfx = v
		Global.save_game()
		Sfx.play("menu_move", -4.0))
	_toggle_row(box, "Fullscreen", bool(Global.settings.fullscreen), func(on: bool) -> void:
		Global.settings.fullscreen = on
		Global.apply_settings()
		Global.save_game())
	_toggle_row(box, "Screen shake", bool(Global.settings.shake), func(on: bool) -> void:
		Global.settings.shake = on
		Global.save_game())

	var reset := make_button("Reset all progress", _on_reset, 300.0)
	box.add_child(reset)
	var back := make_button("Back", _on_back, 200.0)
	back.position = Vector2(476, 552)
	add_child(back)
	_music.grab_focus()


func _slider_row(parent: Node, label: String, value: float, on_change: Callable) -> HSlider:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	parent.add_child(row)
	var l := Label.new()
	l.text = label
	l.custom_minimum_size = Vector2(200, 0)
	row.add_child(l)
	var s := HSlider.new()
	s.min_value = 0.0
	s.max_value = 1.0
	s.step = 0.05
	s.value = value
	s.custom_minimum_size = Vector2(240, 24)
	s.focus_mode = Control.FOCUS_ALL
	s.value_changed.connect(on_change)
	row.add_child(s)
	return s


func _toggle_row(parent: Node, label: String, on: bool, on_change: Callable) -> void:
	var ctx := {"on": on, "btn": null}
	var b := make_button("%s: %s" % [label, "On" if on else "Off"], func() -> void:
		ctx["on"] = not ctx["on"]
		var btn: Button = ctx["btn"]
		btn.text = "%s: %s" % [label, "On" if ctx["on"] else "Off"]
		on_change.call(ctx["on"]), 480.0)
	ctx["btn"] = b
	parent.add_child(b)


func _on_reset() -> void:
	Global.reset_everything()
	Sfx.play("menu_error")
	back_to_main()


func _on_back() -> void:
	back_to_main()
