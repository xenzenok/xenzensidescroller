extends LevelBase
## Witchfire Woods (7800px, 5-Act Blazing Chase):
## Act 1 (0..1500): Ignition — fast charred timber rhythm + first extinguisher & witch duel.
## Act 2 (1500..3050): Burned Canopy Split — ember bounce pad into upper rooftop canopy (Heart #1) vs low ravine.
## Act 3 (3050..4650): Coven Canyon — moving ferries & crumbling beams under staggered animated witches.
## Act 4 (4650..6250): Cauldron Ridge — twin bounce vaults, high witch citadel (Heart #2) & fiery chasms.
## Act 5 (6250..7800): Inferno Sprint — nonstop high-flow dash, clutch Heart #3, & uphill climb to safety!

const PLAT := "res://Level/Orange/Assets/witch_platform.png"

var fire: FireWall
var extinguishers_used := 0


func _configure() -> void:
	level_index = 1
	level_title = "Witchfire Woods"
	target_count = 24
	collect_kind = "orb"
	ground_y = 560.0
	world_size = Vector2(7800.0, 760.0)
	spawn_point = Vector2(120.0, 540.0)
	camera_top = 140.0
	camera_bottom = ground_y + 78.0
	rim_color = Color("#ff8a2a")
	ground_tex_path = "res://Level/Orange/Assets/witchburn_ground.png"
	ground_edge_color = Color("#240c04")
	add_backdrop("res://Level/Orange/Assets/witchburn_far.png", 0.5, 0.42, ground_y - 352.0, Color("#1a0806"), 1.0, ground_y - 90.0)
	checkpoints = [Vector2(1820.0, 540.0), Vector2(3940.0, 540.0), Vector2(5980.0, 540.0)]


