extends Control

func _ready():
	$GridContainer/Level1Button.connect("pressed", Callable(self, "_on_level1_pressed"))
	$GridContainer/Level2Button.connect("pressed", Callable(self, "_on_level2_pressed"))
	$GridContainer/Level3Button.connect("pressed", Callable(self, "_on_level3_pressed"))
	$GridContainer/Level4Button.connect("pressed", Callable(self, "_on_level4_pressed"))
	$GridContainer/Level5Button.connect("pressed", Callable(self, "_on_level5_pressed"))

func _on_level1_pressed():
	get_tree().change_scene_to_file("res://Level/Red/OperaInferno.tscn")

func _on_level2_pressed():
	get_tree().change_scene_to_file("res://Level/Orange/Witchburn.tscn")

func _on_level3_pressed():
	get_tree().change_scene_to_file("res://Levels/Level3.tscn")

func _on_level4_pressed():
	get_tree().change_scene_to_file("res://Levels/Level4.tscn")

func _on_level5_pressed():
	get_tree().change_scene_to_file("res://Levels/Level5.tscn")
