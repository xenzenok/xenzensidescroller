extends LevelBase
## Skybound Assault (8200px, 5-Wave Arcade Shmup + Multi-Phase Sky Fortress):
## Wave 1 (0..1800): Cloud Patrol — V-formation drone squads & solo fighter sweeps.
## Wave 2 (1800..3500): Sky Minefield — slalom walls of spinning mines with safe fuel & Heart #1 lanes.
## Wave 3 (3500..5200): Ace Squadron — paired fighter wings, pincer drones & Heart #2.
## Wave 4 (5200..6800): Fortress Approach — double mine gates + full fuel, Missile & Heart #3 resupply.
## Act 5 (6950+): Armoured Sky Fortress — multi-phase bullet spreads + escort drones -> 5 Blue Stars!

var fuel := 100.0
var fuel_drain := 2.7
var boss_fuel_t := 8.0
var boss: SkyBoss
var boss_active := false
var boss_defeated := false
var boss_missed := 0
var _engine: AudioStreamPlayer
var _next_wave := 0
var _waves: Array = []


func _configure() -> void:
	level_index = 4
	level_title = "Skybound Assault"
	target_count = 5
	collect_kind = "star"
	world_size = Vector2(8200.0, 420.0)
	spawn_point = Vector2(120.0, 210.0)
	camera_top = 40.0
	camera_bottom = 376.0
	rim_color = Color("#8ad8ff")
	fuel_drain = 2.7 * float(Global.difficulty_params().density)
	add_backdrop("res://Level/Blue/Assets/skyward_far.png", 0.5, 0.48, 38.0, Color("#1a4c98"), 1.0, 210.0)


func _build_world() -> void:
	set_atmosphere("wind")

	# Generous fuel cans along the flight corridor guiding your slalom altitude
	var fuel_ys := [180.0, 240.0, 145.0, 285.0, 195.0, 130.0, 275.0, 210.0, 165.0, 265.0, 210.0, 190.0]
	for k in fuel_ys.size():
		add_pickup("fuel", Vector2(540.0 + float(k) * 560.0, fuel_ys[k]))

	# Missile power-ups & mid-flight Heart pickups in daring high/low pockets
	for m in [Vector2(1420.0, 185.0), Vector2(3150.0, 255.0), Vector2(4950.0, 170.0), Vector2(6580.0, 210.0)]:
		add_pickup("missile", m)
	for h in [Vector2(2460.0, 125.0), Vector2(4380.0, 295.0), Vector2(6660.0, 140.0)]:
		add_pickup("heart", h)

	# Choreographed arcade formations: [trigger_x, [[kind, dx, y], ...]]
	_waves = [
		# Wave 1: Drone V-formations + Fighters
		[380.0, [["drone", 440, 210], ["drone", 485, 165], ["drone", 485, 255]]],
		[840.0, [["plane", 460, 160], ["plane", 520, 265]]],
		[1300.0, [["drone", 440, 135], ["drone", 480, 195], ["drone", 520, 255], ["plane", 570, 210]]],
		# Wave 2: Slalom Sky Minefield walls (clear gaps to fly through!)
		[1820.0, [["mine", 450, 120], ["mine", 450, 165], ["mine", 450, 290], ["drone", 540, 225]]],
		[2280.0, [["mine", 450, 195], ["mine", 450, 240], ["mine", 450, 285], ["plane", 540, 140]]],
		[2760.0, [["mine", 450, 125], ["mine", 450, 295], ["mine", 530, 170], ["mine", 530, 250]]],
		[3240.0, [["drone", 440, 150], ["drone", 440, 270], ["plane", 500, 210]]],
		# Wave 3: Ace Fighter Squadrons + Pincer Drones
		[3720.0, [["plane", 450, 140], ["plane", 495, 210], ["plane", 540, 280]]],
		[4240.0, [["drone", 440, 125], ["drone", 475, 165], ["drone", 440, 295], ["drone", 475, 255], ["plane", 560, 210]]],
		[4760.0, [["plane", 460, 155], ["plane", 460, 265], ["mine", 540, 210]]],
		# Wave 4: Fortress Outer Defense Gauntlet
		[5300.0, [["mine", 440, 130], ["mine", 440, 175], ["mine", 440, 295], ["plane", 520, 235]]],
		[5820.0, [["mine", 440, 125], ["mine", 440, 245], ["mine", 440, 290], ["drone", 500, 185], ["plane", 560, 185]]],
		[6300.0, [["plane", 450, 145], ["plane", 450, 275], ["drone", 500, 210]]],
	]

	add_exit(Vector2(7980.0, 250.0))


