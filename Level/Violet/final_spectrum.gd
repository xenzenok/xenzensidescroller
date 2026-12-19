extends LevelBase
## Final Spectrum (8200px, 5-Act Rainbow Medley Dream Finale):
## Act 1 (0..1600): Dream Archipelago — floating crystal islands, Prism Bounce Pads, tailwinds & twisters.
## Act 2 (1600..3250): Echo of Coven & Swarm — animated Witches + Violet Wisp Swarm + Heart #1.
## Act 3 (3250..4900): The Starlight Ascent — moving crystal ferries, crumbling sky bridges & Heart #2.
## Act 4 (4900..6450): Tempest of Mirrors — alternating gusts, patrolling twisters, witch duel & Heart #3.
## Act 5 (6450..8200): The Violet Inferno — blazing violet fire chase with extinguishers & prism bounce chain!

const PLAT := "res://Level/Violet/Assets/dream_platform.png"

var fire: FireWall
var _fire_started := false


func _configure() -> void:
	level_index = 6
	level_title = "Final Spectrum"
	target_count = 26
	collect_kind = "fragment"
	ground_y = 560.0
	world_size = Vector2(8200.0, 760.0)
	spawn_point = Vector2(120.0, 540.0)
	camera_top = 140.0
	camera_bottom = ground_y + 78.0
	rim_color = Color("#d07aff")
	ground_tex_path = "res://Level/Violet/Assets/violet_ground.png"
	ground_edge_color = Color("#2a0e44")
	add_backdrop("res://Level/Violet/Assets/violet_far.png", 0.5, 0.42, ground_y - 368.0, Color("#1a0a2a"), 1.0, ground_y - 90.0)
	checkpoints = [Vector2(1940.0, 540.0), Vector2(4040.0, 540.0), Vector2(6320.0, 540.0)]


