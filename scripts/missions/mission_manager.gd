extends Node
## Manages delivery missions: definition, acceptance, completion, rewards.

signal mission_accepted(mission: Dictionary)
signal mission_completed(mission: Dictionary, reward: float)
signal mission_failed(mission: Dictionary, reason: String)
signal missions_refreshed()

var missions: Array[Dictionary] = [
	{
		"id": "m01_depot_to_cafe",
		"title": "Late Night Coffee Run",
		"description": "Deliver specialty beans to the all-night cafe on Maple Street.",
		"pickup": Vector3(0.0, 0.0, 0.0),
		"destination": Vector3(42.0, 0.0, -28.0),
		"destination_name": "Maple Street Cafe",
		"base_reward": 28.0,
		"estimated_distance": 0.55,
		"package": "Specialty coffee beans (2 kg)"
	},
	{
		"id": "m02_depot_to_apartment",
		"title": "Apartment 4B",
		"description": "Medication that needs careful handling.",
		"pickup": Vector3(0.0, 0.0, 0.0),
		"destination": Vector3(-35.0, 0.0, 22.0),
		"destination_name": "Riverside Apartments, 4B",
		"base_reward": 35.0,
		"estimated_distance": 0.48,
		"package": "Prescription package"
	},
	{
		"id": "m03_depot_to_office",
		"title": "After-Hours Documents",
		"description": "Legal documents for the night-shift clerk.",
		"pickup": Vector3(0.0, 0.0, 0.0),
		"destination": Vector3(18.0, 0.0, 55.0),
		"destination_name": "Greyford Business Center",
		"base_reward": 42.0,
		"estimated_distance": 0.62,
		"package": "Sealed documents"
	},
	{
		"id": "m04_depot_to_garage",
		"title": "Parts Drop",
		"description": "Spare parts for the repair garage on Industrial Way.",
		"pickup": Vector3(0.0, 0.0, 0.0),
		"destination": Vector3(-48.0, 0.0, -40.0),
		"destination_name": "Industrial Way Garage",
		"base_reward": 38.0,
		"estimated_distance": 0.70,
		"package": "Auto parts crate"
	},
	{
		"id": "m05_depot_to_shop",
		"title": "Corner Shop Restock",
		"description": "Night restock for the 24-hour corner shop.",
		"pickup": Vector3(0.0, 0.0, 0.0),
		"destination": Vector3(25.0, 0.0, 12.0),
		"destination_name": "Central Avenue Corner Shop",
		"base_reward": 32.0,
		"estimated_distance": 0.35,
		"package": "Mixed dry goods"
	}
]

var active_mission: Dictionary = {}
var delivery_zone_radius: float = 4.5

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func get_available_missions() -> Array[Dictionary]:
	var available: Array[Dictionary] = []
	for m in missions:
		if not GameState.has_completed(m.id) and GameState.current_mission_id != m.id:
			available.append(m)
	return available

func get_mission_by_id(id: String) -> Dictionary:
	for m in missions:
		if m.id == id:
			return m
	return {}

func accept_mission(mission_id: String) -> bool:
	if GameState.current_mission_id != "":
		return false
	var m := get_mission_by_id(mission_id)
	if m.is_empty():
		return false
	if GameState.has_completed(mission_id):
		return false
	GameState.current_mission_id = mission_id
	active_mission = m.duplicate(true)
	mission_accepted.emit(active_mission)
	GameState.mission_updated.emit(active_mission)
	return true

func get_active_mission() -> Dictionary:
	if GameState.current_mission_id == "":
		return {}
	if active_mission.is_empty() or active_mission.get("id", "") != GameState.current_mission_id:
		active_mission = get_mission_by_id(GameState.current_mission_id)
	return active_mission

func is_in_delivery_zone(player_pos: Vector3) -> bool:
	var m := get_active_mission()
	if m.is_empty():
		return false
	var dest: Vector3 = m.destination
	var dist := Vector2(player_pos.x, player_pos.z).distance_to(Vector2(dest.x, dest.z))
	return dist <= delivery_zone_radius

func complete_active_mission() -> float:
	var m := get_active_mission()
	if m.is_empty():
		return 0.0
	var reward := Economy.calculate_delivery_reward(
		float(m.base_reward),
		float(m.estimated_distance),
		0.0
	)
	Economy.pay_delivery(reward)
	GameState.mark_mission_complete(m.id)
	mission_completed.emit(m, reward)
	active_mission = {}
	GameState.mission_updated.emit({})
	return reward

func cancel_active_mission() -> void:
	if GameState.current_mission_id != "":
		var m := get_active_mission()
		GameState.current_mission_id = ""
		active_mission = {}
		mission_failed.emit(m, "cancelled")
		GameState.mission_updated.emit({})

func get_destination_position() -> Vector3:
	var m := get_active_mission()
	if m.is_empty():
		return Vector3.ZERO
	return m.destination
