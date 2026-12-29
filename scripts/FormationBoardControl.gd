class_name FormationBoardControl
extends Control

## Interactive 2D Sega Sakatsuku 2002 Tactical Pitch Board.
## Renders grass stripes, pitch markings, live chemistry lines (連攜線),
## 11 color-coded position discs, condition dots, OVR, and nameplates.

signal slot_clicked(slot_index: int)

const LOCAL_FORMATIONS: Dictionary = {
	"4-4-2": [
		{"role": "GK", "x": 50.0, "y": 89.0},
		{"role": "DF", "x": 18.0, "y": 72.0},
		{"role": "DF", "x": 39.0, "y": 74.0},
		{"role": "DF", "x": 61.0, "y": 74.0},
		{"role": "DF", "x": 82.0, "y": 72.0},
		{"role": "MF", "x": 18.0, "y": 48.0},
		{"role": "MF", "x": 39.0, "y": 50.0},
		{"role": "MF", "x": 61.0, "y": 50.0},
		{"role": "MF", "x": 82.0, "y": 48.0},
		{"role": "FW", "x": 37.0, "y": 22.0},
		{"role": "FW", "x": 63.0, "y": 22.0},
	],
	"3-5-2": [
		{"role": "GK", "x": 50.0, "y": 89.0},
		{"role": "DF", "x": 25.0, "y": 74.0},
		{"role": "DF", "x": 50.0, "y": 76.0},
		{"role": "DF", "x": 75.0, "y": 74.0},
		{"role": "MF", "x": 14.0, "y": 50.0},
		{"role": "MF", "x": 34.0, "y": 54.0},
		{"role": "MF", "x": 50.0, "y": 44.0},
		{"role": "MF", "x": 66.0, "y": 54.0},
		{"role": "MF", "x": 86.0, "y": 50.0},
		{"role": "FW", "x": 37.0, "y": 21.0},
		{"role": "FW", "x": 63.0, "y": 21.0},
	],
	"4-3-3": [
		{"role": "GK", "x": 50.0, "y": 89.0},
		{"role": "DF", "x": 18.0, "y": 72.0},
		{"role": "DF", "x": 39.0, "y": 74.0},
		{"role": "DF", "x": 61.0, "y": 74.0},
		{"role": "DF", "x": 82.0, "y": 72.0},
		{"role": "MF", "x": 28.0, "y": 50.0},
		{"role": "MF", "x": 50.0, "y": 52.0},
		{"role": "MF", "x": 72.0, "y": 50.0},
		{"role": "FW", "x": 22.0, "y": 23.0},
		{"role": "FW", "x": 50.0, "y": 19.0},
		{"role": "FW", "x": 78.0, "y": 23.0},
	],
	"4-5-1": [
		{"role": "GK", "x": 50.0, "y": 89.0},
		{"role": "DF", "x": 18.0, "y": 72.0},
		{"role": "DF", "x": 39.0, "y": 74.0},
		{"role": "DF", "x": 61.0, "y": 74.0},
		{"role": "DF", "x": 82.0, "y": 72.0},
		{"role": "MF", "x": 15.0, "y": 46.0},
		{"role": "MF", "x": 33.0, "y": 54.0},
		{"role": "MF", "x": 50.0, "y": 44.0},
		{"role": "MF", "x": 67.0, "y": 54.0},
		{"role": "MF", "x": 85.0, "y": 46.0},
		{"role": "FW", "x": 50.0, "y": 20.0},
	],
}

const CHEM_NEIGHBOR_DIST: float = 36.0
const CLICK_HIT_RADIUS: float = 32.0

var _formation: String = "4-4-2"
var _starters: Array = []
var _selected_idx: int = -1


func _init() -> void:
	custom_minimum_size = Vector2(320.0, 270.0)
	mouse_filter = Control.MOUSE_FILTER_STOP


func _ready() -> void:
	queue_redraw()


