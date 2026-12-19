extends LevelBase
## Opera Inferno (7600px, 5-Act Grand Stage Adventure):
## Act 1 (0..1500): Grand Stage Intro — low balconies, note jump-arcs, first orchestra pit.
## Act 2 (1500..3050): Chandelier Mezzanine — twin moving chandelier lifts + velvet bounce-pad opera box tower.
## Act 3 (3050..4550): Trapdoor Stage — crumbling opera planks over wide pits, high rafters & hidden Heart alcove.
## Act 4 (4550..5900): The Grand Organ Gallery — towering vertical climbs, swinging lifts & rhythmic double-dog prelude.
## Act 5 (5900..7600): Wild Pack Encore — pit-leaping demon dogs sprint behind you across vaults, traps & 6 dog treats.

const PLAT := "res://Level/Red/Assets/opera_platform.png"

var dogs: Array = []
var chase_started := false
var _treat_t := 0.0


func _configure() -> void:
	level_index = 0
	level_title = "Opera Inferno"
	target_count = 24
	collect_kind = "red"
	ground_y = 560.0
	world_size = Vector2(7600.0, 760.0)
	spawn_point = Vector2(110.0, 540.0)
	camera_top = 150.0
	camera_bottom = ground_y + 78.0
	rim_color = Color("#ff4a3a")
	ground_tex_path = "res://Level/Red/Assets/opera_ground.png"
	ground_edge_color = Color("#28060a")
	add_backdrop("res://Level/Red/Assets/opera_far.png", 0.5, 0.42, ground_y - 368.0, Color("#140404"), 1.0, ground_y - 90.0)
	checkpoints = [Vector2(1890.0, 540.0), Vector2(3820.0, 540.0), Vector2(5820.0, 540.0)]


