extends Control
## Reliable multitouch driving controls using Button nodes (large hit targets).

signal throttle_changed(value: float)
signal brake_changed(value: float)
signal steer_changed(value: float)
signal handbrake_changed(value: float)
signal pause_pressed()

var _steer: float = 0.0
var _throttle: float = 0.0
var _brake: float = 0.0
var _handbrake: float = 0.0
var _sensitivity: float = 1.0

@onready var btn_left: BaseButton = $LeftSide/SteerLeft
@onready var btn_right: BaseButton = $LeftSide/SteerRight
@onready var btn_accel: BaseButton = $RightSide/Accel
@onready var btn_brake: BaseButton = $RightSide/Brake
@onready var btn_handbrake: BaseButton = $RightSide/Handbrake
@onready var btn_pause: BaseButton = $TopBar/PauseButton

func _ready() -> void:
	_sensitivity = float(GameState.settings.get("touch_sensitivity", 1.0))
	_wire(btn_left, _on_left_down, _on_left_up)
	_wire(btn_right, _on_right_down, _on_right_up)
	_wire(btn_accel, _on_accel_down, _on_accel_up)
	_wire(btn_brake, _on_brake_down, _on_brake_up)
	_wire(btn_handbrake, _on_hb_down, _on_hb_up)
	if btn_pause:
		btn_pause.pressed.connect(func(): pause_pressed.emit())
		btn_pause.process_mode = Node.PROCESS_MODE_ALWAYS

func _wire(btn: BaseButton, on_down: Callable, on_up: Callable) -> void:
	if btn == null:
		return
	btn.button_down.connect(on_down)
	btn.button_up.connect(on_up)
	btn.mouse_filter = Control.MOUSE_FILTER_STOP

func _on_left_down() -> void:
	_steer = -1.0 * _sensitivity
	steer_changed.emit(clampf(_steer, -1.0, 1.0))

func _on_left_up() -> void:
	if _steer < 0.0:
		_steer = 0.0
	steer_changed.emit(_steer)

func _on_right_down() -> void:
	_steer = 1.0 * _sensitivity
	steer_changed.emit(clampf(_steer, -1.0, 1.0))

func _on_right_up() -> void:
	if _steer > 0.0:
		_steer = 0.0
	steer_changed.emit(_steer)

func _on_accel_down() -> void:
	_throttle = 1.0
	throttle_changed.emit(_throttle)

func _on_accel_up() -> void:
	_throttle = 0.0
	throttle_changed.emit(0.0)

func _on_brake_down() -> void:
	_brake = 1.0
	brake_changed.emit(1.0)

func _on_brake_up() -> void:
	_brake = 0.0
	brake_changed.emit(0.0)

func _on_hb_down() -> void:
	_handbrake = 1.0
	handbrake_changed.emit(1.0)

func _on_hb_up() -> void:
	_handbrake = 0.0
	handbrake_changed.emit(0.0)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		pause_pressed.emit()

func set_sensitivity(value: float) -> void:
	_sensitivity = clampf(value, 0.4, 1.6)
