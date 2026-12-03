extends Node
class_name RoadAudioManager
const RATE := 22050.0
var engine_player: AudioStreamPlayer
var music_player: AudioStreamPlayer
var engine_playback: AudioStreamGeneratorPlayback
var music_playback: AudioStreamGeneratorPlayback
var engine_phase := 0.0
var music_phase := 0.0
var speed_ratio := 0.0
var music_cursor := 0

func _ready() -> void:
	_bus("Music")
	_bus("SFX")
	engine_player=AudioStreamPlayer.new()
	engine_player.bus="SFX"
	var es := AudioStreamGenerator.new()
	es.mix_rate=RATE
	es.buffer_length=0.22
	engine_player.stream=es
	add_child(engine_player)
	engine_player.play()
	engine_playback=engine_player.get_stream_playback() as AudioStreamGeneratorPlayback
	music_player=AudioStreamPlayer.new()
	music_player.bus="Music"
	var ms := AudioStreamGenerator.new()
	ms.mix_rate=RATE
	ms.buffer_length=0.35
	music_player.stream=ms
	add_child(music_player)
	music_player.play()
	music_playback=music_player.get_stream_playback() as AudioStreamGeneratorPlayback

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
	var notes := [110.0,130.81,164.81,146.83,98.0,123.47,155.56,130.81]
	for i in range(count):
		var beat := int(float(music_cursor)/(RATE*1.25))%notes.size()
		music_phase=fposmod(music_phase+TAU*notes[beat]/RATE,TAU)
		var envelope := 0.5+0.5*sin(TAU*float(music_cursor)/(RATE*5.0))
		var s := sin(music_phase)*0.018*envelope
		data[i]=Vector2(s,s)
		music_cursor+=1
	music_playback.push_buffer(data)
