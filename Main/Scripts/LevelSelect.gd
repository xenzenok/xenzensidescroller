extends MenuBase
## Level select: the spectrum path. Levels unlock in order; God Mode appears once all seven are cleared.

const POS := [Vector2(150, 296), Vector2(298, 258), Vector2(446, 232), Vector2(594, 244),
	Vector2(742, 284), Vector2(890, 326), Vector2(1038, 296)]
const COLORS := ["red", "orange", "yellow", "green", "blue", "indigo", "violet"]
const DESCS := [
	"Piano dogs rain notes. Catch the red ones, dodge the blue, and outrun the pack at the end.",
	"Witches hurl fire. Stay ahead of the wall of flame and collect the orbs.",
	"Gusts shove you off ledges. Shoot the twisters and outrun the giant tornado.",
	"Seeds on the floor, a swarm on your heels. Bug spray buys a moment.",
	"Fly the skies, shoot down the sky enemies, then bring down the fortress.",
	"Swim through the dark. Light the lanterns in order to open the gates.",
	"Every mechanic returns in the dream. Gather the violet fragments.",
]

var _name_label: Label
var _desc_label: Label
var _state_label: Label


class PathLine extends Node2D:
	var points: Array = []

	func _draw() -> void:
		for i in range(points.size() - 1):
			var a: Vector2 = points[i]
			var b: Vector2 = points[i + 1]
			var steps := 12
			for s in steps:
				if s % 2 == 0:
					draw_line(a.lerp(b, float(s) / steps), a.lerp(b, float(s + 1) / steps),
						Color(1.0, 0.88, 0.5, 0.55), 2.0)


func _ready() -> void:
	super._ready()
	make_title("Choose a Level", 28.0)
	var path := PathLine.new()
	path.points = POS
	add_child(path)

	var first := -1
	var first_btn: Button = null
	for i in Global.LEVELS.size():
		var unlocked := Global.level_unlocked(i)
		var b := Button.new()
		b.flat = true
		b.focus_mode = Control.FOCUS_ALL
		var medal := "res://UI/level_medal_%s.png" % COLORS[i] if unlocked else "res://UI/level_medal_locked.png"
		b.icon = SpriteKit.texture(medal)
		b.expand_icon = true
		b.custom_minimum_size = Vector2(64, 64)
		b.size = Vector2(64, 64)
		b.position = POS[i] - Vector2(32, 32)
		b.disabled = not unlocked
		b.pressed.connect(_on_level.bind(i))
		b.focus_entered.connect(_show.bind(i))
		b.mouse_entered.connect(func() -> void:
			if not b.disabled:
				b.grab_focus())
		add_child(b)
		var nm := Label.new()
		nm.text = Global.LEVELS[i].name
		nm.position = Vector2(POS[i].x - 74, POS[i].y + 34)
		nm.size = Vector2(148, 22)
		nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nm.add_theme_font_size_override("font_size", 14)
		nm.add_theme_color_override("font_color", Palette.CREAM if unlocked else Palette.GREY)
		nm.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(nm)
		if first < 0 and unlocked:
			first = i
			first_btn = b

	var card := PanelContainer.new()
	card.position = Vector2(186, 396)
	card.custom_minimum_size = Vector2(780, 132)
	card.add_theme_stylebox_override("panel", ThemeBuilder._box("res://UI/panel_dark.png", 18.0, 10.0))
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(card)
	var cv := VBoxContainer.new()
	cv.add_theme_constant_override("separation", 6)
	cv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(cv)
	_name_label = Label.new()
	_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name_label.add_theme_font_size_override("font_size", 28)
	_name_label.add_theme_color_override("font_color", Palette.GOLD_LIGHT)
	_name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cv.add_child(_name_label)
	_desc_label = Label.new()
	_desc_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_desc_label.add_theme_font_size_override("font_size", 16)
	_desc_label.add_theme_color_override("font_color", Palette.CREAM)
	_desc_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cv.add_child(_desc_label)
	_state_label = Label.new()
	_state_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_state_label.add_theme_font_size_override("font_size", 16)
	_state_label.add_theme_color_override("font_color", Palette.GOLD)
	_state_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cv.add_child(_state_label)

	var back := make_button("Back", _on_back, 200.0)
	back.position = Vector2(400, 552)
	add_child(back)
	if Global.god_mode_unlocked():
		var god := make_button("God Mode", func() -> void: Transition.change_scene(Global.GOD_MODE_SCENE), 200.0)
		god.position = Vector2(652, 552)
		add_child(god)
	if first_btn != null:
		first_btn.grab_focus()
		_show(first)


func _text_line(x: float, y: float, size: int, color: Color) -> Label:
	var l := Label.new()
	l.position = Vector2(x, y)
	l.size = Vector2(800, 30)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)
	return l


func _show(i: int) -> void:
	_name_label.text = Global.LEVELS[i].name
	_desc_label.text = DESCS[i]
	if not Global.level_unlocked(i):
		_state_label.text = "Locked. Clear the previous level to open it."
	elif Global.is_completed(i):
		_state_label.text = "Cleared. Replay it any time."
	else:
		_state_label.text = "Ready. Press ENTER to play."


func _on_level(i: int) -> void:
	Transition.change_scene(Global.LEVELS[i].scene)


func _on_back() -> void:
	back_to_main()