func _build_world() -> void:
	set_atmosphere("opera")

	set_ground_segments([
		Vector2(-300.0, 780.0),     # Act 1 main stage
		Vector2(880.0, 1420.0),     # Act 1 -> Act 2 (100px pit)
		Vector2(1780.0, 2560.0),    # Act 2 Grand Mezzanine (360px twin-chandelier pit)
		Vector2(2670.0, 3040.0),    # Act 3 entry (110px pit)
		Vector2(3420.0, 4120.0),    # Act 3 checkpoint stage (380px crumble-trap chasm)
		Vector2(4230.0, 4880.0),    # Act 4 Organ Gallery entry (110px pit)
		Vector2(5240.0, 6080.0),    # Act 4 -> Act 5 Chase checkpoint (360px moving-gallery chasm)
		Vector2(6190.0, 6640.0),    # Act 5 chase mid-stage (110px leap — dogs jump it!)
		Vector2(6910.0, 7800.0),    # Act 5 grand curtain finale (270px velvet-vault pit)
	])

	# --- ACT 1: Grand Stage Intro ---
	for r in [
		Rect2(260, 494, 128, 16), Rect2(440, 434, 128, 16), Rect2(620, 490, 128, 16),
		Rect2(960, 490, 128, 16), Rect2(1150, 428, 160, 16),
	]:
		add_platform(r, PLAT, true)

	# --- ACT 2: Twin Chandelier Pit + Velvet Bounce-Pad Mezzanine ---
	add_moving_platform(Rect2(1445, 502, 96, 16), PLAT, PackedVector2Array([Vector2.ZERO, Vector2(115, -36)]), 62.0, true)
	add_moving_platform(Rect2(1655, 456, 96, 16), PLAT, PackedVector2Array([Vector2.ZERO, Vector2(-80, 38)]), 62.0, true)
	add_bounce_pad(Vector2(1960, ground_y), "velvet", -650.0)
	for r in [
		Rect2(2040, 360, 160, 16), Rect2(2260, 316, 160, 16),
		Rect2(2110, 488, 128, 16), Rect2(2320, 436, 128, 16),
	]:
		add_platform(r, PLAT, true)
	add_pickup("heart", Vector2(2340, 294))  # Heart #1 on the high opera mezzanine!

	# --- ACT 3: Trapdoor Crumble Chasm & High Rafter Split ---
	add_platform(Rect2(2760, 490, 128, 16), PLAT, true)
	add_platform(Rect2(2920, 428, 128, 16), PLAT, true)
	add_crumble_platform(Rect2(3075, 504, 64, 16), PLAT, true)
	add_crumble_platform(Rect2(3190, 464, 64, 16), PLAT, true)
	add_crumble_platform(Rect2(3305, 500, 64, 16), PLAT, true)
	add_moving_platform(Rect2(3080, 376, 96, 16), PLAT, PackedVector2Array([Vector2.ZERO, Vector2(210, 0)]), 72.0, true)
	add_platform(Rect2(3520, 486, 160, 16), PLAT, true)

	# --- ACT 4: The Grand Organ Gallery (vertical stair + double moving lifts + Heart #2) ---
	add_platform(Rect2(4330, 492, 128, 16), PLAT, true)
	add_platform(Rect2(4500, 428, 128, 16), PLAT, true)
	add_bounce_pad(Vector2(4564, 428), "velvet", -540.0)
	add_platform(Rect2(4670, 314, 160, 16), PLAT, true)
	add_pickup("heart", Vector2(4750, 292))  # Heart #2 perched high on the Organ Loft!
	add_platform(Rect2(4720, 488, 128, 16), PLAT, true)
	add_crumble_platform(Rect2(4920, 498, 64, 16), PLAT, true)
	add_moving_platform(Rect2(5025, 476, 96, 16), PLAT, PackedVector2Array([Vector2.ZERO, Vector2(120, -40)]), 66.0, true)
	add_platform(Rect2(5360, 488, 160, 16), PLAT, true)
	add_platform(Rect2(5580, 426, 128, 16), PLAT, true)

	# --- ACT 5: Wild Pack Encore Sprint (pit-leaping chase dogs!) ---
	add_platform(Rect2(5980, 492, 96, 16), PLAT, true)
	add_platform(Rect2(6300, 486, 128, 16), PLAT, true)
	add_crumble_platform(Rect2(6480, 432, 96, 16), PLAT, true)
	add_pickup("heart", Vector2(6528, 410))  # Heart #3 mid-chase clutch pickup!
	add_bounce_pad(Vector2(6600, ground_y), "velvet", -650.0)
	add_platform(Rect2(6730, 440, 96, 16), PLAT, true)
	add_platform(Rect2(7040, 488, 128, 16), PLAT, true)
	add_platform(Rect2(7230, 430, 128, 16), PLAT, true)

	# Static Red Notes (34 placed across main + upper routes; target = 24)
	var note_spots := [
		Vector2(324, 464), Vector2(504, 404), Vector2(684, 460), Vector2(830, 482),
		Vector2(1024, 460), Vector2(1230, 398), Vector2(1590, 438), Vector2(1700, 424),
		Vector2(2100, 330), Vector2(2160, 330), Vector2(2300, 286), Vector2(2380, 286),
		Vector2(2174, 458), Vector2(2615, 482), Vector2(2824, 460), Vector2(2984, 398),
		Vector2(3190, 344), Vector2(3222, 434), Vector2(3600, 456), Vector2(4175, 480),
		Vector2(4394, 462), Vector2(4564, 398), Vector2(4710, 286), Vector2(4790, 286),
		Vector2(5080, 428), Vector2(5440, 458), Vector2(5644, 396), Vector2(6028, 462),
		Vector2(6135, 482), Vector2(6364, 456), Vector2(6778, 410), Vector2(7104, 458),
		Vector2(7294, 400), Vector2(7360, 530),
	]
	for np in note_spots:
		add_child(Note.make("red", np, 0.0))

	# Piano-playing demon dogs flush on the stage floor across Acts 1–4
	for x in [620.0, 1280.0, 2240.0, 2940.0, 3680.0, 4780.0, 5540.0]:
		var d := PianoDog.new()
		d.position = Vector2(x, ground_y)
		add_child(d)

	# Dog treats for Act 5 chase sprint
	for t in [Vector2(6028, 462), Vector2(6320, ground_y - 20), Vector2(6560, ground_y - 20),
			Vector2(6778, 410), Vector2(7040, ground_y - 20), Vector2(7294, 400)]:
		add_pickup("treat", t)

	add_exit(Vector2(7460.0, ground_y))


func _after_ready() -> void:
	hud.set_count_icon("res://Level/Red/Assets/rednote.png")


func _tick(delta: float) -> void:
	if not chase_started and player.global_position.x > 5900.0:
		_start_chase()
	if _treat_t > 0.0:
		_treat_t = maxf(_treat_t - delta, 0.0)
		chase_factor = 0.35
		hud.set_powerup("treat", "res://Collectables/note_dog_treat.png", _treat_t, 3.5)
		if _treat_t <= 0.0:
			chase_factor = 1.0
			hud.clear_powerup("treat")
	if chase_started:
		for d in dogs:
			if is_instance_valid(d) and d.global_position.x < player.global_position.x - 740.0:
				d.global_position.x = player.global_position.x - 440.0


func _start_chase() -> void:
	chase_started = true
	hud.banner("The dogs turn wild! Outrun the pack!")
	Sfx.play("chase_warning", -2.0)
	Sfx.music("chase", 0.6)
	for i in 3:
		var d := ChaseDog.new()
		d.position = Vector2(player.global_position.x - 360.0 - i * 68.0, ground_y)
		d.speed = 194.0 + i * 5.0
		add_child(d)
		dogs.append(d)


func _on_collect(kind: String) -> void:
	if kind == "treat":
		_treat_t = 3.5
		for d in dogs:
			if is_instance_valid(d):
				d.push_back(150.0)
		hud.message("Dog treat! The pack slows down")


func _check_achievements(_stats: Dictionary) -> void:
	if hits_taken == 0:
		award("dog_whisperer")
