extends VehicleBody3D
## Stillway pickup — forward = -Z (Godot), weighty night drive.

signal speed_changed(speed_kmh: float)
signal gear_changed(gear: String)
signal fuel_critical()
signal collided(impact: float)

@export var max_engine_force: float = 320.0
@export var max_brake_force: float = 28.0
@export var max_steer_angle: float = 0.48
@export var steer_speed: float = 3.2
@export var steer_return_speed: float = 4.5
@export var handbrake_force: float = 18.0
@export var fuel_consumption_rate: float = 0.007
@export var idle_consumption: float = 0.0008

@onready var wheel_fl: VehicleWheel3D = $WheelFL
@onready var wheel_fr: VehicleWheel3D = $WheelFR
@onready var wheel_rl: VehicleWheel3D = $WheelRL
@onready var wheel_rr: VehicleWheel3D = $WheelRR
@onready var headlight_l: SpotLight3D = $Lights/HeadlightL
@onready var headlight_r: SpotLight3D = $Lights/HeadlightR
@onready var brakelight_l: OmniLight3D = $Lights/BrakelightL
@onready var brakelight_r: OmniLight3D = $Lights/BrakelightR

var throttle_input: float = 0.0
var brake_input: float = 0.0
var steer_input: float = 0.0
var handbrake_input: float = 0.0
var current_steer: float = 0.0
var current_speed_kmh: float = 0.0
var current_gear: String = "N"
var is_reverse: bool = false
var _engine_force_mult: float = 1.0
var _traction_mult: float = 1.0

func _ready() -> void:
	mass = 1650.0
	center_of_mass = Vector3(0.0, -0.5, 0.1)
	linear_damp = 0.08
	angular_damp = 1.0
	_configure_wheels()
	_apply_upgrades()
	_set_headlights(true)
	_set_brakelights(false)

func _configure_wheels() -> void:
	for w in [wheel_fl, wheel_fr]:
		if w == null:
			continue
		w.use_as_traction = true
		w.use_as_steering = true
		w.wheel_radius = 0.36
		w.wheel_rest_length = 0.14
		w.wheel_friction_slip = 3.2
		w.suspension_travel = 0.18
		w.suspension_stiffness = 48.0
		w.suspension_max_force = 11000.0
		w.damping_compression = 0.85
		w.damping_relaxation = 1.0
		w.wheel_roll_influence = 0.2
	for w in [wheel_rl, wheel_rr]:
		if w == null:
			continue
		w.use_as_traction = true
		w.use_as_steering = false
		w.wheel_radius = 0.36
		w.wheel_rest_length = 0.14
		w.wheel_friction_slip = 3.4
		w.suspension_travel = 0.16
		w.suspension_stiffness = 42.0
		w.suspension_max_force = 10000.0
		w.damping_compression = 0.9
		w.damping_relaxation = 1.05
		w.wheel_roll_influence = 0.3

func _apply_upgrades() -> void:
	var eng := GameState.get_upgrade_level("engine") if GameState else 0
	_engine_force_mult = 1.0 + float(eng) * 0.14
	var tires := GameState.get_upgrade_level("tires") if GameState else 0
	_traction_mult = 1.0 + float(tires) * 0.08
	for w in [wheel_fl, wheel_fr, wheel_rl, wheel_rr]:
		if w:
			w.wheel_friction_slip = (3.2 if w.use_as_steering else 3.4) * _traction_mult

func _physics_process(delta: float) -> void:
	if GameState and GameState.is_paused:
		engine_force = 0.0
		brake = max_brake_force * 0.4
		return
	_update_steering(delta)
	_update_drive(delta)
	_update_speed_and_gear()
	_update_fuel(delta)
	_update_lights()
	_update_audio()

func _update_steering(delta: float) -> void:
	var speed_abs := absf(current_speed_kmh)
	var speed_factor := clampf(1.0 - speed_abs / 140.0, 0.35, 1.0)
	var target := steer_input * max_steer_angle * speed_factor
	var rate := steer_speed if absf(steer_input) > 0.05 else steer_return_speed
	current_steer = move_toward(current_steer, target, rate * delta)
	steering = current_steer

