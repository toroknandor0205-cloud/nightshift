extends Node
## Global game state singleton. Holds runtime state that persists across scenes
## but is not part of the permanent save (session flags, current scene context).

signal money_changed(new_amount: float)
signal fuel_changed(new_amount: float)
signal condition_changed(new_amount: float)
signal mission_updated(mission: Dictionary)
signal game_paused(is_paused: bool)

const STARTING_MONEY := 120.0
const STARTING_FUEL := 45.0
const MAX_FUEL := 60.0
const STARTING_CONDITION := 100.0
const MAX_CONDITION := 100.0

var money: float = STARTING_MONEY:
	set(value):
		money = maxf(0.0, value)
		money_changed.emit(money)

var fuel: float = STARTING_FUEL:
	set(value):
		fuel = clampf(value, 0.0, MAX_FUEL)
		fuel_changed.emit(fuel)

var condition: float = STARTING_CONDITION:
	set(value):
		condition = clampf(value, 0.0, MAX_CONDITION)
		condition_changed.emit(condition)

var current_mission_id: String = ""
var completed_missions: Array[String] = []
var vehicle_upgrades: Dictionary = {
	"engine": 0,
	"tires": 0,
	"suspension": 0,
	"cosmetics": 0
}
var settings: Dictionary = {
	"graphics_quality": 1,
	"shadows": true,
	"resolution_scale": 1.0,
	"camera_sensitivity": 1.0,
	"master_volume": 0.8,
	"music_volume": 0.5,
	"effects_volume": 0.8,
	"touch_sensitivity": 1.0,
	"rain_enabled": false
}

var is_paused: bool = false
var is_in_game: bool = false
var player_position: Vector3 = Vector3.ZERO
var player_rotation_y: float = 0.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func reset_to_new_game() -> void:
	money = STARTING_MONEY
	fuel = STARTING_FUEL
	condition = STARTING_CONDITION
	current_mission_id = ""
	completed_missions.clear()
	vehicle_upgrades = {"engine": 0, "tires": 0, "suspension": 0, "cosmetics": 0}
	player_position = Vector3(0, 0.5, 8)
	player_rotation_y = 0.0
	is_in_game = false
	is_paused = false

func add_money(amount: float) -> void:
	money += amount

func spend_money(amount: float) -> bool:
	if money >= amount:
		money -= amount
		return true
	return false

func consume_fuel(amount: float) -> void:
	fuel = maxf(0.0, fuel - amount)

func apply_damage(amount: float) -> void:
	condition = maxf(0.0, condition - amount)

func repair(amount: float) -> void:
	condition = minf(MAX_CONDITION, condition + amount)

func set_paused(paused: bool) -> void:
	is_paused = paused
	get_tree().paused = paused
	game_paused.emit(paused)

func mark_mission_complete(mission_id: String) -> void:
	if mission_id not in completed_missions:
		completed_missions.append(mission_id)
	current_mission_id = ""

func has_completed(mission_id: String) -> bool:
	return mission_id in completed_missions

func get_upgrade_level(upgrade: String) -> int:
	return vehicle_upgrades.get(upgrade, 0)

func set_upgrade_level(upgrade: String, level: int) -> void:
	vehicle_upgrades[upgrade] = level
