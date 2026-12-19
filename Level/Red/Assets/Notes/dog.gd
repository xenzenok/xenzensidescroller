class_name PianoDog
extends Node2D
## Dog at the piano. While the hero is near, it plays and rains notes (red = collect, blue = hurt).

var _spr: AnimatedSprite2D
var _level: LevelBase
var _cd := 1.4
var _range := 780.0
var _red_ratio := 0.6
var _count := 8


func _ready() -> void:
	_spr = AnimatedSprite2D.new()
	SpriteKit.apply(_spr, "res://Level/Red/Assets/demon_dog_play.png", "idle")
	add_child(_spr)
	_spr.animation_finished.connect(_on_animation_finished)
	_level = get_tree().get_first_node_in_group("level") as LevelBase
	var params := Global.difficulty_params()
	_red_ratio = 0.7 - 0.1 * float(params.density)
	_count = int(round(7.0 * float(params.density)))
	_cd = randf_range(0.5, 2.0)


func _process(delta: float) -> void:
	if _level == null or _level.player == null or _level.finished or _level.dead:
		return
	if absf(_level.player.global_position.x - global_position.x) > _range:
		return
	_cd -= delta
	if _cd <= 0.0:
		_cd = 4.6 / float(Global.difficulty_params().density)
		_play_wave()


func _play_wave() -> void:
	_spr.play("play")
	Sfx.play_jitter("note_spawn", -8.0, 1.0, 0.12)
	Fx.burst(get_parent(), global_position + Vector2(-12.0, -24.0), Color("#ff5a4a"), 6, 70.0, 0.45, 75.0, Vector2(0, -30))
	var player_pos := _level.player.global_position
	for i in _count:
		var kind := "red" if randf() < _red_ratio else "blue"
		var x := player_pos.x + randf_range(-250.0, 250.0)
		var y := player_pos.y - 330.0 - randf_range(0.0, 70.0)
		_level.add_child(Note.make(kind, Vector2(x, y), randf_range(100.0, 128.0)))


func _on_animation_finished() -> void:
	if _spr.animation == "play":
		_spr.play("idle")
