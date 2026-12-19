extends LevelBase
## Tempest Plains (7800px, 5-Act Storm Epic):
## Act 1 (0..1500): Gathering Squall — wind timing intro, courtyard twister, first canyon leap.
## Act 2 (1500..3050): The Wind Overpasses — updraft bounce vent to high ruined bridges (Heart #1).
## Act 3 (3050..4550): Eye of the Storm — crumbling sandstone ledges & vertical storm lift.
## Act 4 (4550..5950): Thunderhead Viaduct — twin tailwind canyons, shootable twister patrol & Heart #2.
## Act 5 (5950..7800): Giant Tornado Outrun — roaring vortex suction chase with 5 Umbrellas & clutch Heart #3!

const PLAT := "res://Level/Yellow/Assets/rubble_platform.png"

var tornado: Tornado
var chase_started := false
var umbrella_t := 0.0
var _hits_at_chase := 0
var _wind_amb: AudioStreamPlayer


func _configure() -> void:
	level_index = 2
	level_title = "Tempest Plains"
	target_count = 24
	collect_kind = "lightning"
	ground_y = 560.0
	world_size = Vector2(7800.0, 760.0)
	spawn_point = Vector2(120.0, 540.0)
	camera_top = 140.0
	camera_bottom = ground_y + 78.0
	rim_color = Color("#ffd848")
	ground_tex_path = "res://Level/Yellow/Assets/wasteland_ground.png"
	ground_edge_color = Color("#30220c")
	add_backdrop("res://Level/Yellow/Assets/wasteland_far.png", 0.5, 0.42, ground_y - 384.0, Color("#2a1a08"), 1.0, ground_y - 90.0)
	checkpoints = [Vector2(1820.0, 540.0), Vector2(3840.0, 540.0), Vector2(5860.0, 540.0)]


