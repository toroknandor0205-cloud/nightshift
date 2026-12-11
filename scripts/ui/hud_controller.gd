extends CanvasLayer
## Stillway HUD — low-poly reference: chips + circular dial + job card.

func refresh_all() -> void:
	_cash()
	_fuel()
	_condition()
	_job()

func set_speed(kmh: float) -> void:
	var dial := get_node_or_null("SpeedCluster/Dial")
	if dial and dial.has_method("set_speed"):
		dial.set_speed(kmh)
	var l := get_node_or_null("SpeedCluster/SpeedValue") as Label
	if l:
		l.text = "%d" % int(kmh)

func set_gear(g: String) -> void:
	var dial := get_node_or_null("SpeedCluster/Dial")
	if dial and dial.has_method("set_gear"):
		dial.set_gear(g)
	var l := get_node_or_null("SpeedCluster/Gear") as Label
	if l:
		l.text = g

func _cash() -> void:
	var l := get_node_or_null("TopLeft/CashChip/Cash") as Label
	if l == null:
		l = get_node_or_null("TopLeft/Cash") as Label
	if l == null:
		return
	if Locale:
		l.text = Locale.format_money(GameState.money)
	else:
		l.text = "$%.0f" % GameState.money

func _fuel() -> void:
	var pct := clampf(GameState.fuel, 0.0, 100.0)
	var l := get_node_or_null("TopLeft/FuelChip/Fuel") as Label
	if l == null:
		l = get_node_or_null("TopLeft/Fuel") as Label
	if l:
		l.text = "FUEL  %d%%" % int(pct)
	var fill := get_node_or_null("TopLeft/FuelChip/Bar/Fill") as ColorRect
	if fill:
		fill.anchor_right = pct / 100.0
		fill.offset_right = 0
		fill.color = Color("E84141") if pct < 25.0 else Color(0.91, 0.25, 0.25, 1)

func _condition() -> void:
	var pct := clampf(GameState.vehicle_condition, 0.0, 100.0)
	var l := get_node_or_null("TopLeft/CondChip/Condition") as Label
	if l == null:
		l = get_node_or_null("TopLeft/Condition") as Label
	if l:
		l.text = "COND.  %d%%" % int(pct)
	var fill := get_node_or_null("TopLeft/CondChip/Bar/Fill") as ColorRect
	if fill:
		fill.anchor_right = pct / 100.0
		fill.offset_right = 0

func _job() -> void:
	var job := get_node_or_null("TopRight/JobCard/JobText") as Label
	var nav := get_node_or_null("TopRight/JobCard/NavText") as Label
	var m = GameState.active_mission
	if m == null or not (m is Dictionary):
		if job:
			job.text = "CURRENT MISSION\n" + (Locale.t("no_job") if Locale else "No active job")
		if nav:
			nav.text = ""
		return
	var title := str(m.get("title", m.get("name", "Job")))
	if job:
		job.text = "CURRENT MISSION\n" + title
	if nav:
		var dist := m.get("distance", m.get("dist_m", 0))
		if typeof(dist) in [TYPE_FLOAT, TYPE_INT]:
			nav.text = ("%.1f km" % (float(dist) / 1000.0)) if float(dist) >= 1000.0 else ("%d m" % int(dist))
		else:
			nav.text = str(m.get("destination", ""))
