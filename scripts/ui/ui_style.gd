extends RefCounted
class_name StillwayUI

const BG := Color("101318")
const SURFACE := Color("191E25")
const SURFACE2 := Color("222A34")
const BORDER := Color("303945")
const TEXT := Color("F0F1F2")
const TEXT2 := Color("929BA5")
const ACCENT := Color("E84141")
const ACCENT_HOVER := Color("F05252")
const SUCCESS := Color("64B987")
const WARNING := Color("E8AD69")

static func apply_menu_row(btn: Button, selected: bool = false) -> void:
	if btn == null:
		return
	var n := StyleBoxFlat.new()
	n.bg_color = Color(0.08, 0.09, 0.11, 0.55) if not selected else Color(0.91, 0.25, 0.25, 0.92)
	n.set_corner_radius_all(6)
	n.content_margin_left = 16
	n.content_margin_right = 16
	n.content_margin_top = 12
	n.content_margin_bottom = 12
	n.border_width_left = 3 if selected else 0
	n.border_color = ACCENT
	var h := n.duplicate() as StyleBoxFlat
	h.bg_color = Color(0.12, 0.13, 0.16, 0.75) if not selected else ACCENT_HOVER
	var p := n.duplicate() as StyleBoxFlat
	p.bg_color = ACCENT.darkened(0.15) if selected else Color(0.06, 0.07, 0.09, 0.8)
	btn.add_theme_stylebox_override("normal", n)
	btn.add_theme_stylebox_override("hover", h)
	btn.add_theme_stylebox_override("pressed", p)
	btn.add_theme_stylebox_override("focus", n)
	btn.add_theme_stylebox_override("disabled", n)
	btn.add_theme_color_override("font_color", TEXT)
	btn.add_theme_color_override("font_hover_color", Color.WHITE)
	btn.add_theme_color_override("font_pressed_color", Color.WHITE)
	btn.add_theme_color_override("font_disabled_color", TEXT2)
	btn.add_theme_font_size_override("font_size", 16)

static func apply_button(btn: Button, fill: Color = SURFACE2, accent: bool = false) -> void:
	if btn == null:
		return
	var n := StyleBoxFlat.new()
	n.bg_color = ACCENT if accent else fill
	n.set_corner_radius_all(8)
	n.content_margin_left = 14
	n.content_margin_right = 14
	n.content_margin_top = 10
	n.content_margin_bottom = 10
	var h := n.duplicate() as StyleBoxFlat
	h.bg_color = ACCENT_HOVER if accent else fill.lightened(0.08)
	var p := n.duplicate() as StyleBoxFlat
	p.bg_color = ACCENT.darkened(0.12) if accent else fill.darkened(0.1)
	btn.add_theme_stylebox_override("normal", n)
	btn.add_theme_stylebox_override("hover", h)
	btn.add_theme_stylebox_override("pressed", p)
	btn.add_theme_stylebox_override("focus", n)
	btn.add_theme_color_override("font_color", TEXT)
	btn.add_theme_font_size_override("font_size", 15)
