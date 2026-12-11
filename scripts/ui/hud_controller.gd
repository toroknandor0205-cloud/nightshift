extends CanvasLayer
## Stillway HUD — low-poly night delivery look, graphite + red.

func refresh_all() -> void:
	_cash()
	_fuel()
	_condition()
	_job()

func _cash() -> void:
	var l := get_node_or_null("TopLeft/Cash") as Label
	if l == null:
		l = get_node_or_null("TopLeft/CashRow/Cash") as Label
	if l and Locale:
		l.text = Locale.format_money(GameState.money)

func _fuel() -> void:
	var pct := clampf(GameState.fuel, 0.0, 100.0)
	var l := get_node_or_null("TopLeft/Fuel") as Label
	if l == null:
		l = get_node_or_null("TopLeft/FuelRow/Fuel") as Label
	if l:
		l.text = "%d%%" % int(pct)
	var fill := get_node_or_null("TopLeft/FuelBar/Fill") as ColorRect
	if fill == null:
		fill = get_node_or_null("TopLeft/FuelRow/FuelBar/Fill") as ColorRect
	if fill:
		fill.anchor_right = pct / 100.0
		fill.color = Color("E84141") if pct < 20.0 else Color("64B987")

func _condition() -> void:
	var pct := clampf(GameState.vehicle_condition, 0.0, 100.0)
	var l := get_node_or_null("TopLeft/Condition") as Label
	if l == null:
		l = get_node_or_null("TopLeft/CondRow/Condition") as Label
	if l:
		l.text = "%d%%" % int(pct)

func _job() -> void:
	var job := get_node_or_null("TopRight/JobCard/JobText") as Label
	var nav := get_node_or_null("TopRight/JobCard/NavText") as Label
	var m = GameState.active_mission
	if m == null or not (m is Dictionary):
		if job:
			job.text = Locale.t("no_job") if Locale else "No active job"
		if nav:
			nav.text = ""
		return
	if job:
		var title := str(m.get("title", m.get("name", "Job")))
		job.text = title
	if nav:
		var dest := str(m.get("destination", m.get("dest", "")))
		var dist := m.get("distance", m.get("dist_m", 0))
		if typeof(dist) == TYPE_FLOAT or typeof(dist) == TYPE_INT:
			if float(dist) >= 1000.0:
				nav.text = "%.1f km" % (float(dist) / 1000.0)
			else:
				nav.text = "%d m" % int(dist)
		else:
			nav.text = dest
