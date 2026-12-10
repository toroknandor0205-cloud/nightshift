extends Node
## Central audio manager. Uses generated tones / silence fallbacks so the game
## remains fully playable without external audio assets.

signal volumes_changed()

var master_volume: float = 0.8
var music_volume: float = 0.5
var effects_volume: float = 0.8

var _engine_player: AudioStreamPlayer
var _ui_player: AudioStreamPlayer
var _ambience_player: AudioStreamPlayer

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_engine_player = AudioStreamPlayer.new()
	_engine_player.name = "EnginePlayer"
	add_child(_engine_player)
	_ui_player = AudioStreamPlayer.new()
	_ui_player.name = "UIPlayer"
	add_child(_ui_player)
	_ambience_player = AudioStreamPlayer.new()
	_ambience_player.name = "AmbiencePlayer"
	add_child(_ambience_player)
	_apply_volumes()

func _apply_volumes() -> void:
	master_volume = float(GameState.settings.get("master_volume", 0.8))
	music_volume = float(GameState.settings.get("music_volume", 0.5))
	effects_volume = float(GameState.settings.get("effects_volume", 0.8))
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), linear_to_db(master_volume))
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

func play_ui_click() -> void:
	pass

func play_delivery_complete() -> void:
	pass

func update_engine(speed_kmh: float, throttle: float) -> void:
	pass

func set_rain(enabled: bool) -> void:
	pass
