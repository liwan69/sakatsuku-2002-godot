class_name MainUI
extends CanvasLayer

## SEGA 創造球會特大號 2002 加強版 (Sakatsuku 2002 PC) — 原版風格全 3D 橫向介面
## 忠實還原原版銀藍金屬立體框、左側直列主選單、下方白底秘書對話窗、
## 右側浮動資料窗 (保留 60%~80% 全 3D 實時球場畫面)、原版六角能力圖與電視實況記分板。

const FONT_PATH: String = "res://assets/fonts/hk_arcade_bold.otf"
const SECRETARY_TEX_PATH: String = "res://assets/textures/secretary.jpg"
const COACH_TEX_PATH: String = "res://assets/textures/coach.jpg"

# 原版 SEGA 2002 銀藍金經典配色
const COL_SEGA_BLUE: Color = Color(0.05, 0.29, 0.66, 0.96)
const COL_SEGA_BLUE_HI: Color = Color(0.11, 0.44, 0.86, 0.98)
const COL_SEGA_NAVY: Color = Color(0.04, 0.14, 0.34, 0.95)
const COL_SEGA_SILVER: Color = Color(0.86, 0.92, 0.98, 1.0)
const COL_SEGA_CYAN_LINE: Color = Color(0.36, 0.72, 0.98, 1.0)
const COL_SHEET_BG: Color = Color(0.94, 0.97, 1.0, 0.93)
const COL_ROW_ALT: Color = Color(0.84, 0.91, 0.99, 0.94)
const COL_ROW_SEL: Color = Color(1.0, 0.93, 0.68, 0.98)
const COL_INK_DARK: Color = Color(0.04, 0.12, 0.25, 1.0)
const COL_INK_MUTED: Color = Color(0.24, 0.35, 0.50, 1.0)
const COL_SEGA_GOLD: Color = Color(1.0, 0.82, 0.18, 1.0)
const COL_SEGA_ORANGE: Color = Color(0.94, 0.48, 0.06, 1.0)
const COL_SEGA_ORANGE_HI: Color = Color(1.0, 0.58, 0.14, 1.0)
const COL_SEGA_GREEN: Color = Color(0.08, 0.62, 0.32, 1.0)
const COL_SEGA_RED: Color = Color(0.82, 0.16, 0.18, 1.0)

const KIT_PRESETS: Array = [
	{"name": "SEGA藍", "hex": "#0055cc"},
	{"name": "浦和紅", "hex": "#cc1e28"},
	{"name": "綠茵翠", "hex": "#0e8a45"},
	{"name": "磐田青", "hex": "#0088cc"},
	{"name": "柏太陽黃", "hex": "#e5a800"},
	{"name": "紫電藤", "hex": "#6a30a8"},
]

const MENU_DEFS: Array = [
	{"id": "hub", "jp": "ホーム", "label": "球會大本營", "cam": "hub"},
	{"id": "squad", "jp": "チーム", "label": "球隊・陣型", "cam": "formation"},
	{"id": "training", "jp": "練習", "label": "練習・留學", "cam": "training"},
	{"id": "scout", "jp": "移籍", "label": "球探・移籍", "cam": "hub"},
	{"id": "club", "jp": "経営", "label": "設施・經營", "cam": "stadium"},
	{"id": "league", "jp": "日程", "label": "日程・聯賽", "cam": "hub"},
]

const STAT_NAMES: Array[String] = ["進攻", "防守", "體能", "技術", "速度", "戰術"]

var state: GameState
var audio: AudioSFX
var world_3d: ClubWorld3D
var match_view: ClubWorld3D

var _font: Font
var _sec_tex: Texture2D
var _coach_tex: Texture2D

var _active_tab: String = "hub"
var _squad_subtab: String = "formation"
var _train_subtab: String = "menu"
var _club_subtab: String = "facilities"
var _league_subtab: String = "table"

var _selected_swap_idx: int = -1
var _selected_cam_mode: String = "hub"
var _in_match: bool = false
var _current_fixture: Dictionary = {}

# UI Root Layers
var _root: Control
var _title_layer: Control
var _hud_layer: Control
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

# Top Bar Controls
var _lbl_cal_year: Label
var _lbl_cal_month: Label
var _lbl_div_badge: Label
var _lbl_club_title: Label
var _lbl_funds: Label
var _lbl_fans: Label
var _lbl_power: Label
var _lbl_rank: Label
var _btn_sfx: Button
var _cam_btns: Dictionary = {}

# Left Vertical Menu & Next Match Card
var _menu_btns: Dictionary = {}
var _next_match_card: PanelContainer
var _lbl_next_comp: Label
var _lbl_next_opp: Label
var _lbl_next_pwr: Label

# Bottom Secretary Window & Advance Button
var _lbl_secretary_text: Label
var _btn_advance: Button

# Right Floating Sub-Screen Drawer (leaves 3D world live on left!)
var _drawer_panel: PanelContainer
var _lbl_drawer_title: Label
var _drawer_subtabs_box: HBoxContainer
var _drawer_scroll: ScrollContainer
var _drawer_body: VBoxContainer

# Match Broadcast HUD Controls
var _lbl_m_comp: Label
var _lbl_m_home: Label
var _lbl_m_away: Label
var _lbl_m_score: Label
var _lbl_m_clock: Label
var _m_home_swatch: ColorRect
var _m_away_swatch: ColorRect
var _lbl_m_comm_tag: Label
var _lbl_m_comm_text: Label
var _hikari_banner: PanelContainer
var _lbl_hikari_title: Label
var _lbl_hikari_sub: Label
var _hikari_timer: float = 0.0
var _m_speed_btns: Dictionary = {}
var _m_ment_btns: Dictionary = {}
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

	# 啟動即於背景呈現全 3D 球會全景！
	if world_3d != null:
		world_3d.sync_club_visuals(state)
		world_3d.set_camera_mode("hub")

	_show_title_screen()


func _process(delta: float) -> void:
	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.0 and _toast_panel != null:
			_toast_panel.visible = false
	if _hikari_timer > 0.0:
		_hikari_timer -= delta
		if _hikari_timer <= 0.0 and _hikari_banner != null:
			_hikari_banner.visible = false


func _load_assets() -> void:
	if ResourceLoader.exists(FONT_PATH):
		_font = load(FONT_PATH) as Font
	if ResourceLoader.exists(SECRETARY_TEX_PATH):
		_sec_tex = load(SECRETARY_TEX_PATH) as Texture2D
	if ResourceLoader.exists(COACH_TEX_PATH):
		_coach_tex = load(COACH_TEX_PATH) as Texture2D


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
	var left_pad: float = clampf(float(safe.position.x) * sx, 0.0, 56.0)
	var top_pad: float = clampf(float(safe.position.y) * sy, 0.0, 32.0)
	var right_pad: float = clampf(float(win_sz.x - (safe.position.x + safe.size.x)) * sx, 0.0, 56.0)
	var bot_pad: float = clampf(float(win_sz.y - (safe.position.y + safe.size.y)) * sy, 0.0, 28.0)
	_root.offset_left = left_pad
	_root.offset_top = top_pad
	_root.offset_right = -right_pad
	_root.offset_bottom = -bot_pad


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


# ==============================================================================
# SEGA 2002 銀藍立體風格工具函式
# ==============================================================================
func _make_bevel_box(
	bg: Color,
	border: Color = COL_SEGA_SILVER,
	border_w: int = 2,
	radius: int = 5,
	pad_x: int = 8,
	pad_y: int = 6
) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.border_width_left = border_w
	sb.border_width_top = border_w
	sb.border_width_right = border_w
	sb.border_width_bottom = border_w + 1
	sb.corner_radius_top_left = radius
	sb.corner_radius_top_right = radius
	sb.corner_radius_bottom_left = radius
	sb.corner_radius_bottom_right = radius
	sb.content_margin_left = pad_x
	sb.content_margin_right = pad_x
	sb.content_margin_top = pad_y
	sb.content_margin_bottom = pad_y
	sb.shadow_color = Color(0.0, 0.06, 0.18, 0.35)
	sb.shadow_size = 3
	sb.shadow_offset = Vector2(0, 2)
	return sb


func _style_sega_button(
	btn: Button,
	base_col: Color = COL_SEGA_BLUE,
	hover_col: Color = COL_SEGA_BLUE_HI,
	text_col: Color = Color.WHITE,
	border_col: Color = COL_SEGA_SILVER,
	font_sz: int = 14
) -> void:
	var sb_n: StyleBoxFlat = _make_bevel_box(base_col, border_col, 2, 5, 10, 6)
	var sb_h: StyleBoxFlat = _make_bevel_box(hover_col, COL_SEGA_GOLD, 2, 5, 10, 6)
	var sb_p: StyleBoxFlat = _make_bevel_box(base_col.darkened(0.22), COL_SEGA_GOLD, 2, 5, 10, 6)
	var sb_d: StyleBoxFlat = _make_bevel_box(Color(0.32, 0.38, 0.46, 0.72), Color(0.6, 0.66, 0.74, 0.7), 1, 5, 10, 6)
	btn.add_theme_stylebox_override("normal", sb_n)
	btn.add_theme_stylebox_override("hover", sb_h)
	btn.add_theme_stylebox_override("pressed", sb_p)
	btn.add_theme_stylebox_override("focus", sb_h)
	btn.add_theme_stylebox_override("disabled", sb_d)
	btn.add_theme_color_override("font_color", text_col)
	btn.add_theme_color_override("font_hover_color", Color.WHITE)
	btn.add_theme_color_override("font_pressed_color", COL_SEGA_GOLD)
	btn.add_theme_color_override("font_disabled_color", Color(0.82, 0.85, 0.90, 0.75))
	btn.add_theme_font_size_override("font_size", font_sz)


func _make_label(
	text_str: String,
	sz: int = 14,
	col: Color = COL_INK_DARK,
	align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT
) -> Label:
	var lbl: Label = Label.new()
	lbl.text = text_str
	lbl.horizontal_alignment = align
	lbl.add_theme_font_size_override("font_size", sz)
	lbl.add_theme_color_override("font_color", col)
	return lbl