func _build_world() -> void:
	set_atmosphere("storm")

	set_ground_segments([
		Vector2(-300.0, 880.0),     # Act 1 courtyard
		Vector2(990.0, 1520.0),     # Act 1 -> Act 2 (110px canyon)
		Vector2(1800.0, 2480.0),    # Act 2 Overpass base (280px chasm)
		Vector2(2760.0, 3180.0),    # Act 3 approach (280px crumble canyon)
		Vector2(3540.0, 4240.0),    # Act 3 checkpoint (360px wind-lift chasm)
		Vector2(4360.0, 5020.0),    # Act 4 Thunderhead Viaduct (120px leap)
		Vector2(5380.0, 6220.0),    # Act 4 -> Act 5 Chase checkpoint (360px viaduct chasm)
		Vector2(6340.0, 6820.0),    # Act 5 tornado runway (120px leap)
		Vector2(7100.0, 8000.0),    # Act 5 final ridge (280px updraft vault)
	])

	# --- ACT 1: Gathering Squall ---
	for p in [Rect2(280, 492, 128, 16), Rect2(470, 430, 128, 16), Rect2(660, 488, 128, 16),
			Rect2(1090, 488, 128, 16), Rect2(1280, 426, 160, 16)]:
		add_platform(p, PLAT, true)
		add_pickup("lightning", Vector2(p.position.x + 64.0, p.position.y - 22.0))
	add_moving_platform(Rect2(1545, 500, 96, 16), PLAT, PackedVector2Array([Vector2.ZERO, Vector2(150, -30)]), 64.0, true)

	# --- ACT 2: Towering Ruined Overpasses (Heart #1 high on the overpass!) ---
	add_bounce_pad(Vector2(1920, ground_y), "wind", -660.0)
	for p in [Rect2(2020, 356, 160, 16), Rect2(2260, 316, 160, 16), Rect2(2520, 370, 160, 16)]:
		add_platform(p, PLAT, true)
		add_pickup("lightning", Vector2(p.position.x + 48.0, p.position.y - 22.0))
		add_pickup("lightning", Vector2(p.position.x + 112.0, p.position.y - 22.0))
	add_pickup("heart", Vector2(2340, 294))
	add_crumble_platform(Rect2(2515, 496, 64, 16), PLAT, true)
	add_crumble_platform(Rect2(2635, 466, 64, 16), PLAT, true)

	# --- ACT 3: Eye of the Storm ---
	for p in [Rect2(2840, 490, 128, 16), Rect2(3020, 426, 128, 16)]:
		add_platform(p, PLAT, true)
		add_pickup("lightning", Vector2(p.position.x + 64.0, p.position.y - 22.0))
	add_crumble_platform(Rect2(3210, 494, 64, 16), PLAT, true)
	add_moving_platform(Rect2(3315, 470, 96, 16), PLAT, PackedVector2Array([Vector2.ZERO, Vector2(130, -38)]), 68.0, true)
	add_platform(Rect2(3640, 488, 128, 16), PLAT, true)
	add_pickup("lightning", Vector2(3704, 466))

	# --- ACT 4: Thunderhead Viaduct (Heart #2 perched above the wind chasm!) ---
	for p in [Rect2(4480, 490, 128, 16), Rect2(4670, 426, 128, 16), Rect2(4860, 366, 128, 16)]:
		add_platform(p, PLAT, true)
		add_pickup("lightning", Vector2(p.position.x + 64.0, p.position.y - 22.0))
	add_pickup("heart", Vector2(4924, 344))
	add_crumble_platform(Rect2(5060, 498, 64, 16), PLAT, true)
	add_moving_platform(Rect2(5165, 468, 96, 16), PLAT, PackedVector2Array([Vector2.ZERO, Vector2(130, -30)]), 70.0, true)
	for p in [Rect2(5480, 488, 160, 16), Rect2(5700, 428, 128, 16)]:
		add_platform(p, PLAT, true)
		add_pickup("lightning", Vector2(p.position.x + 64.0, p.position.y - 22.0))

	# --- ACT 5: Giant Tornado Outrun (Heart #3 + 5 Umbrellas!) ---
	for p in [Rect2(6440, 488, 128, 16), Rect2(6620, 428, 128, 16),
			Rect2(7200, 488, 128, 16), Rect2(7380, 426, 128, 16)]:
		add_platform(p, PLAT, true)
		add_pickup("lightning", Vector2(p.position.x + 64.0, p.position.y - 22.0))
	add_pickup("heart", Vector2(6684, 404))
	add_bounce_pad(Vector2(6780, ground_y), "wind", -660.0)
	add_platform(Rect2(6905, 412, 96, 16), PLAT, true)
	add_pickup("lightning", Vector2(6953, 390))
	add_crumble_platform(Rect2(7015, 468, 64, 16), PLAT, true)

	# Extra jump-arc lightning bolts (total = 30 placed; target = 24)
	for lb in [Vector2(935, 482), Vector2(1660, 450), Vector2(3390, 420), Vector2(4300, 482),
			Vector2(5240, 428), Vector2(6280, 480), Vector2(7060, 444)]:
		add_pickup("lightning", lb)

	# Cycling Wind Gust Zones
	for w in [
		[560.0, 470.0, 1.0], [1220.0, 460.0, -1.0], [2280.0, 340.0, 1.0], [2980.0, 460.0, -1.0],
		[4740.0, 440.0, 1.0], [5620.0, 460.0, -1.0], [6520.0, 470.0, 1.0], [7280.0, 460.0, 1.0],
	]:
		var wz := WindZone.new()
		wz.position = Vector2(w[0], w[1])
		wz.push_dir = w[2]
		wz.force = 430.0 * float(Global.difficulty_params().density)
		wz.on_time = 2.1
		wz.off_time = 2.5
		add_child(wz)

	# Shootable patrolling Twisters
	for tx in [740.0, 1420.0, 2320.0, 3080.0, 4120.0, 4920.0, 5740.0, 6680.0, 7380.0]:
		var tw := Twister.new()
		tw.position = Vector2(tx, ground_y)
		tw.ground_y = ground_y
		tw.speed = -56.0 * float(Global.difficulty_params().speed)
		add_child(tw)

	# Umbrellas along the Act 5 Giant Tornado Sprint
	for u in [Vector2(6040, ground_y - 20), Vector2(6480, ground_y - 20), Vector2(6953, 390),
			Vector2(7264, ground_y - 20), Vector2(7444, 404)]:
		add_pickup("umbrella", u)

	add_exit(Vector2(7640.0, ground_y))


func _after_ready() -> void:
	hud.set_count_icon("res://Collectables/lightning_bolt.png")
	_wind_amb = Sfx.loop_player("wind_loop", -18.0)


func _exit_tree() -> void:
	if _wind_amb != null:
		_wind_amb.stop()


func _tick(delta: float) -> void:
	if not chase_started and player.global_position.x > 5960.0:
		_start_chase()
	if umbrella_t > 0.0:
		umbrella_t = maxf(umbrella_t - delta, 0.0)
		hud.set_powerup("umbrella", "res://Collectables/PowerUps/umbrella.png", umbrella_t, 5.0)
		if umbrella_t <= 0.0:
			hud.clear_powerup("umbrella")
			if tornado != null:
				tornado.slow = 1.0
	if tornado != null and tornado.global_position.x < player.global_position.x - 860.0:
		tornado.global_position.x = player.global_position.x - 620.0


func _start_chase() -> void:
	chase_started = true
	_hits_at_chase = hits_taken
	tornado = Tornado.new()
	tornado.position = Vector2(player.global_position.x - 420.0, ground_y)
	add_child(tornado)
	hud.banner("Run! The giant tornado is right behind you!")
	Sfx.play("wind_gust", -2.0)


func _on_collect(kind: String) -> void:
	if kind == "umbrella":
		umbrella_t = 5.0
		if tornado != null:
			tornado.slow = 0.35
		Sfx.play("umbrella", -2.0)
		hud.message("Umbrella! The tornado slows down")


func _check_achievements(_stats: Dictionary) -> void:
	if chase_started and hits_taken == _hits_at_chase:
		award("storm_surfer")
