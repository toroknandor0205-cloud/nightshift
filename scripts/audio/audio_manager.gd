extends Node
## Stillway audio — procedural WAV built at runtime (no external files required).

signal volumes_changed()

var master_volume: float = 0.8
var music_volume: float = 0.5
var effects_volume: float = 0.8

var _engine: AudioStreamPlayer
var _ui: AudioStreamPlayer
var _sfx: AudioStreamPlayer
var _ambience: AudioStreamPlayer

var _stream_ui: AudioStreamWAV
var _stream_delivery: AudioStreamWAV
var _stream_package: AudioStreamWAV
var _stream_brake: AudioStreamWAV
var _stream_engine_idle: AudioStreamWAV
var _stream_engine_high: AudioStreamWAV
var _stream_ambience: AudioStreamWAV

var _engine_on: bool = false
const SR := 22050

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_engine = AudioStreamPlayer.new()
	add_child(_engine)
	_ui = AudioStreamPlayer.new()
	add_child(_ui)
	_sfx = AudioStreamPlayer.new()
	add_child(_sfx)
	_ambience = AudioStreamPlayer.new()
	add_child(_ambience)
	_build_all_streams()
	_apply_volumes()
	_start_ambience()

func _build_all_streams() -> void:
	_stream_ui = _tone_blip(1200.0, 0.06, 0.35)
	_stream_delivery = _chime()
	_stream_package = _tone_blip(180.0, 0.22, 0.3)
	_stream_brake = _noise_squeal(0.3)
	_stream_engine_idle = _engine_loop(42.0, 1.2, 0.55)
	_stream_engine_high = _engine_loop(72.0, 1.0, 0.7)
	_stream_ambience = _ambience_loop(4.0)
	for s in [_stream_engine_idle, _stream_engine_high, _stream_ambience]:
		if s:
			s.loop_mode = AudioStreamWAV.LOOP_FORWARD

func _samples_to_stream(samples: PackedFloat32Array) -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SR
	stream.stereo = false
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in samples.size():
		var v := int(clampf(samples[i], -1.0, 1.0) * 32767.0)
		bytes.encode_s16(i * 2, v)
	stream.data = bytes
	return stream

func _tone_blip(freq: float, dur: float, amp: float) -> AudioStreamWAV:
	var n := int(dur * SR)
	var samples := PackedFloat32Array()
	samples.resize(n)
	for i in n:
		var t := float(i) / SR
		var e := exp(-t * 35.0)
		samples[i] = amp * sin(TAU * freq * t) * e + amp * 0.4 * sin(TAU * freq * 2.0 * t) * e
	return _samples_to_stream(samples)

func _chime() -> AudioStreamWAV:
	var n := int(0.85 * SR)
	var samples := PackedFloat32Array()
	samples.resize(n)
	var notes := [523.25, 659.25, 783.99]
	for i in n:
		var t := float(i) / SR
		var s := 0.0
		for ni in notes.size():
			var start := ni * 0.12
			if t >= start:
				var local := t - start
				var f: float = notes[ni]
				s += 0.2 * sin(TAU * f * local) * exp(-local * 3.2)
		samples[i] = s
	return _samples_to_stream(samples)

func _noise_squeal(dur: float) -> AudioStreamWAV:
	var n := int(dur * SR)
	var samples := PackedFloat32Array()
	samples.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	for i in n:
		var t := float(i) / SR
		var f := 850.0 + 180.0 * sin(t * 28.0)
		var s := 0.1 * sin(TAU * f * t) * exp(-t * 3.5)
		s += 0.06 * (rng.randf() * 2.0 - 1.0) * exp(-t * 4.0)
		samples[i] = s
	return _samples_to_stream(samples)

