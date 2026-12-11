extends Node3D
## Greyford — low-poly night city with runtime facade textures.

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
	_mat_asphalt.albedo_color = Color(0.05, 0.055, 0.06)
	_mat_asphalt.roughness = 0.55
	_mat_asphalt.metallic = 0.25
	_mat_asphalt.albedo_texture = _make_noise_tex(Color(0.08, 0.08, 0.09), 0.04)
	_mat_road_line = StandardMaterial3D.new()
	_mat_road_line.albedo_color = Color(0.95, 0.82, 0.15)
	_mat_road_line.roughness = 0.65
	_mat_road_line.emission_enabled = true
	_mat_road_line.emission = Color(0.5, 0.4, 0.05)
	_mat_road_line.emission_energy_multiplier = 0.45
	_mat_sidewalk = StandardMaterial3D.new()
	_mat_sidewalk.albedo_color = Color(0.14, 0.14, 0.16)
	_mat_sidewalk.roughness = 0.9
	for i in range(6):
		var m := StandardMaterial3D.new()
		m.albedo_texture = _make_building_tex(i)
		m.roughness = 0.88
		m.metallic = 0.05
		_mat_bldg.append(m)
	_mat_window = StandardMaterial3D.new()
	_mat_window.albedo_color = Color(1.0, 0.78, 0.35)
	_mat_window.emission_enabled = true
	_mat_window.emission = Color(1.0, 0.72, 0.28)
	_mat_window.emission_energy_multiplier = 4.0
	_mat_window.roughness = 0.2
	_mat_sign = StandardMaterial3D.new()
	_mat_sign.albedo_color = Color(0.7, 0.12, 0.1)
	_mat_sign.emission_enabled = true
	_mat_sign.emission = Color(0.6, 0.08, 0.06)
	_mat_sign.emission_energy_multiplier = 1.8
	_mat_grass = StandardMaterial3D.new()
	_mat_grass.albedo_color = Color(0.07, 0.11, 0.06)
	_mat_grass.roughness = 0.95

func _make_noise_tex(base: Color, var_amt: float) -> ImageTexture:
	var img := Image.create(64, 64, false, Image.FORMAT_RGB8)
	for y in range(64):
		for x in range(64):
			var n := (sin(x * 0.7 + y * 0.3) * 0.5 + 0.5) * var_amt
			img.set_pixel(x, y, Color(base.r + n, base.g + n, base.b + n))
	return ImageTexture.create_from_image(img)

func _make_building_tex(seed_i: int) -> ImageTexture:
	var img := Image.create(64, 128, false, Image.FORMAT_RGB8)
	var base_v := 0.10 + seed_i * 0.012
	var base := Color(base_v, base_v + 0.01, base_v + 0.02)
	img.fill(base)
	for row in range(10):
		for col in range(5):
			var lit := ((seed_i * 17 + row * 13 + col * 7) % 10) > 4
			var x0 := 4 + col * 12
			var y0 := 6 + row * 12
			var c := Color(1.0, 0.75, 0.3) if lit else Color(0.06, 0.07, 0.08)
			for yy in range(y0, mini(y0 + 7, 128)):
				for xx in range(x0, mini(x0 + 8, 64)):
					img.set_pixel(xx, yy, c)
	return ImageTexture.create_from_image(img)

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
	mi.add_child(body)
	return mi

func _build_ground() -> void:
	_add_box(static_root, Vector3(400, 0.5, 400), Vector3(0, -0.25, 0), _mat_asphalt, "Ground")

func _build_road_grid() -> void:
	var spacing := 28.0
	for i in range(-6, 7):
		var x := i * spacing
		_add_box(static_root, Vector3(8, 0.12, 360), Vector3(x, 0.06, 0), _mat_asphalt, "RoadV_%d" % i)
		_add_box(static_root, Vector3(0.25, 0.05, 360), Vector3(x, 0.14, 0), _mat_road_line, "LineV_%d" % i)
		var z := i * spacing
		_add_box(static_root, Vector3(360, 0.12, 8), Vector3(0, 0.06, z), _mat_asphalt, "RoadH_%d" % i)
		_add_box(static_root, Vector3(360, 0.05, 0.25), Vector3(0, 0.14, z), _mat_road_line, "LineH_%d" % i)

func _build_blocks() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 247
	var spacing := 28.0
	for ix in range(-5, 6):
		for iz in range(-5, 6):
			if abs(ix) + abs(iz) < 1:
				continue
			var cx := ix * spacing
			var cz := iz * spacing
			var bw := rng.randf_range(8.0, 14.0)
			var bd := rng.randf_range(8.0, 14.0)
			var bh := rng.randf_range(8.0, 28.0)
			var mat := _mat_bldg[rng.randi() % _mat_bldg.size()]
			_add_box(static_root, Vector3(bw, bh, bd), Vector3(cx, bh * 0.5, cz), mat, "Bldg_%d_%d" % [ix, iz])

func _build_landmarks() -> void:
	_add_box(static_root, Vector3(12, 42, 12), Vector3(70, 21, 70), _mat_bldg[1], "Tower")
	_add_box(static_root, Vector3(14, 2, 1), Vector3(70, 36, 76.5), _mat_sign, "TowerSign")

func _build_street_lights() -> void:
	var spacing := 28.0
	for i in range(-5, 6):
		for j in range(-5, 6):
			var x := i * spacing + 6.0
			var z := j * spacing + 6.0
			_add_box(lights_root, Vector3(0.25, 6.0, 0.25), Vector3(x, 3.0, z), _mat_bldg[0], "Pole")
			var light := OmniLight3D.new()
			light.light_color = Color(1.0, 0.85, 0.55)
			light.light_energy = 1.8
			light.omni_range = 20.0
			light.shadow_enabled = false
			light.position = Vector3(x, 6.2, z)
			lights_root.add_child(light)
			_add_box(lights_root, Vector3(0.6, 0.2, 0.6), Vector3(x, 6.1, z), _mat_window, "Lamp")

func _build_delivery_zones() -> void:
	var spots := [Vector3(28, 0.5, 28), Vector3(-28, 0.5, 56), Vector3(56, 0.5, -28), Vector3(-56, 0.5, -56), Vector3(0, 0.5, 84), Vector3(84, 0.5, 0)]
	for i in range(spots.size()):
		var pos: Vector3 = spots[i]
		var area := Area3D.new()
		area.name = "Zone_%d" % i
		area.position = pos
		area.collision_layer = 4
		area.collision_mask = 2
		var col := CollisionShape3D.new()
		var sphere := SphereShape3D.new()
		sphere.radius = 6.0
		col.shape = sphere
		area.add_child(col)
		var marker := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 5.0
		cm.bottom_radius = 5.0
		cm.height = 0.15
		marker.mesh = cm
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.2, 0.7, 0.35, 0.35)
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
