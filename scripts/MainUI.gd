class_name MainUI
extends CanvasLayer

## SEGA 創造球會特大號 2002 加強版 (Sakatsuku 2002 PC) — v3.0 原版畫面 1:1 還原介面
## 完全對齊原版 6 張截圖：
## 1) Office 社長室 (紅黑金屬頂條 + 左側細長藍綠金屬條選單 + 底部 6 大捷徑圖示)
## 2) システム 3D 陣型畫面 (金棕頂條 SYSTEM/TACTICS/DF TYPE/PRESS + 左側類型切換 + 底部教練解說)
## 3) 人事/移籍畫面 (銀白資金頂條 + 左側深藍球員表 + 右側雷達能力卡 + 底部黑框秘書評價)
## 4) 開賽前 3D 球場雙旗 VS 介紹畫面 (J.LEAGUE DIVISION + 飄揚雙旗 + HOME/AWAY + 15:00 KICK OFF)
## 5) 全 3D 電視實況比賽畫面 (頂部綠灰比分欄 + 圓形餅圖時鐘 + 右上金框控球名牌 + 底部雙旁述員綠底字幕 + 巨型銀字 GOAL)

const FONT_PATH: String = "res://assets/fonts/hk_arcade_bold.otf"
const SECRETARY_TEX_PATH: String = "res://assets/textures/secretary.jpg"
const COACH_TEX_PATH: String = "res://assets/textures/coach.jpg"
const COMMENTATORS_TEX_PATH: String = "res://assets/textures/commentators.jpg"

# 原版 Sakatsuku 2002 PC 精準配色表
const COL_OFFICE_CRIMSON: Color = Color(0.56, 0.11, 0.12, 0.96)
const COL_OFFICE_DARK: Color = Color(0.08, 0.10, 0.14, 0.95)
const COL_CHROME_EDGE: Color = Color(0.76, 0.80, 0.86, 0.96)
const COL_DIGITAL_CYAN: Color = Color(0.62, 0.96, 0.88, 1.0)
const COL_MENU_BLUE: Color = Color(0.10, 0.34, 0.72, 0.92)
const COL_MENU_BLUE_HI: Color = Color(0.18, 0.48, 0.88, 0.98)
const COL_MENU_GREEN: Color = Color(0.12, 0.44, 0.24, 0.92)
const COL_MENU_GREEN_HI: Color = Color(0.18, 0.58, 0.32, 0.98)
const COL_DEEP_NAVY: Color = Color(0.05, 0.12, 0.28, 0.90)
const COL_NAVY_ROW: Color = Color(0.07, 0.17, 0.38, 0.88)
const COL_NAVY_ALT: Color = Color(0.04, 0.11, 0.26, 0.88)
const COL_NAVY_SEL: Color = Color(0.16, 0.36, 0.68, 0.96)
const COL_GOLD: Color = Color(0.98, 0.82, 0.24, 1.0)
const COL_BRONZE_BAR: Color = Color(0.24, 0.19, 0.10, 0.94)
const COL_TEAL_TAB: Color = Color(0.09, 0.32, 0.34, 0.94)
const COL_MATCH_GREEN: Color = Color(0.18, 0.42, 0.14, 0.88)
const COL_MATCH_OLIVE: Color = Color(0.10, 0.20, 0.08, 0.82)
const COL_SILVER_TOP: Color = Color(0.84, 0.88, 0.93, 0.96)
const COL_SCORE_ORANGE: Color = Color(1.0, 0.62, 0.12, 1.0)
const COL_INK_DARK: Color = Color(0.06, 0.10, 0.18, 1.0)
const COL_RED_ACCENT: Color = Color(0.84, 0.18, 0.16, 1.0)

const KIT_PRESETS: Array = [
	{"name": "SEGA藍", "hex": "#0055cc"},
	{"name": "浦和紅", "hex": "#cc1e28"},
	{"name": "綠茵翠", "hex": "#0e8a45"},
	{"name": "磐田青", "hex": "#0088cc"},
	{"name": "柏太陽黃", "hex": "#e5a800"},
	{"name": "紫電藤", "hex": "#6a30a8"},
]

const FORMATION_LIST: Array[String] = ["4-4-2", "3-5-2", "4-3-3", "4-5-1"]
const FORMATION_DESCS: Dictionary = {
	"4-4-2": "平衡型四四二陣式。攻守層次分明，兩翼與中路連攜穩定，最適合初創球會穩步搶分。",
	"3-5-2": "中場控制型三五二陣式。雙翼衛積極壓上支援雙箭頭，強大中場壓迫力可壓制對手組織。",
	"4-3-3": "銳利邊鋒進攻陣式。前場三叉戟拉開防線空檔，配合快速直傳極易觸發光プレイ破門！",
	"4-5-1": "五中場鐵壁控球陣式。中後場站位緊密，特別擅長封鎖強隊嘅邊路與中路滲透。",
}
const MENTALITY_LIST: Array[String] = ["balanced", "attack", "defend"]
const MENTALITY_NAMES: Dictionary = {
	"balanced": "靜觀平衡",
	"attack": "全力進攻",
	"defend": "穩守反擊",
}
const MENTALITY_SHORT: Dictionary = {
	"balanced": "靜觀",
	"attack": "攻擊",
	"defend": "守備",
}
const STAT_NAMES: Array[String] = ["進攻", "防守", "體能", "技術", "速度", "戰術"]

var state: GameState
var audio: AudioSFX
var world_3d: ClubWorld3D
var match_view: ClubWorld3D

var _font: Font
var _sec_tex: Texture2D
var _coach_tex: Texture2D
var _comm_tex: Texture2D

# 當前畫面模式: "title", "office", "tactics", "personnel", "hometown", "facilities", "data", "system", "prematch", "match"
var _screen_mode: String = "title"
var _personnel_sub: String = "scout"
var _hometown_sub: String = "training"
var _facilities_sub: String = "build"
var _data_sub: String = "table"

var _selected_swap_idx: int = -1
var _selected_person_idx: int = 0
var _in_match: bool = false
var _prematch_timer: float = 0.0
var _current_fixture: Dictionary = {}
var _last_home_score: int = 0
var _last_away_score: int = 0

# 圖層節點
var _root: Control
var _title_layer: Control
var _office_layer: Control
var _tactics_layer: Control
var _subscreen_layer: Control
var _prematch_layer: Control
var _match_layer: Control
var _modal_layer: Control
var _toast_panel: PanelContainer
var _toast_label: Label
var _toast_timer: float = 0.0

# Title Screen Controls
var _inp_club_name: LineEdit
var _inp_hometown: LineEdit
var _inp_edit_name: LineEdit
var _selected_kit_hex: String = "#0055cc"
var _selected_edit_pos: String = "FW"
var _selected_edit_growth: String = "普通"
var _kit_btns: Array[Button] = []
var _pos_btns: Array[Button] = []
var _growth_btns: Array[Button] = []
var _btn_load_save: Button

# Office Screen Controls (photo-5 & photo-6)
var _lbl_off_date: Label
var _lbl_off_funds: Label
var _lbl_off_club_info: Label
var _btn_off_advance: Button
var _lbl_off_sec_note: Label

# Tactics Screen Controls (photo-2)
var _lbl_tac_system: Label
var _lbl_tac_style: Label
var _lbl_tac_df: Label
var _lbl_tac_press: Label
var _lbl_tac_form_sel: Label
var _lbl_tac_ment_sel: Label
var _lbl_tac_coach_advice: Label
var _tac_roster_body: VBoxContainer

# Subscreen Controls (photo-4 Club Select / Facilities / Data / Training)
var _lbl_sub_title: Label
var _lbl_sub_funds: Label
var _sub_tabs_hb: HBoxContainer
var _sub_left_body: VBoxContainer
var _sub_right_body: VBoxContainer
var _lbl_sub_sec_comment: Label

# Pre-Match Intro Controls (photo-3)
var _lbl_pm_div: Label
var _lbl_pm_stage: Label
var _lbl_pm_round: Label
var _lbl_pm_home_name: Label
var _lbl_pm_away_name: Label
var _pm_home_flag: ColorRect
var _pm_away_flag: ColorRect
var _lbl_pm_details: Label

# Match Broadcast Controls (photo-1 & photo-4)
var _btn_m_tactic: Button
var _m_home_flag: ColorRect
var _m_away_flag: ColorRect
var _lbl_m_home_score: Label
var _lbl_m_away_score: Label
var _m_clock_dial: MatchClockControl
var _carrier_bar: PanelContainer
var _carrier_pos_badge: PanelContainer
var _lbl_carrier_pos: Label
var _lbl_carrier_name: Label
var _lbl_m_comm_speaker: Label
var _lbl_m_comm_text: Label
var _goal_banner: PanelContainer
var _lbl_goal_text: Label
var _lbl_goal_sub: Label
var _goal_timer: float = 0.0
var _hikari_banner: PanelContainer
var _lbl_hikari_title: Label
var _lbl_hikari_sub: Label
var _hikari_timer: float = 0.0
var _m_speed_btns: Dictionary = {}
var _btn_m_subs: Button
var _subs_panel: PanelContainer
var _subs_body: VBoxContainer
var _sub_pick_starter_slot: int = -1

# Negotiation State
var _neg_player: Dictionary = {}
var _neg_is_renewal: bool = false
var _neg_round: int = 1
var _neg_offer_salary: int = 1500
var _neg_years: int = 2


func setup(p_state: GameState, p_audio: AudioSFX, p_world_3d: ClubWorld3D = null) -> void:
	state = p_state
	audio = p_audio
	world_3d = p_world_3d
	match_view = p_world_3d

	_load_assets()
	_build_root_theme()
	_build_all_layers()
	_connect_world_signals()

	# 開局預設展示原版 3D 社長室 (Office)！
	if world_3d != null:
		world_3d.sync_club_visuals(state)
		world_3d.set_camera_mode("office")

	_show_title_screen()


func _process(delta: float) -> void:
	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.0 and _toast_panel != null:
			_toast_panel.visible = false
	if _goal_timer > 0.0:
		_goal_timer -= delta
		if _goal_timer <= 0.0 and _goal_banner != null:
			_goal_banner.visible = false
	if _hikari_timer > 0.0:
		_hikari_timer -= delta
		if _hikari_timer <= 0.0 and _hikari_banner != null:
			_hikari_banner.visible = false
	if _screen_mode == "prematch" and _prematch_timer > 0.0:
		_prematch_timer -= delta
		if _prematch_timer <= 0.0:
			_launch_live_match_from_prematch()


func _load_assets() -> void:
	if ResourceLoader.exists(FONT_PATH):
		_font = load(FONT_PATH) as Font
	if ResourceLoader.exists(SECRETARY_TEX_PATH):
		_sec_tex = load(SECRETARY_TEX_PATH) as Texture2D
	if ResourceLoader.exists(COACH_TEX_PATH):
		_coach_tex = load(COACH_TEX_PATH) as Texture2D
	if ResourceLoader.exists(COMMENTATORS_TEX_PATH):
		_comm_tex = load(COMMENTATORS_TEX_PATH) as Texture2D


func _build_root_theme() -> void:
	_root = Control.new()
	_root.name = "RootControl"
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var th: Theme = Theme.new()
	if _font != null:
		th.default_font = _font
		th.default_font_size = 15
	_root.theme = th
	add_child(_root)
	_apply_safe_area()
	if get_viewport() != null and not get_viewport().size_changed.is_connected(_apply_safe_area):
		get_viewport().size_changed.connect(_apply_safe_area)


func _apply_safe_area() -> void:
	if _root == null:
		return
	var win_sz: Vector2i = DisplayServer.window_get_size()
	if win_sz.x <= 0 or win_sz.y <= 0:
		return
	var safe: Rect2i = DisplayServer.get_display_safe_area()
	if safe.size.x <= 0 or safe.size.y <= 0:
		return
	var vp_sz: Vector2 = get_viewport().get_visible_rect().size
	if vp_sz.x <= 0.0 or vp_sz.y <= 0.0:
		return
	var sx: float = vp_sz.x / float(win_sz.x)
	var sy: float = vp_sz.y / float(win_sz.y)
	_root.offset_left = clampf(float(safe.position.x) * sx, 0.0, 52.0)
	_root.offset_top = clampf(float(safe.position.y) * sy, 0.0, 28.0)
	_root.offset_right = -clampf(float(win_sz.x - (safe.position.x + safe.size.x)) * sx, 0.0, 52.0)
	_root.offset_bottom = -clampf(float(win_sz.y - (safe.position.y + safe.size.y)) * sy, 0.0, 24.0)


func _connect_world_signals() -> void:
	if world_3d == null:
		return
	if not world_3d.score_changed.is_connected(_on_match_score_changed):
		world_3d.score_changed.connect(_on_match_score_changed)
	if not world_3d.clock_changed.is_connected(_on_match_clock_changed):
		world_3d.clock_changed.connect(_on_match_clock_changed)
	if not world_3d.commentary_posted.is_connected(_on_match_commentary):
		world_3d.commentary_posted.connect(_on_match_commentary)
	if not world_3d.hikari_triggered.is_connected(_on_match_hikari):
		world_3d.hikari_triggered.connect(_on_match_hikari)
	if not world_3d.sfx_requested.is_connected(_on_world_sfx):
		world_3d.sfx_requested.connect(_on_world_sfx)
	if not world_3d.match_finished.is_connected(_on_match_finished):
		world_3d.match_finished.connect(_on_match_finished)
	if world_3d.has_signal("carrier_changed") and not world_3d.is_connected("carrier_changed", _on_match_carrier_changed):
		world_3d.connect("carrier_changed", _on_match_carrier_changed)


# ==============================================================================
# 原版 Sakatsuku 2002 金屬 / 深藍 / 紅黑 UI 樣式工具
# ==============================================================================
func _make_box(
	bg: Color,
	border: Color = COL_CHROME_EDGE,
	bw: int = 2,
	radius: int = 2,
	px: int = 8,
	py: int = 5
) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.border_width_left = bw
	sb.border_width_top = bw
	sb.border_width_right = bw
	sb.border_width_bottom = bw
	sb.corner_radius_top_left = radius
	sb.corner_radius_top_right = radius
	sb.corner_radius_bottom_left = radius
	sb.corner_radius_bottom_right = radius
	sb.content_margin_left = px
	sb.content_margin_right = px
	sb.content_margin_top = py
	sb.content_margin_bottom = py
	sb.shadow_color = Color(0.0, 0.0, 0.0, 0.42)
	sb.shadow_size = 2
	sb.shadow_offset = Vector2(1, 2)
	return sb


func _style_strip_button(
	btn: Button,
	bg: Color,
	bg_hi: Color,
	border: Color = COL_CHROME_EDGE,
	txt_col: Color = Color.WHITE,
	font_sz: int = 15,
	radius: int = 2
) -> void:
	var n: StyleBoxFlat = _make_box(bg, border, 1, radius, 10, 5)
	n.border_width_top = 2
	n.border_width_bottom = 2
	var h: StyleBoxFlat = _make_box(bg_hi, COL_GOLD, 2, radius, 10, 5)
	var p: StyleBoxFlat = _make_box(bg.darkened(0.24), COL_GOLD, 2, radius, 10, 5)
	var d: StyleBoxFlat = _make_box(Color(0.20, 0.24, 0.28, 0.72), Color(0.45, 0.48, 0.52, 0.7), 1, radius, 10, 5)
	btn.add_theme_stylebox_override("normal", n)
	btn.add_theme_stylebox_override("hover", h)
	btn.add_theme_stylebox_override("pressed", p)
	btn.add_theme_stylebox_override("focus", h)
	btn.add_theme_stylebox_override("disabled", d)
	btn.add_theme_color_override("font_color", txt_col)
	btn.add_theme_color_override("font_hover_color", COL_GOLD)
	btn.add_theme_color_override("font_pressed_color", Color.WHITE)
	btn.add_theme_color_override("font_disabled_color", Color(0.7, 0.74, 0.78, 0.7))
	btn.add_theme_font_size_override("font_size", font_sz)


func _make_label(
	txt: String,
	sz: int = 14,
	col: Color = Color.WHITE,
	align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT,
	outline_sz: int = 2
) -> Label:
	var l: Label = Label.new()
	l.text = txt
	l.horizontal_alignment = align
	l.add_theme_font_size_override("font_size", sz)
	l.add_theme_color_override("font_color", col)
	if outline_sz > 0:
		l.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.88))
		l.add_theme_constant_override("outline_size", outline_sz)
	return l


func _make_pos_badge(pos: String) -> PanelContainer:
	var p: PanelContainer = PanelContainer.new()
	var c: Color = Color(0.14, 0.58, 0.22, 1.0)
	if pos == "GK":
		c = Color(0.84, 0.62, 0.06, 1.0)
	elif pos == "DF":
		c = Color(0.12, 0.40, 0.82, 1.0)
	elif pos == "FW":
		c = Color(0.82, 0.16, 0.16, 1.0)
	p.add_theme_stylebox_override("panel", _make_box(c, Color.WHITE, 1, 2, 4, 1))
	p.custom_minimum_size = Vector2(34, 21)
	p.add_child(_make_label(pos, 12, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 1))
	return p