func set_board_data(p_formation: String, p_starters: Array, p_selected_idx: int) -> void:
	_formation = p_formation if LOCAL_FORMATIONS.has(p_formation) else "4-4-2"
	_starters = p_starters.duplicate()
	_selected_idx = p_selected_idx
	queue_redraw()


func _get_slots() -> Array:
	var slots_var: Variant = LOCAL_FORMATIONS.get(_formation, LOCAL_FORMATIONS["4-4-2"])
	if slots_var is Array:
		return slots_var as Array
	return LOCAL_FORMATIONS["4-4-2"] as Array


func _pitch_rect() -> Rect2:
	var pad_x: float = 10.0
	var pad_y: float = 8.0
	return Rect2(pad_x, pad_y, maxf(20.0, size.x - pad_x * 2.0), maxf(20.0, size.y - pad_y * 2.0))


func _slot_to_screen(slot: Dictionary, pitch: Rect2) -> Vector2:
	var sx: float = float(slot.get("x", 50.0)) / 100.0
	var sy: float = float(slot.get("y", 50.0)) / 100.0
	return Vector2(pitch.position.x + sx * pitch.size.x, pitch.position.y + sy * pitch.size.y)


func _gui_input(event: InputEvent) -> void:
	var tap_pos: Vector2 = Vector2.ZERO
	var is_tap: bool = false

	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			tap_pos = mb.position
			is_tap = true
	elif event is InputEventScreenTouch:
		var st: InputEventScreenTouch = event as InputEventScreenTouch
		if st.pressed:
			tap_pos = st.position
			is_tap = true

	if not is_tap:
		return

	var pitch: Rect2 = _pitch_rect()
	var slots: Array = _get_slots()
	var best_idx: int = -1
	var best_dist: float = CLICK_HIT_RADIUS

	for i in range(slots.size()):
		var slot_dict: Dictionary = slots[i] as Dictionary
		var center: Vector2 = _slot_to_screen(slot_dict, pitch)
		var d: float = tap_pos.distance_to(center)
		if d <= best_dist:
			best_dist = d
			best_idx = i

	if best_idx >= 0:
		accept_event()
		slot_clicked.emit(best_idx)


func _lookup_pair_chem(p_a: Dictionary, p_b: Dictionary) -> float:
	var id_a: Variant = p_a.get("id", -1)
	var id_b: Variant = p_b.get("id", -1)
	var val_ab: float = 20.0
	var val_ba: float = 20.0
	var found_ab: bool = false
	var found_ba: bool = false

	var chem_a_var: Variant = p_a.get("chem", null)
	if chem_a_var is Dictionary:
		var chem_a: Dictionary = chem_a_var as Dictionary
		var key_b: String = str(id_b)
		if chem_a.has(key_b):
			val_ab = float(chem_a.get(key_b, 20))
			found_ab = true
		elif chem_a.has(id_b):
			val_ab = float(chem_a.get(id_b, 20))
			found_ab = true

	var chem_b_var: Variant = p_b.get("chem", null)
	if chem_b_var is Dictionary:
		var chem_b: Dictionary = chem_b_var as Dictionary
		var key_a: String = str(id_a)
		if chem_b.has(key_a):
			val_ba = float(chem_b.get(key_a, 20))
			found_ba = true
		elif chem_b.has(id_a):
			val_ba = float(chem_b.get(id_a, 20))
			found_ba = true

	if found_ab and found_ba:
		return (val_ab + val_ba) * 0.5
	if found_ab:
		return val_ab
	if found_ba:
		return val_ba
	return 20.0


func _position_color(pos: String) -> Color:
	var p: String = pos.to_upper()
	if p == "FW" or p == "ST" or p == "CF" or p == "LW" or p == "RW":
		return Color(0.86, 0.20, 0.22, 1.0)
	if p == "MF" or p == "CM" or p == "DM" or p == "AM" or p == "LM" or p == "RM":
		return Color(0.14, 0.72, 0.34, 1.0)
	if p == "DF" or p == "CB" or p == "LB" or p == "RB":
		return Color(0.16, 0.48, 0.88, 1.0)
	return Color(0.88, 0.68, 0.12, 1.0)


