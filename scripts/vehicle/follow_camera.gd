extends Camera3D
## Smooth third-person follow with speed-based distance and mild pitch.

@export var target_path: NodePath
@export var follow_distance: float = 8.5
@export var follow_height: float = 3.6
@export var look_ahead: float = 5.5
@export var position_lerp: float = 4.2
@export var rotation_lerp: float = 3.6
@export var pitch: float = -16.0

var target: Node3D
var _fov_base: float = 65.0

func _ready() -> void:
	if target_path:
		target = get_node_or_null(target_path)
	_fov_base = fov

func set_target(node: Node3D) -> void:
	target = node

func _process(delta: float) -> void:
	if target == null or GameState.is_paused:
		return
	var sens := float(GameState.settings.get("camera_sensitivity", 1.0))
	var speed := 0.0
	if target is VehicleBody3D:
		speed = (target as VehicleBody3D).linear_velocity.length() * 3.6
	var dist := follow_distance + clampf(speed / 40.0, 0.0, 3.5)
	var height := follow_height + clampf(speed / 80.0, 0.0, 0.8)
	var forward := -target.global_transform.basis.z
	forward.y = 0.0
	if forward.length_squared() < 0.001:
		forward = Vector3.FORWARD
	forward = forward.normalized()
	var desired_pos := target.global_position - forward * dist + Vector3.UP * height
	global_position = global_position.lerp(desired_pos, minf(1.0, position_lerp * sens * delta))
	var look_point := target.global_position + forward * look_ahead + Vector3.UP * 1.1
	var desired_basis := Transform3D().looking_at(look_point - global_position, Vector3.UP).basis
	desired_basis = desired_basis.rotated(desired_basis.x, deg_to_rad(pitch))
	global_transform.basis = global_transform.basis.slerp(desired_basis, minf(1.0, rotation_lerp * sens * delta))
	fov = lerpf(fov, _fov_base + clampf(speed / 25.0, 0.0, 8.0), 0.05)
