extends VehicleBody3D
## Stillway vehicle - weighty night driving + audio hooks.

signal speed_changed(speed_kmh: float)
signal gear_changed(gear: String)
signal fuel_critical()
signal collided(impact: float)

@export var max_engine_force: float = 240.0
@export var max_brake_force: float = 20.0
@export var max_steer_angle: float = 0.42
@export var steer_speed: float = 2.8
@export var steer_return_speed: float = 4.0
@export var handbrake_force: float = 14.0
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
	mass = maxf(mass, 1420.0)
	center_of_mass = Vector3(0.0, -0.45, 0.15)
	linear_damp = 0.05
	angular_damp = 0.8
	_configure_wheels()
	_apply_upgrades()
	_set_headlights(true)
	_set_brakelights(false)

func _configure_wheels() -> void:
	for w in [wheel_fl, wheel_fr]:
		if w == null: continue
		w.use_as_traction = true
		w.use_as_steering = true
		w.wheel_radius = 0.33
		w.wheel_rest_length = 0.15
		w.wheel_friction_slip = 2.8
		w.suspension_travel = 0.18
		w.suspension_stiffness = 55.0
		w.suspension_max_force = 9000.0
		w.damping_compression = 0.9
		w.damping_relaxation = 1.05
		w.wheel_roll_influence = 0.25
	for w in [wheel_rl, wheel_rr]:
		if w == null: continue
		w.use_as_traction = true
		w.use_as_steering = false
		w.wheel_radius = 0.33
		w.wheel_rest_length = 0.15
		w.wheel_friction_slip = 3.0
		w.suspension_travel = 0.16
		w.suspension_stiffness = 50.0
		w.suspension_max_force = 8500.0
		w.damping_compression = 0.95
		w.damping_relaxation = 1.1
		w.wheel_roll_influence = 0.35

func _apply_upgrades() -> void:
	var eng := GameState.get_upgrade_level("engine")
	_engine_force_mult = 1.0 + eng * 0.14
	var tires := GameState.get_upgrade_level("tires")
	_traction_mult = 1.0 + tires * 0.12
	for w in [wheel_fl, wheel_fr, wheel_rl, wheel_rr]:
		if w:
			w.wheel_friction_slip = (2.8 if w.use_as_steering else 3.0) * _traction_mult

func _physics_process(delta: float) -> void:
	if GameState.is_paused:
		engine_force = 0.0
		brake = max_brake_force * 0.5
		return
	_update_steering(delta)
	_update_drive(delta)
	_update_fuel(delta)
	_update_speed()
	_update_gear()
	_update_lights()
	_record_position()
	_limit_side_slip(delta)

func _update_steering(delta: float) -> void:
	var speed_abs := absf(current_speed_kmh)
	var speed_factor := clampf(1.0 - (speed_abs / 95.0), 0.28, 1.0)
	var target := steer_input * max_steer_angle * speed_factor
	var rate := steer_speed if absf(steer_input) > 0.05 else steer_return_speed
	rate *= lerpf(1.0, 0.65, clampf(speed_abs / 80.0, 0.0, 1.0))
	current_steer = move_toward(current_steer, target, rate * delta)
	steering = current_steer

func _update_drive(_delta: float) -> void:
	if GameState.fuel <= 0.0:
		throttle_input = 0.0
		fuel_critical.emit()
	var speed_abs := absf(current_speed_kmh)
	var power_curve := 1.0
	if speed_abs > 40.0:
		power_curve = clampf(1.0 - (speed_abs - 40.0) / 90.0, 0.35, 1.0)
	var eng_force := 0.0
	if is_reverse:
		eng_force = -throttle_input * max_engine_force * 0.45 * _engine_force_mult
	else:
		eng_force = throttle_input * max_engine_force * _engine_force_mult * power_curve
	var brk := brake_input * max_brake_force
	if brake_input > 0.5 and speed_abs < 8.0:
		brk *= 1.4
	if handbrake_input > 0.5:
		brk = maxf(brk, handbrake_force)
		if wheel_rl:
			wheel_rl.brake = handbrake_force * 1.2
			wheel_rl.wheel_friction_slip = 1.2
		if wheel_rr:
			wheel_rr.brake = handbrake_force * 1.2
			wheel_rr.wheel_friction_slip = 1.2
	else:
		if wheel_rl:
			wheel_rl.brake = 0.0
			wheel_rl.wheel_friction_slip = 3.0 * _traction_mult
		if wheel_rr:
			wheel_rr.brake = 0.0
			wheel_rr.wheel_friction_slip = 3.0 * _traction_mult
	var cond := clampf(GameState.condition / 100.0, 0.55, 1.0)
	engine_force = eng_force * cond
	brake = brk

func _limit_side_slip(delta: float) -> void:
	var local_vel := global_transform.basis.inverse() * linear_velocity
	var lateral := local_vel.x
	var max_lat := 2.2 + absf(current_speed_kmh) * 0.02
	if absf(lateral) > max_lat and handbrake_input < 0.5:
		local_vel.x = move_toward(lateral, 0.0, 8.0 * delta)
		linear_velocity = global_transform.basis * local_vel

func _update_fuel(delta: float) -> void:
	var consumption := idle_consumption
	if absf(throttle_input) > 0.05:
		consumption += fuel_consumption_rate * absf(throttle_input)
	GameState.consume_fuel(consumption * delta)

func _update_speed() -> void:
	var display := absf(linear_velocity.length() * 3.6)
	current_speed_kmh = display
	speed_changed.emit(display)
	if AudioManager:
		AudioManager.update_engine(display, throttle_input)
	if brake_input > 0.4 and display > 15.0 and AudioManager:
		AudioManager.play_brake()

func _update_gear() -> void:
	var new_gear := "N"
	if absf(current_speed_kmh) < 1.2 and absf(throttle_input) < 0.05:
		new_gear = "N"
	elif is_reverse or (throttle_input < -0.15 and current_speed_kmh < 6.0):
		new_gear = "R"
		is_reverse = true
	else:
		new_gear = "D"
		is_reverse = false
	if new_gear != current_gear:
		current_gear = new_gear
		gear_changed.emit(current_gear)

func _update_lights() -> void:
	_set_brakelights(brake_input > 0.08 or handbrake_input > 0.5)

func _set_headlights(on: bool) -> void:
	if headlight_l:
		headlight_l.visible = on
		headlight_l.light_energy = 7.0 if on else 0.0
	if headlight_r:
		headlight_r.visible = on
		headlight_r.light_energy = 7.0 if on else 0.0

func _set_brakelights(on: bool) -> void:
	if brakelight_l:
		brakelight_l.visible = on
		brakelight_l.light_energy = 3.0 if on else 0.15
	if brakelight_r:
		brakelight_r.visible = on
		brakelight_r.light_energy = 3.0 if on else 0.15

func _record_position() -> void:
	GameState.player_position = global_position
	GameState.player_rotation_y = rotation.y

func set_throttle(value: float) -> void:
	throttle_input = clampf(value, -1.0, 1.0)
	if value < -0.2 and absf(linear_velocity.length()) < 2.5:
		is_reverse = true
	elif value > 0.1:
		is_reverse = false

func set_brake(value: float) -> void:
	brake_input = clampf(value, 0.0, 1.0)

func set_steer(value: float) -> void:
	steer_input = clampf(value, -1.0, 1.0)

func set_handbrake(value: float) -> void:
	handbrake_input = clampf(value, 0.0, 1.0)
