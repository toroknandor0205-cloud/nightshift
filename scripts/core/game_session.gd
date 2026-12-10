extends Node3D
## Stillway session — vehicle, multitouch, jobs, polished HUD.

@onready var vehicle: VehicleBody3D = $PlayerVehicle
@onready var camera: Camera3D = $FollowCamera
@onready var touch: Control = $HUD/TouchControls
@onready var pause_menu: Control = $HUD/PauseMenu
@onready var delivery_panel: Control = $HUD/DeliveryPanel
@onready var mission_list: VBoxContainer = $HUD/DeliveryPanel/Card/VBox/MissionList
@onready var minimap: Control = $HUD/Minimap
@onready var hud: CanvasLayer = $HUD

var _in_zone: bool = false
var _delivery_panel_open: bool = false
var _last_mission_signature: String = ""

func _ready() -> void:
	GameState.is_in_game = true
	GameState.set_paused(false)
	if vehicle:
		vehicle.global_position = GameState.player_position
		vehicle.rotation.y = GameState.player_rotation_y
		if camera and camera.has_method("set_target"):
			camera.set_target(vehicle)
		if minimap and minimap.has_method("set_player"):
			minimap.set_player(vehicle)
	_connect_signals()
	_connect_pause_buttons()
	_style_delivery_and_pause()
	_refresh_hud()
	_close_delivery_panel()
	var timer := Timer.new()
	timer.wait_time = 45.0
	timer.timeout.connect(_autosave)
	timer.autostart = true
	add_child(timer)

func _style_delivery_and_pause() -> void:
	if pause_menu:
		var r := pause_menu.get_node_or_null("Card/VBox/Resume") as Button
		var m := pause_menu.get_node_or_null("Card/VBox/MainMenu") as Button
		if r == null:
			r = pause_menu.get_node_or_null("Center/Resume") as Button
		if m == null:
			m = pause_menu.get_node_or_null("Center/MainMenu") as Button
		StillwayUI.apply_button(r, Color(0.14, 0.15, 0.18, 1), false)
		StillwayUI.apply_button(m, Color(0.5, 0.12, 0.11, 1), true)

func _connect_signals() -> void:
	if touch:
		if touch.has_signal("throttle_changed"):
			touch.throttle_changed.connect(_on_throttle)
		if touch.has_signal("brake_changed"):
			touch.brake_changed.connect(_on_brake)
		if touch.has_signal("steer_changed"):
			touch.steer_changed.connect(_on_steer)
		if touch.has_signal("handbrake_changed"):
			touch.handbrake_changed.connect(_on_handbrake)
		if touch.has_signal("pause_pressed"):
			touch.pause_pressed.connect(_on_pause)
	if vehicle:
		if vehicle.has_signal("speed_changed"):
			vehicle.speed_changed.connect(_on_speed)
		if vehicle.has_signal("gear_changed"):
			vehicle.gear_changed.connect(_on_gear)
	GameState.money_changed.connect(func(_v): _refresh_hud())
	GameState.fuel_changed.connect(func(_v): _refresh_hud())
	GameState.mission_updated.connect(func(_m): _refresh_hud())
	MissionManager.mission_completed.connect(_on_mission_complete)

func _connect_pause_buttons() -> void:
	if pause_menu == null:
		return
	var resume_btn := pause_menu.get_node_or_null("Card/VBox/Resume") as Button
	var menu_btn := pause_menu.get_node_or_null("Card/VBox/MainMenu") as Button
	if resume_btn == null:
		resume_btn = pause_menu.get_node_or_null("Center/Resume") as Button
	if menu_btn == null:
		menu_btn = pause_menu.get_node_or_null("Center/MainMenu") as Button
	if resume_btn:
		resume_btn.pressed.connect(resume_game)
	if menu_btn:
		menu_btn.pressed.connect(return_to_menu)

func _process(_delta: float) -> void:
	if GameState.is_paused or vehicle == null:
		return
	if Input.is_action_pressed("accelerate"):
		vehicle.set_throttle(1.0)
	elif Input.is_action_pressed("brake"):
		vehicle.set_brake(1.0)
		vehicle.set_throttle(0.0)
	var st := 0.0
	if Input.is_action_pressed("steer_left"):
		st -= 1.0
	if Input.is_action_pressed("steer_right"):
		st += 1.0
	if absf(st) > 0.01:
		vehicle.set_steer(st)
	if Input.is_action_pressed("handbrake"):
		vehicle.set_handbrake(1.0)
	_check_delivery_zone()
	_update_nav()
	_update_delivery_visibility()

func _on_throttle(v: float) -> void:
	if vehicle: vehicle.set_throttle(v)
func _on_brake(v: float) -> void:
	if vehicle: vehicle.set_brake(v)
func _on_steer(v: float) -> void:
	if vehicle: vehicle.set_steer(v)
func _on_handbrake(v: float) -> void:
	if vehicle: vehicle.set_handbrake(v)

func _on_pause() -> void:
	GameState.set_paused(true)
	if pause_menu: pause_menu.visible = true