func _build_world() -> void:
	set_atmosphere("dream")

	set_ground_segments([
		Vector2(-300.0, 880.0),     # Act 1 start stone bridge
		Vector2(990.0, 1580.0),     # Act 1 -> Act 2 (110px aurora chasm)
		Vector2(1880.0, 2580.0),    # Act 2 Coven archipelago (300px crystal-ferry chasm)
		Vector2(2700.0, 3260.0),    # Act 2 -> Act 3 (120px leap)
		Vector2(3640.0, 4240.0),    # Act 3 Starlight checkpoint (380px crumbling sky chasm)
		Vector2(4580.0, 5140.0),    # Act 4 Tempest of Mirrors (340px prism-vault chasm)
		Vector2(5480.0, 6480.0),    # Act 4 -> Act 5 Inferno checkpoint (340px ferry chasm)
		Vector2(6780.0, 7200.0),    # Act 5 violet sprint island (300px prism-vault chasm)
		Vector2(7480.0, 8400.0),    # Act 5 Final Spectrum sanctuary (280px chasm)
	])

	# --- ACT 1: Dream Archipelago ---
	for p in [Vector2(300, 492), Vector2(480, 430), Vector2(660, 488),
			Vector2(1100, 490), Vector2(1290, 426), Vector2(1460, 488)]:
		add_platform(Rect2(p.x, p.y, 64.0, 20.0), PLAT, true)
		add_pickup("fragment", Vector2(p.x + 32.0, p.y - 20.0))
	add_moving_platform(Rect2(1615, 500, 64, 20), PLAT, PackedVector2Array([Vector2.ZERO, Vector2(170, -34)]), 66.0, true)

	# --- ACT 2: Echo of Coven & Wisp Swarm (Prism Bounce Pad -> High Crystal Sky + Heart #1!) ---
	add_bounce_pad(Vector2(2040, ground_y), "prism", -660.0)
	for p in [Vector2(2140, 354), Vector2(2320, 310), Vector2(2500, 360),
			Vector2(2160, 488), Vector2(2360, 436), Vector2(2840, 488), Vector2(3040, 426)]:
		add_platform(Rect2(p.x, p.y, 64.0, 20.0), PLAT, true)
		add_pickup("fragment", Vector2(p.x + 32.0, p.y - 20.0))
	add_pickup("heart", Vector2(2352, 288))

	# --- ACT 3: The Starlight Ascent (crumbling dream bridges + prism bounce staircase + Heart #2!) ---
	add_crumble_platform(Rect2(3300, 498, 64, 20), PLAT, true)
	add_crumble_platform(Rect2(3420, 466, 64, 20), PLAT, true)
	add_crumble_platform(Rect2(3540, 498, 64, 20), PLAT, true)
	add_platform(Rect2(3760, 488, 64, 20), PLAT, true)
	add_pickup("fragment", Vector2(3792, 468))
	add_bounce_pad(Vector2(4200, ground_y), "prism", -660.0)
	add_platform(Rect2(4320, 396, 64, 20), PLAT, true)
	add_pickup("fragment", Vector2(4352, 376))
	add_pickup("heart", Vector2(4352, 342))
	add_crumble_platform(Rect2(4455, 456, 64, 20), PLAT, true)

	# --- ACT 4: Tempest of Mirrors (Heart #3 perched high above the moving ferry!) ---
	for p in [Vector2(4680, 488), Vector2(4870, 426), Vector2(5600, 488), Vector2(5800, 426), Vector2(6000, 488)]:
		add_platform(Rect2(p.x, p.y, 64.0, 20.0), PLAT, true)
		add_pickup("fragment", Vector2(p.x + 32.0, p.y - 20.0))
	add_moving_platform(Rect2(5175, 496, 64, 20), PLAT, PackedVector2Array([Vector2.ZERO, Vector2(205, -42)]), 70.0, true)
	add_pickup("heart", Vector2(5832, 382))

	# --- ACT 5: The Violet Inferno Finale (Prism Bounce Vault Chain!) ---
	add_bounce_pad(Vector2(6440, ground_y), "prism", -660.0)
	add_platform(Rect2(6565, 408, 64, 20), PLAT, true)
	add_pickup("fragment", Vector2(6597, 388))
	add_crumble_platform(Rect2(6680, 464, 64, 20), PLAT, true)
	add_platform(Rect2(6880, 488, 64, 20), PLAT, true)
	add_pickup("fragment", Vector2(6912, 468))
	add_bounce_pad(Vector2(7160, ground_y), "prism", -660.0)
	add_platform(Rect2(7285, 412, 64, 20), PLAT, true)
	add_pickup("fragment", Vector2(7317, 392))
	for p in [Vector2(7600, 488), Vector2(7790, 426)]:
		add_platform(Rect2(p.x, p.y, 64.0, 20.0), PLAT, true)
		add_pickup("fragment", Vector2(p.x + 32.0, p.y - 20.0))

	# Extra jump-arc & bridge fragments (total = 35 placed; target = 26)
	for f in [Vector2(570, 540), Vector2(935, 484), Vector2(1740, 450), Vector2(2640, 484),
			Vector2(3452, 434), Vector2(3940, 540), Vector2(5020, 540), Vector2(5300, 438),
			Vector2(6200, 540), Vector2(7040, 540), Vector2(7410, 458), Vector2(7900, 540)]:
		add_pickup("fragment", f)

	# Alternating Wind Gust Zones
	for w in [[620.0, 470.0, 1.0], [2960.0, 460.0, -1.0], [4800.0, 460.0, 1.0], [5880.0, 460.0, -1.0], [6960.0, 460.0, 1.0]]:
		var wz := WindZone.new()
		wz.position = Vector2(w[0], w[1])
		wz.push_dir = w[2]
		wz.force = 400.0 * float(Global.difficulty_params().density)
		add_child(wz)

	# Patrolling Twisters
	for tx in [1360.0, 3140.0, 4960.0, 6120.0, 7720.0]:
		var tw := Twister.new()
		tw.position = Vector2(tx, ground_y)
		tw.ground_y = ground_y
		tw.speed = -54.0 * float(Global.difficulty_params().speed)
		add_child(tw)

	# Animated Witches across Acts 2–5
	var homes := [Vector2(1480, 355), Vector2(2460, 260), Vector2(4080, 345), Vector2(5680, 345), Vector2(7340, 315)]
	for i in homes.size():
		var w := Witch.new()
		w.home = homes[i]
		w.phase = float(i) * 2.1
		w.fire_interval = 2.8 / float(Global.difficulty_params().density)
		w.position = homes[i]
		add_child(w)

	# Violet Wisp Swarm
	var wisps := Swarm.new()
	wisps.level = self
	wisps.sheet_path = "res://Level/Violet/Assets/wisp.png"
	wisps.anim_name = "float"
	wisps.cap = int(round(32.0 * float(Global.difficulty_params().density)))
	wisps.start_count = 10
	wisps.multiply_every = 9.0
	wisps.multiply_add = 4
	wisps.speed = 144.0 * float(Global.difficulty_params().speed)
	wisps.start_delay = 5.0
	wisps.contact_needed = 2
	wisps.tint = Color(1, 1, 1, 0.9)
	add_child(wisps)

	# Extinguishers for the Act 5 Violet Fire Sprint
	add_pickup("extinguisher", Vector2(6960, 540))
	add_pickup("extinguisher", Vector2(7640, 540))
	add_exit(Vector2(8040.0, ground_y))


func _after_ready() -> void:
	hud.set_count_icon("res://Collectables/fragment_violet.png")


func _tick(_delta: float) -> void:
	if not _fire_started and player.global_position.x > 6420.0:
		_fire_started = true
		fire = FireWall.new()
		fire.tint_mul = Color(0.85, 0.55, 1.0)
		fire.delay = 0.0
		add_child(fire)
		fire.setup(self, player.global_position.x - 360.0, 74.0 * float(Global.difficulty_params().speed),
			110.0, 680.0)
		hud.banner("A violet inferno erupts behind you!")
	if fire != null and fire.is_slowed():
		hud.set_powerup("extinguisher", "res://Collectables/PowerUps/extinguisher.png", fire.slow_time, 6.0)
	else:
		hud.clear_powerup("extinguisher")


func _on_collect(kind: String) -> void:
	if kind == "extinguisher" and fire != null:
		fire.slow_down(6.0)
		hud.message("Extinguisher! The violet fire slows")