func _make_pos_badge(pos: String) -> PanelContainer:
	var p: PanelContainer = PanelContainer.new()
	var c: Color = Color(0.10, 0.56, 0.28, 1.0)
	if pos == "GK":
		c = Color(0.86, 0.56, 0.04, 1.0)
	elif pos == "DF":
		c = Color(0.09, 0.40, 0.78, 1.0)
	elif pos == "FW":
		c = Color(0.80, 0.16, 0.18, 1.0)
	p.add_theme_stylebox_override("panel", _make_bevel_box(c, Color.WHITE, 1, 3, 5, 1))
	p.custom_minimum_size = Vector2(34, 22)
	var l: Label = _make_label(pos, 12, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	p.add_child(l)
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
		return Color(0.92, 0.16, 0.48, 1.0)
	elif v >= 78:
		return Color(0.88, 0.44, 0.02, 1.0)
	elif v >= 65:
		return Color(0.08, 0.56, 0.26, 1.0)
	elif v >= 50:
		return Color(0.10, 0.42, 0.78, 1.0)
	return Color(0.42, 0.48, 0.56, 1.0)


func _get_cond_arrow(cond: int) -> Dictionary:
	if cond >= 85:
		return {"txt": "▲▲ 絕好調", "col": Color(0.90, 0.28, 0.05, 1.0)}
	elif cond >= 65:
		return {"txt": "▲ 好調", "col": Color(0.08, 0.58, 0.24, 1.0)}
	elif cond >= 40:
		return {"txt": "● 普通", "col": Color(0.16, 0.44, 0.72, 1.0)}
	return {"txt": "▼ 不調", "col": Color(0.46, 0.26, 0.74, 1.0)}


func _play_sfx(name_key: String) -> void:
	if audio != null:
		audio.play(name_key)


func _show_toast(msg: String) -> void:
	if msg.strip_edges() == "":
		return
	if _toast_label != null and _toast_panel != null:
		_toast_label.text = msg
		_toast_panel.visible = true
		_toast_timer = 3.2


# ==============================================================================
# 建構全部 UI 圖層 (100% 透明底層，絕不遮擋背景全 3D 世界)
# ==============================================================================
func _build_all_layers() -> void:
	_build_title_layer()
	_build_hud_layer()
	_build_match_layer()
	_build_modal_and_toast()


func _build_title_layer() -> void:
	_title_layer = Control.new()
	_title_layer.name = "TitleLayer"
	_title_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_title_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_title_layer)

	# 左上原版 SEGA 2002 標題徽章 (右側建立球會，左側 55% 全開睇 3D 球場！)
	var logo_box: PanelContainer = PanelContainer.new()
	logo_box.set_anchors_preset(Control.PRESET_TOP_LEFT)
	logo_box.offset_left = 28
	logo_box.offset_top = 24
	logo_box.offset_right = 530
	logo_box.offset_bottom = 148
	logo_box.add_theme_stylebox_override("panel", _make_bevel_box(COL_SEGA_BLUE, COL_SEGA_SILVER, 3, 8, 16, 12))
	_title_layer.add_child(logo_box)

	var logo_vb: VBoxContainer = VBoxContainer.new()
	logo_vb.add_theme_constant_override("separation", 4)
	logo_box.add_child(logo_vb)
	logo_vb.add_child(_make_label("SEGA  J.LEAGUE  FULL 3D EDITION", 13, COL_SEGA_GOLD))
	logo_vb.add_child(_make_label("創造球會特大號 2002 加強版", 28, Color.WHITE))
	logo_vb.add_child(_make_label("實時全 3D 球會球場・22人立體賽事・原版經營介面", 13, Color(0.84, 0.94, 1.0, 1.0)))

	# 左下秘書迎賓氣泡
	var welcome_bar: PanelContainer = PanelContainer.new()
	welcome_bar.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	welcome_bar.offset_left = 28
	welcome_bar.offset_top = -124
	welcome_bar.offset_right = 680
	welcome_bar.offset_bottom = -22
	welcome_bar.add_theme_stylebox_override("panel", _make_bevel_box(COL_SHEET_BG, COL_SEGA_BLUE, 3, 6, 10, 8))
	_title_layer.add_child(welcome_bar)

	var w_hb: HBoxContainer = HBoxContainer.new()
	w_hb.add_theme_constant_override("separation", 12)
	welcome_bar.add_child(w_hb)

	if _sec_tex != null:
		var pic_frame: PanelContainer = PanelContainer.new()
		pic_frame.add_theme_stylebox_override("panel", _make_bevel_box(COL_SEGA_NAVY, COL_SEGA_GOLD, 2, 4, 2, 2))
		var tr: TextureRect = TextureRect.new()
		tr.texture = _sec_tex
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tr.custom_minimum_size = Vector2(72, 72)
		pic_frame.add_child(tr)
		w_hb.add_child(pic_frame)

	var w_vb: VBoxContainer = VBoxContainer.new()
	w_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	w_hb.add_child(w_vb)
	w_vb.add_child(_make_label("秘書 佐藤美咲", 13, COL_SEGA_BLUE))
	var w_txt: Label = _make_label(
		"歡迎就任球會代表！眼前就係我哋嘅 3D 主場同練習場。\n請喺右邊填寫球會名稱同王牌球員，一齊由 J2 殺上日本一！",
		14, COL_INK_DARK
	)
	w_txt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	w_vb.add_child(w_txt)

	# 右側原版銀藍「球會設立書」卡片
	var card: PanelContainer = PanelContainer.new()
	card.set_anchors_preset(Control.PRESET_RIGHT_WIDE)
	card.offset_left = -520
	card.offset_top = 24
	card.offset_right = -24
	card.offset_bottom = -22
	card.add_theme_stylebox_override("panel", _make_bevel_box(COL_SHEET_BG, COL_SEGA_SILVER, 3, 8, 0, 0))
	_title_layer.add_child(card)

	var card_vb: VBoxContainer = VBoxContainer.new()
	card_vb.add_theme_constant_override("separation", 0)
	card.add_child(card_vb)

	# 經典 SEGA 皇家藍標題欄
	var hdr: PanelContainer = PanelContainer.new()
	hdr.add_theme_stylebox_override("panel", _make_bevel_box(COL_SEGA_BLUE, COL_SEGA_CYAN_LINE, 1, 6, 14, 10))
	card_vb.add_child(hdr)
	hdr.add_child(_make_label("★ 新球會設立登記表 (CLUB CREATION)", 17, Color.WHITE))

	var body_sc: ScrollContainer = ScrollContainer.new()
	body_sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card_vb.add_child(body_sc)

	var body_pad: MarginContainer = MarginContainer.new()
	body_pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body_pad.add_theme_constant_override("margin_left", 16)
	body_pad.add_theme_constant_override("margin_right", 16)
	body_pad.add_theme_constant_override("margin_top", 12)
	body_pad.add_theme_constant_override("margin_bottom", 12)
	body_sc.add_child(body_pad)

	var form: VBoxContainer = VBoxContainer.new()
	form.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	form.add_theme_constant_override("separation", 8)
	body_pad.add_child(form)

	# 球會名 + 根據地
	var row1: HBoxContainer = HBoxContainer.new()
	row1.add_theme_constant_override("separation", 10)
	form.add_child(row1)

	var c1: VBoxContainer = VBoxContainer.new()
	c1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c1.add_child(_make_label("球會名稱", 13, COL_SEGA_BLUE))
	_inp_club_name = LineEdit.new()
	_inp_club_name.text = "九龍FC"
	_inp_club_name.add_theme_stylebox_override("normal", _make_bevel_box(Color.WHITE, COL_SEGA_BLUE, 1, 4, 8, 5))
	_inp_club_name.add_theme_color_override("font_color", COL_INK_DARK)
	c1.add_child(_inp_club_name)
	row1.add_child(c1)

	var c2: VBoxContainer = VBoxContainer.new()
	c2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c2.add_child(_make_label("主場根據地", 13, COL_SEGA_BLUE))
	_inp_hometown = LineEdit.new()
	_inp_hometown.text = "九龍城"
	_inp_hometown.add_theme_stylebox_override("normal", _make_bevel_box(Color.WHITE, COL_SEGA_BLUE, 1, 4, 8, 5))
	_inp_hometown.add_theme_color_override("font_color", COL_INK_DARK)
	c2.add_child(_inp_hometown)
	row1.add_child(c2)

	# 球衣主色 (點擊即實時變更背景 3D 球員球衣顏色！)
	form.add_child(_make_label("主場球衣顏色 (實時預覽 3D 球衣)", 13, COL_SEGA_BLUE))
	var kit_row: HBoxContainer = HBoxContainer.new()
	kit_row.add_theme_constant_override("separation", 6)
	form.add_child(kit_row)
	_kit_btns.clear()
	for kp: Variant in KIT_PRESETS:
		var kd: Dictionary = kp as Dictionary
		var hex_str: String = String(kd["hex"])
		var b: Button = Button.new()
		b.text = String(kd["name"])
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var col: Color = Color.html(hex_str)
		_style_sega_button(b, col, col.lightened(0.18), Color.WHITE, COL_SEGA_SILVER, 12)
		b.pressed.connect(func() -> void:
			_play_sfx("click")
			_selected_kit_hex = hex_str
			state.kit_color = Color.html(hex_str)
			if world_3d != null:
				world_3d.sync_club_visuals(state)
			_refresh_title_selection_styles()
		)
		kit_row.add_child(b)
		_kit_btns.append(b)

	# 分隔線
	var sep: ColorRect = ColorRect.new()
	sep.custom_minimum_size = Vector2(0, 2)
	sep.color = Color(0.68, 0.80, 0.94, 1.0)
	form.add_child(sep)

	# 原創核心球員 (創造球會經典 Edit Player)
	form.add_child(_make_label("原創核心球員 (自創王牌)", 13, COL_SEGA_BLUE))
	_inp_edit_name = LineEdit.new()
	_inp_edit_name.text = "陳浩南"
	_inp_edit_name.add_theme_stylebox_override("normal", _make_bevel_box(Color.WHITE, COL_SEGA_BLUE, 1, 4, 8, 5))
	_inp_edit_name.add_theme_color_override("font_color", COL_INK_DARK)
	form.add_child(_inp_edit_name)

	# 位置選擇
	form.add_child(_make_label("球員位置", 13, COL_SEGA_BLUE))
	var pos_row: HBoxContainer = HBoxContainer.new()
	pos_row.add_theme_constant_override("separation", 6)
	form.add_child(pos_row)
	_pos_btns.clear()
	for pos_k: String in ["FW", "MF", "DF", "GK"]:
		var pb: Button = Button.new()
		pb.text = pos_k
		pb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pb.pressed.connect(func() -> void:
			_play_sfx("click")
			_selected_edit_pos = pos_k
			_refresh_title_selection_styles()
		)
		pos_row.add_child(pb)
		_pos_btns.append(pb)

	# 成長類型
	form.add_child(_make_label("成長類型", 13, COL_SEGA_BLUE))
	var gr_row: HBoxContainer = HBoxContainer.new()
	gr_row.add_theme_constant_override("separation", 6)
	form.add_child(gr_row)
	_growth_btns.clear()
	for gr_k: String in ["早熟", "普通", "晚成", "超晚成"]:
		var gb: Button = Button.new()
		gb.text = gr_k
		gb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		gb.pressed.connect(func() -> void:
			_play_sfx("click")
			_selected_edit_growth = gr_k
			_refresh_title_selection_styles()
		)
		gr_row.add_child(gb)
		_growth_btns.append(gb)

	# 行動按鈕
	var spacer: Control = Control.new()
	spacer.custom_minimum_size = Vector2(0, 6)
	form.add_child(spacer)

	var btn_start: Button = Button.new()
	btn_start.text = "★ 球會設立！開始 J2 聯賽球季"
	btn_start.custom_minimum_size = Vector2(0, 48)
	_style_sega_button(btn_start, COL_SEGA_ORANGE, COL_SEGA_ORANGE_HI, Color.WHITE, COL_SEGA_GOLD, 17)
	btn_start.pressed.connect(_on_start_new_club)
	form.add_child(btn_start)

	_btn_load_save = Button.new()
	_btn_load_save.text = "讀取先前球會紀錄"
	_btn_load_save.custom_minimum_size = Vector2(0, 40)
	_style_sega_button(_btn_load_save, COL_SEGA_BLUE, COL_SEGA_BLUE_HI, Color.WHITE, COL_SEGA_SILVER, 14)
	_btn_load_save.pressed.connect(_on_load_saved_game)
	form.add_child(_btn_load_save)

	_refresh_title_selection_styles()


func _refresh_title_selection_styles() -> void:
	for i: int in range(_kit_btns.size()):
		var kd: Dictionary = KIT_PRESETS[i] as Dictionary
		var hex_str: String = String(kd["hex"])
		var col: Color = Color.html(hex_str)
		var border: Color = COL_SEGA_GOLD if hex_str == _selected_kit_hex else COL_SEGA_SILVER
		_style_sega_button(_kit_btns[i], col, col.lightened(0.18), Color.WHITE, border, 12)
	var pos_list: Array[String] = ["FW", "MF", "DF", "GK"]
	for i: int in range(_pos_btns.size()):
		var active: bool = pos_list[i] == _selected_edit_pos
		_style_sega_button(
			_pos_btns[i],
			COL_SEGA_ORANGE if active else COL_SEGA_BLUE,
			COL_SEGA_ORANGE_HI if active else COL_SEGA_BLUE_HI,
			Color.WHITE,
			COL_SEGA_GOLD if active else COL_SEGA_SILVER,
			13
		)
	var gr_list: Array[String] = ["早熟", "普通", "晚成", "超晚成"]
	for i: int in range(_growth_btns.size()):
		var active: bool = gr_list[i] == _selected_edit_growth
		_style_sega_button(
			_growth_btns[i],
			COL_SEGA_ORANGE if active else COL_SEGA_BLUE,
			COL_SEGA_ORANGE_HI if active else COL_SEGA_BLUE_HI,
			Color.WHITE,
			COL_SEGA_GOLD if active else COL_SEGA_SILVER,
			13
		)


func _show_title_screen() -> void:
	_title_layer.visible = true
	_hud_layer.visible = false
	_match_layer.visible = false
	_btn_load_save.visible = FileAccess.file_exists(GameState.SAVE_PATH)
	if world_3d != null:
		world_3d.set_camera_mode("hub")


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
	_enter_office_hud()
	_show_toast("球會「%s」正式成立！向 J1 進發！" % state.club_name)


func _on_load_saved_game() -> void:
	if state.load_from_disk():
		_play_sfx("coin")
		_enter_office_hud()
		_show_toast("已成功讀取球會紀錄：%s (%s)" % [state.club_name, state.get_date_text()])
	else:
		_play_sfx("fail")
		_show_toast("讀取存檔失敗，請建立新球會。")


