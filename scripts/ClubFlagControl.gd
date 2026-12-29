extends Control

## SEGA 創造球會特大號 2002 — 全聯賽專屬球會旗幟與隊徽繪製元件 (ClubFlagControl)
## 為 J2 (11隊)、J1 (15隊) 以及玩家自創球會繪製各具特色嘅專屬旗幟花紋與中心隊徽，
## 同時提供 3D 旗幟貼圖生成器 (make_flag_texture) 供 Pre-Match 3D 飄揚雙旗直接套用！

const PLAYER_FLAG_STYLES: Array = [
	{"id": "stripes", "name": "縱條紋", "emblem": "star"},
	{"id": "sash", "name": "斜肩帶", "emblem": "crown"},
	{"id": "halves", "name": "雙色對分", "emblem": "shield"},
	{"id": "chevron", "name": "V字鋒刃", "emblem": "wings"},
	{"id": "cross", "name": "十字榮耀", "emblem": "diamond"},
	{"id": "hoops", "name": "橫間條", "emblem": "sun"},
]

# 26 支 J2 + J1 AI 球會獨一無二嘅配色、花紋與徽章設計
const CLUB_FLAG_SPECS: Dictionary = {
	# --- J2 聯賽 (11 隊) ---
	"j2_sapporo": {"p": "#cc1824", "s": "#12161e", "a": "#f5cc38", "pat": "stripes", "emb": "wings"},
	"j2_sendai": {"p": "#f2b800", "s": "#103a8c", "a": "#ffffff", "pat": "chevron", "emb": "star"},
	"j2_niigata": {"p": "#f06818", "s": "#0f429c", "a": "#ffffff", "pat": "sash", "emb": "wings"},
	"j2_omiya": {"p": "#ef6a14", "s": "#182854", "a": "#f8d448", "pat": "hoops", "emb": "shield"},
	"j2_kawasaki": {"p": "#0098d8", "s": "#141820", "a": "#ffffff", "pat": "stripes", "emb": "diamond"},
	"j2_shonan": {"p": "#16a44a", "s": "#1044a8", "a": "#f6d028", "pat": "sash", "emb": "sun"},
	"j2_kofu": {"p": "#1448b8", "s": "#cc1e30", "a": "#f8d840", "pat": "halves", "emb": "diamond"},
	"j2_fukuoka": {"p": "#0e2a66", "s": "#b8c6dc", "a": "#f2c428", "pat": "chevron", "emb": "crown"},
	"j2_tosu": {"p": "#1c8ee0", "s": "#e44c8e", "a": "#ffffff", "pat": "hoops", "emb": "star"},
	"j2_oita": {"p": "#1252c4", "s": "#f4c820", "a": "#ffffff", "pat": "cross", "emb": "shield"},
	"j2_yokohama_fc": {"p": "#38a8f0", "s": "#f8fafc", "a": "#103478", "pat": "sash", "emb": "wings"},

	# --- J1 聯賽 (15 隊) ---
	"j1_kashima": {"p": "#9e1424", "s": "#162448", "a": "#f5cc38", "pat": "chevron", "emb": "crown"},
	"j1_iwata": {"p": "#3ca8ec", "s": "#ffffff", "a": "#f5c428", "pat": "sash", "emb": "star"},
	"j1_marinos": {"p": "#0a46b8", "s": "#d62028", "a": "#ffffff", "pat": "tricolor", "emb": "shield"},
	"j1_urawa": {"p": "#d81822", "s": "#f8fafc", "a": "#12141a", "pat": "halves", "emb": "diamond"},
	"j1_shimizu": {"p": "#f48810", "s": "#142c5c", "a": "#ffffff", "pat": "sunburst", "emb": "sun"},
	"j1_nagoya": {"p": "#d41e28", "s": "#f0a818", "a": "#14161c", "pat": "sash", "emb": "crown"},
	"j1_gamba": {"p": "#0c42a8", "s": "#10141c", "a": "#f8d438", "pat": "stripes", "emb": "star"},
	"j1_cerezo": {"p": "#e64a84", "s": "#162248", "a": "#ffffff", "pat": "hoops", "emb": "star"},
	"j1_kashiwa": {"p": "#f6c814", "s": "#141820", "a": "#ffffff", "pat": "chevron", "emb": "sun"},
	"j1_tokyo": {"p": "#1044b8", "s": "#d81c28", "a": "#f6d438", "pat": "stripes", "emb": "shield"},
	"j1_hiroshima": {"p": "#5a2898", "s": "#e8eef6", "a": "#f6c828", "pat": "chevron", "emb": "wings"},
	"j1_kobe": {"p": "#8c1028", "s": "#ffffff", "a": "#161820", "pat": "hoops", "emb": "crown"},
	"j1_ichihara": {"p": "#f2cc14", "s": "#168c44", "a": "#cc1e28", "pat": "tricolor", "emb": "shield"},
	"j1_verdy": {"p": "#0e7e40", "s": "#f4c820", "a": "#ffffff", "pat": "sash", "emb": "wings"},
	"j1_kyoto": {"p": "#682496", "s": "#161420", "a": "#f4c830", "pat": "cross", "emb": "diamond"},
}

