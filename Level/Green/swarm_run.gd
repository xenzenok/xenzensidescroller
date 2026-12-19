extends LevelBase
## Swarm Run (7600px, 5-Act Infestation Marathon):
## Act 1 (0..1500): First Buzz — mossy shelves & first jump gap as dual-species insects awaken.
## Act 2 (1500..3050): The Living Loft — 3-tier vertical kiting playground with Toadstool Bounce & Heart #1.
## Act 3 (3050..4550): Rotten Floorboards — crumbling mossy beams & vertical bobbing lift over cellar chasms.
## Act 4 (4550..6050): Conservatory Rafters — upper greenhouse canopy, moving vine bridges & Heart #2.
## Act 5 (6050..7600): Overrun Dash — cascading toadstool bounce chain, Heart #3 & final sprint to the exit!

const PLAT := "res://Level/Green/Assets/moss_platform.png"

var swarm: Swarm
var spray_used := 0
var _buzz: AudioStreamPlayer


func _configure() -> void:
	level_index = 3
	level_title = "Swarm Run"
	target_count = 24
	collect_kind = "seed"
	ground_y = 560.0
	world_size = Vector2(7600.0, 760.0)
	spawn_point = Vector2(120.0, 540.0)
	camera_top = 140.0
	camera_bottom = ground_y + 78.0
	rim_color = Color("#7ade4a")
	ground_tex_path = "res://Level/Green/Assets/insects_ground.png"
	ground_edge_color = Color("#12260e")
	add_backdrop("res://Level/Green/Assets/insects_far.png", 0.5, 0.42, ground_y - 384.0, Color("#0c1a0c"), 1.0, ground_y - 90.0)
	checkpoints = [Vector2(1820.0, 540.0), Vector2(3920.0, 540.0), Vector2(5860.0, 540.0)]