# ==============================================================================
# 主辦公室原版 SEGA 2002 浮動 HUD (全 3D 球場時刻實時可見)
# ==============================================================================
func _build_hud_layer() -> void:
	_hud_layer = Control.new()
	_hud_layer.name = "HudLayer"
	_hud_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_hud_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_layer.visible = false
	_root.add_child(_hud_layer)

	# 1) 頂部原版銀藍日曆 + 球會狀態帶 (高度 56px)
	var top_bar: PanelContainer = PanelContainer.new()
	top_bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_bar.offset_left = 12
	top_bar.offset_top = 8
	top_bar.offset_right = -12
	top_bar.offset_bottom = 62
	top_bar.add_theme_stylebox_override("panel", _make_bevel_box(COL_SEGA_BLUE, COL_SEGA_SILVER, 2, 6, 10, 4))
	_hud_layer.add_child(top_bar)

	var top_hb: HBoxContainer = HBoxContainer.new()
	top_hb.add_theme_constant_override("separation", 10)
	top_bar.add_child(top_hb)

	# 原版白底藍框月曆牌
	var cal_box: PanelContainer = PanelContainer.new()
	cal_box.add_theme_stylebox_override("panel", _make_bevel_box(Color.WHITE, COL_SEGA_GOLD, 2, 4, 8, 2))
	top_hb.add_child(cal_box)
	var cal_hb: HBoxContainer = HBoxContainer.new()
	cal_hb.add_theme_constant_override("separation", 6)
	cal_box.add_child(cal_hb)
	_lbl_cal_year = _make_label("第1年", 14, COL_SEGA_BLUE)
	_lbl_cal_month = _make_label("1月前半", 15, COL_SEGA_RED)
	cal_hb.add_child(_lbl_cal_year)
	cal_hb.add_child(_lbl_cal_month)

	# J2/J1 聯賽徽章 + 球會名
	var div_box: PanelContainer = PanelContainer.new()
	div_box.add_theme_stylebox_override("panel", _make_bevel_box(COL_SEGA_GOLD, Color.WHITE, 1, 4, 7, 2))
	_lbl_div_badge = _make_label("J2", 14, COL_INK_DARK, HORIZONTAL_ALIGNMENT_CENTER)
	div_box.add_child(_lbl_div_badge)
	top_hb.add_child(div_box)

	_lbl_club_title = _make_label("九龍FC", 17, Color.WHITE)
	top_hb.add_child(_lbl_club_title)

	# 資金 / 球迷 / 戰力 / 排名膠囊
	_lbl_funds = _make_label("資金 3億5000萬円", 14, COL_SEGA_GOLD)
	_lbl_fans = _make_label("球迷 4500", 13, Color(0.85, 0.96, 1.0, 1.0))
	_lbl_power = _make_label("戰力 55", 13, Color(0.60, 1.0, 0.72, 1.0))
	_lbl_rank = _make_label("第1位", 14, Color.WHITE)
	top_hb.add_child(_lbl_funds)
	top_hb.add_child(_lbl_fans)
	top_hb.add_child(_lbl_power)
	top_hb.add_child(_lbl_rank)

	var top_sp: Control = Control.new()
	top_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_hb.add_child(top_sp)

	# 3D 鏡頭快速切換按鈕 (全景/練習/陣型/球場)
	var cam_defs: Array = [
		{"id": "hub", "label": "3D全景"},
		{"id": "training", "label": "練習場"},
		{"id": "formation", "label": "陣型"},
		{"id": "stadium", "label": "球場"},
	]
	_cam_btns.clear()
	for cd: Variant in cam_defs:
		var cdict: Dictionary = cd as Dictionary
		var cid: String = String(cdict["id"])
		var cb: Button = Button.new()
		cb.text = String(cdict["label"])
		_style_sega_button(cb, COL_SEGA_NAVY, COL_SEGA_BLUE_HI, Color.WHITE, COL_SEGA_CYAN_LINE, 12)
		cb.pressed.connect(func() -> void:
			_play_sfx("click")
			_set_3d_camera(cid)
		)
		top_hb.add_child(cb)
		_cam_btns[cid] = cb

	_btn_sfx = Button.new()
	_btn_sfx.text = "音效開"
	_style_sega_button(_btn_sfx, COL_SEGA_NAVY, COL_SEGA_BLUE_HI, Color.WHITE, COL_SEGA_SILVER, 12)
	_btn_sfx.pressed.connect(_on_toggle_sfx)
	top_hb.add_child(_btn_sfx)

	var btn_save: Button = Button.new()
	btn_save.text = "儲存"
	_style_sega_button(btn_save, COL_SEGA_GREEN, COL_SEGA_GREEN.lightened(0.16), Color.WHITE, COL_SEGA_SILVER, 12)
	btn_save.pressed.connect(_on_save_clicked)
	top_hb.add_child(btn_save)

	# 2) 原版左側直列主選單 (垂直貼左邊，高度適中，中間完全空出睇 3D 球場！)
	var left_dock: PanelContainer = PanelContainer.new()
	left_dock.set_anchors_preset(Control.PRESET_TOP_LEFT)
	left_dock.offset_left = 12
	left_dock.offset_top = 74
	left_dock.offset_right = 166
	left_dock.offset_bottom = 446
	left_dock.add_theme_stylebox_override("panel", _make_bevel_box(Color(0.05, 0.22, 0.52, 0.88), COL_SEGA_SILVER, 2, 6, 8, 8))
	_hud_layer.add_child(left_dock)

	var left_vb: VBoxContainer = VBoxContainer.new()
	left_vb.add_theme_constant_override("separation", 7)
	left_dock.add_child(left_vb)

	var menu_hdr: Label = _make_label("CLUB MENU", 12, COL_SEGA_GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	left_vb.add_child(menu_hdr)

	_menu_btns.clear()
	for md: Variant in MENU_DEFS:
		var mdict: Dictionary = md as Dictionary
		var mid: String = String(mdict["id"])
		var mb: Button = Button.new()
		mb.text = "%s\n%s" % [String(mdict["label"]), String(mdict["jp"])]
		mb.custom_minimum_size = Vector2(136, 50)
		_style_sega_button(mb, COL_SEGA_BLUE, COL_SEGA_BLUE_HI, Color.WHITE, COL_SEGA_SILVER, 13)
		mb.pressed.connect(func() -> void:
			_play_sfx("click")
			_switch_tab(mid)
		)
		left_vb.add_child(mb)
		_menu_btns[mid] = mb

	# 3) 右上浮動「次節賽程牌」(只在 hub 模式顯示，唔遮住 3D 球場正中)
	_next_match_card = PanelContainer.new()
	_next_match_card.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_next_match_card.offset_left = -270
	_next_match_card.offset_top = 74
	_next_match_card.offset_right = -12
	_next_match_card.offset_bottom = 176
	_next_match_card.add_theme_stylebox_override("panel", _make_bevel_box(COL_SHEET_BG, COL_SEGA_BLUE, 2, 6, 10, 8))
	_hud_layer.add_child(_next_match_card)

	var nm_vb: VBoxContainer = VBoxContainer.new()
	nm_vb.add_theme_constant_override("separation", 3)
	_next_match_card.add_child(nm_vb)
	_lbl_next_comp = _make_label("次節賽事・J2聯賽", 12, COL_SEGA_BLUE)
	_lbl_next_opp = _make_label("vs 札幌紅鷹 (主場)", 16, COL_INK_DARK)
	_lbl_next_pwr = _make_label("我方戰力 55  vs  對手 57", 13, COL_INK_MUTED)
	nm_vb.add_child(_lbl_next_comp)
	nm_vb.add_child(_lbl_next_opp)
	nm_vb.add_child(_lbl_next_pwr)

	# 4) 右側浮動原版銀藍資料窗 (點選球隊/練習/球探/設施/聯賽時彈出，左側全 3D 畫面持續運作！)
	_drawer_panel = PanelContainer.new()
	_drawer_panel.set_anchors_preset(Control.PRESET_RIGHT_WIDE)
	_drawer_panel.offset_left = -560
	_drawer_panel.offset_top = 72
	_drawer_panel.offset_right = -12
	_drawer_panel.offset_bottom = -114
	_drawer_panel.add_theme_stylebox_override("panel", _make_bevel_box(COL_SHEET_BG, COL_SEGA_SILVER, 3, 6, 0, 0))
	_drawer_panel.visible = false
	_hud_layer.add_child(_drawer_panel)

	var dr_vb: VBoxContainer = VBoxContainer.new()
	dr_vb.add_theme_constant_override("separation", 0)
	_drawer_panel.add_child(dr_vb)

	# 銀藍視窗頂部標題欄 + 關閉回 3D 大本營按鈕
	var dr_hdr: PanelContainer = PanelContainer.new()
	dr_hdr.add_theme_stylebox_override("panel", _make_bevel_box(COL_SEGA_BLUE, COL_SEGA_CYAN_LINE, 1, 5, 12, 7))
	dr_vb.add_child(dr_hdr)
	var dr_hdr_hb: HBoxContainer = HBoxContainer.new()
	dr_hdr.add_child(dr_hdr_hb)
	_lbl_drawer_title = _make_label("球隊陣型", 16, Color.WHITE)
	_lbl_drawer_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dr_hdr_hb.add_child(_lbl_drawer_title)
	var btn_close_dr: Button = Button.new()
	btn_close_dr.text = "返回 3D 全景"
	_style_sega_button(btn_close_dr, COL_SEGA_NAVY, COL_SEGA_ORANGE, Color.WHITE, COL_SEGA_SILVER, 12)
	btn_close_dr.pressed.connect(func() -> void:
		_play_sfx("click")
		_switch_tab("hub")
	)
	dr_hdr_hb.add_child(btn_close_dr)

	# 次分頁按鈕列
	var sub_wrap: PanelContainer = PanelContainer.new()
	sub_wrap.add_theme_stylebox_override("panel", _make_bevel_box(Color(0.82, 0.90, 0.98, 0.96), COL_SEGA_SILVER, 1, 0, 8, 5))
	dr_vb.add_child(sub_wrap)
	_drawer_subtabs_box = HBoxContainer.new()
	_drawer_subtabs_box.add_theme_constant_override("separation", 6)
	sub_wrap.add_child(_drawer_subtabs_box)

	# 資料滾動區
	_drawer_scroll = ScrollContainer.new()
	_drawer_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_drawer_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	dr_vb.add_child(_drawer_scroll)

	var dr_pad: MarginContainer = MarginContainer.new()
	dr_pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dr_pad.add_theme_constant_override("margin_left", 10)
	dr_pad.add_theme_constant_override("margin_right", 10)
	dr_pad.add_theme_constant_override("margin_top", 8)
	dr_pad.add_theme_constant_override("margin_bottom", 10)
	_drawer_scroll.add_child(dr_pad)

	_drawer_body = VBoxContainer.new()
	_drawer_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_drawer_body.add_theme_constant_override("separation", 8)
	dr_pad.add_child(_drawer_body)

	# 5) 底部原版秘書對話窗 + 右下 SEGA 橙金「日程進行 / 比賽開始！」大掣 (高度 96px)
	var bottom_bar: HBoxContainer = HBoxContainer.new()
	bottom_bar.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bottom_bar.offset_left = 12
	bottom_bar.offset_top = -104
	bottom_bar.offset_right = -12
	bottom_bar.offset_bottom = -8
	bottom_bar.add_theme_constant_override("separation", 10)
	bottom_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_layer.add_child(bottom_bar)

	var sec_panel: PanelContainer = PanelContainer.new()
	sec_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sec_panel.add_theme_stylebox_override("panel", _make_bevel_box(COL_SHEET_BG, COL_SEGA_BLUE, 3, 6, 8, 6))
	bottom_bar.add_child(sec_panel)

	var sec_hb: HBoxContainer = HBoxContainer.new()
	sec_hb.add_theme_constant_override("separation", 10)
	sec_panel.add_child(sec_hb)

	if _sec_tex != null:
		var pf: PanelContainer = PanelContainer.new()
		pf.add_theme_stylebox_override("panel", _make_bevel_box(COL_SEGA_NAVY, COL_SEGA_GOLD, 2, 4, 2, 2))
		var tr2: TextureRect = TextureRect.new()
		tr2.texture = _sec_tex
		tr2.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr2.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tr2.custom_minimum_size = Vector2(74, 74)
		pf.add_child(tr2)
		sec_hb.add_child(pf)

	var sec_vb: VBoxContainer = VBoxContainer.new()
	sec_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sec_vb.add_theme_constant_override("separation", 3)
	sec_hb.add_child(sec_vb)

	var sec_tag_row: HBoxContainer = HBoxContainer.new()
	var sec_name_pill: PanelContainer = PanelContainer.new()
	sec_name_pill.add_theme_stylebox_override("panel", _make_bevel_box(COL_SEGA_BLUE, COL_SEGA_CYAN_LINE, 1, 3, 8, 1))
	sec_name_pill.add_child(_make_label("秘書 佐藤美咲", 12, Color.WHITE))
	sec_tag_row.add_child(sec_name_pill)
	sec_vb.add_child(sec_tag_row)

	_lbl_secretary_text = _make_label("代表，今日練習狀態極佳！", 14, COL_INK_DARK)
	_lbl_secretary_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sec_vb.add_child(_lbl_secretary_text)

	_btn_advance = Button.new()
	_btn_advance.text = "▶ 日程進行\n次半月へ"
	_btn_advance.custom_minimum_size = Vector2(210, 92)
	_style_sega_button(_btn_advance, COL_SEGA_ORANGE, COL_SEGA_ORANGE_HI, Color.WHITE, COL_SEGA_GOLD, 18)
	_btn_advance.pressed.connect(_on_advance_or_match_clicked)
	bottom_bar.add_child(_btn_advance)


func _enter_office_hud() -> void:
	_title_layer.visible = false
	_match_layer.visible = false
	_hud_layer.visible = true
	_in_match = false
	_active_tab = "hub"
	if world_3d != null:
		world_3d.sync_club_visuals(state)
		world_3d.set_camera_mode("hub")
	_refresh_hud()


func _set_3d_camera(cam_mode: String) -> void:
	_selected_cam_mode = cam_mode
	if world_3d != null:
		world_3d.set_camera_mode(cam_mode)
	for cid: Variant in _cam_btns.keys():
		var cid_s: String = String(cid)
		var btn: Button = _cam_btns[cid] as Button
		var active: bool = cid_s == _selected_cam_mode
		_style_sega_button(
			btn,
			COL_SEGA_ORANGE if active else COL_SEGA_NAVY,
			COL_SEGA_ORANGE_HI if active else COL_SEGA_BLUE_HI,
			Color.WHITE,
			COL_SEGA_GOLD if active else COL_SEGA_CYAN_LINE,
			12
		)


func _switch_tab(tab_id: String) -> void:
	_active_tab = tab_id
	_selected_swap_idx = -1
	if world_3d != null:
		world_3d.set_formation_highlight(-1)

	for md: Variant in MENU_DEFS:
		var mdict: Dictionary = md as Dictionary
		if String(mdict["id"]) == tab_id:
			_set_3d_camera(String(mdict["cam"]))
			break
	_refresh_hud()


func _refresh_hud() -> void:
	if state == null:
		return
	_lbl_cal_year.text = "第%d年" % state.year
	_lbl_cal_month.text = "%d月%s" % [state.month, "前半" if state.half == 0 else "後半"]
	_lbl_div_badge.text = state.division
	_lbl_club_title.text = state.club_name
	_lbl_funds.text = "資金 %s" % GameState.format_yen(state.funds)
	_lbl_fans.text = "支持者 %d人" % state.fans
	_lbl_power.text = "戰力 %d" % state.get_team_power()
	_lbl_rank.text = "%s 第%d位" % [state.division, state.get_player_rank()]

	# 更新左側選單亮起狀態
	for mid: Variant in _menu_btns.keys():
		var mid_s: String = String(mid)
		var mb: Button = _menu_btns[mid] as Button
		var active: bool = mid_s == _active_tab
		_style_sega_button(
			mb,
			COL_SEGA_ORANGE if active else COL_SEGA_BLUE,
			COL_SEGA_ORANGE_HI if active else COL_SEGA_BLUE_HI,
			Color.WHITE,
			COL_SEGA_GOLD if active else COL_SEGA_SILVER,
			13
		)

	# 秘書對話
	var sec_msg: String = state.secretary_msg
	if sec_msg.strip_edges() == "":
		sec_msg = "代表，目前球會運作順利！可以透過左側選單調整陣型、安排練習或興建 3D 球場設施。"
	_lbl_secretary_text.text = sec_msg

	# 檢查當期或下場賽程
	var cur_fix: Dictionary = state.get_current_fixture()
	var next_fix: Dictionary = cur_fix if not cur_fix.is_empty() else state.get_next_fixture()
	if not next_fix.is_empty():
		var ha_txt: String = "主場" if bool(next_fix.get("is_home", true)) else "客場"
		_lbl_next_comp.text = "今期試合・%s" % String(next_fix.get("comp", "聯賽")) if not cur_fix.is_empty() else "次節賽事・%s (%d月%s)" % [
			String(next_fix.get("comp", "聯賽")),
			int(next_fix.get("month", state.month)),
			"前半" if int(next_fix.get("half", 0)) == 0 else "後半",
		]
		_lbl_next_opp.text = "vs %s (%s)" % [String(next_fix.get("opp_name", "對手")), ha_txt]
		_lbl_next_pwr.text = "我方戰力 %d  vs  對手 %d" % [state.get_team_power(), int(next_fix.get("opp_power", 55))]
	else:
		_lbl_next_comp.text = "球季尾聲・整備期"
		_lbl_next_opp.text = "本季所有賽事已完成"
		_lbl_next_pwr.text = "準備迎接年度結算與新球季"

	# 推進按鈕 / 開始比賽按鈕
	if not cur_fix.is_empty():
		_btn_advance.text = "★ 比賽開始！\nvs %s" % String(cur_fix.get("opp_name", "對手"))
		_style_sega_button(_btn_advance, COL_SEGA_RED, Color(0.96, 0.24, 0.22, 1.0), Color.WHITE, COL_SEGA_GOLD, 16)
	else:
		_btn_advance.text = "▶ 日程進行\n進入下半月" if state.half == 0 else "▶ 日程進行\n進入下個月"
		_style_sega_button(_btn_advance, COL_SEGA_ORANGE, COL_SEGA_ORANGE_HI, Color.WHITE, COL_SEGA_GOLD, 16)

	# 控制右側浮動視窗顯示 (hub 模式隱藏視窗，全開 3D 球場！)
	_next_match_card.visible = (_active_tab == "hub")
	_drawer_panel.visible = (_active_tab != "hub")
	if _active_tab != "hub":
		_rebuild_drawer_content()

	# 同步 3D 球場設施與球員外觀
	if world_3d != null and not _in_match:
		world_3d.sync_club_visuals(state)


func _clear_container(c: Node) -> void:
	for ch: Node in c.get_children():
		ch.queue_free()


func _add_subtab_buttons(defs: Array, current_id: String, on_pick: Callable) -> void:
	_clear_container(_drawer_subtabs_box)
	for d: Variant in defs:
		var dd: Dictionary = d as Dictionary
		var sid: String = String(dd["id"])
		var b: Button = Button.new()
		b.text = String(dd["label"])
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var active: bool = sid == current_id
		_style_sega_button(
			b,
			COL_SEGA_ORANGE if active else COL_SEGA_BLUE,
			COL_SEGA_ORANGE_HI if active else COL_SEGA_BLUE_HI,
			Color.WHITE,
			COL_SEGA_GOLD if active else COL_SEGA_SILVER,
			13
		)
		b.pressed.connect(func() -> void:
			_play_sfx("click")
			on_pick.call(sid)
		)
		_drawer_subtabs_box.add_child(b)


func _rebuild_drawer_content() -> void:
	_clear_container(_drawer_body)
	match _active_tab:
		"squad":
			_lbl_drawer_title.text = "球隊管理・3D 陣型連攜 (TEAM)"
			_add_subtab_buttons([
				{"id": "formation", "label": "3D 陣型・戰術"},
				{"id": "roster", "label": "全隊名單 (%d人)" % state.squad.size()},
			], _squad_subtab, func(sid: String) -> void:
				_squad_subtab = sid
				_rebuild_drawer_content()
			)
			if _squad_subtab == "formation":
				_build_squad_formation_view()
			else:
				_build_squad_roster_view()
		"training":
			_lbl_drawer_title.text = "練習場・海外留學・集訓營 (TRAINING)"
			_add_subtab_buttons([
				{"id": "menu", "label": "日常練習"},
				{"id": "study", "label": "海外留學"},
				{"id": "camp", "label": "季前集訓營"},
			], _train_subtab, func(sid: String) -> void:
				_train_subtab = sid
				_rebuild_drawer_content()
			)
			if _train_subtab == "menu":
				_build_training_menu_view()
			elif _train_subtab == "study":
				_build_study_abroad_view()
			else:
				_build_camp_view()
		"scout":
			_lbl_drawer_title.text = "球探部・移籍名單 (TRANSFER & SCOUT)"
			_clear_container(_drawer_subtabs_box)
			_drawer_subtabs_box.add_child(_make_label("簽約採用原版「轉會費＋多年年薪一次付清」三回合交涉制", 12, COL_SEGA_BLUE))
			_build_scout_view()
		"club":
			_lbl_drawer_title.text = "球會設施擴建・經營財務 (MANAGEMENT)"
			_add_subtab_buttons([
				{"id": "facilities", "label": "3D 設施擴建"},
				{"id": "sponsor", "label": "贊助與票價"},
				{"id": "ledger", "label": "財務帳簿"},
			], _club_subtab, func(sid: String) -> void:
				_club_subtab = sid
				_rebuild_drawer_content()
			)
			if _club_subtab == "facilities":
				_build_facilities_view()
			elif _club_subtab == "sponsor":
				_build_sponsor_ticket_view()
			else:
				_build_ledger_view()
		"league":
			_lbl_drawer_title.text = "聯賽順位・賽程・榮譽室 (LEAGUE)"
			_add_subtab_buttons([
				{"id": "table", "label": "%s 積分榜" % state.division},
				{"id": "schedule", "label": "球季賽程"},
				{"id": "scorers", "label": "射手榜・榮譽"},
			], _league_subtab, func(sid: String) -> void:
				_league_subtab = sid
				_rebuild_drawer_content()
			)
			if _league_subtab == "table":
				_build_league_table_view()
			elif _league_subtab == "schedule":
				_build_schedule_view()
			else:
				_build_scorers_trophies_view()


# ==============================================================================
# 1) 球隊・3D 陣型連攜介面
# ==============================================================================
func _build_squad_formation_view() -> void:
	# 提示：左側 3D 球場正實時展示 11 名先發及紅白連攜光線！
	var tip_box: PanelContainer = PanelContainer.new()
	tip_box.add_theme_stylebox_override("panel", _make_bevel_box(COL_ROW_ALT, COL_SEGA_BLUE, 1, 4, 8, 6))
	tip_box.add_child(_make_label(
		"左側 3D 球場正實時顯示正選陣型與連攜光線 (紅=黃金連攜 / 白=良好 / 黃=普通)！\n點選兩名球員即可互換位置，點擊「詳情」查看六角雷達圖。",
		12, COL_INK_DARK
	))
	_drawer_body.add_child(tip_box)

	# 陣型切換 + 一鍵最強正選
	var f_row: HBoxContainer = HBoxContainer.new()
	f_row.add_theme_constant_override("separation", 5)
	_drawer_body.add_child(f_row)
	for fk: String in ["4-4-2", "3-5-2", "4-3-3", "4-5-1"]:
		var fb: Button = Button.new()
		fb.text = fk
		fb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var active: bool = state.formation == fk
		_style_sega_button(
			fb,
			COL_SEGA_ORANGE if active else COL_SEGA_BLUE,
			COL_SEGA_ORANGE_HI if active else COL_SEGA_BLUE_HI,
			Color.WHITE,
			COL_SEGA_GOLD if active else COL_SEGA_SILVER,
			13
		)
		fb.pressed.connect(func() -> void:
			_play_sfx("click")
			state.formation = fk
			if world_3d != null:
				world_3d.sync_club_visuals(state)
			_refresh_hud()
		)
		f_row.add_child(fb)

	var btn_auto: Button = Button.new()
	btn_auto.text = "自動最強正選"
	_style_sega_button(btn_auto, COL_SEGA_GREEN, COL_SEGA_GREEN.lightened(0.15), Color.WHITE, COL_SEGA_SILVER, 12)
	btn_auto.pressed.connect(func() -> void:
		_play_sfx("coin")
		state.auto_pick_best_xi()
		_selected_swap_idx = -1
		if world_3d != null:
			world_3d.sync_club_visuals(state)
		_refresh_hud()
		_show_toast("已依能力與狀態自動排定最強正選 11 人！")
	)
	f_row.add_child(btn_auto)

	# 戰術心態 + 逼搶
	var tac_row: HBoxContainer = HBoxContainer.new()
	tac_row.add_theme_constant_override("separation", 6)
	_drawer_body.add_child(tac_row)
	tac_row.add_child(_make_label("戰術：", 13, COL_SEGA_BLUE))
	for md: Variant in [
		{"k": "attack", "t": "全力進攻"},
		{"k": "balanced", "t": "攻守平衡"},
		{"k": "defend", "t": "穩守反擊"},
	]:
		var mdict: Dictionary = md as Dictionary
		var mk: String = String(mdict["k"])
		var mb: Button = Button.new()
		mb.text = String(mdict["t"])
		mb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var act: bool = state.mentality == mk
		_style_sega_button(mb, COL_SEGA_ORANGE if act else COL_SEGA_NAVY, COL_SEGA_BLUE_HI, Color.WHITE, COL_SEGA_SILVER, 12)
		mb.pressed.connect(func() -> void:
			_play_sfx("click")
			state.mentality = mk
			_rebuild_drawer_content()
		)
		tac_row.add_child(mb)

	# 團隊戰力與連攜摘要
	_drawer_body.add_child(_make_label(
		"正選戰力: %d   |   團隊平均連攜: %.1f" % [state.get_team_power(), state.get_avg_starter_chem()],
		13, COL_SEGA_BLUE
	))

	# 正選 11 人列表 + 後備名單 (點擊互換)
	var slots: Array = GameState.FORMATIONS.get(state.formation, GameState.FORMATIONS["4-4-2"]) as Array
	for i: int in range(state.squad.size()):
		if i == 0:
			_drawer_body.add_child(_make_label("【正選 11 人 (STARTING XI)】", 13, COL_SEGA_BLUE))
		elif i == 11:
			_drawer_body.add_child(_make_label("【後備席 (SUBSTITUTES)】", 13, COL_SEGA_BLUE))

		var p: Dictionary = state.squad[i]
		var slot_role: String = String((slots[i] as Dictionary)["role"]) if i < 11 and i < slots.size() else "SUB"
		var is_sel: bool = (i == _selected_swap_idx)
		var row_bg: Color = COL_ROW_SEL if is_sel else (COL_SHEET_BG if i % 2 == 0 else COL_ROW_ALT)
		var row_panel: PanelContainer = PanelContainer.new()
		row_panel.add_theme_stylebox_override("panel", _make_bevel_box(row_bg, COL_SEGA_ORANGE if is_sel else Color(0.68, 0.78, 0.90, 1.0), 2 if is_sel else 1, 4, 6, 4))
		_drawer_body.add_child(row_panel)

		var hb: HBoxContainer = HBoxContainer.new()
		hb.add_theme_constant_override("separation", 6)
		row_panel.add_child(hb)

		var idx_lbl: Label = _make_label("%02d" % (i + 1) if i < 11 else "後備", 12, COL_SEGA_BLUE if i < 11 else COL_INK_MUTED)
		idx_lbl.custom_minimum_size = Vector2(30, 0)
		hb.add_child(idx_lbl)
		hb.add_child(_make_pos_badge(String(p["pos"])))

		var status_tag: String = ""
		if int(p.get("study_left", 0)) > 0:
			status_tag = " [留學]"
		elif int(p.get("injured_left", 0)) > 0:
			status_tag = " [傷%d]" % int(p["injured_left"])
		elif i < 11 and String(p["pos"]) != slot_role:
			status_tag = " [客串%s]" % slot_role

		var name_lbl: Label = _make_label("%s%s" % [String(p["name"]), status_tag], 14, COL_INK_DARK)
		name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hb.add_child(name_lbl)

		var ovr: int = GameState.calc_overall(p)
		var ovr_lbl: Label = _make_label("總%d" % ovr, 13, _get_rank_color(ovr))
		ovr_lbl.custom_minimum_size = Vector2(44, 0)
		hb.add_child(ovr_lbl)

		var cond_d: Dictionary = _get_cond_arrow(int(p.get("cond", 70)))
		var cond_lbl: Label = _make_label(String(cond_d["txt"]).substr(0, 2), 12, cond_d["col"] as Color)
		cond_lbl.custom_minimum_size = Vector2(26, 0)
		hb.add_child(cond_lbl)

		var fat_lbl: Label = _make_label("疲%d" % int(p.get("fatigue", 0)), 12, COL_SEGA_RED if int(p.get("fatigue", 0)) >= 60 else COL_INK_MUTED)
		fat_lbl.custom_minimum_size = Vector2(38, 0)
		hb.add_child(fat_lbl)

		var btn_swap: Button = Button.new()
		btn_swap.text = "取消" if is_sel else ("換位" if _selected_swap_idx != -1 else "選取")
		_style_sega_button(btn_swap, COL_SEGA_ORANGE if is_sel or _selected_swap_idx != -1 else COL_SEGA_BLUE, COL_SEGA_BLUE_HI, Color.WHITE, COL_SEGA_SILVER, 12)
		var cap_i: int = i
		btn_swap.pressed.connect(func() -> void:
			_play_sfx("click")
			if _selected_swap_idx == -1:
				_selected_swap_idx = cap_i
				if world_3d != null:
					world_3d.set_formation_highlight(cap_i if cap_i < 11 else -1)
			elif _selected_swap_idx == cap_i:
				_selected_swap_idx = -1
				if world_3d != null:
					world_3d.set_formation_highlight(-1)
			else:
				state.swap_squad(_selected_swap_idx, cap_i)
				_selected_swap_idx = -1
				if world_3d != null:
					world_3d.set_formation_highlight(-1)
					world_3d.sync_club_visuals(state)
				_show_toast("已交換陣容位置！")
			_refresh_hud()
		)
		hb.add_child(btn_swap)

		var btn_info: Button = Button.new()
		btn_info.text = "詳情"
		_style_sega_button(btn_info, COL_SEGA_NAVY, COL_SEGA_BLUE_HI, Color.WHITE, COL_SEGA_SILVER, 12)
		var cap_p: Dictionary = p
		btn_info.pressed.connect(func() -> void:
			_play_sfx("click")
			_open_player_detail_modal(cap_p)
		)
		hb.add_child(btn_info)


func _build_squad_roster_view() -> void:
	for i: int in range(state.squad.size()):
		var p: Dictionary = state.squad[i]
		var ovr: int = GameState.calc_overall(p)
		var panel: PanelContainer = PanelContainer.new()
		panel.add_theme_stylebox_override("panel", _make_bevel_box(COL_SHEET_BG if i % 2 == 0 else COL_ROW_ALT, Color(0.66, 0.78, 0.92, 1.0), 1, 4, 8, 6))
		_drawer_body.add_child(panel)

		var hb: HBoxContainer = HBoxContainer.new()
		hb.add_theme_constant_override("separation", 8)
		panel.add_child(hb)

		hb.add_child(_make_pos_badge(String(p["pos"])))
		var info_vb: VBoxContainer = VBoxContainer.new()
		info_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hb.add_child(info_vb)
		info_vb.add_child(_make_label("%s (%d歲・%s・%s)" % [String(p["name"]), int(p["age"]), String(p["growth"]), String(p["style"])], 14, COL_INK_DARK))
		info_vb.add_child(_make_label("總評 %d | 年薪 %s | 餘約 %d年 | 入球%d 助攻%d" % [
			ovr,
			GameState.format_yen(int(p["salary"])),
			int(p["contract_years"]),
			int(p.get("goals", 0)),
			int(p.get("assists", 0)),
		], 12, COL_INK_MUTED))

		var btn_card: Button = Button.new()
		btn_card.text = "能力表"
		_style_sega_button(btn_card, COL_SEGA_BLUE, COL_SEGA_BLUE_HI, Color.WHITE, COL_SEGA_SILVER, 12)
		var cap_p: Dictionary = p
		btn_card.pressed.connect(func() -> void:
			_play_sfx("click")
			_open_player_detail_modal(cap_p)
		)
		hb.add_child(btn_card)


# ==============================================================================
# 2) 練習・海外留學・集訓營
# ==============================================================================
func _build_training_menu_view() -> void:
	# 教練頭像提示
	var coach_box: PanelContainer = PanelContainer.new()
	coach_box.add_theme_stylebox_override("panel", _make_bevel_box(COL_ROW_ALT, COL_SEGA_BLUE, 2, 5, 8, 6))
	_drawer_body.add_child(coach_box)
	var chb: HBoxContainer = HBoxContainer.new()
	chb.add_theme_constant_override("separation", 10)
	coach_box.add_child(chb)
	if _coach_tex != null:
		var tr: TextureRect = TextureRect.new()
		tr.texture = _coach_tex
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tr.custom_minimum_size = Vector2(56, 56)
		chb.add_child(tr)
	var clbl: Label = _make_label("主教練指導：左邊 3D 練習場正進行實時訓練！請選擇本半月的全隊訓練方針。", 13, COL_INK_DARK)
	clbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	clbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chb.add_child(clbl)

	var menus: Array = [
		{"id": "balanced", "name": "均衡綜合練習", "desc": "均衡提升各項能力，疲勞累積適中，最適合長期球季。"},
		{"id": "attack", "name": "射門進攻特訓", "desc": "重點強化前鋒與中場之「進攻」「技術」「速度」。"},
		{"id": "defense", "name": "組織防守特訓", "desc": "重點強化防線與門將之「防守」「戰術」站位。"},
		{"id": "physical", "name": "魔鬼體能衝刺", "desc": "大幅鍛鍊「體能」「速度」，但疲勞累積較高。"},
		{"id": "rest", "name": "完全休養調整", "desc": "大幅消除全隊疲勞並提升比賽狀態箭頭。"},
	]
	for m: Variant in menus:
		var md: Dictionary = m as Dictionary
		var mid: String = String(md["id"])
		var active: bool = (state.training_menu == mid)
		var card: PanelContainer = PanelContainer.new()
		card.add_theme_stylebox_override("panel", _make_bevel_box(COL_ROW_SEL if active else COL_SHEET_BG, COL_SEGA_ORANGE if active else COL_SEGA_BLUE, 2 if active else 1, 5, 10, 8))
		_drawer_body.add_child(card)
		var hb: HBoxContainer = HBoxContainer.new()
		hb.add_theme_constant_override("separation", 8)
		card.add_child(hb)

		var vb: VBoxContainer = VBoxContainer.new()
		vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vb.add_child(_make_label("%s%s" % [String(md["name"]), "  [執行中]" if active else ""], 15, COL_SEGA_BLUE if not active else COL_SEGA_ORANGE))
		var dl: Label = _make_label(String(md["desc"]), 12, COL_INK_MUTED)
		dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		vb.add_child(dl)
		hb.add_child(vb)

		var btn: Button = Button.new()
		btn.text = "已設定" if active else "採用"
		btn.disabled = active
		_style_sega_button(btn, COL_SEGA_BLUE, COL_SEGA_BLUE_HI, Color.WHITE, COL_SEGA_SILVER, 13)
		btn.pressed.connect(func() -> void:
			_play_sfx("click")
			state.training_menu = mid
			_show_toast("全隊訓練方針已變更為：%s" % String(md["name"]))
			_rebuild_drawer_content()
		)
		hb.add_child(btn)


func _build_study_abroad_view() -> void:
	_drawer_body.add_child(_make_label("派遣 28 歲以下球員前往海外名門留學半年 (12個半月)，突破能力上限！", 12, COL_SEGA_BLUE))

	# 正在留學中的球員
	for p: Dictionary in state.squad:
		if int(p.get("study_left", 0)) > 0:
			var sp: PanelContainer = PanelContainer.new()
			sp.add_theme_stylebox_override("panel", _make_bevel_box(COL_ROW_SEL, COL_SEGA_ORANGE, 2, 5, 10, 6))
			sp.add_child(_make_label("★ 留學進行中：%s 前往 %s (尚餘 %d 個半月)" % [String(p["name"]), String(p["study_dest"]), int(p["study_left"])], 13, COL_INK_DARK))
			_drawer_body.add_child(sp)

	for d: Variant in GameState.STUDY_DESTS:
		var dd: Dictionary = d as Dictionary
		var card: PanelContainer = PanelContainer.new()
		card.add_theme_stylebox_override("panel", _make_bevel_box(COL_SHEET_BG, COL_SEGA_BLUE, 1, 5, 10, 8))
		_drawer_body.add_child(card)

		var vb: VBoxContainer = VBoxContainer.new()
		vb.add_theme_constant_override("separation", 4)
		card.add_child(vb)
		var hdr_hb: HBoxContainer = HBoxContainer.new()
		vb.add_child(hdr_hb)
		var nl: Label = _make_label(String(dd["name"]), 15, COL_SEGA_BLUE)
		nl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hdr_hb.add_child(nl)
		hdr_hb.add_child(_make_label("費用 %s" % GameState.format_yen(int(dd["cost"])), 14, COL_SEGA_ORANGE))

		var b_arr: Array = dd["bonus"] as Array
		vb.add_child(_make_label("成長加成：攻+%d 守+%d 體+%d 技+%d 速+%d 戰+%d" % [
			int(b_arr[0]), int(b_arr[1]), int(b_arr[2]), int(b_arr[3]), int(b_arr[4]), int(b_arr[5])
		], 12, COL_SEGA_GREEN))
		var dsc: Label = _make_label(String(dd["desc"]), 12, COL_INK_MUTED)
		dsc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		vb.add_child(dsc)

		var btn_send: Button = Button.new()
		btn_send.text = "選擇球員出發留學"
		_style_sega_button(btn_send, COL_SEGA_BLUE, COL_SEGA_BLUE_HI, Color.WHITE, COL_SEGA_SILVER, 13)
		var cap_id: String = String(dd["id"])
		var cap_name: String = String(dd["name"])
		btn_send.pressed.connect(func() -> void:
			_play_sfx("click")
			_open_study_picker_modal(cap_id, cap_name)
		)
		vb.add_child(btn_send)


func _open_study_picker_modal(dest_id: String, dest_name: String) -> void:
	var vb: VBoxContainer = _open_modal("派遣留學：%s — 請選擇球員" % dest_name, 520, 440)
	for p: Dictionary in state.squad:
		if int(p.get("study_left", 0)) > 0 or int(p.get("injured_left", 0)) > 0 or int(p["age"]) >= 29:
			continue
		var hb: HBoxContainer = HBoxContainer.new()
		hb.add_theme_constant_override("separation", 8)
		vb.add_child(hb)
		hb.add_child(_make_pos_badge(String(p["pos"])))
		var l: Label = _make_label("%s (%d歲・總評%d・%s)" % [String(p["name"]), int(p["age"]), GameState.calc_overall(p), String(p["growth"])], 14, COL_INK_DARK)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hb.add_child(l)
		var b: Button = Button.new()
		b.text = "派遣"
		_style_sega_button(b, COL_SEGA_ORANGE, COL_SEGA_ORANGE_HI, Color.WHITE, COL_SEGA_GOLD, 12)
		var pid: int = int(p["id"])
		b.pressed.connect(func() -> void:
			var res: Dictionary = state.send_study_abroad(pid, dest_id)
			if bool(res.get("ok", false)):
				_play_sfx("coin")
			else:
				_play_sfx("fail")
			_close_modal()
			_show_toast(String(res.get("msg", "")))
			_refresh_hud()
		)
		hb.add_child(b)


func _build_camp_view() -> void:
	var can_camp: bool = (state.month == 1 or state.month == 7) and state.camp_done_month != state.month
	var info: PanelContainer = PanelContainer.new()
	info.add_theme_stylebox_override("panel", _make_bevel_box(COL_ROW_SEL if can_camp else COL_ROW_ALT, COL_SEGA_ORANGE if can_camp else COL_SEGA_BLUE, 2, 5, 10, 8))
	info.add_child(_make_label(
		"★ 1月 / 7月 集訓營現正開放！全隊能力與連攜大幅飆升！" if can_camp else "集訓營僅於每年 1 月與 7 月開放 (目前為第 %d 月)。" % state.month,
		13, COL_INK_DARK
	))
	_drawer_body.add_child(info)

	for c: Variant in GameState.CAMPS_DEF:
		var cd: Dictionary = c as Dictionary
		var card: PanelContainer = PanelContainer.new()
		card.add_theme_stylebox_override("panel", _make_bevel_box(COL_SHEET_BG, COL_SEGA_BLUE, 1, 5, 10, 8))
		_drawer_body.add_child(card)
		var vb: VBoxContainer = VBoxContainer.new()
		vb.add_theme_constant_override("separation", 4)
		card.add_child(vb)

		var hb: HBoxContainer = HBoxContainer.new()
		vb.add_child(hb)
		var nl: Label = _make_label(String(cd["name"]), 15, COL_SEGA_BLUE)
		nl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hb.add_child(nl)
		hb.add_child(_make_label("費用 %s" % GameState.format_yen(int(cd["cost"])), 14, COL_SEGA_ORANGE))

		var dsc: Label = _make_label("%s (連攜 +%d / 疲勞 +%d)" % [String(cd["desc"]), int(cd["chem_bonus"]), int(cd["fatigue"])], 12, COL_INK_MUTED)
		dsc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		vb.add_child(dsc)

		var btn: Button = Button.new()
		btn.text = "舉辦集訓營！"
		btn.disabled = not can_camp
		_style_sega_button(btn, COL_SEGA_ORANGE, COL_SEGA_ORANGE_HI, Color.WHITE, COL_SEGA_GOLD, 13)
		var cid: String = String(cd["id"])
		btn.pressed.connect(func() -> void:
			var res: Dictionary = state.run_camp(cid)
			if bool(res.get("ok", false)):
				_play_sfx("hikari")
			else:
				_play_sfx("fail")
			_show_toast(String(res.get("msg", "")))
			_refresh_hud()
		)
		vb.add_child(btn)


# ==============================================================================
# 3) 球探部・移籍名單與三回合一次付清交涉
# ==============================================================================
func _build_scout_view() -> void:
	# 球探合約欄
	var cur_scout: Dictionary = GameState.SCOUTS_DEF[clampi(state.scout_level - 1, 0, 2)] as Dictionary
	var sc_box: PanelContainer = PanelContainer.new()
	sc_box.add_theme_stylebox_override("panel", _make_bevel_box(COL_ROW_ALT, COL_SEGA_BLUE, 2, 5, 10, 8))
	_drawer_body.add_child(sc_box)
	var sc_vb: VBoxContainer = VBoxContainer.new()
	sc_vb.add_theme_constant_override("separation", 6)
	sc_box.add_child(sc_vb)
	sc_vb.add_child(_make_label("現任球探：Lv.%d %s" % [state.scout_level, String(cur_scout["name"])], 15, COL_SEGA_BLUE))
	sc_vb.add_child(_make_label(String(cur_scout["desc"]), 12, COL_INK_MUTED))

	var btn_hb: HBoxContainer = HBoxContainer.new()
	btn_hb.add_theme_constant_override("separation", 6)
	sc_vb.add_child(btn_hb)

	var btn_ref: Button = Button.new()
	btn_ref.text = "球探搜索 (%s)" % GameState.format_yen(int(cur_scout["refresh_cost"]))
	btn_ref.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_sega_button(btn_ref, COL_SEGA_ORANGE, COL_SEGA_ORANGE_HI, Color.WHITE, COL_SEGA_GOLD, 13)
	btn_ref.pressed.connect(func() -> void:
		var res: Dictionary = state.refresh_scout_list(true)
		_play_sfx("coin" if bool(res.get("ok", false)) else "fail")
		_show_toast(String(res.get("msg", "")))
		_refresh_hud()
	)
	btn_hb.add_child(btn_ref)

	if state.scout_level < 3:
		var next_sc: Dictionary = GameState.SCOUTS_DEF[state.scout_level] as Dictionary
		var btn_up: Button = Button.new()
		btn_up.text = "聘請 %s (%s)" % [String(next_sc["name"]), GameState.format_yen(int(next_sc["hire_cost"]))]
		_style_sega_button(btn_up, COL_SEGA_GREEN, COL_SEGA_GREEN.lightened(0.15), Color.WHITE, COL_SEGA_SILVER, 12)
		var next_lv: int = state.scout_level + 1
		btn_up.pressed.connect(func() -> void:
			var res: Dictionary = state.hire_scout(next_lv)
			_play_sfx("hikari" if bool(res.get("ok", false)) else "fail")
			_show_toast(String(res.get("msg", "")))
			_refresh_hud()
		)
		btn_hb.add_child(btn_up)

	# 候選移籍名單
	_drawer_body.add_child(_make_label("【球探推薦移籍名單 (%d人)】" % state.scout_list.size(), 14, COL_SEGA_BLUE))
	for i: int in range(state.scout_list.size()):
		var sp: Dictionary = state.scout_list[i]
		var ovr: int = GameState.calc_overall(sp)
		var comment_d: Dictionary = GameState.get_sega_comment(ovr)
		var card: PanelContainer = PanelContainer.new()
		card.add_theme_stylebox_override("panel", _make_bevel_box(COL_SHEET_BG if i % 2 == 0 else COL_ROW_ALT, COL_SEGA_GOLD if int(sp.get("tier", 1)) >= 3 else Color(0.65, 0.78, 0.92, 1.0), 2 if int(sp.get("tier", 1)) >= 3 else 1, 5, 8, 6))
		_drawer_body.add_child(card)

		var vb: VBoxContainer = VBoxContainer.new()
		vb.add_theme_constant_override("separation", 4)
		card.add_child(vb)

		var top_hb: HBoxContainer = HBoxContainer.new()
		top_hb.add_theme_constant_override("separation", 6)
		vb.add_child(top_hb)
		top_hb.add_child(_make_pos_badge(String(sp["pos"])))
		var n_lbl: Label = _make_label("%s (%s・%d歲・%s)" % [String(sp["name"]), String(sp["nat"]), int(sp["age"]), String(sp["growth"])], 14, COL_INK_DARK)
		n_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		top_hb.add_child(n_lbl)
		top_hb.add_child(_make_label("總評 %d (%s)" % [ovr, _get_rank_letter(ovr)], 14, _get_rank_color(ovr)))

		vb.add_child(_make_label("「%s」" % String(comment_d["text"]), 12, COL_SEGA_BLUE))

		var bot_hb: HBoxContainer = HBoxContainer.new()
		bot_hb.add_theme_constant_override("separation", 8)
		vb.add_child(bot_hb)
		var fee_l: Label = _make_label("轉會費 %s | 期待年薪 %s" % [
			GameState.format_yen(int(sp["transfer_fee"])),
			GameState.format_yen(int(sp["salary"])),
		], 12, COL_INK_MUTED)
		fee_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bot_hb.add_child(fee_l)

		var btn_neg: Button = Button.new()
		btn_neg.text = "開始交涉！"
		_style_sega_button(btn_neg, COL_SEGA_ORANGE, COL_SEGA_ORANGE_HI, Color.WHITE, COL_SEGA_GOLD, 12)
		var cap_sp: Dictionary = sp
		btn_neg.pressed.connect(func() -> void:
			_play_sfx("click")
			_open_negotiation_modal(cap_sp, false)
		)
		bot_hb.add_child(btn_neg)


# ==============================================================================
# 4) 設施擴建 (實時 3D 球場升級)・贊助・帳簿
# ==============================================================================
func _build_facilities_view() -> void:
	var note: PanelContainer = PanelContainer.new()
	note.add_theme_stylebox_override("panel", _make_bevel_box(COL_ROW_ALT, COL_SEGA_BLUE, 1, 4, 8, 6))
	note.add_child(_make_label("★ 擴建「主場球場」「球場草皮」「球會大樓」時，左側 3D 建築會即時實景升級！", 12, COL_INK_DARK))
	_drawer_body.add_child(note)

	for f: Variant in GameState.FACILITIES_DEF:
		var fd: Dictionary = f as Dictionary
		var fkey: String = String(fd["key"])
		var cur_lv: int = int(state.facilities.get(fkey, 0))
		var levels: Array = fd["levels"] as Array
		var costs: Array = fd["costs"] as Array
		var max_lv: int = levels.size() - 1

		var card: PanelContainer = PanelContainer.new()
		card.add_theme_stylebox_override("panel", _make_bevel_box(COL_SHEET_BG, COL_SEGA_BLUE, 1, 5, 10, 8))
		_drawer_body.add_child(card)

		var hb: HBoxContainer = HBoxContainer.new()
		hb.add_theme_constant_override("separation", 8)
		card.add_child(hb)

		var vb: VBoxContainer = VBoxContainer.new()
		vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vb.add_child(_make_label("%s  Lv.%d/%d — %s" % [String(fd["name"]), cur_lv, max_lv, String(levels[cur_lv])], 14, COL_SEGA_BLUE))
		var dl: Label = _make_label(String(fd["desc"]), 12, COL_INK_MUTED)
		dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		vb.add_child(dl)
		if cur_lv < max_lv:
			vb.add_child(_make_label("下一階段：%s" % String(levels[cur_lv + 1]), 12, COL_SEGA_GREEN))
		hb.add_child(vb)

		var btn: Button = Button.new()
		if cur_lv >= max_lv:
			btn.text = "已達最高"
			btn.disabled = true
			_style_sega_button(btn, COL_SEGA_NAVY, COL_SEGA_NAVY, Color.WHITE, COL_SEGA_SILVER, 12)
		else:
			var next_cost: int = int(costs[cur_lv + 1])
			btn.text = "擴建\n%s" % GameState.format_yen(next_cost)
			_style_sega_button(btn, COL_SEGA_ORANGE, COL_SEGA_ORANGE_HI, Color.WHITE, COL_SEGA_GOLD, 12)
			btn.pressed.connect(func() -> void:
				var res: Dictionary = state.upgrade_facility(fkey)
				if bool(res.get("ok", false)):
					_play_sfx("hikari")
					if world_3d != null:
						world_3d.sync_club_visuals(state)
				else:
					_play_sfx("fail")
				_show_toast(String(res.get("msg", "")))
				_refresh_hud()
			)
		hb.add_child(btn)


func _build_sponsor_ticket_view() -> void:
	# 票價設定
	var tk_card: PanelContainer = PanelContainer.new()
	tk_card.add_theme_stylebox_override("panel", _make_bevel_box(COL_ROW_ALT, COL_SEGA_BLUE, 2, 5, 10, 8))
	_drawer_body.add_child(tk_card)
	var tk_vb: VBoxContainer = VBoxContainer.new()
	tk_vb.add_theme_constant_override("separation", 6)
	tk_card.add_child(tk_vb)
	tk_vb.add_child(_make_label("主場門票定價：%d 円 (球場上限 %d 人)" % [state.ticket_price, state.get_stadium_capacity()], 14, COL_SEGA_BLUE))
	var tk_row: HBoxContainer = HBoxContainer.new()
	tk_row.add_theme_constant_override("separation", 6)
	tk_vb.add_child(tk_row)
	for pr: int in [1500, 2200, 3000, 3800]:
		var b: Button = Button.new()
		b.text = "%d円" % pr
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var act: bool = state.ticket_price == pr
		_style_sega_button(b, COL_SEGA_ORANGE if act else COL_SEGA_BLUE, COL_SEGA_BLUE_HI, Color.WHITE, COL_SEGA_SILVER, 13)
		var cap_pr: int = pr
		b.pressed.connect(func() -> void:
			_play_sfx("click")
			state.ticket_price = cap_pr
			_show_toast("主場門票已調整為 %d 円。" % cap_pr)
			_rebuild_drawer_content()
		)
		tk_row.add_child(b)

	# 贊助商合約
	_drawer_body.add_child(_make_label("【球會主贊助商】", 14, COL_SEGA_BLUE))
	for s: Variant in GameState.SPONSORS_DEF:
		var sd: Dictionary = s as Dictionary
		var sid: String = String(sd["id"])
		var is_cur: bool = String(state.sponsor.get("id", "")) == sid
		var locked: bool = String(sd["min_div"]) == "J1" and state.division != "J1"
		var card: PanelContainer = PanelContainer.new()
		card.add_theme_stylebox_override("panel", _make_bevel_box(COL_ROW_SEL if is_cur else COL_SHEET_BG, COL_SEGA_ORANGE if is_cur else COL_SEGA_BLUE, 1, 5, 10, 8))
		_drawer_body.add_child(card)
		var hb: HBoxContainer = HBoxContainer.new()
		card.add_child(hb)
		var vb: VBoxContainer = VBoxContainer.new()
		vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vb.add_child(_make_label("%s [%s專屬]%s" % [String(sd["name"]), String(sd["min_div"]), " (簽約中)" if is_cur else ""], 14, COL_INK_DARK))
		vb.add_child(_make_label("年度贊助 %s | 勝場獎金 %s" % [GameState.format_yen(int(sd["annual"])), GameState.format_yen(int(sd["win_bonus"]))], 12, COL_SEGA_GREEN))
		hb.add_child(vb)
		var btn: Button = Button.new()
		btn.text = "合約中" if is_cur else ("限J1" if locked else "簽約")
		btn.disabled = is_cur or locked
		_style_sega_button(btn, COL_SEGA_BLUE, COL_SEGA_BLUE_HI, Color.WHITE, COL_SEGA_SILVER, 12)
		btn.pressed.connect(func() -> void:
			var res: Dictionary = state.switch_sponsor(sid)
			_play_sfx("coin" if bool(res.get("ok", false)) else "fail")
			_show_toast(String(res.get("msg", "")))
			_refresh_hud()
		)
		hb.add_child(btn)


func _build_ledger_view() -> void:
	_drawer_body.add_child(_make_label("最新球會收支帳簿 (目前資金：%s)" % GameState.format_yen(state.funds), 14, COL_SEGA_BLUE))
	if state.ledger.is_empty():
		_drawer_body.add_child(_make_label("尚無收支紀錄。", 13, COL_INK_MUTED))
		return
	var start_idx: int = maxi(0, state.ledger.size() - 20)
	for i: int in range(state.ledger.size() - 1, start_idx - 1, -1):
		var item: Dictionary = state.ledger[i]
		var amt: int = int(item.get("amount", 0))
		var row: PanelContainer = PanelContainer.new()
		row.add_theme_stylebox_override("panel", _make_bevel_box(COL_SHEET_BG if i % 2 == 0 else COL_ROW_ALT, Color(0.7, 0.8, 0.92, 1.0), 1, 3, 8, 4))
		_drawer_body.add_child(row)
		var hb: HBoxContainer = HBoxContainer.new()
		row.add_child(hb)
		var d_lbl: Label = _make_label("%s  %s" % [String(item.get("date", "")), String(item.get("desc", ""))], 12, COL_INK_DARK)
		d_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hb.add_child(d_lbl)
		var a_lbl: Label = _make_label(("%+" if amt > 0 else "") + GameState.format_yen(amt), 13, COL_SEGA_GREEN if amt >= 0 else COL_SEGA_RED)
		hb.add_child(a_lbl)


# ==============================================================================
# 5) 聯賽積分榜・賽程・射手榜榮譽
# ==============================================================================
func _build_league_table_view() -> void:
	var table: Array[Dictionary] = state.get_sorted_table()
	var hdr: PanelContainer = PanelContainer.new()
	hdr.add_theme_stylebox_override("panel", _make_bevel_box(COL_SEGA_BLUE, COL_SEGA_CYAN_LINE, 1, 3, 8, 4))
	_drawer_body.add_child(hdr)
	hdr.add_child(_make_label("名次  球會名稱              賽  勝  和  負  得失  積分", 12, Color.WHITE))

	for i: int in range(table.size()):
		var row_d: Dictionary = table[i]
		var is_me: bool = String(row_d["id"]) == "player"
		var bg: Color = COL_ROW_SEL if is_me else (COL_SHEET_BG if i % 2 == 0 else COL_ROW_ALT)
		var border: Color = COL_SEGA_ORANGE if is_me else (COL_SEGA_GREEN if i < 2 else Color(0.7, 0.8, 0.92, 1.0))
		var p: PanelContainer = PanelContainer.new()
		p.add_theme_stylebox_override("panel", _make_bevel_box(bg, border, 2 if is_me else 1, 3, 8, 4))
		_drawer_body.add_child(p)
		var hb: HBoxContainer = HBoxContainer.new()
		hb.add_theme_constant_override("separation", 6)
		p.add_child(hb)

		var rk: Label = _make_label("%02d" % (i + 1), 13, COL_SEGA_ORANGE if i == 0 else (COL_SEGA_GREEN if i == 1 else COL_INK_DARK))
		rk.custom_minimum_size = Vector2(26, 0)
		hb.add_child(rk)

		var nm: Label = _make_label(String(row_d["name"]), 13, COL_SEGA_BLUE if is_me else COL_INK_DARK)
		nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hb.add_child(nm)

		var gd: int = int(row_d["gf"]) - int(row_d["ga"])
		var stat_l: Label = _make_label("%2d  %2d  %2d  %2d  %+3d  %3d分" % [
			int(row_d["p"]), int(row_d["w"]), int(row_d["d"]), int(row_d["l"]), gd, int(row_d["pts"])
		], 12, COL_INK_DARK)
		hb.add_child(stat_l)


func _build_schedule_view() -> void:
	for i: int in range(state.fixtures.size()):
		var f: Dictionary = state.fixtures[i]
		var played: bool = bool(f.get("played", false))
		var is_cur: bool = (not played and int(f["month"]) == state.month and int(f["half"]) == state.half)
		var bg: Color = COL_ROW_SEL if is_cur else (COL_SHEET_BG if i % 2 == 0 else COL_ROW_ALT)
		var p: PanelContainer = PanelContainer.new()
		p.add_theme_stylebox_override("panel", _make_bevel_box(bg, COL_SEGA_ORANGE if is_cur else Color(0.7, 0.8, 0.92, 1.0), 2 if is_cur else 1, 4, 8, 5))
		_drawer_body.add_child(p)
		var hb: HBoxContainer = HBoxContainer.new()
		hb.add_theme_constant_override("separation", 8)
		p.add_child(hb)

		var dt: String = "%d月%s" % [int(f["month"]), "前半" if int(f["half"]) == 0 else "後半"]
		var ha: String = "主" if bool(f.get("is_home", true)) else "客"
		var l1: Label = _make_label("%s [%s] vs %s (%s)" % [dt, String(f["comp"]), String(f["opp_name"]), ha], 13, COL_INK_DARK)
		l1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hb.add_child(l1)

		if played:
			var mg: int = int(f.get("my_goals", 0))
			var og: int = int(f.get("opp_goals", 0))
			var col: Color = COL_SEGA_GREEN if mg > og else (COL_SEGA_RED if mg < og else COL_SEGA_BLUE)
			hb.add_child(_make_label("%d - %d" % [mg, og], 14, col))
		elif is_cur:
			hb.add_child(_make_label("★ 本期開賽", 13, COL_SEGA_RED))
		else:
			hb.add_child(_make_label("戰力 %d" % int(f.get("opp_power", 55)), 12, COL_INK_MUTED))


func _build_scorers_trophies_view() -> void:
	_drawer_body.add_child(_make_label("【球會榮譽獎盃櫃】", 14, COL_SEGA_BLUE))
	if state.trophies.is_empty():
		_drawer_body.add_child(_make_label("尚未奪得冠軍獎盃，目標衝擊 J2 冠軍與聯賽盃！", 12, COL_INK_MUTED))
	else:
		for tr_s: String in state.trophies:
			var tp: PanelContainer = PanelContainer.new()
			tp.add_theme_stylebox_override("panel", _make_bevel_box(COL_ROW_SEL, COL_SEGA_GOLD, 2, 4, 8, 5))
			tp.add_child(_make_label("★ %s" % tr_s, 14, COL_INK_DARK))
			_drawer_body.add_child(tp)

	_drawer_body.add_child(_make_label("【隊內進球與助攻榜】", 14, COL_SEGA_BLUE))
	var sorted_sq: Array[Dictionary] = state.squad.duplicate()
	sorted_sq.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var ga: int = int(a.get("goals", 0)) * 10 + int(a.get("assists", 0))
		var gb: int = int(b.get("goals", 0)) * 10 + int(b.get("assists", 0))
		return ga > gb
	)
	for i: int in range(mini(10, sorted_sq.size())):
		var p: Dictionary = sorted_sq[i]
		var row: PanelContainer = PanelContainer.new()
		row.add_theme_stylebox_override("panel", _make_bevel_box(COL_SHEET_BG if i % 2 == 0 else COL_ROW_ALT, Color(0.7, 0.8, 0.92, 1.0), 1, 3, 8, 4))
		_drawer_body.add_child(row)
		var hb: HBoxContainer = HBoxContainer.new()
		row.add_child(hb)
		hb.add_child(_make_pos_badge(String(p["pos"])))
		var nl: Label = _make_label(" %s" % String(p["name"]), 13, COL_INK_DARK)
		nl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hb.add_child(nl)
		hb.add_child(_make_label("入球 %d  |  助攻 %d" % [int(p.get("goals", 0)), int(p.get("assists", 0))], 13, COL_SEGA_BLUE))


