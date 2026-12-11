extends Control
## Circular speedometer matching Stillway low-poly HUD reference.

@export var max_speed: float = 140.0
var speed: float = 0.0
var gear: String = "N"

func set_speed(kmh: float) -> void:
	speed = maxf(0.0, kmh)
	queue_redraw()

func set_gear(g: String) -> void:
	gear = g
	queue_redraw()

func _draw() -> void:
	var c := size * 0.5
	var r := minf(size.x, size.y) * 0.42
	draw_arc(c, r + 4.0, 0.0, TAU, 64, Color(0.15, 0.16, 0.18, 0.95), 6.0, true)
	draw_circle(c, r + 2.0, Color(0.05, 0.055, 0.07, 0.92))
	var start := deg_to_rad(135.0)
	var sweep := deg_to_rad(270.0)
	for i in range(0, 15):
		var t := float(i) / 14.0
		var a := start + sweep * t
		var outer := c + Vector2(cos(a), sin(a)) * r
		var inner := c + Vector2(cos(a), sin(a)) * (r - (12.0 if i % 2 == 0 else 7.0))
		draw_line(inner, outer, Color(0.55, 0.58, 0.62, 0.9), 2.0)
	var ratio := clampf(speed / max_speed, 0.0, 1.0)
	var na := start + sweep * ratio
	var tip := c + Vector2(cos(na), sin(na)) * (r - 16.0)
	draw_line(c, tip, Color(0.91, 0.25, 0.25, 1.0), 3.5)
	draw_circle(c, 6.0, Color(0.91, 0.25, 0.25, 1.0))
	var font := ThemeDB.fallback_font
	var fs := 28
	var txt := "%d" % int(speed)
	var sz := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs)
	draw_string(font, c - sz * 0.5 + Vector2(0, 8), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(0.96, 0.96, 0.97, 1))
	var u := "KM/H"
	var usz := font.get_string_size(u, HORIZONTAL_ALIGNMENT_LEFT, -1, 11)
	draw_string(font, c - usz * 0.5 + Vector2(0, 28), u, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.55, 0.58, 0.62, 1))
	draw_string(font, Vector2(12, 22), gear, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0.91, 0.25, 0.25, 1))
