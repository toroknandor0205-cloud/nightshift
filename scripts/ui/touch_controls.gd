extends Control
## Stillway multitouch pads — gas + steer at once, styled holds.

signal throttle_changed(value: float)
signal brake_changed(value: float)
signal steer_changed(value: float)
signal handbrake_changed(value: float)
signal pause_pressed()

var _sensitivity: float = 1.0
var _left_held: bool = false
var _right_held: bool = false

@onready var btn_left: BaseButton = $LeftPad/SteerLeft
@onready var btn_right: BaseButton = $LeftPad/SteerRight
@onready var btn_accel: BaseButton = $RightPad/Accel
@onready var btn_brake: BaseButton = $RightPad/Brake
@onready var btn_handbrake: BaseButton = $RightPad/Handbrake
@onready var btn_pause: BaseButton = $PauseBtn

func _ready() -> void:
	_sensitivity = float(GameState.settings.get("touch_sensitivity", 1.0))
	_style_buttons()
	_wire_hold(btn_left, _on_left_down, _on_left_up)
	_wire_hold(btn_right, _on_right_down, _on_right_up)
	_wire_hold(btn_accel, _on_accel_down, _on_accel_up)
	_wire_hold(btn_brake, _on_brake_down, _on_brake_up)
	_wire_hold(btn_handbrake, _on_hb_down, _on_hb_up)
	if btn_pause:
		btn_pause.pressed.connect(func(): pause_pressed.emit())
		btn_pause.process_mode = Node.PROCESS_MODE_ALWAYS

func _style_buttons() -> void:
	StillwayUI.apply_button(btn_left, Color(0.1, 0.11, 0.14, 0.75), false)
	StillwayUI.apply_button(btn_right, Color(0.1, 0.11, 0.14, 0.75), false)
	StillwayUI.apply_button(btn_accel, Color(0.12, 0.28, 0.18, 0.85), false)
	StillwayUI.apply_button(btn_brake, Color(0.32, 0.12, 0.12, 0.85), false)
	StillwayUI.apply_button(btn_handbrake, Color(0.2, 0.16, 0.1, 0.8), false)
	StillwayUI.apply_button(btn_pause, Color(0.08, 0.09, 0.11, 0.85), false)
	for b in [btn_left, btn_right, btn_accel, btn_brake, btn_handbrake, btn_pause]:
		if b:
			b.mouse_filter = Control.MOUSE_FILTER_STOP
			b.focus_mode = Control.FOCUS_NONE
			b.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS

func _wire_hold(btn: BaseButton, on_down: Callable, on_up: Callable) -> void:
	if btn == null:
		return
	btn.button_down.connect(on_down)
	btn.button_up.connect(on_up)

func _emit_steer() -> void:
	var s := 0.0
	if _left_held:
		s -= 1.0
	if _right_held:
		s += 1.0
	steer_changed.emit(clampf(s * _sensitivity, -1.0, 1.0))

func _on_left_down() -> void:
	_left_held = true
	_emit_steer()

func _on_left_up() -> void:
	_left_held = false
	_emit_steer()

func _on_right_down() -> void:
	_right_held = true
	_emit_steer()

func _on_right_up() -> void:
	_right_held = false
	_emit_steer()

func _on_accel_down() -> void:
	throttle_changed.emit(1.0)

func _on_accel_up() -> void:
	throttle_changed.emit(0.0)

func _on_brake_down() -> void:
	brake_changed.emit(1.0)

func _on_brake_up() -> void:
	brake_changed.emit(0.0)

func _on_hb_down() -> void:
	handbrake_changed.emit(1.0)

func _on_hb_up() -> void:
	handbrake_changed.emit(0.0)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		pause_pressed.emit()
