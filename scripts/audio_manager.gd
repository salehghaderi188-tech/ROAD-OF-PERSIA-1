extends Node
class_name RoadAudioManager
const RATE := 22050.0
var engine_player: AudioStreamPlayer
var music_player: AudioStreamPlayer
var engine_playback: AudioStreamGeneratorPlayback
var music_playback: AudioStreamGeneratorPlayback
var engine_phase := 0.0
var music_phase := 0.0
var bass_phase := 0.0
var speed_ratio := 0.0
var music_cursor := 0

func _ready() -> void:
	_bus("Music")
	_bus("SFX")
	engine_player=AudioStreamPlayer.new()
	engine_player.name="EngineGenerator"
	engine_player.bus="SFX"
	var es := AudioStreamGenerator.new()
	es.mix_rate=RATE
	es.buffer_length=0.22
	engine_player.stream=es
	add_child(engine_player)
	engine_player.play()
	engine_playback=engine_player.get_stream_playback() as AudioStreamGeneratorPlayback
	music_player=AudioStreamPlayer.new()
	music_player.name="MenuMusicGenerator"
	music_player.bus="Music"
	var ms := AudioStreamGenerator.new()
	ms.mix_rate=RATE
	ms.buffer_length=0.35
	music_player.stream=ms
	add_child(music_player)
	music_player.play()
	music_playback=music_player.get_stream_playback() as AudioStreamGeneratorPlayback

func _exit_tree() -> void:
	if engine_player != null:
		engine_player.stop()
	if music_player != null:
		music_player.stop()
	engine_playback = null
	music_playback = null

func set_engine_speed(value: float) -> void:
	speed_ratio=clampf(value,0.0,1.35)

func _process(_delta: float) -> void:
	_fill_engine()
	_fill_music()

func _bus(name: String) -> void:
	if AudioServer.get_bus_index(name)>=0:
		return
	var index := AudioServer.bus_count
	AudioServer.add_bus(index)
	AudioServer.set_bus_name(index,name)
	AudioServer.set_bus_send(index,"Master")

func _fill_engine() -> void:
	if engine_playback==null:
		return
	var count := mini(engine_playback.get_frames_available(),1024)
	if count<=0:
		return
	var data := PackedVector2Array()
	data.resize(count)
	var hz := 43.0+speed_ratio*112.0
	for i in range(count):
		engine_phase=fposmod(engine_phase+TAU*hz/RATE,TAU)
		var s := (sin(engine_phase)*0.105+sin(engine_phase*2.03)*0.035)*(0.45+speed_ratio*0.65)
		data[i]=Vector2(s,s)
	engine_playback.push_buffer(data)

func _fill_music() -> void:
	if music_playback==null:
		return
	var count := mini(music_playback.get_frames_available(),1024)
	if count<=0:
		return
	var data := PackedVector2Array()
	data.resize(count)
	# Original synthesized menu theme: melodic lead, warm bass and a soft beat.
	var melody := [220.0,261.63,329.63,293.66,196.0,246.94,293.66,261.63]
	var bass := [110.0,130.81,82.41,98.0]
	var beat_length := RATE * 0.48
	for i in range(count):
		var beat_index := int(float(music_cursor) / beat_length)
		var step := beat_index % melody.size()
		var bass_step := beat_index % bass.size()
		var beat_phase := fposmod(float(music_cursor) / beat_length, 1.0)
		music_phase = fposmod(music_phase + TAU * melody[step] / RATE, TAU)
		bass_phase = fposmod(bass_phase + TAU * bass[bass_step] / RATE, TAU)
		var note_envelope := 0.28 + 0.72 * sin(PI * beat_phase)
		var kick := exp(-beat_phase * 19.0) * sin(TAU * beat_phase * 3.0) * 0.035
		var s := sin(music_phase) * 0.072 * note_envelope + sin(bass_phase) * 0.032 + kick
		data[i] = Vector2(s, s)
		music_cursor += 1
	music_playback.push_buffer(data)
