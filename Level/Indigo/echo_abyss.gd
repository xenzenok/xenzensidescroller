extends LevelBase
## Echo Abyss (7600px, 4-Chamber Underwater Reef Labyrinth):
## Sculpted coral shelves & pillars that physics-driven jellyfish & anglerfish physically bump and
## bounce off, rising bubble vents, 3 escalating ordered light-lantern chambers (2 -> 3 -> 4 pips),
## 3 checkpoints, and 3 hidden Heart alcoves!

const PLAT := "res://Level/Indigo/Assets/coral_platform.png"

var _puzzles := {}
var _gates := {}
var _gate_bodies := {}
var _next := {}


func _configure() -> void:
	level_index = 5
	level_title = "Echo Abyss"
	target_count = 22
	collect_kind = "crystal"
	ground_y = 560.0
	world_size = Vector2(7600.0, 660.0)
	spawn_point = Vector2(120.0, 380.0)
	camera_top = 180.0
	camera_bottom = ground_y + 78.0
	rim_color = Color("#6a5ae0")
	ground_tex_path = "res://Level/Indigo/Assets/indigo_ground.png"
	ground_edge_color = Color("#0c0c2a")
	add_backdrop("res://Level/Indigo/Assets/indigo_far.png", 0.5, 0.42, ground_y - 384.0, Color("#05041a"), 1.0, ground_y - 120.0)
	checkpoints = [Vector2(1980.0, 420.0), Vector2(4060.0, 420.0), Vector2(6160.0, 420.0)]


func _build_world() -> void:
	set_atmosphere("bubbles")

	var dark := CanvasModulate.new()
	dark.color = Color(0.44, 0.44, 0.72)
	add_child(dark)

	# Continuous sandy seabed + coral cave roof
	set_ground_segments([Vector2(-300.0, 7900.0)])
	add_platform(Rect2(-300.0, 175.0, 8200.0, 24.0))

	# Sculpted coral reef shelves & baffles creating upper/lower swim channels & bounce geometry for fish!
	var reefs := [
		# Chamber 1: Outer Reef (introduces swimming, bubble current & 2-lantern gate)
		Rect2(340, 440, 160, 16), Rect2(580, 310, 160, 16), Rect2(840, 455, 160, 16),
		Rect2(1080, 330, 128, 16), Rect2(1380, 450, 128, 16),
		# Chamber 2: Jellyfish Gardens (winding dual tunnels + Heart #1 alcove + 3-lantern gate)
		Rect2(2160, 370, 192, 16), Rect2(2460, 470, 160, 16), Rect2(2500, 275, 160, 16),
		Rect2(2840, 385, 192, 16), Rect2(3160, 475, 128, 16), Rect2(3320, 315, 160, 16),
		# Chamber 3: Angler Trench (deep reef pillars + Heart #2 + 4-lantern mastery gate)
		Rect2(4240, 340, 160, 16), Rect2(4520, 460, 192, 16), Rect2(4800, 285, 160, 16),
		Rect2(4940, 435, 160, 16), Rect2(5260, 355, 160, 16), Rect2(5520, 470, 160, 16),
		# Chamber 4: Abyssal Sanctuary Run (Heart #3 + celebratory crystal cove)
		Rect2(6360, 420, 160, 16), Rect2(6660, 305, 160, 16), Rect2(6940, 445, 160, 16),
	]
	for r in reefs:
		add_platform(r, PLAT, false)

	# Rising animated Bubble Streams guiding upward routes & crystal alcoves
	for bx in [500.0, 2380.0, 3100.0, 4720.0, 6580.0]:
		var bs := BubbleStream.new()
		bs.setup(Vector2(bx, ground_y), 250.0)
		add_child(bs)

	# 3 Escalating Ordered Light-Lantern Puzzles (glowing order pips above each lantern!)
	_add_puzzle(0, 1840.0, [Vector2(1540, 350), Vector2(1690, 430)])
	_add_puzzle(1, 3920.0, [Vector2(3480, 420), Vector2(3620, 290), Vector2(3770, 425)])
	_add_puzzle(2, 6020.0, [Vector2(5640, 310), Vector2(5740, 445), Vector2(5835, 290), Vector2(5915, 430)])

	# 30 Indigo Crystals tucked along upper/lower reef channels (target = 22)
	var crystals := [
		Vector2(280, 370), Vector2(420, 408), Vector2(500, 355), Vector2(660, 276), Vector2(920, 422),
		Vector2(1144, 296), Vector2(1444, 418), Vector2(1620, 270),
		Vector2(2256, 336), Vector2(2380, 270), Vector2(2540, 438), Vector2(2580, 240),
		Vector2(2936, 352), Vector2(3100, 290), Vector2(3224, 442), Vector2(3400, 282),
		Vector2(4320, 306), Vector2(4616, 426), Vector2(4720, 340), Vector2(4880, 252),
		Vector2(5020, 402), Vector2(5340, 322), Vector2(5600, 438), Vector2(5790, 360),
		Vector2(6440, 386), Vector2(6580, 270), Vector2(6740, 270), Vector2(7020, 412),
		Vector2(7160, 330), Vector2(7280, 430),
	]
	for c in crystals:
		add_pickup("crystal", c)

	# 3 Heart Pickups hidden in upper coral alcoves!
	for h in [Vector2(2580, 224), Vector2(4880, 232), Vector2(6740, 246)]:
		add_pickup("heart", h)

	# Physics-driven Jellyfish & Anglerfish that bump & bounce off coral reefs!
	for j in [Vector2(760, 360), Vector2(1280, 340), Vector2(2320, 460), Vector2(2760, 310),
			Vector2(3280, 410), Vector2(4440, 390), Vector2(5160, 310), Vector2(5480, 390), Vector2(6840, 370)]:
		add_child(SeaCreature.make("jelly", j))
	for a in [Vector2(1020, 480), Vector2(2680, 420), Vector2(3560, 360), Vector2(4780, 465),
			Vector2(5780, 365), Vector2(6500, 460), Vector2(7140, 390)]:
		add_child(SeaCreature.make("angler", a))

	add_exit(Vector2(7440.0, ground_y))


