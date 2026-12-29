class_name PitchFormationControl
extends Control

## SEGA 創造球會 2002 — 綠茵草地 2D 互動排陣與黃金連攜線視覺圖
## 直接喺草地顯示正選 11 人位置、球衣背號、體力條、狀態燈與連攜紅/藍/灰線，點擊即可即時換位！

signal slot_clicked(slot_idx: int)

const FONT_PATH: String = "res://assets/fonts/hk_arcade_bold.otf"
static var _font: Font = null

var _state: GameState = null
var _selected_slot: int = -1
var _slot_centers: Array[Vector2] = []


func _init() -> void:
	custom_minimum_size = Vector2(360, 224)
	mouse_filter = Control.MOUSE_FILTER_STOP
	if _font == null and ResourceLoader.exists(FONT_PATH):
		var f_res: Resource = ResourceLoader.load(FONT_PATH)
		if f_res is Font:
			_font = f_res as Font


func set_data(state: GameState, selected_slot: int = -1) -> void:
	_state = state
	_selected_slot = selected_slot
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			var best_i: int = -1
			var best_d: float = 28.0
			for i: int in range(_slot_centers.size()):
				var d: float = mb.position.distance_to(_slot_centers[i])
				if d < best_d:
					best_d = d
					best_i = i
			if best_i >= 0:
				slot_clicked.emit(best_i)
				accept_event()