func _engine_loop(base_hz: float, dur: float, amp: float) -> AudioStreamWAV:
	var n := int(dur * SR)
	var samples := PackedFloat32Array()
	samples.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(base_hz * 10)
	for i in n:
		var t := float(i) / SR
		var s := amp * 0.35 * sin(TAU * base_hz * t)
		s += amp * 0.22 * sin(TAU * base_hz * 2.0 * t)
		s += amp * 0.12 * sin(TAU * base_hz * 3.0 * t)
		s += amp * 0.06 * sin(TAU * (base_hz * 1.5) * t + 0.4)
		s += amp * 0.03 * (rng.randf() * 2.0 - 1.0)
		samples[i] = s
	return _samples_to_stream(samples)

func _ambience_loop(dur: float) -> AudioStreamWAV:
	var n := int(dur * SR)
	var samples := PackedFloat32Array()
	samples.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in n:
		var t := float(i) / SR
		var s := 0.035 * sin(TAU * 55.0 * t)
		s += 0.025 * sin(TAU * 73.0 * t + 0.5)
		s += 0.012 * (rng.randf() * 2.0 - 1.0)
		samples[i] = s
	return _samples_to_stream(samples)

func _apply_volumes() -> void:
	master_volume = float(GameState.settings.get("master_volume", 0.8))
	music_volume = float(GameState.settings.get("music_volume", 0.5))
	effects_volume = float(GameState.settings.get("effects_volume", 0.8))
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), linear_to_db(maxf(master_volume, 0.0001)))
	if _engine: _engine.volume_db = linear_to_db(maxf(effects_volume * 0.5, 0.0001))
	if _ui: _ui.volume_db = linear_to_db(maxf(effects_volume * 0.7, 0.0001))
	if _sfx: _sfx.volume_db = linear_to_db(maxf(effects_volume * 0.85, 0.0001))
	if _ambience: _ambience.volume_db = linear_to_db(maxf(music_volume * 0.4, 0.0001))
	volumes_changed.emit()

func set_master(v: float) -> void:
	GameState.settings["master_volume"] = clampf(v, 0.0, 1.0)
	_apply_volumes()

func set_music(v: float) -> void:
	GameState.settings["music_volume"] = clampf(v, 0.0, 1.0)
	_apply_volumes()

func set_effects(v: float) -> void:
	GameState.settings["effects_volume"] = clampf(v, 0.0, 1.0)
	_apply_volumes()

func _start_ambience() -> void:
	if _stream_ambience and _ambience:
		_ambience.stream = _stream_ambience
		_ambience.play()

func play_ui_click() -> void:
	if _stream_ui and _ui:
		_ui.stream = _stream_ui
		_ui.play()

func play_delivery_complete() -> void:
	if _stream_delivery and _sfx:
		_sfx.stream = _stream_delivery
		_sfx.play()

func play_package_load() -> void:
	if _stream_package and _sfx:
		_sfx.stream = _stream_package
		_sfx.play()

func play_brake() -> void:
	if _stream_brake and _sfx and not _sfx.playing:
		_sfx.stream = _stream_brake
		_sfx.play()

func update_engine(speed_kmh: float, throttle: float) -> void:
	if _engine == null:
		return
	var want := absf(throttle) > 0.05 or speed_kmh > 2.0
	if want and not _engine_on:
		_engine_on = true
		_engine.stream = _stream_engine_high if absf(throttle) > 0.4 else _stream_engine_idle
		if _engine.stream:
			_engine.play()
	elif not want and _engine_on:
		_engine_on = false
		_engine.stop()
	if _engine_on and _engine.playing:
		var pitch := 0.85 + clampf(speed_kmh / 120.0, 0.0, 0.55) + absf(throttle) * 0.2
		_engine.pitch_scale = pitch
		_engine.volume_db = linear_to_db(maxf(effects_volume * (0.3 + absf(throttle) * 0.35), 0.0001))

func set_rain(enabled: bool) -> void:
	if enabled and _ambience and not _ambience.playing and _stream_ambience:
		_ambience.stream = _stream_ambience
		_ambience.play()