# ==============================================================================
# 原版球員能力詳細卡片 (六角雷達圖 + 經典橫條能力棒 + 爆柱金框 + 續約/解約)
# ==============================================================================
func _open_player_detail_modal(p: Dictionary) -> void:
	var ovr: int = GameState.calc_overall(p)
	var vb: VBoxContainer = _open_modal("球員能力表 — %s (%s)" % [String(p["name"]), String(p["pos"])], 620, 490)

	var top_hb: HBoxContainer = HBoxContainer.new()
	top_hb.add_theme_constant_override("separation", 14)
	vb.add_child(top_hb)

	# 左側：經典六角雷達圖 + 評語
	var left_vb: VBoxContainer = VBoxContainer.new()
	left_vb.add_theme_constant_override("separation", 6)
	top_hb.add_child(left_vb)

	var radar: RadarChartControl = RadarChartControl.new()
	radar.custom_minimum_size = Vector2(210, 195)
	radar.set_stats(p.get("stats", [50, 50, 50, 50, 50, 50]) as Array)
	left_vb.add_child(radar)

	var cmt: Dictionary = GameState.get_sega_comment(ovr)
	var cmt_box: PanelContainer = PanelContainer.new()
	cmt_box.add_theme_stylebox_override("panel", _make_bevel_box(COL_SEGA_NAVY, COL_SEGA_CYAN_LINE, 1, 4, 8, 6))
	var cmt_l: Label = _make_label("總評 %d (%s)\n%s" % [ovr, _get_rank_letter(ovr), String(cmt["text"])], 12, COL_SEGA_GOLD)
	cmt_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cmt_l.custom_minimum_size = Vector2(200, 0)
	cmt_box.add_child(cmt_l)
	left_vb.add_child(cmt_box)

	# 右側：基本資料 + 原版橫向能力棒 (90+ 金色爆柱！)
	var right_vb: VBoxContainer = VBoxContainer.new()
	right_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_vb.add_theme_constant_override("separation", 6)
	top_hb.add_child(right_vb)

	var cond_d: Dictionary = _get_cond_arrow(int(p.get("cond", 70)))
	right_vb.add_child(_make_label(
		"%s  |  %d歲  |  %s  |  性格：%s" % [String(p["nat"]), int(p["age"]), String(p["growth"]), String(p["personality"])],
		13, COL_INK_DARK
	))
	right_vb.add_child(_make_label(
		"球風：%s  |  狀態：%s  |  疲勞：%d" % [String(p["style"]), String(cond_d["txt"]), int(p.get("fatigue", 0))],
		13, cond_d["col"] as Color
	))
	right_vb.add_child(_make_label(
		"年薪：%s  |  餘約：%d年  |  本季 %d球 %d助" % [
			GameState.format_yen(int(p["salary"])),
			int(p["contract_years"]),
			int(p.get("goals", 0)),
			int(p.get("assists", 0)),
		],
		13, COL_SEGA_BLUE
	))

	var st: Array = p.get("stats", [50, 50, 50, 50, 50, 50]) as Array
	var cp: Array = p.get("cap", [80, 80, 80, 80, 80, 80]) as Array
	for k: int in range(6):
		var val: int = int(st[k])
		var cap_v: int = int(cp[k])
		var bar_hb: HBoxContainer = HBoxContainer.new()
		bar_hb.add_theme_constant_override("separation", 6)
		right_vb.add_child(bar_hb)

		var lbl_n: Label = _make_label(STAT_NAMES[k], 13, COL_INK_DARK)
		lbl_n.custom_minimum_size = Vector2(36, 0)
		bar_hb.add_child(lbl_n)

		var rk_l: Label = _make_label(_get_rank_letter(val), 13, _get_rank_color(val))
		rk_l.custom_minimum_size = Vector2(18, 0)
		bar_hb.add_child(rk_l)

		var pb: ProgressBar = ProgressBar.new()
		pb.min_value = 0
		pb.max_value = 100
		pb.value = val
		pb.show_percentage = false
		pb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pb.custom_minimum_size = Vector2(0, 16)
		var fill_col: Color = COL_SEGA_GOLD if val >= 90 else (COL_SEGA_ORANGE if val >= 78 else COL_SEGA_GREEN)
		pb.add_theme_stylebox_override("background", _make_bevel_box(Color(0.80, 0.87, 0.95, 1.0), COL_SEGA_BLUE, 1, 3, 0, 0))
		pb.add_theme_stylebox_override("fill", _make_bevel_box(fill_col, Color.WHITE, 1, 3, 0, 0))
		bar_hb.add_child(pb)

		var num_l: Label = _make_label("%2d/%2d%s" % [val, cap_v, "★" if val >= 90 else ""], 12, COL_INK_DARK)
		num_l.custom_minimum_size = Vector2(56, 0)
		bar_hb.add_child(num_l)

	# 續約 / 解約按鈕
	var act_hb: HBoxContainer = HBoxContainer.new()
	act_hb.add_theme_constant_override("separation", 10)
	vb.add_child(act_hb)

	var btn_renew: Button = Button.new()
	btn_renew.text = "合約續約交涉"
	btn_renew.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_sega_button(btn_renew, COL_SEGA_ORANGE, COL_SEGA_ORANGE_HI, Color.WHITE, COL_SEGA_GOLD, 14)
	btn_renew.pressed.connect(func() -> void:
		_play_sfx("click")
		_open_negotiation_modal(p, true)
	)
	act_hb.add_child(btn_renew)

	var btn_rel: Button = Button.new()
	btn_rel.text = "釋出解約"
	_style_sega_button(btn_rel, COL_SEGA_RED, COL_SEGA_RED.lightened(0.15), Color.WHITE, COL_SEGA_SILVER, 14)
	var pid: int = int(p["id"])
	btn_rel.pressed.connect(func() -> void:
		if state.release_player(pid):
			_play_sfx("click")
			_close_modal()
			_show_toast("已與球員完成解約。")
			_refresh_hud()
		else:
			_play_sfx("fail")
			_show_toast("一線隊人數不得少於 %d 人！" % GameState.MIN_SQUAD_SIZE)
	)
	act_hb.add_child(btn_rel)