func _update_drive(_delta: float) -> void:
	var speed_abs := absf(linear_velocity.length() * 3.6)
	if speed_abs < 4.0 and brake_input > 0.6 and throttle_input < 0.05:
		is_reverse = true
	elif throttle_input > 0.15 and not is_reverse:
		is_reverse = false
	elif speed_abs > 12.0:
		is_reverse = false
	var eng_force := 0.0
	var brk := 0.0
	if is_reverse:
		if throttle_input > 0.05:
			eng_force = -throttle_input * max_engine_force * 0.55 * _engine_force_mult
			brk = 0.0
		else:
			eng_force = 0.0
			brk = brake_input * max_brake_force
	else:
		var power_curve := 1.0
		if speed_abs < 20.0:
			power_curve = 1.15
		elif speed_abs > 80.0:
			power_curve = 0.75
		eng_force = throttle_input * max_engine_force * _engine_force_mult * power_curve
		brk = brake_input * max_brake_force
	if handbrake_input > 0.5:
		brk = maxf(brk, handbrake_force)
		if wheel_rl:
			wheel_rl.brake = handbrake_force * 1.3
		if wheel_rr:
			wheel_rr.brake = handbrake_force * 1.3
	else:
		if wheel_rl:
			wheel_rl.brake = 0.0
		if wheel_rr:
			wheel_rr.brake = 0.0
	var cond := 1.0
	if GameState:
		cond = clampf(GameState.vehicle_condition / 100.0, 0.35, 1.0)
	engine_force = eng_force * cond
	brake = brk
	var local_vel := global_transform.basis.inverse() * linear_velocity
	var lateral: float = local_vel.x
	var max_lat := 9.0 if handbrake_input < 0.5 else 14.0
	if absf(lateral) > max_lat:
		local_vel.x = signf(lateral) * max_lat
		linear_velocity = global_transform.basis * local_vel

func _update_speed_and_gear() -> void:
	var local_z := (-global_transform.basis.z).dot(linear_velocity)
	current_speed_kmh = local_z * 3.6
	var display := absf(current_speed_kmh)
	speed_changed.emit(display)
	var g := "N"
	if is_reverse:
		g = "R"
	elif display < 1.0 and throttle_input < 0.05:
		g = "N"
	elif display < 25.0:
		g = "1"
	elif display < 50.0:
		g = "2"
	elif display < 80.0:
		g = "3"
	else:
		g = "4"
	if g != current_gear:
		current_gear = g
		gear_changed.emit(g)

func _update_fuel(delta: float) -> void:
	if GameState == null:
		return
	var use := idle_consumption
	if absf(throttle_input) > 0.05:
		use += fuel_consumption_rate * absf(throttle_input)
	GameState.consume_fuel(use * delta * 60.0)
	if GameState.fuel <= 5.0:
		fuel_critical.emit()

func _update_lights() -> void:
	_set_brakelights(brake_input > 0.25 or handbrake_input > 0.5)

func _update_audio() -> void:
	if AudioManager and AudioManager.has_method("update_engine"):
		AudioManager.update_engine(absf(current_speed_kmh), throttle_input)
	if brake_input > 0.4 and absf(current_speed_kmh) > 15.0 and AudioManager and AudioManager.has_method("play_brake"):
		AudioManager.play_brake()

func set_throttle(v: float) -> void:
	throttle_input = clampf(v, 0.0, 1.0)

func set_brake(v: float) -> void:
	brake_input = clampf(v, 0.0, 1.0)

func set_steer(v: float) -> void:
	steer_input = clampf(v, -1.0, 1.0)

func set_handbrake(v: float) -> void:
	handbrake_input = clampf(v, 0.0, 1.0)

func _set_headlights(on: bool) -> void:
	if headlight_l:
		headlight_l.visible = on
		headlight_l.light_energy = 2.4 if on else 0.0
	if headlight_r:
		headlight_r.visible = on
		headlight_r.light_energy = 2.4 if on else 0.0

func _set_brakelights(on: bool) -> void:
	if brakelight_l:
		brakelight_l.light_energy = 2.0 if on else 0.35
	if brakelight_r:
		brakelight_r.light_energy = 2.0 if on else 0.35

func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	var up := state.transform.basis.y
	if up.dot(Vector3.UP) < 0.35:
		var t := state.transform
		t.basis = Basis.looking_at(-t.basis.z, Vector3.UP)
		state.transform = t
