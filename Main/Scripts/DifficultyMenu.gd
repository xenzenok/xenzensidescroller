extends Control

func _ready():
	$VBoxContainer/EasyButton.connect("pressed", Callable(self, "_on_easy_pressed"))
	$VBoxContainer/MediumButton.connect("pressed", Callable(self, "_on_medium_pressed"))
	$VBoxContainer/HardButton.connect("pressed", Callable(self, "_on_hard_pressed"))

func _on_easy_pressed():
	# Set difficulty to Easy (you can store this in a global or singleton later)
	print("Difficulty set to Easy")
	get_tree().change_scene_to_file("res://Main/LevelSelect.tscn")

func _on_medium_pressed():
	print("Difficulty set to Medium")
	get_tree().change_scene_to_file("res://Main/LevelSelect.tscn")

func _on_hard_pressed():
	print("Difficulty set to Hard")
	get_tree().change_scene_to_file("res://Main/LevelSelect.tscn")