func _get_rank_letter(v: int) -> String:
	if v >= 90:
		return "S"
	elif v >= 78:
		return "A"
	elif v >= 65:
		return "B"
	elif v >= 50:
		return "C"
	return "D"


func _get_rank_color(v: int) -> Color:
	if v >= 90:
		return Color(1.0, 0.42, 0.72, 1.0)
	elif v >= 78:
		return COL_GOLD
	elif v >= 65:
		return Color(0.38, 0.94, 0.52, 1.0)
	elif v >= 50:
		return Color(0.45, 0.82, 1.0, 1.0)
	return Color(0.72, 0.78, 0.86, 1.0)


func _get_cond_arrow(cond: int) -> Dictionary:
	if cond >= 85:
		return {"txt": "▲▲ 絕好調", "col": Color(1.0, 0.56, 0.18, 1.0)}
	elif cond >= 65:
		return {"txt": "▲ 好調", "col": Color(0.40, 0.96, 0.48, 1.0)}
	elif cond >= 40:
		return {"txt": "● 普通", "col": Color(0.60, 0.86, 1.0, 1.0)}
	return {"txt": "▼ 不調", "col": Color(0.76, 0.58, 1.0, 1.0)}


func _play_sfx(k: String) -> void:
	if audio != null:
		audio.play(k)


func _show_toast(msg: String) -> void:
	if msg.strip_edges() == "":
		return
	if _toast_label != null and _toast_panel != null:
		_toast_label.text = msg
		_toast_panel.visible = true
		_toast_timer = 3.2


func _clear_container(c: Node) -> void:
	for ch: Node in c.get_children():
		ch.queue_free()


func _hide_all_layers() -> void:
	_title_layer.visible = false
	_office_layer.visible = false
	_tactics_layer.visible = false
	_subscreen_layer.visible = false
	_prematch_layer.visible = false
	_match_layer.visible = false


# ==============================================================================
# 建構全部 UI 圖層
# ==============================================================================
func _build_all_layers() -> void:
	_build_title_layer()
	_build_office_layer()
	_build_tactics_layer()
	_build_subscreen_layer()
	_build_prematch_layer()
	_build_match_layer()
	_build_modal_and_toast()


# ==============================================================================
# 0) 開局球會設立畫面 (背後係實時 3D 社長室 Office)
# ==============================================================================
func _build_title_layer() -> void:
	_title_layer = Control.new()
	_title_layer.name = "TitleLayer"
	_title_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_title_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_title_layer)

	# 頂部紅黑原版風格標題橫條
	var top_strip: PanelContainer = PanelContainer.new()
	top_strip.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_strip.offset_left = 0
	top_strip.offset_top = 0
	top_strip.offset_right = 0
	top_strip.offset_bottom = 52
	top_strip.add_theme_stylebox_override("panel", _make_box(COL_OFFICE_CRIMSON, COL_CHROME_EDGE, 2, 0, 18, 6))
	_title_layer.add_child(top_strip)

	var top_hb: HBoxContainer = HBoxContainer.new()
	top_strip.add_child(top_hb)
	var t1: Label = _make_label("J.LEAGUE 創造球會特大號 2002 加強版  PC EDITION", 22, COL_GOLD, HORIZONTAL_ALIGNMENT_LEFT, 3)
	t1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_hb.add_child(t1)
	top_hb.add_child(_make_label("SEGA FULL-3D", 16, COL_DIGITAL_CYAN))

	# 左下秘書迎賓黑框 (原版 photo-4 風格)
	var sec_box: PanelContainer = PanelContainer.new()
	sec_box.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	sec_box.offset_left = 22
	sec_box.offset_top = -124
	sec_box.offset_right = 680
	sec_box.offset_bottom = -20
	sec_box.add_theme_stylebox_override("panel", _make_box(Color(0.03, 0.04, 0.07, 0.90), Color.WHITE, 2, 2, 10, 8))
	_title_layer.add_child(sec_box)
	var shb: HBoxContainer = HBoxContainer.new()
	shb.add_theme_constant_override("separation", 12)
	sec_box.add_child(shb)
	if _sec_tex != null:
		var tr: TextureRect = TextureRect.new()
		tr.texture = _sec_tex
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tr.custom_minimum_size = Vector2(78, 78)
		shb.add_child(tr)
	var stxt: Label = _make_label(
		"秘書 佐藤美咲：\n「歡迎蒞臨球會社長室！請喺右邊登記球會名稱、球衣配色同王牌球員，即刻展開 2002 年球季！」",
		14, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT, 1
	)
	stxt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stxt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shb.add_child(stxt)

	# 右側原版深藍半透明「新球會登錄表」
	var card: PanelContainer = PanelContainer.new()
	card.set_anchors_preset(Control.PRESET_RIGHT_WIDE)
	card.offset_left = -520
	card.offset_top = 66
	card.offset_right = -20
	card.offset_bottom = -20
	card.add_theme_stylebox_override("panel", _make_box(COL_DEEP_NAVY, COL_CHROME_EDGE, 2, 3, 0, 0))
	_title_layer.add_child(card)

	var card_vb: VBoxContainer = VBoxContainer.new()
	card_vb.add_theme_constant_override("separation", 0)
	card.add_child(card_vb)

	var hdr: PanelContainer = PanelContainer.new()
	hdr.add_theme_stylebox_override("panel", _make_box(COL_SILVER_TOP, COL_CHROME_EDGE, 1, 0, 14, 7))
	hdr.add_child(_make_label("Club Creation — 新球會設立登錄", 17, COL_INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, 0))
	card_vb.add_child(hdr)

	var sc: ScrollContainer = ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card_vb.add_child(sc)
	var pad: MarginContainer = MarginContainer.new()
	pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pad.add_theme_constant_override("margin_left", 14)
	pad.add_theme_constant_override("margin_right", 14)
	pad.add_theme_constant_override("margin_top", 10)
	pad.add_theme_constant_override("margin_bottom", 10)
	sc.add_child(pad)

	var form: VBoxContainer = VBoxContainer.new()
	form.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	form.add_theme_constant_override("separation", 8)
	pad.add_child(form)

	var r1: HBoxContainer = HBoxContainer.new()
	r1.add_theme_constant_override("separation", 10)
	form.add_child(r1)
	var c1: VBoxContainer = VBoxContainer.new()
	c1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c1.add_child(_make_label("球會名稱", 13, COL_GOLD))
	_inp_club_name = LineEdit.new()
	_inp_club_name.text = "九龍FC"
	_inp_club_name.add_theme_stylebox_override("normal", _make_box(COL_OFFICE_DARK, COL_CHROME_EDGE, 1, 2, 8, 5))
	_inp_club_name.add_theme_color_override("font_color", Color.WHITE)
	c1.add_child(_inp_club_name)
	r1.add_child(c1)

	var c2: VBoxContainer = VBoxContainer.new()
	c2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c2.add_child(_make_label("主場根據地 (ホームタウン)", 13, COL_GOLD))
	_inp_hometown = LineEdit.new()
	_inp_hometown.text = "九龍城"
	_inp_hometown.add_theme_stylebox_override("normal", _make_box(COL_OFFICE_DARK, COL_CHROME_EDGE, 1, 2, 8, 5))
	_inp_hometown.add_theme_color_override("font_color", Color.WHITE)
	c2.add_child(_inp_hometown)
	r1.add_child(c2)

	form.add_child(_make_label("主場隊服主色", 13, COL_GOLD))
	var kit_row: HBoxContainer = HBoxContainer.new()
	kit_row.add_theme_constant_override("separation", 5)
	form.add_child(kit_row)
	_kit_btns.clear()
	for kp: Variant in KIT_PRESETS:
		var kd: Dictionary = kp as Dictionary
		var hx: String = String(kd["hex"])
		var b: Button = Button.new()
		b.text = String(kd["name"])
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var col: Color = Color.html(hx)
		_style_strip_button(b, col, col.lightened(0.2), COL_CHROME_EDGE, Color.WHITE, 12)
		b.pressed.connect(func() -> void:
			_play_sfx("click")
			_selected_kit_hex = hx
			state.kit_color = Color.html(hx)
			if world_3d != null:
				world_3d.sync_club_visuals(state)
			_refresh_title_styles()
		)
		kit_row.add_child(b)
		_kit_btns.append(b)

	form.add_child(_make_label("自創王牌球員 (EDIT PLAYER)", 13, COL_GOLD))
	_inp_edit_name = LineEdit.new()
	_inp_edit_name.text = "陳浩南"
	_inp_edit_name.add_theme_stylebox_override("normal", _make_box(COL_OFFICE_DARK, COL_CHROME_EDGE, 1, 2, 8, 5))
	_inp_edit_name.add_theme_color_override("font_color", Color.WHITE)
	form.add_child(_inp_edit_name)

	var pos_row: HBoxContainer = HBoxContainer.new()
	pos_row.add_theme_constant_override("separation", 5)
	form.add_child(pos_row)
	_pos_btns.clear()
	for pk: String in ["FW", "MF", "DF", "GK"]:
		var pb: Button = Button.new()
		pb.text = pk
		pb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pb.pressed.connect(func() -> void:
			_play_sfx("click")
			_selected_edit_pos = pk
			_refresh_title_styles()
		)
		pos_row.add_child(pb)
		_pos_btns.append(pb)

	var gr_row: HBoxContainer = HBoxContainer.new()
	gr_row.add_theme_constant_override("separation", 5)
	form.add_child(gr_row)
	_growth_btns.clear()
	for gk: String in ["早熟", "普通", "晚成", "超晚成"]:
		var gb: Button = Button.new()
		gb.text = gk
		gb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		gb.pressed.connect(func() -> void:
			_play_sfx("click")
			_selected_edit_growth = gk
			_refresh_title_styles()
		)
		gr_row.add_child(gb)
		_growth_btns.append(gb)

	var btn_start: Button = Button.new()
	btn_start.text = "★ 決定！進入球會社長室 (Office)"
	btn_start.custom_minimum_size = Vector2(0, 46)
	_style_strip_button(btn_start, COL_OFFICE_CRIMSON, COL_RED_ACCENT, COL_GOLD, COL_GOLD, 16)
	btn_start.pressed.connect(_on_start_new_club)
	form.add_child(btn_start)

	_btn_load_save = Button.new()
	_btn_load_save.text = "讀取既有存檔 (LOAD)"
	_btn_load_save.custom_minimum_size = Vector2(0, 38)
	_style_strip_button(_btn_load_save, COL_MENU_BLUE, COL_MENU_BLUE_HI, COL_CHROME_EDGE, Color.WHITE, 14)
	_btn_load_save.pressed.connect(_on_load_saved_game)
	form.add_child(_btn_load_save)

	_refresh_title_styles()


func _refresh_title_styles() -> void:
	for i: int in range(_kit_btns.size()):
		var kd: Dictionary = KIT_PRESETS[i] as Dictionary
		var hx: String = String(kd["hex"])
		var c: Color = Color.html(hx)
		_style_strip_button(_kit_btns[i], c, c.lightened(0.2), COL_GOLD if hx == _selected_kit_hex else COL_CHROME_EDGE, Color.WHITE, 12)
	var plist: Array[String] = ["FW", "MF", "DF", "GK"]
	for i: int in range(_pos_btns.size()):
		var act: bool = plist[i] == _selected_edit_pos
		_style_strip_button(_pos_btns[i], COL_OFFICE_CRIMSON if act else COL_MENU_BLUE, COL_MENU_BLUE_HI, COL_GOLD if act else COL_CHROME_EDGE, Color.WHITE, 13)
	var glist: Array[String] = ["早熟", "普通", "晚成", "超晚成"]
	for i: int in range(_growth_btns.size()):
		var act: bool = glist[i] == _selected_edit_growth
		_style_strip_button(_growth_btns[i], COL_OFFICE_CRIMSON if act else COL_MENU_GREEN, COL_MENU_GREEN_HI, COL_GOLD if act else COL_CHROME_EDGE, Color.WHITE, 13)


func _show_title_screen() -> void:
	_screen_mode = "title"
	_hide_all_layers()
	_title_layer.visible = true
	_btn_load_save.visible = FileAccess.file_exists(GameState.SAVE_PATH)
	if world_3d != null:
		world_3d.set_camera_mode("office")


func _on_start_new_club() -> void:
	_play_sfx("hikari")
	state.init_new_game(
		_inp_club_name.text,
		_inp_hometown.text,
		_selected_kit_hex,
		_inp_edit_name.text,
		_selected_edit_pos,
		_selected_edit_growth
	)
	_enter_office_screen()
	_show_toast("球會「%s」成立！歡迎來到社長室 (Office)！" % state.club_name)


func _on_load_saved_game() -> void:
	if state.load_from_disk():
		_play_sfx("coin")
		_enter_office_screen()
		_show_toast("已讀取存檔：%s (%s)" % [state.club_name, state.get_date_text()])
	else:
		_play_sfx("fail")
		_show_toast("讀取存檔失敗。")


