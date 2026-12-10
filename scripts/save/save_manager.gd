extends Node
## Local JSON save system with versioning and safe load validation.

const SAVE_VERSION := 1
const SAVE_PATH := "user://nightshift_save.json"
const BACKUP_PATH := "user://nightshift_save.bak.json"

signal save_completed(success: bool)
signal load_completed(success: bool)

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)

func save_game() -> bool:
	var data := {
		"version": SAVE_VERSION,
		"timestamp": Time.get_unix_time_from_system(),
		"money": GameState.money,
		"fuel": GameState.fuel,
		"condition": GameState.condition,
		"current_mission_id": GameState.current_mission_id,
		"completed_missions": GameState.completed_missions.duplicate(),
		"vehicle_upgrades": GameState.vehicle_upgrades.duplicate(),
		"settings": GameState.settings.duplicate(),
		"player_position": {
			"x": GameState.player_position.x,
			"y": GameState.player_position.y,
			"z": GameState.player_position.z
		},
		"player_rotation_y": GameState.player_rotation_y
	}
	var json_text := JSON.stringify(data, "\t")
	var tmp_path := SAVE_PATH + ".tmp"
	var file := FileAccess.open(tmp_path, FileAccess.WRITE)
	if file == null:
		push_error("SaveManager: cannot open temp save file")
		save_completed.emit(false)
		return false
	file.store_string(json_text)
	file.close()
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.copy_absolute(SAVE_PATH, BACKUP_PATH)
	var err := DirAccess.rename_absolute(tmp_path, SAVE_PATH)
	if err != OK:
		push_error("SaveManager: rename failed: %s" % error_string(err))
		save_completed.emit(false)
		return false
	save_completed.emit(true)
	return true

func load_game() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		load_completed.emit(false)
		return false
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		push_error("SaveManager: cannot open save file")
		load_completed.emit(false)
		return false
	var json_text := file.get_as_text()
	file.close()
	var json := JSON.new()
	var err := json.parse(json_text)
	if err != OK:
		push_error("SaveManager: JSON parse error: %s" % json.get_error_message())
		return _try_load_backup()
	var data: Variant = json.data
	if typeof(data) != TYPE_DICTIONARY:
		push_error("SaveManager: root is not a dictionary")
		return _try_load_backup()
	var dict: Dictionary = data
	if not _validate_save(dict):
		push_error("SaveManager: validation failed")
		return _try_load_backup()
	_apply_save(dict)
	load_completed.emit(true)
	return true

func _try_load_backup() -> bool:
	if not FileAccess.file_exists(BACKUP_PATH):
		load_completed.emit(false)
		return false
	var file := FileAccess.open(BACKUP_PATH, FileAccess.READ)
	if file == null:
		load_completed.emit(false)
		return false
	var json_text := file.get_as_text()
	file.close()
	var json := JSON.new()
	if json.parse(json_text) != OK:
		load_completed.emit(false)
		return false
	var data: Variant = json.data
	if typeof(data) != TYPE_DICTIONARY or not _validate_save(data):
		load_completed.emit(false)
		return false
	_apply_save(data)
	DirAccess.copy_absolute(BACKUP_PATH, SAVE_PATH)
	load_completed.emit(true)
	return true

func _validate_save(data: Dictionary) -> bool:
	if not data.has("version"):
		return false
	var ver: int = int(data.get("version", 0))
	if ver < 1 or ver > SAVE_VERSION:
		return false
	for key in ["money", "fuel", "condition"]:
		if not data.has(key) or typeof(data[key]) not in [TYPE_FLOAT, TYPE_INT]:
			return false
	return true

func _apply_save(data: Dictionary) -> void:
	GameState.money = float(data.get("money", GameState.STARTING_MONEY))
	GameState.fuel = float(data.get("fuel", GameState.STARTING_FUEL))
	GameState.condition = float(data.get("condition", GameState.STARTING_CONDITION))
	GameState.current_mission_id = str(data.get("current_mission_id", ""))
	var completed: Array = data.get("completed_missions", [])
	GameState.completed_missions.clear()
	for id in completed:
		GameState.completed_missions.append(str(id))
	var upgrades: Dictionary = data.get("vehicle_upgrades", {})
	for k in GameState.vehicle_upgrades.keys():
		GameState.vehicle_upgrades[k] = int(upgrades.get(k, 0))
	var settings: Dictionary = data.get("settings", {})
	for k in GameState.settings.keys():
		if settings.has(k):
			GameState.settings[k] = settings[k]
	var pos: Dictionary = data.get("player_position", {})
	GameState.player_position = Vector3(
		float(pos.get("x", 0.0)),
		float(pos.get("y", 0.5)),
		float(pos.get("z", 8.0))
	)
	GameState.player_rotation_y = float(data.get("player_rotation_y", 0.0))

func delete_save() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)
	if FileAccess.file_exists(BACKUP_PATH):
		DirAccess.remove_absolute(BACKUP_PATH)
