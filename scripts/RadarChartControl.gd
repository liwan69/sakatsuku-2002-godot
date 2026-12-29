class_name RadarChartControl
extends Control

## Classic Sega Sakatsuku 2002 6-axis Hexagon Radar Chart (v5.0 Console Edition).
## Axes: 進攻, 防守, 體能, 技術, 速度, 戰術 (0..100).
## Supports:
## - Player Current Ability + Gold Potential Cap dual polygon
## - Team Overall Power Hexagon + Center Badge
## - Pre-Match Home vs Away Comparison & Training Boost Preview overlay

const AXIS_LABELS: Array[String] = ["進攻", "防守", "體能", "技術", "速度", "戰術"]
const RING_COUNT: int = 4

var _stats: Array[float] = [50.0, 50.0, 50.0, 50.0, 50.0, 50.0]
var _cap_stats: Array[float] = []
var _compare_stats: Array[float] = []
var _boost_axes: Array[int] = []

var _primary_fill: Color = Color(0.10, 0.86, 0.50, 0.48)
var _primary_line: Color = Color(0.22, 1.0, 0.60, 0.98)
var _compare_fill: Color = Color(0.98, 0.42, 0.16, 0.34)
var _compare_line: Color = Color(1.0, 0.62, 0.20, 0.95)
var _center_badge: String = ""


func _init() -> void:
	custom_minimum_size = Vector2(180.0, 168.0)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	queue_redraw()


func _parse_hex_arr(raw: Array) -> Array[float]:
	var out: Array[float] = []
	for i in range(6):
		if i < raw.size():
			out.append(clampf(float(raw[i]), 0.0, 100.0))
		else:
			out.append(50.0)
	return out


func set_stats(p_stats: Array) -> void:
	_stats = _parse_hex_arr(p_stats)
	_cap_stats.clear()
	_compare_stats.clear()
	_boost_axes.clear()
	queue_redraw()


func set_stats_with_cap(p_stats: Array, p_cap: Array, badge_txt: String = "") -> void:
	_stats = _parse_hex_arr(p_stats)
	_cap_stats = _parse_hex_arr(p_cap)
	_compare_stats.clear()
	_boost_axes.clear()
	_center_badge = badge_txt
	queue_redraw()


func set_team_hex(p_stats: Array, badge_txt: String = "", fill_col: Color = Color(0.12, 0.72, 1.0, 0.45), line_col: Color = Color(0.38, 0.92, 1.0, 0.98)) -> void:
	_stats = _parse_hex_arr(p_stats)
	_cap_stats.clear()
	_compare_stats.clear()
	_boost_axes.clear()
	_primary_fill = fill_col
	_primary_line = line_col
	_center_badge = badge_txt
	queue_redraw()


func set_comparison(
	home_stats: Array,
	away_stats: Array,
	home_fill: Color = Color(0.12, 0.86, 0.52, 0.44),
	home_line: Color = Color(0.24, 1.0, 0.64, 0.98),
	away_fill: Color = Color(0.98, 0.36, 0.22, 0.34),
	away_line: Color = Color(1.0, 0.58, 0.26, 0.96),
	badge_txt: String = ""
) -> void:
	_stats = _parse_hex_arr(home_stats)
	_cap_stats.clear()
	_compare_stats = _parse_hex_arr(away_stats)
	_boost_axes.clear()
	_primary_fill = home_fill
	_primary_line = home_line
	_compare_fill = away_fill
	_compare_line = away_line
	_center_badge = badge_txt
	queue_redraw()


func set_training_preview(base_stats: Array, target_stats: Array, boost_axes: Array[int], badge_txt: String = "") -> void:
	_stats = _parse_hex_arr(base_stats)
	_cap_stats.clear()
	_compare_stats = _parse_hex_arr(target_stats)
	_boost_axes = boost_axes.duplicate()
	_primary_fill = Color(0.10, 0.66, 0.96, 0.44)
	_primary_line = Color(0.38, 0.90, 1.0, 0.96)
	_compare_fill = Color(0.98, 0.82, 0.16, 0.28)
	_compare_line = Color(1.0, 0.88, 0.28, 0.98)
	_center_badge = badge_txt
	queue_redraw()


