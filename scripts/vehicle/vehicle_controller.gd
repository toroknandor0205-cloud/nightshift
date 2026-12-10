extends VehicleBody3D
## NIGHTSHIFT vehicle physics (VehicleBody3D).

signal speed_changed(speed_kmh: float)
signal gear_changed(gear: String)
signal fuel_critical()
signal collided(impact: float)

@export var max_engine_force: float = 180.0
@export var max_brake_force: float = 12.0
@export var max_steer_angle: float = 0.45
@export var steer_speed: float = 3.5
@export var handbrake_force: float = 8.0
@export var fuel_consumption_rate: float = 0.008
@export var idle_consumption: float = 0.001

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

func _ready() -> void:
	_apply_upgrades()
	_set_headlights(true)
	_set_brakelights(false)
	center_of_mass = Vector3(0, -0.3, 0.1)

func _apply_upgrades() -> void:
	var eng := GameState.get_upgrade_level("engine")
	_engine_force_mult = 1.0 + eng * 0.12
	var tires := GameState.get_upgrade_level("tires")
	for w in [wheel_fl, wheel_fr, wheel_rl, wheel_rr]:
		if w:
			w.wheel_friction_slip = 1.4 + tires * 0.15

func _physics_process(delta: float) -> void:
	if GameState.is_paused:
		engine_force = 0.0
		brake = max_brake_force
		return
	_update_steering(delta)
	_update_drive(delta)
	_update_fuel(delta)
	_update_speed()
	_update_gear()
	_update_lights()
	_record_position()

func _update_steering(delta: float) -> void:
	var speed_factor := clampf(1.0 - (current_speed_kmh / 120.0), 0.35, 1.0)
	var target_steer := steer_input * max_steer_angle * speed_factor
	current_steer = move_toward(current_steer, target_steer, steer_speed * delta)
	steering = current_steer

func _update_drive(_delta: float) -> void:
	if GameState.fuel <= 0.0:
		throttle_input = 0.0
		fuel_critical.emit()
	var eng_force := 0.0
	if is_reverse:
		eng_force = -throttle_input * max_engine_force * 0.55 * _engine_force_mult
	else:
		eng_force = throttle_input * max_engine_force * _engine_force_mult
	var brk := brake_input * max_brake_force
	if handbrake_input > 0.5:
		brk = maxf(brk, handbrake_force)
		if wheel_rl:
			wheel_rl.brake = handbrake_force
		if wheel_rr:
			wheel_rr.brake = handbrake_force
	else:
		if wheel_rl:
			wheel_rl.brake = 0.0
		if wheel_rr:
			wheel_rr.brake = 0.0
	var cond_factor := clampf(GameState.condition / 100.0, 0.6, 1.0)
	engine_force = eng_force * cond_factor
	brake = brk

func _update_fuel(delta: float) -> void:
	var consumption := idle_consumption
	if absf(throttle_input) > 0.05:
		consumption += fuel_consumption_rate * absf(throttle_input)
	GameState.consume_fuel(consumption * delta)

func _update_speed() -> void:
	var display_speed := absf(linear_velocity.length() * 3.6)
	current_speed_kmh = display_speed
	speed_changed.emit(display_speed)

func _update_gear() -> void:
	var new_gear := "N"
	if absf(current_speed_kmh) < 1.0 and absf(throttle_input) < 0.05:
		new_gear = "N"
	elif is_reverse or (throttle_input < -0.1 and current_speed_kmh < 5.0):
		new_gear = "R"
		is_reverse = true
	else:
		new_gear = "D"
		is_reverse = false
	if new_gear != current_gear:
		current_gear = new_gear
		gear_changed.emit(current_gear)

func _update_lights() -> void:
	_set_brakelights(brake_input > 0.1 or handbrake_input > 0.5)

func _set_headlights(on: bool) -> void:
	if headlight_l:
		headlight_l.visible = on
	if headlight_r:
		headlight_r.visible = on

func _set_brakelights(on: bool) -> void:
	if brakelight_l:
		brakelight_l.visible = on
		brakelight_l.light_energy = 2.5 if on else 0.0
	if brakelight_r:
		brakelight_r.visible = on
		brakelight_r.light_energy = 2.5 if on else 0.0

func _record_position() -> void:
	GameState.player_position = global_position
	GameState.player_rotation_y = rotation.y

func set_throttle(value: float) -> void:
	throttle_input = clampf(value, -1.0, 1.0)
	if value < -0.2 and absf(linear_velocity.length()) < 2.0:
		is_reverse = true
	elif value > 0.1:
		is_reverse = false

func set_brake(value: float) -> void:
	brake_input = clampf(value, 0.0, 1.0)

func set_steer(value: float) -> void:
	steer_input = clampf(value, -1.0, 1.0)

func set_handbrake(value: float) -> void:
	handbrake_input = clampf(value, 0.0, 1.0)
