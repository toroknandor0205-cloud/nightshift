extends Node3D
## Builds a compact Greyford night district (modular boxes + lights).

@onready var static_root: Node3D = $Static
@onready var lights_root: Node3D = $Lights
@onready var zones_root: Node3D = $DeliveryZones

var _mat_asphalt: StandardMaterial3D
var _mat_sidewalk: StandardMaterial3D
var _mat_building_a: StandardMaterial3D
var _mat_building_b: StandardMaterial3D
var _mat_window: StandardMaterial3D
var _mat_sign: StandardMaterial3D

func _ready() -> void:
	_create_materials()
	_build_ground()
	_build_road_network()
	_build_buildings()
	_build_street_lights()
	_build_delivery_zones()
	_build_depot()
	_build_fuel_station()
	_build_garage()

func _create_materials() -> void:
	_mat_asphalt = StandardMaterial3D.new()
	_mat_asphalt.albedo_color = Color(0.08, 0.08, 0.09)
	_mat_asphalt.roughness = 0.95
	_mat_sidewalk = StandardMaterial3D.new()
	_mat_sidewalk.albedo_color = Color(0.18, 0.18, 0.2)
	_mat_sidewalk.roughness = 0.9
	_mat_building_a = StandardMaterial3D.new()
	_mat_building_a.albedo_color = Color(0.22, 0.2, 0.19)
	_mat_building_a.roughness = 0.85
	_mat_building_b = StandardMaterial3D.new()
	_mat_building_b.albedo_color = Color(0.16, 0.18, 0.22)
	_mat_building_b.roughness = 0.8
	_mat_window = StandardMaterial3D.new()
	_mat_window.albedo_color = Color(0.9, 0.75, 0.4)
	_mat_window.emission_enabled = true
	_mat_window.emission = Color(0.7, 0.55, 0.25)
	_mat_window.emission_energy_multiplier = 1.8
	_mat_sign = StandardMaterial3D.new()
	_mat_sign.albedo_color = Color(0.7, 0.15, 0.12)
	_mat_sign.emission_enabled = true
	_mat_sign.emission = Color(0.6, 0.1, 0.08)
	_mat_sign.emission_energy_multiplier = 1.2

func _add_box(parent: Node3D, size: Vector3, pos: Vector3, mat: Material, name_str: String = "Box") -> void:
	var mi := MeshInstance3D.new()
	mi.name = name_str
	var mesh := BoxMesh.new()
	mesh.size = size
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	var body := StaticBody3D.new()
	body.collision_layer = 1
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	body.position = pos
	parent.add_child(body)

func _build_ground() -> void:
	_add_box(static_root, Vector3(220, 0.4, 220), Vector3(0, -0.2, 0), _mat_asphalt, "Ground")

func _build_road_network() -> void:
	_add_box(static_root, Vector3(8.0, 0.15, 160), Vector3(0, 0.05, 0), _mat_asphalt, "AvenueNS")
	_add_box(static_root, Vector3(160, 0.15, 8.0), Vector3(0, 0.05, 0), _mat_asphalt, "AvenueEW")
	_add_box(static_root, Vector3(5.6, 0.12, 100), Vector3(40, 0.04, -10), _mat_asphalt, "SecNS1")
	_add_box(static_root, Vector3(5.6, 0.12, 100), Vector3(-40, 0.04, 15), _mat_asphalt, "SecNS2")
	_add_box(static_root, Vector3(90, 0.12, 5.6), Vector3(10, 0.04, 40), _mat_asphalt, "SecEW1")
	_add_box(static_root, Vector3(90, 0.12, 5.6), Vector3(-15, 0.04, -40), _mat_asphalt, "SecEW2")

func _build_building(pos: Vector3, size: Vector3, mat: Material) -> void:
	_add_box(static_root, size, pos + Vector3(0, size.y * 0.5, 0), mat, "Building")
	if size.y > 4.0:
		var floors := int(size.y / 3.5)
		for f in range(floors):
			var y := pos.y + 1.5 + f * 3.2
			_add_box(static_root, Vector3(size.x * 0.7, 1.2, 0.08), Vector3(pos.x, y, pos.z + size.z * 0.5 + 0.05), _mat_window, "Win")

