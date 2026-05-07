extends Node

# --- Core Game State ---
var difficulty: String = "Easy"
var unlocked_levels: int = 1
var current_level: int = 0

# --- Player Progress ---
var score: int = 0
var lives: int = 3
var achievements: Dictionary = {}

# --- Settings ---
var music_enabled: bool = true
var sfx_enabled: bool = true

# --- Methods ---
func set_difficulty(level: String):
	difficulty = level
	print("Difficulty set to: %s" % difficulty)

func unlock_next_level():
	if unlocked_levels < 5:   # adjust max levels
		unlocked_levels += 1
		print("Unlocked level %d" % unlocked_levels)

func reset_progress():
	unlocked_levels = 1
	score = 0
	lives = 3
	achievements.clear()
	print("Progress reset")

func add_achievement(name: String):
	achievements[name] = true
	print("Achievement unlocked: %s" % name)
