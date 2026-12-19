extends Node
## Global progress, settings, difficulty and save data (autoload "Global").

const SAVE_PATH := "user://spectrum_save.json"
const GOD_MODE_SCENE := "res://Level/GodMode/SpectrumSanctum.tscn"

const LEVELS := [
	{"id": "red", "name": "Opera Inferno", "scene": "res://Level/Red/OperaInferno.tscn", "music": "red"},
	{"id": "orange", "name": "Witchfire Woods", "scene": "res://Level/Orange/Witchburn.tscn", "music": "orange"},
	{"id": "yellow", "name": "Tempest Plains", "scene": "res://Level/Yellow/TempestPlains.tscn", "music": "yellow"},
	{"id": "green", "name": "Swarm Run", "scene": "res://Level/Green/SwarmRun.tscn", "music": "green"},
	{"id": "blue", "name": "Skybound Assault", "scene": "res://Level/Blue/SkyboundAssault.tscn", "music": "blue"},
	{"id": "indigo", "name": "Echo Abyss", "scene": "res://Level/Indigo/EchoAbyss.tscn", "music": "indigo"},
	{"id": "violet", "name": "Final Spectrum", "scene": "res://Level/Violet/FinalSpectrum.tscn", "music": "violet"},
]

const DIFFICULTIES := {
	"Easy": {"max_hits": 3, "speed": 0.9, "density": 0.8, "chase": 0.85,
		"desc": "Slower pace, fewer enemies, three hits."},
	"Medium": {"max_hits": 2, "speed": 1.0, "density": 1.0, "chase": 1.0,
		"desc": "Moderate speed, more obstacles, two hits."},
	"Hard": {"max_hits": 1, "speed": 1.12, "density": 1.3, "chase": 1.2,
		"desc": "Fast and dense, a single hit ends the run."},
}
const DIFFICULTY_ORDER := ["Easy", "Medium", "Hard"]

const ACHIEVEMENTS := [
	{"id": "fireproof", "name": "Fireproof", "desc": "Survive the Witchfire chase without using an extinguisher.", "icon": "medal_fireproof"},
	{"id": "dog_whisperer", "name": "Dog Whisperer", "desc": "Complete Opera Inferno without taking damage.", "icon": "medal_dog"},
	{"id": "storm_surfer", "name": "Storm Surfer", "desc": "Outrun the giant tornado without being hit.", "icon": "medal_storm"},
	{"id": "bug_buster", "name": "Bug Buster", "desc": "Finish Swarm Run without using bug spray.", "icon": "medal_bug"},
	{"id": "ace_pilot", "name": "Ace Pilot", "desc": "Defeat the Blue boss without missing a shot.", "icon": "medal_ace"},
	{"id": "spectrum_master", "name": "Spectrum Master", "desc": "Collect all seven colors and unlock God Mode.", "icon": "medal_spectrum"},
]

var settings := {"music": 0.8, "sfx": 0.9, "fullscreen": false, "shake": true}
var unlocked_levels := 1
var essences: Array = []
var completed: Dictionary = {}
var achievements: Dictionary = {}
var best: Dictionary = {}
var difficulty := "Easy"
var difficulties_cleared: Array = []
var ui_theme: Theme


func _ready() -> void:
	_ensure_action("jump", [KEY_SPACE, KEY_Z, KEY_W])
	_ensure_action("shoot", [KEY_X, KEY_K, KEY_J])
	_ensure_action("ui_left", [KEY_A])
	_ensure_action("ui_right", [KEY_D])
	ui_theme = ThemeBuilder.build()
	get_tree().root.theme = ui_theme
	load_game()
	apply_settings()


func _ensure_action(action: StringName, keys: Array) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	for k in keys:
		var ev := InputEventKey.new()
		ev.physical_keycode = k
		if not InputMap.action_has_event(action, ev):
			InputMap.action_add_event(action, ev)


func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


func save_game() -> void:
	var data := {
		"settings": settings,
		"unlocked_levels": unlocked_levels,
		"essences": essences,
		"completed": completed,
		"achievements": achievements,
		"best": best,
		"difficulty": difficulty,
		"difficulties_cleared": difficulties_cleared,
	}
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data, "\t"))


func load_game() -> bool:
	if not has_save():
		return false
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	if not (parsed is Dictionary):
		return false
	settings.merge(parsed.get("settings", {}), true)
	unlocked_levels = int(parsed.get("unlocked_levels", 1))
	essences = parsed.get("essences", [])
	completed = parsed.get("completed", {})
	achievements = parsed.get("achievements", {})
	best = parsed.get("best", {})
	difficulty = str(parsed.get("difficulty", "Easy"))
	difficulties_cleared = parsed.get("difficulties_cleared", [])
	return true


## Starts a fresh run: resets levels and essences, keeps achievements and cleared difficulties.
func new_game() -> void:
	unlocked_levels = 1
	essences = []
	completed = {}
	best = {}
	save_game()


func reset_everything() -> void:
	settings = {"music": 0.8, "sfx": 0.9, "fullscreen": false, "shake": true}
	unlocked_levels = 1
	essences = []
	completed = {}
	achievements = {}
	best = {}
	difficulty = "Easy"
	difficulties_cleared = []
	save_game()
	apply_settings()


func set_difficulty(name: String) -> void:
	if DIFFICULTIES.has(name):
		difficulty = name
		save_game()


func difficulty_params() -> Dictionary:
	return DIFFICULTIES[difficulty]


func difficulty_unlocked(name: String) -> bool:
	var idx := DIFFICULTY_ORDER.find(name)
	return idx <= 0 or difficulties_cleared.has(DIFFICULTY_ORDER[idx - 1])


func level_unlocked(index: int) -> bool:
	return index < unlocked_levels


func is_completed(index: int) -> bool:
	return completed.has(LEVELS[index].id)


func has_essence(level_id: String) -> bool:
	return essences.has(level_id)


func god_mode_unlocked() -> bool:
	return essences.size() >= LEVELS.size()


func unlock_achievement(id: String) -> bool:
	if achievements.has(id):
		return false
	achievements[id] = true
	save_game()
	return true


func is_achievement_unlocked(id: String) -> bool:
	return achievements.has(id)


## Records a cleared level and returns the ids of achievements unlocked by the clear.
func complete_level(index: int, stats: Dictionary) -> Array:
	var id: String = LEVELS[index].id
	completed[id] = true
	if not essences.has(id):
		essences.append(id)
	unlocked_levels = max(unlocked_levels, index + 2)
	var prev: Dictionary = best.get(id, {})
	if prev.is_empty() or float(stats.get("time", 1e9)) < float(prev.get("time", 1e9)):
		best[id] = stats
	var newly: Array = []
	if god_mode_unlocked() and unlock_achievement("spectrum_master"):
		newly.append("spectrum_master")
	if completed.size() >= LEVELS.size() and not difficulties_cleared.has(difficulty):
		difficulties_cleared.append(difficulty)
	save_game()
	return newly


func apply_settings() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if settings.fullscreen
		else DisplayServer.WINDOW_MODE_WINDOWED)
	Sfx.apply_volumes()
