class_name MatchRadarControl
extends Control

## SEGA 創造球會 2002 — 電視轉播級即時 2D 比賽小雷達 (22 人走位＋控球光圈＋實時皮球)

var _snapshot: Dictionary = {}


func _init() -> void:
	custom_minimum_size = Vector2(182, 104)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func update_radar(snap: Dictionary) -> void:
	_snapshot = snap
	queue_redraw()


func _draw() -> void:
	var w: float = size.x
	var h: float = size.y
	if w < 30.0 or h < 20.0:
		return

	# Translucent broadcast pitch plate
	draw_rect(Rect2(0, 0, w, h), Color(0.04, 0.16, 0.10, 0.72), true)
	var pr: Rect2 = Rect2(6.0, 6.0, w - 12.0, h - 12.0)
	for i: int in range(6):
		var sw: float = pr.size.x / 6.0
		var c: Color = Color(0.08, 0.34, 0.17, 0.65) if (i % 2 == 0) else Color(0.06, 0.28, 0.14, 0.65)
		draw_rect(Rect2(pr.position.x + float(i) * sw, pr.position.y, sw, pr.size.y), c, true)

	# White pitch lines
	var lc: Color = Color(0.92, 0.98, 0.95, 0.56)
	draw_rect(pr, lc, false, 1.3)
	var mx: float = pr.position.x + pr.size.x * 0.5
	var my: float = pr.position.y + pr.size.y * 0.5
	draw_line(Vector2(mx, pr.position.y), Vector2(mx, pr.end.y), lc, 1.2)
	draw_arc(Vector2(mx, my), pr.size.y * 0.19, 0.0, TAU, 24, lc, 1.2)
	var bw: float = pr.size.x * 0.14
	var bh: float = pr.size.y * 0.50
	draw_rect(Rect2(pr.position.x, my - bh * 0.5, bw, bh), lc, false, 1.1)
	draw_rect(Rect2(pr.end.x - bw, my - bh * 0.5, bw, bh), lc, false, 1.1)

	# Outer sleek broadcast bevel border
	draw_rect(Rect2(1.0, 1.0, w - 2.0, h - 2.0), Color(0.74, 0.88, 1.0, 0.65), false, 1.6)

	if _snapshot.is_empty():
		return

	var home_c: Color = _snapshot.get("home_col", Color(0.14, 0.50, 0.96, 1.0)) as Color
	var away_c: Color = _snapshot.get("away_col", Color(0.92, 0.22, 0.24, 1.0)) as Color
	var players: Array = _snapshot.get("players", []) as Array

	for pv: Variant in players:
		var pd: Dictionary = pv as Dictionary
		var nx: float = clampf(float(pd.get("nx", 0.0)), -1.0, 1.0)
		var nz: float = clampf(float(pd.get("nz", 0.0)), -1.0, 1.0)
		var px: float = pr.position.x + (nx * 0.5 + 0.5) * pr.size.x
		var py: float = pr.position.y + (nz * 0.5 + 0.5) * pr.size.y
		var col: Color = home_c if int(pd.get("team", 0)) == 0 else away_c
		var is_car: bool = bool(pd.get("carrier", false))
		if is_car:
			draw_circle(Vector2(px, py), 6.2, Color(1.0, 0.88, 0.22, 0.52))
			draw_arc(Vector2(px, py), 6.2, 0.0, TAU, 16, Color(1.0, 0.92, 0.26, 1.0), 1.5)
		draw_circle(Vector2(px, py), 3.6, Color(0.03, 0.05, 0.10, 0.90))
		draw_circle(Vector2(px, py), 2.8, col)

	# Live moving ball dot
	var bx: float = pr.position.x + (clampf(float(_snapshot.get("bx", 0.0)), -1.0, 1.0) * 0.5 + 0.5) * pr.size.x
	var by: float = pr.position.y + (clampf(float(_snapshot.get("bz", 0.0)), -1.0, 1.0) * 0.5 + 0.5) * pr.size.y
	draw_circle(Vector2(bx, by), 4.2, Color(1.0, 0.96, 0.40, 0.45))
	draw_circle(Vector2(bx, by), 2.6, Color.WHITE)
