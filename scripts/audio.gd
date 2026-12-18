class_name TacticalAudio
extends Node

var sounds: Dictionary = {}
var pool: Array[AudioStreamPlayer3D] = []
var ui_player: AudioStreamPlayer
var cursor = 0
var volume: float = 0.65

func _ready() -> void:
	for id in ["AK-47","M4A1-S","AWP","Desert Eagle","reload","step_stone","step_metal","explosion","ui","impact","plant"]:
		sounds[id] = synthesize(id)
	for i in range(32):
		var p = AudioStreamPlayer3D.new()
		p.max_distance = 100
		p.unit_size = 7
		add_child(p)
		pool.append(p)
	ui_player = AudioStreamPlayer.new()
	add_child(ui_player)

func play_at(id: String,p: Vector3,loudness: float = 0.0) -> void:
	if DisplayServer.get_name()=="headless": return
	if not sounds.has(id): return
	var player = pool[cursor % pool.size()]
	cursor += 1
	player.global_position = p
	player.stream = sounds[id]
	player.volume_db = linear_to_db(maxf(0.001,volume)) + loudness
	player.play()

func click() -> void:
	if DisplayServer.get_name()=="headless": return
	ui_player.stream = sounds.ui
	ui_player.volume_db = linear_to_db(maxf(0.001,volume))-10
	ui_player.play()

func synthesize(id: String) -> AudioStreamWAV:
	var rng = RandomNumberGenerator.new()
	rng.seed = id.hash()
	var seconds = 0.22
	if id == "explosion": seconds = 1.25
	if id == "reload": seconds = 0.55
	if id.begins_with("step"): seconds = 0.11
	if id == "ui" or id == "impact": seconds = 0.065
	var rate = 22050
	var bytes = PackedByteArray()
	bytes.resize(int(rate*seconds)*2)
	var filtered = 0.0
	for i in range(bytes.size()/2):
		var t = float(i)/rate
		var envelope = exp(-t*(7.0 if id == "explosion" else 24.0))
		var noise = rng.randf_range(-1,1)
		filtered = lerpf(filtered,noise,0.11 if id == "explosion" else 0.7)
		var value = filtered*0.6 + sin(t*TAU*(64.0 if id == "AWP" else 115.0))*0.35
		if id == "M4A1-S": value *= 0.5
		if id == "reload":
			envelope = exp(-fmod(t,0.17)*95.0)*0.4
			value = noise
		if id.begins_with("step"):
			value = filtered*0.45+sin(t*TAU*(340 if id == "step_metal" else 95))*0.3
		if id == "ui" or id == "plant": value = sin(t*TAU*880)*0.18
		bytes.encode_s16(i*2,int(clampf(value*envelope,-1,1)*25000))
	var sound = AudioStreamWAV.new()
	sound.format = AudioStreamWAV.FORMAT_16_BITS
	sound.mix_rate = rate
	sound.data = bytes
	return sound