# ==============================================================================
# 原版三回合一次付清移籍／續約交涉視窗
# ==============================================================================
func _open_negotiation_modal(p: Dictionary, is_renewal: bool) -> void:
	_neg_player = p
	_neg_is_renewal = is_renewal
	_neg_round = 1
	_neg_offer_salary = int(p.get("salary", 1200))
	_neg_years = 2
	_render_negotiation_modal("請提出合約條件，一次付清轉會費及合約年期總年薪。")


func _render_negotiation_modal(reply_msg: String) -> void:
	var title_txt: String = "續約交涉 — %s (第 %d/3 回合)" if _neg_is_renewal else "移籍交涉 — %s (第 %d/3 回合)"
	var vb: VBoxContainer = _open_modal(title_txt % [String(_neg_player["name"]), _neg_round], 540, 400)

	var transfer_fee: int = 0 if _neg_is_renewal else int(_neg_player.get("transfer_fee", 0))
	var total_cost: int = transfer_fee + _neg_offer_salary * _neg_years

	var info_box: PanelContainer = PanelContainer.new()
	info_box.add_theme_stylebox_override("panel", _make_bevel_box(COL_ROW_ALT, COL_SEGA_BLUE, 2, 5, 10, 8))
	var info_l: Label = _make_label(
		"%s (%s・%d歲・總評%d)\n「%s」" % [
			String(_neg_player["name"]), String(_neg_player["pos"]),
			int(_neg_player["age"]), GameState.calc_overall(_neg_player), reply_msg
		],
		14, COL_INK_DARK
	)
	info_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_box.add_child(info_l)
	vb.add_child(info_box)

	# 年薪調整列
	var sal_hb: HBoxContainer = HBoxContainer.new()
	sal_hb.add_theme_constant_override("separation", 6)
	vb.add_child(sal_hb)
	sal_hb.add_child(_make_label("提出年薪：", 14, COL_SEGA_BLUE))
	var sal_val_lbl: Label = _make_label(GameState.format_yen(_neg_offer_salary), 16, COL_SEGA_ORANGE)
	sal_val_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sal_hb.add_child(sal_val_lbl)
	for delta_s: int in [-300, -100, 100, 300, 800]:
		var sb: Button = Button.new()
		sb.text = "%+d萬" % delta_s
		_style_sega_button(sb, COL_SEGA_BLUE, COL_SEGA_BLUE_HI, Color.WHITE, COL_SEGA_SILVER, 12)
		var cap_d: int = delta_s
		sb.pressed.connect(func() -> void:
			_play_sfx("click")
			_neg_offer_salary = maxi(200, _neg_offer_salary + cap_d)
			_render_negotiation_modal(reply_msg)
		)
		sal_hb.add_child(sb)

	# 合約年期
	var yr_hb: HBoxContainer = HBoxContainer.new()
	yr_hb.add_theme_constant_override("separation", 6)
	vb.add_child(yr_hb)
	yr_hb.add_child(_make_label("合約年期：", 14, COL_SEGA_BLUE))
	for y_opt: int in [1, 2, 3, 4, 5]:
		var yb: Button = Button.new()
		yb.text = "%d年" % y_opt
		yb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var act: bool = _neg_years == y_opt
		_style_sega_button(yb, COL_SEGA_ORANGE if act else COL_SEGA_BLUE, COL_SEGA_BLUE_HI, Color.WHITE, COL_SEGA_SILVER, 13)
		var cap_y: int = y_opt
		yb.pressed.connect(func() -> void:
			_play_sfx("click")
			_neg_years = cap_y
			_render_negotiation_modal(reply_msg)
		)
		yr_hb.add_child(yb)

	# 總支出明細
	var sum_box: PanelContainer = PanelContainer.new()
	sum_box.add_theme_stylebox_override("panel", _make_bevel_box(COL_ROW_SEL, COL_SEGA_GOLD, 2, 4, 10, 8))
	sum_box.add_child(_make_label(
		"轉會費 %s ＋ %d年年薪 %s ＝ 一次付清總額 %s\n球會現有資金：%s" % [
			GameState.format_yen(transfer_fee),
			_neg_years,
			GameState.format_yen(_neg_offer_salary * _neg_years),
			GameState.format_yen(total_cost),
			GameState.format_yen(state.funds),
		],
		13, COL_SEGA_RED if total_cost > state.funds else COL_INK_DARK
	))
	vb.add_child(sum_box)

	var btn_offer: Button = Button.new()
	btn_offer.text = "★ 正式提出報價！"
	btn_offer.custom_minimum_size = Vector2(0, 44)
	_style_sega_button(btn_offer, COL_SEGA_ORANGE, COL_SEGA_ORANGE_HI, Color.WHITE, COL_SEGA_GOLD, 16)
	btn_offer.pressed.connect(func() -> void:
		var res: Dictionary = state.negotiate_offer(_neg_player, _neg_is_renewal, _neg_offer_salary, _neg_years, _neg_round)
		var st_str: String = String(res.get("status", "failed"))
		var r_msg: String = String(res.get("msg", ""))
		if st_str == "signed":
			_play_sfx("hikari")
			_close_modal()
			_show_toast(r_msg)
			_refresh_hud()
		elif st_str == "counter":
			_play_sfx("click")
			_neg_round += 1
			_neg_offer_salary = int(res.get("counter_salary", _neg_offer_salary + 100))
			_render_negotiation_modal(r_msg)
		elif st_str == "insufficient":
			_play_sfx("fail")
			_render_negotiation_modal(r_msg)
		else:
			_play_sfx("fail")
			_close_modal()
			_show_toast(r_msg)
			_refresh_hud()
	)
	vb.add_child(btn_offer)