func _build_world() -> void:
	set_atmosphere("embers")

	set_ground_segments([
		Vector2(-300.0, 820.0),     # Act 1 start bridge
		Vector2(930.0, 1460.0),     # Act 1 mid bridge (110px ravine)
		Vector2(1740.0, 2320.0),    # Act 2 Canopy entry (280px ferry ravine)
		Vector2(2660.0, 3140.0),    # Act 2 -> Act 3 landing (340px dual-route ravine)
		Vector2(3540.0, 4200.0),    # Act 3 checkpoint ridge (400px coven chasm)
		Vector2(4310.0, 4960.0),    # Act 4 Cauldron Ridge (110px ravine)
		Vector2(5340.0, 6180.0),    # Act 4 -> Act 5 checkpoint (380px citadel chasm)
		Vector2(6300.0, 6760.0),    # Act 5 sprint ledge (120px leap)
		Vector2(7060.0, 8000.0),    # Act 5 sanctuary ridge (300px ember-vault chasm)
	])

	# --- ACT 1: Ignition ---
	for p in [Rect2(290, 494, 128, 16), Rect2(470, 434, 128, 16), Rect2(650, 488, 128, 16),
			Rect2(1040, 490, 128, 16), Rect2(1230, 426, 160, 16)]:
		add_platform(p, PLAT, true)
		add_pickup("orb", Vector2(p.position.x + 36.0, p.position.y - 20.0))
		add_pickup("orb", Vector2(p.position.x + p.size.x - 36.0, p.position.y - 20.0))
	add_moving_platform(Rect2(1485, 502, 96, 16), PLAT, PackedVector2Array([Vector2.ZERO, Vector2(145, -34)]), 68.0, true)

	# --- ACT 2: Burned Canopy Split (Heart #1 high on the charred canopy!) ---
	add_bounce_pad(Vector2(1910, ground_y), "ember", -650.0)
	for p in [Rect2(2010, 356, 160, 16), Rect2(2240, 316, 160, 16), Rect2(2480, 366, 160, 16)]:
		add_platform(p, PLAT, true)
		add_pickup("orb", Vector2(p.position.x + 50.0, p.position.y - 20.0))
		add_pickup("orb", Vector2(p.position.x + 110.0, p.position.y - 20.0))
	add_pickup("heart", Vector2(2320, 294))
	add_crumble_platform(Rect2(2360, 500, 64, 16), PLAT, true)
	add_crumble_platform(Rect2(2475, 470, 64, 16), PLAT, true)
	add_crumble_platform(Rect2(2580, 504, 64, 16), PLAT, true)
	add_platform(Rect2(2760, 488, 128, 16), PLAT, true)
	add_platform(Rect2(2940, 428, 128, 16), PLAT, true)

	# --- ACT 3: Coven Canyon ---
	add_crumble_platform(Rect2(3170, 498, 64, 16), PLAT, true)
	add_moving_platform(Rect2(3275, 468, 96, 16), PLAT, PackedVector2Array([Vector2.ZERO, Vector2(140, -32)]), 72.0, true)
	add_platform(Rect2(3640, 488, 128, 16), PLAT, true)
	add_platform(Rect2(3820, 424, 128, 16), PLAT, true)
	for p in [Vector2(3704, 468), Vector2(3884, 404), Vector2(3340, 434)]:
		add_pickup("orb", p)

	# --- ACT 4: Cauldron Ridge & Witch Citadel (Heart #2 perched on upper citadel!) ---
	add_platform(Rect2(4420, 490, 128, 16), PLAT, true)
	add_platform(Rect2(4610, 426, 128, 16), PLAT, true)
	add_bounce_pad(Vector2(4860, ground_y), "ember", -660.0)
	for p in [Rect2(4960, 354, 160, 16), Rect2(5180, 396, 128, 16)]:
		add_platform(p, PLAT, true)
		add_pickup("orb", Vector2(p.position.x + 64.0, p.position.y - 20.0))
	add_pickup("heart", Vector2(5040, 332))
	add_crumble_platform(Rect2(5000, 502, 64, 16), PLAT, true)
	add_crumble_platform(Rect2(5125, 476, 64, 16), PLAT, true)
	add_crumble_platform(Rect2(5245, 502, 64, 16), PLAT, true)
	for p in [Rect2(5460, 488, 128, 16), Rect2(5660, 428, 128, 16), Rect2(5840, 488, 128, 16)]:
		add_platform(p, PLAT, true)
		add_pickup("orb", Vector2(p.position.x + 64.0, p.position.y - 20.0))

	# --- ACT 5: Inferno Sprint (Heart #3 + final ember vault!) ---
	add_platform(Rect2(6420, 488, 128, 16), PLAT, true)
	add_pickup("orb", Vector2(6484, 468))
	add_pickup("heart", Vector2(6560, 434))
	add_bounce_pad(Vector2(6720, ground_y), "ember", -660.0)
	add_platform(Rect2(6845, 412, 96, 16), PLAT, true)
	add_pickup("orb", Vector2(6893, 392))
	add_crumble_platform(Rect2(6975, 462, 64, 16), PLAT, true)
	for p in [Rect2(7160, 490, 128, 16), Rect2(7350, 428, 128, 16)]:
		add_platform(p, PLAT, true)
		add_pickup("orb", Vector2(p.position.x + 64.0, p.position.y - 20.0))

	# Extinguishers (skip all for "Fireproof"!)
	for ext in [Vector2(740, 540), Vector2(2150, 540), Vector2(3680, 540), Vector2(5460, 540), Vector2(6620, 540)]:
		add_pickup("extinguisher", ext)

	# 8 animated witches patrolling across Acts 1–5
	var homes := [
		Vector2(660, 380), Vector2(1380, 355), Vector2(2260, 240), Vector2(3180, 355),
		Vector2(3760, 340), Vector2(4920, 270), Vector2(5760, 345), Vector2(6940, 315),
	]
	var density: float = Global.difficulty_params().density
	for i in homes.size():
		var w := Witch.new()
		w.home = homes[i]
		w.phase = float(i) * 1.7
		w.fire_interval = 2.6 / density
		w.position = homes[i]
		add_child(w)

	var base := 66.0 * float(Global.difficulty_params().speed)
	fire = FireWall.new()
	fire.delay = 1.6
	add_child(fire)
	fire.setup(self, -90.0, base, 110.0, 680.0)

	add_exit(Vector2(7640.0, ground_y))


func _after_ready() -> void:
	hud.set_count_icon("res://Collectables/orb_orange.png")


func _tick(_delta: float) -> void:
	if fire.is_slowed():
		hud.set_powerup("extinguisher", "res://Collectables/PowerUps/extinguisher.png", fire.slow_time, 6.0)
	else:
		hud.clear_powerup("extinguisher")


func _on_collect(kind: String) -> void:
	if kind == "extinguisher":
		extinguishers_used += 1
		fire.slow_down(6.0)
		hud.message("Extinguisher! The fire slows down")


func _check_achievements(_stats: Dictionary) -> void:
	if extinguishers_used == 0:
		award("fireproof")
