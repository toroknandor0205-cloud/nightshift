extends RefCounted
class_name StillwayUI

static func apply_button(btn: Button, fill: Color = Color(0.11, 0.12, 0.15, 0.92), accent: bool = false) -> void:
	if btn == null:
		return
	var n := StyleBoxFlat.new()
	n.bg_color = fill if not accent else Color(0.62, 0.14, 0.12, 0.95)
	n.set_corner_radius_all(14)
	n.content_margin_left = 12
	n.content_margin_right = 12
	n.content_margin_top = 10
	n.content_margin_bottom = 10
	var h := n.duplicate() as StyleBoxFlat
	h.bg_color = fill.lightened(0.08) if not accent else Color(0.72, 0.18, 0.14, 1.0)
	var p := n.duplicate() as StyleBoxFlat
	p.bg_color = fill.darkened(0.1) if not accent else Color(0.45, 0.1, 0.08, 1.0)
	btn.add_theme_stylebox_override("normal", n)
	btn.add_theme_stylebox_override("hover", h)
	btn.add_theme_stylebox_override("pressed", p)
	btn.add_theme_stylebox_override("focus", n)
	btn.add_theme_color_override("font_color", Color(0.92, 0.91, 0.89, 1))