func _build_world() -> void:
	set_atmosphere("spores")

	set_ground_segments([
		Vector2(-300.0, 920.0),     # Act 1 forest entry
		Vector2(1030.0, 1540.0),    # Act 1 -> Act 2 (110px mossy pit)
		Vector2(1800.0, 2660.0),    # Act 2 3-tier vertical loft (260px pit)
		Vector2(2770.0, 3160.0),    # Act 3 approach (110px pit)
		Vector2(3540.0, 4240.0),    # Act 3 checkpoint (380px rotten-board chasm)
		Vector2(4360.0, 5020.0),    # Act 4 Conservatory (120px pit)
		Vector2(5380.0, 6220.0),    # Act 4 -> Act 5 checkpoint (360px greenhouse chasm)
		Vector2(6520.0, 6920.0),    # Act 5 toadstool chain island (300px chasm)
		Vector2(7180.0, 7800.0),    # Act 5 sanctuary exit (260px toadstool vault)
	])

	# --- ACT 1: First Buzz ---
	for p in [Rect2(290, 492, 128, 16), Rect2(480, 430, 128, 16), Rect2(680, 488, 128, 16),
			Rect2(1140, 490, 128, 16), Rect2(1340, 426, 160, 16)]:
		add_platform(p, PLAT, true)
		add_pickup("seed", Vector2(p.position.x + 64.0, p.position.y - 18.0))
	add_moving_platform(Rect2(1560, 500, 96, 16), PLAT, PackedVector2Array([Vector2.ZERO, Vector2(140, -32)]), 64.0, true)

	# --- ACT 2: The Living Loft (3-tier vertical arena + Heart #1!) ---
	add_bounce_pad(Vector2(1940, ground_y), "shroom", -650.0)
	for p in [
		Rect2(2040, 356, 160, 16), Rect2(2260, 306, 160, 16), Rect2(2480, 356, 160, 16),
		Rect2(2060, 486, 128, 16), Rect2(2280, 436, 128, 16), Rect2(2500, 486, 128, 16),
	]:
		add_platform(p, PLAT, true)
		add_pickup("seed", Vector2(p.position.x + 64.0, p.position.y - 18.0))
	add_pickup("heart", Vector2(2340, 284))

	# --- ACT 3: Rotten Floorboards ---
	add_platform(Rect2(2880, 488, 128, 16), PLAT, true)
	add_pickup("seed", Vector2(2944, 470))
	add_crumble_platform(Rect2(3195, 500, 64, 16), PLAT, true)
	add_moving_platform(Rect2(3300, 480, 96, 16), PLAT, PackedVector2Array([Vector2.ZERO, Vector2(0, -85)]), 58.0, true)
	add_crumble_platform(Rect2(3440, 468, 64, 16), PLAT, true)
	add_platform(Rect2(3640, 488, 160, 16), PLAT, true)
	add_pickup("seed", Vector2(3348, 378))
	add_pickup("seed", Vector2(3720, 470))

	# --- ACT 4: Conservatory Rafters (Heart #2 perched on upper rafters!) ---
	add_bounce_pad(Vector2(4520, ground_y), "shroom", -650.0)
	for p in [Rect2(4620, 356, 160, 16), Rect2(4840, 316, 160, 16), Rect2(4640, 488, 128, 16),
			Rect2(5520, 488, 160, 16), Rect2(5740, 426, 128, 16)]:
		add_platform(p, PLAT, true)
		add_pickup("seed", Vector2(p.position.x + 64.0, p.position.y - 18.0))
	add_pickup("heart", Vector2(4920, 294))
	add_crumble_platform(Rect2(5060, 498, 64, 16), PLAT, true)
	add_moving_platform(Rect2(5160, 472, 96, 16), PLAT, PackedVector2Array([Vector2.ZERO, Vector2(130, -34)]), 66.0, true)

	# --- ACT 5: Overrun Dash (cascading red toadstool bounce chain + Heart #3!) ---
	add_bounce_pad(Vector2(6180, ground_y), "shroom", -660.0)
	add_platform(Rect2(6310, 412, 96, 16), PLAT, true)
	add_pickup("seed", Vector2(6358, 394))
	add_crumble_platform(Rect2(6430, 466, 64, 16), PLAT, true)
	add_platform(Rect2(6640, 488, 128, 16), PLAT, true)
	add_pickup("seed", Vector2(6704, 470))
	add_pickup("heart", Vector2(6768, 434))
	add_bounce_pad(Vector2(6880, ground_y), "shroom", -650.0)
	add_platform(Rect2(7000, 418, 96, 16), PLAT, true)
	add_pickup("seed", Vector2(7048, 400))
	add_platform(Rect2(7260, 488, 128, 16), PLAT, true)
	add_pickup("seed", Vector2(7324, 470))

	# Extra jump-arc & floor seeds (total = 32 placed; target = 24)
	for s in [Vector2(560, 540), Vector2(975, 484), Vector2(1660, 452), Vector2(2180, 540),
			Vector2(2715, 484), Vector2(3040, 540), Vector2(3980, 540), Vector2(4300, 482),
			Vector2(5220, 430), Vector2(5600, 540), Vector2(6040, 540), Vector2(6800, 540)]:
		add_pickup("seed", s)

	# Bug spray cans (skip all for "Bug Buster"!)
	for sp in [Vector2(860, 540), Vector2(2340, 416), Vector2(3780, 540), Vector2(5520, 540), Vector2(6720, 540)]:
		add_pickup("spray", sp)

	var params := Global.difficulty_params()
	swarm = Swarm.new()
	swarm.level = self
	swarm.alt_sheet_path = "res://Level/Green/Assets/insect_dark.png"
	swarm.cap = int(round(68.0 * float(params.density) * 1.5))
	swarm.speed = 160.0 * float(params.speed)
	swarm.multiply_every = 6.5 / float(params.density)
	swarm.start_count = 16
	swarm.multiply_add = 6
	swarm.start_delay = 2.5
	add_child(swarm)

	add_exit(Vector2(7460.0, ground_y))


func _after_ready() -> void:
	hud.set_count_icon("res://Collectables/seed.png")
	_buzz = Sfx.loop_player("insect_loop", -18.0)


func _exit_tree() -> void:
	if _buzz != null:
		_buzz.stop()


func _tick(_delta: float) -> void:
	if swarm.is_calm():
		hud.set_powerup("spray", "res://Collectables/PowerUps/bug_spray.png", swarm._calm, 5.0)
	else:
		hud.clear_powerup("spray")


func _on_collect(kind: String) -> void:
	if kind == "spray":
		spray_used += 1
		swarm.calm(5.0)
		Sfx.play("spray", -2.0)
		hud.message("Bug spray! The swarm scatters")


func _check_achievements(_stats: Dictionary) -> void:
	if spray_used == 0:
		award("bug_buster")
