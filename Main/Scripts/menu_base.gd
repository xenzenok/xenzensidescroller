class_name MenuBase
extends Control
## Shared menu look: sky backdrop with drifting gold motes, a pixel-blob cursor that follows the
## focused button, focus and press sounds, and a footer hint. Menus build their content in code.

var _cursor: AnimatedSprite2D
var _cursor_t := 0.0


func _ready() -> void:
	theme = Global.ui_theme
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_backdrop()
	_cursor = AnimatedSprite2D.new()
	SpriteKit.apply(_cursor, "res://UI/cursor_blob.png", "point")
	_cursor.visible = false
	add_child(_cursor)
	_footer()


func _process(delta: float) -> void:
	_cursor_t += delta
	var f := get_viewport().gui_get_focus_owner()
	if f is Button and is_ancestor_of(f) and f.is_visible_in_tree():
		var b := f as Button
		_cursor.visible = true
		_cursor.position = b.global_position - global_position + Vector2(-22.0,
			b.size.y * 0.5 + sin(_cursor_t * 6.0) * 2.0)
	else:
		_cursor.visible = false


func _build_backdrop(tex_path := "res://Main/bg.png") -> void:
	var bg := Sprite2D.new()
	bg.texture = SpriteKit.texture(tex_path)
	bg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	bg.position = Vector2(576.0, 324.0)
	bg.scale = Vector2(0.75, 0.75)
	bg.z_index = -10
	add_child(bg)
	var veil := ColorRect.new()
	veil.color = Color(0.05, 0.02, 0.08, 0.32)
	veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	veil.z_index = -9
	add_child(veil)
	var motes := MenuMotes.new()
	motes.z_index = -8
	add_child(motes)


func _footer() -> void:
	var bar := ColorRect.new()
	bar.color = Color(0.05, 0.02, 0.08, 0.65)
	bar.position = Vector2(0, 612)
	bar.size = Vector2(1152, 36)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bar)
	var l := Label.new()
	l.text = "UP / DOWN  select      ENTER  confirm      ESC  back"
	l.position = Vector2(0, 618)
	l.size = Vector2(1152, 24)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 16)
	l.add_theme_color_override("font_color", Palette.CREAM)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)


func make_title(text: String, y := 40.0) -> Label:
	var l := Label.new()
	l.text = text
	l.position = Vector2(0, y)
	l.size = Vector2(1152, 60)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 40)
	l.add_theme_color_override("font_color", Palette.GOLD_LIGHT)
	l.add_theme_color_override("font_outline_color", Palette.INK)
	l.add_theme_constant_override("outline_size", 4)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)
	return l


func make_button(text: String, on_press: Callable, width := 300.0, enabled := true) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(width, 44)
	b.focus_mode = Control.FOCUS_ALL
	b.disabled = not enabled
	b.pressed.connect(func() -> void:
		Sfx.play("menu_select")
		on_press.call())
	b.focus_entered.connect(func() -> void: Sfx.play("menu_move", -8.0))
	b.mouse_entered.connect(func() -> void:
		if not b.disabled:
			b.grab_focus())
	return b


func go(path: String) -> void:
	Transition.change_scene(path)


func back_to_main() -> void:
	go("res://Main/MainMenu.tscn")


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and has_method("_on_back"):
		Sfx.play("menu_back")
		call("_on_back")
		get_viewport().set_input_as_handled()
