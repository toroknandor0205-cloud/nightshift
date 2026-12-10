extends Node3D
## Main gameplay session: vehicle, controls, delivery flow.

@onready var vehicle: VehicleBody3D = $PlayerVehicle
@onready var camera: Camera3D = $FollowCamera
@onready var touch: Control = $HUD/TouchControls
@onready var pause_menu: Control = $HUD/PauseMenu
@onready var speed_label: Label = $HUD/TopBar/SpeedLabel
@onready var gear_label: Label = $HUD/TopBar/GearLabel
@onready var cash_label: Label = $HUD/TopBar/CashLabel
@onready var mission_label: Label = $HUD/TopBar/MissionLabel
@onready var nav_label: Label = $HUD/TopBar/NavLabel

var _in_zone: bool = false

func _ready() -> void:
	GameState.is_in_game = true
	GameState.set_paused(false)
	if vehicle:
		vehicle.global_position = GameState.player_position
		vehicle.rotation.y = GameState.player_rotation_y
		if camera and camera.has_method("set_target"):
			camera.set_target(vehicle)
	_connect_signals()
	_update_hud()
	var timer := Timer.new()
	timer.wait_time = 45.0
	timer.timeout.connect(_autosave)
	timer.autostart = true
	add_child(timer)

func _connect_signals() -> void:
	if touch:
		touch.throttle_changed.connect(_on_throttle)
		touch.brake_changed.connect(_on_brake)
		touch.steer_changed.connect(_on_steer)
		touch.handbrake_changed.connect(_on_handbrake)
		touch.pause_pressed.connect(_on_pause)
	if vehicle:
		vehicle.speed_changed.connect(_on_speed)
		vehicle.gear_changed.connect(_on_gear)
	GameState.money_changed.connect(func(_v): _update_hud())
	GameState.mission_updated.connect(func(_m): _update_hud())

func _process(_delta: float) -> void:
	if GameState.is_paused or vehicle == null:
		return
	if Input.is_action_pressed("accelerate"):
		vehicle.set_throttle(1.0)
	elif Input.is_action_pressed("brake"):
		vehicle.set_brake(1.0)
		vehicle.set_throttle(0.0)
	else:
		vehicle.set_brake(0.0)
	var st := 0.0
	if Input.is_action_pressed("steer_left"):
		st -= 1.0
	if Input.is_action_pressed("steer_right"):
		st += 1.0
	if absf(st) > 0.01:
		vehicle.set_steer(st)
	vehicle.set_handbrake(1.0 if Input.is_action_pressed("handbrake") else 0.0)
	_check_delivery_zone()
	_update_nav()

func _on_throttle(v: float) -> void:
	if vehicle:
		vehicle.set_throttle(v)

func _on_brake(v: float) -> void:
	if vehicle:
		vehicle.set_brake(v)

func _on_steer(v: float) -> void:
	if vehicle:
		vehicle.set_steer(v)

func _on_handbrake(v: float) -> void:
	if vehicle:
		vehicle.set_handbrake(v)

func _on_pause() -> void:
	GameState.set_paused(true)
	if pause_menu:
		pause_menu.visible = true

func _on_speed(kmh: float) -> void:
	if speed_label:
		speed_label.text = "%d km/h" % int(kmh)

func _on_gear(g: String) -> void:
	if gear_label:
		gear_label.text = g

func _update_hud() -> void:
	if cash_label:
		cash_label.text = "$%.0f" % GameState.money
	var m := MissionManager.get_active_mission()
	if mission_label:
		mission_label.text = m.get("title", "No active delivery") if not m.is_empty() else "No active delivery"

func _update_nav() -> void:
	if nav_label == null or vehicle == null:
		return
	var dest := MissionManager.get_destination_position()
	if dest == Vector3.ZERO:
		nav_label.text = ""
		return
	var to := dest - vehicle.global_position
	nav_label.text = "%.0f m" % Vector2(to.x, to.z).length()

func _check_delivery_zone() -> void:
	if vehicle == null:
		return
	var now_in := MissionManager.is_in_delivery_zone(vehicle.global_position)
	if now_in and not _in_zone:
		_in_zone = true
		if vehicle.linear_velocity.length() <= 3.0:
			MissionManager.complete_active_mission()
			SaveManager.save_game()
			_update_hud()
	elif not now_in:
		_in_zone = false

func _autosave() -> void:
	if GameState.is_in_game and not GameState.is_paused:
		SaveManager.save_game()

func resume_game() -> void:
	GameState.set_paused(false)
	if pause_menu:
		pause_menu.visible = false

func return_to_menu() -> void:
	SaveManager.save_game()
	GameState.is_in_game = false
	GameState.set_paused(false)
	get_tree().change_scene_to_file("res://scenes/main/main_menu.tscn")
