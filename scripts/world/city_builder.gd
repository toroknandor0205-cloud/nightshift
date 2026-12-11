extends Node3D
## Expanded Greyford district — denser streets, more blocks, landmarks.

@onready var static_root: Node3D = $Static
@onready var lights_root: Node3D = $Lights
@onready var zones_root: Node3D = $DeliveryZones

var _mat_asphalt: StandardMaterial3D
var _mat_road_line: StandardMaterial3D
var _mat_sidewalk: StandardMaterial3D
var _mat_bldg: Array[StandardMaterial3D] = []
var _mat_window: StandardMaterial3D
var _mat_sign: StandardMaterial3D
var _mat_grass: StandardMaterial3D

func _ready() -> void:
	_create_materials()
	_build_ground()
	_build_road_grid()
	_build_blocks()
	_build_landmarks()
	_build_street_lights()
	_build_delivery_zones()
	_build_depot()
	_build_fuel_station()
	_build_garage()
	_build_park()

func _create_materials() -> void:
	_mat_asphalt = StandardMaterial3D.new()
	_mat_asphalt.albedo_color = Color(0.04, 0.045, 0.05)
	_mat_asphalt.roughness = 0.35
	_mat_asphalt.metallic = 0.55
	_mat_road_line = StandardMaterial3D.new()
	_mat_road_line.albedo_color = Color(0.92, 0.78, 0.12)
	_mat_road_line.roughness = 0.7
	_mat_road_line.emission_enabled = true
	_mat_road_line.emission = Color(0.45, 0.35, 0.05)
	_mat_road_line.emission_energy_multiplier = 0.35
	_mat_sidewalk = StandardMaterial3D.new()
	_mat_sidewalk.albedo_color = Color(0.16, 0.16, 0.18)
	_mat_sidewalk.roughness = 0.88
	for c in [
		Color(0.12, 0.13, 0.15), Color(0.10, 0.11, 0.14), Color(0.14, 0.13, 0.12),
		Color(0.11, 0.12, 0.16), Color(0.13, 0.12, 0.11), Color(0.09, 0.10, 0.12)
	]:
		var m := StandardMaterial3D.new()
		m.albedo_color = c
		m.roughness = 0.95
		m.metallic = 0.0
		_mat_bldg.append(m)
	_mat_window = StandardMaterial3D.new()
	_mat_window.albedo_color = Color(0.95, 0.78, 0.42)
	_mat_window.emission_enabled = true
	_mat_window.emission = Color(1.0, 0.72, 0.28)
	_mat_window.emission_energy_multiplier = 3.4
	_mat_window.roughness = 0.25
	_mat_sign = StandardMaterial3D.new()
	_mat_sign.albedo_color = Color(0.65, 0.12, 0.1)
	_mat_sign.emission_enabled = true
	_mat_sign.emission = Color(0.55, 0.08, 0.06)
	_mat_sign.emission_energy_multiplier = 1.4
	_mat_grass = StandardMaterial3D.new()
	_mat_grass.albedo_color = Color(0.08, 0.12, 0.07)
	_mat_grass.roughness = 0.95