func _draw() -> void:
	var w: float = size.x
	var h: float = size.y
	if w < 40.0 or h < 40.0:
		return

	# 1. Mowed emerald football turf stripes & stadium border
	draw_rect(Rect2(0, 0, w, h), Color(0.06, 0.28, 0.14, 0.96), true)
	var stripe_cnt: int = 8
	var sw: float = (w - 12.0) / float(stripe_cnt)
	for i: int in range(stripe_cnt):
		var col: Color = Color(0.11, 0.44, 0.21, 0.96) if (i % 2 == 0) else Color(0.08, 0.37, 0.17, 0.96)
		draw_rect(Rect2(6.0 + float(i) * sw, 6.0, sw, h - 12.0), col, true)

	# 2. Crisp white pitch markings (touchlines, halfway line, center circle, penalty areas)
	var line_c: Color = Color(0.92, 0.98, 0.94, 0.72)
	var pr: Rect2 = Rect2(10.0, 10.0, w - 20.0, h - 20.0)
	draw_rect(pr, line_c, false, 1.8)
	var mid_x: float = pr.position.x + pr.size.x * 0.5
	var mid_y: float = pr.position.y + pr.size.y * 0.5
	draw_line(Vector2(mid_x, pr.position.y), Vector2(mid_x, pr.end.y), line_c, 1.5)
	draw_arc(Vector2(mid_x, mid_y), minf(pr.size.x, pr.size.y) * 0.18, 0.0, TAU, 32, line_c, 1.5)
	draw_circle(Vector2(mid_x, mid_y), 2.5, line_c)
	# Left & right penalty boxes
	var box_w: float = pr.size.x * 0.15
	var box_h: float = pr.size.y * 0.52
	draw_rect(Rect2(pr.position.x, mid_y - box_h * 0.5, box_w, box_h), line_c, false, 1.5)
	draw_rect(Rect2(pr.end.x - box_w, mid_y - box_h * 0.5, box_w, box_h), line_c, false, 1.5)

	# Outer metallic gold-accent frame
	draw_rect(Rect2(1.0, 1.0, w - 2.0, h - 2.0), Color(0.95, 0.78, 0.24, 0.85), false, 2.0)

	if _state == null:
		return
	var slots: Array = GameState.FORMATIONS.get(_state.formation, GameState.FORMATIONS["4-4-2"]) as Array
	var n: int = mini(11, mini(slots.size(), _state.squad.size()))
	_slot_centers.clear()

	# Compute screen centers (GameState slots: x=0.06..0.85 left-to-right GK->FW, y=0.14..0.86 top-to-bottom)
	for i: int in range(n):
		var sd: Dictionary = slots[i] as Dictionary
		var fx: float = clampf(float(sd.get("x", 0.5)), 0.05, 0.94)
		var fy: float = clampf(float(sd.get("y", 0.5)), 0.08, 0.92)
		var px: float = pr.position.x + 14.0 + fx * (pr.size.x - 28.0)
		var py: float = pr.position.y + 14.0 + fy * (pr.size.y - 28.0)
		_slot_centers.append(Vector2(px, py))

	# 3. Draw Chemistry Links between neighboring starters (紅金=黃金連攜 >=72, 藍青=良好 55-71, 灰=磨合中)
	for i: int in range(n):
		var pi: Dictionary = _state.squad[i] as Dictionary
		var ci_dict: Dictionary = pi.get("chem", {}) as Dictionary
		for j: int in range(i + 1, n):
			var dist: float = _slot_centers[i].distance_to(_slot_centers[j])
			if dist > pr.size.x * 0.34:
				continue
			var pj: Dictionary = _state.squad[j] as Dictionary
			var kj: String = str(int(pj.get("id", -1)))
			var cv: int = int(ci_dict.get(kj, 44))
			var l_col: Color = Color(0.65, 0.72, 0.80, 0.26)
			var l_w: float = 1.4
			if cv >= 72:
				l_col = Color(1.0, 0.34, 0.26, 0.92)
				l_w = 3.2
			elif cv >= 55:
				l_col = Color(0.24, 0.84, 1.0, 0.72)
				l_w = 2.2
			draw_line(_slot_centers[i], _slot_centers[j], l_col, l_w, true)

	# 4. Draw Starter Player Discs + Numbers + Names + Stamina Mini-Bars
	var kit_c: Color = _state.kit_color
	var gk_c: Color = Color(0.92, 0.72, 0.14, 1.0)
	for i: int in range(n):
		var p: Dictionary = _state.squad[i] as Dictionary
		var c: Vector2 = _slot_centers[i]
		var is_gk: bool = (i == 0)
		var is_sel: bool = (i == _selected_slot)
		var fill_c: Color = gk_c if is_gk else kit_c

		if is_sel:
			draw_circle(c, 17.5, Color(1.0, 0.88, 0.24, 0.42))
			draw_arc(c, 17.5, 0.0, TAU, 24, Color(1.0, 0.92, 0.28, 1.0), 2.5)

		# Ground shadow + disc body + white rim
		draw_circle(c + Vector2(1.5, 2.0), 12.5, Color(0.0, 0.0, 0.0, 0.42))
		draw_circle(c, 12.2, fill_c)
		draw_arc(c, 12.2, 0.0, TAU, 24, Color.WHITE if not is_sel else Color(1.0, 0.92, 0.25, 1.0), 2.0)

		# Condition indicator dot (top-right of disc)
		var cond: int = int(p.get("cond", 70))
		var cond_c: Color = Color(0.25, 0.98, 0.45, 1.0) if cond >= 78 else (Color(1.0, 0.86, 0.24, 1.0) if cond >= 55 else Color(1.0, 0.34, 0.34, 1.0))
		draw_circle(c + Vector2(9.5, -8.5), 3.6, Color(0.05, 0.08, 0.12, 0.95))
		draw_circle(c + Vector2(9.5, -8.5), 2.6, cond_c)

		# Jersey number inside disc + short player name below disc
		if _font != null:
			var num_s: String = str(i + 1)
			var n_sz: Vector2 = _font.get_string_size(num_s, HORIZONTAL_ALIGNMENT_CENTER, -1, 11)
			draw_string(_font, Vector2(c.x - n_sz.x * 0.5, c.y + 4.0), num_s, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color.WHITE)

			var pname: String = String(p.get("name", ""))
			if pname.length() > 4:
				pname = pname.substr(0, 4)
			var p_sz: Vector2 = _font.get_string_size(pname, HORIZONTAL_ALIGNMENT_CENTER, -1, 10)
			var pill_w: float = maxf(34.0, p_sz.x + 8.0)
			var pill_r: Rect2 = Rect2(c.x - pill_w * 0.5, c.y + 12.5, pill_w, 13.0)
			draw_rect(pill_r, Color(0.04, 0.08, 0.16, 0.84), true)
			draw_string(_font, Vector2(c.x - p_sz.x * 0.5, c.y + 22.2), pname, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0.98, 0.98, 1.0, 1.0))

		# Stamina mini-bar right below name pill
		var fat: float = float(p.get("fatigue", 0))
		var st_ratio: float = clampf((100.0 - fat) / 100.0, 0.05, 1.0)
		var bar_r: Rect2 = Rect2(c.x - 14.0, c.y + 26.2, 28.0, 3.0)
		draw_rect(bar_r, Color(0.05, 0.08, 0.12, 0.85), true)
		var st_c: Color = Color(0.24, 0.95, 0.44, 1.0) if st_ratio >= 0.6 else (Color(1.0, 0.82, 0.22, 1.0) if st_ratio >= 0.35 else Color(1.0, 0.32, 0.30, 1.0))
		draw_rect(Rect2(bar_r.position.x, bar_r.position.y, bar_r.size.x * st_ratio, bar_r.size.y), st_c, true)

	# Legend top-right
	if _font != null:
		draw_rect(Rect2(w - 178.0, 8.0, 170.0, 18.0), Color(0.03, 0.07, 0.14, 0.78), true)
		draw_line(Vector2(w - 172.0, 17.0), Vector2(w - 156.0, 17.0), Color(1.0, 0.34, 0.26, 0.95), 3.0)
		draw_string(_font, Vector2(w - 152.0, 21.0), "黃金連攜", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(1.0, 0.86, 0.44, 1.0))
		draw_line(Vector2(w - 92.0, 17.0), Vector2(w - 76.0, 17.0), Color(0.24, 0.84, 1.0, 0.85), 2.2)
		draw_string(_font, Vector2(w - 72.0, 21.0), "良好默契", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0.75, 0.94, 1.0, 1.0))
