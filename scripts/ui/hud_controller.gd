extends CanvasLayer
## Stillway HUD — status chips, job card, speed cluster.

@onready var speed_value: Label = $SpeedCluster/SpeedValue
@onready var speed_unit: Label = $SpeedCluster/Unit
@onready var gear_label: Label = $SpeedCluster/Gear
@onready var cash_label: Label = $TopLeft/Cash
@onready var fuel_label: Label = $TopLeft/Fuel
@onready var cond_label: Label = $TopLeft/Condition
@onready var job_label: Label = $TopRight/JobCard/JobText
@onready var nav_label: Label = $TopRight/JobCard/NavText
@onready var toast: Label = $Toast

var _toast_t: float = 0.0

func _ready() -> void:
	if toast:
		toast.visible = false
	if Locale:
		Locale.language_changed.connect(func(_c): refresh_all())
	refresh_all()

func set_speed(kmh: float) -> void:
	if speed_value:
		speed_value.text = "%d" % int(kmh)

func set_gear(g: String) -> void:
	if gear_label:
		gear_label.text = g

func refresh_all() -> void:
	if cash_label:
		cash_label.text = Locale.format_money(GameState.money) if Locale else ("$%.0f" % GameState.money)
	if fuel_label:
		var pct := int((GameState.fuel / GameState.MAX_FUEL) * 100.0)
		fuel_label.text = "%d%%" % pct
	if cond_label:
		cond_label.text = "%d%%" % int(GameState.condition)
	if speed_unit and Locale:
		speed_unit.text = Locale.t("kmh")
	var m := MissionManager.get_active_mission()
	if job_label:
		if m.is_empty():
			job_label.text = Locale.t("no_job") if Locale else "No active job"
		else:
			job_label.text = str(m.get("title", "Job"))

func show_toast(text: String, duration: float = 3.0) -> void:
	if toast:
		toast.text = text
		toast.visible = true
		_toast_t = duration

func _process(delta: float) -> void:
	if _toast_t > 0.0:
		_toast_t -= delta
		if _toast_t <= 0.0 and toast:
			toast.visible = false