func _add_puzzle(group: int, gate_x: float, lantern_pos: Array) -> void:
	_next[group] = 0
	_puzzles[group] = []
	for i in lantern_pos.size():
		var l := Lantern.new()
		l.index = i
		l.group = group
		l.position = lantern_pos[i]
		add_child(l)
		_puzzles[group].append(l)
	var gate_body := add_platform(Rect2(gate_x, 195.0, 28.0, 365.0), "", false)
	_gate_bodies[group] = gate_body
	var stones: Array = []
	for y in [250.0, 330.0, 410.0, 490.0]:
		var s := AnimatedSprite2D.new()
		SpriteKit.apply(s, "res://Level/Indigo/Assets/gate.png", "closed")
		s.position = Vector2(gate_x + 14.0, y)
		add_child(s)
		stones.append(s)
	_gates[group] = stones


func lantern_touched(l: Lantern) -> void:
	var group: int = l.group
	if l.index == _next[group]:
		l.set_lit(true)
		_next[group] += 1
		Sfx.play_jitter("light_on", -4.0, 1.0 + 0.1 * l.index)
		if _next[group] >= _puzzles[group].size():
			_open_gate(group)
	else:
		for other in _puzzles[group]:
			other.set_lit(false)
		_next[group] = 0
		Sfx.play("menu_error", -4.0)
		hud.message("The lights go out — follow the glowing pip count (1, 2, 3...)")


func _open_gate(group: int) -> void:
	for s in _gates[group]:
		s.play("open")
	if _gate_bodies.has(group) and is_instance_valid(_gate_bodies[group]):
		_gate_bodies[group].queue_free()
		_gate_bodies.erase(group)
	Sfx.play("gate_open", -2.0)
	hud.message("The stone gate opens!")


func _on_collect(kind: String) -> void:
	if kind == "crystal":
		Sfx.play("crystal", -2.0)


func _after_ready() -> void:
	player.set_swim(true)
	player.set_aura(1.3, 3.6)
	hud.set_count_icon("res://Collectables/crystal_indigo.png")
	hud.message("Follow the bubble streams & light lanterns in pip order!", 2.8)
