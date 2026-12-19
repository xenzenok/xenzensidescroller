extends MenuBase
## Main menu: start, load, achievements, settings, God Mode (after the full spectrum) and exit.

var _list: VBoxContainer
var _confirm: PanelContainer


func _ready() -> void:
	super._ready()
	var logo := TextureRect.new()
	logo.texture = SpriteKit.texture("res://Main/logo.png")
	logo.position = Vector2(391, 22)
	logo.size = Vector2(370, 128)
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(logo)

	_list = VBoxContainer.new()
	_list.position = Vector2(426, 190)
	_list.add_theme_constant_override("separation", 10)
	add_child(_list)
	_list.add_child(make_button("Start Game", _on_start))
	_list.add_child(make_button("Load Game", _on_load, 300.0, Global.has_save()))
	_list.add_child(make_button("Achievements", func() -> void: go("res://Main/Achievements.tscn")))
	_list.add_child(make_button("Settings", func() -> void: go("res://Main/Settings.tscn")))
	if Global.god_mode_unlocked():
		_list.add_child(make_button("God Mode", func() -> void: Transition.change_scene(Global.GOD_MODE_SCENE)))
	_list.add_child(make_button("Exit", func() -> void: get_tree().quit()))
	_list.get_child(0).grab_focus()
	Sfx.music("menu")


func _on_start() -> void:
	if Global.completed.size() > 0 or Global.essences.size() > 0:
		_ask("Start a new game? Level progress and essences will be reset.", _start_new)
	else:
		go("res://Main/DifficultyMenu.tscn")


func _start_new() -> void:
	Global.new_game()
	go("res://Main/DifficultyMenu.tscn")


func _on_load() -> void:
	if Global.has_save():
		go("res://Main/LevelSelect.tscn")


func _ask(message: String, on_yes: Callable) -> void:
	_list.visible = false
	_confirm = PanelContainer.new()
	_confirm.position = Vector2(386, 214)
	_confirm.custom_minimum_size = Vector2(380, 0)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	_confirm.add_child(v)
	var text := Label.new()
	text.text = message
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.custom_minimum_size = Vector2(340, 0)
	v.add_child(text)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 14)
	v.add_child(row)
	row.add_child(make_button("Yes", on_yes, 140.0))
	var no := make_button("No", _close_ask, 140.0)
	row.add_child(no)
	add_child(_confirm)
	no.grab_focus()


func _close_ask() -> void:
	if _confirm != null:
		_confirm.queue_free()
		_confirm = null
	_list.visible = true
	_list.get_child(0).grab_focus()


func _on_back() -> void:
	if _confirm != null:
		_close_ask()