var _primary: Color = Color("#0055cc")
var _secondary: Color = Color("#f6f8fc")
var _accent: Color = Color("#f6cc2e")
var _pattern: String = "stripes"
var _emblem: String = "star"
var _club_tag: String = ""


func _init() -> void:
	custom_minimum_size = Vector2(44.0, 28.0)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


static func get_spec_for_club(club_id: String, fallback_primary: Color = Color("#0055cc"), player_style: String = "stripes") -> Dictionary:
	if CLUB_FLAG_SPECS.has(club_id):
		var sp: Dictionary = CLUB_FLAG_SPECS[club_id] as Dictionary
		return {
			"primary": Color.html(String(sp["p"])),
			"secondary": Color.html(String(sp["s"])),
			"accent": Color.html(String(sp["a"])),
			"pattern": String(sp["pat"]),
			"emblem": String(sp["emb"]),
		}
	# 玩家球會或未知球會：依主色與所選旗幟款式自動配出高對比副色與金色徽章
	var sec: Color = Color(0.97, 0.98, 1.0, 1.0)
	if fallback_primary.get_luminance() > 0.68:
		sec = Color(0.08, 0.14, 0.28, 1.0)
	var acc: Color = Color(0.98, 0.82, 0.22, 1.0)
	if fallback_primary.r > 0.80 and fallback_primary.g > 0.62 and fallback_primary.b < 0.25:
		acc = Color(0.08, 0.22, 0.56, 1.0)
	var emb: String = "star"
	for st: Variant in PLAYER_FLAG_STYLES:
		var sd: Dictionary = st as Dictionary
		if String(sd["id"]) == player_style:
			emb = String(sd["emblem"])
			break
	return {
		"primary": fallback_primary,
		"secondary": sec,
		"accent": acc,
		"pattern": player_style if player_style != "" else "stripes",
		"emblem": emb,
	}


func set_club(club_id: String, fallback_primary: Color = Color("#0055cc"), player_style: String = "stripes", tag: String = "") -> void:
	var sp: Dictionary = get_spec_for_club(club_id, fallback_primary, player_style)
	_primary = sp["primary"] as Color
	_secondary = sp["secondary"] as Color
	_accent = sp["accent"] as Color
	_pattern = String(sp["pattern"])
	_emblem = String(sp["emblem"])
	_club_tag = tag
	queue_redraw()


