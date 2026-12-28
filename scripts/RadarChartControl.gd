class_name RadarChartControl
extends Control

## Classic Sega Sakatsuku 2002 6-axis Hexagon Radar Chart.
## Axes: 進攻, 防守, 體能, 技術, 速度, 戰術 (0..100).

const AXIS_LABELS: Array[String] = ["進攻", "防守", "體能", "技術", "速度", "戰術"]
const RING_COUNT: int = 4

var _stats: Array[float] = [50.0, 50.0, 50.0, 50.0, 50.0, 50.0]


func _init() -> void:
	custom_minimum_size = Vector2(180.0, 170.0)


func _ready() -> void:
	queue_redraw()


func set_stats(p_stats: Array) -> void:
	var updated: Array[float] = []
	for i in range(6):
		if i < p_stats.size():
			var raw_val: Variant = p_stats[i]
			updated.append(clampf(float(raw_val), 0.0, 100.0))
		else:
			updated.append(50.0)
	_stats = updated
	queue_redraw()


func _draw() -> void:
	var w: float = size.x
	var h: float = size.y
	if w < 24.0 or h < 24.0:
		return

	var center: Vector2 = Vector2(w * 0.5, h * 0.52)
	var radius: float = minf(w * 0.34, h * 0.34)
	if radius < 10.0:
		return

	var dirs: Array[Vector2] = []
	for i in range(6):
		var angle: float = -PI * 0.5 + float(i) * (TAU / 6.0)
		dirs.append(Vector2(cos(angle), sin(angle)))

	# Subtle dark navy backdrop hexagon for Sega arcade readability
	var outer_hex: PackedVector2Array = PackedVector2Array()
	for i in range(6):
		outer_hex.append(center + dirs[i] * radius)
	draw_colored_polygon(outer_hex, Color(0.05, 0.13, 0.25, 0.72))

	# 4 concentric hexagon grid rings
	for ring_idx in range(1, RING_COUNT + 1):
		var frac: float = float(ring_idx) / float(RING_COUNT)
		var ring_pts: PackedVector2Array = PackedVector2Array()
		for i in range(6):
			ring_pts.append(center + dirs[i] * (radius * frac))
		ring_pts.append(ring_pts[0])
		var is_outer: bool = (ring_idx == RING_COUNT)
		var ring_col: Color = Color(0.55, 0.80, 0.96, 0.70) if is_outer else Color(0.42, 0.66, 0.84, 0.34)
		var ring_w: float = 1.6 if is_outer else 1.0
		draw_polyline(ring_pts, ring_col, ring_w, true)

	# 6 spoke axes from center to vertices
	for i in range(6):
		draw_line(center, center + dirs[i] * radius, Color(0.45, 0.70, 0.88, 0.38), 1.0, true)

	# Stat polygon (translucent emerald fill + bold green outline)
	var stat_poly: PackedVector2Array = PackedVector2Array()
	for i in range(6):
		var ratio: float = clampf(_stats[i] / 100.0, 0.04, 1.0)
		stat_poly.append(center + dirs[i] * (radius * ratio))
	draw_colored_polygon(stat_poly, Color(0.09, 0.84, 0.48, 0.44))

	var stat_outline: PackedVector2Array = stat_poly.duplicate()
	stat_outline.append(stat_poly[0])
	draw_polyline(stat_outline, Color(0.18, 0.98, 0.56, 0.98), 2.4, true)

	# Vertex dots with subtle glow
	for i in range(6):
		var pt: Vector2 = stat_poly[i]
		draw_circle(pt, 5.0, Color(0.16, 0.95, 0.55, 0.34))
		draw_circle(pt, 3.0, Color(0.92, 1.0, 0.95, 1.0))

	# Clean vertex labels
	var font: Font = get_theme_default_font()
	if font == null:
		return

	var font_size: int = clampi(int(roundf(minf(w, h) * 0.072)), 10, 14)
	var label_dist: float = radius + float(font_size) * 1.25
	for i in range(6):
		var label_text: String = "%s%d" % [AXIS_LABELS[i], int(roundf(_stats[i]))]
		var txt_size: Vector2 = font.get_string_size(label_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
		var anchor: Vector2 = center + dirs[i] * label_dist
		var draw_x: float = anchor.x - txt_size.x * 0.5
		if dirs[i].x > 0.3:
			draw_x = anchor.x - txt_size.x * 0.32
		elif dirs[i].x < -0.3:
			draw_x = anchor.x - txt_size.x * 0.68
		var draw_y: float = anchor.y + float(font_size) * 0.35
		if i == 0:
			draw_y = anchor.y + float(font_size) * 0.15
		elif i == 3:
			draw_y = anchor.y + float(font_size) * 0.55

		draw_x = clampf(draw_x, 2.0, maxf(2.0, w - txt_size.x - 2.0))
		draw_y = clampf(draw_y, float(font_size) + 1.0, maxf(float(font_size) + 1.0, h - 2.0))

		# Subtle drop shadow for crispness
		draw_string(font, Vector2(draw_x + 1.0, draw_y + 1.0), label_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color(0.0, 0.04, 0.10, 0.85))
		draw_string(font, Vector2(draw_x, draw_y), label_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color(0.92, 0.97, 1.0, 1.0))