# ==============================================================================
# 1) 原版 Office 社長室畫面 (1:1 還原 photo-5.png & photo-6.jpg！)
# ==============================================================================
func _build_office_layer() -> void:
	_office_layer = Control.new()
	_office_layer.name = "OfficeLayer"
	_office_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_office_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_office_layer.visible = false
	_root.add_child(_office_layer)

	# 頂部經典紅黑金屬弧線條 (Office  |  1年目 1月1週前半  |  3億5000万円)
	var top_bar: PanelContainer = PanelContainer.new()
	top_bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_bar.offset_left = 0
	top_bar.offset_top = 0
	top_bar.offset_right = 0
	top_bar.offset_bottom = 52
	var top_sb: StyleBoxFlat = _make_box(COL_OFFICE_CRIMSON, COL_CHROME_EDGE, 2, 0, 12, 4)
	top_sb.border_width_top = 0
	top_sb.border_width_left = 0
	top_sb.border_width_right = 0
	top_sb.border_width_bottom = 3
	top_bar.add_theme_stylebox_override("panel", top_sb)
	_office_layer.add_child(top_bar)

	var top_hb: HBoxContainer = HBoxContainer.new()
	top_hb.add_theme_constant_override("separation", 14)
	top_bar.add_child(top_hb)

	# 左上角經典「Office」藍底金字牌
	var off_badge: PanelContainer = PanelContainer.new()
	off_badge.add_theme_stylebox_override("panel", _make_box(Color(0.08, 0.22, 0.56, 0.96), COL_GOLD, 2, 3, 14, 2))
	off_badge.add_child(_make_label("Office", 24, COL_GOLD, HORIZONTAL_ALIGNMENT_CENTER, 3))
	top_hb.add_child(off_badge)

	# 日期顯示 (1年目 1月1週前半)
	_lbl_off_date = _make_label("1年目  1月前半", 20, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT, 3)
	top_hb.add_child(_lbl_off_date)

	_lbl_off_club_info = _make_label("九龍FC  [J2 第1位・戰力55]", 14, Color(0.96, 0.92, 0.78, 1.0), HORIZONTAL_ALIGNMENT_LEFT, 2)
	_lbl_off_club_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_hb.add_child(_lbl_off_club_info)

	# 右上角經典「黑底紅邊銀青數字」資金顯示板 (712億9811万円 風格！)
	var fund_plate: PanelContainer = PanelContainer.new()
	var fp_sb: StyleBoxFlat = _make_box(Color(0.04, 0.06, 0.08, 0.96), COL_CHROME_EDGE, 2, 3, 16, 3)
	fp_sb.border_color = COL_RED_ACCENT
	fund_plate.add_theme_stylebox_override("panel", fp_sb)
	_lbl_off_funds = _make_label("3億5000万円", 22, COL_DIGITAL_CYAN, HORIZONTAL_ALIGNMENT_RIGHT, 2)
	fund_plate.add_child(_lbl_off_funds)
	top_hb.add_child(fund_plate)

	# 左側經典垂直薄金屬條選單 (完全還原 photo-6.jpg：上兩條藍、下四條綠！)
	var left_rail: PanelContainer = PanelContainer.new()
	left_rail.set_anchors_preset(Control.PRESET_TOP_LEFT)
	left_rail.offset_left = 10
	left_rail.offset_top = 74
	left_rail.offset_right = 216
	left_rail.offset_bottom = 446
	left_rail.add_theme_stylebox_override("panel", _make_box(Color(0.04, 0.08, 0.14, 0.42), Color(0.65, 0.72, 0.80, 0.45), 1, 2, 6, 10))
	_office_layer.add_child(left_rail)

	var left_vb: VBoxContainer = VBoxContainer.new()
	left_vb.add_theme_constant_override("separation", 10)
	left_rail.add_child(left_vb)

	# 1) 日程進行 (藍色金屬細條)
	_btn_off_advance = Button.new()
	_btn_off_advance.text = "日程進行"
	_btn_off_advance.custom_minimum_size = Vector2(190, 40)
	_style_strip_button(_btn_off_advance, COL_MENU_BLUE, COL_MENU_BLUE_HI, COL_CHROME_EDGE, Color.WHITE, 17)
	_btn_off_advance.pressed.connect(_on_office_advance_clicked)
	left_vb.add_child(_btn_off_advance)

	# 2) ホームタウン (藍色金屬細條 — 切換至 3D 練習場/球會全景)
	var btn_ht: Button = Button.new()
	btn_ht.text = "ホームタウン (練習)"
	btn_ht.custom_minimum_size = Vector2(190, 40)
	_style_strip_button(btn_ht, COL_MENU_BLUE, COL_MENU_BLUE_HI, COL_CHROME_EDGE, Color.WHITE, 16)
	btn_ht.pressed.connect(func() -> void:
		_play_sfx("click")
		_open_hometown_screen()
	)
	left_vb.add_child(btn_ht)

	var gap: Control = Control.new()
	gap.custom_minimum_size = Vector2(0, 8)
	left_vb.add_child(gap)

	# 3) 人事 (綠色金屬細條 — 陣型システム / 球探移籍 / 選手)
	var btn_hr: Button = Button.new()
	btn_hr.text = "人事 (陣型・移籍)"
	btn_hr.custom_minimum_size = Vector2(190, 38)
	_style_strip_button(btn_hr, COL_MENU_GREEN, COL_MENU_GREEN_HI, COL_CHROME_EDGE, Color.WHITE, 16)
	btn_hr.pressed.connect(func() -> void:
		_play_sfx("click")
		_open_tactics_screen()
	)
	left_vb.add_child(btn_hr)

	# 4) 施設 (綠色金屬細條 — 3D 球場與設施擴建)
	var btn_fac: Button = Button.new()
	btn_fac.text = "施設 (球場・經營)"
	btn_fac.custom_minimum_size = Vector2(190, 38)
	_style_strip_button(btn_fac, COL_MENU_GREEN, COL_MENU_GREEN_HI, COL_CHROME_EDGE, Color.WHITE, 16)
	btn_fac.pressed.connect(func() -> void:
		_play_sfx("click")
		_open_facilities_screen()
	)
	left_vb.add_child(btn_fac)

	# 5) データ室 (綠色金屬細條 — 聯賽順位・賽程・獎盃)
	var btn_data: Button = Button.new()
	btn_data.text = "データ室 (聯賽數據)"
	btn_data.custom_minimum_size = Vector2(190, 38)
	_style_strip_button(btn_data, COL_MENU_GREEN, COL_MENU_GREEN_HI, COL_CHROME_EDGE, Color.WHITE, 16)
	btn_data.pressed.connect(func() -> void:
		_play_sfx("click")
		_open_data_screen()
	)
	left_vb.add_child(btn_data)

	# 6) 設定 (綠色金屬細條 — 存檔 / 音效 / 3D 視角)
	var btn_cfg: Button = Button.new()
	btn_cfg.text = "設定 (儲存・視角)"
	btn_cfg.custom_minimum_size = Vector2(190, 38)
	_style_strip_button(btn_cfg, COL_MENU_GREEN, COL_MENU_GREEN_HI, COL_CHROME_EDGE, Color.WHITE, 16)
	btn_cfg.pressed.connect(func() -> void:
		_play_sfx("click")
		_open_settings_modal()
	)
	left_vb.add_child(btn_cfg)

	# 右上細長秘書備忘錄 (唔阻擋正中 3D 社長室！)
	var sec_tip: PanelContainer = PanelContainer.new()
	sec_tip.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	sec_tip.offset_left = -350
	sec_tip.offset_top = 64
	sec_tip.offset_right = -14
	sec_tip.offset_bottom = 140
	sec_tip.add_theme_stylebox_override("panel", _make_box(Color(0.04, 0.06, 0.12, 0.78), COL_CHROME_EDGE, 1, 3, 10, 6))
	_office_layer.add_child(sec_tip)
	var st_hb: HBoxContainer = HBoxContainer.new()
	st_hb.add_theme_constant_override("separation", 8)
	sec_tip.add_child(st_hb)
	if _sec_tex != null:
		var tr_s: TextureRect = TextureRect.new()
		tr_s.texture = _sec_tex
		tr_s.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr_s.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tr_s.custom_minimum_size = Vector2(52, 52)
		st_hb.add_child(tr_s)
	_lbl_off_sec_note = _make_label("秘書：球會運作順利，請指示行程。", 12, Color(0.95, 0.96, 1.0, 1.0), HORIZONTAL_ALIGNMENT_LEFT, 1)
	_lbl_off_sec_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lbl_off_sec_note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	st_hb.add_child(_lbl_off_sec_note)

	# 底部原版 6 大捷徑圖示列 (Youth / TV World / Honorary / Capacity / CD / Fame — 還原 photo-6.jpg 下緣！)
	var dock_box: PanelContainer = PanelContainer.new()
	dock_box.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	dock_box.offset_left = 230
	dock_box.offset_top = -68
	dock_box.offset_right = -24
	dock_box.offset_bottom = -10
	dock_box.add_theme_stylebox_override("panel", _make_box(Color(0.03, 0.06, 0.12, 0.74), COL_CHROME_EDGE, 1, 4, 8, 5))
	_office_layer.add_child(dock_box)

	var dock_hb: HBoxContainer = HBoxContainer.new()
	dock_hb.add_theme_constant_override("separation", 8)
	dock_box.add_child(dock_hb)

	var shortcuts: Array = [
		{"en": "Youth", "cn": "練習・留學", "cb": func() -> void: _open_hometown_screen()},
		{"en": "TV World", "cn": "球隊陣型", "cb": func() -> void: _open_tactics_screen()},
		{"en": "Honorary", "cn": "球探・移籍", "cb": func() -> void: _open_personnel_screen("scout")},
		{"en": "Capacity", "cn": "球場設施", "cb": func() -> void: _open_facilities_screen()},
		{"en": "CD", "cn": "儲存紀錄", "cb": func() -> void: _on_save_clicked()},
		{"en": "Fame", "cn": "聯賽・榮譽", "cb": func() -> void: _open_data_screen()},
	]
	for sc_d: Variant in shortcuts:
		var sd: Dictionary = sc_d as Dictionary
		var b: Button = Button.new()
		b.text = "%s\n%s" % [String(sd["en"]), String(sd["cn"])]
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_style_strip_button(b, Color(0.08, 0.16, 0.34, 0.90), COL_MENU_BLUE_HI, COL_GOLD, Color.WHITE, 12, 3)
		var fn: Callable = sd["cb"] as Callable
		b.pressed.connect(func() -> void:
			_play_sfx("click")
			fn.call()
		)
		dock_hb.add_child(b)


func _enter_office_screen() -> void:
	_screen_mode = "office"
	_in_match = false
	_hide_all_layers()
	_office_layer.visible = true
	if world_3d != null:
		world_3d.sync_club_visuals(state)
		world_3d.set_camera_mode("office")
	_refresh_office_screen()


func _refresh_office_screen() -> void:
	if state == null:
		return
	var half_s: String = "1週前半" if state.half == 0 else "3週後半"
	_lbl_off_date.text = "%d年目  %d月%s" % [state.year, state.month, half_s]
	_lbl_off_funds.text = GameState.format_yen(state.funds)
	_lbl_off_club_info.text = "%s  [%s 第%d位・戰力%d・支持者%d]" % [
		state.club_name, state.division, state.get_player_rank(), state.get_team_power(), state.fans
	]

	var cur_fix: Dictionary = state.get_current_fixture()
	if not cur_fix.is_empty():
		_btn_off_advance.text = "★ 試合進行 vs %s" % String(cur_fix.get("opp_name", "對手"))
		_style_strip_button(_btn_off_advance, COL_OFFICE_CRIMSON, COL_RED_ACCENT, COL_GOLD, COL_GOLD, 15)
	else:
		_btn_off_advance.text = "日程進行"
		_style_strip_button(_btn_off_advance, COL_MENU_BLUE, COL_MENU_BLUE_HI, COL_CHROME_EDGE, Color.WHITE, 17)

	var note: String = state.secretary_msg if state.secretary_msg.strip_edges() != "" else "今日球會運作順利，請透過左側選單指示行程。"
	if not cur_fix.is_empty():
		var ha: String = "主場" if bool(cur_fix.get("is_home", true)) else "客場"
		note = "今期係【%s】比賽日！對陣 %s (%s)，按「★ 試合進行」即入球場！" % [
			String(cur_fix.get("comp", "聯賽")), String(cur_fix.get("opp_name", "對手")), ha
		]
	_lbl_off_sec_note.text = note


