class_name LevelBase
extends Node2D
## Shared level runtime: backdrops, world bounds, camera, hero spawn, HUD, pause, pits,
## checkpoints, the collect goal, the exit and the win/lose flow.
## Levels extend this script and override _configure(), _build_world(), _after_ready(),
## _tick(delta), _on_collect(kind) and _check_achievements(stats).

const PLAYER_SCENE := preload("res://Player/Player.tscn")

var level_index := 0
var level_title := "Level"
var target_count := 10
var collect_kind := "orb"
var world_size := Vector2(4000.0, 700.0)
var spawn_point := Vector2(120.0, 560.0)
var camera_top := -120.0
var camera_bottom := 700.0
var rim_color := Color.WHITE
var backdrops: Array = []
var ground_tex_path := ""
var ground_scale := 0.5
var ground_top_overlap := 8.0
var ground_edge_color := Color("#160a0e")
var ground_layer: GroundLayer
var checkpoints: Array = []
var failed_reason := ""
var ground_y := 560.0
var chase_factor := 1.0

var player: Blob
var hud: HUD
var exit_portal: ExitPortal
var collected := 0
var hits_taken := 0
var time_elapsed := 0.0
var finished := false
var dead := false
var checkpoint := Vector2.ZERO
var _cp_passed: Array = []
var _cp_flags: Dictionary = {}
var _pending_awards: Array = []
var _pause: PauseMenu
var _result: ResultPanel
var _msg_cd := 0.0


func _ready() -> void:
	add_to_group("level")
	_configure()
	checkpoint = spawn_point
	_make_backdrops()
	_build_world()
	_build_checkpoint_flags()
	_spawn_player()
	hud = HUD.new()
	add_child(hud)
	hud.setup(self)
	hud.set_count_icon(_collect_icon())
	_pause = PauseMenu.new()
	add_child(_pause)
	_pause.setup(self)
	_result = ResultPanel.new()
	add_child(_result)
	_result.setup(self)
	Sfx.music(Global.LEVELS[level_index].music)
	hud.banner(level_title)
	_after_ready()


# ---------------------------------------------------------------- hooks for subclasses
func _configure() -> void:
	pass


func _build_world() -> void:
	pass


func _after_ready() -> void:
	pass


func _tick(_delta: float) -> void:
	pass


func _on_collect(_kind: String) -> void:
	pass


## Call award(id) for achievements earned in this run.
func _check_achievements(_stats: Dictionary) -> void:
	pass


func _collect_icon() -> String:
	return Pickup.KINDS[collect_kind]["png"] if Pickup.KINDS.has(collect_kind) else ""


# ---------------------------------------------------------------- world building
func add_backdrop(tex_path: String, scale_factor := 0.5, parallax := 0.42, top_y := 0.0,
		fill := Color("#1a0a12"), parallax_y := 1.0, ref_y := 460.0, paint_fill := true) -> void:
	backdrops.append({
		"tex": tex_path, "scale": scale_factor, "parallax": parallax, "parallax_y": parallax_y,
		"y": top_y, "ref_y": ref_y, "fill": fill, "paint_fill": paint_fill,
	})


## Builds solid ground colliders, matching cut-out ground artwork, and pit triggers in every gap.
func set_ground_segments(segs: Array) -> void:
	for s in segs:
		var x0: float = s.x
		var x1: float = s.y
		add_platform(Rect2(x0, ground_y, x1 - x0, 80.0))
	for i in range(segs.size() - 1):
		var gap_l: float = segs[i].y + 8.0
		var gap_r: float = segs[i + 1].x - 8.0
		if gap_r > gap_l:
			add_pit(Rect2(gap_l, ground_y + 42.0, gap_r - gap_l, 220.0))
	if ground_tex_path != "":
		ground_layer = GroundLayer.new()
		ground_layer.texture = load(ground_tex_path)
		ground_layer.scale_factor = ground_scale
		ground_layer.ground_y = ground_y
		ground_layer.top_overlap = ground_top_overlap
		ground_layer.segments = segs
		ground_layer.edge_color = ground_edge_color
		ground_layer.rim_color = rim_color
		ground_layer.world_left = -100.0
		ground_layer.world_right = world_size.x + 100.0
		add_child(ground_layer)