# ==============================================================================
# 日程推進 / 進入全 3D 電視實況比賽
# ==============================================================================
func _on_advance_or_match_clicked() -> void:
	var cur_fix: Dictionary = state.get_current_fixture()
	if not cur_fix.is_empty():
		_play_sfx("whistle")
		_start_full3d_match(cur_fix)
		return

	_play_sfx("click")
	var adv: Dictionary = state.advance_half_month()
	var toast_txt: String = String(adv.get("toast", ""))
	if toast_txt != "":
		_show_toast(toast_txt)
	if bool(adv.get("year_ended", false)):
		_open_year_end_modal(adv.get("year_summary", {}) as Dictionary)
	_refresh_hud()


func _open_year_end_modal(summary: Dictionary) -> void:
	var vb: VBoxContainer = _open_modal("★ 年度球季結算報告", 520, 360)
	var lines: Array[String] = []
	lines.append("球季結束：第 %d 年 (%s 第 %d 位)" % [
		int(summary.get("finished_year", state.year - 1)),
		String(summary.get("old_div", state.division)),
		int(summary.get("final_rank", 1)),
	])
	if bool(summary.get("promoted", false)):
		lines.append("★ 恭喜成功升班 J1 頂級聯賽！★")
	if bool(summary.get("champion", false)):
		lines.append("★ 稱霸聯賽勇奪冠軍獎盃！★")
	if bool(summary.get("relegated", false)):
		lines.append("本季遺憾降班至 J2 聯賽，捲土重來！")
	lines.append("年度贊助商入帳：%s" % GameState.format_yen(int(summary.get("sponsor_income", 0))))
	var notes: Array = summary.get("notes", []) as Array
	for n: Variant in notes:
		lines.append("・" + String(n))

	var lbl: Label = _make_label("\n".join(lines), 14, COL_INK_DARK)
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(lbl)