func _after_ready() -> void:
	player.set_plane(true, 170.0, 100.0, 320.0)
	player.set_aura(0.15, 1.4)
	hud.set_count_icon("res://Collectables/blue_star.png")
	_engine = Sfx.loop_player("engine_loop", -18.0)


func _exit_tree() -> void:
	if _engine != null:
		_engine.stop()


func _tick(delta: float) -> void:
	fuel = maxf(fuel - fuel_drain * delta, 0.0)
	hud.set_powerup("fuel", "res://Level/Blue/Assets/fuel_can.png", fuel, 100.0)
	if fuel <= 0.0:
		fail("Out of fuel. The plane went down.")
		return
	if player.missile_time > 0.0:
		hud.set_powerup("missile", "res://Collectables/PowerUps/missile.png", player.missile_time, 8.0)
	else:
		hud.clear_powerup("missile")

	if boss_active:
		boss_fuel_t -= delta
		if boss_fuel_t <= 0.0:
			boss_fuel_t = 8.0
			add_pickup("fuel", Vector2(player.global_position.x, randf_range(125.0, 295.0)))
		return
	if boss_defeated:
		return

	var px := player.global_position.x
	while _next_wave < _waves.size() and px >= float(_waves[_next_wave][0]):
		var spawns: Array = _waves[_next_wave][1]
		for s in spawns:
			add_child(SkyEnemy.make(str(s[0]), Vector2(px + float(s[1]), float(s[2]))))
		_next_wave += 1
		if _next_wave == 4:
			hud.message("Entering the Sky Minefield!")
		elif _next_wave == 8:
			hud.message("Ace Squadron inbound!")

	if px >= 6960.0:
		_start_boss()


func _start_boss() -> void:
	boss_active = true
	player.auto_speed = 0.0
	boss = SkyBoss.new()
	boss.position = Vector2(player.global_position.x + 250.0, 210.0)
	boss.max_hp = 28.0 * float(Global.difficulty_params().density)
	boss.hp = boss.max_hp
	add_child(boss)
	boss.health_changed.connect(_on_boss_health)
	boss.destroyed.connect(_on_boss_destroyed)
	hud.set_boss("SKY FORTRESS", boss.hp, boss.max_hp)
	hud.banner("Armoured Sky Fortress ahead!")
	Sfx.play("boss_warn", -2.0)
	Sfx.music("boss", 0.8)


func _on_boss_health(hp: float, max_hp: float) -> void:
	hud.set_boss("SKY FORTRESS", hp, max_hp)


func _on_boss_destroyed() -> void:
	boss_active = false
	boss_defeated = true
	hud.hide_boss()
	hud.banner("Blue stars released!")
	player.auto_speed = 170.0
	var base_x := player.global_position.x + 170.0
	for i in 5:
		add_pickup("star", Vector2(base_x + float(i) * 90.0, 210.0 + sin(float(i) * 1.1) * 44.0))


func on_shot_missed() -> void:
	if boss_active:
		boss_missed += 1


func _on_collect(kind: String) -> void:
	if kind == "fuel":
		fuel = minf(fuel + 36.0, 100.0)
		hud.message("Fuel +36")
	elif kind == "missile":
		player.grant_missile(8.0)
		Sfx.play("missile_pickup", -2.0)
		hud.message("Missiles armed!")


func _check_achievements(_stats: Dictionary) -> void:
	if boss_defeated and boss_missed == 0:
		award("ace_pilot")