# ==============================================================================
# 2) 原版 3D 陣型戰術畫面 — システム (1:1 還原 photo-2.png！)
# ==============================================================================
func _build_tactics_layer() -> void:
	_tactics_layer = Control.new()
	_tactics_layer.name = "TacticsLayer"
	_tactics_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_tactics_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tactics_layer.visible = false
	_root.add_child(_tactics_layer)

	# 頂部原版黑金棕金屬條: ZONE | SYSTEM | TACTICS | DF TYPE | PRESS (photo-2.png!)
	var top_bar: PanelContainer = PanelContainer.new()
	top_bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_bar.offset_left = 0
	top_bar.offset_top = 0
	top_bar.offset_right = 0
	top_bar.offset_bottom = 52
	top_bar.add_theme_stylebox_override("panel", _make_box(COL_BRONZE_BAR, COL_GOLD, 2, 0, 12, 4))
	_tactics_layer.add_child(top_bar)

	var top_hb: HBoxContainer = HBoxContainer.new()
	top_hb.add_theme_constant_override("separation", 14)
	top_bar.add_child(top_hb)

	var zone_p: PanelContainer = PanelContainer.new()
	zone_p.add_theme_stylebox_override("panel", _make_box(COL_MENU_BLUE, COL_GOLD, 1, 2, 10, 2))
	zone_p.add_child(_make_label("ZONE", 16, COL_GOLD, HORIZONTAL_ALIGNMENT_CENTER, 2))
	top_hb.add_child(zone_p)

	_lbl_tac_system = _make_label("SYSTEM  4-4-2", 16, Color.WHITE)
	_lbl_tac_style = _make_label("TACTICS  靜觀平衡", 16, Color.WHITE)
	_lbl_tac_df = _make_label("DF TYPE  ライン", 15, COL_GOLD)
	_lbl_tac_press = _make_label("PRESS  標準", 15, Color(0.88, 0.94, 1.0, 1.0))
	top_hb.add_child(_lbl_tac_system)
	top_hb.add_child(_lbl_tac_style)
	top_hb.add_child(_lbl_tac_df)
	top_hb.add_child(_lbl_tac_press)

	var sp: Control = Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_hb.add_child(sp)

	var btn_go_scout: Button = Button.new()
	btn_go_scout.text = "移籍・球探"
	_style_strip_button(btn_go_scout, COL_MENU_GREEN, COL_MENU_GREEN_HI, COL_CHROME_EDGE, Color.WHITE, 13)
	btn_go_scout.pressed.connect(func() -> void:
		_play_sfx("click")
		_open_personnel_screen("scout")
	)
	top_hb.add_child(btn_go_scout)

	var btn_back: Button = Button.new()
	btn_back.text = "返回 Office"
	_style_strip_button(btn_back, COL_OFFICE_CRIMSON, COL_RED_ACCENT, COL_GOLD, Color.WHITE, 13)
	btn_back.pressed.connect(func() -> void:
		_play_sfx("click")
		_enter_office_screen()
	)
	top_hb.add_child(btn_back)

	# 左上青綠色「システム」副標籤 (photo-2.png!)
	var sys_tab: PanelContainer = PanelContainer.new()
	sys_tab.set_anchors_preset(Control.PRESET_TOP_LEFT)
	sys_tab.offset_left = 12
	sys_tab.offset_top = 56
	sys_tab.offset_right = 190
	sys_tab.offset_bottom = 88
	sys_tab.add_theme_stylebox_override("panel", _make_box(COL_TEAL_TAB, COL_CHROME_EDGE, 1, 2, 10, 3))
	sys_tab.add_child(_make_label("システム (陣型・戰術)", 14, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER))
	_tactics_layer.add_child(sys_tab)

	# 左側浮動灰藍金屬切換列 (◀ 陣型 ▶ / ◀ 戰術 ▶ — photo-2.png 嘅 FWタイプ/MFタイプ 風格！)
	var left_ctrl: PanelContainer = PanelContainer.new()
	left_ctrl.set_anchors_preset(Control.PRESET_TOP_LEFT)
	left_ctrl.offset_left = 12
	left_ctrl.offset_top = 104
	left_ctrl.offset_right = 270
	left_ctrl.offset_bottom = 266
	left_ctrl.add_theme_stylebox_override("panel", _make_box(Color(0.10, 0.14, 0.22, 0.84), COL_CHROME_EDGE, 2, 2, 8, 8))
	_tactics_layer.add_child(left_ctrl)

	var lc_vb: VBoxContainer = VBoxContainer.new()
	lc_vb.add_theme_constant_override("separation", 8)
	left_ctrl.add_child(lc_vb)

	# 陣型左右切換 (紅箭頭 ◀ ▶)
	var f_hb: HBoxContainer = HBoxContainer.new()
	f_hb.add_theme_constant_override("separation", 4)
	lc_vb.add_child(f_hb)
	var btn_fl: Button = Button.new()
	btn_fl.text = "◀"
	_style_strip_button(btn_fl, COL_OFFICE_CRIMSON, COL_RED_ACCENT, COL_CHROME_EDGE, Color.WHITE, 14)
	btn_fl.pressed.connect(func() -> void: _cycle_formation(-1))
	f_hb.add_child(btn_fl)
	_lbl_tac_form_sel = _make_label("陣型  4-4-2", 14, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	_lbl_tac_form_sel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	f_hb.add_child(_lbl_tac_form_sel)
	var btn_fr: Button = Button.new()
	btn_fr.text = "▶"
	_style_strip_button(btn_fr, COL_OFFICE_CRIMSON, COL_RED_ACCENT, COL_CHROME_EDGE, Color.WHITE, 14)
	btn_fr.pressed.connect(func() -> void: _cycle_formation(1))
	f_hb.add_child(btn_fr)

	# 戰術左右切換
	var m_hb: HBoxContainer = HBoxContainer.new()
	m_hb.add_theme_constant_override("separation", 4)
	lc_vb.add_child(m_hb)
	var btn_ml: Button = Button.new()
	btn_ml.text = "◀"
	_style_strip_button(btn_ml, COL_OFFICE_CRIMSON, COL_RED_ACCENT, COL_CHROME_EDGE, Color.WHITE, 14)
	btn_ml.pressed.connect(func() -> void: _cycle_mentality(-1))
	m_hb.add_child(btn_ml)
	_lbl_tac_ment_sel = _make_label("戰術  靜觀平衡", 14, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	_lbl_tac_ment_sel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	m_hb.add_child(_lbl_tac_ment_sel)
	var btn_mr: Button = Button.new()
	btn_mr.text = "▶"
	_style_strip_button(btn_mr, COL_OFFICE_CRIMSON, COL_RED_ACCENT, COL_CHROME_EDGE, Color.WHITE, 14)
	btn_mr.pressed.connect(func() -> void: _cycle_mentality(1))
	m_hb.add_child(btn_mr)

	var btn_auto: Button = Button.new()
	btn_auto.text = "自動最強 11 人配置"
	_style_strip_button(btn_auto, COL_MENU_GREEN, COL_MENU_GREEN_HI, COL_GOLD, Color.WHITE, 13)
	btn_auto.pressed.connect(func() -> void:
		_play_sfx("coin")
		state.auto_pick_best_xi()
		_selected_swap_idx = -1
		if world_3d != null:
			world_3d.sync_club_visuals(state)
		_refresh_tactics_screen()
		_show_toast("已自動配置最強正選陣容！")
	)
	lc_vb.add_child(btn_auto)

	# 右側精巧透明深藍球員互換名單 (中間完全留空睇 3D 球場＋藍色 ZONE 區＋3D 小人垂直能力棒！)
	var r_panel: PanelContainer = PanelContainer.new()
	r_panel.set_anchors_preset(Control.PRESET_RIGHT_WIDE)
	r_panel.offset_left = -356
	r_panel.offset_top = 60
	r_panel.offset_right = -10
	r_panel.offset_bottom = -114
	r_panel.add_theme_stylebox_override("panel", _make_box(Color(0.04, 0.10, 0.24, 0.80), COL_CHROME_EDGE, 1, 2, 6, 6))
	_tactics_layer.add_child(r_panel)

	var r_sc: ScrollContainer = ScrollContainer.new()
	r_sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	r_sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	r_panel.add_child(r_sc)
	_tac_roster_body = VBoxContainer.new()
	_tac_roster_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tac_roster_body.add_theme_constant_override("separation", 4)
	r_sc.add_child(_tac_roster_body)

	# 底部原版教練頭像 + 半透明藍灰戰術解說框 (完全還原 photo-2.png 底部！)
	var coach_bar: PanelContainer = PanelContainer.new()
	coach_bar.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	coach_bar.offset_left = 12
	coach_bar.offset_top = -102
	coach_bar.offset_right = -12
	coach_bar.offset_bottom = -8
	coach_bar.add_theme_stylebox_override("panel", _make_box(Color(0.14, 0.22, 0.34, 0.86), Color(0.55, 0.70, 0.86, 0.85), 2, 2, 12, 8))
	_tactics_layer.add_child(coach_bar)

	var c_hb: HBoxContainer = HBoxContainer.new()
	c_hb.add_theme_constant_override("separation", 14)
	coach_bar.add_child(c_hb)

	if _coach_tex != null:
		var ctr: TextureRect = TextureRect.new()
		ctr.texture = _coach_tex
		ctr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ctr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		ctr.custom_minimum_size = Vector2(78, 78)
		c_hb.add_child(ctr)

	_lbl_tac_coach_advice = _make_label(FORMATION_DESCS["4-4-2"], 16, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT, 2)
	_lbl_tac_coach_advice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lbl_tac_coach_advice.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c_hb.add_child(_lbl_tac_coach_advice)


func _open_tactics_screen() -> void:
	_screen_mode = "tactics"
	_selected_swap_idx = -1
	_hide_all_layers()
	_tactics_layer.visible = true
	if world_3d != null:
		world_3d.sync_club_visuals(state)
		world_3d.set_camera_mode("formation")
		world_3d.set_formation_highlight(-1)
	_refresh_tactics_screen()


func _cycle_formation(dir: int) -> void:
	_play_sfx("click")
	var idx: int = FORMATION_LIST.find(state.formation)
	if idx == -1:
		idx = 0
	idx = (idx + dir + FORMATION_LIST.size()) % FORMATION_LIST.size()
	state.formation = FORMATION_LIST[idx]
	if world_3d != null:
		world_3d.sync_club_visuals(state)
	_refresh_tactics_screen()


func _cycle_mentality(dir: int) -> void:
	_play_sfx("click")
	var idx: int = MENTALITY_LIST.find(state.mentality)
	if idx == -1:
		idx = 0
	idx = (idx + dir + MENTALITY_LIST.size()) % MENTALITY_LIST.size()
	state.mentality = MENTALITY_LIST[idx]
	_refresh_tactics_screen()


func _refresh_tactics_screen() -> void:
	var m_name: String = String(MENTALITY_NAMES.get(state.mentality, "靜觀平衡"))
	_lbl_tac_system.text = "SYSTEM  %s" % state.formation
	_lbl_tac_style.text = "TACTICS  %s" % m_name
	_lbl_tac_df.text = "戰力 %d" % state.get_team_power()
	_lbl_tac_press.text = "連攜 %.1f" % state.get_avg_starter_chem()
	_lbl_tac_form_sel.text = "陣型  %s" % state.formation
	_lbl_tac_ment_sel.text = "戰術  %s" % m_name
	_lbl_tac_coach_advice.text = "%s\n（點選右側兩名球員互換位置，中間 3D 球場即顯示站位與垂直能力條）" % String(FORMATION_DESCS.get(state.formation, ""))

	_clear_container(_tac_roster_body)
	for i: int in range(state.squad.size()):
		if i == 0:
			_tac_roster_body.add_child(_make_label("【先發 11 人】", 12, COL_GOLD))
		elif i == 11:
			_tac_roster_body.add_child(_make_label("【後備席】", 12, COL_DIGITAL_CYAN))

		var p: Dictionary = state.squad[i]
		var is_sel: bool = (i == _selected_swap_idx)
		var row: PanelContainer = PanelContainer.new()
		row.add_theme_stylebox_override("panel", _make_box(COL_NAVY_SEL if is_sel else (COL_NAVY_ROW if i % 2 == 0 else COL_NAVY_ALT), COL_GOLD if is_sel else Color(0.28, 0.42, 0.64, 0.7), 1, 2, 5, 3))
		_tac_roster_body.add_child(row)

		var hb: HBoxContainer = HBoxContainer.new()
		hb.add_theme_constant_override("separation", 5)
		row.add_child(hb)

		hb.add_child(_make_pos_badge(String(p["pos"])))
		var ovr: int = GameState.calc_overall(p)
		var nl: Label = _make_label("%s (%d)" % [String(p["name"]), ovr], 13, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT, 1)
		nl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hb.add_child(nl)

		var b_sw: Button = Button.new()
		b_sw.text = "取消" if is_sel else ("換" if _selected_swap_idx != -1 else "選")
		_style_strip_button(b_sw, COL_OFFICE_CRIMSON if is_sel else COL_MENU_BLUE, COL_MENU_BLUE_HI, COL_CHROME_EDGE, Color.WHITE, 12)
		var ci: int = i
		b_sw.pressed.connect(func() -> void:
			_play_sfx("click")
			if _selected_swap_idx == -1:
				_selected_swap_idx = ci
				if world_3d != null:
					world_3d.set_formation_highlight(ci if ci < 11 else -1)
			elif _selected_swap_idx == ci:
				_selected_swap_idx = -1
				if world_3d != null:
					world_3d.set_formation_highlight(-1)
			else:
				state.swap_squad(_selected_swap_idx, ci)
				_selected_swap_idx = -1
				if world_3d != null:
					world_3d.set_formation_highlight(-1)
					world_3d.sync_club_visuals(state)
				_show_toast("陣型換位完成！")
			_refresh_tactics_screen()
		)
		hb.add_child(b_sw)

		var b_info: Button = Button.new()
		b_info.text = "詳"
		_style_strip_button(b_info, COL_TEAL_TAB, COL_MENU_GREEN_HI, COL_CHROME_EDGE, Color.WHITE, 12)
		var cp: Dictionary = p
		b_info.pressed.connect(func() -> void:
			_play_sfx("click")
			_open_player_detail_modal(cp)
		)
		hb.add_child(b_info)


# ==============================================================================
# 3) 原版副畫面共用框架 — 球探移籍 / 練習留學 / 球場設施 / 聯賽數據
#    (1:1 還原 photo-4.jpg 中左：銀白頂部資金欄 + 左側深藍表 + 右側資訊卡 + 底部黑框秘書評論！)
# ==============================================================================
func _build_subscreen_layer() -> void:
	_subscreen_layer = Control.new()
	_subscreen_layer.name = "SubscreenLayer"
	_subscreen_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_subscreen_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_subscreen_layer.visible = false
	_root.add_child(_subscreen_layer)

	# 頂部原版銀白金屬資金條 (photo-4.jpg 中左 Club Select 18億4100万円 風格！)
	var top_bar: PanelContainer = PanelContainer.new()
	top_bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_bar.offset_left = 0
	top_bar.offset_top = 0
	top_bar.offset_right = 0
	top_bar.offset_bottom = 48
	top_bar.add_theme_stylebox_override("panel", _make_box(COL_SILVER_TOP, COL_CHROME_EDGE, 2, 0, 14, 4))
	_subscreen_layer.add_child(top_bar)

	var thb: HBoxContainer = HBoxContainer.new()
	thb.add_theme_constant_override("separation", 12)
	top_bar.add_child(thb)

	_lbl_sub_title = _make_label("Club Select — 移籍・球探", 20, COL_INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, 0)
	thb.add_child(_lbl_sub_title)

	_sub_tabs_hb = HBoxContainer.new()
	_sub_tabs_hb.add_theme_constant_override("separation", 6)
	_sub_tabs_hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	thb.add_child(_sub_tabs_hb)

	_lbl_sub_funds = _make_label("3億5000万円", 22, COL_INK_DARK, HORIZONTAL_ALIGNMENT_RIGHT, 0)
	thb.add_child(_lbl_sub_funds)

	var btn_ret: Button = Button.new()
	btn_ret.text = "返回 Office"
	_style_strip_button(btn_ret, COL_OFFICE_CRIMSON, COL_RED_ACCENT, COL_GOLD, Color.WHITE, 13)
	btn_ret.pressed.connect(func() -> void:
		_play_sfx("click")
		_enter_office_screen()
	)
	thb.add_child(btn_ret)

	# 主體左右兩欄 (保持適度透明，讓背景 3D 練習場 / 3D 球場清晰可見！)
	var left_panel: PanelContainer = PanelContainer.new()
	left_panel.set_anchors_preset(Control.PRESET_LEFT_WIDE)
	left_panel.offset_left = 14
	left_panel.offset_top = 58
	left_panel.offset_right = 560
	left_panel.offset_bottom = -114
	left_panel.add_theme_stylebox_override("panel", _make_box(Color(0.04, 0.11, 0.28, 0.84), COL_CHROME_EDGE, 2, 2, 8, 8))
	_subscreen_layer.add_child(left_panel)

	var l_sc: ScrollContainer = ScrollContainer.new()
	l_sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	l_sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	left_panel.add_child(l_sc)
	_sub_left_body = VBoxContainer.new()
	_sub_left_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_sub_left_body.add_theme_constant_override("separation", 5)
	l_sc.add_child(_sub_left_body)

	var right_panel: PanelContainer = PanelContainer.new()
	right_panel.set_anchors_preset(Control.PRESET_RIGHT_WIDE)
	right_panel.offset_left = -450
	right_panel.offset_top = 58
	right_panel.offset_right = -14
	right_panel.offset_bottom = -114
	right_panel.add_theme_stylebox_override("panel", _make_box(Color(0.04, 0.11, 0.28, 0.80), COL_CHROME_EDGE, 2, 2, 10, 8))
	_subscreen_layer.add_child(right_panel)

	var r_sc: ScrollContainer = ScrollContainer.new()
	r_sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	r_sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right_panel.add_child(r_sc)
	_sub_right_body = VBoxContainer.new()
	_sub_right_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_sub_right_body.add_theme_constant_override("separation", 8)
	r_sc.add_child(_sub_right_body)

	# 底部原版黑底白框秘書評論條 (1:1 還原 photo-4.jpg 中左底部！)
	var sec_bar: PanelContainer = PanelContainer.new()
	sec_bar.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	sec_bar.offset_left = 14
	sec_bar.offset_top = -102
	sec_bar.offset_right = -14
	sec_bar.offset_bottom = -8
	sec_bar.add_theme_stylebox_override("panel", _make_box(Color(0.02, 0.03, 0.06, 0.92), Color.WHITE, 2, 2, 10, 6))
	_subscreen_layer.add_child(sec_bar)

	var shb: HBoxContainer = HBoxContainer.new()
	shb.add_theme_constant_override("separation", 12)
	sec_bar.add_child(shb)
	if _sec_tex != null:
		var tr: TextureRect = TextureRect.new()
		tr.texture = _sec_tex
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tr.custom_minimum_size = Vector2(78, 78)
		shb.add_child(tr)

	_lbl_sub_sec_comment = _make_label("秘書 佐藤美咲：請從左側清單選擇目標查看詳情。", 15, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT, 1)
	_lbl_sub_sec_comment.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lbl_sub_sec_comment.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shb.add_child(_lbl_sub_sec_comment)


func _set_sub_tabs(defs: Array, cur: String, on_pick: Callable) -> void:
	_clear_container(_sub_tabs_hb)
	for d: Variant in defs:
		var dd: Dictionary = d as Dictionary
		var sid: String = String(dd["id"])
		var b: Button = Button.new()
		b.text = String(dd["label"])
		var act: bool = sid == cur
		_style_strip_button(b, COL_OFFICE_CRIMSON if act else COL_MENU_BLUE, COL_MENU_BLUE_HI, COL_GOLD if act else COL_CHROME_EDGE, Color.WHITE, 13)
		b.pressed.connect(func() -> void:
			_play_sfx("click")
			on_pick.call(sid)
		)
		_sub_tabs_hb.add_child(b)


# --- 人事 / 球探移籍 (photo-4.jpg 中左) ---
func _open_personnel_screen(sub: String = "scout") -> void:
	_screen_mode = "personnel"
	_personnel_sub = sub
	_selected_person_idx = 0
	_hide_all_layers()
	_subscreen_layer.visible = true
	if world_3d != null:
		world_3d.sync_club_visuals(state)
		world_3d.set_camera_mode("hub")
	_refresh_personnel_screen()


func _refresh_personnel_screen() -> void:
	_lbl_sub_title.text = "人事・移籍 (SCOUT & SQUAD)"
	_lbl_sub_funds.text = GameState.format_yen(state.funds)
	_set_sub_tabs([
		{"id": "scout", "label": "移籍球探名單"},
		{"id": "squad", "label": "所屬球員 (%d)" % state.squad.size()},
		{"id": "tactics", "label": "前往 3D 陣型"},
	], _personnel_sub, func(sid: String) -> void:
		if sid == "tactics":
			_open_tactics_screen()
			return
		_personnel_sub = sid
		_selected_person_idx = 0
		_refresh_personnel_screen()
	)
	_clear_container(_sub_left_body)
	_clear_container(_sub_right_body)

	var pool: Array[Dictionary] = state.scout_list if _personnel_sub == "scout" else state.squad
	if _personnel_sub == "scout":
		var cur_sc: Dictionary = GameState.SCOUTS_DEF[clampi(state.scout_level - 1, 0, 2)] as Dictionary
		var sc_hb: HBoxContainer = HBoxContainer.new()
		sc_hb.add_theme_constant_override("separation", 6)
		_sub_left_body.add_child(sc_hb)
		var b_ref: Button = Button.new()
		b_ref.text = "球探搜索 (%s)" % GameState.format_yen(int(cur_sc["refresh_cost"]))
		b_ref.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_style_strip_button(b_ref, COL_MENU_BLUE, COL_MENU_BLUE_HI, COL_GOLD, Color.WHITE, 13)
		b_ref.pressed.connect(func() -> void:
			var r: Dictionary = state.refresh_scout_list(true)
			_play_sfx("coin" if bool(r.get("ok", false)) else "fail")
			_show_toast(String(r.get("msg", "")))
			_selected_person_idx = 0
			_refresh_personnel_screen()
		)
		sc_hb.add_child(b_ref)
		if state.scout_level < 3:
			var nxt: Dictionary = GameState.SCOUTS_DEF[state.scout_level] as Dictionary
			var b_up: Button = Button.new()
			b_up.text = "聘請 %s (%s)" % [String(nxt["name"]), GameState.format_yen(int(nxt["hire_cost"]))]
			_style_strip_button(b_up, COL_MENU_GREEN, COL_MENU_GREEN_HI, COL_CHROME_EDGE, Color.WHITE, 12)
			var nlv: int = state.scout_level + 1
			b_up.pressed.connect(func() -> void:
				var r: Dictionary = state.hire_scout(nlv)
				_play_sfx("hikari" if bool(r.get("ok", false)) else "fail")
				_show_toast(String(r.get("msg", "")))
				_refresh_personnel_screen()
			)
			sc_hb.add_child(b_up)

	if pool.is_empty():
		_sub_left_body.add_child(_make_label("名單為空，請按上方「球探搜索」。", 14, COL_GOLD))
		return

	_selected_person_idx = clampi(_selected_person_idx, 0, pool.size() - 1)
	for i: int in range(pool.size()):
		var p: Dictionary = pool[i]
		var is_sel: bool = (i == _selected_person_idx)
		var row: PanelContainer = PanelContainer.new()
		row.add_theme_stylebox_override("panel", _make_box(COL_NAVY_SEL if is_sel else (COL_NAVY_ROW if i % 2 == 0 else COL_NAVY_ALT), COL_GOLD if is_sel else Color(0.24, 0.36, 0.56, 0.8), 1, 2, 6, 4))
		_sub_left_body.add_child(row)
		var hb: HBoxContainer = HBoxContainer.new()
		hb.add_theme_constant_override("separation", 6)
		row.add_child(hb)
		hb.add_child(_make_pos_badge(String(p["pos"])))
		var ovr: int = GameState.calc_overall(p)
		var nl: Label = _make_label("%s  (%d歲)" % [String(p["name"]), int(p["age"])], 14, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT, 1)
		nl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hb.add_child(nl)
		hb.add_child(_make_label("總%d" % ovr, 13, _get_rank_color(ovr)))
		var b_pick: Button = Button.new()
		b_pick.text = "查看"
		_style_strip_button(b_pick, COL_OFFICE_CRIMSON if is_sel else COL_MENU_BLUE, COL_MENU_BLUE_HI, COL_CHROME_EDGE, Color.WHITE, 12)
		var ci: int = i
		b_pick.pressed.connect(func() -> void:
			_play_sfx("click")
			_selected_person_idx = ci
			_refresh_personnel_screen()
		)
		hb.add_child(b_pick)

	# 右側詳細球員卡 + 六角能力雷達圖 (photo-4.jpg 中左右側風格！)
	var sp: Dictionary = pool[_selected_person_idx]
	var ovr_s: int = GameState.calc_overall(sp)
	var cmt: Dictionary = GameState.get_sega_comment(ovr_s)
	_lbl_sub_sec_comment.text = "秘書 佐藤美咲：\n「%s (%s・%d歲) — %s」" % [String(sp["name"]), String(sp["pos"]), int(sp["age"]), String(cmt["text"])]

	var top_card: HBoxContainer = HBoxContainer.new()
	top_card.add_theme_constant_override("separation", 10)
	_sub_right_body.add_child(top_card)
	top_card.add_child(_make_pos_badge(String(sp["pos"])))
	top_card.add_child(_make_label("%s  (%s・%d歲・%s)" % [String(sp["name"]), String(sp["nat"]), int(sp["age"]), String(sp["growth"])], 17, COL_GOLD))

	var radar: RadarChartControl = RadarChartControl.new()
	radar.custom_minimum_size = Vector2(210, 185)
	radar.set_stats(sp.get("stats", [50, 50, 50, 50, 50, 50]) as Array)
	_sub_right_body.add_child(radar)

	var fee_line: String = "轉會費 %s  |  希望年薪 %s" % [
		GameState.format_yen(int(sp.get("transfer_fee", 0))),
		GameState.format_yen(int(sp.get("salary", 1000))),
	] if _personnel_sub == "scout" else "年薪 %s  |  餘約 %d年  |  %d球 %d助" % [
		GameState.format_yen(int(sp.get("salary", 1000))),
		int(sp.get("contract_years", 1)),
		int(sp.get("goals", 0)),
		int(sp.get("assists", 0)),
	]
	_sub_right_body.add_child(_make_label(fee_line, 13, COL_DIGITAL_CYAN))

	# 6 維能力條
	var st: Array = sp.get("stats", [50, 50, 50, 50, 50, 50]) as Array
	for k: int in range(6):
		var v: int = int(st[k])
		var bh: HBoxContainer = HBoxContainer.new()
		bh.add_theme_constant_override("separation", 6)
		_sub_right_body.add_child(bh)
		bh.add_child(_make_label("%s %s" % [STAT_NAMES[k], _get_rank_letter(v)], 12, _get_rank_color(v)))
		var pb: ProgressBar = ProgressBar.new()
		pb.min_value = 0
		pb.max_value = 100
		pb.value = v
		pb.show_percentage = false
		pb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pb.custom_minimum_size = Vector2(0, 12)
		pb.add_theme_stylebox_override("background", _make_box(COL_OFFICE_DARK, COL_CHROME_EDGE, 1, 2, 0, 0))
		pb.add_theme_stylebox_override("fill", _make_box(COL_GOLD if v >= 90 else COL_MENU_GREEN_HI, Color.WHITE, 1, 2, 0, 0))
		bh.add_child(pb)
		bh.add_child(_make_label("%2d" % v, 12, Color.WHITE))

	var btn_act: Button = Button.new()
	btn_act.text = "★ 開始移籍交涉 (一次付清)" if _personnel_sub == "scout" else "★ 合約續約交涉"
	btn_act.custom_minimum_size = Vector2(0, 42)
	_style_strip_button(btn_act, COL_OFFICE_CRIMSON, COL_RED_ACCENT, COL_GOLD, COL_GOLD, 15)
	var cap_sp: Dictionary = sp
	var is_ren: bool = (_personnel_sub != "scout")
	btn_act.pressed.connect(func() -> void:
		_play_sfx("click")
		_open_negotiation_modal(cap_sp, is_ren)
	)
	_sub_right_body.add_child(btn_act)


# --- ホームタウン / 練習場・留學・集訓營 ---
func _open_hometown_screen() -> void:
	_screen_mode = "hometown"
	_hide_all_layers()
	_subscreen_layer.visible = true
	if world_3d != null:
		world_3d.sync_club_visuals(state)
		world_3d.set_camera_mode("training")
	_refresh_hometown_screen()


func _refresh_hometown_screen() -> void:
	_lbl_sub_title.text = "ホームタウン — 3D 練習場・留學・集訓"
	_lbl_sub_funds.text = GameState.format_yen(state.funds)
	_set_sub_tabs([
		{"id": "training", "label": "日常練習菜單"},
		{"id": "study", "label": "海外留學"},
		{"id": "camp", "label": "1月/7月集訓營"},
	], _hometown_sub, func(sid: String) -> void:
		_hometown_sub = sid
		_refresh_hometown_screen()
	)
	_clear_container(_sub_left_body)
	_clear_container(_sub_right_body)

	if _hometown_sub == "training":
		_lbl_sub_sec_comment.text = "秘書 佐藤美咲：「背後正係我哋 3D 練習場！揀選練習菜單，半月推進時就會反映喺球員成長度！」"
		for m: Variant in [
			{"id": "balanced", "name": "均衡綜合練習", "desc": "攻守體技均衡提升，疲勞累積適中"},
			{"id": "attack", "name": "進攻射門特訓", "desc": "重點強化進攻、技術與速度"},
			{"id": "defense", "name": "組織防守特訓", "desc": "重點強化防守與戰術意識"},
			{"id": "physical", "name": "魔鬼體能衝刺", "desc": "大幅增強體能與速度，疲勞較高"},
			{"id": "rest", "name": "完全休養調整", "desc": "快速消除全隊疲勞並提升狀態"},
		]:
			var md: Dictionary = m as Dictionary
			var mid: String = String(md["id"])
			var act: bool = state.training_menu == mid
			var b: Button = Button.new()
			b.text = "%s%s\n%s" % [String(md["name"]), "  [執行中]" if act else "", String(md["desc"])]
			b.custom_minimum_size = Vector2(0, 56)
			_style_strip_button(b, COL_OFFICE_CRIMSON if act else COL_NAVY_ROW, COL_MENU_BLUE_HI, COL_GOLD if act else COL_CHROME_EDGE, Color.WHITE, 14)
			b.pressed.connect(func() -> void:
				_play_sfx("click")
				state.training_menu = mid
				_show_toast("訓練菜單已設為：%s" % String(md["name"]))
				_refresh_hometown_screen()
			)
			_sub_left_body.add_child(b)
		_sub_right_body.add_child(_make_label("【目前練習場設備與隊伍狀態】", 15, COL_GOLD))
		_sub_right_body.add_child(_make_label("主場根據地：%s\n草皮等級：Lv.%d\n重訓室等級：Lv.%d\n醫療室等級：Lv.%d\n團隊戰力：%d  |  平均連攜：%.1f" % [
			state.hometown,
			int(state.facilities.get("turf", 0)),
			int(state.facilities.get("gym", 0)),
			int(state.facilities.get("medical", 0)),
			state.get_team_power(),
			state.get_avg_starter_chem(),
		], 14, Color.WHITE))
	elif _hometown_sub == "study":
		_lbl_sub_sec_comment.text = "秘書 佐藤美咲：「派遣 28 歲以下年輕球員到海外名門留學半年，歸隊時能力上限會大幅突破！」"
		for d: Variant in GameState.STUDY_DESTS:
			var dd: Dictionary = d as Dictionary
			var b: Button = Button.new()
			b.text = "%s (%s) — %s" % [String(dd["name"]), GameState.format_yen(int(dd["cost"])), String(dd["desc"])]
			b.custom_minimum_size = Vector2(0, 52)
			_style_strip_button(b, COL_NAVY_ROW, COL_MENU_BLUE_HI, COL_CHROME_EDGE, Color.WHITE, 13)
			var did: String = String(dd["id"])
			var dname: String = String(dd["name"])
			b.pressed.connect(func() -> void:
				_play_sfx("click")
				_open_study_picker_modal(did, dname)
			)
			_sub_left_body.add_child(b)
		_sub_right_body.add_child(_make_label("【留學中球員】", 15, COL_GOLD))
		var any_st: bool = false
		for p: Dictionary in state.squad:
			if int(p.get("study_left", 0)) > 0:
				any_st = true
				_sub_right_body.add_child(_make_label("★ %s → %s (餘 %d 半月)" % [String(p["name"]), String(p["study_dest"]), int(p["study_left"])], 14, COL_DIGITAL_CYAN))
		if not any_st:
			_sub_right_body.add_child(_make_label("目前沒有球員在海外留學。", 13, Color(0.8, 0.86, 0.94, 1.0)))
	else:
		var can_c: bool = (state.month == 1 or state.month == 7) and state.camp_done_month != state.month
		_lbl_sub_sec_comment.text = "秘書 佐藤美咲：「集訓營只喺每年 1 月同 7 月開放！目前第 %d 月%s。」" % [state.month, "正值開放期！" if can_c else "暫未開放"]
		for c: Variant in GameState.CAMPS_DEF:
			var cd: Dictionary = c as Dictionary
			var b: Button = Button.new()
			b.text = "%s (%s)\n%s" % [String(cd["name"]), GameState.format_yen(int(cd["cost"])), String(cd["desc"])]
			b.disabled = not can_c
			b.custom_minimum_size = Vector2(0, 58)
			_style_strip_button(b, COL_MENU_GREEN, COL_MENU_GREEN_HI, COL_GOLD, Color.WHITE, 13)
			var cid: String = String(cd["id"])
			b.pressed.connect(func() -> void:
				var r: Dictionary = state.run_camp(cid)
				_play_sfx("hikari" if bool(r.get("ok", false)) else "fail")
				_show_toast(String(r.get("msg", "")))
				_refresh_hometown_screen()
			)
			_sub_left_body.add_child(b)
		_sub_right_body.add_child(_make_label("【集訓營須知】\n・每年 1 月及 7 月可舉辦一次\n・全隊 6 維能力與連攜即時飆升", 14, Color.WHITE))


# --- 施設 / 3D 球場擴建與贊助 ---
func _open_facilities_screen() -> void:
	_screen_mode = "facilities"
	_hide_all_layers()
	_subscreen_layer.visible = true
	if world_3d != null:
		world_3d.sync_club_visuals(state)
		world_3d.set_camera_mode("stadium")
	_refresh_facilities_screen()


func _refresh_facilities_screen() -> void:
	_lbl_sub_title.text = "施設・経営 (3D 球場與設施擴建)"
	_lbl_sub_funds.text = GameState.format_yen(state.funds)
	_set_sub_tabs([
		{"id": "build", "label": "3D 設施擴建"},
		{"id": "sponsor", "label": "贊助與票價"},
		{"id": "ledger", "label": "財務收支"},
	], _facilities_sub, func(sid: String) -> void:
		_facilities_sub = sid
		_refresh_facilities_screen()
	)
	_clear_container(_sub_left_body)
	_clear_container(_sub_right_body)

	if _facilities_sub == "build":
		_lbl_sub_sec_comment.text = "秘書 佐藤美咲：「擴建主場球場、草皮或球會大樓後，背後 3D 球場會即刻升級外觀！」"
		for f: Variant in GameState.FACILITIES_DEF:
			var fd: Dictionary = f as Dictionary
			var fkey: String = String(fd["key"])
			var lv: int = int(state.facilities.get(fkey, 0))
			var lvls: Array = fd["levels"] as Array
			var costs: Array = fd["costs"] as Array
			var max_lv: int = lvls.size() - 1
			var row: PanelContainer = PanelContainer.new()
			row.add_theme_stylebox_override("panel", _make_box(COL_NAVY_ROW, COL_CHROME_EDGE, 1, 2, 8, 6))
			_sub_left_body.add_child(row)
			var hb: HBoxContainer = HBoxContainer.new()
			hb.add_theme_constant_override("separation", 8)
			row.add_child(hb)
			var vb: VBoxContainer = VBoxContainer.new()
			vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			vb.add_child(_make_label("%s Lv.%d/%d — %s" % [String(fd["name"]), lv, max_lv, String(lvls[lv])], 14, COL_GOLD))
			vb.add_child(_make_label(String(fd["desc"]), 12, Color(0.86, 0.92, 1.0, 1.0)))
			hb.add_child(vb)
			var b: Button = Button.new()
			if lv >= max_lv:
				b.text = "最高級"
				b.disabled = true
			else:
				b.text = "擴建\n%s" % GameState.format_yen(int(costs[lv + 1]))
			_style_strip_button(b, COL_OFFICE_CRIMSON, COL_RED_ACCENT, COL_GOLD, Color.WHITE, 12)
			b.pressed.connect(func() -> void:
				var r: Dictionary = state.upgrade_facility(fkey)
				if bool(r.get("ok", false)):
					_play_sfx("hikari")
					if world_3d != null:
						world_3d.sync_club_visuals(state)
				else:
					_play_sfx("fail")
				_show_toast(String(r.get("msg", "")))
				_refresh_facilities_screen()
			)
			hb.add_child(b)
		_sub_right_body.add_child(_make_label("【主場球場現況】", 15, COL_GOLD))
		_sub_right_body.add_child(_make_label("容納人數：%d 人\n門票定價：%d 円\n本地支持者：%d 人\n現任贊助商：%s" % [
			state.get_stadium_capacity(), state.ticket_price, state.fans, String(state.sponsor.get("name", ""))
		], 14, Color.WHITE))
	elif _facilities_sub == "sponsor":
		_lbl_sub_sec_comment.text = "秘書 佐藤美咲：「升上 J1 聯賽即可與頂級跨國贊助商簽約，年度資金大幅飆升！」"
		for s: Variant in GameState.SPONSORS_DEF:
			var sd: Dictionary = s as Dictionary
			var sid: String = String(sd["id"])
			var cur: bool = String(state.sponsor.get("id", "")) == sid
			var lkd: bool = String(sd["min_div"]) == "J1" and state.division != "J1"
			var b: Button = Button.new()
			b.text = "%s [%s] 年費%s / 勝獎%s %s" % [
				String(sd["name"]), String(sd["min_div"]),
				GameState.format_yen(int(sd["annual"])), GameState.format_yen(int(sd["win_bonus"])),
				"(簽約中)" if cur else ""
			]
			b.disabled = cur or lkd
			b.custom_minimum_size = Vector2(0, 44)
			_style_strip_button(b, COL_MENU_GREEN if cur else COL_NAVY_ROW, COL_MENU_BLUE_HI, COL_GOLD if cur else COL_CHROME_EDGE, Color.WHITE, 13)
			b.pressed.connect(func() -> void:
				var r: Dictionary = state.switch_sponsor(sid)
				_play_sfx("coin" if bool(r.get("ok", false)) else "fail")
				_show_toast(String(r.get("msg", "")))
				_refresh_facilities_screen()
			)
			_sub_left_body.add_child(b)
		_sub_right_body.add_child(_make_label("【調整主場門票價格】", 15, COL_GOLD))
		for pr: int in [1500, 2200, 3000, 3800]:
			var bp: Button = Button.new()
			bp.text = "門票 %d 円%s" % [pr, " (目前)" if state.ticket_price == pr else ""]
			_style_strip_button(bp, COL_OFFICE_CRIMSON if state.ticket_price == pr else COL_MENU_BLUE, COL_MENU_BLUE_HI, COL_CHROME_EDGE, Color.WHITE, 14)
			var cpr: int = pr
			bp.pressed.connect(func() -> void:
				_play_sfx("click")
				state.ticket_price = cpr
				_refresh_facilities_screen()
			)
			_sub_right_body.add_child(bp)
	else:
		_lbl_sub_sec_comment.text = "秘書 佐藤美咲：「為您整理球會最新 20 筆財務收支紀錄。」"
		var start_i: int = maxi(0, state.ledger.size() - 20)
		for i: int in range(state.ledger.size() - 1, start_i - 1, -1):
			var it: Dictionary = state.ledger[i]
			var amt: int = int(it.get("amount", 0))
			_sub_left_body.add_child(_make_label("%s  %s  %s" % [
				String(it.get("date", "")), String(it.get("desc", "")),
				("%+" if amt > 0 else "") + GameState.format_yen(amt)
			], 13, Color(0.45, 0.96, 0.56, 1.0) if amt >= 0 else Color(1.0, 0.52, 0.52, 1.0)))
		_sub_right_body.add_child(_make_label("目前球會資金：\n%s" % GameState.format_yen(state.funds), 18, COL_DIGITAL_CYAN))


# --- データ室 / 聯賽積分榜・賽程・獎盃 ---
func _open_data_screen() -> void:
	_screen_mode = "data"
	_hide_all_layers()
	_subscreen_layer.visible = true
	if world_3d != null:
		world_3d.set_camera_mode("hub")
	_refresh_data_screen()


func _refresh_data_screen() -> void:
	_lbl_sub_title.text = "データ室 — %s 聯賽數據與賽程" % state.division
	_lbl_sub_funds.text = GameState.format_yen(state.funds)
	_set_sub_tabs([
		{"id": "table", "label": "聯賽順位表"},
		{"id": "schedule", "label": "球季賽程"},
		{"id": "fame", "label": "射手與榮譽"},
	], _data_sub, func(sid: String) -> void:
		_data_sub = sid
		_refresh_data_screen()
	)
	_clear_container(_sub_left_body)
	_clear_container(_sub_right_body)

	if _data_sub == "table":
		_lbl_sub_sec_comment.text = "秘書 佐藤美咲：「目前我哋排 %s 第 %d 位！J2 前兩名可直接升班 J1！」" % [state.division, state.get_player_rank()]
		var tbl: Array[Dictionary] = state.get_sorted_table()
		for i: int in range(tbl.size()):
			var r: Dictionary = tbl[i]
			var me: bool = String(r["id"]) == "player"
			var row: PanelContainer = PanelContainer.new()
			row.add_theme_stylebox_override("panel", _make_box(COL_NAVY_SEL if me else (COL_NAVY_ROW if i % 2 == 0 else COL_NAVY_ALT), COL_GOLD if me else Color(0.24, 0.36, 0.56, 0.7), 1, 2, 8, 4))
			_sub_left_body.add_child(row)
			var gd: int = int(r["gf"]) - int(r["ga"])
			row.add_child(_make_label("%02d. %-10s  %2d賽 %2d勝 %2d和 %2d負  得失%+3d  %3d分" % [
				i + 1, String(r["name"]), int(r["p"]), int(r["w"]), int(r["d"]), int(r["l"]), gd, int(r["pts"])
			], 13, COL_GOLD if me else Color.WHITE))
		_sub_right_body.add_child(_make_label("【球會戰績摘要】\n球會：%s\n聯賽：%s 第 %d 位\n球季：第 %d 年 %d 月\n總戰力：%d\n獎盃數：%d 座" % [
			state.club_name, state.division, state.get_player_rank(), state.year, state.month, state.get_team_power(), state.trophies.size()
		], 15, Color.WHITE))
	elif _data_sub == "schedule":
		_lbl_sub_sec_comment.text = "秘書 佐藤美咲：「呢度係本球季完整賽程表，標示 ★ 代表今期開賽。」"
		for f: Dictionary in state.fixtures:
			var dt: String = "%d月%s" % [int(f["month"]), "前半" if int(f["half"]) == 0 else "後半"]
			var played: bool = bool(f.get("played", false))
			var txt: String = "%s [%s] vs %s  %s" % [
				dt, String(f["comp"]), String(f["opp_name"]),
				("%d - %d" % [int(f.get("my_goals", 0)), int(f.get("opp_goals", 0))]) if played else "(未賽)"
			]
			_sub_left_body.add_child(_make_label(txt, 13, COL_DIGITAL_CYAN if played else Color.WHITE))
		var nf: Dictionary = state.get_next_fixture()
		if not nf.is_empty():
			_sub_right_body.add_child(_make_label("【下場對手情報】\n賽事：%s\n對手：%s\n對手戰力：%d\n我方戰力：%d" % [
				String(nf["comp"]), String(nf["opp_name"]), int(nf["opp_power"]), state.get_team_power()
			], 15, COL_GOLD))
	else:
		_lbl_sub_sec_comment.text = "秘書 佐藤美咲：「紀錄我哋球會嘅神射手同光輝冠軍獎盃！」"
		var sq: Array[Dictionary] = state.squad.duplicate()
		sq.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			return int(a.get("goals", 0)) * 10 + int(a.get("assists", 0)) > int(b.get("goals", 0)) * 10 + int(b.get("assists", 0))
		)
		for i: int in range(mini(12, sq.size())):
			var p: Dictionary = sq[i]
			_sub_left_body.add_child(_make_label("%02d. [%s] %s — %d球 %d助" % [
				i + 1, String(p["pos"]), String(p["name"]), int(p.get("goals", 0)), int(p.get("assists", 0))
			], 14, Color.WHITE))
		_sub_right_body.add_child(_make_label("【球會獎盃陳列室】", 15, COL_GOLD))
		if state.trophies.is_empty():
			_sub_right_body.add_child(_make_label("尚未奪冠，全力衝刺！", 14, Color(0.8, 0.85, 0.92, 1.0)))
		else:
			for tr_s: String in state.trophies:
				_sub_right_body.add_child(_make_label("★ %s" % tr_s, 15, COL_GOLD))


# ==============================================================================
# 4) 開賽前 3D 球場雙旗介紹畫面 (1:1 還原 photo-3.png！)
# ==============================================================================
func _build_prematch_layer() -> void:
	_prematch_layer = Control.new()
	_prematch_layer.name = "PrematchLayer"
	_prematch_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_prematch_layer.visible = false
	_root.add_child(_prematch_layer)

	# 頂部金屬藍銀 J.LEAGUE DIVISION + STAGE + 第X節 (photo-3.png!)
	var top_vb: VBoxContainer = VBoxContainer.new()
	top_vb.set_anchors_preset(Control.PRESET_CENTER_TOP)
	top_vb.offset_left = -420
	top_vb.offset_top = 24
	top_vb.offset_right = 420
	top_vb.offset_bottom = 175
	top_vb.add_theme_constant_override("separation", 4)
	_prematch_layer.add_child(top_vb)

	_lbl_pm_div = _make_label("J.LEAGUE  DIVISION 2", 38, Color(0.76, 0.88, 1.0, 1.0), HORIZONTAL_ALIGNMENT_CENTER, 4)
	_lbl_pm_stage = _make_label("1st STAGE", 30, Color(0.45, 0.72, 1.0, 1.0), HORIZONTAL_ALIGNMENT_CENTER, 3)
	_lbl_pm_round = _make_label("第 1 節", 22, COL_GOLD, HORIZONTAL_ALIGNMENT_CENTER, 3)
	top_vb.add_child(_lbl_pm_div)
	top_vb.add_child(_lbl_pm_stage)
	top_vb.add_child(_lbl_pm_round)

	# 中央 HOME [雙隊旗] VS [雙隊旗] AWAY (背景同時有 ClubWorld3D 飄揚 3D 大旗！)
	var mid_hb: HBoxContainer = HBoxContainer.new()
	mid_hb.set_anchors_preset(Control.PRESET_CENTER)
	mid_hb.offset_left = -460
	mid_hb.offset_top = -50
	mid_hb.offset_right = 460
	mid_hb.offset_bottom = 120
	mid_hb.add_theme_constant_override("separation", 24)
	_prematch_layer.add_child(mid_hb)

	# HOME 側
	var h_vb: VBoxContainer = VBoxContainer.new()
	h_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	var hf_wrap: PanelContainer = PanelContainer.new()
	hf_wrap.add_theme_stylebox_override("panel", _make_box(Color(0.05, 0.08, 0.14, 0.75), Color.WHITE, 3, 2, 4, 4))
	_pm_home_flag = ColorRect.new()
	_pm_home_flag.custom_minimum_size = Vector2(220, 96)
	_pm_home_flag.color = Color("#0055cc")
	hf_wrap.add_child(_pm_home_flag)
	h_vb.add_child(hf_wrap)
	_lbl_pm_home_name = _make_label("九龍FC", 26, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 3)
	h_vb.add_child(_lbl_pm_home_name)
	h_vb.add_child(_make_label("HOME", 18, COL_GOLD, HORIZONTAL_ALIGNMENT_CENTER, 2))
	mid_hb.add_child(h_vb)

	# 中央金色立體 VS
	var vs_lbl: Label = _make_label("VS", 52, COL_GOLD, HORIZONTAL_ALIGNMENT_CENTER, 5)
	vs_lbl.custom_minimum_size = Vector2(120, 0)
	mid_hb.add_child(vs_lbl)

	# AWAY 側
	var a_vb: VBoxContainer = VBoxContainer.new()
	a_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	a_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	var af_wrap: PanelContainer = PanelContainer.new()
	af_wrap.add_theme_stylebox_override("panel", _make_box(Color(0.05, 0.08, 0.14, 0.75), Color.WHITE, 3, 2, 4, 4))
	_pm_away_flag = ColorRect.new()
	_pm_away_flag.custom_minimum_size = Vector2(220, 96)
	_pm_away_flag.color = Color("#cc2222")
	af_wrap.add_child(_pm_away_flag)
	a_vb.add_child(af_wrap)
	_lbl_pm_away_name = _make_label("札幌紅鷹", 26, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 3)
	a_vb.add_child(_lbl_pm_away_name)
	a_vb.add_child(_make_label("AWAY", 18, COL_GOLD, HORIZONTAL_ALIGNMENT_CENTER, 2))
	mid_hb.add_child(a_vb)

	# 底部球場 / 入場人數 / 天氣 / 15:00 KICK OFF (photo-3.png!)
	var bot_vb: VBoxContainer = VBoxContainer.new()
	bot_vb.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	bot_vb.offset_left = -300
	bot_vb.offset_top = -170
	bot_vb.offset_right = 300
	bot_vb.offset_bottom = -20
	bot_vb.add_theme_constant_override("separation", 8)
	_prematch_layer.add_child(bot_vb)

	_lbl_pm_details = _make_label("九龍競技場\n1萬2400人\n晴れ\n15:00 KICK OFF", 18, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 3)
	bot_vb.add_child(_lbl_pm_details)

	var btn_ko: Button = Button.new()
	btn_ko.text = "★ KICK OFF (立即開球！)"
	btn_ko.custom_minimum_size = Vector2(260, 40)
	_style_strip_button(btn_ko, COL_OFFICE_CRIMSON, COL_RED_ACCENT, COL_GOLD, COL_GOLD, 16)
	btn_ko.pressed.connect(_launch_live_match_from_prematch)
	bot_vb.add_child(btn_ko)


func _start_prematch_intro(fix: Dictionary) -> void:
	_screen_mode = "prematch"
	_current_fixture = fix
	_prematch_timer = 2.6
	_hide_all_layers()
	_prematch_layer.visible = true

	var is_home: bool = bool(fix.get("is_home", fix.get("home", true)))
	var opp_name: String = String(fix.get("opp_name", "對手"))
	var comp: String = String(fix.get("comp", state.division))
	_lbl_pm_div.text = "J.LEAGUE  DIVISION 1" if state.division == "J1" else "J.LEAGUE  DIVISION 2"
	if comp.contains("盃"):
		_lbl_pm_div.text = "J.LEAGUE  YAMAZAKI NABISCO CUP"
	_lbl_pm_stage.text = "1st STAGE" if state.month <= 6 else "2nd STAGE"
	_lbl_pm_round.text = "%d月 %s" % [state.month, "前半節" if state.half == 0 else "後半節"]
	_lbl_pm_home_name.text = state.club_name if is_home else opp_name
	_lbl_pm_away_name.text = opp_name if is_home else state.club_name
	_pm_home_flag.color = state.kit_color if is_home else Color("#cc2222")
	_pm_away_flag.color = Color("#cc2222") if is_home else state.kit_color
	var att_est: int = mini(state.get_stadium_capacity(), maxi(2800, int(float(state.fans) * 1.15)))
	var stad_name: String = "%s 競技場" % state.hometown if is_home else "%s 主場" % opp_name
	_lbl_pm_details.text = "%s\n%d 人入場\n晴れ\n15:00 KICK OFF" % [stad_name, att_est]

	if world_3d != null:
		world_3d.sync_club_visuals(state)
		world_3d.set_camera_mode("prematch")


# ==============================================================================
# 5) 100% 全螢幕 3D 電視實況比賽畫面 (1:1 還原 photo-1.png & photo-4.jpg！)
# ==============================================================================
func _build_match_layer() -> void:
	_match_layer = Control.new()
	_match_layer.name = "MatchLayer"
	_match_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_match_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_match_layer.visible = false
	_root.add_child(_match_layer)

	# 1) 頂部全寬原版綠灰實況比分橫帶 (完全還原 photo-4.jpg 頂部！)
	var top_bar: PanelContainer = PanelContainer.new()
	top_bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_bar.offset_left = 10
	top_bar.offset_top = 6
	top_bar.offset_right = -10
	top_bar.offset_bottom = 66
	top_bar.add_theme_stylebox_override("panel", _make_box(COL_MATCH_GREEN, COL_CHROME_EDGE, 2, 3, 8, 3))
	_match_layer.add_child(top_bar)

	var top_hb: HBoxContainer = HBoxContainer.new()
	top_hb.add_theme_constant_override("separation", 8)
	top_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	top_bar.add_child(top_hb)

	# 左端：主隊監督頭像
	if _coach_tex != null:
		var hc: TextureRect = TextureRect.new()
		hc.texture = _coach_tex
		hc.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		hc.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		hc.custom_minimum_size = Vector2(54, 48)
		top_hb.add_child(hc)

	# 主隊監督指示鈕 (靜觀 / 攻擊 / 守備 — 點擊循環切換！)
	_btn_m_tactic = Button.new()
	_btn_m_tactic.text = "靜觀"
	_btn_m_tactic.custom_minimum_size = Vector2(96, 40)
	_style_strip_button(_btn_m_tactic, COL_MENU_BLUE, COL_MENU_BLUE_HI, COL_CHROME_EDGE, Color.WHITE, 18)
	_btn_m_tactic.pressed.connect(_on_match_tactic_cycle)
	top_hb.add_child(_btn_m_tactic)

	top_hb.add_child(_make_label("HOME", 13, COL_GOLD))
	_m_home_flag = ColorRect.new()
	_m_home_flag.custom_minimum_size = Vector2(46, 32)
	_m_home_flag.color = Color("#0055cc")
	top_hb.add_child(_m_home_flag)

	# 大號橙金色主隊比數 (photo-4.jpg!)
	_lbl_m_home_score = _make_label("0", 36, COL_SCORE_ORANGE, HORIZONTAL_ALIGNMENT_CENTER, 4)
	_lbl_m_home_score.custom_minimum_size = Vector2(42, 0)
	top_hb.add_child(_lbl_m_home_score)

	# 中央原版圓形餅圖比賽時鐘 (1st / 2nd — photo-4.jpg!)
	_m_clock_dial = MatchClockControl.new()
	top_hb.add_child(_m_clock_dial)

	# 大號橙金色客隊比數
	_lbl_m_away_score = _make_label("0", 36, COL_SCORE_ORANGE, HORIZONTAL_ALIGNMENT_CENTER, 4)
	_lbl_m_away_score.custom_minimum_size = Vector2(42, 0)
	top_hb.add_child(_lbl_m_away_score)

	_m_away_flag = ColorRect.new()
	_m_away_flag.custom_minimum_size = Vector2(46, 32)
	_m_away_flag.color = Color("#cc2222")
	top_hb.add_child(_m_away_flag)
	top_hb.add_child(_make_label("AWAY", 13, COL_GOLD))

	var away_tac: PanelContainer = PanelContainer.new()
	away_tac.add_theme_stylebox_override("panel", _make_box(Color(0.22, 0.30, 0.44, 0.85), COL_CHROME_EDGE, 1, 2, 12, 4))
	away_tac.add_child(_make_label("靜觀", 16, Color(0.86, 0.90, 0.96, 1.0), HORIZONTAL_ALIGNMENT_CENTER))
	top_hb.add_child(away_tac)

	# 2) 右上方原版細長金邊控球球員條：[FW] 12 倉元 信隆 (1:1 還原 photo-1.png！)
	_carrier_bar = PanelContainer.new()
	_carrier_bar.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_carrier_bar.offset_left = -330
	_carrier_bar.offset_top = 74
	_carrier_bar.offset_right = -18
	_carrier_bar.offset_bottom = 108
	_carrier_bar.add_theme_stylebox_override("panel", _make_box(Color(0.14, 0.16, 0.20, 0.84), COL_GOLD, 2, 1, 6, 2))
	_match_layer.add_child(_carrier_bar)

	var cb_hb: HBoxContainer = HBoxContainer.new()
	cb_hb.add_theme_constant_override("separation", 8)
	_carrier_bar.add_child(cb_hb)
	_carrier_pos_badge = _make_pos_badge("FW")
	_lbl_carrier_pos = _carrier_pos_badge.get_child(0) as Label
	cb_hb.add_child(_carrier_pos_badge)
	_lbl_carrier_name = _make_label("10 陳浩南", 16, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT, 2)
	_lbl_carrier_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cb_hb.add_child(_lbl_carrier_name)

	# 3) 中央巨型銀色金屬「G O A L」入球特效橫幅 (還原 photo-4.jpg 中右！)
	_goal_banner = PanelContainer.new()
	_goal_banner.set_anchors_preset(Control.PRESET_CENTER)
	_goal_banner.offset_left = -320
	_goal_banner.offset_top = -72
	_goal_banner.offset_right = 320
	_goal_banner.offset_bottom = 72
	_goal_banner.add_theme_stylebox_override("panel", _make_box(Color(0.04, 0.08, 0.16, 0.52), COL_CHROME_EDGE, 3, 6, 16, 10))
	_goal_banner.visible = false
	_match_layer.add_child(_goal_banner)
	var g_vb: VBoxContainer = VBoxContainer.new()
	g_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	_goal_banner.add_child(g_vb)
	_lbl_goal_text = _make_label("G  O  A  L !!", 64, Color(0.92, 0.96, 1.0, 1.0), HORIZONTAL_ALIGNMENT_CENTER, 6)
	_lbl_goal_sub = _make_label("陳浩南 破網得分！", 20, COL_GOLD, HORIZONTAL_ALIGNMENT_CENTER, 3)
	g_vb.add_child(_lbl_goal_text)
	g_vb.add_child(_lbl_goal_sub)

	# 4) 光プレイ特寫條
	_hikari_banner = PanelContainer.new()
	_hikari_banner.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_hikari_banner.offset_left = -280
	_hikari_banner.offset_top = 114
	_hikari_banner.offset_right = 280
	_hikari_banner.offset_bottom = 178
	_hikari_banner.add_theme_stylebox_override("panel", _make_box(Color(0.06, 0.22, 0.62, 0.90), COL_GOLD, 3, 4, 14, 6))
	_hikari_banner.visible = false
	_match_layer.add_child(_hikari_banner)
	var hk_vb: VBoxContainer = VBoxContainer.new()
	_hikari_banner.add_child(hk_vb)
	_lbl_hikari_title = _make_label("★ 光プレイ發動！", 20, COL_GOLD, HORIZONTAL_ALIGNMENT_CENTER, 3)
	_lbl_hikari_sub = _make_label("必殺突破！", 14, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 2)
	hk_vb.add_child(_lbl_hikari_title)
	hk_vb.add_child(_lbl_hikari_sub)

	# 5) 底部全寬原版橄欖綠實況解說條 + 左下雙旁述員肖像 (1:1 還原 photo-4.jpg 底部！)
	var bot_bar: PanelContainer = PanelContainer.new()
	bot_bar.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bot_bar.offset_left = 0
	bot_bar.offset_top = -102
	bot_bar.offset_right = 0
	bot_bar.offset_bottom = 0
	var bot_sb: StyleBoxFlat = _make_box(COL_MATCH_OLIVE, Color(0.32, 0.48, 0.24, 0.65), 1, 0, 12, 6)
	bot_sb.border_width_left = 0
	bot_sb.border_width_right = 0
	bot_sb.border_width_bottom = 0
	bot_bar.add_theme_stylebox_override("panel", bot_sb)
	_match_layer.add_child(bot_bar)

	var bot_hb: HBoxContainer = HBoxContainer.new()
	bot_hb.add_theme_constant_override("separation", 14)
	bot_bar.add_child(bot_hb)

	if _comm_tex != null:
		var ctr_c: TextureRect = TextureRect.new()
		ctr_c.texture = _comm_tex
		ctr_c.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ctr_c.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		ctr_c.custom_minimum_size = Vector2(126, 88)
		bot_hb.add_child(ctr_c)

	var comm_vb: VBoxContainer = VBoxContainer.new()
	comm_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	comm_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	comm_vb.add_theme_constant_override("separation", 3)
	bot_hb.add_child(comm_vb)
	_lbl_m_comm_speaker = _make_label("實況解說", 14, COL_GOLD, HORIZONTAL_ALIGNMENT_LEFT, 2)
	_lbl_m_comm_text = _make_label("球證鳴笛！比賽正式開始，雙方迅速展開中場爭奪！", 17, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT, 2)
	_lbl_m_comm_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	comm_vb.add_child(_lbl_m_comm_speaker)
	comm_vb.add_child(_lbl_m_comm_text)

	# 右下精簡比賽控制 (1x/2x/4x + 選手交代 + 結果)
	var ctrl_vb: VBoxContainer = VBoxContainer.new()
	ctrl_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	ctrl_vb.add_theme_constant_override("separation", 5)
	bot_hb.add_child(ctrl_vb)

	var spd_hb: HBoxContainer = HBoxContainer.new()
	spd_hb.add_theme_constant_override("separation", 4)
	ctrl_vb.add_child(spd_hb)
	_m_speed_btns.clear()
	for sp_v: int in [1, 2, 4]:
		var b: Button = Button.new()
		b.text = "%dx" % sp_v
		_style_strip_button(b, COL_OFFICE_CRIMSON if sp_v == 1 else COL_MENU_BLUE, COL_MENU_BLUE_HI, COL_CHROME_EDGE, Color.WHITE, 12)
		var csp: int = sp_v
		b.pressed.connect(func() -> void:
			_play_sfx("click")
			if world_3d != null:
				world_3d.set_speed(csp)
			_update_match_speed_buttons(csp)
		)
		spd_hb.add_child(b)
		_m_speed_btns[sp_v] = b

	var act_hb: HBoxContainer = HBoxContainer.new()
	act_hb.add_theme_constant_override("separation", 4)
	ctrl_vb.add_child(act_hb)

	_btn_m_subs = Button.new()
	_btn_m_subs.text = "交代(3)"
	_style_strip_button(_btn_m_subs, COL_MENU_GREEN, COL_MENU_GREEN_HI, COL_GOLD, Color.WHITE, 12)
	_btn_m_subs.pressed.connect(_toggle_subs_panel)
	act_hb.add_child(_btn_m_subs)

	var btn_skip: Button = Button.new()
	btn_skip.text = "結果へ"
	_style_strip_button(btn_skip, COL_OFFICE_CRIMSON, COL_RED_ACCENT, COL_GOLD, Color.WHITE, 12)
	btn_skip.pressed.connect(func() -> void:
		_play_sfx("whistle")
		if world_3d != null:
			world_3d.skip_to_fulltime()
	)
	act_hb.add_child(btn_skip)

	# 換人抽屜
	_subs_panel = PanelContainer.new()
	_subs_panel.set_anchors_preset(Control.PRESET_RIGHT_WIDE)
	_subs_panel.offset_left = -380
	_subs_panel.offset_top = 116
	_subs_panel.offset_right = -14
	_subs_panel.offset_bottom = -112
	_subs_panel.add_theme_stylebox_override("panel", _make_box(COL_DEEP_NAVY, COL_GOLD, 2, 3, 8, 8))
	_subs_panel.visible = false
	_match_layer.add_child(_subs_panel)
	var sub_sc: ScrollContainer = ScrollContainer.new()
	sub_sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_subs_panel.add_child(sub_sc)
	_subs_body = VBoxContainer.new()
	_subs_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_subs_body.add_theme_constant_override("separation", 5)
	sub_sc.add_child(_subs_body)


func _launch_live_match_from_prematch() -> void:
	if _screen_mode != "prematch":
		return
	_screen_mode = "match"
	_in_match = true
	_prematch_timer = 0.0
	_sub_pick_starter_slot = -1
	_last_home_score = 0
	_last_away_score = 0
	_subs_panel.visible = false
	_goal_banner.visible = false
	_hikari_banner.visible = false

	_hide_all_layers()
	_match_layer.visible = true

	var is_home: bool = bool(_current_fixture.get("is_home", _current_fixture.get("home", true)))
	_m_home_flag.color = state.kit_color if is_home else Color("#cc2222")
	_m_away_flag.color = Color("#cc2222") if is_home else state.kit_color
	_lbl_m_home_score.text = "0"
	_lbl_m_away_score.text = "0"
	_m_clock_dial.set_clock(0, "前半")
	_btn_m_tactic.text = String(MENTALITY_SHORT.get(state.mentality, "靜觀"))
	_btn_m_subs.text = "交代(3)"
	_lbl_m_comm_speaker.text = "實況旁述"
	_lbl_m_comm_text.text = "球證吹響哨聲！%s 對陣 %s 正式開波！" % [
		state.club_name if is_home else String(_current_fixture.get("opp_name", "對手")),
		String(_current_fixture.get("opp_name", "對手")) if is_home else state.club_name,
	]
	if state.squad.size() > 0:
		var captain: Dictionary = state.squad[mini(9, state.squad.size() - 1)]
		_on_match_carrier_changed(String(captain.get("pos", "FW")), 10, String(captain.get("name", "王牌")), true)

	_update_match_speed_buttons(1)
	if world_3d != null:
		world_3d.start_match(state, _current_fixture)


func _on_match_tactic_cycle() -> void:
	_play_sfx("click")
	var idx: int = MENTALITY_LIST.find(state.mentality)
	if idx == -1:
		idx = 0
	idx = (idx + 1) % MENTALITY_LIST.size()
	state.mentality = MENTALITY_LIST[idx]
	_btn_m_tactic.text = String(MENTALITY_SHORT.get(state.mentality, "靜觀"))
	if world_3d != null:
		world_3d.set_mentality(state.mentality)
	_show_toast("監督指示變更：%s" % String(MENTALITY_NAMES.get(state.mentality, "靜觀平衡")))


func _update_match_speed_buttons(spd: int) -> void:
	for k: Variant in _m_speed_btns.keys():
		var kv: int = int(k)
		var b: Button = _m_speed_btns[k] as Button
		_style_strip_button(b, COL_OFFICE_CRIMSON if kv == spd else COL_MENU_BLUE, COL_MENU_BLUE_HI, COL_GOLD if kv == spd else COL_CHROME_EDGE, Color.WHITE, 12)


func _toggle_subs_panel() -> void:
	_play_sfx("click")
	_subs_panel.visible = not _subs_panel.visible
	if _subs_panel.visible:
		_rebuild_subs_panel()


func _rebuild_subs_panel() -> void:
	_clear_container(_subs_body)
	if world_3d == null:
		return
	var left_cnt: int = world_3d.get_subs_left()
	_btn_m_subs.text = "交代(%d)" % left_cnt
	_subs_body.add_child(_make_label("選手交代 (餘 %d 名額)" % left_cnt, 14, COL_GOLD))
	if left_cnt <= 0:
		_subs_body.add_child(_make_label("換人名額已用完。", 13, Color.WHITE))
		return
	var starters: Array = world_3d.get_live_starters()
	var bench: Array = world_3d.get_live_bench()
	if _sub_pick_starter_slot == -1:
		_subs_body.add_child(_make_label("1. 選擇換下場上球員：", 13, COL_DIGITAL_CYAN))
		for i: int in range(starters.size()):
			var sp: Dictionary = starters[i] as Dictionary
			var b: Button = Button.new()
			b.text = "[%s] %s (體力 %d%%)" % [String(sp.get("pos", "MF")), String(sp.get("name", "球員")), int(sp.get("stamina", 80))]
			_style_strip_button(b, COL_NAVY_ROW, COL_MENU_BLUE_HI, COL_CHROME_EDGE, Color.WHITE, 12)
			var cs: int = i
			b.pressed.connect(func() -> void:
				_play_sfx("click")
				_sub_pick_starter_slot = cs
				_rebuild_subs_panel()
			)
			_subs_body.add_child(b)
	else:
		_subs_body.add_child(_make_label("2. 選擇上場後備球員：", 13, COL_GOLD))
		var b_bk: Button = Button.new()
		b_bk.text = "重選換下球員"
		_style_strip_button(b_bk, COL_OFFICE_DARK, COL_MENU_BLUE_HI, COL_CHROME_EDGE, Color.WHITE, 12)
		b_bk.pressed.connect(func() -> void:
			_sub_pick_starter_slot = -1
			_rebuild_subs_panel()
		)
		_subs_body.add_child(b_bk)
		for j: int in range(bench.size()):
			var bp: Dictionary = bench[j] as Dictionary
			var b: Button = Button.new()
			b.text = "[%s] %s (總評 %d)" % [String(bp.get("pos", "MF")), String(bp.get("name", "後備")), GameState.calc_overall(bp)]
			_style_strip_button(b, COL_MENU_GREEN, COL_MENU_GREEN_HI, COL_GOLD, Color.WHITE, 12)
			var cb: int = j
			b.pressed.connect(func() -> void:
				var r: Dictionary = world_3d.make_substitution(_sub_pick_starter_slot, cb)
				_play_sfx("coin" if bool(r.get("ok", false)) else "fail")
				_sub_pick_starter_slot = -1
				_subs_panel.visible = false
				_btn_m_subs.text = "交代(%d)" % world_3d.get_subs_left()
				_show_toast(String(r.get("msg", "選手交代完成！")))
			)
			_subs_body.add_child(b)


func _on_match_score_changed(home_score: int, away_score: int, h_sc: Array, a_sc: Array) -> void:
	var scored: bool = (home_score > _last_home_score) or (away_score > _last_away_score)
	var home_scored: bool = home_score > _last_home_score
	_last_home_score = home_score
	_last_away_score = away_score
	_lbl_m_home_score.text = str(home_score)
	_lbl_m_away_score.text = str(away_score)
	if scored and _in_match:
		var who: String = ""
		if home_scored and not h_sc.is_empty():
			who = String(h_sc[h_sc.size() - 1])
		elif not home_scored and not a_sc.is_empty():
			who = String(a_sc[a_sc.size() - 1])
		_lbl_goal_sub.text = "%s 精彩破網！(%d - %d)" % [who if who != "" else "入球", home_score, away_score]
		_goal_banner.visible = true
		_goal_timer = 2.2


func _on_match_clock_changed(minute: int, half_label: String) -> void:
	_m_clock_dial.set_clock(minute, half_label)


func _on_match_carrier_changed(pos_code: String, jersey_num: int, player_name: String, is_mine: bool) -> void:
	if _lbl_carrier_pos != null:
		_lbl_carrier_pos.text = pos_code
	var c: Color = Color(0.14, 0.58, 0.22, 1.0)
	if pos_code == "GK":
		c = Color(0.84, 0.62, 0.06, 1.0)
	elif pos_code == "DF":
		c = Color(0.12, 0.40, 0.82, 1.0)
	elif pos_code == "FW":
		c = Color(0.82, 0.16, 0.16, 1.0)
	if _carrier_pos_badge != null:
		_carrier_pos_badge.add_theme_stylebox_override("panel", _make_box(c, Color.WHITE, 1, 2, 4, 1))
	if _lbl_carrier_name != null:
		_lbl_carrier_name.text = "%02d  %s" % [jersey_num, player_name]
		_lbl_carrier_name.add_theme_color_override("font_color", Color.WHITE if is_mine else Color(1.0, 0.86, 0.72, 1.0))


func _on_match_commentary(tag: String, text_str: String) -> void:
	_lbl_m_comm_speaker.text = "實況解説【%s】" % (tag if tag != "" else "比賽")
	_lbl_m_comm_text.text = text_str


func _on_match_hikari(title: String, subtitle: String) -> void:
	_lbl_hikari_title.text = "★ %s ★" % title
	_lbl_hikari_sub.text = subtitle
	_hikari_banner.visible = true
	_hikari_timer = 2.4


func _on_world_sfx(sfx_name: String) -> void:
	_play_sfx(sfx_name)


func _on_match_finished(summary: Dictionary) -> void:
	_in_match = false
	_subs_panel.visible = false
	_goal_banner.visible = false
	var my_g: int = int(summary.get("my_goals", 0))
	var op_g: int = int(summary.get("opp_goals", 0))
	var att: int = int(summary.get("attendance", mini(state.get_stadium_capacity(), state.fans)))
	var res: Dictionary = state.apply_match_result(
		_current_fixture,
		my_g,
		op_g,
		att,
		summary.get("goal_scorers", []) as Array,
		summary.get("assisters", []) as Array,
		summary.get("starters_used", []) as Array
	)
	_open_post_match_modal(my_g, op_g, att, res)


# ==============================================================================
# 日程進行 / 各類彈窗 (球員詳細卡 / 三回合交涉 / 留學選擇 / 賽後報告 / 設定)
# ==============================================================================
func _on_office_advance_clicked() -> void:
	var cur_fix: Dictionary = state.get_current_fixture()
	if not cur_fix.is_empty():
		_play_sfx("whistle")
		_start_prematch_intro(cur_fix)
		return

	_play_sfx("click")
	var adv: Dictionary = state.advance_half_month()
	var t_msg: String = String(adv.get("toast", ""))
	if t_msg != "":
		_show_toast(t_msg)
	if bool(adv.get("year_ended", false)):
		_open_year_end_modal(adv.get("year_summary", {}) as Dictionary)
	_refresh_office_screen()


func _open_player_detail_modal(p: Dictionary) -> void:
	var ovr: int = GameState.calc_overall(p)
	var vb: VBoxContainer = _open_modal("選手詳細能力 — %s (%s)" % [String(p["name"]), String(p["pos"])], 610, 470)

	var top_hb: HBoxContainer = HBoxContainer.new()
	top_hb.add_theme_constant_override("separation", 12)
	vb.add_child(top_hb)

	var radar: RadarChartControl = RadarChartControl.new()
	radar.custom_minimum_size = Vector2(205, 190)
	radar.set_stats(p.get("stats", [50, 50, 50, 50, 50, 50]) as Array)
	top_hb.add_child(radar)

	var r_vb: VBoxContainer = VBoxContainer.new()
	r_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r_vb.add_theme_constant_override("separation", 5)
	top_hb.add_child(r_vb)

	var cd: Dictionary = _get_cond_arrow(int(p.get("cond", 70)))
	r_vb.add_child(_make_label("%s | %d歲 | %s | 性格:%s | 總評 %d (%s)" % [
		String(p["nat"]), int(p["age"]), String(p["growth"]), String(p["personality"]), ovr, _get_rank_letter(ovr)
	], 13, COL_GOLD))
	r_vb.add_child(_make_label("球風:%s | 狀態:%s | 疲勞:%d | 年薪 %s (餘%d年)" % [
		String(p["style"]), String(cd["txt"]), int(p.get("fatigue", 0)),
		GameState.format_yen(int(p["salary"])), int(p["contract_years"])
	], 12, Color.WHITE))

	var st: Array = p.get("stats", [50, 50, 50, 50, 50, 50]) as Array
	var cp: Array = p.get("cap", [80, 80, 80, 80, 80, 80]) as Array
	for k: int in range(6):
		var val: int = int(st[k])
		var bh: HBoxContainer = HBoxContainer.new()
		bh.add_theme_constant_override("separation", 6)
		r_vb.add_child(bh)
		bh.add_child(_make_label("%s %s" % [STAT_NAMES[k], _get_rank_letter(val)], 12, _get_rank_color(val)))
		var pb: ProgressBar = ProgressBar.new()
		pb.min_value = 0
		pb.max_value = 100
		pb.value = val
		pb.show_percentage = false
		pb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pb.custom_minimum_size = Vector2(0, 14)
		pb.add_theme_stylebox_override("background", _make_box(COL_OFFICE_DARK, COL_CHROME_EDGE, 1, 2, 0, 0))
		pb.add_theme_stylebox_override("fill", _make_box(COL_GOLD if val >= 90 else COL_MENU_GREEN_HI, Color.WHITE, 1, 2, 0, 0))
		bh.add_child(pb)
		bh.add_child(_make_label("%2d/%2d" % [val, int(cp[k])], 12, Color.WHITE))

	var cmt: Dictionary = GameState.get_sega_comment(ovr)
	vb.add_child(_make_label("球探評語：「%s」" % String(cmt["text"]), 13, COL_DIGITAL_CYAN))

	var act_hb: HBoxContainer = HBoxContainer.new()
	act_hb.add_theme_constant_override("separation", 10)
	vb.add_child(act_hb)
	var b_ren: Button = Button.new()
	b_ren.text = "合約續約交涉"
	b_ren.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_strip_button(b_ren, COL_MENU_BLUE, COL_MENU_BLUE_HI, COL_GOLD, Color.WHITE, 14)
	b_ren.pressed.connect(func() -> void:
		_play_sfx("click")
		_open_negotiation_modal(p, true)
	)
	act_hb.add_child(b_ren)

	var b_rel: Button = Button.new()
	b_rel.text = "解約釋出"
	_style_strip_button(b_rel, COL_OFFICE_CRIMSON, COL_RED_ACCENT, COL_CHROME_EDGE, Color.WHITE, 14)
	var pid: int = int(p["id"])
	b_rel.pressed.connect(func() -> void:
		if state.release_player(pid):
			_play_sfx("click")
			_close_modal()
			_show_toast("已完成解約。")
			if _screen_mode == "tactics":
				_refresh_tactics_screen()
		else:
			_play_sfx("fail")
			_show_toast("一線隊不可少於 %d 人！" % GameState.MIN_SQUAD_SIZE)
	)
	act_hb.add_child(b_rel)


func _open_negotiation_modal(p: Dictionary, is_renewal: bool) -> void:
	_neg_player = p
	_neg_is_renewal = is_renewal
	_neg_round = 1
	_neg_offer_salary = int(p.get("salary", 1200))
	_neg_years = 2
	_render_negotiation_modal("請提出合約報價（原版一次付清轉會費及多年總年薪）。")


func _render_negotiation_modal(reply_msg: String) -> void:
	var ttl: String = "續約交涉 — %s (第%d/3回)" if _neg_is_renewal else "移籍交涉 — %s (第%d/3回)"
	var vb: VBoxContainer = _open_modal(ttl % [String(_neg_player["name"]), _neg_round], 540, 390)
	var tfee: int = 0 if _neg_is_renewal else int(_neg_player.get("transfer_fee", 0))
	var tot: int = tfee + _neg_offer_salary * _neg_years

	var msg_l: Label = _make_label("%s (%s・%d歲・總評%d)\n「%s」" % [
		String(_neg_player["name"]), String(_neg_player["pos"]),
		int(_neg_player["age"]), GameState.calc_overall(_neg_player), reply_msg
	], 14, Color.WHITE)
	msg_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(msg_l)

	var shb: HBoxContainer = HBoxContainer.new()
	shb.add_theme_constant_override("separation", 5)
	vb.add_child(shb)
	shb.add_child(_make_label("年薪：%s" % GameState.format_yen(_neg_offer_salary), 15, COL_GOLD))
	var spc: Control = Control.new()
	spc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shb.add_child(spc)
	for ds: int in [-300, -100, 100, 300, 800]:
		var b: Button = Button.new()
		b.text = "%+d萬" % ds
		_style_strip_button(b, COL_MENU_BLUE, COL_MENU_BLUE_HI, COL_CHROME_EDGE, Color.WHITE, 12)
		var cds: int = ds
		b.pressed.connect(func() -> void:
			_play_sfx("click")
			_neg_offer_salary = maxi(200, _neg_offer_salary + cds)
			_render_negotiation_modal(reply_msg)
		)
		shb.add_child(b)

	var yhb: HBoxContainer = HBoxContainer.new()
	yhb.add_theme_constant_override("separation", 5)
	vb.add_child(yhb)
	yhb.add_child(_make_label("年期：", 14, Color.WHITE))
	for yv: int in [1, 2, 3, 4, 5]:
		var b: Button = Button.new()
		b.text = "%d年" % yv
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_style_strip_button(b, COL_OFFICE_CRIMSON if _neg_years == yv else COL_MENU_BLUE, COL_MENU_BLUE_HI, COL_GOLD if _neg_years == yv else COL_CHROME_EDGE, Color.WHITE, 13)
		var cy: int = yv
		b.pressed.connect(func() -> void:
			_play_sfx("click")
			_neg_years = cy
			_render_negotiation_modal(reply_msg)
		)
		yhb.add_child(b)

	vb.add_child(_make_label("轉會費 %s ＋ 年薪合計 %s ＝ 一次付清 %s\n球會資金：%s" % [
		GameState.format_yen(tfee), GameState.format_yen(_neg_offer_salary * _neg_years),
		GameState.format_yen(tot), GameState.format_yen(state.funds)
	], 13, Color(1.0, 0.45, 0.45, 1.0) if tot > state.funds else COL_DIGITAL_CYAN))

	var btn_go: Button = Button.new()
	btn_go.text = "★ 正式提出報價！"
	btn_go.custom_minimum_size = Vector2(0, 44)
	_style_strip_button(btn_go, COL_OFFICE_CRIMSON, COL_RED_ACCENT, COL_GOLD, COL_GOLD, 16)
	btn_go.pressed.connect(func() -> void:
		var r: Dictionary = state.negotiate_offer(_neg_player, _neg_is_renewal, _neg_offer_salary, _neg_years, _neg_round)
		var st_s: String = String(r.get("status", "failed"))
		var rm: String = String(r.get("msg", ""))
		if st_s == "signed":
			_play_sfx("hikari")
			_close_modal()
			_show_toast(rm)
			if _screen_mode == "personnel":
				_refresh_personnel_screen()
		elif st_s == "counter":
			_play_sfx("click")
			_neg_round += 1
			_neg_offer_salary = int(r.get("counter_salary", _neg_offer_salary + 100))
			_render_negotiation_modal(rm)
		elif st_s == "insufficient":
			_play_sfx("fail")
			_render_negotiation_modal(rm)
		else:
			_play_sfx("fail")
			_close_modal()
			_show_toast(rm)
	)
	vb.add_child(btn_go)


func _open_study_picker_modal(dest_id: String, dest_name: String) -> void:
	var vb: VBoxContainer = _open_modal("海外留學派遣：%s" % dest_name, 500, 400)
	for p: Dictionary in state.squad:
		if int(p.get("study_left", 0)) > 0 or int(p.get("injured_left", 0)) > 0 or int(p["age"]) >= 29:
			continue
		var hb: HBoxContainer = HBoxContainer.new()
		hb.add_theme_constant_override("separation", 8)
		vb.add_child(hb)
		hb.add_child(_make_pos_badge(String(p["pos"])))
		var l: Label = _make_label("%s (%d歲・總評%d)" % [String(p["name"]), int(p["age"]), GameState.calc_overall(p)], 14, Color.WHITE)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hb.add_child(l)
		var b: Button = Button.new()
		b.text = "出發"
		_style_strip_button(b, COL_MENU_GREEN, COL_MENU_GREEN_HI, COL_GOLD, Color.WHITE, 12)
		var pid: int = int(p["id"])
		b.pressed.connect(func() -> void:
			var r: Dictionary = state.send_study_abroad(pid, dest_id)
			_play_sfx("coin" if bool(r.get("ok", false)) else "fail")
			_close_modal()
			_show_toast(String(r.get("msg", "")))
			_refresh_hometown_screen()
		)
		hb.add_child(b)


func _open_post_match_modal(my_g: int, op_g: int, att: int, res: Dictionary) -> void:
	var vb: VBoxContainer = _open_modal("★ 試合結果 — %s" % String(res.get("verdict", "完場")), 540, 410)
	vb.add_child(_make_label("%s  %d - %d  %s" % [state.club_name, my_g, op_g, String(_current_fixture.get("opp_name", "對手"))], 26, COL_GOLD, HORIZONTAL_ALIGNMENT_CENTER, 3))
	var lines: Array[String] = [
		"入場觀眾：%d 人" % att,
		"門票收入：%s  |  勝場獎金：%s" % [GameState.format_yen(int(res.get("gate_rev", 0))), GameState.format_yen(int(res.get("win_bonus", 0)))],
		"本場總收益：%s  |  支持者：%+d 人" % [GameState.format_yen(int(res.get("total_inc", 0))), int(res.get("fan_delta", 0))],
	]
	if String(res.get("trophy_won", "")) != "":
		lines.append("★ 勇奪冠軍：%s ★" % String(res["trophy_won"]))
	for gn: Variant in res.get("growth_notes", []) as Array:
		lines.append("▲ 成長：" + String(gn))
	for inote: Variant in res.get("injury_notes", []) as Array:
		lines.append("▼ 傷情：" + String(inote))
	var l: Label = _make_label("\n".join(lines), 14, Color.WHITE)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(l)

	var btn_ok: Button = Button.new()
	btn_ok.text = "返回球會社長室 (Office)"
	btn_ok.custom_minimum_size = Vector2(0, 44)
	_style_strip_button(btn_ok, COL_OFFICE_CRIMSON, COL_RED_ACCENT, COL_GOLD, COL_GOLD, 15)
	btn_ok.pressed.connect(func() -> void:
		_play_sfx("click")
		_close_modal()
		if world_3d != null:
			world_3d.stop_match()
		_enter_office_screen()
	)
	vb.add_child(btn_ok)


func _open_year_end_modal(summary: Dictionary) -> void:
	var vb: VBoxContainer = _open_modal("★ 年度球季結算", 520, 360)
	var lines: Array[String] = [
		"第 %d 年球季結束 (%s 第 %d 位)" % [int(summary.get("finished_year", state.year - 1)), String(summary.get("old_div", state.division)), int(summary.get("final_rank", 1))],
		"年度贊助商入帳：%s" % GameState.format_yen(int(summary.get("sponsor_income", 0))),
	]
	if bool(summary.get("promoted", false)):
		lines.append("★ 恭喜升班 J1 頂級聯賽！★")
	if bool(summary.get("champion", false)):
		lines.append("★ 稱霸聯賽勇奪冠軍！★")
	for n: Variant in summary.get("notes", []) as Array:
		lines.append("・" + String(n))
	var l: Label = _make_label("\n".join(lines), 14, Color.WHITE)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(l)


func _open_settings_modal() -> void:
	var vb: VBoxContainer = _open_modal("設定 — 儲存進度・音效・3D 視角", 460, 360)
	var b_save: Button = Button.new()
	b_save.text = "儲存目前球會進度 (SAVE)"
	b_save.custom_minimum_size = Vector2(0, 42)
	_style_strip_button(b_save, COL_MENU_GREEN, COL_MENU_GREEN_HI, COL_GOLD, Color.WHITE, 15)
	b_save.pressed.connect(func() -> void:
		_on_save_clicked()
		_close_modal()
	)
	vb.add_child(b_save)

	var b_sfx: Button = Button.new()
	b_sfx.text = "音效切換：%s" % ("開啟" if (audio != null and audio.enabled) else "靜音")
	b_sfx.custom_minimum_size = Vector2(0, 40)
	_style_strip_button(b_sfx, COL_MENU_BLUE, COL_MENU_BLUE_HI, COL_CHROME_EDGE, Color.WHITE, 14)
	b_sfx.pressed.connect(func() -> void:
		if audio != null:
			audio.set_enabled(not audio.enabled)
			b_sfx.text = "音效切換：%s" % ("開啟" if audio.enabled else "靜音")
			if audio.enabled:
				_play_sfx("click")
	)
	vb.add_child(b_sfx)

	vb.add_child(_make_label("切換背景 3D 鏡頭預覽：", 13, COL_GOLD))
	var cam_hb: HBoxContainer = HBoxContainer.new()
	cam_hb.add_theme_constant_override("separation", 6)
	vb.add_child(cam_hb)
	for cd: Variant in [
		{"k": "office", "t": "社長室"},
		{"k": "hub", "t": "園區全景"},
		{"k": "training", "t": "練習場"},
		{"k": "stadium", "t": "主場館"},
	]:
		var d: Dictionary = cd as Dictionary
		var cb: Button = Button.new()
		cb.text = String(d["t"])
		cb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_style_strip_button(cb, COL_TEAL_TAB, COL_MENU_GREEN_HI, COL_CHROME_EDGE, Color.WHITE, 13)
		var ck: String = String(d["k"])
		cb.pressed.connect(func() -> void:
			_play_sfx("click")
			if world_3d != null:
				world_3d.set_camera_mode(ck)
			_close_modal()
		)
		cam_hb.add_child(cb)


func _on_save_clicked() -> void:
	if state.save_to_disk():
		_play_sfx("coin")
		_show_toast("已成功儲存球會進度！(%s)" % state.get_date_text())
	else:
		_play_sfx("fail")
		_show_toast("儲存進度失敗。")


func _build_modal_and_toast() -> void:
	_modal_layer = Control.new()
	_modal_layer.name = "ModalLayer"
	_modal_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_modal_layer.visible = false
	_root.add_child(_modal_layer)

	_toast_panel = PanelContainer.new()
	_toast_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_toast_panel.offset_left = -270
	_toast_panel.offset_top = 60
	_toast_panel.offset_right = 270
	_toast_panel.offset_bottom = 98
	_toast_panel.add_theme_stylebox_override("panel", _make_box(Color(0.04, 0.08, 0.16, 0.94), COL_GOLD, 2, 3, 14, 6))
	_toast_panel.visible = false
	_toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_toast_panel)
	_toast_label = _make_label("", 14, COL_GOLD, HORIZONTAL_ALIGNMENT_CENTER, 2)
	_toast_panel.add_child(_toast_label)