func _condition_color(p: Dictionary) -> Color:
	var raw: Variant = p.get("cond", p.get("condition", 2))
	if raw is String:
		var s: String = String(raw)
		if s.contains("絕好") or s.contains("極佳"):
			return Color(1.0, 0.34, 0.14, 1.0)
		if s.contains("好"):
			return Color(0.24, 0.94, 0.42, 1.0)
		if s.contains("普"):
			return Color(0.98, 0.84, 0.20, 1.0)
		if s.contains("絕不"):
			return Color(0.58, 0.42, 0.78, 1.0)
		if s.contains("不"):
			return Color(0.32, 0.66, 0.98, 1.0)
		return Color(0.98, 0.84, 0.20, 1.0)

	var v: float = float(raw)
	if v > 5.0:
		if v >= 82.0:
			return Color(1.0, 0.34, 0.14, 1.0)
		if v >= 65.0:
			return Color(0.24, 0.94, 0.42, 1.0)
		if v >= 45.0:
			return Color(0.98, 0.84, 0.20, 1.0)
		if v >= 28.0:
			return Color(0.32, 0.66, 0.98, 1.0)
		return Color(0.58, 0.42, 0.78, 1.0)

	var iv: int = int(roundf(v))
	if iv >= 4:
		return Color(1.0, 0.34, 0.14, 1.0)
	if iv == 3:
		return Color(0.24, 0.94, 0.42, 1.0)
	if iv == 2:
		return Color(0.98, 0.84, 0.20, 1.0)
	if iv == 1:
		return Color(0.32, 0.66, 0.98, 1.0)
	return Color(0.58, 0.42, 0.78, 1.0)


func _get_player_ovr(p: Dictionary) -> int:
	if p.has("ovr"):
		return int(roundf(float(p.get("ovr", 50))))
	var stats_var: Variant = p.get("stats", null)
	if stats_var is Array:
		var arr: Array = stats_var as Array
		if not arr.is_empty():
			var total: float = 0.0
			for s in arr:
				total += float(s)
			return int(roundf(total / float(arr.size())))
	elif stats_var is Dictionary:
		var d: Dictionary = stats_var as Dictionary
		if not d.is_empty():
			var total: float = 0.0
			for k in d.keys():
				total += float(d[k])
			return int(roundf(total / float(d.size())))
	return 50