func add_moving_platform(rect: Rect2, tex_path: String, path: PackedVector2Array, speed := 55.0,
		one_way := true) -> Platform:
	var p := add_platform(rect, tex_path, one_way)
	p.set_path(path, speed)
	return p


func add_crumble_platform(rect: Rect2, tex_path: String, one_way := true) -> CrumblePlatform:
	var p := CrumblePlatform.new()
	p.setup(rect, tex_path, one_way)
	add_child(p)
	return p


func add_bounce_pad(pos: Vector2, theme_id := "velvet", power := -660.0) -> BouncePad:
	var bp := BouncePad.new()
	bp.setup(pos, theme_id, power)
	add_child(bp)
	return bp


func set_atmosphere(kind: String) -> LevelAtmosphere:
	var atm := LevelAtmosphere.new()
	atm.setup(kind)
	add_child(atm)
	return atm


func _build_checkpoint_flags() -> void:
	for cp in checkpoints:
		var flag := CheckpointFlag.new()
		flag.setup(Vector2(cp.x, ground_y), rim_color)
		add_child(flag)
		_cp_flags[cp] = flag


func add_platform(rect: Rect2, tex_path := "", one_way := false) -> Platform:
	var p := Platform.new()
	p.setup(rect, tex_path, one_way)
	add_child(p)
	return p


func add_pit(rect: Rect2) -> void:
	var a := Area2D.new()
	a.collision_layer = 0
	a.collision_mask = 2
	a.position = rect.position + rect.size * 0.5
	var cs := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	cs.shape = shape
	a.add_child(cs)
	a.body_entered.connect(_on_pit_entered)
	add_child(a)


func add_pickup(kind: String, pos: Vector2) -> Pickup:
	var p := Pickup.make(kind, pos)
	add_child(p)
	return p


func add_exit(pos: Vector2) -> ExitPortal:
	exit_portal = ExitPortal.new()
	exit_portal.position = pos
	add_child(exit_portal)
	exit_portal.entered.connect(_on_exit_entered)
	return exit_portal


func _make_backdrops() -> void:
	for i in backdrops.size():
		var b: Dictionary = backdrops[i]
		var bd := Backdrop.new()
		bd.texture = load(b["tex"])
		bd.scale_factor = float(b["scale"])
		bd.parallax = float(b["parallax"])
		bd.parallax_y = float(b["parallax_y"])
		bd.top_y = float(b["y"])
		bd.ref_y = float(b["ref_y"])
		bd.fill_color = b["fill"]
		bd.paint_fill = bool(b["paint_fill"])
		bd.z_index = -20 + i
		add_child(bd)
	# Invisible world boundaries so hero cannot run out of bounds
	add_platform(Rect2(-48.0, camera_top - 400.0, 48.0, 1400.0))
	add_platform(Rect2(world_size.x, camera_top - 400.0, 48.0, 1400.0))


func _spawn_player() -> void:
	player = PLAYER_SCENE.instantiate() as Blob
	player.position = spawn_point
	player.z_index = 5
	add_child(player)
	player.set_camera_limits(Rect2(Vector2(0.0, camera_top), Vector2(world_size.x, camera_bottom - camera_top)))
	player.set_rim(rim_color)
	player.hit_taken.connect(_on_hit_taken)
	player.died.connect(_on_player_died)
	player.death_finished.connect(_on_death_finished)


# ---------------------------------------------------------------- per-frame
func _process(delta: float) -> void:
	if finished or dead:
		return
	time_elapsed += delta
	_msg_cd = maxf(_msg_cd - delta, 0.0)
	_update_checkpoints()
	if exit_portal != null:
		exit_portal.set_open(collected >= target_count)
	_tick(delta)


