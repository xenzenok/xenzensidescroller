class_name HUD
extends CanvasLayer
## In-level HUD: hit points, essence gems, collect counter, progress track, banner, messages,
## power-up timers and boss bar. Positions are in screen pixels (1152 x 648 base).

const GEM_IDS := ["red", "orange", "yellow", "green", "blue", "indigo", "violet"]

var level: LevelBase
var _hearts: Array[TextureRect] = []
var _gems: Array[TextureRect] = []
var _count: Label
var _count_icon: TextureRect
var _progress: ProgressBar
var _banner: PanelContainer
var _banner_label: Label
var _msg: Label
var _msg_tween: Tween
var _boss_box: VBoxContainer
var _boss_label: Label
var _boss_bar: ProgressBar
var _power_box: VBoxContainer
var _power_rows := {}
var _tex_full: Texture2D
var _tex_empty: Texture2D
var _t := 0.0


func _make_plate(pos: Vector2) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.position = pos
	panel.add_theme_stylebox_override("panel", ThemeBuilder._box("res://UI/panel_dark.png", 10.0, 6.0))
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return panel


func setup(lvl: LevelBase) -> void:
	level = lvl
	layer = 10
	var root := Control.new()
	root.theme = Global.ui_theme
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	_tex_full = SpriteKit.texture("res://UI/heart_full.png")
	_tex_empty = SpriteKit.texture("res://UI/heart_empty.png")

	var hearts_plate := _make_plate(Vector2(14, 12))
	root.add_child(hearts_plate)
	var hearts := HBoxContainer.new()
	hearts.add_theme_constant_override("separation", 6)
	hearts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hearts_plate.add_child(hearts)
	for i in level.player.max_hits:
		var tr := TextureRect.new()
		tr.texture = _tex_full
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hearts.add_child(tr)
		_hearts.append(tr)

	var gems_plate := _make_plate(Vector2(1152 - 14 - 196, 12))
	root.add_child(gems_plate)
	var gems := HBoxContainer.new()
	gems.add_theme_constant_override("separation", 5)
	gems.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gems_plate.add_child(gems)
	for i in GEM_IDS.size():
		var g := TextureRect.new()
		g.texture = SpriteKit.texture("res://UI/gem_%s.png" % GEM_IDS[i])
		g.mouse_filter = Control.MOUSE_FILTER_IGNORE
		g.modulate = Color(1, 1, 1, 1) if Global.has_essence(GEM_IDS[i]) else Color(1, 1, 1, 0.28)
		gems.add_child(g)
		_gems.append(g)

	var counter_plate := _make_plate(Vector2(14, 586))
	root.add_child(counter_plate)
	var counter := HBoxContainer.new()
	counter.add_theme_constant_override("separation", 8)
	counter.alignment = BoxContainer.ALIGNMENT_CENTER
	counter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	counter_plate.add_child(counter)
	_count_icon = TextureRect.new()
	_count_icon.custom_minimum_size = Vector2(28, 28)
	_count_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_count_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_count_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	counter.add_child(_count_icon)
	_count = Label.new()
	_count.add_theme_font_size_override("font_size", 22)
	counter.add_child(_count)
	refresh_counter()

	_progress = ProgressBar.new()
	_progress.position = Vector2(396, 616)
	_progress.size = Vector2(360, 16)
	_progress.custom_minimum_size = Vector2(360, 16)
	_progress.show_percentage = false
	_progress.max_value = 1.0
	_progress.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_progress)

	_banner = PanelContainer.new()
	_banner.custom_minimum_size = Vector2(360, 44)
	_banner.position = Vector2((1152 - 360) * 0.5, -80)
	_banner.add_theme_stylebox_override("panel", ThemeBuilder._box("res://UI/banner.png", 20.0, 6.0))
	_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_banner)
	_banner_label = Label.new()
	_banner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner_label.add_theme_font_size_override("font_size", 24)
	_banner.add_child(_banner_label)

	_msg = Label.new()
	_msg.position = Vector2(0, 520)
	_msg.size = Vector2(1152, 30)
	_msg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_msg.add_theme_font_size_override("font_size", 24)
	_msg.modulate.a = 0.0
	_msg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_msg)

	_boss_box = VBoxContainer.new()
	_boss_box.position = Vector2(396, 86)
	_boss_box.size = Vector2(360, 44)
	_boss_box.visible = false
	_boss_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_boss_box)
	_boss_label = Label.new()
	_boss_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_boss_box.add_child(_boss_label)
	_boss_bar = ProgressBar.new()
	_boss_bar.custom_minimum_size = Vector2(360, 18)
	_boss_bar.show_percentage = false
	_boss_bar.max_value = 1.0
	_boss_box.add_child(_boss_bar)

	_power_box = VBoxContainer.new()
	_power_box.position = Vector2(1152 - 14 - 140, 56)
	_power_box.add_theme_constant_override("separation", 6)
	_power_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_power_box)


