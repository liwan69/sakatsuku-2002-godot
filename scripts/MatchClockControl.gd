class_name MatchClockControl
extends Control

## 原版 SEGA 創造球會 2002 標誌性「圓形餅圖比賽時鐘」(1st / 2nd)
## 忠實還原 photo-4.jpg 頂部中央：左上方藍色 1st/2nd 小牌 + 藍黃雙色扇形進度圓盤！

var _minute: int = 0
var _half_code: String = "1st"


func _init() -> void:
	custom_minimum_size = Vector2(64.0, 56.0)


func set_clock(minute: int, half_label: String) -> void:
	_minute = clampi(minute, 0, 95)
	_half_code = "2nd" if (half_label.contains("後") or half_label.contains("2") or _minute > 45) else "1st"
	queue_redraw()


func _draw() -> void:
	var w: float = size.x
	var h: float = size.y
	if w < 24.0 or h < 24.0:
		return

	var center: Vector2 = Vector2(w * 0.56, h * 0.54)
	var radius: float = minf(w * 0.36, h * 0.42)

	# 1. 外圈金屬銀邊 + 深藍底盤
	draw_circle(center, radius + 3.0, Color(0.10, 0.14, 0.22, 0.96))
	draw_circle(center, radius + 1.5, Color(0.76, 0.84, 0.92, 0.95))
	draw_circle(center, radius, Color(0.14, 0.38, 0.84, 1.0))

	# 2. 計算半場進度 (0..45 分鐘對應 0..360 度，順時針金黃扇形)
	var half_min: float = float(_minute) if _half_code == "1st" else float(maxi(0, _minute - 45))
	var frac: float = clampf(half_min / 45.0, 0.0, 1.0)
	if frac > 0.005:
		var segs: int = maxi(4, int(ceil(frac * 32.0)))
		var pts: PackedVector2Array = PackedVector2Array()
		pts.append(center)
		var start_a: float = -PI * 0.5
		var end_a: float = start_a + TAU * frac
		for i: int in range(segs + 1):
			var t: float = float(i) / float(segs)
			var ang: float = lerpf(start_a, end_a, t)
			pts.append(center + Vector2(cos(ang), sin(ang)) * (radius - 1.5))
		draw_colored_polygon(pts, Color(1.0, 0.88, 0.18, 0.96))

	# 3. 中心白色/深藍圓環刻度與 12/3/6/9 點刻線
	draw_circle(center, radius * 0.26, Color(0.08, 0.22, 0.52, 1.0))
	draw_circle(center, radius * 0.14, Color(0.95, 0.98, 1.0, 1.0))
	for q: int in range(4):
		var a: float = -PI * 0.5 + float(q) * (PI * 0.5)
		var p1: Vector2 = center + Vector2(cos(a), sin(a)) * (radius * 0.72)
		var p2: Vector2 = center + Vector2(cos(a), sin(a)) * (radius - 1.0)
		draw_line(p1, p2, Color(1.0, 1.0, 1.0, 0.85), 1.5, true)

	# 4. 左上方標誌性「1st / 2nd」深藍白框小牌
	var badge_rect: Rect2 = Rect2(2.0, 2.0, 32.0, 18.0)
	draw_rect(badge_rect, Color(0.05, 0.22, 0.58, 0.96), true)
	draw_rect(badge_rect, Color(0.84, 0.92, 1.0, 0.95), false, 1.4)

	var font: Font = get_theme_default_font()
	if font != null:
		draw_string(
			font,
			Vector2(6.0, 15.0),
			_half_code,
			HORIZONTAL_ALIGNMENT_LEFT,
			-1,
			12,
			Color(0.96, 0.98, 1.0, 1.0)
		)
