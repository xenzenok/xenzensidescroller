extends MenuBase
## Achievements: six medals with unlocked and locked states.

const CARD := Vector2(330, 150)


func _ready() -> void:
	super._ready()
	make_title("Achievements", 30.0)
	var unlocked := 0
	for a in Global.ACHIEVEMENTS:
		if Global.is_achievement_unlocked(a.id):
			unlocked += 1
	var count := Label.new()
	count.text = "%d / %d unlocked" % [unlocked, Global.ACHIEVEMENTS.size()]
	count.position = Vector2(0, 96)
	count.size = Vector2(1152, 24)
	count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	count.add_theme_color_override("font_color", Palette.CREAM)
	count.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(count)

	var grid := GridContainer.new()
	grid.columns = 3
	grid.position = Vector2(126, 140)
	grid.add_theme_constant_override("h_separation", 28)
	grid.add_theme_constant_override("v_separation", 22)
	add_child(grid)
	var first: Button = null
	for a in Global.ACHIEVEMENTS:
		var done := Global.is_achievement_unlocked(a.id)
		var card := _card(a, done)
		grid.add_child(card)
		if first == null:
			first = card
	var back := make_button("Back", _on_back, 200.0)
	back.position = Vector2(476, 552)
	add_child(back)
	back.grab_focus()


func _card(a: Dictionary, done: bool) -> Button:
	var b := Button.new()
	b.custom_minimum_size = CARD
	b.focus_mode = Control.FOCUS_ALL
	b.text = ""
	b.focus_entered.connect(func() -> void: Sfx.play("menu_move", -8.0))
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 12
	v.offset_right = -12
	v.offset_top = 8
	v.offset_bottom = -8
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	var icon := TextureRect.new()
	var png := "res://UI/%s.png" % a.icon if done else "res://UI/medal_locked.png"
	icon.texture = SpriteKit.texture(png)
	icon.custom_minimum_size = Vector2(32, 32)
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(icon)
	var name_l := Label.new()
	name_l.text = a.name if done else "???"
	name_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_l.add_theme_font_size_override("font_size", 20)
	name_l.add_theme_color_override("font_color", Palette.GOLD_LIGHT if done else Palette.GREY)
	name_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(name_l)
	var desc := Label.new()
	desc.text = a.desc if done else "Keep playing to discover this one."
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc.add_theme_font_size_override("font_size", 14)
	desc.add_theme_color_override("font_color", Palette.CREAM if done else Palette.GREY)
	desc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(desc)
	return b


func _on_back() -> void:
	back_to_main()
