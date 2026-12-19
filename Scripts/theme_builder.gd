class_name ThemeBuilder
extends RefCounted
## Builds the project-wide pixel UI theme from the gilded UI sprites in UI/.

static func _box(png: String, pad_x := 12.0, pad_y := 6.0) -> StyleBox:
	var n := SpriteKit.nine(png)
	if n.texture == null:
		return StyleBoxEmpty.new()
	var sb := StyleBoxTexture.new()
	sb.texture = n.texture
	sb.texture_margin_left = n.left
	sb.texture_margin_right = n.right
	sb.texture_margin_top = n.top
	sb.texture_margin_bottom = n.bottom
	sb.content_margin_left = pad_x
	sb.content_margin_right = pad_x
	sb.content_margin_top = pad_y
	sb.content_margin_bottom = pad_y
	return sb


static func build() -> Theme:
	var t := Theme.new()
	var font := load("res://Main/UI/PixelOperator.ttf") as Font
	if font != null:
		t.default_font = font
	t.default_font_size = 16

	t.set_color("font_color", "Label", Palette.CREAM)
	t.set_color("font_outline_color", "Label", Palette.INK)
	t.set_constant("outline_size", "Label", 2)

	t.set_stylebox("normal", "Button", _box("res://UI/button_normal.png"))
	t.set_stylebox("hover", "Button", _box("res://UI/button_hover.png"))
	t.set_stylebox("focus", "Button", _box("res://UI/button_hover.png"))
	t.set_stylebox("pressed", "Button", _box("res://UI/button_pressed.png"))
	t.set_stylebox("disabled", "Button", _box("res://UI/button_disabled.png"))
	t.set_color("font_color", "Button", Palette.CREAM)
	t.set_color("font_hover_color", "Button", Palette.GOLD_LIGHT)
	t.set_color("font_focus_color", "Button", Palette.GOLD_LIGHT)
	t.set_color("font_pressed_color", "Button", Palette.GOLD)
	t.set_color("font_disabled_color", "Button", Palette.GREY)
	t.set_color("font_outline_color", "Button", Palette.INK)
	t.set_constant("outline_size", "Button", 2)
	t.set_font_size("font_size", "Button", 16)

	t.set_stylebox("panel", "Panel", _box("res://UI/panel_gold.png", 14.0, 10.0))
	t.set_stylebox("panel", "PanelContainer", _box("res://UI/panel_gold.png", 14.0, 10.0))

	t.set_stylebox("background", "ProgressBar", _box("res://UI/progress_track.png", 0.0, 0.0))
	t.set_stylebox("fill", "ProgressBar", _box("res://UI/progress_fill.png", 0.0, 0.0))

	t.set_stylebox("slider", "HSlider", _box("res://UI/slider_track.png", 0.0, 0.0))
	t.set_stylebox("grabber_area", "HSlider", _box("res://UI/progress_fill.png", 0.0, 0.0))
	t.set_stylebox("grabber_area_highlight", "HSlider", _box("res://UI/progress_fill.png", 0.0, 0.0))
	var grab := SpriteKit.texture("res://UI/slider_grab.png")
	if grab != null:
		t.set_icon("grabber", "HSlider", grab)
		t.set_icon("grabber_highlight", "HSlider", grab)
	return t
