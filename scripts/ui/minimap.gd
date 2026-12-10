extends Control
## Simple top-down minimap of player and destination.

@export var map_range: float = 180.0
@export var player_path: NodePath

var _player: Node3D
var _dest: Vector3 = Vector3.ZERO
var _has_dest: bool = false

func _ready() -> void:
	if player_path:
		_player = get_node_or_null(player_path)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func set_player(node: Node3D) -> void:
	_player = node

func set_destination(pos: Vector3) -> void:
	_dest = pos
	_has_dest = pos != Vector3.ZERO

func clear_destination() -> void:
	_has_dest = false

func _draw() -> void:
	var r := size
	var cx := r.x * 0.5
	var cy := r.y * 0.5
	draw_rect(Rect2(Vector2.ZERO, r), Color(0.05, 0.06, 0.08, 0.78))
	draw_rect(Rect2(Vector2.ZERO, r), Color(0.55, 0.18, 0.14, 0.85), false, 2.0)
	draw_line(Vector2(cx, 4), Vector2(cx, r.y - 4), Color(0.25, 0.28, 0.32, 0.5), 1.0)
	draw_line(Vector2(4, cy), Vector2(r.x - 4, cy), Color(0.25, 0.28, 0.32, 0.5), 1.0)
	if _player == null:
		return
	var p := _player.global_position
	if _has_dest:
		var d := _world_to_map(_dest - p, r)
		draw_circle(d, 5.0, Color(0.85, 0.2, 0.15, 0.95))
		draw_circle(d, 2.0, Color(1.0, 0.7, 0.5, 1.0))
	draw_circle(Vector2(cx, cy), 4.5, Color(0.85, 0.88, 0.95, 1.0))
	var yaw := _player.rotation.y
	var fx := sin(yaw) * 10.0
	var fy := -cos(yaw) * 10.0
	draw_line(Vector2(cx, cy), Vector2(cx + fx, cy + fy), Color(0.9, 0.35, 0.25, 1.0), 2.0)

func _world_to_map(offset: Vector3, r: Vector2) -> Vector2:
	var scale := minf(r.x, r.y) * 0.45 / map_range
	var mx := r.x * 0.5 + offset.x * scale
	var my := r.y * 0.5 - offset.z * scale
	return Vector2(clampf(mx, 6.0, r.x - 6.0), clampf(my, 6.0, r.y - 6.0))

func _process(_delta: float) -> void:
	queue_redraw()