func _draw() -> void:
	var w: float = size.x
	var h: float = size.y
	if w < 8.0 or h < 6.0:
		return

	# 1. 底色
	draw_rect(Rect2(0.0, 0.0, w, h), _primary, true)

	# 2. 專屬球會幾何花紋
	if _pattern == "stripes":
		var bw: float = w / 5.0
		draw_rect(Rect2(bw * 1.0, 0.0, bw, h), _secondary, true)
		draw_rect(Rect2(bw * 3.0, 0.0, bw, h), _secondary, true)
	elif _pattern == "hoops":
		var bh: float = h / 5.0
		draw_rect(Rect2(0.0, bh * 1.0, w, bh), _secondary, true)
		draw_rect(Rect2(0.0, bh * 3.0, w, bh), _secondary, true)
	elif _pattern == "halves":
		draw_rect(Rect2(w * 0.5, 0.0, w * 0.5, h), _secondary, true)
		draw_rect(Rect2(w * 0.47, 0.0, w * 0.06, h), _accent, true)
	elif _pattern == "tricolor":
		draw_rect(Rect2(0.0, 0.0, w, h * 0.34), _primary, true)
		draw_rect(Rect2(0.0, h * 0.34, w, h * 0.32), _accent, true)
		draw_rect(Rect2(0.0, h * 0.66, w, h * 0.34), _secondary, true)
	elif _pattern == "cross":
		draw_rect(Rect2(w * 0.36, 0.0, w * 0.18, h), _secondary, true)
		draw_rect(Rect2(0.0, h * 0.38, w, h * 0.24), _secondary, true)
		draw_rect(Rect2(w * 0.41, 0.0, w * 0.08, h), _accent, true)
		draw_rect(Rect2(0.0, h * 0.45, w, h * 0.10), _accent, true)
	elif _pattern == "sash":
		var sash_poly: PackedVector2Array = PackedVector2Array([
			Vector2(0.0, h * 0.72),
			Vector2(w * 0.72, 0.0),
			Vector2(w, 0.0),
			Vector2(w, h * 0.28),
			Vector2(w * 0.28, h),
			Vector2(0.0, h),
		])
		draw_colored_polygon(sash_poly, _secondary)
		draw_line(Vector2(0.0, h * 0.72), Vector2(w * 0.72, 0.0), _accent, maxf(1.5, h * 0.045), true)
		draw_line(Vector2(w * 0.28, h), Vector2(w, h * 0.28), _accent, maxf(1.5, h * 0.045), true)
	elif _pattern == "chevron":
		var ch_poly: PackedVector2Array = PackedVector2Array([
			Vector2(0.0, 0.0),
			Vector2(w * 0.50, h * 0.56),
			Vector2(w, 0.0),
			Vector2(w, h * 0.34),
			Vector2(w * 0.50, h * 0.90),
			Vector2(0.0, h * 0.34),
		])
		draw_colored_polygon(ch_poly, _secondary)
		draw_polyline(PackedVector2Array([Vector2(0.0, h * 0.34), Vector2(w * 0.50, h * 0.90), Vector2(w, h * 0.34)]), _accent, maxf(1.5, h * 0.045), true)
	elif _pattern == "sunburst":
		var c0: Vector2 = Vector2(w * 0.5, h * 0.5)
		for ri in range(8):
			var a0: float = float(ri) * (TAU / 8.0)
			var a1: float = a0 + (TAU / 16.0)
			var rad: float = maxf(w, h)
			draw_colored_polygon(PackedVector2Array([
				c0,
				c0 + Vector2(cos(a0), sin(a0)) * rad,
				c0 + Vector2(cos(a1), sin(a1)) * rad,
			]), _secondary)

	# 3. 旗幟布面立體光影波紋 (重現飄揚絲質感)
	for wi in range(3):
		var sx: float = w * (0.16 + float(wi) * 0.32)
		draw_rect(Rect2(sx, 0.0, w * 0.10, h), Color(1.0, 1.0, 1.0, 0.09), true)
		draw_rect(Rect2(sx + w * 0.12, 0.0, w * 0.08, h), Color(0.0, 0.0, 0.0, 0.10), true)

	# 4. 中心立體盾牌與專屬隊徽
	var cx: float = w * 0.5
	var cy: float = h * 0.5
	var sr: float = minf(w, h) * 0.34
	var shield_pts: PackedVector2Array = PackedVector2Array([
		Vector2(cx - sr * 0.85, cy - sr * 0.85),
		Vector2(cx + sr * 0.85, cy - sr * 0.85),
		Vector2(cx + sr * 0.85, cy + sr * 0.08),
		Vector2(cx, cy + sr * 0.98),
		Vector2(cx - sr * 0.85, cy + sr * 0.08),
	])
	# 陰影 + 深色盾牌底 + 金/亮色外框
	var sh_pts: PackedVector2Array = PackedVector2Array()
	for pt in shield_pts:
		sh_pts.append(pt + Vector2(1.5, 1.8))
	draw_colored_polygon(sh_pts, Color(0.0, 0.0, 0.0, 0.42))
	draw_colored_polygon(shield_pts, _primary.darkened(0.28))
	var outline_pts: PackedVector2Array = shield_pts.duplicate()
	outline_pts.append(shield_pts[0])
	draw_polyline(outline_pts, _accent, maxf(1.5, sr * 0.14), true)

	# 盾牌內專屬徽章圖案
	if _emblem == "star":
		var star_pts: PackedVector2Array = PackedVector2Array()
		for i in range(10):
			var ang: float = -PI * 0.5 + float(i) * (TAU / 10.0)
			var rr: float = sr * (0.56 if i % 2 == 0 else 0.24)
			star_pts.append(Vector2(cx + cos(ang) * rr, cy - sr * 0.04 + sin(ang) * rr))
		draw_colored_polygon(star_pts, _accent)
	elif _emblem == "crown":
		var cr_pts: PackedVector2Array = PackedVector2Array([
			Vector2(cx - sr * 0.52, cy + sr * 0.26),
			Vector2(cx - sr * 0.58, cy - sr * 0.32),
			Vector2(cx - sr * 0.22, cy - sr * 0.04),
			Vector2(cx, cy - sr * 0.46),
			Vector2(cx + sr * 0.22, cy - sr * 0.04),
			Vector2(cx + sr * 0.58, cy - sr * 0.32),
			Vector2(cx + sr * 0.52, cy + sr * 0.26),
		])
		draw_colored_polygon(cr_pts, _accent)
	elif _emblem == "diamond":
		var dm_pts: PackedVector2Array = PackedVector2Array([
			Vector2(cx, cy - sr * 0.56),
			Vector2(cx + sr * 0.48, cy),
			Vector2(cx, cy + sr * 0.56),
			Vector2(cx - sr * 0.48, cy),
		])
		draw_colored_polygon(dm_pts, _accent)
		draw_circle(Vector2(cx, cy), sr * 0.16, _secondary)
	elif _emblem == "sun":
		draw_circle(Vector2(cx, cy - sr * 0.04), sr * 0.34, _accent)
		for i in range(8):
			var ang: float = float(i) * (TAU / 8.0)
			draw_line(
				Vector2(cx + cos(ang) * sr * 0.38, cy - sr * 0.04 + sin(ang) * sr * 0.38),
				Vector2(cx + cos(ang) * sr * 0.58, cy - sr * 0.04 + sin(ang) * sr * 0.58),
				_accent, maxf(1.4, sr * 0.10), true
			)
	elif _emblem == "wings":
		var wl: PackedVector2Array = PackedVector2Array([
			Vector2(cx - sr * 0.06, cy + sr * 0.18),
			Vector2(cx - sr * 0.62, cy - sr * 0.36),
			Vector2(cx - sr * 0.54, cy + sr * 0.06),
			Vector2(cx - sr * 0.14, cy + sr * 0.34),
		])
		var wr: PackedVector2Array = PackedVector2Array([
			Vector2(cx + sr * 0.06, cy + sr * 0.18),
			Vector2(cx + sr * 0.62, cy - sr * 0.36),
			Vector2(cx + sr * 0.54, cy + sr * 0.06),
			Vector2(cx + sr * 0.14, cy + sr * 0.34),
		])
		draw_colored_polygon(wl, _accent)
		draw_colored_polygon(wr, _accent)
		draw_circle(Vector2(cx, cy - sr * 0.08), sr * 0.20, _secondary)
	else:
		# shield emblem: diagonal accent bar + center ball dot
		draw_line(Vector2(cx - sr * 0.46, cy + sr * 0.28), Vector2(cx + sr * 0.46, cy - sr * 0.38), _accent, maxf(2.0, sr * 0.20), true)
		draw_circle(Vector2(cx, cy - sr * 0.04), sr * 0.22, _secondary)

	# 5. 金屬邊框
	draw_rect(Rect2(0.5, 0.5, w - 1.0, h - 1.0), Color(0.95, 0.97, 1.0, 0.85), false, 1.6)