func _open_modal(title_text: String, w: float = 540.0, h: float = 410.0) -> VBoxContainer:
	_clear_container(_modal_layer)
	_modal_layer.visible = true

	var dim: ColorRect = ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.0, 0.02, 0.06, 0.62)
	_modal_layer.add_child(dim)

	var win: PanelContainer = PanelContainer.new()
	win.set_anchors_preset(Control.PRESET_CENTER)
	win.offset_left = -w * 0.5
	win.offset_top = -h * 0.5
	win.offset_right = w * 0.5
	win.offset_bottom = h * 0.5
	win.add_theme_stylebox_override("panel", _make_box(COL_DEEP_NAVY, COL_CHROME_EDGE, 2, 3, 0, 0))
	_modal_layer.add_child(win)

	var ovb: VBoxContainer = VBoxContainer.new()
	ovb.add_theme_constant_override("separation", 0)
	win.add_child(ovb)

	var hdr: PanelContainer = PanelContainer.new()
	hdr.add_theme_stylebox_override("panel", _make_box(COL_OFFICE_CRIMSON, COL_CHROME_EDGE, 1, 0, 12, 7))
	ovb.add_child(hdr)
	var hhb: HBoxContainer = HBoxContainer.new()
	hdr.add_child(hhb)
	var tl: Label = _make_label(title_text, 16, COL_GOLD)
	tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hhb.add_child(tl)
	var bx: Button = Button.new()
	bx.text = "關閉"
	_style_strip_button(bx, COL_OFFICE_DARK, COL_RED_ACCENT, COL_CHROME_EDGE, Color.WHITE, 12)
	bx.pressed.connect(func() -> void:
		_play_sfx("click")
		_close_modal()
	)
	hhb.add_child(bx)

	var sc: ScrollContainer = ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	ovb.add_child(sc)
	var pad: MarginContainer = MarginContainer.new()
	pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pad.add_theme_constant_override("margin_left", 14)
	pad.add_theme_constant_override("margin_right", 14)
	pad.add_theme_constant_override("margin_top", 12)
	pad.add_theme_constant_override("margin_bottom", 12)
	sc.add_child(pad)

	var body: VBoxContainer = VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 10)
	pad.add_child(body)
	return body


func _close_modal() -> void:
	_clear_container(_modal_layer)
	_modal_layer.visible = false
