class_name FinanceChartControl
extends Control

## SEGA 創造球會 2002 — 球會財政收支柱狀圖 ＋ 近 5 場勝負燈號視覺元件 (取代長篇文字牆！)

const FONT_PATH: String = "res://assets/fonts/hk_arcade_bold.otf"
static var _font: Font = null

var _amounts: Array[int] = []
var _labels: Array[String] = []
var _recent_form: Array[String] = [] # "W", "D", "L"
var _title: String = "近期財政收支走勢 (萬円)"


func _init() -> void:
	custom_minimum_size = Vector2(320, 132)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _font == null and ResourceLoader.exists(FONT_PATH):
		var f_res: Resource = ResourceLoader.load(FONT_PATH)
		if f_res is Font:
			_font = f_res as Font


func set_from_state(state: GameState) -> void:
	_amounts.clear()
	_labels.clear()
	_recent_form.clear()
	if state == null:
		queue_redraw()
		return

	# Take up to 10 most recent ledger entries (chronological left->right)
	var take_n: int = mini(10, state.ledger.size())
	for i: int in range(take_n - 1, -1, -1):
		var item: Dictionary = state.ledger[i] as Dictionary
		_amounts.append(int(item.get("amount", 0)))
		_labels.append("%d月" % int(item.get("month", state.month)))

	# Collect recent 5 played fixtures ("W" / "D" / "L")
	for f: Dictionary in state.fixtures:
		if bool(f.get("played", false)):
			var mg: int = int(f.get("my_goals", 0))
			var og: int = int(f.get("opp_goals", 0))
			_recent_form.append("W" if mg > og else ("L" if mg < og else "D"))
	if _recent_form.size() > 5:
		_recent_form = _recent_form.slice(_recent_form.size() - 5)

	queue_redraw()


func _draw() -> void:
	var w: float = size.x
	var h: float = size.y
	if w < 60.0 or h < 50.0:
		return

	# Deep navy satin card background
	draw_rect(Rect2(0, 0, w, h), Color(0.05, 0.11, 0.24, 0.90), true)
	draw_rect(Rect2(1.0, 1.0, w - 2.0, h - 2.0), Color(0.32, 0.62, 0.92, 0.72), false, 1.6)

	# Header title + Recent 5 matches form pills (top-right)
	if _font != null:
		draw_string(_font, Vector2(12.0, 18.0), _title, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(1.0, 0.88, 0.36, 1.0))

	var pill_x: float = w - 16.0
	for k: int in range(_recent_form.size() - 1, -1, -1):
		var tag: String = _recent_form[k]
		var pc: Color = Color(0.22, 0.86, 0.44, 1.0) if tag == "W" else (Color(0.95, 0.76, 0.20, 1.0) if tag == "D" else Color(0.92, 0.28, 0.30, 1.0))
		var lbl: String = "勝" if tag == "W" else ("和" if tag == "D" else "負")
		draw_circle(Vector2(pill_x, 14.0), 8.5, pc)
		if _font != null:
			draw_string(_font, Vector2(pill_x - 5.0, 18.0), lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0.04, 0.08, 0.12, 1.0))
		pill_x -= 21.0
	if _font != null and not _recent_form.is_empty():
		draw_string(_font, Vector2(pill_x - 42.0, 18.0), "近5戰:", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.76, 0.88, 1.0, 1.0))

	# Bar chart region
	var top_y: float = 28.0
	var bot_y: float = h - 18.0
	var mid_y: float = (top_y + bot_y) * 0.5
	var left_x: float = 12.0
	var right_x: float = w - 12.0
	draw_line(Vector2(left_x, mid_y), Vector2(right_x, mid_y), Color(0.55, 0.72, 0.92, 0.45), 1.2)

	if _amounts.is_empty():
		if _font != null:
			draw_string(_font, Vector2(left_x + 8.0, mid_y + 4.0), "暫無收支紀錄", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.7, 0.8, 0.9, 0.8))
		return

	var max_abs: float = 1000.0
	for a: int in _amounts:
		max_abs = maxf(max_abs, float(absi(a)))

	var n: int = _amounts.size()
	var slot_w: float = (right_x - left_x) / float(maxi(1, n))
	var bar_w: float = clampf(slot_w * 0.58, 8.0, 26.0)
	var half_h: float = (bot_y - top_y) * 0.46

	for i: int in range(n):
		var val: int = _amounts[i]
		var cx: float = left_x + (float(i) + 0.5) * slot_w
		var bh: float = maxf(4.0, (float(absi(val)) / max_abs) * half_h)
		if val >= 0:
			draw_rect(Rect2(cx - bar_w * 0.5, mid_y - bh, bar_w, bh), Color(0.24, 0.88, 0.52, 0.92), true)
			draw_rect(Rect2(cx - bar_w * 0.5, mid_y - bh, bar_w, 2.0), Color(0.72, 1.0, 0.82, 1.0), true)
		else:
			draw_rect(Rect2(cx - bar_w * 0.5, mid_y, bar_w, bh), Color(0.95, 0.34, 0.34, 0.92), true)
			draw_rect(Rect2(cx - bar_w * 0.5, mid_y + bh - 2.0, bar_w, 2.0), Color(1.0, 0.72, 0.72, 1.0), true)
		if _font != null and i < _labels.size():
			draw_string(_font, Vector2(cx - 10.0, h - 4.0), _labels[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.76, 0.86, 0.96, 0.88))
