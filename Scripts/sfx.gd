extends Node
## Sound effects and music (autoload "Sfx"). Missing audio files are skipped silently.

const SFX_DIR := "res://Audio/SFX/"
const MUSIC_DIR := "res://Audio/Music/"

var _pool: Array[AudioStreamPlayer] = []
var _tracks: Array[AudioStreamPlayer] = []
var _track_idx := 0
var _music_name := ""
var _cache: Dictionary = {}


func _ready() -> void:
	for i in 12:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_pool.append(p)
	for i in 2:
		var m := AudioStreamPlayer.new()
		add_child(m)
		_tracks.append(m)


func apply_volumes() -> void:
	var m := _music_db()
	for t in _tracks:
		if t.playing:
			t.volume_db = m


func _music_db() -> float:
	return linear_to_db(maxf(Global.settings.music, 0.0001))


func _stream(path: String, loop: bool) -> AudioStream:
	var key := path + ("#loop" if loop else "")
	if _cache.has(key):
		return _cache[key]
	var s: AudioStream = null
	if ResourceLoader.exists(path):
		s = load(path)
		if loop:
			if s is AudioStreamWAV:
				var w := s as AudioStreamWAV
				w.loop_mode = AudioStreamWAV.LOOP_FORWARD
				w.loop_begin = 0
				w.loop_end = int(w.get_length() * float(w.mix_rate))
			elif s is AudioStreamMP3:
				(s as AudioStreamMP3).loop = true
	_cache[key] = s
	return s


func play(sfx_name: String, volume_db := 0.0, pitch := 1.0) -> void:
	if Global.settings.sfx <= 0.01:
		return
	var loop := sfx_name.ends_with("_loop")
	var s := _stream(SFX_DIR + "sfx_" + sfx_name + ".wav", loop)
	if s == null:
		return
	var target: AudioStreamPlayer = null
	for p in _pool:
		if not p.playing:
			target = p
			break
	if target == null:
		target = _pool[0]
	target.stream = s
	target.volume_db = volume_db + linear_to_db(maxf(Global.settings.sfx, 0.0001))
	target.pitch_scale = pitch
	target.play()


## Plays with a random pitch variation, useful for repeated hits and pickups.
func play_jitter(sfx_name: String, volume_db := 0.0, pitch := 1.0, jitter := 0.06) -> void:
	play(sfx_name, volume_db, pitch * randf_range(1.0 - jitter, 1.0 + jitter))


## Returns a looping player for ambient sounds that must be stopped manually.
func loop_player(sfx_name: String, volume_db := -6.0) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.stream = _stream(SFX_DIR + "sfx_" + sfx_name + ".wav", true)
	p.volume_db = volume_db + linear_to_db(maxf(Global.settings.sfx, 0.0001))
	add_child(p)
	if p.stream != null:
		p.play()
	return p


func music(track: String, fade := 0.8) -> void:
	if track == _music_name:
		return
	_music_name = track
	var path := MUSIC_DIR + "music_" + track + ".wav"
	if track == "red":
		path = "res://Audio/Music/lvl1.mp3"
	var s := _stream(path, true)
	var old := _tracks[_track_idx]
	_track_idx = 1 - _track_idx
	var nxt := _tracks[_track_idx]
	nxt.stream = s
	nxt.volume_db = -40.0
	if s != null:
		nxt.play()
		var t := create_tween()
		t.tween_property(nxt, "volume_db", _music_db(), fade)
	if old.playing:
		var t2 := create_tween()
		t2.tween_property(old, "volume_db", -40.0, fade)
		t2.tween_callback(old.stop)


func stop_music(fade := 0.5) -> void:
	_music_name = ""
	for t in _tracks:
		if t.playing:
			var tw := create_tween()
			tw.tween_property(t, "volume_db", -40.0, fade)
			tw.tween_callback(t.stop)
