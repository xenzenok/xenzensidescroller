extends LevelBase
## Spectrum Sanctum (God Mode). The pure white form flies freely through all seven realms, untouchable.

const ZONE_NAMES := ["Opera Inferno", "Witchfire Woods", "Tempest Plains", "Swarm Run",
	"Skybound Assault", "Echo Abyss", "Final Spectrum"]
const ZONE_ART := [
	"res://Level/Red/Assets/opera_far.png",
	"res://Level/Orange/Assets/witchburn_far.png",
	"res://Level/Yellow/Assets/wasteland_far.png",
	"res://Level/Green/Assets/insects_far.png",
	"res://Level/Blue/Assets/skyward_far.png",
	"res://Level/Indigo/Assets/indigo_far.png",
	"res://Level/Violet/Assets/violet_far.png",
]
const ZONE_W := 1320.0

var _zone := -1
var _spark_t := 0.0


func _configure() -> void:
	level_index = 0
	level_title = "Spectrum Sanctum"
	target_count = 1
	collect_kind = "fragment"
	world_size = Vector2(ZONE_W * ZONE_NAMES.size(), 640.0)
	spawn_point = Vector2(200.0, 360.0)
	camera_top = 120.0
	camera_bottom = 620.0
	rim_color = Color.WHITE


const ZONE_COLLECT := ["treat", "orb", "lightning", "seed", "star", "crystal", "fragment"]
const ZONE_PLATS := [
	"res://Level/Red/Assets/opera_platform.png",
	"res://Level/Orange/Assets/witch_platform.png",
	"res://Level/Yellow/Assets/rubble_platform.png",
	"res://Level/Green/Assets/moss_platform.png",
	"res://Level/Violet/Assets/dream_platform.png",
	"res://Level/Indigo/Assets/coral_platform.png",
	"res://Level/Violet/Assets/dream_platform.png",
]


func _build_world() -> void:
	set_atmosphere("rainbow")
	for i in ZONE_ART.size():
		var tex := load(ZONE_ART[i]) as Texture2D
		if tex == null:
			continue
		for k in 2:
			var s := Sprite2D.new()
			s.texture = tex
			s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			var sx := (ZONE_W * 0.5) / float(tex.get_width())
			var sy := 512.0 / float(tex.get_height())
			s.scale = Vector2(sx, sy)
			s.position = Vector2(i * ZONE_W + ZONE_W * 0.25 + k * ZONE_W * 0.5, 380.0)
			s.z_index = -20
			add_child(s)
		# Floating sanctuary shrines & celebratory collectibles from each conquered realm!
		var base_x := i * ZONE_W + 320.0
		var pw := 64.0 if ZONE_PLATS[i].ends_with("dream_platform.png") else 128.0
		add_platform(Rect2(base_x, 420.0, pw, 18.0), ZONE_PLATS[i], true)
		add_platform(Rect2(base_x + 420.0, 320.0, pw, 18.0), ZONE_PLATS[i], true)
		for m in 4:
			add_pickup(ZONE_COLLECT[i], Vector2(base_x + 120.0 + float(m) * 210.0, 290.0 + sin(float(m) * 1.4) * 70.0))


func _after_ready() -> void:
	player.set_god(true)
	player.set_aura(1.4, 3.6)
	player.set_rim(Color.WHITE)
	Sfx.music("godmode")
	hud.message("God Mode — pure white form unlocked. Fly freely through all 7 realms (ESC to exit)", 4.0)


func _tick(delta: float) -> void:
	var z := clampi(int(player.global_position.x / ZONE_W), 0, ZONE_NAMES.size() - 1)
	if z != _zone:
		_zone = z
		hud.banner(ZONE_NAMES[z])
	_spark_t -= delta
	if _spark_t <= 0.0:
		_spark_t = 0.1
		Fx.sparkle(self, player.global_position + Vector2(randf_range(-170.0, 170.0), randf_range(-110.0, 110.0)),
			Palette.essence(z))
