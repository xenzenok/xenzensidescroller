extends Control

func _ready():
	$VBoxContainer/StartButton.connect("pressed", Callable(self, "_on_start_pressed"))
	$VBoxContainer/LoadButton.connect("pressed", Callable(self, "_on_load_pressed"))
	$VBoxContainer/AchievementsButton.connect("pressed", Callable(self, "_on_achievements_pressed"))
	$VBoxContainer/SettingsButton.connect("pressed", Callable(self, "_on_settings_pressed"))
	$VBoxContainer/ExitButton.connect("pressed", Callable(self, "_on_exit_pressed"))

func _on_start_pressed():
	get_tree().change_scene_to_file("res://Main/DifficultyMenu.tscn")

func _on_load_pressed():
	# TODO: implement save/load system
	print("Load game pressed")

func _on_achievements_pressed():
	get_tree().change_scene_to_file("res://Main/Achievements.tscn")

func _on_settings_pressed():
	# TODO: implement settings menu
	print("Settings pressed")

func _on_exit_pressed():
	get_tree().quit()
