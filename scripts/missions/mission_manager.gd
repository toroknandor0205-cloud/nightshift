extends Node
## Delivery missions across the expanded Greyford district.

signal mission_accepted(mission: Dictionary)
signal mission_completed(mission: Dictionary, reward: float)
signal mission_failed(mission: Dictionary, reason: String)

var missions: Array[Dictionary] = [
	{"id": "m01", "title": "Maple Café", "description": "Specialty beans for the night café.",
	 "pickup": Vector3(0,0,0), "destination": Vector3(42,0,-28), "destination_name": "Maple Street Café",
	 "base_reward": 28.0, "estimated_distance": 0.55, "package": "Coffee beans"},
	{"id": "m02", "title": "Apartment 4B", "description": "Prescription drop.",
	 "pickup": Vector3(0,0,0), "destination": Vector3(-35,0,22), "destination_name": "Riverside 4B",
	 "base_reward": 35.0, "estimated_distance": 0.48, "package": "Medicine"},
	{"id": "m03", "title": "Business Center", "description": "Sealed documents.",
	 "pickup": Vector3(0,0,0), "destination": Vector3(18,0,55), "destination_name": "Greyford BC",
	 "base_reward": 42.0, "estimated_distance": 0.62, "package": "Documents"},
	{"id": "m04", "title": "Industrial Parts", "description": "Parts for the garage.",
	 "pickup": Vector3(0,0,0), "destination": Vector3(-48,0,-40), "destination_name": "Industrial Garage",
	 "base_reward": 38.0, "estimated_distance": 0.7, "package": "Auto parts"},
	{"id": "m05", "title": "Corner Shop", "description": "Night restock.",
	 "pickup": Vector3(0,0,0), "destination": Vector3(25,0,12), "destination_name": "Central Corner",
	 "base_reward": 32.0, "estimated_distance": 0.35, "package": "Dry goods"},
	{"id": "m06", "title": "East Block Clinic", "description": "Medical supplies across district.",
	 "pickup": Vector3(0,0,0), "destination": Vector3(95,0,40), "destination_name": "East Clinic",
	 "base_reward": 55.0, "estimated_distance": 1.1, "package": "Supplies"},
	{"id": "m07", "title": "West Depot Run", "description": "Long haul to the west yards.",
	 "pickup": Vector3(0,0,0), "destination": Vector3(-90,0,-55), "destination_name": "West Yards",
	 "base_reward": 62.0, "estimated_distance": 1.25, "package": "Crate"},
	{"id": "m08", "title": "South Quay", "description": "Night drop by the quay.",
	 "pickup": Vector3(0,0,0), "destination": Vector3(70,0,-95), "destination_name": "South Quay",
	 "base_reward": 58.0, "estimated_distance": 1.15, "package": "Sealed box"},
]

var active_mission: Dictionary = {}
var delivery_zone_radius: float = 5.0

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
	if m.is_empty() or GameState.has_completed(mission_id):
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
	return Vector2(player_pos.x, player_pos.z).distance_to(Vector2(dest.x, dest.z)) <= delivery_zone_radius

func complete_active_mission() -> float:
	var m := get_active_mission()
	if m.is_empty():
		return 0.0
	var reward := Economy.calculate_delivery_reward(float(m.base_reward), float(m.estimated_distance), 0.0)
	Economy.pay_delivery(reward)
	GameState.mark_mission_complete(m.id)
	mission_completed.emit(m, reward)
	active_mission = {}
	GameState.mission_updated.emit({})
	return reward

func get_destination_position() -> Vector3:
	var m := get_active_mission()
	if m.is_empty():
		return Vector3.ZERO
	return m.destination