func _on_speed(kmh: float) -> void:
	var l := get_node_or_null("HUD/SpeedCluster/SpeedValue") as Label
	if l: l.text = "%d" % int(kmh)
	elif hud and hud.has_method("set_speed"): hud.set_speed(kmh)

func _on_gear(g: String) -> void:
	var l := get_node_or_null("HUD/SpeedCluster/Gear") as Label
	if l: l.text = g

func _on_mission_complete(_m: Dictionary, reward: float) -> void:
	_show_toast("Delivered  +$%.0f" % reward)
	_refresh_hud()
	_close_delivery_panel()

func _refresh_hud() -> void:
	if hud and hud.has_method("refresh_all"):
		hud.refresh_all()
	var cash := get_node_or_null("HUD/TopRight/CashChip/Cash") as Label
	if cash: cash.text = "$%.0f" % GameState.money
	var fuel_txt := get_node_or_null("HUD/TopLeft/FuelBar/FuelText") as Label
	if fuel_txt: fuel_txt.text = "%.0f L" % GameState.fuel
	var job := get_node_or_null("HUD/JobChip/JobText") as Label
	var m := MissionManager.get_active_mission()
	if job: job.text = str(m.get("title", "No active job")) if not m.is_empty() else "No active job"

func _update_nav() -> void:
	if vehicle == null: return
	var dest := MissionManager.get_destination_position()
	if minimap:
		if dest == Vector3.ZERO:
			if minimap.has_method("clear_destination"): minimap.clear_destination()
		elif minimap.has_method("set_destination"): minimap.set_destination(dest)
	var nav := get_node_or_null("HUD/JobChip/NavText") as Label
	if nav:
		if dest == Vector3.ZERO: nav.text = ""
		else:
			var to := dest - vehicle.global_position
			nav.text = "%.0f m" % Vector2(to.x, to.z).length()

func _check_delivery_zone() -> void:
	if vehicle == null: return
	var now_in := MissionManager.is_in_delivery_zone(vehicle.global_position)
	if now_in and not _in_zone:
		_in_zone = true
		if vehicle.linear_velocity.length() <= 3.0 and not MissionManager.get_active_mission().is_empty():
			MissionManager.complete_active_mission()
			SaveManager.save_game()
	elif not now_in:
		_in_zone = false

func _update_delivery_visibility() -> void:
	var near_depot := vehicle != null and vehicle.global_position.distance_to(Vector3(0, 0, 4)) < 16.0
	var has_active := not MissionManager.get_active_mission().is_empty()
	var should_show := near_depot and not has_active and not GameState.is_paused
	if should_show and not _delivery_panel_open: _open_delivery_panel()
	elif not should_show and _delivery_panel_open: _close_delivery_panel()

func _open_delivery_panel() -> void:
	_delivery_panel_open = true
	if delivery_panel: delivery_panel.visible = true
	_rebuild_mission_list()

func _close_delivery_panel() -> void:
	_delivery_panel_open = false
	_last_mission_signature = ""
	if delivery_panel: delivery_panel.visible = false
	if mission_list:
		for c in mission_list.get_children(): c.queue_free()

func _rebuild_mission_list() -> void:
	if mission_list == null:
		mission_list = get_node_or_null("HUD/DeliveryPanel/Panel/VBox/MissionList") as VBoxContainer
	if mission_list == null: return
	var available := MissionManager.get_available_missions()
	var sig := ""
	for m in available:
		sig += str(m.get("id", "")) + ";"
	if sig == _last_mission_signature and mission_list.get_child_count() > 0: return
	_last_mission_signature = sig
	for c in mission_list.get_children(): c.queue_free()
	for m in available:
		var row := Button.new()
		row.text = "  %s          $%.0f" % [m.get("title", "Job"), float(m.get("base_reward", 0))]
		row.custom_minimum_size = Vector2(0, 56)
		row.alignment = HORIZONTAL_ALIGNMENT_LEFT
		row.focus_mode = Control.FOCUS_NONE
		StillwayUI.apply_button(row, Color(0.12, 0.13, 0.16, 0.98), false)
		var mid: String = m.id
		row.pressed.connect(_accept_mission.bind(mid))
		mission_list.add_child(row)

func _accept_mission(mission_id: String) -> void:
	if MissionManager.accept_mission(mission_id):
		_show_toast("Package loaded")
		_refresh_hud()
		_close_delivery_panel()
		SaveManager.save_game()

func _show_toast(text: String) -> void:
	if hud and hud.has_method("show_toast"):
		hud.show_toast(text)
		return
	var toast := get_node_or_null("HUD/Toast") as Label
	if toast:
		toast.text = text
		toast.visible = true

func _autosave() -> void:
	if GameState.is_in_game and not GameState.is_paused:
		SaveManager.save_game()

func resume_game() -> void:
	GameState.set_paused(false)
	if pause_menu: pause_menu.visible = false

func return_to_menu() -> void:
	SaveManager.save_game()
	GameState.is_in_game = false
	GameState.set_paused(false)
	get_tree().change_scene_to_file("res://scenes/main/main_menu.tscn")
