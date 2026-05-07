extends CanvasLayer

func _ready():
	$Panel/VBoxContainer/ResumeButton.connect("pressed", Callable(self, "_on_resume_pressed"))
	$Panel/VBoxContainer/ExitButton.connect("pressed", Callable(self, "_on_exit_pressed"))
	hide()

func _on_resume_pressed():
	get_tree().paused = false
	hide()

func _on_exit_pressed():
	get_tree().paused = false
	get_tree().change_scene_to_file("res://Main/MainMenu.tscn")

func toggle_pause():
	if visible:
		get_tree().paused = false
		hide()
	else:
		get_tree().paused = true
		show()
