extends CanvasLayer
## Stillway HUD — resilient node paths + locale money.

var _toast_t: float = 0.0

func _ready() -> void:
	var toast := get_node_or_null("Toast") as Label
	if toast:
		toast.visible = false
	if Locale:
		Locale.language_changed.connect(func(_c): refresh_all())
	refresh_all()

func set_speed(kmh: float) -> void:
	var l := get_node_or_null("SpeedCluster/SpeedValue") as Label
	if l:
		l.text = "%d" % int(kmh)

func set_gear(g: String) -> void:
	var l := get_node_or_null("SpeedCluster/Gear") as Label
	if l:
		l.text = g

func refresh_all() -> void:
	var cash := get_node_or_null("TopLeft/Cash") as Label
	if cash == null:
		cash = get_node_or_null("TopRight/CashChip/Cash") as Label
	if cash:
		cash.text = Locale.format_money(GameState.money) if Locale else ("$%.0f" % GameState.money)
	var fuel := get_node_or_null("TopLeft/Fuel") as Label
	if fuel:
		fuel.text = "%d%%" % int((GameState.fuel / GameState.MAX_FUEL) * 100.0)
	var fuel_txt := get_node_or_null("TopLeft/FuelBar/FuelText") as Label
	if fuel_txt:
		fuel_txt.text = "%.0f L" % GameState.fuel
	var cond := get_node_or_null("TopLeft/Condition") as Label
	if cond:
		cond.text = "%d%%" % int(GameState.condition)
	var unit := get_node_or_null("SpeedCluster/Unit") as Label
	if unit and Locale:
		unit.text = Locale.t("kmh")
	var job := get_node_or_null("TopRight/JobCard/JobText") as Label
	if job == null:
		job = get_node_or_null("JobChip/JobText") as Label
	var m := MissionManager.get_active_mission()
	if job:
		if m.is_empty():
			job.text = Locale.t("no_job") if Locale else "No active job"
		else:
			job.text = str(m.get("title", "Job"))

func show_toast(text: String, duration: float = 3.0) -> void:
	var toast := get_node_or_null("Toast") as Label
	if toast:
		toast.text = text
		toast.visible = true
		_toast_t = duration

func _process(delta: float) -> void:
	if _toast_t > 0.0:
		_toast_t -= delta
		if _toast_t <= 0.0:
			var toast := get_node_or_null("Toast") as Label
			if toast:
				toast.visible = false