func _draw() -> void:
	var w: float = size.x
	var h: float = size.y
	if w < 24.0 or h < 24.0:
		return

	var center: Vector2 = Vector2(w * 0.5, h * 0.51)
	var radius: float = minf(w * 0.33, h * 0.33)
	if radius < 10.0:
		return

	var dirs: Array[Vector2] = []
	for i in range(6):
		var angle: float = -PI * 0.5 + float(i) * (TAU / 6.0)
		dirs.append(Vector2(cos(angle), sin(angle)))

	# Dark navy arcade backdrop hexagon
	var outer_hex: PackedVector2Array = PackedVector2Array()
	for i in range(6):
		outer_hex.append(center + dirs[i] * radius)
	draw_colored_polygon(outer_hex, Color(0.04, 0.11, 0.23, 0.78))

	# 4 concentric hexagon grid rings
	for ring_idx in range(1, RING_COUNT + 1):
		var frac: float = float(ring_idx) / float(RING_COUNT)
		var ring_pts: PackedVector2Array = PackedVector2Array()
		for i in range(6):
			ring_pts.append(center + dirs[i] * (radius * frac))
		ring_pts.append(ring_pts[0])
		var is_outer: bool = (ring_idx == RING_COUNT)
		var ring_col: Color = Color(0.58, 0.84, 1.0, 0.78) if is_outer else Color(0.42, 0.66, 0.84, 0.34)
		draw_polyline(ring_pts, ring_col, 1.8 if is_outer else 1.0, true)

	# 6 spoke axes (highlight boosted axes during training preview!)
	for i in range(6):
		var is_b: bool = _boost_axes.has(i)
		var sp_col: Color = Color(1.0, 0.86, 0.24, 0.88) if is_b else Color(0.45, 0.70, 0.88, 0.38)
		draw_line(center, center + dirs[i] * radius, sp_col, 2.0 if is_b else 1.0, true)

	# Optional Potential Cap polygon (translucent gold outer ceiling!)
	if _cap_stats.size() == 6:
		var cap_poly: PackedVector2Array = PackedVector2Array()
		for i in range(6):
			var ratio: float = clampf(_cap_stats[i] / 100.0, 0.04, 1.0)
			cap_poly.append(center + dirs[i] * (radius * ratio))
		draw_colored_polygon(cap_poly, Color(0.98, 0.80, 0.18, 0.16))
		var cap_ol: PackedVector2Array = cap_poly.duplicate()
		cap_ol.append(cap_poly[0])
		draw_polyline(cap_ol, Color(1.0, 0.84, 0.26, 0.82), 1.8, true)

	# Optional Comparison / Target Boost polygon
	if _compare_stats.size() == 6:
		var cmp_poly: PackedVector2Array = PackedVector2Array()
		for i in range(6):
			var ratio: float = clampf(_compare_stats[i] / 100.0, 0.04, 1.0)
			cmp_poly.append(center + dirs[i] * (radius * ratio))
		draw_colored_polygon(cmp_poly, _compare_fill)
		var cmp_ol: PackedVector2Array = cmp_poly.duplicate()
		cmp_ol.append(cmp_poly[0])
		draw_polyline(cmp_ol, _compare_line, 2.1, true)

	# Primary Stat polygon
	var stat_poly: PackedVector2Array = PackedVector2Array()
	for i in range(6):
		var ratio: float = clampf(_stats[i] / 100.0, 0.04, 1.0)
		stat_poly.append(center + dirs[i] * (radius * ratio))
	draw_colored_polygon(stat_poly, _primary_fill)

	var stat_outline: PackedVector2Array = stat_poly.duplicate()
	stat_outline.append(stat_poly[0])
	draw_polyline(stat_outline, _primary_line, 2.4, true)

	# Vertex dots
	for i in range(6):
		var pt: Vector2 = stat_poly[i]
		draw_circle(pt, 4.6, Color(_primary_line.r, _primary_line.g, _primary_line.b, 0.36))
		draw_circle(pt, 2.8, Color(0.96, 1.0, 0.98, 1.0))

	var font: Font = get_theme_default_font()
	if font == null:
		return

	# Optional center badge (e.g. "戰力 58" or "總評 66")
	if _center_badge != "":
		var c_sz: int = clampi(int(roundf(minf(w, h) * 0.082)), 11, 16)
		var c_ts: Vector2 = font.get_string_size(_center_badge, HORIZONTAL_ALIGNMENT_LEFT, -1, c_sz)
		var cx: float = center.x - c_ts.x * 0.5
		var cy: float = center.y + float(c_sz) * 0.35
		draw_string(font, Vector2(cx + 1.0, cy + 1.0), _center_badge, HORIZONTAL_ALIGNMENT_LEFT, -1, c_sz, Color(0.0, 0.0, 0.0, 0.92))
		draw_string(font, Vector2(cx, cy), _center_badge, HORIZONTAL_ALIGNMENT_LEFT, -1, c_sz, Color(1.0, 0.90, 0.32, 1.0))

	# Clean vertex labels (crisp iPhone readable!)
	var font_size: int = clampi(int(roundf(minf(w, h) * 0.078)), 11, 15)
	var label_dist: float = radius + float(font_size) * 1.24
	for i in range(6):
		var is_b: bool = _boost_axes.has(i)
		var suffix: String = "▲" if is_b else ""
		var grd: String = GameState.stat_to_grade(int(roundf(_stats[i])))
		var label_text: String = "%s%s%s" % [AXIS_LABELS[i], grd, suffix]
		var txt_size: Vector2 = font.get_string_size(label_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
		var anchor: Vector2 = center + dirs[i] * label_dist
		var draw_x: float = anchor.x - txt_size.x * 0.5
		if dirs[i].x > 0.3:
			draw_x = anchor.x - txt_size.x * 0.28
		elif dirs[i].x < -0.3:
			draw_x = anchor.x - txt_size.x * 0.72
		var draw_y: float = anchor.y + float(font_size) * 0.35
		if i == 0:
			draw_y = anchor.y + float(font_size) * 0.14
		elif i == 3:
			draw_y = anchor.y + float(font_size) * 0.58

		draw_x = clampf(draw_x, 2.0, maxf(2.0, w - txt_size.x - 2.0))
		draw_y = clampf(draw_y, float(font_size) + 1.0, maxf(float(font_size) + 1.0, h - 2.0))

		var l_col: Color = Color(1.0, 0.88, 0.28, 1.0) if is_b else Color(0.94, 0.98, 1.0, 1.0)
		draw_string(font, Vector2(draw_x + 1.0, draw_y + 1.0), label_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color(0.0, 0.04, 0.10, 0.88))
		draw_string(font, Vector2(draw_x, draw_y), label_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, l_col)
