extends CanvasLayer
## Pixel-dissolve scene transitions (autoload "Transition").

var _rect: ColorRect
var _mat: ShaderMaterial
var _busy := false


func _ready() -> void:
	layer = 120
	process_mode = Node.PROCESS_MODE_ALWAYS
	_mat = ShaderMaterial.new()
	_mat.shader = load("res://Scripts/dissolve.gdshader")
	_rect = ColorRect.new()
	_rect.color = Color("#07040a")
	_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rect.material = _mat
	_rect.visible = false
	add_child(_rect)
	_set_progress(0.0)


func _set_progress(v: float) -> void:
	_mat.set_shader_parameter("progress", v)


func is_busy() -> bool:
	return _busy


func change_scene(path: String, duration := 0.32) -> void:
	if _busy:
		return
	_busy = true
	_rect.visible = true
	var t := create_tween()
	t.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	t.tween_method(_set_progress, 0.0, 1.0, duration)
	await t.finished
	get_tree().paused = false
	get_tree().change_scene_to_file(path)
	await get_tree().process_frame
	await get_tree().process_frame
	var t2 := create_tween()
	t2.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	t2.tween_method(_set_progress, 1.0, 0.0, duration)
	await t2.finished
	_rect.visible = false
	_busy = false