func _process(delta: float) -> void:
	_t += delta
	if level == null or _gems.is_empty():
		return
	var cur: int = level.level_index
	for i in _gems.size():
		var g := _gems[i]
		if i == cur:
			var s := 1.0 + 0.1 * sin(_t * 5.0)
			g.scale = Vector2(s, s)
			g.pivot_offset = g.size * 0.5
		else:
			g.scale = Vector2.ONE
	if level.player != null and level.world_size.x > 0.0:
		_progress.value = clampf(level.player.global_position.x / level.world_size.x, 0.0, 1.0)


func refresh_hearts() -> void:
	var hp: int = level.player.health
	for i in _hearts.size():
		var alive := i < hp
		_hearts[i].texture = _tex_full if alive else _tex_empty
		if not alive:
			var tw := _hearts[i].create_tween()
			tw.tween_property(_hearts[i], "scale", Vector2(1.5, 1.5), 0.12)
			tw.tween_property(_hearts[i], "scale", Vector2.ONE, 0.18)


func refresh_counter() -> void:
	_count.text = "%d / %d" % [level.collected, level.target_count]
	_count.add_theme_color_override("font_color", Palette.GOLD_LIGHT if level.collected >= level.target_count
		else Palette.CREAM)


func set_count_icon(png: String) -> void:
	if png == "":
		return
	_count_icon.texture = SpriteKit.first_frame(png)


func banner(text: String) -> void:
	_banner_label.text = text
	var tw := create_tween()
	tw.tween_property(_banner, "position:y", 18.0, 0.45).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	tw.tween_interval(2.2)
	tw.tween_property(_banner, "position:y", -80.0, 0.35).set_ease(Tween.EASE_IN)


func message(text: String, duration := 1.8) -> void:
	_msg.text = text
	if _msg_tween != null and _msg_tween.is_valid():
		_msg_tween.kill()
	_msg_tween = create_tween()
	_msg_tween.tween_property(_msg, "modulate:a", 1.0, 0.12)
	_msg_tween.tween_interval(duration)
	_msg_tween.tween_property(_msg, "modulate:a", 0.0, 0.4)


func set_powerup(id: String, icon_png: String, remaining: float, total: float) -> void:
	if not _power_rows.has(id):
		var plate := _make_plate(Vector2.ZERO)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var icon := TextureRect.new()
		icon.texture = SpriteKit.first_frame(icon_png)
		icon.custom_minimum_size = Vector2(24, 24)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(icon)
		var bar := ProgressBar.new()
		bar.custom_minimum_size = Vector2(86, 14)
		bar.show_percentage = false
		bar.max_value = 1.0
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(bar)
		plate.add_child(row)
		_power_box.add_child(plate)
		_power_rows[id] = {"bar": bar, "plate": plate}
	var b: ProgressBar = _power_rows[id]["bar"]
	b.value = clampf(remaining / maxf(total, 0.001), 0.0, 1.0)


func clear_powerup(id: String) -> void:
	if _power_rows.has(id):
		var plate: Node = _power_rows[id]["plate"]
		plate.queue_free()
		_power_rows.erase(id)


func set_boss(title: String, hp: float, max_hp: float) -> void:
	_boss_box.visible = true
	_boss_label.text = title
	_boss_bar.value = clampf(hp / maxf(max_hp, 0.001), 0.0, 1.0)


func hide_boss() -> void:
	_boss_box.visible = false