static func make_flag_texture(club_id: String, fallback_primary: Color = Color("#0055cc"), player_style: String = "stripes") -> ImageTexture:
	# 生成 96x64 實時像素旗幟貼圖，直接套用到 3D Pre-Match 雙旗與球場旗幟！
	var sp: Dictionary = get_spec_for_club(club_id, fallback_primary, player_style)
	var c1: Color = sp["primary"] as Color
	var c2: Color = sp["secondary"] as Color
	var ca: Color = sp["accent"] as Color
	var pat: String = String(sp["pattern"])
	var w: int = 96
	var h: int = 64
	var img: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	for y in range(h):
		var fy: float = float(y) / float(h)
		for x in range(w):
			var fx: float = float(x) / float(w)
			var col: Color = c1
			if pat == "stripes":
				var band: int = int(fx * 5.0)
				if band % 2 == 1:
					col = c2
			elif pat == "hoops":
				var band_h: int = int(fy * 5.0)
				if band_h % 2 == 1:
					col = c2
			elif pat == "halves":
				if fx > 0.53:
					col = c2
				elif fx > 0.47:
					col = ca
			elif pat == "tricolor":
				if fy > 0.66:
					col = c2
				elif fy > 0.34:
					col = ca
			elif pat == "cross":
				if (fx > 0.41 and fx < 0.49) or (fy > 0.45 and fy < 0.55):
					col = ca
				elif (fx > 0.36 and fx < 0.54) or (fy > 0.38 and fy < 0.62):
					col = c2
			elif pat == "sash":
				var d: float = absf(fx + fy - 1.0)
				if d < 0.14:
					col = c2
				elif d < 0.18:
					col = ca
			elif pat == "chevron":
				var cy_line: float = absf(fx - 0.5) * 1.1
				var d2: float = fy - (0.58 - cy_line)
				if d2 > 0.0 and d2 < 0.28:
					col = c2
				elif d2 >= 0.28 and d2 < 0.33:
					col = ca
			elif pat == "sunburst":
				var ang: float = atan2(fy - 0.5, fx - 0.5)
				if int(floor((ang + PI) / (TAU / 16.0))) % 2 == 0:
					col = c2
			# Central emblem diamond/shield
			var dx: float = absf(fx - 0.5) * 1.5
			var dy: float = absf(fy - 0.5)
			if dx + dy < 0.22:
				col = ca if (dx + dy < 0.12) else c1.darkened(0.28)
			elif dx + dy < 0.26:
				col = ca
			img.set_pixel(x, y, col)
	return ImageTexture.create_from_image(img)