func _build_buildings() -> void:
	var placements := [
		{"pos": Vector3(18, 0, 25), "size": Vector3(12, 10, 10), "mat": _mat_building_a},
		{"pos": Vector3(-20, 0, 22), "size": Vector3(14, 14, 12), "mat": _mat_building_b},
		{"pos": Vector3(30, 0, -15), "size": Vector3(10, 8, 14), "mat": _mat_building_a},
		{"pos": Vector3(-28, 0, -20), "size": Vector3(16, 12, 10), "mat": _mat_building_b},
		{"pos": Vector3(48, 0, -30), "size": Vector3(11, 7, 9), "mat": _mat_building_a},
		{"pos": Vector3(-38, 0, 28), "size": Vector3(14, 16, 12), "mat": _mat_building_b},
		{"pos": Vector3(22, 0, 58), "size": Vector3(18, 18, 14), "mat": _mat_building_b},
		{"pos": Vector3(-52, 0, -38), "size": Vector3(16, 8, 18), "mat": _mat_building_a},
		{"pos": Vector3(28, 0, 10), "size": Vector3(9, 5, 8), "mat": _mat_building_a},
		{"pos": Vector3(55, 0, 20), "size": Vector3(10, 11, 11), "mat": _mat_building_b},
		{"pos": Vector3(-55, 0, 5), "size": Vector3(11, 9, 13), "mat": _mat_building_a},
		{"pos": Vector3(8, 0, -55), "size": Vector3(13, 10, 10), "mat": _mat_building_b},
	]
	for p in placements:
		_build_building(p.pos, p.size, p.mat)

func _build_street_lights() -> void:
	var positions := [
		Vector3(6, 0, 20), Vector3(-6, 0, 20), Vector3(6, 0, -20), Vector3(-6, 0, -20),
		Vector3(6, 0, 50), Vector3(-6, 0, 50), Vector3(30, 0, 6), Vector3(-30, 0, 6),
		Vector3(45, 0, -25), Vector3(-40, 0, 25), Vector3(20, 0, 45), Vector3(-45, 0, -35),
		Vector3(25, 0, 12), Vector3(0, 0, 0)
	]
	for pos in positions:
		_add_box(static_root, Vector3(0.15, 5.5, 0.15), pos + Vector3(0, 2.75, 0), _mat_building_a, "LampPole")
		var light := OmniLight3D.new()
		light.position = pos + Vector3(0, 5.4, 0)
		light.light_color = Color(1.0, 0.85, 0.55)
		light.light_energy = 2.2
		light.omni_range = 18.0
		light.shadow_enabled = false
		lights_root.add_child(light)

func _build_delivery_zones() -> void:
	var destinations := [
		{"id": "m01", "pos": Vector3(42, 0.5, -28)},
		{"id": "m02", "pos": Vector3(-35, 0.5, 22)},
		{"id": "m03", "pos": Vector3(18, 0.5, 55)},
		{"id": "m04", "pos": Vector3(-48, 0.5, -40)},
		{"id": "m05", "pos": Vector3(25, 0.5, 12)},
	]
	for d in destinations:
		var area := Area3D.new()
		area.name = "Zone_%s" % d.id
		area.position = d.pos
		area.collision_layer = 4
		area.collision_mask = 2
		var shape := CollisionShape3D.new()
		var sphere := SphereShape3D.new()
		sphere.radius = 4.5
		shape.shape = sphere
		area.add_child(shape)
		var marker := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 3.5
		cyl.bottom_radius = 3.5
		cyl.height = 0.08
		marker.mesh = cyl
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.7, 0.15, 0.12, 0.35)
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		marker.material_override = mat
		area.add_child(marker)
		zones_root.add_child(area)

func _build_depot() -> void:
	_add_box(static_root, Vector3(16, 4, 12), Vector3(0, 2, -8), _mat_building_a, "Depot")
	_add_box(static_root, Vector3(8, 0.2, 10), Vector3(0, 0.1, 4), _mat_sidewalk, "DepotYard")

func _build_fuel_station() -> void:
	_add_box(static_root, Vector3(10, 3.5, 8), Vector3(-25, 1.75, -55), _mat_building_a, "FuelStation")
	_add_box(static_root, Vector3(12, 0.3, 10), Vector3(-25, 4.2, -55), _mat_sign, "FuelCanopy")

func _build_garage() -> void:
	_add_box(static_root, Vector3(14, 5, 12), Vector3(-52, 2.5, -42), _mat_building_a, "Garage")
