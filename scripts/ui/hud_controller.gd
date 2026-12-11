extends CanvasLayer
## Stillway HUD — low-poly reference layout (chips + speed + job).

func refresh_all() -> void:
	_cash()
	_fuel()
	_condition()
	_job()

func _cash() -> void:
	var l := get_node_or_null("TopLeft/Cash") as Label
	if l == null:
		return
	if Locale:
		l.text = Locale.format_money(GameState.money)
	else:
		l.text = "$ %.0f" % GameState.money

func _fuel() -> void:
	var pct := clampf(GameState.fuel, 0.0, 100.0)
	var l := get_node_or_null("TopLeft/Fuel") as Label
	if l:
		l.text = "FUEL  %d%%" % int(pct)
		l.add_theme_color_override("font_color", Color("E84141") if pct < 25.0 else Color(0.95, 0.4, 0.35, 1))

func _condition() -> void:
	var pct := clampf(GameState.vehicle_condition, 0.0, 100.0)
	var l := get_node_or_null("TopLeft/Condition") as Label
	if l:
		l.text = "COND.  %d%%" % int(pct)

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
		if typeof(dist) == TYPE_FLOAT or typeof(dist) == TYPE_INT:
			if float(dist) >= 1000.0:
				nav.text = "%.1f km" % (float(dist) / 1000.0)
			else:
				nav.text = "%d m" % int(dist)
		else:
			nav.text = str(m.get("destination", ""))
