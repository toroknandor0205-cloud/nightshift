extends Node3D
## Expanded Greyford district - denser streets, more blocks, landmarks.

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
	_mat_asphalt.albedo_color = Color(0.06, 0.06, 0.07)
	_mat_asphalt.roughness = 0.92
	_mat_road_line = StandardMaterial3D.new()
	_mat_road_line.albedo_color = Color(0.55, 0.52, 0.4)
	_mat_road_line.roughness = 0.8
	_mat_sidewalk = StandardMaterial3D.new()
	_mat_sidewalk.albedo_color = Color(0.16, 0.16, 0.18)
	_mat_sidewalk.roughness = 0.88
	for c in [Color(0.2, 0.18, 0.17), Color(0.14, 0.16, 0.2), Color(0.24, 0.2, 0.18), Color(0.17, 0.19, 0.22), Color(0.22, 0.21, 0.2), Color(0.12, 0.13, 0.16)]:
		var m := StandardMaterial3D.new()
		m.albedo_color = c
		m.roughness = 0.82
		_mat_bldg.append(m)
	_mat_window = StandardMaterial3D.new()
	_mat_window.albedo_color = Color(0.95, 0.78, 0.42)
	_mat_window.emission_enabled = true
	_mat_window.emission = Color(0.75, 0.55, 0.22)
	_mat_window.emission_energy_multiplier = 2.2
	_mat_window.roughness = 0.25
	_mat_sign = StandardMaterial3D.new()
	_mat_sign.albedo_color = Color(0.65, 0.12, 0.1)
	_mat_sign.emission_enabled = true
	_mat_sign.emission = Color(0.55, 0.08, 0.06)
	_mat_sign.emission_energy_multiplier = 1.4
	_mat_grass = StandardMaterial3D.new()
	_mat_grass.albedo_color = Color(0.08, 0.12, 0.07)
	_mat_grass.roughness = 0.95

func _add_box(parent: Node3D, size: Vector3, pos: Vector3, mat: Material, name_str: String = "Box") -> MeshInstance3D:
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
	return mi

func _build_ground() -> void:
	_add_box(static_root, Vector3(420, 0.35, 420), Vector3(0, -0.18, 0), _mat_asphalt, "Ground")

func _build_road(size: Vector3, pos: Vector3, name_str: String) -> void:
	_add_box(static_root, size, pos, _mat_asphalt, name_str)
	if size.z > size.x and size.z > 30.0:
		_add_box(static_root, Vector3(0.18, 0.05, size.z * 0.9), pos + Vector3(0, 0.12, 0), _mat_road_line, name_str + "_line")
	elif size.x > size.z and size.x > 30.0:
		_add_box(static_root, Vector3(size.x * 0.9, 0.05, 0.18), pos + Vector3(0, 0.12, 0), _mat_road_line, name_str + "_line")

func _build_road_grid() -> void:
	_build_road(Vector3(12, 0.16, 360), Vector3(0, 0.06, 0), "AveNS")
	_build_road(Vector3(360, 0.16, 12), Vector3(0, 0.06, 0), "AveEW")
	for x in [-80.0, -40.0, 40.0, 80.0, 120.0, -120.0]:
		_build_road(Vector3(7.5, 0.14, 280), Vector3(x, 0.05, 0), "SecNS")
	for z in [-80.0, -40.0, 40.0, 80.0, 120.0, -120.0]:
		_build_road(Vector3(280, 0.14, 7.5), Vector3(0, 0.05, z), "SecEW")
	for x in [-100.0, -60.0, 60.0, 100.0]:
		_build_road(Vector3(5.5, 0.12, 160), Vector3(x, 0.04, 20), "AlleyNS")
	for z in [-100.0, -60.0, 60.0, 100.0]:
		_build_road(Vector3(160, 0.12, 5.5), Vector3(20, 0.04, z), "AlleyEW")
	_add_box(static_root, Vector3(2.2, 0.2, 360), Vector3(7.5, 0.1, 0), _mat_sidewalk, "SW")
	_add_box(static_root, Vector3(2.2, 0.2, 360), Vector3(-7.5, 0.1, 0), _mat_sidewalk, "SW")
	_add_box(static_root, Vector3(360, 0.2, 2.2), Vector3(0, 0.1, 7.5), _mat_sidewalk, "SW")
	_add_box(static_root, Vector3(360, 0.2, 2.2), Vector3(0, 0.1, -7.5), _mat_sidewalk, "SW")

func _build_building(pos: Vector3, size: Vector3, mat: Material, windows: bool = true) -> void:
	_add_box(static_root, size, pos + Vector3(0, size.y * 0.5, 0), mat, "Bldg")
	if windows and size.y > 5.0:
		var floors := clampi(int(size.y / 3.4), 1, 8)
		for f in range(floors):
			var y := pos.y + 1.6 + f * 3.3
			if (f + int(pos.x) + int(pos.z)) % 3 != 0:
				_add_box(static_root, Vector3(size.x * 0.65, 1.15, 0.06), Vector3(pos.x, y, pos.z + size.z * 0.5 + 0.04), _mat_window, "Win")
			if (f + int(pos.z)) % 2 == 0:
				_add_box(static_root, Vector3(0.06, 1.15, size.z * 0.55), Vector3(pos.x + size.x * 0.5 + 0.04, y, pos.z), _mat_window, "Win")

