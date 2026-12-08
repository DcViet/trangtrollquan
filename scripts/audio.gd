extends Node
## Âm thanh (autoload "Audio"): bus Music / Sfx của Godot, nối với thanh trượt trong Cài đặt.
## File âm thanh đặt ở assets/audio/sfx/<tên>.ogg và assets/audio/music/<tên>.ogg
## (gói CC0 của Kenney — xem README). Thiếu file thì lặng, không lỗi.

const SFX_DIR := "res://assets/audio/sfx/"
const MUSIC_DIR := "res://assets/audio/music/"
const POOL := 8

var sfx_players: Array[AudioStreamPlayer] = []
var music_player: AudioStreamPlayer
var cache := {}
var current_music := ""


func _ready() -> void:
	for n in ["Music", "Sfx"]:
		if AudioServer.get_bus_index(n) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, n)
	for i in POOL:
		var p := AudioStreamPlayer.new()
		p.bus = "Sfx"
		add_child(p)
		sfx_players.append(p)
	music_player = AudioStreamPlayer.new()
	music_player.bus = "Music"
	add_child(music_player)


func _load(path: String) -> AudioStream:
	if cache.has(path):
		return cache[path]
	var s: AudioStream = null
	if ResourceLoader.exists(path):
		s = load(path)
	cache[path] = s
	return s


## Phát hiệu ứng: Audio.play("ui_click"), Audio.play("splash", 0.8, 1.1)
func play(name: String, volume := 1.0, pitch := 1.0) -> void:
	var s := _load(SFX_DIR + name + ".ogg")
	if s == null:
		return
	for p in sfx_players:
		if not p.playing:
			p.stream = s
			p.volume_db = linear_to_db(volume)
			p.pitch_scale = pitch
			p.play()
			return
	sfx_players[0].stream = s
	sfx_players[0].play()


## Phát ngẫu nhiên một trong các biến thể: Audio.play_any("step", 3) -> step1..step3
func play_any(name: String, count: int, volume := 1.0) -> void:
	play("%s%d" % [name, randi() % count + 1], volume, randf_range(0.92, 1.08))


func music(name: String) -> void:
	if name == current_music:
		return
	current_music = name
	var s := _load(MUSIC_DIR + name + ".ogg")
	if s == null:
		music_player.stop()
		return
	music_player.stream = s
	music_player.play()


func set_volumes(music_v: float, sfx_v: float) -> void:
	_set_bus("Music", music_v)
	_set_bus("Sfx", sfx_v)


func _set_bus(bus: String, v: float) -> void:
	var i := AudioServer.get_bus_index(bus)
	if i < 0:
		return
	AudioServer.set_bus_mute(i, v <= 0.001)
	AudioServer.set_bus_volume_db(i, linear_to_db(maxf(v, 0.001)))
