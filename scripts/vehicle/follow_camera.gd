extends Camera3D
## Smooth third-person follow camera with look-ahead and mild motion response.

@export var target_path: NodePath
@export var follow_distance: float = 7.5
@export var follow_height: float = 3.2
@export var look_ahead: float = 4.0
@export var position_lerp: float = 5.0
@export var rotation_lerp: float = 4.0
@export var pitch: float = -18.0

var target: Node3D
var _sensitivity: float = 1.0

func _ready() -> void:
	if target_path:
		target = get_node_or_null(target_path)
	_sensitivity = float(GameState.settings.get("camera_sensitivity", 1.0))

func set_target(node: Node3D) -> void:
	target = node

func _process(delta: float) -> void:
	if target == null or GameState.is_paused:
		return
	var sens := _sensitivity * float(GameState.settings.get("camera_sensitivity", 1.0))
	var dist := follow_distance
	var height := follow_height
	var forward := -target.global_transform.basis.z
	forward.y = 0.0
	if forward.length_squared() < 0.001:
		forward = Vector3.FORWARD
	forward = forward.normalized()
	var desired_pos := target.global_position - forward * dist + Vector3.UP * height
	global_position = global_position.lerp(desired_pos, minf(1.0, position_lerp * sens * delta))
	var look_point := target.global_position + forward * look_ahead + Vector3.UP * 1.0
	var desired_basis := Transform3D().looking_at(look_point - global_position, Vector3.UP).basis
	var pitch_rad := deg_to_rad(pitch)
	desired_basis = desired_basis.rotated(desired_basis.x, pitch_rad)
	global_transform.basis = global_transform.basis.slerp(desired_basis, minf(1.0, rotation_lerp * sens * delta))