# ==============================================================================
# 100% 全螢幕 3D 電視轉播比賽 HUD (原版 J-League 實況記分板 + 實況條 + 監督指示)
# ==============================================================================
func _build_match_layer() -> void:
	_match_layer = Control.new()
	_match_layer.name = "MatchLayer"
	_match_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_match_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_match_layer.visible = false
	_root.add_child(_match_layer)

	# 1) 左上原版 J-League 電視轉播記分板
	var sb_panel: PanelContainer = PanelContainer.new()
	sb_panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
	sb_panel.offset_left = 18
	sb_panel.offset_top = 14
	sb_panel.offset_right = 560
	sb_panel.offset_bottom = 80
	sb_panel.add_theme_stylebox_override("panel", _make_bevel_box(COL_SEGA_NAVY, COL_SEGA_SILVER, 2, 5, 10, 6))
	_match_layer.add_child(sb_panel)

	var sb_vb: VBoxContainer = VBoxContainer.new()
	sb_vb.add_theme_constant_override("separation", 3)
	sb_panel.add_child(sb_vb)

	var sb_top: HBoxContainer = HBoxContainer.new()
	sb_vb.add_child(sb_top)
	_lbl_m_comp = _make_label("J2 聯賽  LIVE 3D BROADCAST", 12, COL_SEGA_GOLD)
	_lbl_m_comp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sb_top.add_child(_lbl_m_comp)
	_lbl_m_clock = _make_label("前半 00'", 14, Color(0.50, 1.0, 0.72, 1.0))
	sb_top.add_child(_lbl_m_clock)

	var sb_row: HBoxContainer = HBoxContainer.new()
	sb_row.add_theme_constant_override("separation", 8)
	sb_vb.add_child(sb_row)

	_m_home_swatch = ColorRect.new()
	_m_home_swatch.custom_minimum_size = Vector2(10, 22)
	_m_home_swatch.color = Color("#0055cc")
	sb_row.add_child(_m_home_swatch)

	_lbl_m_home = _make_label("九龍FC", 16, Color.WHITE)
	_lbl_m_home.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sb_row.add_child(_lbl_m_home)

	var score_pill: PanelContainer = PanelContainer.new()
	score_pill.add_theme_stylebox_override("panel", _make_bevel_box(Color(0.02, 0.08, 0.20, 1.0), COL_SEGA_GOLD, 2, 4, 12, 2))
	_lbl_m_score = _make_label("0 - 0", 20, COL_SEGA_GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	score_pill.add_child(_lbl_m_score)
	sb_row.add_child(score_pill)

	_lbl_m_away = _make_label("札幌紅鷹", 16, Color.WHITE, HORIZONTAL_ALIGNMENT_RIGHT)
	_lbl_m_away.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sb_row.add_child(_lbl_m_away)

	_m_away_swatch = ColorRect.new()
	_m_away_swatch.custom_minimum_size = Vector2(10, 22)
	_m_away_swatch.color = Color("#cc2222")
	sb_row.add_child(_m_away_swatch)

	# 2) 右上比賽倍率 + 直接跳至完場
	var spd_panel: PanelContainer = PanelContainer.new()
	spd_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	spd_panel.offset_left = -320
	spd_panel.offset_top = 14
	spd_panel.offset_right = -16
	spd_panel.offset_bottom = 62
	spd_panel.add_theme_stylebox_override("panel", _make_bevel_box(COL_SEGA_NAVY, COL_SEGA_SILVER, 2, 5, 8, 5))
	_match_layer.add_child(spd_panel)

	var spd_hb: HBoxContainer = HBoxContainer.new()
	spd_hb.add_theme_constant_override("separation", 6)
	spd_panel.add_child(spd_hb)
	_m_speed_btns.clear()
	for sp_v: int in [1, 2, 4]:
		var b: Button = Button.new()
		b.text = "%dx" % sp_v
		_style_sega_button(b, COL_SEGA_ORANGE if sp_v == 1 else COL_SEGA_BLUE, COL_SEGA_BLUE_HI, Color.WHITE, COL_SEGA_SILVER, 13)
		var cap_sp: int = sp_v
		b.pressed.connect(func() -> void:
			_play_sfx("click")
			if world_3d != null:
				world_3d.set_speed(cap_sp)
			_update_match_speed_buttons(cap_sp)
		)
		spd_hb.add_child(b)
		_m_speed_btns[sp_v] = b

	var btn_skip: Button = Button.new()
	btn_skip.text = "結果へ (跳至完場)"
	btn_skip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_sega_button(btn_skip, COL_SEGA_RED, COL_SEGA_RED.lightened(0.15), Color.WHITE, COL_SEGA_GOLD, 12)
	btn_skip.pressed.connect(func() -> void:
		_play_sfx("whistle")
		if world_3d != null:
			world_3d.skip_to_fulltime()
	)
	spd_hb.add_child(btn_skip)

	# 3) 中央「★ 光プレイ」特寫橫幅
	_hikari_banner = PanelContainer.new()
	_hikari_banner.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_hikari_banner.offset_left = -280
	_hikari_banner.offset_top = 104
	_hikari_banner.offset_right = 280
	_hikari_banner.offset_bottom = 178
	_hikari_banner.add_theme_stylebox_override("panel", _make_bevel_box(Color(0.06, 0.24, 0.68, 0.94), COL_SEGA_GOLD, 3, 8, 16, 8))
	_hikari_banner.visible = false
	_match_layer.add_child(_hikari_banner)
	var h_vb: VBoxContainer = VBoxContainer.new()
	_hikari_banner.add_child(h_vb)
	_lbl_hikari_title = _make_label("★ 光プレイ發動！", 20, COL_SEGA_GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	_lbl_hikari_sub = _make_label("必殺直傳撕裂防線！", 14, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	h_vb.add_child(_lbl_hikari_title)
	h_vb.add_child(_lbl_hikari_sub)

	# 4) 底部左側：原版實況解說字幕條 + 底部右側：監督戰術指示與換人
	var m_bot: HBoxContainer = HBoxContainer.new()
	m_bot.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	m_bot.offset_left = 18
	m_bot.offset_top = -72
	m_bot.offset_right = -18
	m_bot.offset_bottom = -14
	m_bot.add_theme_constant_override("separation", 10)
	m_bot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_match_layer.add_child(m_bot)

	var comm_panel: PanelContainer = PanelContainer.new()
	comm_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	comm_panel.add_theme_stylebox_override("panel", _make_bevel_box(COL_SEGA_NAVY, COL_SEGA_SILVER, 2, 5, 10, 8))
	m_bot.add_child(comm_panel)

	var comm_hb: HBoxContainer = HBoxContainer.new()
	comm_hb.add_theme_constant_override("separation", 10)
	comm_panel.add_child(comm_hb)

	var tag_pill: PanelContainer = PanelContainer.new()
	tag_pill.add_theme_stylebox_override("panel", _make_bevel_box(COL_SEGA_ORANGE, COL_SEGA_GOLD, 1, 4, 8, 2))
	_lbl_m_comm_tag = _make_label("實況", 13, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	tag_pill.add_child(_lbl_m_comm_tag)
	comm_hb.add_child(tag_pill)

	_lbl_m_comm_text = _make_label("球證鳴笛！全 3D 賽事正式開球！", 15, Color.WHITE)
	_lbl_m_comm_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	comm_hb.add_child(_lbl_m_comm_text)

	# 右下監督指示列
	var tac_panel: PanelContainer = PanelContainer.new()
	tac_panel.add_theme_stylebox_override("panel", _make_bevel_box(COL_SEGA_NAVY, COL_SEGA_SILVER, 2, 5, 8, 6))
	m_bot.add_child(tac_panel)
	var tac_hb: HBoxContainer = HBoxContainer.new()
	tac_hb.add_theme_constant_override("separation", 5)
	tac_panel.add_child(tac_hb)

	_m_ment_btns.clear()
	for md: Variant in [
		{"k": "attack", "t": "攻擊"},
		{"k": "balanced", "t": "平衡"},
		{"k": "defend", "t": "防守"},
	]:
		var mdict: Dictionary = md as Dictionary
		var mk: String = String(mdict["k"])
		var mb: Button = Button.new()
		mb.text = String(mdict["t"])
		_style_sega_button(mb, COL_SEGA_BLUE, COL_SEGA_BLUE_HI, Color.WHITE, COL_SEGA_SILVER, 13)
		mb.pressed.connect(func() -> void:
			_play_sfx("click")
			state.mentality = mk
			if world_3d != null:
				world_3d.set_mentality(mk)
			_update_match_ment_buttons(mk)
		)
		tac_hb.add_child(mb)
		_m_ment_btns[mk] = mb

	_btn_m_subs = Button.new()
	_btn_m_subs.text = "選手交代(3)"
	_style_sega_button(_btn_m_subs, COL_SEGA_GREEN, COL_SEGA_GREEN.lightened(0.16), Color.WHITE, COL_SEGA_GOLD, 13)
	_btn_m_subs.pressed.connect(_toggle_subs_panel)
	tac_hb.add_child(_btn_m_subs)

	# 5) 浮動換人抽屜 (僅點擊「選手交代」時顯示)
	_subs_panel = PanelContainer.new()
	_subs_panel.set_anchors_preset(Control.PRESET_RIGHT_WIDE)
	_subs_panel.offset_left = -400
	_subs_panel.offset_top = 74
	_subs_panel.offset_right = -16
	_subs_panel.offset_bottom = -84
	_subs_panel.add_theme_stylebox_override("panel", _make_bevel_box(COL_SHEET_BG, COL_SEGA_BLUE, 3, 6, 10, 8))
	_subs_panel.visible = false
	_match_layer.add_child(_subs_panel)

	var sub_sc: ScrollContainer = ScrollContainer.new()
	sub_sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_subs_panel.add_child(sub_sc)
	_subs_body = VBoxContainer.new()
	_subs_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_subs_body.add_theme_constant_override("separation", 6)
	sub_sc.add_child(_subs_body)


func _start_full3d_match(fix: Dictionary) -> void:
	_in_match = true
	_current_fixture = fix
	_sub_pick_starter_slot = -1
	_subs_panel.visible = false
	_hikari_banner.visible = false

	_hud_layer.visible = false
	_title_layer.visible = false
	_match_layer.visible = true

	var is_home: bool = bool(fix.get("is_home", fix.get("home", true)))
	var opp_name: String = String(fix.get("opp_name", "對手球會"))
	_lbl_m_comp.text = "%s  LIVE 3D" % String(fix.get("comp", state.division))
	_lbl_m_home.text = state.club_name if is_home else opp_name
	_lbl_m_away.text = opp_name if is_home else state.club_name
	_m_home_swatch.color = state.kit_color if is_home else Color("#cc2222")
	_m_away_swatch.color = Color("#cc2222") if is_home else state.kit_color
	_lbl_m_score.text = "0 - 0"
	_lbl_m_clock.text = "前半 00'"
	_lbl_m_comm_tag.text = "開球"
	_lbl_m_comm_text.text = "%s vs %s 全 3D 賽事正式展開！" % [_lbl_m_home.text, _lbl_m_away.text]
	_btn_m_subs.text = "選手交代(3)"

	_update_match_speed_buttons(1)
	_update_match_ment_buttons(state.mentality)

	if world_3d != null:
		world_3d.start_match(state, fix)


func _update_match_speed_buttons(spd: int) -> void:
	for k: Variant in _m_speed_btns.keys():
		var kv: int = int(k)
		var b: Button = _m_speed_btns[k] as Button
		_style_sega_button(b, COL_SEGA_ORANGE if kv == spd else COL_SEGA_BLUE, COL_SEGA_BLUE_HI, Color.WHITE, COL_SEGA_GOLD if kv == spd else COL_SEGA_SILVER, 13)


func _update_match_ment_buttons(ment: String) -> void:
	for k: Variant in _m_ment_btns.keys():
		var ks: String = String(k)
		var b: Button = _m_ment_btns[k] as Button
		_style_sega_button(b, COL_SEGA_ORANGE if ks == ment else COL_SEGA_BLUE, COL_SEGA_BLUE_HI, Color.WHITE, COL_SEGA_GOLD if ks == ment else COL_SEGA_SILVER, 13)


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
	_btn_m_subs.text = "選手交代(%d)" % left_cnt
	_subs_body.add_child(_make_label("選手交代 (尚餘 %d 個名額)" % left_cnt, 15, COL_SEGA_BLUE))

	if left_cnt <= 0:
		_subs_body.add_child(_make_label("本場換人名額已用完。", 13, COL_INK_MUTED))
		return

	var starters: Array = world_3d.get_live_starters()
	var bench: Array = world_3d.get_live_bench()

	if _sub_pick_starter_slot == -1:
		_subs_body.add_child(_make_label("第 1 步：選擇場上換下球員", 13, COL_SEGA_ORANGE))
		for i: int in range(starters.size()):
			var sp: Dictionary = starters[i] as Dictionary
			var b: Button = Button.new()
			b.text = "[%s] %s (體力 %d%%)" % [String(sp.get("pos", "MF")), String(sp.get("name", "球員")), int(sp.get("stamina", 80))]
			_style_sega_button(b, COL_SEGA_BLUE, COL_SEGA_BLUE_HI, Color.WHITE, COL_SEGA_SILVER, 12)
			var cap_slot: int = i
			b.pressed.connect(func() -> void:
				_play_sfx("click")
				_sub_pick_starter_slot = cap_slot
				_rebuild_subs_panel()
			)
			_subs_body.add_child(b)
	else:
		_subs_body.add_child(_make_label("第 2 步：選擇後備上場球員", 13, COL_SEGA_GREEN))
		var btn_back: Button = Button.new()
		btn_back.text = "重選換下球員"
		_style_sega_button(btn_back, COL_SEGA_NAVY, COL_SEGA_BLUE_HI, Color.WHITE, COL_SEGA_SILVER, 12)
		btn_back.pressed.connect(func() -> void:
			_sub_pick_starter_slot = -1
			_rebuild_subs_panel()
		)
		_subs_body.add_child(btn_back)

		for j: int in range(bench.size()):
			var bp: Dictionary = bench[j] as Dictionary
			var b: Button = Button.new()
			b.text = "[%s] %s (總評 %d)" % [String(bp.get("pos", "MF")), String(bp.get("name", "後備")), GameState.calc_overall(bp)]
			_style_sega_button(b, COL_SEGA_GREEN, COL_SEGA_GREEN.lightened(0.15), Color.WHITE, COL_SEGA_GOLD, 12)
			var cap_bidx: int = j
			b.pressed.connect(func() -> void:
				var res: Dictionary = world_3d.make_substitution(_sub_pick_starter_slot, cap_bidx)
				_play_sfx("coin" if bool(res.get("ok", false)) else "fail")
				_sub_pick_starter_slot = -1
				_subs_panel.visible = false
				_btn_m_subs.text = "選手交代(%d)" % world_3d.get_subs_left()
				_show_toast(String(res.get("msg", "完成選手交代！")))
			)
			_subs_body.add_child(b)


func _on_match_score_changed(home_score: int, away_score: int, _h_sc: Array, _a_sc: Array) -> void:
	_lbl_m_score.text = "%d - %d" % [home_score, away_score]


func _on_match_clock_changed(minute: int, half_label: String) -> void:
	_lbl_m_clock.text = "%s %02d'" % [half_label, minute]


func _on_match_commentary(tag: String, text_str: String) -> void:
	_lbl_m_comm_tag.text = tag if tag != "" else "實況"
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
	var my_g: int = int(summary.get("my_goals", 0))
	var op_g: int = int(summary.get("opp_goals", 0))
	var att: int = int(summary.get("attendance", mini(state.get_stadium_capacity(), state.fans)))
	var scorers: Array = summary.get("goal_scorers", []) as Array
	var assisters: Array = summary.get("assisters", []) as Array
	var starters_used: Array = summary.get("starters_used", []) as Array

	var res: Dictionary = state.apply_match_result(
		_current_fixture, my_g, op_g, att, scorers, assisters, starters_used
	)
	_open_post_match_modal(my_g, op_g, att, res)


func _open_post_match_modal(my_g: int, op_g: int, att: int, res: Dictionary) -> void:
	var verdict: String = String(res.get("verdict", "比賽結束"))
	var opp_name: String = String(_current_fixture.get("opp_name", "對手"))
	var vb: VBoxContainer = _open_modal("★ 比賽結果 — %s" % verdict, 540, 420)

	var score_box: PanelContainer = PanelContainer.new()
	score_box.add_theme_stylebox_override("panel", _make_bevel_box(COL_SEGA_NAVY, COL_SEGA_GOLD, 2, 6, 12, 10))
	score_box.add_child(_make_label(
		"%s  %d - %d  %s" % [state.club_name, my_g, op_g, opp_name],
		22, COL_SEGA_GOLD, HORIZONTAL_ALIGNMENT_CENTER
	))
	vb.add_child(score_box)

	var lines: Array[String] = []
	lines.append("入場觀眾：%d 人" % att)
	lines.append("門票收入：%s   |   勝場獎金：%s" % [
		GameState.format_yen(int(res.get("gate_rev", 0))),
		GameState.format_yen(int(res.get("win_bonus", 0))),
	])
	if int(res.get("cup_prize", 0)) > 0:
		lines.append("★ 盃賽獎金：%s" % GameState.format_yen(int(res["cup_prize"])))
	if String(res.get("trophy_won", "")) != "":
		lines.append("★ 勇奪冠軍獎盃：%s ★" % String(res["trophy_won"]))
	lines.append("本場總收益：%s   |   支持者變動：%+d 人" % [
		GameState.format_yen(int(res.get("total_inc", 0))),
		int(res.get("fan_delta", 0)),
	])

	var g_notes: Array = res.get("growth_notes", []) as Array
	for gn: Variant in g_notes:
		lines.append("▲ 成長：" + String(gn))
	var i_notes: Array = res.get("injury_notes", []) as Array
	for inote: Variant in i_notes:
		lines.append("▼ 傷情：" + String(inote))

	var info_l: Label = _make_label("\n".join(lines), 13, COL_INK_DARK)
	info_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(info_l)

	var btn_back: Button = Button.new()
	btn_back.text = "返回 3D 球會大本營"
	btn_back.custom_minimum_size = Vector2(0, 44)
	_style_sega_button(btn_back, COL_SEGA_ORANGE, COL_SEGA_ORANGE_HI, Color.WHITE, COL_SEGA_GOLD, 15)
	btn_back.pressed.connect(func() -> void:
		_play_sfx("click")
		_close_modal()
		if world_3d != null:
			world_3d.stop_match()
			world_3d.sync_club_visuals(state)
			world_3d.set_camera_mode("hub")
		_match_layer.visible = false
		_hud_layer.visible = true
		_active_tab = "hub"
		_refresh_hud()
	)
	vb.add_child(btn_back)


# ==============================================================================
# 系統按鈕 / 彈窗 / Toast
# ==============================================================================
func _on_toggle_sfx() -> void:
	if audio == null:
		return
	audio.set_enabled(not audio.enabled)
	_btn_sfx.text = "音效開" if audio.enabled else "音效關"
	if audio.enabled:
		_play_sfx("click")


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
	_toast_panel.offset_left = -260
	_toast_panel.offset_top = 68
	_toast_panel.offset_right = 260
	_toast_panel.offset_bottom = 108
	_toast_panel.add_theme_stylebox_override("panel", _make_bevel_box(COL_SEGA_NAVY, COL_SEGA_GOLD, 2, 6, 14, 8))
	_toast_panel.visible = false
	_toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_toast_panel)
	_toast_label = _make_label("", 14, COL_SEGA_GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	_toast_panel.add_child(_toast_label)


func _open_modal(title_text: String, w: float = 540.0, h: float = 420.0) -> VBoxContainer:
	_clear_container(_modal_layer)
	_modal_layer.visible = true

	var dimmer: ColorRect = ColorRect.new()
	dimmer.set_anchors_preset(Control.PRESET_FULL_RECT)
	dimmer.color = Color(0.02, 0.06, 0.14, 0.56)
	_modal_layer.add_child(dimmer)

	var win: PanelContainer = PanelContainer.new()
	win.set_anchors_preset(Control.PRESET_CENTER)
	win.offset_left = -w * 0.5
	win.offset_top = -h * 0.5
	win.offset_right = w * 0.5
	win.offset_bottom = h * 0.5
	win.add_theme_stylebox_override("panel", _make_bevel_box(COL_SHEET_BG, COL_SEGA_SILVER, 3, 7, 0, 0))
	_modal_layer.add_child(win)

	var outer_vb: VBoxContainer = VBoxContainer.new()
	outer_vb.add_theme_constant_override("separation", 0)
	win.add_child(outer_vb)

	var hdr: PanelContainer = PanelContainer.new()
	hdr.add_theme_stylebox_override("panel", _make_bevel_box(COL_SEGA_BLUE, COL_SEGA_CYAN_LINE, 1, 5, 12, 8))
	outer_vb.add_child(hdr)
	var hdr_hb: HBoxContainer = HBoxContainer.new()
	hdr.add_child(hdr_hb)
	var t_lbl: Label = _make_label(title_text, 16, Color.WHITE)
	t_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr_hb.add_child(t_lbl)
	var btn_x: Button = Button.new()
	btn_x.text = "關閉"
	_style_sega_button(btn_x, COL_SEGA_NAVY, COL_SEGA_RED, Color.WHITE, COL_SEGA_SILVER, 12)
	btn_x.pressed.connect(func() -> void:
		_play_sfx("click")
		_close_modal()
	)
	hdr_hb.add_child(btn_x)

	var sc: ScrollContainer = ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	outer_vb.add_child(sc)

	var pad: MarginContainer = MarginContainer.new()
	pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pad.add_theme_constant_override("margin_left", 14)
	pad.add_theme_constant_override("margin_right", 14)
	pad.add_theme_constant_override("margin_top", 12)
	pad.add_theme_constant_override("margin_bottom", 12)
	sc.add_child(pad)

	var content_vb: VBoxContainer = VBoxContainer.new()
	content_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content_vb.add_theme_constant_override("separation", 10)
	pad.add_child(content_vb)
	return content_vb


func _close_modal() -> void:
	_clear_container(_modal_layer)
	_modal_layer.visible = false
