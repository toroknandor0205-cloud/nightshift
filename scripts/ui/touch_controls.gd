extends Control
## Multitouch driving controls for Android.

signal throttle_changed(value: float)
signal brake_changed(value: float)
signal steer_changed(value: float)
signal handbrake_changed(value: float)
signal pause_pressed()

@onready var btn_left: TouchScreenButton = $LeftSide/SteerLeft
@onready var btn_right: TouchScreenButton = $LeftSide/SteerRight
@onready var btn_accel: TouchScreenButton = $RightSide/Accel
@onready var btn_brake: TouchScreenButton = $RightSide/Brake
@onready var btn_handbrake: TouchScreenButton = $RightSide/Handbrake
@onready var btn_pause: Button = $TopBar/PauseButton

var _steer: float = 0.0
var _throttle: float = 0.0
var _brake: float = 0.0
var _handbrake: float = 0.0
var _sensitivity: float = 1.0

func _ready() -> void:
	_sensitivity = float(GameState.settings.get("touch_sensitivity", 1.0))
	_connect_buttons()
	set_process_input(true)

func _connect_buttons() -> void:
	if btn_left:
		btn_left.pressed.connect(_on_steer_left.bind(true))
		btn_left.released.connect(_on_steer_left.bind(false))
	if btn_right:
		btn_right.pressed.connect(_on_steer_right.bind(true))
		btn_right.released.connect(_on_steer_right.bind(false))
	if btn_accel:
		btn_accel.pressed.connect(_on_accel.bind(true))
		btn_accel.released.connect(_on_accel.bind(false))
	if btn_brake:
		btn_brake.pressed.connect(_on_brake.bind(true))
		btn_brake.released.connect(_on_brake.bind(false))
	if btn_handbrake:
		btn_handbrake.pressed.connect(_on_handbrake.bind(true))
		btn_handbrake.released.connect(_on_handbrake.bind(false))
	if btn_pause:
		btn_pause.pressed.connect(_on_pause)

func _on_steer_left(pressed: bool) -> void:
	if pressed:
		_steer = -1.0 * _sensitivity
	else:
		if _steer < 0.0:
			_steer = 0.0
	steer_changed.emit(clampf(_steer, -1.0, 1.0))

func _on_steer_right(pressed: bool) -> void:
	if pressed:
		_steer = 1.0 * _sensitivity
	else:
		if _steer > 0.0:
			_steer = 0.0
	steer_changed.emit(clampf(_steer, -1.0, 1.0))

func _on_accel(pressed: bool) -> void:
	_throttle = 1.0 if pressed else 0.0
	throttle_changed.emit(_throttle)

func _on_brake(pressed: bool) -> void:
	_brake = 1.0 if pressed else 0.0
	brake_changed.emit(_brake)

func _on_handbrake(pressed: bool) -> void:
	_handbrake = 1.0 if pressed else 0.0
	handbrake_changed.emit(_handbrake)

func _on_pause() -> void:
	pause_pressed.emit()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		pause_pressed.emit()

func set_sensitivity(value: float) -> void:
	_sensitivity = clampf(value, 0.4, 1.6)
