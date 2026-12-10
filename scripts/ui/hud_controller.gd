extends CanvasLayer
## Stillway race-style HUD — speed cluster, job chip, fuel bar.

@onready var speed_value: Label = $SpeedCluster/SpeedValue
@onready var gear_label: Label = $SpeedCluster/Gear
@onready var cash_label: Label = $TopRight/CashChip/Cash
@onready var fuel_fill: ColorRect = $TopLeft/FuelBar/Fill
@onready var fuel_label: Label = $TopLeft/FuelBar/FuelText
@onready var job_label: Label = $JobChip/JobText
@onready var nav_label: Label = $JobChip/NavText
@onready var toast: Label = $Toast

var _toast_t: float = 0.0
var _fuel_max_w: float = 120.0

func _ready() -> void:
	if fuel_fill:
		_fuel_max_w = fuel_fill.size.x if fuel_fill.size.x > 10 else 120.0
	if toast:
		toast.visible = false
	refresh_all()

func set_speed(kmh: float) -> void:
	if speed_value:
		speed_value.text = "%d" % int(kmh)

func set_gear(g: String) -> void:
	if gear_label:
		gear_label.text = g

func set_cash(amount: float) -> void:
	if cash_label:
		cash_label.text = "$%.0f" % amount

func set_fuel(current: float, maximum: float = 50.0) -> void:
	if fuel_label:
		fuel_label.text = "%.0f L" % current
	if fuel_fill:
		var ratio := clampf(current / maxf(maximum, 1.0), 0.0, 1.0)
		fuel_fill.size.x = _fuel_max_w * ratio
		if ratio < 0.2:
			fuel_fill.color = Color(0.85, 0.25, 0.2, 1)
		elif ratio < 0.45:
			fuel_fill.color = Color(0.9, 0.7, 0.2, 1)
		else:
			fuel_fill.color = Color(0.35, 0.75, 0.55, 1)

func set_job(title: String, distance_m: float = -1.0) -> void:
	if job_label:
		job_label.text = title if title != "" else "No active job"
	if nav_label:
		if distance_m >= 0.0 and title != "":
			nav_label.text = "%.0f m" % distance_m
		else:
			nav_label.text = ""

func show_toast(text: String, duration: float = 3.0) -> void:
	if toast:
		toast.text = text
		toast.visible = true
		_toast_t = duration

func refresh_all() -> void:
	set_cash(GameState.money)
	set_fuel(GameState.fuel, 50.0)
	var m := MissionManager.get_active_mission()
	if m.is_empty():
		set_job("")
	else:
		set_job(str(m.get("title", "Job")))

func _process(delta: float) -> void:
	if _toast_t > 0.0:
		_toast_t -= delta
		if _toast_t <= 0.0 and toast:
			toast.visible = false
