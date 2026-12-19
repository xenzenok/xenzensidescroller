class_name SpriteKit
extends RefCounted
## Loads sprite sheets (horizontal strips) using their <name>.json sidecar.
##
## Sidecar keys: frame_w, frame_h, pivot, offset, anims {name: {from, count, fps | durations, loop}}.
## Frames are cached, so the same sheet can be applied to many sprites cheaply.

static var _cache: Dictionary = {}


static func texture(png: String) -> Texture2D:
	var tex := load(png) as Texture2D
	if tex == null:
		push_warning("SpriteKit: missing texture " + png)
	return tex


static func _meta(png: String) -> Dictionary:
	var side := png.get_basename() + ".json"
	if not FileAccess.file_exists(side):
		return {}
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(side))
	return parsed if parsed is Dictionary else {}


## Returns {frames, fw, fh, pivot, offset, anims}. Cached per png path.
static func sheet(png: String) -> Dictionary:
	if _cache.has(png):
		return _cache[png]
	var tex := texture(png)
	var data := _meta(png)
	var tw := tex.get_width() if tex != null else 1
	var th := tex.get_height() if tex != null else 1
	var fw := int(data.get("frame_w", tw))
	var fh := int(data.get("frame_h", th))
	var pivot_arr: Array = data.get("pivot", [fw * 0.5, fh * 0.5])
	var offset_arr: Array = data.get("offset", [0, 0])
	var anims: Dictionary = data.get("anims", {"default": {"from": 0, "count": 1, "fps": 1, "loop": false}})
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	for anim_name in anims:
		var a: Dictionary = anims[anim_name]
		frames.add_animation(anim_name)
		frames.set_animation_loop(anim_name, bool(a.get("loop", false)))
		var durs = a.get("durations", null)
		if durs is Array:
			frames.set_animation_speed(anim_name, 1.0)
		else:
			frames.set_animation_speed(anim_name, float(a.get("fps", 8.0)))
		var start := int(a.get("from", 0))
		var count := int(a.get("count", 1))
		for i in range(count):
			var at := AtlasTexture.new()
			at.atlas = tex
			at.region = Rect2((start + i) * fw, 0, fw, fh)
			var dur := 1.0
			if durs is Array and i < durs.size():
				dur = float(durs[i])
			frames.add_frame(anim_name, at, dur)
	var info := {
		"frames": frames,
		"fw": fw,
		"fh": fh,
		"pivot": Vector2(float(pivot_arr[0]), float(pivot_arr[1])),
		"offset": Vector2(float(offset_arr[0]), float(offset_arr[1])),
		"anims": anims,
	}
	_cache[png] = info
	return info


## Applies a sheet to an AnimatedSprite2D so that the sidecar pivot sits at the node origin.
static func apply(sprite: AnimatedSprite2D, png: String, anim := "") -> Dictionary:
	var info := sheet(png)
	sprite.sprite_frames = info.frames
	sprite.centered = false
	sprite.offset = -info.pivot + info.offset
	var names: PackedStringArray = info.frames.get_animation_names()
	var first := anim if anim != "" else names[0]
	sprite.animation = first
	sprite.play(first)
	return info


## Returns frame 0 of a sheet (or the plain texture if no sidecar exists) as a Texture2D.
static func first_frame(png: String) -> Texture2D:
	if png == "":
		return null
	var side := png.get_basename() + ".json"
	if FileAccess.file_exists(side):
		var info := sheet(png)
		var names: PackedStringArray = info.frames.get_animation_names()
		if names.size() > 0 and info.frames.get_frame_count(names[0]) > 0:
			return info.frames.get_frame_texture(names[0], 0)
	return texture(png)


## 9-slice info for StyleBoxTexture: {texture, left, right, top, bottom}.
static func nine(png: String) -> Dictionary:
	var data := _meta(png)
	var ns: Dictionary = data.get("nine_slice", {"left": 8, "right": 8, "top": 8, "bottom": 8})
	return {
		"texture": texture(png),
		"left": int(ns.get("left", 8)),
		"right": int(ns.get("right", 8)),
		"top": int(ns.get("top", 8)),
		"bottom": int(ns.get("bottom", 8)),
	}