func _draw() -> void:
	if size.x < 40.0 or size.y < 40.0:
		return

	# Outer stadium pitch surround frame
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.06, 0.24, 0.12, 1.0), true)

	var pitch: Rect2 = _pitch_rect()
	var px: float = pitch.position.x
	var py: float = pitch.position.y
	var pw: float = pitch.size.x
	var ph: float = pitch.size.y

	# Mowed grass stripes (8 horizontal bands)
	var stripe_count: int = 8
	var stripe_h: float = ph / float(stripe_count)
	for i in range(stripe_count):
		var col: Color = Color(0.11, 0.47, 0.20, 1.0) if (i % 2 == 0) else Color(0.14, 0.54, 0.24, 1.0)
		draw_rect(Rect2(px, py + float(i) * stripe_h, pw, stripe_h + 0.5), col, true)

	# Crisp white pitch markings
	var line_col: Color = Color(0.92, 0.98, 0.93, 0.78)
	var lw: float = 1.6
	draw_rect(pitch, line_col, false, lw)

	# Halfway line & center circle
	var mid_y: float = py + ph * 0.5
	draw_line(Vector2(px, mid_y), Vector2(px + pw, mid_y), line_col, lw, true)
	var center_pt: Vector2 = Vector2(px + pw * 0.5, mid_y)
	var circle_r: float = minf(pw, ph) * 0.13
	draw_arc(center_pt, circle_r, 0.0, TAU, 36, line_col, lw, true)
	draw_circle(center_pt, 2.6, line_col)

	# Top & bottom penalty boxes + 6-yard goal boxes
	var pen_w: float = pw * 0.52
	var pen_h: float = ph * 0.15
	var six_w: float = pw * 0.26
	var six_h: float = ph * 0.065
	draw_rect(Rect2(px + (pw - pen_w) * 0.5, py, pen_w, pen_h), line_col, false, lw)
	draw_rect(Rect2(px + (pw - six_w) * 0.5, py, six_w, six_h), line_col, false, lw)
	draw_rect(Rect2(px + (pw - pen_w) * 0.5, py + ph - pen_h, pen_w, pen_h), line_col, false, lw)
	draw_rect(Rect2(px + (pw - six_w) * 0.5, py + ph - six_h, six_w, six_h), line_col, false, lw)

	var slots: Array = _get_slots()
	var slot_centers: Array[Vector2] = []
	for i in range(slots.size()):
		var sd: Dictionary = slots[i] as Dictionary
		slot_centers.append(_slot_to_screen(sd, pitch))

	# LIVE CHEMISTRY LINES (連攜線) between neighboring starters (dist < 36 in 0..100 space, skip GK idx 0)
	for i in range(1, slots.size()):
		var sa: Dictionary = slots[i] as Dictionary
		var va: Vector2 = Vector2(float(sa.get("x", 50.0)), float(sa.get("y", 50.0)))
		for j in range(i + 1, slots.size()):
			var sb: Dictionary = slots[j] as Dictionary
			var vb: Vector2 = Vector2(float(sb.get("x", 50.0)), float(sb.get("y", 50.0)))
			if va.distance_to(vb) >= CHEM_NEIGHBOR_DIST:
				continue

			var chem_val: float = 20.0
			if i < _starters.size() and j < _starters.size():
				var pa_var: Variant = _starters[i]
				var pb_var: Variant = _starters[j]
				if pa_var is Dictionary and pb_var is Dictionary:
					chem_val = _lookup_pair_chem(pa_var as Dictionary, pb_var as Dictionary)

			var p1: Vector2 = slot_centers[i]
			var p2: Vector2 = slot_centers[j]
			if chem_val >= 75.0:
				# Thick glowing crimson-red golden-link chemistry!
				draw_line(p1, p2, Color(1.0, 0.16, 0.24, 0.34), 7.5, true)
				draw_line(p1, p2, Color(0.98, 0.14, 0.22, 0.96), 3.4, true)
			elif chem_val >= 55.0:
				# Bright orange strong chemistry
				draw_line(p1, p2, Color(1.0, 0.56, 0.10, 0.28), 5.2, true)
				draw_line(p1, p2, Color(1.0, 0.58, 0.12, 0.90), 2.5, true)
			elif chem_val >= 38.0:
				# Yellow growing chemistry
				draw_line(p1, p2, Color(0.98, 0.88, 0.20, 0.82), 2.0, true)
			else:
				# Thin white-grey base chemistry
				draw_line(p1, p2, Color(0.86, 0.90, 0.94, 0.42), 1.3, true)

	# 11 Player Discs + OVR + Condition Dot + Dark Pill Nameplate
	var font: Font = get_theme_default_font()
	var disc_r: float = clampf(minf(pw, ph) * 0.056, 12.0, 17.0)
	var ovr_font_size: int = clampi(int(roundf(disc_r * 0.85)), 10, 14)
	var name_font_size: int = clampi(int(roundf(disc_r * 0.68)), 9, 12)

	for i in range(slots.size()):
		var sd: Dictionary = slots[i] as Dictionary
		var center: Vector2 = slot_centers[i]
		var slot_role: String = String(sd.get("role", "MF"))

		var p_dict: Dictionary = {}
		if i < _starters.size() and _starters[i] is Dictionary:
			p_dict = _starters[i] as Dictionary

		var pos_str: String = String(p_dict.get("pos", slot_role))
		var disc_col: Color = _position_color(pos_str)
		var is_selected: bool = (i == _selected_idx)

		# Ground drop shadow
		draw_circle(center + Vector2(0.0, 2.5), disc_r, Color(0.0, 0.0, 0.0, 0.38))

		# Golden highlight ring on selected slot
		if is_selected:
			draw_circle(center, disc_r + 5.0, Color(1.0, 0.84, 0.16, 0.36))
			draw_arc(center, disc_r + 3.2, 0.0, TAU, 32, Color(1.0, 0.88, 0.22, 1.0), 2.8, true)

		# Main colored disc + crisp white border
		draw_circle(center, disc_r, disc_col)
		draw_arc(center, disc_r, 0.0, TAU, 28, Color(0.97, 0.99, 1.0, 0.95), 1.8, true)

		# Condition color dot at top-right of disc
		var cond_pos: Vector2 = center + Vector2(disc_r * 0.72, -disc_r * 0.72)
		var cond_col: Color = _condition_color(p_dict)
		draw_circle(cond_pos, 4.4, Color(0.05, 0.08, 0.14, 0.95))
		draw_circle(cond_pos, 3.2, cond_col)

		if font == null:
			continue

		# Classic Sakatsuku S / A-E grade inside disc (mysterious non-numeric rating!)
		var ovr_text: String = GameState.stat_to_grade(_get_player_ovr(p_dict)) if not p_dict.is_empty() else slot_role
		var ovr_sz: Vector2 = font.get_string_size(ovr_text, HORIZONTAL_ALIGNMENT_LEFT, -1, ovr_font_size)
		var ovr_pos: Vector2 = Vector2(center.x - ovr_sz.x * 0.5, center.y + float(ovr_font_size) * 0.36)
		draw_string(font, ovr_pos + Vector2(1.0, 1.0), ovr_text, HORIZONTAL_ALIGNMENT_LEFT, -1, ovr_font_size, Color(0.0, 0.0, 0.0, 0.75))
		draw_string(font, ovr_pos, ovr_text, HORIZONTAL_ALIGNMENT_LEFT, -1, ovr_font_size, Color(1.0, 1.0, 1.0, 1.0))

		# Dark pill nameplate below disc
		var p_name: String = String(p_dict.get("name", slot_role))
		if p_name.length() > 5:
			p_name = p_name.substr(0, 5)
		var name_sz: Vector2 = font.get_string_size(p_name, HORIZONTAL_ALIGNMENT_LEFT, -1, name_font_size)
		var pill_w: float = maxf(name_sz.x + 8.0, 28.0)
		var pill_h: float = float(name_font_size) + 4.0
		var pill_x: float = clampf(center.x - pill_w * 0.5, 2.0, maxf(2.0, size.x - pill_w - 2.0))
		var pill_y: float = clampf(center.y + disc_r + 2.0, 2.0, maxf(2.0, size.y - pill_h - 1.0))
		var pill_rect: Rect2 = Rect2(pill_x, pill_y, pill_w, pill_h)
		var pill_bg: Color = Color(0.12, 0.16, 0.04, 0.88) if is_selected else Color(0.04, 0.09, 0.18, 0.84)
		draw_rect(pill_rect, pill_bg, true)
		var border_col: Color = Color(1.0, 0.86, 0.22, 0.95) if is_selected else Color(0.60, 0.78, 0.92, 0.45)
		draw_rect(pill_rect, border_col, false, 1.0)
		var name_pos: Vector2 = Vector2(pill_x + (pill_w - name_sz.x) * 0.5, pill_y + float(name_font_size) + 1.0)
		draw_string(font, name_pos, p_name, HORIZONTAL_ALIGNMENT_LEFT, -1, name_font_size, Color(0.95, 0.98, 1.0, 1.0))