func _build_blocks() -> void:
	var rng_mats := _mat_bldg
	var coords := [[18,25,12,11,11],[-22,24,14,14,12],[30,-18,11,9,13],[-30,-22,15,12,11],[48,-32,12,8,10],[-42,30,14,16,12],[24,58,16,17,14],[-54,-40,15,9,16],[32,14,10,6,9],[58,22,11,12,12],[-58,8,12,10,13],[12,-58,13,11,11],[75,45,13,14,12],[-75,48,14,12,11],[78,-50,12,10,14],[-72,-55,15,11,12],[95,15,11,9,10],[-95,-12,12,13,11],[50,95,14,12,13],[-48,92,13,15,12],[20,110,16,10,14],[-25,-110,14,11,12],[110,40,12,14,11],[-110,-35,13,12,12],[130,-20,14,16,12],[-130,25,15,14,13],[40,130,12,11,11],[-55,-130,13,10,12],[100,100,14,13,12],[-100,100,12,12,12],[100,-100,13,11,13],[-100,-100,14,12,11],[16,-20,9,7,10],[-16,-24,10,8,9],[38,8,8,6,8],[-38,10,9,7,9],[22,40,11,9,10],[-20,42,10,8,11],[65,-15,10,8,10],[-65,18,11,9,9]]
	var i := 0
	for c in coords:
		var mat: Material = rng_mats[i % rng_mats.size()]
		_build_building(Vector3(c[0], 0, c[1]), Vector3(c[2], c[3], c[4]), mat, true)
		i += 1

func _build_landmarks() -> void:
	_add_box(static_root, Vector3(5, 28, 5), Vector3(10, 14, 10), _mat_bldg[1], "Tower")
	_add_box(static_root, Vector3(6, 1.8, 6), Vector3(10, 28.5, 10), _mat_sign, "TowerTop")
	_add_box(static_root, Vector3(40, 1.2, 8), Vector3(0, 6.5, 80), _mat_bldg[2], "Overpass")
	_add_box(static_root, Vector3(2, 6, 2), Vector3(-18, 3, 80), _mat_bldg[0], "Pillar")
	_add_box(static_root, Vector3(2, 6, 2), Vector3(18, 3, 80), _mat_bldg[0], "Pillar")

func _build_street_lights() -> void:
	var positions: Array[Vector3] = []
	for x in [-120.0, -80.0, -40.0, 0.0, 40.0, 80.0, 120.0]:
		for z in [-120.0, -80.0, -40.0, 0.0, 40.0, 80.0, 120.0]:
			if absf(x) < 8.0 and absf(z) < 8.0:
				continue
			positions.append(Vector3(x + 6.0, 0, z + 6.0))
	var step := maxi(1, int(positions.size() / 48))
	var n := 0
	for i in range(0, positions.size(), step):
		if n >= 48:
			break
		_add_street_lamp(positions[i])
		n += 1

func _add_street_lamp(pos: Vector3) -> void:
	_add_box(static_root, Vector3(0.12, 5.8, 0.12), pos + Vector3(0, 2.9, 0), _mat_bldg[0], "Lamp")
	var light := OmniLight3D.new()
	light.position = pos + Vector3(0, 5.6, 0)
	light.light_color = Color(1.0, 0.82, 0.52)
	light.light_energy = 2.4
	light.omni_range = 20.0
	light.shadow_enabled = false
	lights_root.add_child(light)

func _build_delivery_zones() -> void:
	var destinations := [{"id": "m01", "pos": Vector3(42, 0.5, -28)}, {"id": "m02", "pos": Vector3(-35, 0.5, 22)}, {"id": "m03", "pos": Vector3(18, 0.5, 55)}, {"id": "m04", "pos": Vector3(-48, 0.5, -40)}, {"id": "m05", "pos": Vector3(25, 0.5, 12)}, {"id": "m06", "pos": Vector3(95, 0.5, 40)}, {"id": "m07", "pos": Vector3(-90, 0.5, -55)}, {"id": "m08", "pos": Vector3(70, 0.5, -95)}]
	for d in destinations:
		var area := Area3D.new()
		area.name = "Zone_%s" % d.id
		area.position = d.pos
		area.collision_layer = 4
		area.collision_mask = 2
		var shape := CollisionShape3D.new()
		var sphere := SphereShape3D.new()
		sphere.radius = 5.0
		shape.shape = sphere
		area.add_child(shape)
		var marker := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 4.0
		cyl.bottom_radius = 4.0
		cyl.height = 0.1
		marker.mesh = cyl
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.75, 0.15, 0.12, 0.4)
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		marker.material_override = mat
		area.add_child(marker)
		zones_root.add_child(area)

func _build_depot() -> void:
	_add_box(static_root, Vector3(18, 4.5, 14), Vector3(0, 2.25, -10), _mat_bldg[2], "Depot")
	_add_box(static_root, Vector3(10, 0.25, 12), Vector3(0, 0.12, 5), _mat_sidewalk, "DepotYard")
	_add_box(static_root, Vector3(4, 0.5, 1.5), Vector3(0, 3.5, -2.5), _mat_sign, "DepotSign")

func _build_fuel_station() -> void:
	_add_box(static_root, Vector3(12, 3.5, 10), Vector3(-28, 1.75, -58), _mat_bldg[0], "Fuel")
	_add_box(static_root, Vector3(14, 0.35, 12), Vector3(-28, 4.3, -58), _mat_sign, "Canopy")

func _build_garage() -> void:
	_add_box(static_root, Vector3(16, 5.5, 14), Vector3(-55, 2.75, -45), _mat_bldg[2], "Garage")

func _build_park() -> void:
	_add_box(static_root, Vector3(28, 0.25, 28), Vector3(55, 0.1, 55), _mat_grass, "Park")
	_add_box(static_root, Vector3(2, 4, 2), Vector3(55, 2, 55), _mat_bldg[0], "TreeTrunk")
