extends MenuBase
## Difficulty choice: Easy is open; Medium and Hard unlock after clearing the previous one.

var _desc: Label


func _ready() -> void:
	super._ready()
	make_title("Choose Your Path", 36.0)
	var box := VBoxContainer.new()
	box.position = Vector2(426, 180)
	box.add_theme_constant_override("separation", 12)
	add_child(box)
	var first: Button = null
	for dname in Global.DIFFICULTY_ORDER:
		var unlocked := Global.difficulty_unlocked(dname)
		var label: String = dname.to_upper() + ("" if unlocked else "  (locked)")
		var b := make_button(label, _on_pick.bind(dname), 300.0, unlocked)
		b.focus_entered.connect(_show.bind(dname))
		box.add_child(b)
		if first == null and unlocked:
			first = b
	_desc = Label.new()
	_desc.position = Vector2(176, 420)
	_desc.size = Vector2(800, 70)
	_desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_desc.add_theme_font_size_override("font_size", 18)
	_desc.add_theme_color_override("font_color", Palette.CREAM)
	_desc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_desc)
	var back := make_button("Back", _on_back, 200.0)
	back.position = Vector2(476, 552)
	add_child(back)
	if first != null:
		first.grab_focus()
	_show(Global.difficulty)


func _show(dname: String) -> void:
	var p: Dictionary = Global.DIFFICULTIES[dname]
	var extra := ""
	if not Global.difficulty_unlocked(dname):
		extra = "\nClear the previous difficulty to unlock it."
	_desc.text = "%s: %s%s" % [dname, p["desc"], extra]


func _on_pick(dname: String) -> void:
	Global.set_difficulty(dname)
	go("res://Main/LevelSelect.tscn")


func _on_back() -> void:
	back_to_main()