func _update_checkpoints() -> void:
	for cp in checkpoints:
		if not _cp_passed.has(cp) and player.global_position.x >= cp.x:
			_cp_passed.append(cp)
			checkpoint = cp
			if _cp_flags.has(cp):
				(_cp_flags[cp] as CheckpointFlag).activate()
			hud.message("Checkpoint reached!")


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not finished and not dead:
		_pause.toggle()
		get_viewport().set_input_as_handled()


# ---------------------------------------------------------------- gameplay events
func collect(kind: String, pos: Vector2) -> void:
	if kind == "heart":
		if player != null and player.heal(1):
			hud.refresh_hearts()
			Fx.popup_text(self, pos, "+1 HEART", Color("#ff7a8a"))
		else:
			Fx.popup_text(self, pos, "FULL HP", Palette.GOLD_LIGHT)
		_on_collect(kind)
		return
	if kind == collect_kind:
		collected += 1
		hud.refresh_counter()
		Fx.popup_text(self, pos, "+1", Palette.GOLD_LIGHT)
	_on_collect(kind)


func hurt(from_x: float, power := 1.0) -> void:
	if finished or dead or player == null:
		return
	player.take_hit(from_x, power)


func shake(amount: float) -> void:
	if player != null:
		player.add_shake(amount)


func hitstop(duration: float, time_scale := 0.06) -> void:
	Engine.time_scale = time_scale
	await get_tree().create_timer(duration, true, false, true).timeout
	Engine.time_scale = 1.0


func award(id: String) -> void:
	if Global.unlock_achievement(id):
		_pending_awards.append(id)


func _on_hit_taken(_health_left: int) -> void:
	hits_taken += 1
	hud.refresh_hearts()
	hitstop(0.07)
	Fx.popup_text(self, player.global_position + Vector2(0.0, -48.0), "OUCH", Color("#ff6a5a"))


func _on_pit_entered(body: Node2D) -> void:
	if body != player or finished or dead:
		return
	if player.health <= 1:
		failed_reason = "You fell into the abyss."
		player.kill()
		return
	player.take_hit(player.global_position.x, 0.0)
	player.global_position = checkpoint
	player.velocity = Vector2.ZERO


func _on_exit_entered() -> void:
	if finished or dead:
		return
	if collected >= target_count:
		complete()
	elif _msg_cd <= 0.0:
		_msg_cd = 2.0
		hud.message("Collect %d more to open the way" % (target_count - collected))


func _on_player_died() -> void:
	dead = true
	if failed_reason == "":
		failed_reason = "The hero was overwhelmed."


func _on_death_finished() -> void:
	_result.open_fail(failed_reason)


## Call from a subclass when the level's fail condition is met (e.g. the fire catches the hero).
func fail(reason: String) -> void:
	if finished or dead:
		return
	failed_reason = reason
	player.kill()


func complete() -> void:
	if finished or dead:
		return
	finished = true
	player.locked = true
	var stats := {
		"time": snappedf(time_elapsed, 0.01),
		"hits": hits_taken,
		"collected": collected,
		"target": target_count,
		"shots": player.shots_fired,
		"level": level_index,
	}
	_check_achievements(stats)
	var newly: Array = Global.complete_level(level_index, stats)
	for id in _pending_awards:
		if not newly.has(id):
			newly.append(id)
	Sfx.play("level_complete")
	for i in 8:
		Fx.sparkle(self, player.global_position + Vector2(randf_range(-44, 44), randf_range(-64, 0)))
	hitstop(1.0, 0.35)
	await get_tree().create_timer(1.1, true, false, true).timeout
	_result.open_win(stats, newly)


# ---------------------------------------------------------------- navigation
func restart_level() -> void:
	Engine.time_scale = 1.0
	get_tree().paused = false
	Transition.change_scene(scene_file_path)


func goto_select() -> void:
	Engine.time_scale = 1.0
	get_tree().paused = false
	Transition.change_scene("res://Main/LevelSelect.tscn")


func goto_god_mode() -> void:
	Engine.time_scale = 1.0
	get_tree().paused = false
	Transition.change_scene(Global.GOD_MODE_SCENE)
